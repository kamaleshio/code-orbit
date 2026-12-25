import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/legal/services/consent_service.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// Supported user-selectable frequencies for automated motivation reminders.
enum MotivationFrequency {
  every1Hour('every_1_hour', 'Every 1 hour', Duration(hours: 1)),
  every2Hours('every_2_hours', 'Every 2 hours', Duration(hours: 2)),
  onceDaily('once_daily', 'Once daily', Duration(hours: 24)),
  disabled('disabled', 'Disabled', null);

  const MotivationFrequency(this.storageKey, this.label, this.interval);

  final String storageKey;
  final String label;
  final Duration? interval;

  static MotivationFrequency fromStorageKey(String? raw) {
    for (final value in MotivationFrequency.values) {
      if (value.storageKey == raw) return value;
    }
    return MotivationFrequency.every2Hours;
  }
}

/// Canonical domain snapshot of reminder & motivation settings persisted in SQLite.
class ReminderPreferencesModel {
  const ReminderPreferencesModel({
    this.dailyFocusEnabled = true,
    this.dailyFocusHour = 9,
    this.dailyFocusMinute = 0,
    this.motivationEnabled = true,
    this.motivationFrequency = MotivationFrequency.every2Hours,
    this.quietHoursEnabled = true,
    this.quietStartHour = 22,
    this.quietStartMinute = 0,
    this.quietEndHour = 7,
    this.quietEndMinute = 0,
    this.smsEnabled = false,
    this.smsConsentGranted = false,
    this.smsPhoneNumber,
    this.timezoneName = 'UTC',
    this.lastMotivationIndex = 0,
    this.lastDailyScheduledAt,
    this.lastMotivationScheduledAt,
  });

  factory ReminderPreferencesModel.fromEntry(ReminderPreferenceEntry? entry) {
    if (entry == null) return const ReminderPreferencesModel();
    final parsedFreq =
        MotivationFrequency.fromStorageKey(entry.motivationFrequency);
    return ReminderPreferencesModel(
      dailyFocusEnabled: entry.dailyFocusEnabled,
      dailyFocusHour: entry.dailyFocusHour.clamp(0, 23),
      dailyFocusMinute: entry.dailyFocusMinute.clamp(0, 59),
      motivationEnabled:
          entry.motivationEnabled && parsedFreq != MotivationFrequency.disabled,
      motivationFrequency: parsedFreq,
      quietHoursEnabled: entry.quietHoursEnabled,
      quietStartHour: entry.quietStartHour.clamp(0, 23),
      quietStartMinute: entry.quietStartMinute.clamp(0, 59),
      quietEndHour: entry.quietEndHour.clamp(0, 23),
      quietEndMinute: entry.quietEndMinute.clamp(0, 59),
      smsEnabled: entry.smsEnabled,
      smsConsentGranted: entry.smsConsentGranted,
      smsPhoneNumber: entry.smsPhoneNumber,
      timezoneName: entry.timezoneName,
      lastMotivationIndex: entry.lastMotivationIndex,
      lastDailyScheduledAt: entry.lastDailyScheduledAt,
      lastMotivationScheduledAt: entry.lastMotivationScheduledAt,
    );
  }

  final bool dailyFocusEnabled;
  final int dailyFocusHour;
  final int dailyFocusMinute;
  final bool motivationEnabled;
  final MotivationFrequency motivationFrequency;
  final bool quietHoursEnabled;
  final int quietStartHour;
  final int quietStartMinute;
  final int quietEndHour;
  final int quietEndMinute;
  final bool smsEnabled;
  final bool smsConsentGranted;
  final String? smsPhoneNumber;
  final String timezoneName;
  final int lastMotivationIndex;
  final DateTime? lastDailyScheduledAt;
  final DateTime? lastMotivationScheduledAt;

  MotivationFrequency get effectiveMotivationFrequency =>
      motivationEnabled ? motivationFrequency : MotivationFrequency.disabled;

