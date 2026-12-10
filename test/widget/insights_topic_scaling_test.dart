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

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Scout Probe'),
        300,
        scrollable: scrollable,
      );
      await tester.scrollUntilVisible(
        find.text('Interplanetary Voyager'),
        200,
        scrollable: scrollable,
      );
      await tester.pump();

      expect(find.text('3d'), findsOneWidget);
      expect(find.text('Scout Probe'), findsOneWidget);
      expect(find.text('7d'), findsOneWidget);
      expect(find.text('Orbital Shuttle'), findsOneWidget);
      expect(find.text('14d'), findsOneWidget);
      expect(find.text('Solar Cruiser'), findsOneWidget);
      expect(find.text('30d'), findsOneWidget);
      expect(find.text('Station Alpha'), findsOneWidget);
      expect(find.text('60d'), findsOneWidget);
      expect(find.text('Interplanetary Voyager'), findsOneWidget);
      expect(find.text('9 / 14 days'), findsOneWidget);
      expect(find.text('9 / 30 days'), findsOneWidget);
      expect(find.text('9 / 60 days'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets(
        'displays Weakest topics, Suggested next, and This week vs last week comparison',
        (tester) async {
      final coachDb = AppDatabase.forTesting(NativeDatabase.memory());
      // Use fixed Wednesday this week (Nov 25, 2026) and last week (Nov 18, 2026)
      // relative to DateTime.now() so calendar week counts are deterministic
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day, 12, 0);
      final thisMonday = today.subtract(Duration(days: now.weekday - 1));
      final lastMonday = thisMonday.subtract(const Duration(days: 7));

      await coachDb.batch((batch) {
        batch.insertAll(coachDb.activities, [
          ActivitiesCompanion.insert(
            id: 'c1',
            title: 'Two Sum',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            completionDate: thisMonday,
          ),
          ActivitiesCompanion.insert(
            id: 'c2',
            title: '3Sum',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Medium',
            completionDate: today,
          ),
          ActivitiesCompanion.insert(
            id: 'c3',
            title: 'Climbing Stairs',
            platform: 'LeetCode',
            topic: 'Dynamic Programming',
            difficulty: 'Easy',
            completionDate: lastMonday,
          ),
        ]);
      });
      addTearDown(coachDb.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(coachDb),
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
        find.text('Weekly activity'),
        200,
        scrollable: scrollable,
      );
      await tester.pump();

      expect(find.text('Weekly activity'), findsOneWidget);
      expect(find.text('+1 vs last week'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Suggested next'),
        200,
        scrollable: scrollable,
      );
      await tester.pump();

      expect(find.text('Weakest topics'), findsOneWidget);
      expect(find.text('Suggested next'), findsOneWidget);
      expect(
        find.textContaining('Practice 1 Dynamic Programming problem next'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
