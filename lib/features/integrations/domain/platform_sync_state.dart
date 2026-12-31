import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Unified authentication & synchronization lifecycle across all platforms.
enum PlatformSyncLifecycle {
  disconnected,
  authenticating,
  validating,
  connected,
  syncing,
  synced,
  manualOnly,
  authFailed,
  sessionExpired,
  verificationPending,
  partiallySupported,
  networkError,
  rateLimited,
  partialSync,
  syncFailed,
}

/// Capability tier supported by each coding platform integration.
enum PlatformCapabilityTier {
  /// Authorized GitHub OAuth repo sync, offline export, and manual solve tracking (LeetCode).
  fullAuthenticatedAndPublic,

  /// Official public REST API with user stats & solved submission history (Codeforces).
  publicRestApi,

  /// Public profile/stats verification + manual solve logging fallback (CodeChef, HackerRank).
  publicProfileWithManualFallback,
}

/// Normalized account representation bridging DB persistence and UI presentation.
class PlatformAccountEntity {
  const PlatformAccountEntity({
    required this.platform,
    required this.displayName,
    required this.capabilityTier,
    required this.lifecycle,
    this.username,
    this.mode = 'public',
    this.lastSyncAt,
    this.importedCount = 0,
    this.lastSyncAddedCount = 0,
    this.errorCode,
    this.errorMessage,
    this.rating,
    this.rankLabel,
  });

  factory PlatformAccountEntity.fromDb(
    String platform,
    ConnectedAccountEntry? entry, {
    bool isActivelySyncing = false,
    bool isValidating = false,
  }) {
    final normalized = platform.trim().toLowerCase();
    final cap = capabilityFor(normalized);
    final label = displayNameFor(normalized);

    if (entry == null) {
      return PlatformAccountEntity(
        platform: normalized,
        displayName: label,
        capabilityTier: cap,
        lifecycle: isValidating
            ? PlatformSyncLifecycle.validating
            : PlatformSyncLifecycle.disconnected,
      );
    }

    final lifecycle = _resolveLifecycle(
      entry,
      cap: cap,
      isActivelySyncing: isActivelySyncing,
      isValidating: isValidating,
    );

    return PlatformAccountEntity(
      platform: normalized,
      displayName: label,
      capabilityTier: cap,
      lifecycle: lifecycle,
      username: entry.username,
      mode: entry.mode,
      lastSyncAt: entry.lastSyncAt,
      importedCount: entry.importedCount,
      lastSyncAddedCount: entry.lastSyncAddedCount,
      errorCode: entry.lastErrorCode,
      errorMessage: entry.lastErrorMessage,
    );
  }

  final String platform;
  final String displayName;
  final PlatformCapabilityTier capabilityTier;
  final PlatformSyncLifecycle lifecycle;
  final String? username;
  final String mode;
  final DateTime? lastSyncAt;
  final int importedCount;
  final int lastSyncAddedCount;
  final String? errorCode;
  final String? errorMessage;
  final int? rating;
  final String? rankLabel;

  bool get isConnected =>
      username != null &&
      username!.trim().isNotEmpty &&
      lifecycle != PlatformSyncLifecycle.disconnected;

  bool get needsReauth =>
      lifecycle == PlatformSyncLifecycle.sessionExpired ||
      lifecycle == PlatformSyncLifecycle.authFailed;

  bool get isBusy =>
      lifecycle == PlatformSyncLifecycle.authenticating ||
      lifecycle == PlatformSyncLifecycle.validating ||
      lifecycle == PlatformSyncLifecycle.syncing;

  String get statusLabel {
    return switch (lifecycle) {
      PlatformSyncLifecycle.disconnected => 'Not connected',
      PlatformSyncLifecycle.authenticating => 'Authenticating',
      PlatformSyncLifecycle.validating => 'Validating',
      PlatformSyncLifecycle.connected => 'Connected',
      PlatformSyncLifecycle.syncing => 'Syncing',
      PlatformSyncLifecycle.synced => 'Synced',
      PlatformSyncLifecycle.manualOnly => 'Manual tracking',
      PlatformSyncLifecycle.authFailed => 'Reconnect required',
      PlatformSyncLifecycle.sessionExpired => 'Session expired',
      PlatformSyncLifecycle.verificationPending => 'Verification pending',
      PlatformSyncLifecycle.partiallySupported => 'Manual tracking',
      PlatformSyncLifecycle.networkError => 'Sync failed',
      PlatformSyncLifecycle.rateLimited => 'Rate limited',
      PlatformSyncLifecycle.partialSync => 'Partial sync',
      PlatformSyncLifecycle.syncFailed => 'Sync failed',
    };
  }

  IconData get statusIcon {
    return switch (lifecycle) {
      PlatformSyncLifecycle.disconnected => Icons.link_off_rounded,
      PlatformSyncLifecycle.authenticating ||
      PlatformSyncLifecycle.validating ||
      PlatformSyncLifecycle.syncing =>
        Icons.sync_rounded,
      PlatformSyncLifecycle.connected ||
      PlatformSyncLifecycle.synced =>
        Icons.check_circle_outline_rounded,
      PlatformSyncLifecycle.manualOnly ||
      PlatformSyncLifecycle.partiallySupported =>
        Icons.edit_note_rounded,
      PlatformSyncLifecycle.verificationPending ||
      PlatformSyncLifecycle.partialSync ||
      PlatformSyncLifecycle.rateLimited =>
        Icons.hourglass_bottom_rounded,
      PlatformSyncLifecycle.authFailed ||
      PlatformSyncLifecycle.sessionExpired =>
        Icons.lock_clock_outlined,
      PlatformSyncLifecycle.networkError ||
      PlatformSyncLifecycle.syncFailed =>
        Icons.error_outline_rounded,
    };
  }