  static String formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final displayMin = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMin $period';
  }

  String get formattedDailyTime => formatTime(dailyFocusHour, dailyFocusMinute);

  String get formattedQuietWindow =>
      '${formatTime(quietStartHour, quietStartMinute)} – ${formatTime(quietEndHour, quietEndMinute)}';

  String get motivationSummary {
    if (!motivationEnabled ||
        motivationFrequency == MotivationFrequency.disabled) {
      return 'Disabled';
    }
    return motivationFrequency.label;
  }

  ReminderPreferencesModel copyWith({
    bool? dailyFocusEnabled,
    int? dailyFocusHour,
    int? dailyFocusMinute,
    bool? motivationEnabled,
    MotivationFrequency? motivationFrequency,
    bool? quietHoursEnabled,
    int? quietStartHour,
    int? quietStartMinute,
    int? quietEndHour,
    int? quietEndMinute,
    bool? smsEnabled,
    bool? smsConsentGranted,
    String? smsPhoneNumber,
    bool clearSmsPhoneNumber = false,
    String? timezoneName,
    int? lastMotivationIndex,
    DateTime? lastDailyScheduledAt,
    DateTime? lastMotivationScheduledAt,
  }) {
    return ReminderPreferencesModel(
      dailyFocusEnabled: dailyFocusEnabled ?? this.dailyFocusEnabled,
      dailyFocusHour: dailyFocusHour ?? this.dailyFocusHour,
      dailyFocusMinute: dailyFocusMinute ?? this.dailyFocusMinute,
      motivationEnabled: motivationEnabled ?? this.motivationEnabled,
      motivationFrequency: motivationFrequency ?? this.motivationFrequency,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStartHour: quietStartHour ?? this.quietStartHour,
      quietStartMinute: quietStartMinute ?? this.quietStartMinute,
      quietEndHour: quietEndHour ?? this.quietEndHour,
      quietEndMinute: quietEndMinute ?? this.quietEndMinute,
      smsEnabled: smsEnabled ?? this.smsEnabled,
      smsConsentGranted: smsConsentGranted ?? this.smsConsentGranted,
      smsPhoneNumber:
          clearSmsPhoneNumber ? null : (smsPhoneNumber ?? this.smsPhoneNumber),
      timezoneName: timezoneName ?? this.timezoneName,
      lastMotivationIndex: lastMotivationIndex ?? this.lastMotivationIndex,
      lastDailyScheduledAt: lastDailyScheduledAt ?? this.lastDailyScheduledAt,
      lastMotivationScheduledAt:
          lastMotivationScheduledAt ?? this.lastMotivationScheduledAt,
    );
  }
}

/// Drift-backed repository persisting Daily Focus & Motivation reminder preferences,
/// while storing phone-number PII exclusively in [SecureStore] (never plaintext SQLite).
class ReminderPreferencesRepository {
  ReminderPreferencesRepository(this._db, {SecureStore? secureStore})
      : _secureStore = secureStore ?? SecureStore();

  final AppDatabase _db;
  final SecureStore _secureStore;
  static const _uuid = Uuid();
  static const String defaultId = 'default';
  String? _inMemoryPhoneFallback;
  bool _hasLoadedSecurePhone = false;

  Future<String?> _readStoredPhone(ReminderPreferenceEntry? row) async {
    final legacyPhone = row?.smsPhoneNumber?.trim();
    if (_hasLoadedSecurePhone && (legacyPhone == null || legacyPhone.isEmpty)) {
      return _inMemoryPhoneFallback;
    }
    final shouldProbeSecureStore = (row?.smsEnabled ?? false) ||
        (row?.smsConsentGranted ?? false) ||
        (legacyPhone != null && legacyPhone.isNotEmpty);
    if (!shouldProbeSecureStore) {
      _hasLoadedSecurePhone = true;
      return _inMemoryPhoneFallback;
    }

    try {
      var securePhone = await _secureStore
          .getSmsPhoneNumber()
          .timeout(const Duration(milliseconds: 500));
      if ((securePhone == null || securePhone.trim().isEmpty) &&
          legacyPhone != null &&
          legacyPhone.isNotEmpty) {
        await _secureStore
            .saveSmsPhoneNumber(legacyPhone)
            .timeout(const Duration(milliseconds: 500));
        securePhone = legacyPhone;
      }
      if (legacyPhone != null && legacyPhone.isNotEmpty && row != null) {
        await _db.foundationDao.upsertReminderPreferences(
          ReminderPreferencesCompanion(
            id: Value(row.id),
            smsPhoneNumber: const Value(null),
          ),
        );
      }
      _hasLoadedSecurePhone = true;
      if (securePhone != null && securePhone.trim().isNotEmpty) {
        return _inMemoryPhoneFallback = securePhone.trim();
      }
      return _inMemoryPhoneFallback = null;
    } on TimeoutException {
      return _inMemoryPhoneFallback ??
          ((legacyPhone != null && legacyPhone.isNotEmpty)
              ? legacyPhone
              : null);
    } on MissingPluginException {
      _hasLoadedSecurePhone = true;
      return _inMemoryPhoneFallback ??
          ((legacyPhone != null && legacyPhone.isNotEmpty)
              ? legacyPhone
              : null);
    } on PlatformException {
      _hasLoadedSecurePhone = true;
      return _inMemoryPhoneFallback ??
          ((legacyPhone != null && legacyPhone.isNotEmpty)
              ? legacyPhone
              : null);
    }
  }

