import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/presentation/connected_accounts_screen.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ConnectedAccountsScreen Widget Tests', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    Widget createScreen({List<ConnectedAccountEntry> accounts = const []}) {
      return ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          connectedAccountsStreamProvider.overrideWith(
            (ref) => Stream.value(accounts),
          ),
        ],
        child: const MaterialApp(
          home: ConnectedAccountsScreen(),
        ),
      );
    }

    testWidgets('renders Tier A platforms and Tier B platforms honestly',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createScreen());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Screen Header
      expect(find.text('Connected Accounts'), findsOneWidget);

      // GitHub Target
      expect(find.text('GitHub Repository Target'), findsOneWidget);

      // Platform sync
      expect(find.text('LeetCode'), findsOneWidget);
      expect(find.text('Public Profile'), findsOneWidget);
      expect(find.text('Connect LeetCode'), findsOneWidget);

      expect(find.text('Codeforces'), findsOneWidget);
      expect(find.text('Public Handle'), findsOneWidget);
      expect(find.text('Connect Codeforces'), findsOneWidget);

      // Other platforms
      expect(find.text('HackerRank'), findsOneWidget);
      expect(find.text('CodeChef'), findsOneWidget);
      expect(find.text('GeeksforGeeks'), findsOneWidget);

      // Other platforms must NEVER show 'CONNECTED'
      expect(find.text('CONNECTED'), findsNothing);
      expect(find.text('Log a practice session manually'), findsOneWidget);
    });

    testWidgets('tapping Connect LeetCode opens the connection sheet',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createScreen());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final connectBtn = find.text('Connect LeetCode');
      expect(connectBtn, findsOneWidget);

      await tester.tap(connectBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Connect LeetCode'), findsNWidgets(2));
      expect(find.text('Connect & Import'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      // Close sheet cleanly
      final closeBtn = find.byIcon(Icons.close);
      if (closeBtn.evaluate().isNotEmpty) {
        await tester.tap(closeBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }
    });
  });
}
