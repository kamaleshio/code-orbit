import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure vault for authentication tokens and session credentials.
/// Credentials are encrypted at rest using platform-native secure enclaves
/// (Android KeyStore / iOS Keychain) and are NEVER stored in SQLite, plain preferences,
/// logs, diagnostics, or exported CSVs.
class SecureStore {
  SecureStore({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
                keyCipherAlgorithm:
                    KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
                storageCipherAlgorithm:
                    StorageCipherAlgorithm.AES_GCM_NoPadding,
              ),
            );

  final FlutterSecureStorage _storage;

  static const String _keyGitHubToken = 'auth_github_token';
  static const String _keyGitHubScope = 'auth_github_scope';
  static const String _keyLeetCodeSession = 'auth_leetcode_session';
  static const String _keyLeetCodeCsrf = 'auth_leetcode_csrf';
  static const String _keyCloudSyncEmail = 'cloud_sync_email';
  static const String _keyCloudSyncAccountId = 'cloud_sync_account_id';
  static const String _keySmsPhoneNumber = 'reminder_sms_phone_number';

  // --- Cloud Sync Account Identity ---

  Future<void> saveCloudSyncIdentity({
    required String email,
    required String accountId,
  }) async {
    await _storage.write(key: _keyCloudSyncEmail, value: email);
    await _storage.write(key: _keyCloudSyncAccountId, value: accountId);
  }

  Future<({String? email, String? accountId})> getCloudSyncIdentity() async {
    final email = await _storage.read(key: _keyCloudSyncEmail);
    final accountId = await _storage.read(key: _keyCloudSyncAccountId);
    return (email: email, accountId: accountId);
  }

  Future<void> deleteCloudSyncIdentity() async {
    await _storage.delete(key: _keyCloudSyncEmail);
    await _storage.delete(key: _keyCloudSyncAccountId);
  }

  // --- GitHub ---

  Future<void> saveGitHubToken(String token) async {
    await _storage.write(key: _keyGitHubToken, value: token);
  }

  Future<String?> getGitHubToken() async {
    return _storage.read(key: _keyGitHubToken);
  }

  Future<void> saveGitHubScope(String scope) async {
    await _storage.write(key: _keyGitHubScope, value: scope);
  }

  Future<String?> getGitHubScope() async {
    return _storage.read(key: _keyGitHubScope);
  }

  Future<void> deleteGitHubToken() async {
    await _storage.delete(key: _keyGitHubToken);
    await _storage.delete(key: _keyGitHubScope);
  }

  // --- LeetCode Authenticated Session ---

  Future<void> saveLeetCodeSession({
    required String session,
    required String csrf,
  }) async {
    await _storage.write(key: _keyLeetCodeSession, value: session);
    await _storage.write(key: _keyLeetCodeCsrf, value: csrf);
  }

  Future<({String? session, String? csrf})> getLeetCodeSession() async {
    final session = await _storage.read(key: _keyLeetCodeSession);
    final csrf = await _storage.read(key: _keyLeetCodeCsrf);
    return (session: session, csrf: csrf);
  }

  Future<void> deleteLeetCodeSession() async {
    await _storage.delete(key: _keyLeetCodeSession);
    await _storage.delete(key: _keyLeetCodeCsrf);
  }

  // --- Opt-In SMS Phone Number PII ---

  Future<void> saveSmsPhoneNumber(String phoneNumber) async {
    final trimmed = phoneNumber.trim();
    if (trimmed.isEmpty) {
      await _storage.delete(key: _keySmsPhoneNumber);
      return;
    }
    await _storage.write(key: _keySmsPhoneNumber, value: trimmed);
  }

  Future<String?> getSmsPhoneNumber() async {
    return _storage.read(key: _keySmsPhoneNumber);
  }

  Future<void> deleteSmsPhoneNumber() async {
    await _storage.delete(key: _keySmsPhoneNumber);
  }

  // --- Purge All ---

  Future<void> deleteAllCredentials() async {
    await _storage.deleteAll();
  }
}
