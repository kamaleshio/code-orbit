import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:codeorbit/features/integrations/presentation/controllers/connected_accounts_controller.dart';
import 'package:codeorbit/features/recommendations/domain/daily_recommendation_engine.dart';
import 'package:codeorbit/features/recommendations/presentation/widgets/daily_recommendation_card.dart';
import 'package:codeorbit/main.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockDio extends Mock implements Dio {}

ProblemCatalogEntry _catalogItem({
  required String slug,
  required String title,
  required String difficulty,
  required List<String> topics,
  String frontendId = '1',
}) {
  return ProblemCatalogEntry(
    slug: slug,
    platform: 'LeetCode',
    frontendId: frontendId,
    title: title,
    difficulty: difficulty,
    topicsJson: jsonEncode(topics),
    url: 'https://leetcode.com/problems/$slug/',
    cachedAt: DateTime(2026, 12, 1),
  );
}

ActivityEntry _solve({
  required String id,
  required String slug,
  required String topic,
  required String difficulty,
  required DateTime at,
}) {
  return ActivityEntry(
    id: id,
    title: slug,
    difficulty: difficulty,
    platform: 'LeetCode',
    completionDate: at,
    topic: topic,
    tags: topic,
    slug: slug,
    solvedAt: at,
    createdAt: at,
    source: 'synced',
    githubSyncState: 'pending',
  );
}

