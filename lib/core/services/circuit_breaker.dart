import 'dart:async';

import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:flutter/foundation.dart';

/// Circuit breaker states.
enum CircuitState {
  /// Normal operation: requests pass through.
  closed,

  /// Circuit tripped: requests fail immediately to prevent cascade failure.
  open,

  /// Testing health: single request allowed to verify recovery.
  halfOpen,
}

/// Thrown when an operation is attempted while the circuit breaker is open.
class CircuitBreakerOpenException implements Exception {
  const CircuitBreakerOpenException(this.serviceName, this.cooldownRemaining);

  final String serviceName;
  final Duration cooldownRemaining;

  @override
  String toString() =>
      'Circuit breaker for $serviceName is OPEN. Please retry after ${cooldownRemaining.inSeconds} seconds.';
}

/// Generic circuit breaker with closed, open, and half-open state machine.
class CircuitBreaker extends ChangeNotifier {
  CircuitBreaker({
    required this.serviceName,
    this.failureThreshold = 3,
    this.resetTimeout = const Duration(seconds: 30),
  });

  final String serviceName;
  final int failureThreshold;
  final Duration resetTimeout;

  CircuitState _state = CircuitState.closed;
  int _consecutiveFailures = 0;
  DateTime? _lastFailureTime;

  CircuitState get state {
    _evaluateState();
    return _state;
  }

  bool get isOpen => state == CircuitState.open;
  bool get isClosed => state == CircuitState.closed;
  bool get isHalfOpen => state == CircuitState.halfOpen;
  int get consecutiveFailures => _consecutiveFailures;
  DateTime? get lastFailureTime => _lastFailureTime;

  Duration get remainingCooldown {
    if (_lastFailureTime == null) return Duration.zero;
    final elapsed = DateTime.now().difference(_lastFailureTime!);
    final remaining = resetTimeout - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  void _evaluateState() {
    if (_state == CircuitState.open && _lastFailureTime != null) {
      final elapsed = DateTime.now().difference(_lastFailureTime!);
      if (elapsed >= resetTimeout) {
        _state = CircuitState.halfOpen;
        AppLogger.instance.info(
          'circuit_breaker_half_open',
          feature: serviceName,
          message:
              'Circuit breaker transitioning from OPEN to HALF-OPEN for probe attempt.',
        );
        notifyListeners();
      }
    }
  }

  /// Executes [action] through the circuit breaker protection.
  Future<T> execute<T>(Future<T> Function() action) async {
    _evaluateState();

    if (_state == CircuitState.open) {
      AppLogger.instance.warn(
        'circuit_breaker_rejected',
        feature: serviceName,
        message: 'Request rejected: Circuit breaker is OPEN for $serviceName.',
      );
      throw CircuitBreakerOpenException(serviceName, remainingCooldown);
    }

    try {
      final result = await action();
      _recordSuccess();
      return result;
    } catch (e, stack) {
      _recordFailure(e, stack);
      rethrow;
    }
  }

  void _recordSuccess() {
    if (_state != CircuitState.closed) {
      AppLogger.instance.info(
        'circuit_breaker_closed',
        feature: serviceName,
        message:
            'Circuit breaker for $serviceName reset to CLOSED after successful recovery.',
      );
    }
    _consecutiveFailures = 0;
    _lastFailureTime = null;
    _state = CircuitState.closed;
    notifyListeners();
  }

  void _recordFailure(Object error, StackTrace stack) {
    _consecutiveFailures++;
    _lastFailureTime = DateTime.now();

    if (_state == CircuitState.halfOpen ||
        _consecutiveFailures >= failureThreshold) {
      _state = CircuitState.open;
      AppLogger.instance.error(
        'circuit_breaker_tripped',
        feature: serviceName,
        error: error,
        stackTrace: stack,
        message:
            'Circuit breaker for $serviceName TRIPPED to OPEN after $_consecutiveFailures failure(s). Cooldown: ${resetTimeout.inSeconds}s.',
      );
    } else {
      AppLogger.instance.warn(
        'circuit_breaker_failure',
        feature: serviceName,
        message:
            'Service $serviceName failed ($_consecutiveFailures/$failureThreshold consecutive failures).',
      );
    }
    notifyListeners();
  }

  /// Manually resets circuit breaker back to closed state.
  void reset() {
    _consecutiveFailures = 0;
    _lastFailureTime = null;
    _state = CircuitState.closed;
    notifyListeners();
  }
}
