import 'package:codeorbit/core/services/profile_photo_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Immutable user profile representation stored locally on the device.
class UserProfile {
  const UserProfile({
    this.displayName = '',
    this.username = '',
    this.bio = '',
    this.photoPath,
    this.primaryLanguage,
    this.currentFocus,
    this.experienceLevel,
    this.createdAtMs,
    this.updatedAtMs,
    this.weeklyGoal = 5,
    this.themeMode = 'dark',
    this.languageCode = 'en',
    this.reduceMotion = false,
    this.soundEnabled = false,
    this.hasSeenOnboarding = false,
    this.onboardingStep = 0,
    this.profileBannerDismissed = false,
    this.starMapExplainerDismissed = false,
    this.streakFleetExplainerDismissed = false,
  });

  final String displayName;
  final String username;
  final String bio;
  final String? photoPath;
  final String? primaryLanguage;
  final String? currentFocus;
  final String? experienceLevel;
  final int? createdAtMs;
  final int? updatedAtMs;
  final int weeklyGoal;
  final String themeMode; // 'system', 'dark', 'light'
  final String languageCode; // 'en', 'ta'
  final bool reduceMotion;
  final bool soundEnabled;
  final bool hasSeenOnboarding;
  final int onboardingStep;
  final bool profileBannerDismissed;
  final bool starMapExplainerDismissed;
  final bool streakFleetExplainerDismissed;

  static const int maxDisplayNameLength = 30;
  static const int maxUsernameLength = 24;
  static const int maxBioLength = 160;
  static const int maxCustomFocusLength = 40;

  static const List<String> languageOptions = [
    'Python',
    'Java',
    'JavaScript',
    'TypeScript',
    'C',
    'C++',
    'C#',
    'Kotlin',
    'Swift',
    'Go',
    'Rust',
    'Other',
  ];

  static const List<String> focusOptions = [
    'Data Structures',
    'Algorithms',
    'Dynamic Programming',
    'Graphs',
    'Arrays and Strings',
    'Competitive Programming',
    'Interview Preparation',
    'System Design',
    'General Practice',
  ];

  static const List<String> experienceLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  /// Human greeting based on real local time and user's chosen name.
  String greetingForHour(int hour) {
    final timeSalutation = hour >= 5 && hour < 12
        ? 'Good morning'
        : hour >= 12 && hour < 17
            ? 'Good afternoon'
            : hour >= 17 && hour < 22
                ? 'Good evening'
                : 'Good night';
    if (displayName.trim().isEmpty) {
      return timeSalutation;
    }
    return '$timeSalutation, ${displayName.trim()}';
  }

  String get greeting => greetingForHour(DateTime.now().hour);

