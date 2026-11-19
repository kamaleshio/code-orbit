import 'package:codeorbit/core/services/circuit_breaker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CircuitBreaker', () {
    late CircuitBreaker breaker;

    setUp(() {
      breaker = CircuitBreaker(
        serviceName: 'test_service',
        failureThreshold: 3,
        resetTimeout: const Duration(milliseconds: 50),
      );
    });

    test('initial state is closed with 0 failures', () {
      expect(breaker.state, equals(CircuitState.closed));
      expect(breaker.isClosed, isTrue);
      expect(breaker.isOpen, isFalse);
      expect(breaker.isHalfOpen, isFalse);
      expect(breaker.consecutiveFailures, equals(0));
    });

    test('stays closed on successful execution', () async {
      final res = await breaker.execute(() async => 42);
      expect(res, equals(42));
      expect(breaker.isClosed, isTrue);
      expect(breaker.consecutiveFailures, equals(0));
    });

    test('trips to open after reaching failure threshold', () async {
      // 1st failure
      await expectLater(
        () => breaker.execute(() async => throw Exception('error 1')),
        throwsA(isA<Exception>()),
      );
      expect(breaker.isClosed, isTrue);
      expect(breaker.consecutiveFailures, equals(1));

      // 2nd failure
      await expectLater(
        () => breaker.execute(() async => throw Exception('error 2')),
        throwsA(isA<Exception>()),
      );
      expect(breaker.isClosed, isTrue);
      expect(breaker.consecutiveFailures, equals(2));

      // 3rd failure trips the circuit breaker
      await expectLater(
        () => breaker.execute(() async => throw Exception('error 3')),
        throwsA(isA<Exception>()),
      );
      expect(breaker.isOpen, isTrue);
      expect(breaker.consecutiveFailures, equals(3));
    });

    test('rejects execution immediately when open', () async {
      // Trip the breaker
      for (var i = 0; i < 3; i++) {
        try {
          await breaker.execute(() async => throw Exception('fail'));
        } catch (_) {}
      }

      expect(breaker.isOpen, isTrue);

      var downstreamInvoked = false;
      await expectLater(
        () => breaker.execute(() async {
          downstreamInvoked = true;
          return 'ok';
        }),
        throwsA(isA<CircuitBreakerOpenException>()),
      );

      expect(downstreamInvoked, isFalse);
    });

    test('transitions to half-open after reset timeout expires', () async {
      for (var i = 0; i < 3; i++) {
        try {
          await breaker.execute(() async => throw Exception('fail'));
        } catch (_) {}
      }
      expect(breaker.isOpen, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(breaker.state, equals(CircuitState.halfOpen));
      expect(breaker.isHalfOpen, isTrue);
    });

    test('half-open probe success resets state to closed', () async {
      for (var i = 0; i < 3; i++) {
        try {
          await breaker.execute(() async => throw Exception('fail'));
        } catch (_) {}
      }

      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(breaker.isHalfOpen, isTrue);

      // Probe call succeeds
      final result = await breaker.execute(() async => 'recovered');
      expect(result, equals('recovered'));
      expect(breaker.state, equals(CircuitState.closed));
      expect(breaker.consecutiveFailures, equals(0));
    });

    test('half-open probe failure immediately re-trips to open', () async {
      for (var i = 0; i < 3; i++) {
        try {
          await breaker.execute(() async => throw Exception('fail'));
        } catch (_) {}
      }

      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(breaker.isHalfOpen, isTrue);

      // Probe call fails
      await expectLater(
        () => breaker.execute(() async => throw Exception('probe failed')),
        throwsA(isA<Exception>()),
      );

      expect(breaker.state, equals(CircuitState.open));
      expect(breaker.isOpen, isTrue);
    });

    test('manual reset restores closed state', () async {
      for (var i = 0; i < 3; i++) {
        try {
          await breaker.execute(() async => throw Exception('fail'));
        } catch (_) {}
      }
      expect(breaker.isOpen, isTrue);

      breaker.reset();
      expect(breaker.state, equals(CircuitState.closed));
      expect(breaker.consecutiveFailures, equals(0));
    });
  });
}
