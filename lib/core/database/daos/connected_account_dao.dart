import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/tables/connected_accounts_table.dart';
import 'package:drift/drift.dart';

part 'connected_account_dao.g.dart';

@DriftAccessor(tables: [ConnectedAccounts])
class ConnectedAccountDao extends DatabaseAccessor<AppDatabase>
    with _$ConnectedAccountDaoMixin {
  ConnectedAccountDao(super.db);

  Stream<List<ConnectedAccountEntry>> watchAllAccounts() {
    return select(connectedAccounts).watch();
  }

  Future<List<ConnectedAccountEntry>> getAllAccounts() {
    return select(connectedAccounts).get();
  }

  Future<ConnectedAccountEntry?> getAccountByPlatform(String platform) {
    return (select(connectedAccounts)
          ..where((t) => t.platform.equals(platform)))
        .getSingleOrNull();
  }

  Future<void> upsertAccount(ConnectedAccountsCompanion account) {
    return into(connectedAccounts).insertOnConflictUpdate(account);
  }

  /// Persists an authenticated or verified connected account state immediately,
  /// explicitly clearing any stale SESSION_EXPIRED or transient error fields.
  Future<void> markValidatedConnected({
    required String platform,
    required String username,
    required String mode,
    String status = 'connected',
    DateTime? lastSyncAt,
  }) async {
    final normalizedPlatform = platform.trim().toLowerCase();
    final existing = await getAccountByPlatform(normalizedPlatform);
    if (existing != null) {
      await (update(connectedAccounts)
            ..where((t) => t.platform.equals(normalizedPlatform)))
          .write(
        ConnectedAccountsCompanion(
          username: Value(username.trim()),
          mode: Value(mode),
          status: Value(status),
          lastErrorCode: const Value(null),
          lastErrorMessage: const Value(null),
          lastSyncAt:
              lastSyncAt != null ? Value(lastSyncAt) : const Value.absent(),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return;
    }

    await upsertAccount(
      ConnectedAccountsCompanion.insert(
        id: normalizedPlatform,
        platform: normalizedPlatform,
        username: username.trim(),
        mode: Value(mode),
        status: Value(status),
        lastErrorCode: const Value(null),
        lastErrorMessage: const Value(null),
        lastSyncAt:
            lastSyncAt != null ? Value(lastSyncAt) : const Value.absent(),
      ),
    );
  }

  Future<void> updateSyncStatus({
    required String platform,
    required String status,
    DateTime? lastSyncAt,
    String? errorCode,
    String? errorMessage,
    int? importedDelta,
    String? lastSyncedSubmissionId,
  }) async {
    final account = await getAccountByPlatform(platform);
    if (account == null) return;

    final newCount = (account.importedCount) + (importedDelta ?? 0);
    await (update(connectedAccounts)..where((t) => t.platform.equals(platform)))
        .write(
      ConnectedAccountsCompanion(
        status: Value(status),
        lastSyncAt:
            lastSyncAt != null ? Value(lastSyncAt) : const Value.absent(),
        lastErrorCode: Value(errorCode),
        lastErrorMessage: Value(errorMessage),
        importedCount: Value(newCount),
        lastSyncAddedCount:
            importedDelta != null ? Value(importedDelta) : const Value.absent(),
        lastSyncedSubmissionId: lastSyncedSubmissionId != null
            ? Value(lastSyncedSubmissionId)
            : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> deleteAccount(String platform) {
    return (delete(connectedAccounts)
          ..where((t) => t.platform.equals(platform)))
        .go();
  }
}
