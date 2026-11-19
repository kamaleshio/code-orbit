import 'dart:async';
import 'dart:math';

/// A utility for retrying transient operations with exponential backoff and jitter.
class RetryHelper {
  const RetryHelper._();

  /// Executes [action] and retries up to [maxAttempts] if transient errors occur.
  /// Never retries non-transient errors (such as [ArgumentError] or validation errors).
  static Future<T> retry<T>({
    required Future<T> Function() action,
    int maxAttempts = 3,
    Duration initialDelay = const Duration(milliseconds: 100),
    double backoffMultiplier = 2.0,
    double jitter = 0.2,
    bool Function(Object error)? retryIf,
    Random? random,
  }) async {
    assert(maxAttempts >= 1, 'maxAttempts must be at least 1');
    final rng = random ?? Random();
    var currentDelay = initialDelay;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        return await action();
      } catch (error) {
        final isLastAttempt = attempt >= maxAttempts;
        if (isLastAttempt) {
          rethrow;
        }

        // Check if error is retryable
        final canRetry = retryIf != null ? retryIf(error) : _isTransient(error);
        if (!canRetry) {
          rethrow;
        }

        // Calculate jittered backoff: delay * (1 ± jitter)
        final jitterVariation =
            (rng.nextDouble() * 2 * jitter) - jitter; // [-jitter, +jitter]
        final factor = (1.0 + jitterVariation).clamp(0.1, 2.0);
        final delayMs = (currentDelay.inMilliseconds * factor).round();

        await Future<void>.delayed(Duration(milliseconds: delayMs));
        currentDelay = Duration(
          milliseconds:
              (currentDelay.inMilliseconds * backoffMultiplier).round(),
        );
      }
    }

    throw StateError('Unreachable retry state');
  }

  /// Default check for transient errors (SQLite busy, file locks, timeouts).
  static bool _isTransient(Object error) {
    if (error is TimeoutException) return true;
    final message = error.toString().toLowerCase();
    if (message.contains('sqlite_busy') ||
        message.contains('database is locked') ||
        message.contains('sqlite_locked') ||
        message.contains('resource busy') ||
        message.contains('temporarily unavailable')) {
      return true;
    }
    // Validation, format or state errors are NEVER transient
    if (error is ArgumentError ||
        error is FormatException ||
        error is StateError) {
      return false;
    }
    return false;
  }
}
