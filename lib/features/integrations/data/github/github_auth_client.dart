import 'dart:async';

import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/github/github_http_logger.dart';
import 'package:codeorbit/features/integrations/data/github/github_repo_link_parser.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// App-level GitHub OAuth Client ID for Device Flow.
/// Provide via `--dart-define=GITHUB_CLIENT_ID=...` or set the placeholder value here.
const String kGithubClientId =
    String.fromEnvironment('GITHUB_CLIENT_ID', defaultValue: '');

const String kGithubApiVersion = '2022-11-28';

/// Response payload from GitHub OAuth Device Code request.
class DeviceCodeResponse {
  const DeviceCodeResponse({
    required this.deviceCode,
    required this.userCode,
    required this.verificationUri,
    required this.expiresIn,
    required this.interval,
  });

  factory DeviceCodeResponse.fromJson(Map<String, dynamic> json) {
    return DeviceCodeResponse(
      deviceCode: json['device_code'] as String,
      userCode: json['user_code'] as String,
      verificationUri: json['verification_uri'] as String? ??
          'https://github.com/login/device',
      expiresIn: (json['expires_in'] as num?)?.toInt() ?? 900,
      interval: (json['interval'] as num?)?.toInt() ?? 5,
    );
  }

  final String deviceCode;
  final String userCode;
  final String verificationUri;
  final int expiresIn;
  final int interval;
}

/// Token + granted OAuth scope returned from Device Flow completion.
class GitHubTokenResult {
  const GitHubTokenResult({
    required this.accessToken,
    required this.scope,
  });

  final String accessToken;
  final String scope;

  bool get hasPrivateRepoScope => GitHubAuthClient.scopeIncludesRepo(scope);
}

/// Minimal GitHub user profile + detected token scopes.
class GitHubUser {
  const GitHubUser({
    required this.login,
    this.id,
    this.name,
    this.avatarUrl,
    this.email,
    this.grantedScopes = const [],
  });

  factory GitHubUser.fromJson(
    Map<String, dynamic> json, {
    List<String> grantedScopes = const [],
  }) {
    return GitHubUser(
      login: json['login'] as String,
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      email: json['email'] as String?,
      grantedScopes: grantedScopes,
    );
  }

  final String login;
  final int? id;
  final String? name;
  final String? avatarUrl;
  final String? email;
  final List<String> grantedScopes;

  bool get hasPrivateAccess =>
      grantedScopes.any((s) => s.trim().toLowerCase() == 'repo');

  bool get hasPublicAccess =>
      hasPrivateAccess ||
      grantedScopes.any((s) => s.trim().toLowerCase() == 'public_repo');

  String get noreplyCommitEmail => id != null
      ? '$id+$login@users.noreply.github.com'
      : '$login@users.noreply.github.com';
}

class GitHubAuthException implements Exception {
  const GitHubAuthException(this.message, {this.errorCode});
  final String message;
  final String? errorCode;

  @override
  String toString() => 'GitHubAuthException: $message ($errorCode)';
}

class GitHubAuthExpiredException extends GitHubAuthException {
  const GitHubAuthExpiredException()
      : super('The device verification code has expired.',
            errorCode: 'expired_token');
}

class GitHubAuthDeniedException extends GitHubAuthException {
  const GitHubAuthDeniedException()
      : super('The user cancelled or denied access.',
            errorCode: 'access_denied');
}

/// Controller allowing a caller (such as `WidgetsBindingObserver`) to trigger an
/// immediate access-token poll when the app resumes from the browser.
class DeviceFlowPollSignal {
  Completer<void>? _waiter;

  Future<void> waitForNextPoll(Duration duration) async {
    final waiter = Completer<void>();
    _waiter = waiter;
    final timer = Timer(duration, () {
      if (!waiter.isCompleted) waiter.complete();
    });
    try {
      await waiter.future;
    } finally {
      timer.cancel();
      if (identical(_waiter, waiter)) {
        _waiter = null;
      }
    }
  }

  void triggerNow() {
    final waiter = _waiter;
    if (waiter != null && !waiter.isCompleted) {
      waiter.complete();
    }
  }
}

