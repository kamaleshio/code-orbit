import 'dart:async';

import 'package:codeorbit/core/utils/retry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RetryHelper', () {
    test('succeeds on first attempt without delay', () async {
      var attempts = 0;
      final result = await RetryHelper.retry<int>(
        action: () async {
          attempts++;
          return 42;
        },
      );

      expect(result, 42);
      expect(attempts, 1);
    });

    test('retries transient failure and succeeds on 2nd attempt', () async {
      var attempts = 0;
      final result = await RetryHelper.retry<String>(
        initialDelay: const Duration(milliseconds: 10),
        action: () async {
          attempts++;
          if (attempts == 1) {
            throw TimeoutException('Transient timeout');
          }
          return 'success';
        },
      );

      expect(result, 'success');
      expect(attempts, 2);
    });

    test('rethrows immediately on non-transient validation error', () async {
      var attempts = 0;
      await expectLater(
        RetryHelper.retry<void>(
          initialDelay: const Duration(milliseconds: 10),
          action: () async {
            attempts++;
            throw ArgumentError('Invalid input');
          },
        ),
        throwsA(isA<ArgumentError>()),
      );

      expect(attempts, 1);
    });

    test('exhausts maxAttempts and throws final error', () async {
      var attempts = 0;
      await expectLater(
        RetryHelper.retry<void>(
          maxAttempts: 3,
          initialDelay: const Duration(milliseconds: 5),
          action: () async {
            attempts++;
            throw Exception('sqlite_busy: database is locked');
          },
        ),
        throwsException,
      );

      expect(attempts, 3);
    });
  });
}
