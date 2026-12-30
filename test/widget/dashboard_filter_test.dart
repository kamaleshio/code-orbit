import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/dashboard/presentation/dashboard_screen.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Dashboard Platform Filter Clarity', () {
    late AppDatabase db;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'f1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          source: const Value('leetcode_api'),
          completionDate: DateTime.now(),
        ),
      );
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
        'defaults to All and displays clear active filter label when filtered',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(platformFilterProvider), 'all');
      expect(find.byIcon(Icons.settings_outlined), findsNothing);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Showing: LeetCode only'), findsNothing);

      await tester.ensureVisible(find.text('LeetCode'));
      await tester.pump();
      await tester.tap(find.text('LeetCode'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(container.read(platformFilterProvider), 'leetcode');
      expect(find.text('Showing: LeetCode only'), findsOneWidget);
      expect(find.text('Show All'), findsOneWidget);

      await tester.ensureVisible(find.text('Show All'));
      await tester.pump();
      await tester.tap(find.text('Show All'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(container.read(platformFilterProvider), 'all');
      expect(find.byIcon(Icons.settings_outlined), findsNothing);
      expect(find.text('Showing: LeetCode only'), findsNothing);
    });

    testWidgets(
        'Dashboard renders Log a solve CTA without overlapping bottom items at 320dp',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Log a solve'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Two Sum'),
        300,
        scrollable: scrollable,
      );
      final state = tester.state<ScrollableState>(scrollable);
      state.position.jumpTo(state.position.maxScrollExtent);
      await tester.pump();

      expect(find.text('Two Sum'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Flush Drift's 0ms StreamQueryStore cleanup timer on dispose
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets(
        'Time Spent card is hidden when totalMinutes is 0 and shown when logged',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Best streak'),
        200,
        scrollable: scrollable,
      );
      await tester.pump();

      expect(find.text('Best streak'), findsOneWidget);
      expect(find.text('Total solved'), findsOneWidget);
      expect(find.text('1 Total solved'), findsNothing);
      expect(find.text('Time spent'), findsNothing);

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'timed_1',
          title: 'Binary Search',
          platform: 'LeetCode',
          topic: 'Binary Search',
          difficulty: 'Easy',
          timeSpentMinutes: const Value(45),
          completionDate: DateTime.now(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Time spent'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets(
        'shows All, LeetCode, CodeChef, HackerRank, and Codeforces filters with dynamic counts',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('All'), findsOneWidget);
      expect(find.text('CodeChef'), findsOneWidget);
      expect(find.text('HackerRank'), findsOneWidget);
      expect(find.text('Codeforces'), findsOneWidget);
      expect(find.text('LeetCode'),
          findsOneWidget); // only filter chip when single platform

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'cf_1',
          title: 'Watermelon',
          platform: 'Codeforces',
          topic: 'Math',
          difficulty: 'Easy',
          source: const Value('codeforces_api'),
          completionDate: DateTime.now(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Codeforces'), findsOneWidget);
      expect(find.text('1'), findsAtLeastNWidgets(1));
      await tester.tap(find.text('Codeforces'));
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets(
        'Figma dashboard shows single Log a solve CTA without duplicate Log Now button',
        (tester) async {
      final yesterdayDb = AppDatabase.forTesting(NativeDatabase.memory());
      await yesterdayDb.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'y_1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );
      addTearDown(yesterdayDb.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(yesterdayDb),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Keep Your Orbit Alive!'), findsNothing);
      expect(find.text('Log Now'), findsNothing);
      expect(find.text('Log a solve'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
