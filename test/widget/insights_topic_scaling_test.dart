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

      // Platform Distribution has 1 LinearProgressIndicator (1.0),
      // followed by 3 Top Practice Topics bars: Array (4/4=1.0), DP (2/4=0.5), Graph (1/4=0.25).
      final bars = tester
          .widgetList<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator))
          .toList();
      expect(bars.length, greaterThanOrEqualTo(4));

      final topicBars = bars.sublist(bars.length - 3);
      expect(topicBars[0].value, closeTo(1.0, 0.001));
      expect(topicBars[1].value, closeTo(0.5, 0.001));
      expect(topicBars[2].value, closeTo(0.25, 0.001));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
