import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/network/app_network_error.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// Shared synchronization lock preventing overlapping sync operations on the same
/// platform/source across Dashboard, History, Settings, and pull-to-refresh.
class SourceSyncLock {
  final Map<String, Future<dynamic>> _inFlightBySource = {};

  bool isLocked(String source) =>
      _inFlightBySource.containsKey(source.toLowerCase());

  Future<T> runExclusive<T>(
    String source,
    Future<T> Function() task,
  ) {
    final key = source.trim().toLowerCase();
    final existing = _inFlightBySource[key];
    if (existing != null) {
      return existing as Future<T>;
    }

    final future = task().whenComplete(() {
      _inFlightBySource.remove(key);
    });
    _inFlightBySource[key] = future;
    return future;
  }
}

/// Persistent DB-backed retry queue surviving app restarts.
class PersistentRetryQueue {
  PersistentRetryQueue(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Future<String> enqueue({
    required String taskType,
    required Map<String, dynamic> payload,
    Duration delay = const Duration(minutes: 1),
    String? errorClass,
  }) async {
    final id = _uuid.v4();
    await _db.foundationDao.enqueueRetry(
      RetryQueueEntriesCompanion.insert(
        id: id,
        taskType: taskType,
        payloadJson: jsonEncode(payload),
        attempts: const Value(0),
        nextRetryAt: DateTime.now().add(delay),
        lastErrorClass: Value(errorClass),
      ),
    );
    return id;
  }

  Future<List<RetryQueueEntry>> getDueTasks({DateTime? now}) =>
      _db.foundationDao.getDueRetries(now: now);

  Future<void> markSucceeded(String id) => _db.foundationDao.removeRetry(id);

  Future<void> markAttemptFailed(
    RetryQueueEntry entry, {
    required AppNetworkError error,
  }) async {
    final nextAttempts = entry.attempts + 1;
    final backoffSec = math.min(3600, 30 * (1 << math.min(nextAttempts, 6)));
    await _db.foundationDao.enqueueRetry(
      RetryQueueEntriesCompanion(
        id: Value(entry.id),
        taskType: Value(entry.taskType),
        payloadJson: Value(entry.payloadJson),
        attempts: Value(nextAttempts),
        nextRetryAt: Value(DateTime.now().add(Duration(seconds: backoffSec))),
        lastErrorClass: Value(error.errorClassName),
        createdAt: Value(entry.createdAt),
      ),
    );
  }
}

/// Unified HTTP/Dio client providing:
/// - Configurable timeouts & cancellation
/// - Exponential backoff + jitter respecting `Retry-After` and `X-RateLimit-Reset`
/// - In-flight identical request deduplication
/// - Lightweight real service reachability probing (not connectivity_plus guesswork)
/// - Exact mapping into sealed [AppNetworkError]
class ApiClient {
  ApiClient({
    Dio? dio,
    Duration defaultTimeout = const Duration(seconds: 15),
    Future<void> Function(Duration)? delayFn,
    math.Random? random,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: defaultTimeout,
                receiveTimeout: defaultTimeout,
                sendTimeout: defaultTimeout,
              ),
            ),
        _defaultTimeout = defaultTimeout,
        _delayFn = delayFn ?? Future<void>.delayed,
        _random = random ?? math.Random();

  final Dio _dio;
  final Duration _defaultTimeout;
  final Future<void> Function(Duration) _delayFn;
  final math.Random _random;
  final Map<String, Future<Response<dynamic>>> _dedupInFlight = {};
  final SourceSyncLock syncLock = SourceSyncLock();

  Dio get rawDio => _dio;

  /// Probes the actual target service endpoint with a lightweight `HEAD`/`GET`
  /// to determine real reachability (distinct from OS interface state).
  Future<({bool reachable, AppNetworkError? error})> checkReachable(
    Uri uri, {
    Duration timeout = const Duration(seconds: 6),
    CancelToken? cancelToken,
  }) async {
    try {
      await _dio
          .headUri<dynamic>(
            uri,
            cancelToken: cancelToken,
            options: Options(
              receiveTimeout: timeout,
              sendTimeout: timeout,
              validateStatus: (status) => status != null && status < 500,
            ),
          )
          .timeout(timeout);
      return (reachable: true, error: null);
    } on TimeoutException {
      return (
        reachable: false,
        error: Timeout(timeout, 'Health probe timed out for ${uri.host}.'),
      );
    } on DioException catch (e) {
      final mapped = classifyError(e, timeout: timeout, host: uri.host);
      // 405 Method Not Allowed from HEAD proves the service is reachable.
      final status = e.response?.statusCode;
      if (status != null && status >= 200 && status < 500) {
        return (reachable: true, error: null);
      }
      return (reachable: false, error: mapped);
    } catch (e) {
      return (reachable: false, error: classifyError(e, timeout: timeout));
    }
  }

