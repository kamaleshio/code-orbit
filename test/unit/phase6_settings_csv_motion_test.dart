import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/motion_policy.dart';
import 'package:codeorbit/core/widgets/orbit_loader.dart';
import 'package:codeorbit/core/widgets/staggered_entrance.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_export_importer.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull, Column;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Phase 6: Settings Cleanup, MotionPolicy & RFC-4180 CSV Export', () {
    test('ignores legacy haptics & orbitRingStyle keys cleanly on startup',
        () async {
      SharedPreferences.setMockInitialValues({
        'profile_orbit_ring_style': 'cosmic',
        'settings_haptics_enabled': false,
        'settings_reduce_motion': true,
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Trigger provider creation so async _load() runs, then await completion
      container.read(userProfileProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final policy = container.read(motionPolicyProvider);
      expect(policy.reduced, isTrue);
      expect(policy.allowContinuousAnimation, isFalse);
      expect(policy.allowParticles, isFalse);
    });

    test('reduceMotion persists across container restarts', () async {
      SharedPreferences.setMockInitialValues({});
      final firstContainer = ProviderContainer();
      await firstContainer
          .read(userProfileProvider.notifier)
          .updateReduceMotion(value: true);
      expect(firstContainer.read(motionPolicyProvider).reduced, isTrue);
      firstContainer.dispose();

      final restartedContainer = ProviderContainer();
      addTearDown(restartedContainer.dispose);
      restartedContainer.read(userProfileProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(restartedContainer.read(motionPolicyProvider).reduced, isTrue);
    });

    testWidgets(
      'MotionPolicyScope toggles OrbitLoader & StaggeredEntrance while keeping button interactions working',
      (tester) async {
        var tapped = 0;

        Widget buildHarness({required bool reduced, required bool osReduced}) {
          return MediaQuery(
            data: MediaQueryData(disableAnimations: osReduced),
            child: MotionPolicyScope(
              policy: MotionPolicy(reduced: reduced),
              child: MaterialApp(
                home: Scaffold(
                  body: Column(
                    children: [
                      const OrbitLoader(size: 32),
                      StaggeredEntrance(
                        index: 1,
                        child: ElevatedButton(
                          onPressed: () => tapped++,
                          child: const Text('Action'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // Motion OFF
        await tester.pumpWidget(buildHarness(reduced: false, osReduced: false));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(find.text('Action'));
        expect(tapped, 1);

        // Motion ON via app preference
        await tester.pumpWidget(buildHarness(reduced: true, osReduced: false));
        await tester.pump();
        await tester.tap(find.text('Action'));
        expect(tapped, 2);
        // Zero TweenAnimationBuilder wrapper inside StaggeredEntrance when reduced
        expect(
          find.descendant(
            of: find.byType(StaggeredEntrance),
            matching: find.byType(TweenAnimationBuilder<double>),
          ),
          findsNothing,
        );

        // Motion ON via OS disableAnimations
        await tester.pumpWidget(buildHarness(reduced: false, osReduced: true));
        await tester.pump();
        expect(
          find.descendant(
            of: find.byType(StaggeredEntrance),
            matching: find.byType(TweenAnimationBuilder<double>),
          ),
          findsNothing,
        );
      },
    );

    test(
      'CSV export reads DB rows, adds UTF-8 BOM, escapes formulas & round-trips tricky RFC-4180 strings with zero secrets',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);

        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'act-csv-1',
            title: 'Two, "Sum"\nLine2',
            platform: 'LeetCode',
            topic: 'Array',
            difficulty: 'Easy',
            completionDate: DateTime.utc(2026, 6, 15, 10, 30),
            externalId: const Value('1'),
            problemUrl: const Value('https://leetcode.com/problems/two-sum/'),
            tags: const Value('["Array","Hash Table"]'),
            language: const Value('python3'),
            solutionCode: const Value('def twoSum(): return [0, 1]'),
            notes: const Value('=HYPERLINK("https://evil.test","click")'),
          ),
        );
        await db.activityDao.insertActivity(
          ActivitiesCompanion.insert(
            id: 'act-csv-2',
            title: 'Plain Prob',
            platform: 'Codeforces',
            topic: 'Math',
            difficulty: 'Medium',
            completionDate: DateTime.utc(2026, 6, 16),
            notes: const Value('+dangerous formula'),
          ),
        );

        final rows = await db.activityDao.getAllActivities();
        final csv = ExportService.buildCsvFromActivities(rows);

        expect(csv.startsWith('\uFEFF'), isTrue);
        expect(csv.contains('\r\n'), isTrue);
        expect(csv.contains('gho_'), isFalse);
        expect(csv.contains('LEETCODE_SESSION'), isFalse);

        final parsed = LeetCodeExportImporter.parseRfc4180Csv(csv);
        expect(parsed, hasLength(3)); // header + 2 rows
        expect(
          parsed.first,
          const [
            'problem_id',
            'title',
            'platform',
            'difficulty',
            'topics',
            'solved_at',
            'has_solution',
            'language',
            'notes',
            'url',
          ],
        );

        final twoSumRow = parsed.firstWhere((r) => r[0] == '1');
        expect(twoSumRow[1], 'Two, "Sum"\nLine2');
        expect(twoSumRow[4], 'Array; Hash Table');
        expect(twoSumRow[5], '2026-06-15T10:30:00.000Z');
        expect(twoSumRow[6], 'true');
        expect(twoSumRow[7], 'python3');
        expect(twoSumRow[8].startsWith("'="), isTrue);
        expect(twoSumRow[9], 'https://leetcode.com/problems/two-sum/');

        final cfRow = parsed.firstWhere((r) => r[0] == 'act-csv-2');
        expect(cfRow[6], 'false');
        expect(cfRow[8].startsWith("'+"), isTrue);
      },
    );
  });
}
