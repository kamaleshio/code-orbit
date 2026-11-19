import 'package:codeorbit/core/utils/action_throttler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ActionThrottler', () {
    late ActionThrottler throttler;

    setUp(() {
      throttler = ActionThrottler(
        defaultCooldown: const Duration(milliseconds: 50),
      );
    });

    test('run executes first call and throttles rapid second call', () {
      var callCount = 0;

      final first = throttler.run('save', () => callCount++);
      final second = throttler.run('save', () => callCount++);

      expect(first, isTrue);
      expect(second, isFalse);
      expect(callCount, equals(1));
    });

    test('run executes again after cooldown expires', () async {
      var callCount = 0;

      throttler.run('save', () => callCount++);
      expect(callCount, equals(1));

      await Future<void>.delayed(const Duration(milliseconds: 60));

      final second = throttler.run('save', () => callCount++);
      expect(second, isTrue);
      expect(callCount, equals(2));
    });

    test('runAsync executes first call and throttles concurrent second call',
        () async {
      var callCount = 0;

      final first = await throttler.runAsync('export', () async {
        callCount++;
      });
      final second = await throttler.runAsync('export', () async {
        callCount++;
      });

      expect(first, isTrue);
      expect(second, isFalse);
      expect(callCount, equals(1));
    });

    test('different keys operate independently', () {
      var actionACount = 0;
      var actionBCount = 0;

      final a1 = throttler.run('actionA', () => actionACount++);
      final b1 = throttler.run('actionB', () => actionBCount++);

      expect(a1, isTrue);
      expect(b1, isTrue);
      expect(actionACount, equals(1));
      expect(actionBCount, equals(1));
    });

    test('reset clears throttling state', () {
      var callCount = 0;

      throttler.run('save', () => callCount++);
      throttler.reset('save');

      final second = throttler.run('save', () => callCount++);
      expect(second, isTrue);
      expect(callCount, equals(2));
    });
  });
}
