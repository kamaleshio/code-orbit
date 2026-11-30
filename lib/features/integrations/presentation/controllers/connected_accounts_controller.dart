import 'dart:async';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_auth_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final leetCodePublicClientProvider = Provider<LeetCodePublicClient>((ref) {
  return LeetCodePublicClient();
});

final leetCodeAuthClientProvider = Provider<LeetCodeAuthClient>((ref) {
  return LeetCodeAuthClient(
      publicClient: ref.watch(leetCodePublicClientProvider));
});

final codeforcesClientProvider = Provider<CodeforcesClient>((ref) {
  return CodeforcesClient();
});

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final db = ref.watch(databaseProvider);
  final leetCode = ref.watch(leetCodePublicClientProvider);
  final leetCodeAuth = ref.watch(leetCodeAuthClientProvider);
  final codeforces = ref.watch(codeforcesClientProvider);
  return SyncEngine(
    db: db,
    leetCodeClient: leetCode,
    leetCodeAuthClient: leetCodeAuth,
    codeforcesClient: codeforces,
    undoService: UndoService(db, ref),
  );
});

final connectedAccountsStreamProvider =
    StreamProvider<List<ConnectedAccountEntry>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.connectedAccountDao.watchAllAccounts();
});

/// Dashboard filter selection: 'all', 'leetcode', 'codeforces', 'manual'.
final platformFilterProvider = StateProvider<String>((ref) => 'all');

/// Tracks actively syncing platforms.
final activeSyncPlatformsProvider = StateProvider<Set<String>>((ref) => {});

const Duration kAutoSyncMinInterval = Duration(minutes: 5);

/// Single-flight coordinator for throttled app-open/resume auto-sync,
/// pull-to-refresh, and Home quick sync actions.
class SyncCoordinator {
  SyncCoordinator(this._ref);

  final Ref _ref;
  static const _prefLastAutoSyncMs = 'auto_sync_last_at_ms';
  Future<void>? _autoSyncInFlight;
  DateTime? _lastAutoSyncAt;

  Future<void> syncIfDue() {
    if (_autoSyncInFlight != null) return _autoSyncInFlight!;
    final job = _syncIfDueInternal().whenComplete(() {
      _autoSyncInFlight = null;
    });
    _autoSyncInFlight = job;
    return job;
  }

  Future<void> _syncIfDueInternal() async {
    final now = DateTime.now();
    if (_lastAutoSyncAt != null &&
        now.difference(_lastAutoSyncAt!) < kAutoSyncMinInterval) {
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastMs = prefs.getInt(_prefLastAutoSyncMs);
      if (lastMs != null) {
        final last = DateTime.fromMillisecondsSinceEpoch(lastMs);
        if (now.difference(last) < kAutoSyncMinInterval) {
          _lastAutoSyncAt = last;
          return;
        }
      }
      final db = _ref.read(databaseProvider);
      final accounts = await db.connectedAccountDao.getAllAccounts();
      if (accounts.isEmpty) return;

      _lastAutoSyncAt = now;
      await prefs.setInt(_prefLastAutoSyncMs, now.millisecondsSinceEpoch);
      await syncAllNow();
    } catch (_) {}
  }

  Future<({bool success, int importedCount, String? error})> syncPlatform(
    String platform, {
    bool reconcileUnmatched = false,
  }) async {
    final normalized = platform.toLowerCase();
    final active = _ref.read(activeSyncPlatformsProvider);
    if (active.contains(normalized)) {
      return (
        success: false,
        importedCount: 0,
        error: 'Sync already in progress.',
      );
    }

    _ref.read(activeSyncPlatformsProvider.notifier).state = {
      ...active,
      normalized,
    };
    try {
      final engine = _ref.read(syncEngineProvider);
      return await engine.syncAccount(
        platform: normalized,
        reconcileUnmatched: reconcileUnmatched,
      );
    } finally {
      final current = Set<String>.from(_ref.read(activeSyncPlatformsProvider));
      current.remove(normalized);
      _ref.read(activeSyncPlatformsProvider.notifier).state = current;
    }
  }

  Future<Map<String, ({bool success, int importedCount, String? error})>>
      syncAllNow() async {
    final db = _ref.read(databaseProvider);
    final accounts = await db.connectedAccountDao.getAllAccounts();
    final results =
        <String, ({bool success, int importedCount, String? error})>{};
    for (final acct in accounts) {
      final plat = acct.platform.toLowerCase();
      if (plat == 'leetcode' || plat == 'codeforces') {
        results[plat] = await syncPlatform(plat);
      }
    }
    try {
      final now = DateTime.now();
      _lastAutoSyncAt = now;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefLastAutoSyncMs, now.millisecondsSinceEpoch);
    } catch (_) {}
    return results;
  }
}

final syncCoordinatorProvider = Provider<SyncCoordinator>((ref) {
  return SyncCoordinator(ref);
});