/// Handles GitHub OAuth Device Flow (zero client secrets in the app).
class GitHubAuthClient {
  GitHubAuthClient({
    Dio? dio,
    CircuitBreaker? circuitBreaker,
    String? clientId,
    Future<void> Function(Duration)? delayFn,
  })  : _dio = (dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 20),
                headers: const <String, String>{
                  'Accept': 'application/json',
                  'User-Agent': 'CodeOrbit/1.0',
                },
              ),
            ))
          ..interceptors.add(const GitHubRedactingLogInterceptor()),
        _breaker = circuitBreaker ??
            CircuitBreaker(
              serviceName: 'github_auth',
              failureThreshold: 3,
              resetTimeout: const Duration(seconds: 30),
            ),
        _configuredClientId = clientId ?? kGithubClientId,
        _delayFn = delayFn;

  final Dio _dio;
  final CircuitBreaker _breaker;
  final String _configuredClientId;
  final Future<void> Function(Duration)? _delayFn;
  static const _uuid = Uuid();

  static bool scopeIncludesRepo(String rawScope) {
    final parts = rawScope
        .split(RegExp(r'[\s,]+'))
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty);
    return parts.contains('repo');
  }

  static List<String> parseScopeHeader(String? header) {
    if (header == null || header.trim().isEmpty) return const [];
    return header
        .split(RegExp(r'[\s,]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// Initiates the OAuth Device Flow by requesting user and device verification codes.
  Future<DeviceCodeResponse> requestDeviceCode({
    String? clientId,
    bool allowPrivateRepos = false,
    bool? publicOnly,
    String? operationId,
  }) async {
    final effectivePrivate =
        publicOnly != null ? !publicOnly : allowPrivateRepos;
    final effectiveClientId = (clientId ?? _configuredClientId).trim();
    if (effectiveClientId.isEmpty) {
      throw const GitHubAuthException(
        'GitHub sign-in is not configured in this build yet (kGithubClientId is empty).',
        errorCode: 'MISSING_CLIENT_ID',
      );
    }

    final opId = operationId ?? _uuid.v4();
    final scope = effectivePrivate ? 'repo' : 'public_repo';
    AppLogger.instance.info(
      'github_device_code_request',
      operationId: opId,
      feature: 'github_auth',
      message: 'Requesting GitHub device code (scope=$scope).',
    );

    return _breaker.execute(() async {
      try {
        final response = await _dio.post<Map<String, dynamic>>(
          'https://github.com/login/device/code',
          data: {
            'client_id': effectiveClientId,
            'scope': scope,
          },
          options: Options(
            contentType: Headers.formUrlEncodedContentType,
            headers: const {'Accept': 'application/json'},
          ),
        );

        final data = response.data;
        if (data == null) {
          throw const GitHubAuthException(
            'Could not read device verification code from GitHub.',
            errorCode: 'EMPTY_RESPONSE',
          );
        }

        if (data.containsKey('error')) {
          final error = data['error'] as String? ?? 'unknown';
          final desc =
              data['error_description'] as String? ?? 'Authorization error';
          throw GitHubAuthException(desc, errorCode: error);
        }

        return DeviceCodeResponse.fromJson(data);
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        final isConnectivity = GitHubErrorMapper.isConnectivityDioError(e);
        throw GitHubAuthException(
          GitHubErrorMapper.toFriendlyMessage(e),
          errorCode: status != null
              ? status.toString()
              : (isConnectivity ? 'NETWORK_ERROR' : 'HTTP_ERROR'),
        );
      }
    });
  }

  /// Polls `https://github.com/login/oauth/access_token` until authorization
  /// completes, expires, or is cancelled.
  ///
  /// Respects `interval`, adds +5s on `slow_down`, stops at `expires_in`,
  /// tolerates background socket drops (continuing to poll until expiry), and
  /// wakes immediately if [pollSignal] triggers on app resume.
  Future<GitHubTokenResult> pollForAccessTokenWithScope({
    required String deviceCode,
    int interval = 5,
    int expiresIn = 900,
    String? clientId,
    String? operationId,
    bool Function()? isCancelled,
    void Function(String statusMessage)? onStatus,
    DeviceFlowPollSignal? pollSignal,
    CancelToken? cancelToken,
  }) async {
    final effectiveClientId = (clientId ?? _configuredClientId).trim();
    final opId = operationId ?? _uuid.v4();
    final deadline = DateTime.now().add(Duration(seconds: expiresIn));
    var currentInterval = interval < 1 ? 1 : interval;

    AppLogger.instance.info(
      'github_token_poll_start',
      operationId: opId,
      feature: 'github_auth',
      message: 'Starting polling for GitHub access token.',
    );

    Future<void> waitStep(Duration d) {
      if (pollSignal != null) {
        return pollSignal.waitForNextPoll(d);
      }
      return (_delayFn ?? Future<void>.delayed)(d);
    }

    while (DateTime.now().isBefore(deadline)) {
      if (isCancelled?.call() ?? false) {
        throw const GitHubAuthException(
          'Sign-in cancelled.',
          errorCode: 'CANCELLED',
        );
      }

      await waitStep(Duration(seconds: currentInterval));

      if (isCancelled?.call() ?? false) {
        throw const GitHubAuthException(
          'Sign-in cancelled.',
          errorCode: 'CANCELLED',
        );
      }

      try {
        final response = await _dio.post<Map<String, dynamic>>(
          'https://github.com/login/oauth/access_token',
          data: {
            'client_id': effectiveClientId,
            'device_code': deviceCode,
            'grant_type': 'urn:ietf:params:oauth:grant-type:device_code',
          },
          cancelToken: cancelToken,
          options: Options(
            contentType: Headers.formUrlEncodedContentType,
            headers: const {'Accept': 'application/json'},
          ),
        );

        // Immediately reject any response that resolved after flow cancellation.
        if ((isCancelled?.call() ?? false) ||
            (cancelToken?.isCancelled ?? false)) {
          throw const GitHubAuthException(
            'Sign-in cancelled.',
            errorCode: 'CANCELLED',
          );
        }

        final data = response.data;
        if (data == null) continue;

        final accessToken = data['access_token'] as String?;
        if (accessToken != null && accessToken.isNotEmpty) {
          if ((isCancelled?.call() ?? false) ||
              (cancelToken?.isCancelled ?? false)) {
            throw const GitHubAuthException(
              'Sign-in cancelled.',
              errorCode: 'CANCELLED',
            );
          }
          final grantedScope = data['scope'] as String? ?? '';
          AppLogger.instance.info(
            'github_token_poll_success',
            operationId: opId,
            feature: 'github_auth',
            message:
                'Successfully acquired GitHub access token (scope=$grantedScope).',
          );
          return GitHubTokenResult(
            accessToken: accessToken,
            scope: grantedScope,
          );
        }

        final error = data['error'] as String?;
        switch (error) {
          case 'authorization_pending':
            onStatus?.call('Waiting for you to confirm access on GitHub...');
            continue;
          case 'slow_down':
            // RFC 8628: add 5 seconds on slow_down.
            currentInterval += 5;
            onStatus
                ?.call('Slowing down check interval (${currentInterval}s)...');
            continue;
          case 'expired_token':
            throw const GitHubAuthExpiredException();
          case 'access_denied':
            throw const GitHubAuthDeniedException();
          default:
            final desc =
                data['error_description'] as String? ?? 'Authorization error';
            throw GitHubAuthException(desc, errorCode: error);
        }
      } on DioException catch (e) {
        if (e.type == DioExceptionType.cancel ||
            (isCancelled?.call() ?? false) ||
            (cancelToken?.isCancelled ?? false)) {
          throw const GitHubAuthException(
            'Sign-in cancelled.',
            errorCode: 'CANCELLED',
          );
        }
        if (GitHubErrorMapper.isConnectivityDioError(e)) {
          // Transient connectivity drop (common while app was backgrounded in Chrome):
          // keep polling until expires_in rather than aborting the flow.
          onStatus?.call('No internet. Will retry');
          continue;
        }
        final status = e.response?.statusCode;
        throw GitHubAuthException(
          GitHubErrorMapper.toFriendlyMessage(e),
          errorCode: status?.toString() ?? 'HTTP_ERROR',
        );
      }
    }

    throw const GitHubAuthExpiredException();
  }

  /// Backward-compatible token-only wrapper returning the access token string.
  Future<String> pollForAccessToken({
    required String deviceCode,
    int interval = 5,
    int expiresIn = 900,
    String? clientId,
    String? operationId,
    bool Function()? isCancelled,
    void Function(String statusMessage)? onStatus,
    DeviceFlowPollSignal? pollSignal,
    CancelToken? cancelToken,
  }) async {
    final result = await pollForAccessTokenWithScope(
      deviceCode: deviceCode,
      interval: interval,
      expiresIn: expiresIn,
      clientId: clientId,
      operationId: operationId,
      isCancelled: isCancelled,
      onStatus: onStatus,
      pollSignal: pollSignal,
      cancelToken: cancelToken,
    );
    return result.accessToken;
  }

  /// Fetches authenticated user profile + granted OAuth scopes (`X-OAuth-Scopes`).
  Future<GitHubUser> fetchAuthenticatedUser(
    String accessToken, {
    String? operationId,
  }) async {
    final opId = operationId ?? _uuid.v4();

    return _breaker.execute(() async {
      try {
        final response = await _dio.get<Map<String, dynamic>>(
          'https://api.github.com/user',
          options: Options(
            headers: {
              'Authorization': 'Bearer $accessToken',
              'Accept': 'application/vnd.github+json',
              'X-GitHub-Api-Version': kGithubApiVersion,
              'User-Agent': 'CodeOrbit/1.0',
            },
          ),
        );

        final data = response.data;
        if (data == null) {
          throw const GitHubAuthException(
            'Failed to read GitHub user profile.',
            errorCode: 'EMPTY_USER_RESPONSE',
          );
        }

        final scopes =
            parseScopeHeader(response.headers.value('x-oauth-scopes'));
        final user = GitHubUser.fromJson(data, grantedScopes: scopes);
        AppLogger.instance.info(
          'github.user_profile.fetched',
          feature: 'github_auth_client',
          operationId: opId,
          message:
              'GitHub user fetched: ${user.login} (scopes=${scopes.join(',')})',
        );
        return user;
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        final isConnectivity = GitHubErrorMapper.isConnectivityDioError(e);
        throw GitHubAuthException(
          GitHubErrorMapper.toFriendlyMessage(e),
          errorCode: status != null
              ? status.toString()
              : (isConnectivity ? 'NETWORK_ERROR' : 'USER_PROFILE_ERROR'),
        );
      }
    });
  }
}
