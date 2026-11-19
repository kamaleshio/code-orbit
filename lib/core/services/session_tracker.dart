import 'package:shared_preferences/shared_preferences.dart';

/// Immutable snapshot of session statistics.
class SessionStats {
  const SessionStats({
    required this.totalSessions,
    required this.cleanExits,
    required this.crashesDetected,
    required this.crashFreeRate,
  });

  final int totalSessions;
  final int cleanExits;
  final int crashesDetected;
  final double crashFreeRate;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'totalSessions': totalSessions,
        'cleanExits': cleanExits,
        'crashesDetected': crashesDetected,
        'crashFreeRate': crashFreeRate,
      };
}

/// Local offline session and crash-free rate tracker.
class SessionTracker {
  SessionTracker(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyTotalSessions = 'codeorbit_total_sessions';
  static const String _keyCleanExits = 'codeorbit_clean_exits';
  static const String _keyCrashes = 'codeorbit_crashes_detected';
  static const String _keyActive = 'codeorbit_session_active';
  static const String _keyLastStart = 'codeorbit_last_session_start';

  Future<void> startSession() async {
    final wasActive = _prefs.getBool(_keyActive) ?? false;
    var crashes = _prefs.getInt(_keyCrashes) ?? 0;
    if (wasActive) {
      crashes++;
      await _prefs.setInt(_keyCrashes, crashes);
    }

    final total = (_prefs.getInt(_keyTotalSessions) ?? 0) + 1;
    await _prefs.setInt(_keyTotalSessions, total);
    await _prefs.setBool(_keyActive, true);
    await _prefs.setString(_keyLastStart, DateTime.now().toIso8601String());
  }

  Future<void> recordCleanExit() async {
    final clean = (_prefs.getInt(_keyCleanExits) ?? 0) + 1;
    await _prefs.setInt(_keyCleanExits, clean);
    await _prefs.setBool(_keyActive, false);
  }

  Future<void> recordCrash() async {
    final crashes = (_prefs.getInt(_keyCrashes) ?? 0) + 1;
    await _prefs.setInt(_keyCrashes, crashes);
  }

  SessionStats getStats() {
    final total = _prefs.getInt(_keyTotalSessions) ?? 0;
    final clean = _prefs.getInt(_keyCleanExits) ?? 0;
    final crashes = _prefs.getInt(_keyCrashes) ?? 0;

    final double rate;
    if (total <= 0) {
      rate = 100;
    } else {
      final healthySessions = (total - crashes).clamp(0, total);
      rate = double.parse(
        ((healthySessions / total) * 100).toStringAsFixed(1),
      );
    }

    return SessionStats(
      totalSessions: total,
      cleanExits: clean,
      crashesDetected: crashes,
      crashFreeRate: rate,
    );
  }

  Future<void> reset() async {
    await _prefs.remove(_keyTotalSessions);
    await _prefs.remove(_keyCleanExits);
    await _prefs.remove(_keyCrashes);
    await _prefs.remove(_keyActive);
    await _prefs.remove(_keyLastStart);
  }
}
