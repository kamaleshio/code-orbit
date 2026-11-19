/// Result of a Friday deployment check.
class FridayCheckResult {
  const FridayCheckResult({
    required this.isAllowed,
    required this.reason,
    this.isOverridden = false,
  });

  final bool isAllowed;
  final String reason;
  final bool isOverridden;

  @override
  String toString() => reason;
}

/// Guard preventing risky deployments on Fridays in a configurable time zone.
class FridayGuard {
  const FridayGuard({
    this.timeZoneOffset = const Duration(hours: 5, minutes: 30), // Asia/Kolkata
  });

  /// Configured time zone offset from UTC.
  final Duration timeZoneOffset;

  /// Evaluates whether deployment is permitted at [now] with optional [overrideReason].
  FridayCheckResult checkDeploy({
    DateTime? now,
    String? overrideReason,
  }) {
    final currentUtc = (now ?? DateTime.now()).toUtc();
    final localTime = currentUtc.add(timeZoneOffset);

    final isFriday = localTime.weekday == DateTime.friday;

    if (!isFriday) {
      return const FridayCheckResult(
        isAllowed: true,
        reason: 'Deployment allowed: Target time is not Friday.',
      );
    }

    final trimmedReason = overrideReason?.trim();
    if (trimmedReason != null && trimmedReason.isNotEmpty) {
      return FridayCheckResult(
        isAllowed: true,
        isOverridden: true,
        reason:
            'Friday deployment authorized with written override: "$trimmedReason".',
      );
    }

    return const FridayCheckResult(
      isAllowed: false,
      reason:
          'Deployment BLOCKED: Today is Friday in Asia/Kolkata. '
          'Deploying on Friday is strictly prohibited unless emergency override reason is provided.',
    );
  }
}
