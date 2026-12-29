import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_envelope.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure vault for authentication tokens and session credentials.
///
/// Credentials are protected using:
/// 1. Android Keystore-backed AES-256-GCM (`co:gcm:v2:`) via [SecureCipherBridge]
///    with 96-bit `SecureRandom` nonces, 128-bit GCM auth tags, and AAD binding.
/// 2. [FlutterSecureStorage] configured with `EncryptedSharedPreferences`,
///    `RSA_ECB_OAEPwithSHA_256andMGF1Padding`, and `AES_GCM_NoPadding`.
///
/// Legacy unversioned values written by prior versions are transparently migrated
/// on read into `co:gcm:v2:` without data loss. Corrupted or unauthenticated
/// records raise [SecureStorageCorruptionException] and are never silently
/// replaced with empty values.
class SecureStore {
  SecureStore({
    FlutterSecureStorage? storage,
    SecureCipherBridge? cipherBridge,
  })  : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
                keyCipherAlgorithm:
                    KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
                storageCipherAlgorithm:
                    StorageCipherAlgorithm.AES_GCM_NoPadding,
              ),
            ),
        _cipherBridge = cipherBridge ??
            (SecureEnvelope.isAndroidPlatform
                ? const MethodChannelSecureCipherBridge()
                : null);

  final FlutterSecureStorage _storage;
  final SecureCipherBridge? _cipherBridge;

  static const String _keyGitHubToken = 'auth_github_token';
  static const String _keyGitHubScope = 'auth_github_scope';
  static const String _keyLeetCodeSession = 'auth_leetcode_session';
  static const String _keyLeetCodeCsrf = 'auth_leetcode_csrf';
  static const String _keyCloudSyncEmail = 'cloud_sync_email';
  static const String _keyCloudSyncAccountId = 'cloud_sync_account_id';
  static const String _keySmsPhoneNumber = 'reminder_sms_phone_number';

  Future<void> _writeSecure(String key, String value) async {
    final bridge = _cipherBridge;
    if (bridge != null) {
      final sealed = await bridge.encrypt(key: key, plaintext: value);
      await _storage.write(key: key, value: sealed);
      return;
    }
    await _storage.write(key: key, value: value);
  }

  Future<String?> _readSecure(String key) async {
    final raw = await _storage.read(key: key);
    if (raw == null) return null;

    final bridge = _cipherBridge;
    if (SecureEnvelope.isEnvelopeHeader(raw)) {
      SecureEnvelope.assertValidV2Structure(raw, key: key);
      if (bridge == null) {
        throw SecureStorageCorruptionException(
          'Encrypted v2 record cannot be decrypted without a cipher bridge.',
          key: key,
        );
      }
      return bridge.decrypt(key: key, payload: raw);
    }

    // Legacy unversioned record (pre-v1.4.0): migrate cleanly into co:gcm:v2:
    if (bridge != null && raw.isNotEmpty) {
      try {
        final migrated = await bridge.encrypt(key: key, plaintext: raw);
        await _storage.write(key: key, value: migrated);
        if (!kReleaseMode) {
          AppLogger.instance.info(
            'secure_store_legacy_migrated',
            feature: 'security',
            message: 'Migrated legacy credential slot=$key to v2 AES-GCM.',
          );
        }
      } catch (e) {
        // Keep legacy plaintext readable while failing safe without wiping data.
        AppLogger.instance.warning(
          'secure_store_migration_deferred',
          feature: 'security',
          error: e,
          message: 'Deferred v2 migration for slot=$key (${e.runtimeType}).',
        );
      }
    }
    return raw;
  }

  // --- Cloud Sync Account Identity ---

  Future<void> saveCloudSyncIdentity({
    required String email,
    required String accountId,
  }) async {
    await _writeSecure(_keyCloudSyncEmail, email);
    await _writeSecure(_keyCloudSyncAccountId, accountId);
  }

  Future<({String? email, String? accountId})> getCloudSyncIdentity() async {
    final email = await _readSecure(_keyCloudSyncEmail);
    final accountId = await _readSecure(_keyCloudSyncAccountId);
    return (email: email, accountId: accountId);
  }

  Future<void> deleteCloudSyncIdentity() async {
    await _storage.delete(key: _keyCloudSyncEmail);
    await _storage.delete(key: _keyCloudSyncAccountId);
  }

  // --- GitHub ---

  Future<void> saveGitHubToken(String token) async {
    await _writeSecure(_keyGitHubToken, token);
  }

  Future<String?> getGitHubToken() async {
    return _readSecure(_keyGitHubToken);
  }

  Future<void> saveGitHubScope(String scope) async {
    await _writeSecure(_keyGitHubScope, scope);
  }

  Future<String?> getGitHubScope() async {
    return _readSecure(_keyGitHubScope);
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
    await _writeSecure(_keyLeetCodeSession, session);
    await _writeSecure(_keyLeetCodeCsrf, csrf);
  }

  Future<({String? session, String? csrf})> getLeetCodeSession() async {
    final session = await _readSecure(_keyLeetCodeSession);
    final csrf = await _readSecure(_keyLeetCodeCsrf);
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
    await _writeSecure(_keySmsPhoneNumber, trimmed);
  }

  Future<String?> getSmsPhoneNumber() async {
    return _readSecure(_keySmsPhoneNumber);
  }

  Future<void> deleteSmsPhoneNumber() async {
    await _storage.delete(key: _keySmsPhoneNumber);
  }

  // --- Purge All ---

  Future<void> deleteAllCredentials() async {
    await _storage.deleteAll();
  }
}
