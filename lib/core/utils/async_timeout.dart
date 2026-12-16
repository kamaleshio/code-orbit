import 'dart:async';

import 'package:codeorbit/core/utils/app_logger.dart';

/// Exception thrown when an asynchronous operation exceeds its allocated timeout.
class OperationTimeoutException implements Exception {
  const OperationTimeoutException(this.operation, this.timeout);

  final String operation;
  final Duration timeout;

  @override
  String toString() =>
      '$operation timed out after ${timeout.inSeconds} seconds. Please try again.';
}

/// Utility for wrapping asynchronous operations with strict timeout bounds
/// to prevent unbounded awaiting across platform and external calls.
class AsyncTimeout {
  const AsyncTimeout._();

  static const Duration urlTimeout = Duration(seconds: 4);
  static const Duration notificationTimeout = Duration(seconds: 5);
  static const Duration databaseTimeout = Duration(seconds: 6);
  static const Duration exportTimeout = Duration(seconds: 8);
  static const Duration networkTimeout = Duration(seconds: 15);

  /// Executes [action] with a strict [timeout].
  ///
  /// If the timeout expires, an [OperationTimeoutException] is thrown unless
  /// [onTimeout] provides a fallback value.
  static Future<T> run<T>({
    required Future<T> Function() action,
    required Duration timeout,
    required String operationName,
    T Function()? onTimeout,
  }) async {
    try {
      return await action().timeout(timeout);
    } on TimeoutException catch (e, stack) {
      AppLogger.instance.error(
        'operation_timeout',
        feature: operationName,
        error: e,
        stackTrace: stack,
        message:
            'Operation $operationName timed out after ${timeout.inSeconds}s',
      );
      if (onTimeout != null) {
        return onTimeout();
      }
      throw OperationTimeoutException(operationName, timeout);
    }
  }
}
