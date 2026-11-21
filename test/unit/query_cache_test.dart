import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Query & Computation Cache (Item 3)', () {
    test('dashboardStatsProvider computes once per emission and caches result',
        () async {
      DashboardRebuildTracker.reset();

      final streamController =
          StreamController<List<ActivityEntry>>.broadcast();
      addTearDown(streamController.close);

      final container = ProviderContainer(
        overrides: [
          allActivitiesStreamProvider
              .overrideWith((ref) => streamController.stream),
          connectedAccountsStreamProvider
              .overrideWith((ref) => Stream.value([])),
        ],
      );
      addTearDown(container.dispose);

      // Listen to provider so it stays active
      container.listen(dashboardStatsProvider, (_, __) {});

      // Initial read before data arrives
      final initialStats = container.read(dashboardStatsProvider);
      expect(initialStats.totalSolved, 0);

      // Emit first dataset
      final entry1 = ActivityEntry(
        id: '1',
        title: 'Two Sum',
        platform: 'LeetCode',
        topic: 'Array',
        difficulty: 'Easy',
        completionDate: DateTime.now(),
        createdAt: DateTime.now(),
        source: 'manual',
        githubSyncState: 'none',
      );

      streamController.add([entry1]);
      await pumpEventQueue();

      expect(DashboardRebuildTracker.calculationCount, 1);
      final stats1 = container.read(dashboardStatsProvider);
      expect(stats1.totalSolved, 1);

      // Multiple reads from cache should NOT trigger re-calculation
      final statsRead2 = container.read(dashboardStatsProvider);
      final statsRead3 = container.read(dashboardStatsProvider);
      expect(identical(stats1, statsRead2), isTrue);
      expect(identical(stats1, statsRead3), isTrue);
      expect(DashboardRebuildTracker.calculationCount, 1);

      // Emit new data (write happened) -> recalculation executes once
      final entry2 = ActivityEntry(
        id: '2',
        title: 'Add Two Numbers',
        platform: 'LeetCode',
        topic: 'Linked List',
        difficulty: 'Medium',
        completionDate: DateTime.now(),
        createdAt: DateTime.now(),
        source: 'manual',
        githubSyncState: 'none',
      );
      streamController.add([entry1, entry2]);
      await pumpEventQueue();

      expect(DashboardRebuildTracker.calculationCount, 2);
      final stats2 = container.read(dashboardStatsProvider);
      expect(stats2.totalSolved, 2);
    });
  });
}