void main() {
  const engine = DailyRecommendationEngine();

  group('Phase 9: Daily Recommendation Engine Scoring & Rules', () {
    test('deterministic within same date and varies across different dates',
        () {
      // Equal-scoring candidates (identical metadata & difficulty) only differ by slug tiebreak.
      final catalog = [
        for (var i = 1; i <= 12; i++)
          _catalogItem(
            slug: 'problem-$i',
            title: 'Problem $i',
            difficulty: 'Easy',
            topics: const ['Array'],
            frontendId: '$i',
          ),
      ];

      final day1A = engine.pickDaily(
        catalog: catalog,
        solveHistory: const [],
        recommendationHistory: const [],
        prefs: const RecommendationPreferences(),
        now: DateTime(2026, 12, 10, 9),
      );
      final day1B = engine.pickDaily(
        catalog: catalog,
        solveHistory: const [],
        recommendationHistory: const [],
        prefs: const RecommendationPreferences(),
        now: DateTime(2026, 12, 10, 21),
      );
      expect(day1A, isNotNull);
      expect(day1A!.item.slug, day1B!.item.slug);

      // Verify across several days that the date-seeded tie-break rotates picks.
      final seenAcrossDays = <String>{};
      for (var d = 10; d < 20; d++) {
        final pick = engine.pickDaily(
          catalog: catalog,
          solveHistory: const [],
          recommendationHistory: const [],
          prefs: const RecommendationPreferences(),
          now: DateTime(2026, 12, d, 10),
        );
        if (pick != null) seenAcrossDays.add(pick.item.slug);
      }
      expect(seenAcrossDays.length, greaterThan(1));
    });

    test('prioritizes weakTopicMatch & variety over heavily practiced topics',
        () {
      final now = DateTime(2026, 12, 15);
      final catalog = [
        _catalogItem(
          slug: 'array-easy',
          title: 'Array Warmup',
          difficulty: 'Easy',
          topics: const ['Array'],
          frontendId: '1',
        ),
        _catalogItem(
          slug: 'graph-easy',
          title: 'Graph Traversal',
          difficulty: 'Easy',
          topics: const ['Graph'],
          frontendId: '2',
        ),
      ];

      // User recently solved many Array problems and 0 Graph problems.
      final solves = [
        for (var i = 0; i < 6; i++)
          _solve(
            id: 's$i',
            slug: 'arr-$i',
            topic: 'Array',
            difficulty: 'Easy',
            at: now.subtract(Duration(hours: i + 1)),
          ),
      ];

      final pick = engine.pickDaily(
        catalog: catalog,
        solveHistory: solves,
        recommendationHistory: const [],
        prefs: const RecommendationPreferences(),
        now: now,
      );

      expect(pick?.item.slug, 'graph-easy');
      expect(pick?.breakdown.weakTopicMatch, greaterThan(0.9));
      expect(pick?.breakdown.variety, 1.0);
      expect(pick?.breakdown.reason, contains('Graph'));
    });

    test(
        'honors difficultyFit, preferredTopics, and beginner thin-history default',
        () {
      final catalog = [
        _catalogItem(
          slug: 'dp-hard',
          title: 'DP Hard',
          difficulty: 'Hard',
          topics: const ['Dynamic Programming'],
          frontendId: '10',
        ),
        _catalogItem(
          slug: 'dp-easy',
          title: 'DP Easy',
          difficulty: 'Easy',
          topics: const ['Dynamic Programming'],
          frontendId: '11',
        ),
        _catalogItem(
          slug: 'array-easy',
          title: 'Array Easy',
          difficulty: 'Easy',
          topics: const ['Array'],
          frontendId: '12',
        ),
      ];

      // Thin history (0 solves -> beginner default) + preferredTopic: DP -> picks DP Easy
      final thinPick = engine.pickDaily(
        catalog: catalog,
        solveHistory: const [],
        recommendationHistory: const [],
        prefs: const RecommendationPreferences(
          preferredTopics: ['Dynamic Programming'],
        ),
        now: DateTime(2026, 12, 15),
      );
      expect(thinPick?.item.slug, 'dp-easy');

      // Explicit Hard preference -> picks DP Hard
      final hardPick = engine.pickDaily(
        catalog: catalog,
        solveHistory: const [],
        recommendationHistory: const [],
        prefs: const RecommendationPreferences(
          preferredDifficulty: 'Hard',
          preferredTopics: ['Dynamic Programming'],
          skillLevel: 'advanced',
        ),
        now: DateTime(2026, 12, 15),
      );
      expect(hardPick?.item.slug, 'dp-hard');
    });

    test(
        'excludes solved unless allowRevision and penalizes skips / recent repeats',
        () {
      final now = DateTime(2026, 12, 15);
      final catalog = [
        _catalogItem(
          slug: 'p1',
          title: 'One',
          difficulty: 'Easy',
          topics: const ['Array'],
        ),
        _catalogItem(
          slug: 'p2',
          title: 'Two',
          difficulty: 'Easy',
          topics: const ['String'],
        ),
      ];

      // Solve p1 -> must pick p2
      final afterSolve = engine.pickDaily(
        catalog: catalog,
        solveHistory: [
          _solve(
            id: 's1',
            slug: 'p1',
            topic: 'Array',
            difficulty: 'Easy',
            at: now.subtract(const Duration(days: 2)),
          ),
        ],
        recommendationHistory: const [],
        prefs: const RecommendationPreferences(),
        now: now,
      );
      expect(afterSolve?.item.slug, 'p2');

      // Skip p2 today -> picks nothing if p1 solved & revision off;
      // with allowRevision: true -> falls back to p1.
      final skippedAll = engine.pickDaily(
        catalog: catalog,
        solveHistory: [
          _solve(
            id: 's1',
            slug: 'p1',
            topic: 'Array',
            difficulty: 'Easy',
            at: now.subtract(const Duration(days: 2)),
          ),
        ],
        recommendationHistory: [
          RecommendationHistoryEntry(
            id: 'r1',
            dateKey: '2026-12-15',
            platform: 'LeetCode',
            problemSlug: 'p2',
            action: 'skipped',
            reason: 'test',
            score: 5.0,
            createdAt: now,
          ),
        ],
        prefs: const RecommendationPreferences(allowRevision: true),
        now: now,
      );
      expect(skippedAll?.item.slug, 'p1');
      expect(skippedAll?.alreadySolved, isTrue);
    });
  });

  group('Phase 9: Offline Cache, Real Sync & Dashboard Card Widget', () {
    testWidgets(
        'handles offline empty catalog honestly, syncs from public GraphQL, skips, and marks solved at 320dp @ 1.3x',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(320, 760);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final mockDio = _MockDio();
      when(
        () => mockDio.post<Map<String, dynamic>>(
          '/graphql',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          data: {
            'data': {
              'problemsetQuestionList': {
                'questions': [
                  {
                    'questionFrontendId': '1',
                    'title': 'Two Sum',
                    'titleSlug': 'two-sum',
                    'difficulty': 'Easy',
                    'topicTags': [
                      {'name': 'Array', 'slug': 'array'},
                      {'name': 'Hash Table', 'slug': 'hash-table'},
                    ],
                  },
                  {
                    'questionFrontendId': '200',
                    'title': 'Number of Islands',
                    'titleSlug': 'number-of-islands',
                    'difficulty': 'Medium',
                    'topicTags': [
                      {'name': 'Graph', 'slug': 'graph'},
                    ],
                  },
                ],
              },
            },
          },
          statusCode: 200,
          requestOptions: RequestOptions(path: '/graphql'),
        ),
      );
      final fakeClient = LeetCodePublicClient(dio: mockDio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            leetCodePublicClientProvider.overrideWithValue(fakeClient),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
              child: Scaffold(
                body: SingleChildScrollView(child: DailyRecommendationCard()),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();

      // Empty offline catalog shows honest message & Sync Catalog CTA (zero fake problems)
      expect(find.text('Sync Catalog'), findsOneWidget);

      await tester.tap(find.text('Sync Catalog'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump();

      final renderedTexts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .toList();
      expect(find.text('Sync Catalog'), findsNothing,
          reason: 'Texts rendered: $renderedTexts');
      expect(find.text('1. Two Sum'), findsOneWidget,
          reason: 'Texts rendered: $renderedTexts');
      expect(find.text('LeetCode'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.textContaining('Target:'), findsOneWidget);
      expect(find.textContaining('Reminder:'), findsOneWidget);
      expect(find.textContaining('Why:'), findsOneWidget);
      expect(find.text('Start Practicing'), findsOneWidget);
      expect(find.text('Mark as Solved'), findsNothing);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('View Problem'), findsOneWidget);

      // Skip moves immediately to the second real cached problem
      await tester.tap(find.text('Skip'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();

      expect(find.text('200. Number of Islands'), findsOneWidget);

      // Inserting a legitimate verified solve in DB transitions Daily Focus
      // to Completed automatically without any manual Mark as Solved button.
      await tester.runAsync(
        () => db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'verified-islands-1',
            title: 'Number of Islands',
            platform: 'LeetCode',
            topic: 'Graph',
            difficulty: 'Medium',
            completionDate: DateTime.now(),
            slug: const drift.Value('number-of-islands'),
            source: const drift.Value('synced'),
            externalId: const drift.Value('num-islands-acc-1'),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();

      expect(find.text('200. Number of Islands'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
      await db.close();
      await tester.pump(Duration.zero);
    });
  });
}
