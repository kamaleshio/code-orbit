import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/insights/presentation/insights_screen.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Insights Topic Mastery Relative Scaling', () {
    late AppDatabase db;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());

      final now = DateTime.now();
      await db.batch((batch) {
        batch.insertAll(db.activities, [
          for (int i = 0; i < 4; i++)
            ActivitiesCompanion.insert(
              id: 'arr$i',
              title: 'Array Problem $i',
              platform: 'LeetCode',
              topic: 'Array',
              difficulty: 'Easy',
              completionDate: now,
            ),
          for (int i = 0; i < 2; i++)
            ActivitiesCompanion.insert(
              id: 'dp$i',
              title: 'DP Problem $i',
              platform: 'LeetCode',
              topic: 'Dynamic Programming',
              difficulty: 'Medium',
              completionDate: now,
            ),
          ActivitiesCompanion.insert(
            id: 'gr0',
            title: 'Graph Problem 0',
            platform: 'LeetCode',
            topic: 'Graph',
            difficulty: 'Hard',
            completionDate: now,
          ),
        ]);
      });
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
        'Top Practice Topics scales bars relative to top topic count (max = 100%)',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const InsightsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Top Practice Topics'),
        300,
        scrollable: scrollable,
      );
      await tester.pump();

      // Platform Distribution is hidden when only one platform has data;
      // Streak Milestones renders 5 locked progress bars, followed by
      // 3 Top Practice Topics bars: Array (4/4=1.0), DP (2/4=0.5), Graph (1/4=0.25).
      expect(find.text('Platform Distribution'), findsNothing);
      final bars = tester
          .widgetList<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator))
          .toList();
      expect(bars.length, greaterThanOrEqualTo(3));

      final topicBars = bars.sublist(bars.length - 3);
      expect(topicBars[0].value, closeTo(1.0, 0.001));
      expect(topicBars[1].value, closeTo(0.5, 0.001));
      expect(topicBars[2].value, closeTo(0.25, 0.001));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets(
        'Insights Streak Milestones shows shared 3/7/14/30/60 thresholds and progress bars for locked items',
        (tester) async {
      // Seed 9 consecutive days ending today -> bestStreak = 9
      final streakDb = AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.now();
      await streakDb.batch((batch) {
        batch.insertAll(streakDb.activities, [
          for (int i = 0; i < 9; i++)
            ActivitiesCompanion.insert(
              id: 's_$i',
              title: 'Streak Problem $i',
              platform: 'LeetCode',
              topic: 'Array',
              difficulty: 'Easy',
              completionDate: now.subtract(Duration(days: i)),
            ),
        ]);
      });
      addTearDown(streakDb.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(streakDb),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const InsightsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('3d · Scout Probe'), findsOneWidget);
      expect(find.text('7d · Orbital Shuttle'), findsOneWidget);
      expect(find.text('14d · Solar Cruiser'), findsOneWidget);
      expect(find.text('30d · Station Alpha'), findsOneWidget);
      expect(find.text('60d · Interplanetary Voyager'), findsOneWidget);
      expect(find.text('9 / 14 days'), findsOneWidget);
      expect(find.text('9 / 30 days'), findsOneWidget);
      expect(find.text('9 / 60 days'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
