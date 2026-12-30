import 'dart:convert';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/pdf_report_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/widgets/app_loaders.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/core/widgets/platform_logo.dart';
import 'package:codeorbit/core/widgets/thinking_orb.dart';
import 'package:codeorbit/features/rewards/domain/rewards_catalog.dart';
import 'package:codeorbit/features/rewards/domain/rewards_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PdfReportService offline generation & secret redaction', () {
    test(
        'filters activities cleanly and generates valid %PDF bytes without secrets',
        () async {
      final now = DateTime.now();
      final activities = [
        ActivityEntry(
          id: '1',
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Array',
          difficulty: 'Easy',
          completionDate: now,
          notes: 'Avoid exposing LEETCODE_SESSION=secret_val_123456',
          solutionCode: 'class Solution {}',
          language: 'dart',
          source: 'leetcode',
          githubSyncState: 'none',
          createdAt: now,
        ),
        ActivityEntry(
          id: '2',
          title: 'Watermelon',
          platform: 'Codeforces',
          topic: 'Math',
          difficulty: 'Easy',
          completionDate: now.subtract(const Duration(days: 40)),
          notes: '',
          source: 'codeforces',
          githubSyncState: 'none',
          createdAt: now,
        ),
      ];

      final filtered = PdfReportService.filterActivities(
        activities,
        PdfReportOptions(
          platformFilter: 'leetcode',
          dateStart: now.subtract(const Duration(days: 7)),
          dateEnd: now,
        ),
      );
      expect(filtered.map((e) => e.id), ['1']);

      final bytes = await PdfReportService.buildReportBytes(
        allActivities: activities,
        accounts: const [],
        profile: const UserProfile(displayName: 'Kamalesh', weeklyGoal: 5),
        equippedTitleName: 'Solar Flare',
        options: const PdfReportOptions(
          includeNotes: true,
          includeSourceCode: true,
        ),
      );

      expect(bytes.length, greaterThan(400));
      final header = ascii.decode(bytes.take(5).toList(), allowInvalid: true);
      expect(header, '%PDF-');

      final rawPdfText = latin1.decode(bytes, allowInvalid: true);
      expect(rawPdfText.contains('secret_val_123456'), isFalse);
      expect(rawPdfText.contains('LEETCODE_SESSION='), isFalse);
    });
  });

  group('Title progression & tiers', () {
    test('covers all 6 TitleTier levels with unique IDs and lookup', () {
      final tiers = RewardsCatalog.titles.map((t) => t.tier).toSet();
      expect(tiers, TitleTier.values.toSet());
      final ids = RewardsCatalog.titles.map((t) => t.id).toSet();
      expect(ids.length, RewardsCatalog.titles.length);
      expect(
          RewardsCatalog.titleById('title_pioneer')?.title, 'Orbital Pioneer');
      expect(RewardsCatalog.titleById('nonexistent'), isNull);
    });
  });

  group('ThinkingOrb, 8-Loader widgets, and Brand Logos', () {
    testWidgets(
        'ThinkingOrb renders all 9 states and respects paused/speed/dark',
        (tester) async {
      for (final state in ThinkingOrbState.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: ThinkingOrb(
                  state: state,
                  size: 48,
                  speed: 1.2,
                  dark: true,
                  paused: state == ThinkingOrbState.breathing,
                  label: state.name,
                ),
              ),
            ),
          ),
        );
        expect(find.text(state.name), findsOneWidget);
      }
    });

    testWidgets('Loaders & Official Platform/Brand Logos build cleanly',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CodeOrbitBrandLogo(size: 40),
                  PlatformLogo(platform: 'leetcode'),
                  PlatformLogo(platform: 'codechef'),
                  PlatformLogo(platform: 'hackerrank'),
                  PlatformLogo(platform: 'codeforces'),
                  OrbitSpinnerLoader(label: 'Checking...'),
                  OrbitProgressLoader(
                    message: 'Syncing...',
                    processed: 5,
                    total: 10,
                  ),
                  OrbitPulsePill(label: 'Auto-sync active'),
                  OrbitPaginationFooter(isLoading: true),
                  ThinkingOrbLoader(
                    state: ThinkingOrbState.composing,
                    message: 'Building PDF',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.text('Checking...'), findsOneWidget);
      expect(find.text('5 / 10'), findsOneWidget);
      expect(find.text('Auto-sync active'), findsOneWidget);
      expect(find.text('Loading more solves...'), findsOneWidget);
      expect(find.text('Building PDF'), findsOneWidget);
    });
  });
}
