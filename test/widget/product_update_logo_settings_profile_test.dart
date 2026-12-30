import 'dart:convert';
import 'dart:io';

import 'package:codeorbit/app/router.dart';
import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/profile_photo_service.dart';
import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/core/widgets/app_logo.dart';
import 'package:codeorbit/core/widgets/user_avatar.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:codeorbit/features/integrations/presentation/connected_accounts_screen.dart';
import 'package:codeorbit/features/onboarding/presentation/onboarding_screen.dart';
import 'package:codeorbit/features/settings/presentation/edit_profile_screen.dart';
import 'package:codeorbit/features/settings/presentation/settings_screen.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProfilePhotoService extends ProfilePhotoService {
  _FakeProfilePhotoService({
    this.cameraAvailable = true,
    this.galleryResult,
    this.cameraResult,
  });

  final bool cameraAvailable;
  final ProfilePhotoPickResult? galleryResult;
  final ProfilePhotoPickResult? cameraResult;
  final List<String> deletedPaths = [];

  @override
  Future<bool> isCameraAvailable() async => cameraAvailable;

  @override
  Future<ProfilePhotoPickResult> pickFromGallery() async =>
      galleryResult ?? const ProfilePhotoPickResult(cancelled: true);

  @override
  Future<ProfilePhotoPickResult> takePhoto() async =>
      cameraResult ?? const ProfilePhotoPickResult(cancelled: true);

  @override
  Future<void> deleteLocalPhoto(String? path) async {
    if (path != null && path.isNotEmpty) {
      deletedPaths.add(path);
      final file = File(path);
      if (file.existsSync()) {
        file.deleteSync();
      }
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Valid 1x1 transparent PNG bytes for FileImage tests without crashing decoding.
  final valid1x1PngBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFBQIAX8jx0gAAAABJRU5ErkJggg==',
  );

  group('Product Update: Transparent AppLogo & Global Reuse', () {
    test('transparent PNG brand asset exists with valid PNG RGBA header', () {
      final pngFile = File('assets/logo/codeorbit_official_logo.png');
      expect(pngFile.existsSync(), isTrue);
      final bytes = pngFile.readAsBytesSync();
      expect(bytes.length, greaterThan(100));
      // PNG magic header
      expect(bytes.sublist(0, 8), [137, 80, 78, 71, 13, 10, 26, 10]);
      // Color type at byte 25 inside IHDR chunk == 6 (RGBA with alpha channel)
      expect(bytes[25], 6);
    });

    testWidgets(
        'AppLogo uses BoxFit.contain without opaque black box on Dashboard & Onboarding',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            backgroundColor: Color(0xFF101216),
            body: Column(
              children: [
                DashboardHeader(currentStreak: 7),
                AppLogo(size: 72),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final images = tester.widgetList<Image>(find.byType(Image)).toList();
      expect(images.length, 2);
      for (final img in images) {
        expect(img.fit, BoxFit.contain);
      }

      // Verify DashboardHeader uses 44dp AppLogo and Onboarding uses >= 68dp
      expect(tester.getSize(find.byType(AppLogo).first).width, 44);
      expect(tester.getSize(find.byType(AppLogo).last).width, 72);

      // Verify Onboarding Step 1 uses AppLogo(size: 72)
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const OnboardingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppLogo), findsOneWidget);
      expect(tester.getSize(find.byType(AppLogo)).width, 72);
    });
  });

  group(
      'Product Update: Settings Restructuring & Centralized Platform Accounts',
      () {
    late AppDatabase db;

    setUp(() {
      SharedPreferences.setMockInitialValues({
        'profile_display_name': 'Kamalesh',
        'profile_username': 'kamal_dev',
        'profile_bio': 'Tracking DSA daily',
      });
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
        'Settings hides inline Connected Platforms, displays Profile Summary, and navigates to Platform Accounts with real DB count',
        (tester) async {
      await db.connectedAccountDao.upsertAccount(
        ConnectedAccountsCompanion.insert(
          id: 'leetcode',
          platform: 'leetcode',
          username: 'kamalesh57',
          mode: const Value('authenticated'),
          status: const Value('connected'),
        ),
      );
      await db.connectedAccountDao.upsertAccount(
        ConnectedAccountsCompanion.insert(
          id: 'codeforces',
          platform: 'codeforces',
          username: 'kamal_cf',
          mode: const Value('public'),
          status: const Value('synced'),
        ),
      );

      final router = GoRouter(
        initialLocation: '/settings',
        routes: [
          GoRoute(
            path: '/settings',
            builder: (_, __) => const SettingsScreen(),
          ),
          GoRoute(
            path: '/settings/connected-accounts',
            builder: (_, __) => const ConnectedAccountsScreen(),
          ),
          GoRoute(
            path: '/settings/profile',
            builder: (_, __) => const EditProfileScreen(),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.binding.setSurfaceSize(const Size(412, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp.router(
            theme: AppTheme.darkTheme,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Connected Platforms card must NOT exist on Settings home
      expect(find.text('Platforms & Accounts'), findsNothing);

      // Profile summary shows name, @username, bio, and View and edit profile
      expect(find.text('Kamalesh'), findsOneWidget);
      expect(find.text('@kamal_dev'), findsOneWidget);
      expect(find.text('Tracking DSA daily'), findsOneWidget);
      expect(find.text('View and edit profile'), findsOneWidget);

      // Account & Integrations -> Platform Accounts shows real count (2 connected)
      await tester.scrollUntilVisible(find.text('Platform Accounts'), 200);
      await tester.pumpAndSettle();
      expect(find.text('Platform Accounts'), findsOneWidget);
      expect(
          find.text('Manage your connected coding platforms.'), findsOneWidget);
      expect(find.text('2 connected'), findsOneWidget);

      // Tap Platform Accounts opens centralized screen
      await tester.tap(find.text('Platform Accounts'));
      await tester.pumpAndSettle();
      expect(find.text('Connected Platforms'), findsOneWidget);
      expect(find.text('@kamalesh57'), findsOneWidget);
      expect(find.text('@kamal_cf'), findsOneWidget);

      // Verify exact Disconnect confirmation copy & non-destructive default
      await tester.tap(find.byTooltip('Disconnect').first);
      await tester.pumpAndSettle();
      expect(find.text('Disconnect this platform?'), findsOneWidget);
      expect(
        find.text(
          'Your existing imported solves and local practice history will remain on this device. Future synchronization for this account will stop.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Dispose widget tree cleanly before Drift db.close()
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('Product Update: Advanced Editable Profile & Photo Persistence', () {
    test('UserProfile field validation & initials fallback work safely', () {
      expect(UserProfile.validateDisplayName(''), isNotNull);
      expect(UserProfile.validateDisplayName('  '), isNotNull);
      expect(UserProfile.validateDisplayName('A'), isNull);
      expect(UserProfile.validateDisplayName('தமிழ் User'), isNull);
      expect(UserProfile.validateDisplayName('X' * 31), isNotNull);

      expect(UserProfile.validateUsername(''), isNull);
      expect(UserProfile.validateUsername('@ok_user-1'), isNull);
      expect(UserProfile.validateUsername('a'), isNotNull);
      expect(UserProfile.validateUsername('bad handle!'), isNotNull);

      expect(UserProfile.validateBio('Short bio'), isNull);
      expect(UserProfile.validateBio('B' * 161), isNotNull);

      expect(const UserProfile(displayName: '').initials, 'CO');
      expect(const UserProfile(displayName: '', username: 'dev').initials, 'D');
      expect(const UserProfile(displayName: 'Ada Lovelace').initials, 'AL');
    });

    testWidgets(
        'UserAvatar falls back to initials when photo is absent or file is missing',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: UserAvatar(
              initials: 'AL',
              photoPath: '/nonexistent/path/missing.jpg',
              size: 72,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('AL'), findsOneWidget);
      expect(find.byIcon(Icons.broken_image), findsNothing);
    });

    testWidgets(
        'EditProfileScreen saves fields + photo, confirms unsaved changes, and leaves external accounts intact',
        (tester) async {
      final tempDir =
          Directory.systemTemp.createTempSync('codeorbit_avatar_test_');
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });

      final oldPhoto = File('${tempDir.path}/old_avatar.png')
        ..writeAsBytesSync(valid1x1PngBytes);
      final newPhoto = File('${tempDir.path}/new_avatar.png')
        ..writeAsBytesSync(valid1x1PngBytes);

      SharedPreferences.setMockInitialValues({
        'profile_display_name': 'Initial User',
        'profile_photo_path': oldPhoto.path,
      });

      final cameraPhoto = File('${tempDir.path}/cam_avatar.png')
        ..writeAsBytesSync(valid1x1PngBytes);
      final fakePhotoService = _FakeProfilePhotoService(
        cameraAvailable: true,
        galleryResult: ProfilePhotoPickResult(path: newPhoto.path),
        cameraResult: ProfilePhotoPickResult(path: cameraPhoto.path),
      );

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.connectedAccountDao.upsertAccount(
        ConnectedAccountsCompanion.insert(
          id: 'leetcode',
          platform: 'leetcode',
          username: 'real_lc_handle',
          mode: const Value('authenticated'),
          status: const Value('connected'),
        ),
      );

      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            profilePhotoServiceProvider.overrideWithValue(fakePhotoService),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<bool>(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        );
                      },
                      child: const Text('Open Editor'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Editor'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Profile'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Cancel without edits closes cleanly with no confirmation dialog
      await tester.ensureVisible(find.text('Cancel'));
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Discard changes?'), findsNothing);
      expect(find.text('Open Editor'), findsOneWidget);

      // Re-open editor, change photo, update fields, and verify unsaved discard prompt
      await tester.tap(find.text('Open Editor'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Change Photo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Choose from gallery'), findsOneWidget);
      expect(find.text('Take a photo'), findsOneWidget);
      expect(find.text('Remove photo'), findsOneWidget);
      await tester.tap(find.text('Take a photo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Switch to gallery replacement; unsaved camera capture is cleaned up while saved oldPhoto stays intact
      await tester.tap(find.text('Change Photo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Choose from gallery'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(fakePhotoService.deletedPaths, contains(cameraPhoto.path));
      expect(oldPhoto.existsSync(), isTrue);

      // Edit Display Name, Username, Bio
      final fields = find.byType(TextFormField);
      await tester.ensureVisible(fields.at(0));
      await tester.enterText(fields.at(0), '  Kamal Dev  ');
      await tester.ensureVisible(fields.at(1));
      await tester.enterText(fields.at(1), 'kamal_local');
      await tester.ensureVisible(fields.at(2));
      await tester.enterText(fields.at(2), 'Solving graphs & DP daily.');
      await tester.pump();

      // Cancel with unsaved edits prompts confirmation
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      await tester.ensureVisible(find.text('Cancel'));
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Select Language, Focus, Experience Level
      await tester.ensureVisible(find.text('Python'));
      await tester.tap(find.text('Python'));
      await tester.ensureVisible(find.text('Graphs'));
      await tester.tap(find.text('Graphs'));
      await tester.ensureVisible(find.text('Intermediate'));
      await tester.tap(find.text('Intermediate'));
      await tester.pump();

      // Save Changes persists profile & deletes superseded old photo
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      await tester.ensureVisible(find.text('Save Changes'));
      await tester.tap(find.text('Save Changes'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Profile updated successfully.'), findsOneWidget);
      expect(fakePhotoService.deletedPaths, contains(oldPhoto.path));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('profile_display_name'), 'Kamal Dev');
      expect(prefs.getString('profile_username'), 'kamal_local');
      expect(prefs.getString('profile_bio'), 'Solving graphs & DP daily.');
      expect(prefs.getString('profile_photo_path'), newPhoto.path);
      expect(prefs.getString('profile_primary_language'), 'Python');
      expect(prefs.getString('profile_current_focus'), 'Graphs');
      expect(prefs.getString('profile_experience_level'), 'Intermediate');

      // Reloading a fresh UserProfileNotifier restores all fields + photo
      final reloadedContainer = ProviderContainer(
        overrides: [
          profilePhotoServiceProvider.overrideWithValue(fakePhotoService),
        ],
      );
      addTearDown(reloadedContainer.dispose);
      reloadedContainer.read(userProfileProvider);
      await tester.pump(const Duration(milliseconds: 50));
      final reloaded = reloadedContainer.read(userProfileProvider);
      expect(reloaded.displayName, 'Kamal Dev');
      expect(reloaded.username, 'kamal_local');
      expect(reloaded.photoPath, newPhoto.path);
      expect(reloaded.greetingForHour(9), 'Good morning, Kamal Dev');

      // Verify external LeetCode account handle remained untouched
      final lcAcct =
          await db.connectedAccountDao.getAccountByPlatform('leetcode');
      expect(lcAcct?.username, 'real_lc_handle');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    test('router includes /settings/profile route cleanly', () {
      expect(
        appRouter.configuration.routes.any(
          (r) => r is GoRoute && r.path == '/settings/profile',
        ),
        isTrue,
      );
    });
  });
}
