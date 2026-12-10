import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/history/presentation/history_screen.dart';
import 'package:codeorbit/features/history/presentation/widgets/activity_list_tile.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('History Compact Cards & Date Grouping', () {
    late AppDatabase db;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());

      final now = DateTime.now();
      final todayMorning = DateTime(now.year, now.month, now.day, 9, 0);
      final todayEvening = DateTime(now.year, now.month, now.day, 20, 0);
      final yesterday = todayMorning.subtract(const Duration(days: 1));

      await db.batch((batch) {
        batch.insertAll(db.activities, [
          for (int i = 0; i < 4; i++)
            ActivitiesCompanion.insert(
              id: 't$i',
              title: 'Today Problem $i',
              platform: 'LeetCode',
              topic: 'Array',
              difficulty: 'Easy',
              completionDate: i.isEven ? todayEvening : todayMorning,
            ),
          for (int i = 0; i < 4; i++)
            ActivitiesCompanion.insert(
              id: 'y$i',
              title: 'Yesterday Problem $i',
              platform: 'Codeforces',
              topic: 'DP',
              difficulty: 'Medium',
              completionDate: yesterday.add(Duration(minutes: i * 10)),
            ),
        ]);
      });
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
        'groups multiple problems under shared date headers and fits >= 6 cards per screen',
        (tester) async {
      // Standard Pixel_8-like logical viewport (~411x914 dp)
      tester.view.physicalSize = const Size(412, 915);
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
            home: const HistoryScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Single shared monthly header per month card instead of per-card headers
      final monthHeader = DateFormat('MMMM yyyy').format(DateTime.now());
      expect(find.text(monthHeader), findsOneWidget);

      // Count how many ActivityListTile widgets are visible within the viewport
      final visibleTiles = find.byType(ActivityListTile).evaluate().where((e) {
        final box = e.renderObject as RenderBox?;
        if (box == null || !box.hasSize) return false;
        final topLeft = box.localToGlobal(Offset.zero);
        return topLeft.dy + box.size.height <= 915;
      }).toList();

      expect(visibleTiles.length, greaterThanOrEqualTo(6));
      for (final tile in visibleTiles) {
        final box = tile.renderObject;
        if (box is RenderBox) {
          expect(box.size.height, lessThanOrEqualTo(115));
        }
      }

      // Consistent accessible actions on every card (whether URL is present or absent)
      expect(find.bySemanticsLabel('Study'), findsAtLeastNWidgets(6));
      expect(find.bySemanticsLabel('Link'), findsAtLeastNWidgets(6));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets('History renders cleanly at 320dp with consistent card icons',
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
            home: const HistoryScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.bySemanticsLabel('Study'), findsAtLeastNWidgets(1));
      expect(find.bySemanticsLabel('Link'), findsAtLeastNWidgets(1));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
