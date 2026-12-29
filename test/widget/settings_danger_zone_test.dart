import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/notification_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/widgets/app_button.dart';
import 'package:codeorbit/features/settings/presentation/settings_screen.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopNotificationService extends NotificationService {
  @override
  Future<void> cancelAll() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Settings Danger Zone & ERASE Confirmation', () {
    late AppDatabase db;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'd1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: DateTime.now(),
        ),
      );
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
        'separates Erase All Local Data into Reset & disconnect and requires typing ERASE',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            notificationServiceProvider.overrideWithValue(
              _NoopNotificationService(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Reset & disconnect'),
        300,
        scrollable: scrollable,
      );
      await tester.pump();
      expect(find.text('Reset & disconnect'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Erase All Local Data'),
        150,
        scrollable: scrollable,
      );
      await tester.pump();
      expect(find.text('Erase All Local Data'), findsOneWidget);

      await tester.tap(find.text('Erase All Local Data'));
      await tester.pumpAndSettle();

      expect(find.text('Erase All Local Data?'), findsOneWidget);

      // Erase button disabled until ERASE is typed
      final disabledButton = tester.widget<AppButton>(
        find.ancestor(
          of: find.text('Erase Data'),
          matching: find.byType(AppButton),
        ),
      );
      expect(disabledButton.onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'wrong');
      await tester.pump();
      final stillDisabled = tester.widget<AppButton>(
        find.ancestor(
          of: find.text('Erase Data'),
          matching: find.byType(AppButton),
        ),
      );
      expect(stillDisabled.onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'ERASE');
      await tester.pump();
      final enabledButton = tester.widget<AppButton>(
        find.ancestor(
          of: find.text('Erase Data'),
          matching: find.byType(AppButton),
        ),
      );
      expect(enabledButton.onPressed, isNotNull);

      await tester.tap(find.text('Erase Data'));
      await tester.pumpAndSettle();

      final remaining = await db.activityDao.getAllActivities();
      expect(remaining, isEmpty);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