  Future<void> _writeStoredPhone(String? phoneNumber) async {
    final cleaned = phoneNumber?.trim();
    final nextPhone = (cleaned == null || cleaned.isEmpty) ? null : cleaned;
    final hadPhone = _inMemoryPhoneFallback != null;
    _inMemoryPhoneFallback = nextPhone;
    _hasLoadedSecurePhone = true;

    if (nextPhone == null && !hadPhone) {
      return;
    }
    try {
      if (nextPhone == null) {
        await _secureStore
            .deleteSmsPhoneNumber()
            .timeout(const Duration(milliseconds: 500));
      } else {
        await _secureStore
            .saveSmsPhoneNumber(nextPhone)
            .timeout(const Duration(milliseconds: 500));
      }
    } on TimeoutException {
      // Never block UI or persist phone PII back into plaintext SQLite.
    } on MissingPluginException {
      // Headless VM tests without platform channels keep the phone number
      // solely in memory and never persist it plaintext to SQLite.
    } on PlatformException {
      // Avoid writing sensitive phone numbers back to plaintext SQLite.
    }
  }

  Future<ReminderPreferencesModel> getPreferences() async {
    final row = await _db.foundationDao.getReminderPreferences(id: defaultId);
    final base = ReminderPreferencesModel.fromEntry(row);
    final storedPhone = await _readStoredPhone(row);
    return base.copyWith(
      smsPhoneNumber: storedPhone,
      clearSmsPhoneNumber: storedPhone == null,
    );
  }

  Stream<ReminderPreferencesModel> watchPreferences() {
    return _db.foundationDao
        .watchReminderPreferences(id: defaultId)
        .asyncMap((row) async {
      final base = ReminderPreferencesModel.fromEntry(row);
      final storedPhone = await _readStoredPhone(row);
      return base.copyWith(
        smsPhoneNumber: storedPhone,
        clearSmsPhoneNumber: storedPhone == null,
      );
    });
  }

  Future<ReminderPreferencesModel> savePreferences(
    ReminderPreferencesModel model, {
    bool recordAudit = true,
  }) async {
    final now = DateTime.now().toUtc();
    final effectiveFreq = model.motivationFrequency;
    final effectiveMotivationEnabled = model.motivationEnabled &&
        effectiveFreq != MotivationFrequency.disabled;

    await _writeStoredPhone(model.smsPhoneNumber);

    await _db.foundationDao.upsertReminderPreferences(
      ReminderPreferencesCompanion(
        id: const Value(defaultId),
        dailyFocusEnabled: Value(model.dailyFocusEnabled),
        dailyFocusHour: Value(model.dailyFocusHour.clamp(0, 23)),
        dailyFocusMinute: Value(model.dailyFocusMinute.clamp(0, 59)),
        motivationEnabled: Value(effectiveMotivationEnabled),
        motivationFrequency: Value(effectiveFreq.storageKey),
        quietHoursEnabled: Value(model.quietHoursEnabled),
        quietStartHour: Value(model.quietStartHour.clamp(0, 23)),
        quietStartMinute: Value(model.quietStartMinute.clamp(0, 59)),
        quietEndHour: Value(model.quietEndHour.clamp(0, 23)),
        quietEndMinute: Value(model.quietEndMinute.clamp(0, 59)),
        smsEnabled: Value(model.smsEnabled),
        smsConsentGranted: Value(model.smsConsentGranted),
        // Always scrub/keep plaintext phone PII out of SQLite.
        smsPhoneNumber: const Value(null),
        timezoneName: Value(
          model.timezoneName.trim().isEmpty ? 'UTC' : model.timezoneName.trim(),
        ),
        lastMotivationIndex: Value(model.lastMotivationIndex),
        lastDailyScheduledAt: Value(model.lastDailyScheduledAt),
        lastMotivationScheduledAt: Value(model.lastMotivationScheduledAt),
        updatedAt: Value(now),
      ),
    );

    if (model.dailyFocusEnabled || effectiveMotivationEnabled) {
      try {
        await ConsentService(_db).setOptionalConsent(
          documentType: 'reminders',
          granted: true,
          acceptanceMethod: 'reminder_preferences_saved',
        );
      } catch (_) {}
    }

    if (recordAudit) {
      await _db.foundationDao.insertSecurityAuditEvent(
        id: _uuid.v4(),
        eventType: 'reminder_preferences_updated',
        feature: 'reminders',
        status: 'success',
        metadata: {
          'daily_enabled': model.dailyFocusEnabled,
          'daily_time': model.formattedDailyTime,
          'motivation_enabled': effectiveMotivationEnabled,
          'motivation_frequency': effectiveFreq.storageKey,
          'quiet_hours_enabled': model.quietHoursEnabled,
          'sms_enabled': model.smsEnabled,
        },
      );
    }

    return getPreferences();
  }
}

final reminderPreferencesRepositoryProvider =
    Provider<ReminderPreferencesRepository>((ref) {
  return ReminderPreferencesRepository(ref.watch(databaseProvider));
});

final reminderPreferencesStreamProvider =
    StreamProvider<ReminderPreferencesModel>((ref) {
  return ref.watch(reminderPreferencesRepositoryProvider).watchPreferences();
});
