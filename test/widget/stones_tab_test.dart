import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/activity/presentation/controllers/activity_controller.dart';
import 'package:codeorbit/features/rewards/presentation/collection_screen.dart';
import 'package:codeorbit/features/stones/domain/stone_models.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Collection > Stones Tab & Detail Sheet (Step 3)', () {
    late AppDatabase db;
    late UndoService undoService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      undoService = UndoService(db);
      await undoService.ensureTombstonesTable();
    });

    tearDown(() async => db.close());

    testWidgets(
        'renders 6 Stone cards, badges row, hidden conditions on Locked, and no overflow at 320px @ 1.3x',
        (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final activity = ActivityEntry(
        id: 'sync-1',
        title: 'Two Sum',
        platform: 'LeetCode',
        topic: 'Array',
        difficulty: 'Hard',
        completionDate: DateTime(2026, 11, 29),
        createdAt: DateTime(2026, 11, 29),
        source: 'synced',
        slug: 'two-sum',
        githubSyncState: 'synced',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            undoServiceProvider.overrideWithValue(undoService),
            allActivitiesStreamProvider
                .overrideWith((ref) => Stream.value([activity])),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
              child: CollectionScreen(),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Stones'), findsOneWidget);
      await tester.ensureVisible(find.text('Stones'));
      await tester.tap(find.text('Stones'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Kernel Stone'), findsOneWidget);
      expect(find.text('Pointer Stone'), findsOneWidget);
      expect(find.text('1 / 25 Hard'), findsOneWidget);

      final stonesScrollable = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Daemon Stone'),
        200,
        scrollable: stonesScrollable,
      );
      expect(find.text('Uptime Stone'), findsOneWidget);
      expect(find.text('Compiler Stone'), findsOneWidget);
      expect(find.text('Daemon Stone'), findsOneWidget);
      expect(find.text('Runtime Stone'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Tap Kernel Stone to verify Detail Sheet & hidden Beta condition
      await tester.scrollUntilVisible(
        find.text('Kernel Stone'),
        -200,
        scrollable: stonesScrollable,
      );
      await tester.tap(find.text('Kernel Stone'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.textContaining(StoneCatalog.kernel.lore), findsOneWidget);
      expect(find.text('Unlock Conditions'), findsOneWidget);
      expect(
        find.textContaining('Classified until Beta stage (60% progress)'),
        findsOneWidget,
      );
      expect(find.textContaining('Buy'), findsNothing);
      expect(tester.takeException(), isNull);

      // Dismiss detail sheet cleanly, scroll back up to Exo-Hand, and tap Uptime socket!
      await tester.ensureVisible(find.text('Close'));
      await tester.tap(find.text('Close'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.scrollUntilVisible(
        find.bySemanticsLabel('Uptime Stone socket, Locked'),
        -250,
        scrollable: stonesScrollable,
      );
      await tester.drag(stonesScrollable, const Offset(0, 120));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Uptime Stone socket, Locked'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.textContaining(StoneCatalog.uptime.lore), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}