  Color get statusColor {
    return switch (lifecycle) {
      PlatformSyncLifecycle.disconnected => AppColors.darkTextTertiary,
      PlatformSyncLifecycle.authenticating ||
      PlatformSyncLifecycle.validating ||
      PlatformSyncLifecycle.syncing =>
        AppColors.primary,
      PlatformSyncLifecycle.connected ||
      PlatformSyncLifecycle.synced =>
        AppColors.easy,
      PlatformSyncLifecycle.manualOnly ||
      PlatformSyncLifecycle.verificationPending ||
      PlatformSyncLifecycle.partiallySupported ||
      PlatformSyncLifecycle.partialSync ||
      PlatformSyncLifecycle.rateLimited =>
        AppColors.warning,
      PlatformSyncLifecycle.authFailed ||
      PlatformSyncLifecycle.sessionExpired ||
      PlatformSyncLifecycle.networkError ||
      PlatformSyncLifecycle.syncFailed =>
        AppColors.error,
    };
  }

  String get capabilityNote {
    return switch (capabilityTier) {
      PlatformCapabilityTier.fullAuthenticatedAndPublic =>
        'Syncs LeetCode solutions via authorized GitHub OAuth repository, offline JSON/CSV export, or manual logging.',
      PlatformCapabilityTier.publicRestApi =>
        'Official Codeforces REST API: accepted solves, rating, rank, tags, and dates (source code not exposed publicly).',
      PlatformCapabilityTier.publicProfileWithManualFallback => platform
                  .toLowerCase() ==
              'codechef'
          ? 'Verifies your public CodeChef profile, rating/stars & solved count. Individual problem code sync requires manual logging.'
          : 'Verifies your public HackerRank profile & earned badges. Individual solve history requires manual logging.',
    };
  }

  static PlatformCapabilityTier capabilityFor(String platform) {
    return switch (platform.trim().toLowerCase()) {
      'leetcode' => PlatformCapabilityTier.fullAuthenticatedAndPublic,
      'codeforces' => PlatformCapabilityTier.publicRestApi,
      'codechef' ||
      'hackerrank' =>
        PlatformCapabilityTier.publicProfileWithManualFallback,
      _ => PlatformCapabilityTier.publicProfileWithManualFallback,
    };
  }

  static String displayNameFor(String platform) {
    return switch (platform.trim().toLowerCase()) {
      'leetcode' => 'LeetCode',
      'codechef' => 'CodeChef',
      'hackerrank' => 'HackerRank',
      'codeforces' => 'Codeforces',
      _ => platform,
    };
  }

  static PlatformSyncLifecycle _resolveLifecycle(
    ConnectedAccountEntry entry, {
    required PlatformCapabilityTier cap,
    required bool isActivelySyncing,
    required bool isValidating,
  }) {
    if (isValidating) return PlatformSyncLifecycle.validating;
    if (isActivelySyncing || entry.status == 'syncing') {
      return PlatformSyncLifecycle.syncing;
    }

    final err = entry.lastErrorCode?.toUpperCase();
    if (err == 'SESSION_EXPIRED' || entry.status == 'session_expired') {
      return PlatformSyncLifecycle.sessionExpired;
    }
    if (err == 'AUTH_FAILED' || entry.status == 'auth_failed') {
      return PlatformSyncLifecycle.authFailed;
    }
    if (err == 'RATE_LIMITED' || entry.status == 'rate_limited') {
      return PlatformSyncLifecycle.rateLimited;
    }
    if (err == 'NETWORK_ERROR' || entry.status == 'network_error') {
      return PlatformSyncLifecycle.networkError;
    }
    if (err == 'PARTIAL_SYNC' || entry.status == 'partial_sync') {
      return PlatformSyncLifecycle.partialSync;
    }
    if (err == 'SYNC_FAILED' ||
        entry.status == 'error' ||
        entry.status == 'sync_failed') {
      return PlatformSyncLifecycle.syncFailed;
    }
    if (entry.status == 'verification_pending') {
      return PlatformSyncLifecycle.verificationPending;
    }
    if (entry.status == 'disconnected') {
      return PlatformSyncLifecycle.disconnected;
    }
    if (entry.mode.toLowerCase() == 'manual_only') {
      return PlatformSyncLifecycle.manualOnly;
    }
    if (entry.mode == 'partial' ||
        entry.status == 'partially_supported' ||
        (cap == PlatformCapabilityTier.publicProfileWithManualFallback &&
            entry.mode != 'manual_only')) {
      return entry.lastSyncAt != null
          ? PlatformSyncLifecycle.partiallySupported
          : PlatformSyncLifecycle.connected;
    }
    if (entry.lastSyncAt != null && entry.status == 'synced') {
      return PlatformSyncLifecycle.synced;
    }
    if (entry.status == 'connected' || entry.status == 'synced') {
      return entry.lastSyncAt != null
          ? PlatformSyncLifecycle.synced
          : PlatformSyncLifecycle.connected;
    }
    return PlatformSyncLifecycle.connected;
  }
}
