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

      await tester.tap(find.text('LeetCode'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(container.read(platformFilterProvider), 'leetcode');
      expect(find.text('Showing: LeetCode only'), findsOneWidget);
      expect(find.text('Show All'), findsOneWidget);

      await tester.tap(find.text('Show All'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(container.read(platformFilterProvider), 'all');
      expect(find.text('Showing: LeetCode only'), findsNothing);
    });
  });
}