  /// Executes an HTTP request with retry + jittered exponential backoff and
  /// optional in-flight deduplication for idempotent requests.
  Future<Response<T>> request<T>({
    required String method,
    required String url,
    Map<String, dynamic>? queryParameters,
    Object? data,
    Options? options,
    CancelToken? cancelToken,
    Duration? timeout,
    int maxAttempts = 3,
    bool deduplicate = false,
  }) async {
    final effectiveTimeout = timeout ?? _defaultTimeout;
    final dedupKey = deduplicate
        ? '$method::$url::${jsonEncode(queryParameters ?? const <String, dynamic>{})}'
        : null;

    if (dedupKey != null) {
      final existing = _dedupInFlight[dedupKey];
      if (existing != null) {
        final res = await existing;
        return res as Response<T>;
      }
    }

    Future<Response<T>> executeWithRetries() async {
      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        try {
          final response = await _dio
              .request<T>(
                url,
                data: data,
                queryParameters: queryParameters,
                cancelToken: cancelToken,
                options: (options ?? Options()).copyWith(
                  method: method,
                  sendTimeout: effectiveTimeout,
                  receiveTimeout: effectiveTimeout,
                ),
              )
              .timeout(effectiveTimeout);
          return response;
        } on DioException catch (e) {
          if (e.type == DioExceptionType.cancel) {
            rethrow;
          }
          final status = e.response?.statusCode;
          final isSecondaryRateLimit = status == 403 &&
              (e.response?.headers.value('x-ratelimit-remaining')?.trim() ==
                      '0' ||
                  _parseRetryAfter(e.response?.headers) != null);
          final isRetryable = status == 429 ||
              isSecondaryRateLimit ||
              (status != null && status >= 500 && status < 600);
          if (isRetryable && attempt < maxAttempts - 1) {
            final delay = computeRetryDelay(e, attempt);
            AppLogger.instance.info(
              'api_client_retry',
              feature: 'api_client',
              message:
                  'Retrying $method $url (attempt=${attempt + 1}/$maxAttempts, status=$status) after ${delay.inMilliseconds}ms',
            );
            await _delayFn(delay);
            continue;
          }
          throw classifyError(
            e,
            timeout: effectiveTimeout,
            host: Uri.tryParse(url)?.host,
          );
        } on TimeoutException {
          throw Timeout(effectiveTimeout);
        } on FormatException catch (e) {
          throw InvalidResponse(e.message);
        } catch (e) {
          if (e is AppNetworkError) rethrow;
          throw classifyError(e, timeout: effectiveTimeout);
        }
      }
      throw const ServerUnavailable(503, 'Exhausted network retries.');
    }

    if (dedupKey != null) {
      final shared = executeWithRetries().whenComplete(() {
        _dedupInFlight.remove(dedupKey);
      });
      _dedupInFlight[dedupKey] = shared;
      return shared;
    }
    return executeWithRetries();
  }

  /// Extracts `Retry-After` / GitHub `X-RateLimit-Reset` or computes jittered
  /// exponential backoff (`base * 2^attempt + 0..300ms jitter`).
  Duration computeRetryDelay(DioException e, int attempt) {
    final headers = e.response?.headers;
    final retryAfter =
        int.tryParse(headers?.value('retry-after')?.trim() ?? '');
    if (retryAfter != null && retryAfter > 0) {
      return Duration(seconds: retryAfter.clamp(1, 60));
    }

    final remaining = headers?.value('x-ratelimit-remaining')?.trim();
    if (remaining == '0') {
      final resetEpoch =
          int.tryParse(headers?.value('x-ratelimit-reset')?.trim() ?? '');
      if (resetEpoch != null) {
        final waitMs =
            resetEpoch * 1000 - DateTime.now().millisecondsSinceEpoch;
        if (waitMs > 0 && waitMs <= 60000) {
          return Duration(milliseconds: waitMs);
        }
      }
    }

    final baseMs = math.min(30000, 600 * (1 << attempt));
    final jitterMs = _random.nextInt(300);
    return Duration(milliseconds: baseMs + jitterMs);
  }

  /// Classifies any raw exception accurately without misattributing parse/DB
  /// failures as connectivity loss.
  static AppNetworkError classifyError(
    Object error, {
    Duration timeout = const Duration(seconds: 15),
    String? host,
  }) {
    if (error is AppNetworkError) return error;
    if (error is TimeoutException) return Timeout(timeout);
    if (error is FormatException) return InvalidResponse(error.message);

    if (error is SocketException) {
      final msgLower = error.message.toLowerCase();
      if (msgLower.contains('failed host lookup') ||
          msgLower.contains('no address associated with hostname') ||
          msgLower.contains('getaddrinfo')) {
        return DnsFailure(host ?? error.address?.host ?? 'unknown');
      }
      return const DeviceOffline();
    }

    if (error is DioException) {
      final status = error.response?.statusCode;
      if (status != null) {
        if (status == 401 || status == 403) {
          final remaining =
              error.response?.headers.value('x-ratelimit-remaining')?.trim();
          final retryAfter = _parseRetryAfter(error.response?.headers);
          if (status == 403 && (remaining == '0' || retryAfter != null)) {
            return RateLimited(retryAfter);
          }
          return AuthFailure(status);
        }
        if (status == 429) {
          return RateLimited(_parseRetryAfter(error.response?.headers));
        }
        if (status >= 500) {
          return ServerUnavailable(status);
        }
        if (status >= 400) {
          return InvalidResponse('HTTP $status from server.');
        }
      }

      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return Timeout(timeout);
      }

      final inner = error.error;
      if (inner is FormatException) {
        return InvalidResponse(inner.message);
      }
      if (inner is SocketException) {
        return classifyError(inner, timeout: timeout, host: host);
      }
      if (error.type == DioExceptionType.connectionError) {
        final msg = (error.message ?? '').toLowerCase();
        if (msg.contains('failed host lookup')) {
          return DnsFailure(host ?? error.requestOptions.uri.host);
        }
        return const DeviceOffline();
      }
      if (error.type == DioExceptionType.badResponse) {
        return const InvalidResponse();
      }
    }

    return InvalidResponse('Unexpected error (${error.runtimeType}).');
  }

  static Duration? _parseRetryAfter(Headers? headers) {
    final raw = headers?.value('retry-after')?.trim();
    final sec = int.tryParse(raw ?? '');
    if (sec != null && sec > 0) {
      return Duration(seconds: sec.clamp(1, 3600));
    }
    return null;
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
