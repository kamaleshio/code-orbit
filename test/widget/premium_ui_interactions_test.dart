import 'dart:async';

import 'package:codeorbit/app/router.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/theme/app_typography.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/widgets/app_card.dart';
import 'package:codeorbit/core/widgets/app_state_view.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/shimmer.dart';
import 'package:codeorbit/core/widgets/skeleton_system.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/count_up_text.dart';
import 'package:codeorbit/features/study_workspace/presentation/controllers/study_workspace_controller.dart';
import 'package:codeorbit/features/study_workspace/presentation/study_workspace_screen.dart';
import 'package:codeorbit/features/study_workspace/presentation/widgets/code_viewer.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _StatefulTabCounter extends StatefulWidget {
  const _StatefulTabCounter({required this.label});

  final String label;

  @override
  State<_StatefulTabCounter> createState() => _StatefulTabCounterState();
}

class _StatefulTabCounterState extends State<_StatefulTabCounter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${widget.label}: $_count'),
            ElevatedButton(
              onPressed: () => setState(() => _count++),
              child: Text('Increment ${widget.label}'),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Skeleton loading system', () {
    testWidgets('renders all primitive and screen-level skeletons cleanly',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: SkeletonPulseScope(
                child: Column(
                  children: [
                    SkeletonContainer(width: 120, height: 18),
                    SizedBox(height: 8),
                    SkeletonText(width: 180, height: 12),
                    SizedBox(height: 8),
                    SkeletonCircle(size: 36),
                    SizedBox(height: 8),
                    SkeletonCard(height: 90),
                    SizedBox(height: 8),
                    SkeletonListItem(),
                    SizedBox(height: 8),
                    SkeletonStatistics(),
                    SizedBox(height: 8),
                    SkeletonChart(),
                    SizedBox(height: 8),
                    SkeletonProfile(),
                    SizedBox(height: 8),
                    SizedBox(height: 480, child: SkeletonDashboard()),
                    SizedBox(height: 8),
                    SizedBox(height: 360, child: ConnectedAccountsSkeleton()),
                    SizedBox(height: 8),
                    SizedBox(height: 320, child: RecentlyDeletedSkeleton()),
                    SizedBox(height: 8),
                    SizedBox(height: 320, child: DiagnosticsSkeleton()),
                    SizedBox(height: 8),
                    SizedBox(height: 360, child: DashboardFullSkeleton()),
                    SizedBox(height: 8),
                    SizedBox(height: 320, child: InsightsFullSkeleton()),
                    SizedBox(height: 8),
                    SizedBox(height: 320, child: HistoryFullSkeleton()),
                    SizedBox(height: 8),
                    SizedBox(height: 280, child: CollectionFullSkeleton()),
                    SizedBox(height: 8),
                    SizedBox(height: 320, child: SettingsFullSkeleton()),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);
      expect(find.byType(SkeletonDashboard), findsOneWidget);
      expect(find.byType(ConnectedAccountsSkeleton), findsOneWidget);
      expect(find.byType(RecentlyDeletedSkeleton), findsOneWidget);
      expect(find.byType(DiagnosticsSkeleton), findsOneWidget);
      expect(find.bySemanticsLabel('Loading content'), findsWidgets);
    });

    testWidgets('stops pulse tickers when MotionPolicy reduced is enabled',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: MotionPolicyScope(
            policy: MotionPolicy(reduced: true),
            child: const Scaffold(
              body: SkeletonPulseScope(
                child: Column(
                  children: [
                    SkeletonContainer(width: 120, height: 14),
                    SkeletonCard(height: 80),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
      expect(find.byType(SkeletonContainer), findsWidgets);
    });
  });

  group('OrbitPullRefreshView behavior', () {
    testWidgets(
        'triggers onRefresh on pull-down and deduplicates concurrent calls',
        (tester) async {
      var calls = 0;
      final gate = Completer<void>();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: OrbitPullRefreshView(
              isRefreshing: false,
              triggerHaptics: false,
              onRefresh: () {
                calls++;
                return gate.future;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120, child: Center(child: Text('Item 1'))),
                ],
              ),
            ),
          ),
        ),
      );

      final indicator =
          tester.widget<RefreshIndicator>(find.byType(RefreshIndicator));
      final f1 = indicator.onRefresh();
      final f2 = indicator.onRefresh();
      final f3 = indicator.onRefresh();
      expect(calls, 1);

      gate.complete();
      await Future.wait([f1, f2, f3]);
      await tester.pump();

      expect(calls, 1);
    });

    testWidgets('shows subtle linear bar when isRefreshing is true',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: OrbitPullRefreshView(
              isRefreshing: true,
              onRefresh: () async {},
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [Text('Cached Content')],
              ),
            ),
          ),
        ),
      );

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Cached Content'), findsOneWidget);
    });
  });

  group('AppStateView presentation system', () {
    testWidgets('renders every AppStateKind cleanly and fires retry action',
        (tester) async {
      var retries = 0;
      for (final kind in AppStateKind.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: AppStateView(
                kind: kind,
                onAction: () => retries++,
                secondaryActionLabel: 'Secondary',
                onSecondaryAction: () {},
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.byType(AppStateView), findsOneWidget);
      }

      final actionFinder = find.text('Done');
      expect(actionFinder, findsOneWidget);
      await tester.tap(actionFinder);
      await tester.pump();
      expect(retries, 1);
    });
  });

  group('ScaffoldWithNavBar PageView horizontal swiping & back navigation', () {
    testWidgets(
        'swipes between tabs, preserves state, syncs bottom bar, handles back to tab 0, and disposes cleanly',
        (tester) async {
      final navigatedTo = <int>[];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: ScaffoldWithNavBar(
            initialIndex: 0,
            onNavigateTab: navigatedTo.add,
            pages: const [
              _StatefulTabCounter(label: 'Tab0'),
              _StatefulTabCounter(label: 'Tab1'),
              _StatefulTabCounter(label: 'Tab2'),
              _StatefulTabCounter(label: 'Tab3'),
              _StatefulTabCounter(label: 'Tab4'),
            ],
          ),
        ),
      );

      // Increment state on Tab 0
      await tester.tap(find.text('Increment Tab0'));
      await tester.pump();
      expect(find.text('Tab0: 1'), findsOneWidget);

      // Swipe horizontally from Tab 0 to Tab 1
      await tester.drag(find.byType(PageView), const Offset(-450, 0));
      await tester.pumpAndSettle();
      expect(find.text('Tab1: 0'), findsOneWidget);
      expect(navigatedTo.last, 1);

      // Tap Settings nav item (index 4)
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Tab4: 0'), findsOneWidget);
      expect(navigatedTo.last, 4);

      // Android back from Tab 4 is intercepted by PopScope (didPop == true)
      // and returns cleanly to Dashboard (index 0).
      final navContext = tester.element(find.byType(Scaffold).last);
      final didPop = await Navigator.of(navContext).maybePop();
      await tester.pumpAndSettle();
      expect(didPop, isTrue);
      expect(find.text('Tab0: 1'), findsOneWidget);
      expect(navigatedTo.last, 0);

      // Clean disposal should not throw
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('Micro & mini interactions and gesture conflict safety', () {
    testWidgets('AppCard supports tap micro-interaction cleanly',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: AppCard(
              onTap: () => tapped = true,
              child: const Text('Interactive Card'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Interactive Card'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('CountUpText jumps directly to target under reduced motion',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: MotionPolicyScope(
            policy: MotionPolicy(reduced: true),
            child: Scaffold(
              body: CountUpText(
                target: 46,
                suffix: ' solved',
                style: AppTypography.bodyMedium,
              ),
            ),
          ),
        ),
      );

      expect(find.text('46 solved'), findsOneWidget);
    });

    testWidgets(
        'CodeViewer copy confirmation transitions icon and clears timer',
        (tester) async {
      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedText = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const Scaffold(
            body: CodeViewer(
              code: 'int twoSum() => 42;',
              language: 'Dart',
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.copy_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(copiedText, 'int twoSum() => 42;');
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1600));
      expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
    });

    testWidgets(
        'StudyWorkspaceScreen disables TabBarView horizontal swipe while Scratchpad drawing tab is active',
        (tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());

      final act = ActivityEntry(
        id: 'act-swipe-test',
        title: 'Two Sum',
        difficulty: 'Easy',
        platform: 'LeetCode',
        problemNumber: '1',
        problemUrl: 'https://leetcode.com/problems/two-sum/',
        completionDate: DateTime.utc(2026, 11, 20),
        topic: 'Array',
        tags: 'Array',
        notes: '',
        solutionCode: 'class Solution {}',
        timeSpentMinutes: null,
        slug: 'two-sum',
        solvedAt: null,
        language: 'Dart',
        runtimeMs: null,
        runtimePercentile: null,
        memoryBytes: null,
        memoryPercentile: null,
        externalId: null,
        githubSyncState: 'pending',
        githubCommitSha: null,
        lastPushedContentHash: null,
        createdAt: DateTime.utc(2026, 11, 20),
        source: 'leetcode',
        githubPath: null,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            activityByIdProvider('act-swipe-test').overrideWith(
              (ref) async => act,
            ),
            problemNoteStreamProvider('act-swipe-test').overrideWith(
              (ref) => Stream.value('notes'),
            ),
            sketchesStreamProvider('two-sum').overrideWith(
              (ref) => Stream.value(const <SketchEntry>[]),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const StudyWorkspaceScreen(activityId: 'act-swipe-test'),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      var tabBarView = tester.widget<TabBarView>(find.byType(TabBarView));
      expect(tabBarView.physics, isA<ClampingScrollPhysics>());

      await tester.tap(find.text('Scratchpad'));
      await tester.pumpAndSettle();

      tabBarView = tester.widget<TabBarView>(find.byType(TabBarView));
      expect(tabBarView.physics, isA<NeverScrollableScrollPhysics>());

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}