  /// 1-2 character uppercase initials for avatar circles.
  String get initials {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) {
      final cleanUser = username.trim().replaceFirst(RegExp('^@+'), '');
      if (cleanUser.isNotEmpty) {
        return cleanUser.substring(0, 1).toUpperCase();
      }
      return 'CO';
    }
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts.first.isNotEmpty && parts.last.isNotEmpty) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return trimmed.substring(0, 1).toUpperCase();
  }

  bool get onboardingCompleted => hasSeenOnboarding;

  bool get hasPhoto =>
      ProfilePhotoService.resolveReadableFile(photoPath) != null;

  /// Validates display name: required, 1 to 30 characters, trimmed.
  static String? validateDisplayName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a name (1 to 30 characters)';
    }
    final trimmed = value.trim();
    if (trimmed.length > maxDisplayNameLength) {
      return 'Name must be $maxDisplayNameLength characters or fewer';
    }
    return null;
  }

  static String? validateName(String? value) => validateDisplayName(value);

  /// Validates optional local username (2-24 characters, letters/digits/._-).
  static String? validateUsername(String? value) {
    if (value == null) return null;
    final clean = normalizeUsername(value);
    if (clean.isEmpty) return null;
    if (clean.length < 2 || clean.length > maxUsernameLength) {
      return 'Username must be 2 to $maxUsernameLength characters';
    }
    if (!RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(clean)) {
      return 'Use only letters, numbers, dots, underscores, or hyphens';
    }
    return null;
  }

  /// Validates optional short multiline bio.
  static String? validateBio(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.length > maxBioLength) {
      return 'Bio must be $maxBioLength characters or fewer';
    }
    return null;
  }

  static String normalizeUsername(String raw) =>
      raw.trim().replaceFirst(RegExp('^@+'), '').trim();

  UserProfile copyWith({
    String? displayName,
    String? username,
    String? bio,
    String? photoPath,
    bool clearPhotoPath = false,
    String? primaryLanguage,
    bool clearPrimaryLanguage = false,
    String? currentFocus,
    bool clearCurrentFocus = false,
    String? experienceLevel,
    bool clearExperienceLevel = false,
    int? createdAtMs,
    int? updatedAtMs,
    int? weeklyGoal,
    String? themeMode,
    String? languageCode,
    bool? reduceMotion,
    bool? soundEnabled,
    bool? hasSeenOnboarding,
    int? onboardingStep,
    bool? profileBannerDismissed,
    bool? starMapExplainerDismissed,
    bool? streakFleetExplainerDismissed,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      photoPath: clearPhotoPath ? null : (photoPath ?? this.photoPath),
      primaryLanguage: clearPrimaryLanguage
          ? null
          : (primaryLanguage ?? this.primaryLanguage),
      currentFocus:
          clearCurrentFocus ? null : (currentFocus ?? this.currentFocus),
      experienceLevel: clearExperienceLevel
          ? null
          : (experienceLevel ?? this.experienceLevel),
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      weeklyGoal: weeklyGoal ?? this.weeklyGoal,
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      onboardingStep: onboardingStep ?? this.onboardingStep,
      profileBannerDismissed:
          profileBannerDismissed ?? this.profileBannerDismissed,
      starMapExplainerDismissed:
          starMapExplainerDismissed ?? this.starMapExplainerDismissed,
      streakFleetExplainerDismissed:
          streakFleetExplainerDismissed ?? this.streakFleetExplainerDismissed,
    );
  }
}

/// State notifier managing user profile persistence in SharedPreferences.
class UserProfileNotifier extends StateNotifier<UserProfile> {
  UserProfileNotifier({ProfilePhotoService? photoService})
      : _photoService = photoService ?? ProfilePhotoService(),
        super(const UserProfile()) {
    _load();
  }

  final ProfilePhotoService _photoService;

