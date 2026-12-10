import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Immutable user profile representation stored on the device.
class UserProfile {
  const UserProfile({
    this.displayName = '',
    this.weeklyGoal = 3,
    this.orbitRingStyle = 'classic',
    this.themeMode = 'dark',
    this.languageCode = 'en',
    this.reduceMotion = false,
    this.hapticsEnabled = true,
    this.soundEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.reminderEnabled = true,
    this.hasSeenOnboarding = false,
    this.onboardingStep = 0,
    this.profileBannerDismissed = false,
    this.starMapExplainerDismissed = false,
    this.streakFleetExplainerDismissed = false,
  });

  final String displayName;
  final int weeklyGoal;
  final String orbitRingStyle; // 'classic', 'cosmic', 'minimal'
  final String themeMode; // 'system', 'dark', 'light'
  final String languageCode; // 'en', 'ta'
  final bool reduceMotion;
  final bool hapticsEnabled;
  final bool soundEnabled;
  final int reminderHour;
  final int reminderMinute;
  final bool reminderEnabled;
  final bool hasSeenOnboarding;
  final int onboardingStep;
  final bool profileBannerDismissed;
  final bool starMapExplainerDismissed;
  final bool streakFleetExplainerDismissed;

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

  /// 1-2 character initials for avatar circles.
  String get initials {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return 'CO';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts.first.isNotEmpty && parts.last.isNotEmpty) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return trimmed.substring(0, 1).toUpperCase();
  }

  String get ringStyle => orbitRingStyle;
  bool get onboardingCompleted => hasSeenOnboarding;

  /// Validates display name: required, 1 to 30 characters, trimmed.
  static String? validateDisplayName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a name (1 to 30 characters)';
    }
    final trimmed = value.trim();
    if (trimmed.length > 30) {
      return 'Name must be 30 characters or fewer';
    }
    return null;
  }

  static String? validateName(String? value) => validateDisplayName(value);

  UserProfile copyWith({
    String? displayName,
    int? weeklyGoal,
    String? orbitRingStyle,
    String? themeMode,
    String? languageCode,
    bool? reduceMotion,
    bool? hapticsEnabled,
    bool? soundEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? reminderEnabled,
    bool? hasSeenOnboarding,
    int? onboardingStep,
    bool? profileBannerDismissed,
    bool? starMapExplainerDismissed,
    bool? streakFleetExplainerDismissed,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      weeklyGoal: weeklyGoal ?? this.weeklyGoal,
      orbitRingStyle: orbitRingStyle ?? this.orbitRingStyle,
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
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
  UserProfileNotifier() : super(const UserProfile()) {
    _load();
  }

  static const _kDisplayName = 'profile_display_name';
  static const _kWeeklyGoal = 'weekly_goal';
  static const _kOrbitRingStyle = 'profile_orbit_ring_style';
  static const _kThemeMode = 'settings_theme_mode';
  static const _kLanguageCode = 'settings_language_code';
  static const _kReduceMotion = 'settings_reduce_motion';
  static const _kHapticsEnabled = 'settings_haptics_enabled';
  static const _kSoundEnabled = 'settings_sound_enabled';
  static const _kReminderHour = 'reminder_hour';
  static const _kReminderMinute = 'reminder_minute';
  static const _kReminderEnabled = 'reminder_enabled';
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
      state = UserProfile(
        displayName: prefs.getString(_kDisplayName) ?? '',
        weeklyGoal: prefs.getInt(_kWeeklyGoal) ?? 3,
        orbitRingStyle: prefs.getString(_kOrbitRingStyle) ?? 'classic',
        themeMode: prefs.getString(_kThemeMode) ?? 'dark',
        languageCode: prefs.getString(_kLanguageCode) ?? 'en',
        reduceMotion: prefs.getBool(_kReduceMotion) ?? false,
        hapticsEnabled: prefs.getBool(_kHapticsEnabled) ?? true,
        soundEnabled: prefs.getBool(_kSoundEnabled) ?? false,
        reminderHour: prefs.getInt(_kReminderHour) ?? 20,
        reminderMinute: prefs.getInt(_kReminderMinute) ?? 0,
        reminderEnabled: prefs.getBool(_kReminderEnabled) ?? true,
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

  Future<void> updateDisplayName(String name) async {
    final trimmed = name.trim();
    state = state.copyWith(displayName: trimmed);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kDisplayName, trimmed);
    } catch (_) {}
  }

  Future<void> saveDisplayName(String name) => updateDisplayName(name);

  Future<void> updateWeeklyGoal(int goal) async {
    final clamped = goal.clamp(1, 14);
    state = state.copyWith(weeklyGoal: clamped);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kWeeklyGoal, clamped);
    } catch (_) {}
  }

  Future<void> setWeeklyGoal(int goal) => updateWeeklyGoal(goal);

  Future<void> updateOrbitRingStyle(String style) async {
    state = state.copyWith(orbitRingStyle: style);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kOrbitRingStyle, style);
    } catch (_) {}
  }

  Future<void> setRingStyle(String style) => updateOrbitRingStyle(style);

  Future<void> updateThemeMode(String mode) async {
    state = state.copyWith(themeMode: mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kThemeMode, mode);
    } catch (_) {}
  }

  Future<void> setThemeMode(dynamic mode) async {
    final modeStr =
        mode is String ? mode : mode.toString().split('.').last.toLowerCase();
    await updateThemeMode(modeStr);
  }

  Future<void> updateLanguageCode(String code) async {
    final normalized = code == 'ta' ? 'ta' : 'en';
    state = state.copyWith(languageCode: normalized);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLanguageCode, normalized);
    } catch (_) {}
  }

  Future<void> updateReduceMotion({required bool value}) async {
    state = state.copyWith(reduceMotion: value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kReduceMotion, value);
    } catch (_) {}
  }

  Future<void> updateHapticsEnabled({required bool value}) async {
    state = state.copyWith(hapticsEnabled: value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kHapticsEnabled, value);
    } catch (_) {}
  }

  Future<void> updateSoundEnabled({required bool value}) async {
    state = state.copyWith(soundEnabled: value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kSoundEnabled, value);
    } catch (_) {}
  }

  Future<void> updateReminderTime(int hour, int minute) async {
    state = state.copyWith(reminderHour: hour, reminderMinute: minute);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kReminderHour, hour);
      await prefs.setInt(_kReminderMinute, minute);
    } catch (_) {}
  }

  Future<void> updateReminderEnabled({required bool value}) async {
    state = state.copyWith(reminderEnabled: value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kReminderEnabled, value);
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
  return UserProfileNotifier();
});
