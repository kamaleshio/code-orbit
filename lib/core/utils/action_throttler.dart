import 'dart:async';
import 'package:flutter/foundation.dart';

/// Throttles rapid, duplicate user actions (e.g., button mashing, rapid double taps)
/// to ensure actions like saving an activity, scheduling notifications, or triggering
/// CSV exports cannot be initiated concurrently or in immediate succession.
class ActionThrottler {
  ActionThrottler({
    this.defaultCooldown = const Duration(milliseconds: 800),
  });

  final Duration defaultCooldown;
  final Map<String, DateTime> _lastRunTimes = {};

  /// Global singleton instance for common UI interactions.
  static final ActionThrottler instance = ActionThrottler();

  /// Attempts to execute [action] if [key] has not been triggered within [cooldown].
  ///
  /// Returns `true` if the action was executed, or `false` if it was throttled.
  bool run(
    String key,
    VoidCallback action, {
    Duration? cooldown,
  }) {
    final now = DateTime.now();
    final lastRun = _lastRunTimes[key];
    final effectiveCooldown = cooldown ?? defaultCooldown;

    if (lastRun != null && now.difference(lastRun) < effectiveCooldown) {
      return false;
    }

    _lastRunTimes[key] = now;
    action();
    return true;
  }

  /// Attempts to execute asynchronous [action] if [key] has not been triggered
  /// within [cooldown].
  ///
  /// Returns `true` if executed, or `false` if throttled.
  Future<bool> runAsync(
    String key,
    Future<void> Function() action, {
    Duration? cooldown,
  }) async {
    final now = DateTime.now();
    final lastRun = _lastRunTimes[key];
    final effectiveCooldown = cooldown ?? defaultCooldown;

    if (lastRun != null && now.difference(lastRun) < effectiveCooldown) {
      return false;
    }

    _lastRunTimes[key] = now;
    await action();
    return true;
  }

  /// Clears throttle timestamps for testing or reset scenarios.
  void reset([String? key]) {
    if (key != null) {
      _lastRunTimes.remove(key);
    } else {
      _lastRunTimes.clear();
    }
  }
}