  static const _kDisplayName = 'profile_display_name';
  static const _kUsername = 'profile_username';
  static const _kBio = 'profile_bio';
  static const _kPhotoPath = 'profile_photo_path';
  static const _kPrimaryLanguage = 'profile_primary_language';
  static const _kCurrentFocus = 'profile_current_focus';
  static const _kExperienceLevel = 'profile_experience_level';
  static const _kCreatedAt = 'profile_created_at_ms';
  static const _kUpdatedAt = 'profile_updated_at_ms';
  static const _kWeeklyGoal = 'weekly_goal';
  static const _kThemeMode = 'settings_theme_mode';
  static const _kLanguageCode = 'settings_language_code';
  static const _kReduceMotion = 'settings_reduce_motion';
  static const _kSoundEnabled = 'settings_sound_enabled';
  static const _kHasSeenOnboarding = 'has_seen_onboarding';
  static const _kOnboardingStep = 'onboarding_step';
  static const _kProfileBannerDismissed = 'profile_banner_dismissed';
  static const _kStarMapExplainerDismissed =
      'collection_star_map_explainer_dismissed';
  static const _kStreakFleetExplainerDismissed =
      'collection_streak_fleet_explainer_dismissed';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedPhotoPath = prefs.getString(_kPhotoPath);
      final validPhotoPath =
          ProfilePhotoService.resolveReadableFile(storedPhotoPath)?.path;
      state = UserProfile(
        displayName: prefs.getString(_kDisplayName) ?? '',
        username: prefs.getString(_kUsername) ?? '',
        bio: prefs.getString(_kBio) ?? '',
        photoPath: validPhotoPath,
        primaryLanguage: _nullIfBlank(prefs.getString(_kPrimaryLanguage)),
        currentFocus: _nullIfBlank(prefs.getString(_kCurrentFocus)),
        experienceLevel: _nullIfBlank(prefs.getString(_kExperienceLevel)),
        createdAtMs: prefs.getInt(_kCreatedAt),
        updatedAtMs: prefs.getInt(_kUpdatedAt),
        weeklyGoal: prefs.getInt(_kWeeklyGoal) ?? 5,
        themeMode: 'dark',
        languageCode: 'en',
        reduceMotion: prefs.getBool(_kReduceMotion) ?? false,
        soundEnabled: prefs.getBool(_kSoundEnabled) ?? false,
        hasSeenOnboarding: prefs.getBool(_kHasSeenOnboarding) ?? false,
        onboardingStep: prefs.getInt(_kOnboardingStep) ?? 0,
        profileBannerDismissed:
            prefs.getBool(_kProfileBannerDismissed) ?? false,
        starMapExplainerDismissed:
            prefs.getBool(_kStarMapExplainerDismissed) ?? false,
        streakFleetExplainerDismissed:
            prefs.getBool(_kStreakFleetExplainerDismissed) ?? false,
      );
    } catch (_) {}
  }

  static String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Future<void> updateDisplayName(String name) async {
    final trimmed = name.trim();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final created = state.createdAtMs ?? nowMs;
    state = state.copyWith(
      displayName: trimmed,
      createdAtMs: created,
      updatedAtMs: nowMs,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kDisplayName, trimmed);
      await prefs.setInt(_kCreatedAt, created);
      await prefs.setInt(_kUpdatedAt, nowMs);
    } catch (_) {}
  }

  Future<void> saveDisplayName(String name) => updateDisplayName(name);

  /// Atomically persists editable personal & coding profile fields and cleans
  /// up obsolete photo files only after persistence succeeds.
  Future<void> updateProfile({
    required String displayName,
    String username = '',
    String bio = '',
    String? photoPath,
    bool removePhoto = false,
    String? primaryLanguage,
    String? currentFocus,
    String? experienceLevel,
  }) async {
    final cleanName = displayName.trim();
    final cleanUser = UserProfile.normalizeUsername(username);
    final cleanBio = bio.trim();
    final cleanLang = _nullIfBlank(primaryLanguage);
    final cleanFocus = _nullIfBlank(currentFocus);
    final cleanLevel = _nullIfBlank(experienceLevel);
    final nextPhoto = removePhoto ? null : _nullIfBlank(photoPath);
    final prevPhoto = state.photoPath;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final created = state.createdAtMs ?? nowMs;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kDisplayName, cleanName);
    await prefs.setString(_kUsername, cleanUser);
    await prefs.setString(_kBio, cleanBio);
    if (nextPhoto == null) {
      await prefs.remove(_kPhotoPath);
    } else {
      await prefs.setString(_kPhotoPath, nextPhoto);
    }
    if (cleanLang == null) {
      await prefs.remove(_kPrimaryLanguage);
    } else {
      await prefs.setString(_kPrimaryLanguage, cleanLang);
    }
    if (cleanFocus == null) {
      await prefs.remove(_kCurrentFocus);
    } else {
      await prefs.setString(_kCurrentFocus, cleanFocus);
    }
    if (cleanLevel == null) {
      await prefs.remove(_kExperienceLevel);
    } else {
      await prefs.setString(_kExperienceLevel, cleanLevel);
    }
    await prefs.setInt(_kCreatedAt, created);
    await prefs.setInt(_kUpdatedAt, nowMs);

    state = state.copyWith(
      displayName: cleanName,
      username: cleanUser,
      bio: cleanBio,
      photoPath: nextPhoto,
      clearPhotoPath: nextPhoto == null,
      primaryLanguage: cleanLang,
      clearPrimaryLanguage: cleanLang == null,
      currentFocus: cleanFocus,
      clearCurrentFocus: cleanFocus == null,
      experienceLevel: cleanLevel,
      clearExperienceLevel: cleanLevel == null,
      createdAtMs: created,
      updatedAtMs: nowMs,
    );

    if (prevPhoto != null && prevPhoto != nextPhoto) {
      await _photoService.deleteLocalPhoto(prevPhoto);
    }
  }

  /// Clears stored profile fields and photo (e.g. during full local wipe).
  Future<void> clearProfile() async {
    final prevPhoto = state.photoPath;
    state = const UserProfile(themeMode: 'dark', languageCode: 'en');
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in const [
        _kDisplayName,
        _kUsername,
        _kBio,
        _kPhotoPath,
        _kPrimaryLanguage,
        _kCurrentFocus,
        _kExperienceLevel,
        _kCreatedAt,
        _kUpdatedAt,
      ]) {
        await prefs.remove(key);
      }
    } catch (_) {}
    if (prevPhoto != null) {
      await _photoService.deleteLocalPhoto(prevPhoto);
    }
  }

  Future<void> updateWeeklyGoal(int goal) async {
    final clamped = goal.clamp(1, 14);
    state = state.copyWith(weeklyGoal: clamped);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kWeeklyGoal, clamped);
    } catch (_) {}
  }

  Future<void> setWeeklyGoal(int goal) => updateWeeklyGoal(goal);

  Future<void> updateThemeMode(String mode) async {
    state = state.copyWith(themeMode: 'dark');
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kThemeMode, 'dark');
    } catch (_) {}
  }

  Future<void> setThemeMode(dynamic mode) async {
    await updateThemeMode('dark');
  }

  Future<void> updateLanguageCode(String code) async {
    state = state.copyWith(languageCode: 'en');
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLanguageCode, 'en');
    } catch (_) {}
  }

  Future<void> updateReduceMotion({required bool value}) async {
    state = state.copyWith(reduceMotion: value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kReduceMotion, value);
    } catch (_) {}
  }

  Future<void> updateSoundEnabled({required bool value}) async {
    state = state.copyWith(soundEnabled: value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kSoundEnabled, value);
    } catch (_) {}
  }

  Future<void> saveOnboardingStep(int step) async {
    state = state.copyWith(onboardingStep: step);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kOnboardingStep, step);
    } catch (_) {}
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(hasSeenOnboarding: true, onboardingStep: 3);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kHasSeenOnboarding, true);
      await prefs.setInt(_kOnboardingStep, 3);
    } catch (_) {}
  }

  Future<void> replaySetup() async {
    state = state.copyWith(onboardingStep: 0);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kOnboardingStep, 0);
    } catch (_) {}
  }

  Future<void> resetOnboarding() => replaySetup();

  Future<void> dismissProfileBanner() async {
    state = state.copyWith(profileBannerDismissed: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kProfileBannerDismissed, true);
    } catch (_) {}
  }

  Future<void> dismissStarMapExplainer() async {
    state = state.copyWith(starMapExplainerDismissed: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kStarMapExplainerDismissed, true);
    } catch (_) {}
  }

  Future<void> dismissStreakFleetExplainer() async {
    state = state.copyWith(streakFleetExplainerDismissed: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kStreakFleetExplainerDismissed, true);
    } catch (_) {}
  }
}

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfile>((ref) {
  return UserProfileNotifier(
    photoService: ref.watch(profilePhotoServiceProvider),
  );
});
