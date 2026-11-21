import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/features/integrations/data/codeforces/codeforces_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_auth_client.dart';
import 'package:codeorbit/features/integrations/data/leetcode/leetcode_public_client.dart';
import 'package:codeorbit/features/integrations/sync/sync_engine.dart';
import 'package:codeorbit/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
