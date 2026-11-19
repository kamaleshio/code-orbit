import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Search Debounce & Query Cancellation (Item 15)', () {
    test('debounces search inputs by 300ms', () async {
      final notifier = ActivityFilterNotifier();
      addTearDown(notifier.dispose);

      expect(notifier.state.search, '');

      notifier.setSearch('t');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(notifier.state.search, '');

      notifier.setSearch('tw');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(notifier.state.search, '');

      notifier.setSearch('two');
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(notifier.state.search, '');

      // Wait until the 300ms window finishes from last keystroke
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(notifier.state.search, 'two');
    });

    test('immediate flag bypasses debounce delay', () {
      final notifier = ActivityFilterNotifier();
      addTearDown(notifier.dispose);

      notifier.setSearch('quick', immediate: true);
      expect(notifier.state.search, 'quick');
    });

    test('resetFilters cancels any in-flight debounce timer', () async {
      final notifier = ActivityFilterNotifier();
      addTearDown(notifier.dispose);

      notifier.setSearch('in-flight');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      notifier.resetFilters();
      await Future<void>.delayed(const Duration(milliseconds: 350));

      expect(notifier.state.search, '');
    });
  });
}
