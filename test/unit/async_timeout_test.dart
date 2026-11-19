import 'package:codeorbit/core/utils/async_timeout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AsyncTimeout', () {
    test('completes normally when action finishes before timeout', () async {
      final result = await AsyncTimeout.run(
        action: () async => 'success',
        timeout: const Duration(seconds: 1),
        operationName: 'quick_operation',
      );

      expect(result, equals('success'));
    });

    test('throws OperationTimeoutException when action exceeds timeout',
        () async {
      expect(
        () => AsyncTimeout.run(
          action: () async {
            await Future<void>.delayed(const Duration(milliseconds: 50));
            return 'late';
          },
          timeout: const Duration(milliseconds: 10),
          operationName: 'slow_operation',
        ),
        throwsA(isA<OperationTimeoutException>()),
      );
    });

    test('returns onTimeout fallback when action exceeds timeout', () async {
      final result = await AsyncTimeout.run(
        action: () async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          return 'late';
        },
        timeout: const Duration(milliseconds: 10),
        operationName: 'fallback_operation',
        onTimeout: () => 'fallback_value',
      );

      expect(result, equals('fallback_value'));
    });
  });
}
