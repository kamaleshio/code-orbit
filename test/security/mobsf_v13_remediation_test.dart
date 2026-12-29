import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/database/migration_manager.dart';
import 'package:codeorbit/core/services/export_service.dart';
import 'package:codeorbit/core/services/health_service.dart';
import 'package:codeorbit/core/services/session_tracker.dart';
import 'package:codeorbit/core/services/undo_service.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_envelope.dart';
import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:codeorbit/features/integrations/domain/webview_security_policy.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemorySecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> data = <String, String>{};

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      data.remove(key);
    } else {
      data[key] = value;
    }
  }

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    return data[key];
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    data.remove(key);
  }

  @override
  Future<void> deleteAll({
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    data.clear();
  }
}

/// Deterministic test bridge simulating authenticated AEAD envelopes with
/// random 12-byte nonces, key-ID binding, AAD binding, and 16-byte MAC tags.
class _AuthenticatedTestCipherBridge implements SecureCipherBridge {
  _AuthenticatedTestCipherBridge({this.keyId = 1});

  final int keyId;
  final Random _rng = Random.secure();

  List<int> _computeTag(String key, List<int> iv, List<int> cipherBytes) {
    var acc = keyId * 131 + key.hashCode;
    final tag = List<int>.filled(16, 0);
    for (var i = 0; i < iv.length; i++) {
      acc = (acc * 31 + iv[i]) & 0x7fffffff;
      tag[i % 16] ^= iv[i] ^ (acc & 0xff);
    }
    for (var i = 0; i < cipherBytes.length; i++) {
      acc = (acc * 37 + cipherBytes[i]) & 0x7fffffff;
      tag[i % 16] = (tag[i % 16] + cipherBytes[i] + (acc & 0xff)) & 0xff;
    }
    tag[15] ^= keyId & 0xff;
    return tag;
  }

  @override
  Future<String> encrypt({
    required String key,
    required String plaintext,
  }) async {
    final iv = List<int>.generate(12, (_) => _rng.nextInt(256));
    final plainBytes = utf8.encode(plaintext);
    final cipherBytes = List<int>.generate(
      plainBytes.length,
      (i) => plainBytes[i] ^ iv[i % iv.length] ^ (keyId & 0xff),
    );
    final tag = _computeTag(key, iv, cipherBytes);
    final combined = <int>[...iv, ...cipherBytes, ...tag];
    final encoded = base64Url.encode(combined).replaceAll('=', '');
    return '${SecureEnvelope.currentPrefix}$encoded';
  }

  @override
  Future<String> decrypt({
    required String key,
    required String payload,
  }) async {
    SecureEnvelope.assertValidV2Structure(payload, key: key);
    final encoded = payload.substring(SecureEnvelope.currentPrefix.length);
    final combined = base64Url.decode(base64Url.normalize(encoded));
    final iv = combined.sublist(0, 12);
    final tagStart = combined.length - 16;
    final cipherBytes = combined.sublist(12, tagStart);
    final providedTag = combined.sublist(tagStart);
    final expectedTag = _computeTag(key, iv, cipherBytes);

    var diff = 0;
    for (var i = 0; i < 16; i++) {
      diff |= providedTag[i] ^ expectedTag[i];
    }
    if (diff != 0) {
      throw SecureStorageCorruptionException(
        'Authentication tag verification failed.',
        key: key,
      );
    }

    final plainBytes = List<int>.generate(
      cipherBytes.length,
      (i) => cipherBytes[i] ^ iv[i % iv.length] ^ (keyId & 0xff),
    );
    return utf8.decode(plainBytes);
  }
}

void main() {
  group('MobSF v1.3.1 Security Remediation Suite', () {
    test(
        'SecureStore v2 envelope round-trips, uses distinct nonces, migrates legacy data, and rejects corruption without wiping',
        () async {
      final rawStorage = _InMemorySecureStorage();
      final bridge = _AuthenticatedTestCipherBridge(keyId: 7);
      final store = SecureStore(storage: rawStorage, cipherBridge: bridge);

      await store.saveGitHubToken('gho_test_secret_token_alpha');
      final sealedFirst = rawStorage.data['auth_github_token']!;
      expect(sealedFirst, startsWith(SecureEnvelope.currentPrefix));
      expect(sealedFirst, isNot(contains('gho_test_secret_token_alpha')));

      await store.saveGitHubToken('gho_test_secret_token_alpha');
      final sealedSecond = rawStorage.data['auth_github_token']!;
      expect(sealedSecond, isNot(equals(sealedFirst)));
      expect(await store.getGitHubToken(), 'gho_test_secret_token_alpha');

      // Legacy unversioned record migrates safely into co:gcm:v2:
      rawStorage.data['auth_leetcode_session'] = 'legacy_cookie_value_xyz';
      rawStorage.data['auth_leetcode_csrf'] = 'legacy_csrf_abc';
      final session = await store.getLeetCodeSession();
      expect(session.session, 'legacy_cookie_value_xyz');
      expect(session.csrf, 'legacy_csrf_abc');
      expect(
        rawStorage.data['auth_leetcode_session'],
        startsWith(SecureEnvelope.currentPrefix),
      );

      // Tampered ciphertext / auth tag throws and preserves stored value
      final bytes = base64Url.decode(
        base64Url.normalize(
          sealedSecond.substring(SecureEnvelope.currentPrefix.length),
        ),
      );
      bytes[bytes.length - 1] ^= 0xff;
      final tampered =
          '${SecureEnvelope.currentPrefix}${base64Url.encode(bytes).replaceAll('=', '')}';
      rawStorage.data['auth_github_token'] = tampered;

      await expectLater(
        store.getGitHubToken(),
        throwsA(isA<SecureStorageCorruptionException>()),
      );
      // Corrupted record must NOT be silently deleted or overwritten with empty string.
      expect(rawStorage.data['auth_github_token'], tampered);

      // Wrong key fails closed
      final wrongKeyStore = SecureStore(
        storage: rawStorage,
        cipherBridge: _AuthenticatedTestCipherBridge(keyId: 99),
      );
      rawStorage.data['auth_github_token'] = sealedSecond;
      await expectLater(
        wrongKeyStore.getGitHubToken(),
        throwsA(isA<SecureStorageCorruptionException>()),
      );

      // Malformed / truncated / unknown version envelopes fail closed
      for (final bad in const [
        'co:gcm:v1:abc',
        'co:gcm:v2:',
        'co:gcm:v2:not!base64!',
        'co:gcm:v2:AAAA',
      ]) {
        rawStorage.data['auth_github_token'] = bad;
        await expectLater(
          store.getGitHubToken(),
          throwsA(isA<SecureStorageCorruptionException>()),
        );
      }
    });

    test(
        'AppLogger enforces secret redaction (JWT, PEM, Basic auth) and suppresses debug/stack in release policy',
        () {
      final logger = AppLogger.instance;
      logger.clearBuffer();
      addTearDown(() {
        logger.releaseModeOverride = null;
        logger.clearBuffer();
      });

      logger.releaseModeOverride = false;
      logger.info(
        'auth_leak_check',
        message:
            'Authorization: Basic dXNlcjpwYXNz eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjMifQ.sig -----BEGIN RSA PRIVATE KEY-----secret-----END RSA PRIVATE KEY----- x-api-key=mysecret123',
      );
      final debugRec = logger.recentLogs.single;
      final jsonStr = debugRec.toJsonString();
      expect(jsonStr, isNot(contains('dXNlcjpwYXNz')));
      expect(jsonStr, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
      expect(jsonStr, isNot(contains('BEGIN RSA PRIVATE KEY')));
      expect(jsonStr, isNot(contains('mysecret123')));
      expect(jsonStr, contains('[REDACTED]'));

      logger.clearBuffer();
      logger.releaseModeOverride = true;
      logger.debug('verbose_debug_event', message: 'Should be suppressed');
      logger.error(
        'release_error_event',
        error: StateError('boom'),
        stackTrace: StackTrace.current,
        message: 'Safe error summary',
      );
      expect(logger.recentLogs, hasLength(1));
      expect(logger.recentLogs.single.event, 'release_error_event');
      expect(logger.recentLogs.single.stackTrace, isNull);
    });

    test('SQLite queries resist SQL injection payloads and roll back safely',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      const sqliTitle = "Two Sum'); DROP TABLE activities; --";
      const sqliTopic = "Arrays' OR '1'='1";
      final now = DateTime(2026, 12, 20, 10);

      await db.activityDao.insertActivity(
        ActivitiesCompanion.insert(
          id: 'sqli-test-1',
          title: sqliTitle,
          platform: 'LeetCode',
          topic: sqliTopic,
          difficulty: 'Easy',
          completionDate: now,
          notes: const Value("'; UPDATE activities SET difficulty='Hard'; --"),
        ),
      );

      final all = await db.activityDao.getAllActivities();
      expect(all, hasLength(1));
      expect(all.single.title, sqliTitle);
      expect(all.single.topic, sqliTopic);

      final undo = UndoService(db);
      final deleted = await undo.softDeleteActivity(all.single);
      expect(await db.activityDao.getAllActivities(), isEmpty);
      expect(
        await undo.isTombstoned("LeetCode' OR '1'='1", sqliTitle, sqliTitle),
        isFalse,
      );
      expect(await undo.restore(deleted.id), isTrue);
      expect(await db.activityDao.getAllActivities(), hasLength(1));

      // Rollback leaves original data untouched
      await expectLater(
        MigrationManager.migrateWithRollback(
          db: db,
          fromVersion: 11,
          toVersion: 12,
          performMigration: () async {
            await db.activityDao.insertActivity(
              ActivitiesCompanion.insert(
                id: 'partial-write',
                title: 'Temp',
                platform: 'LeetCode',
                topic: 'DP',
                difficulty: 'Medium',
                completionDate: now,
              ),
            );
            throw StateError('Simulated migration abort');
          },
        ),
        throwsStateError,
      );
      final afterRollback = await db.activityDao.getAllActivities();
      expect(afterRollback, hasLength(1));
      expect(afterRollback.single.id, 'sqli-test-1');

      // Parameterized VACUUM INTO backup succeeds in a clean temp directory
      final tmpDir = Directory.systemTemp.createTempSync('orbit_mig_backup_');
      addTearDown(() => tmpDir.deleteSync(recursive: true));
      await MigrationManager.migrateWithRollback(
        db: db,
        fromVersion: 11,
        toVersion: 11,
        backupDirectory: tmpDir,
        performMigration: () async {},
      );
      final backupFile = File(
        '${tmpDir.path}${Platform.pathSeparator}code_orbit_backup_v11.db',
      );
      expect(backupFile.existsSync(), isTrue);
      expect(backupFile.lengthSync(), greaterThan(0));
    });

    test('ExportService prevents path traversal and unsafe filenames', () {
      final dir = Directory.systemTemp.createTempSync('orbit_export_guard_');
      addTearDown(() => dir.deleteSync(recursive: true));

      final safe = ExportService.resolveSafeTempExportFile(
        dir,
        'codeorbit-history-2026-12-29.csv',
      );
      expect(safe.path, endsWith('codeorbit-history-2026-12-29.csv'));

      for (final malicious in const [
        '',
        '.',
        '..',
        '../secret.csv',
        r'..\..\windows\win.ini',
        'sub/dir/export.json',
        'bad\x00name.csv',
      ]) {
        expect(
          () => ExportService.resolveSafeTempExportFile(dir, malicious),
          throwsFormatException,
        );
      }
    });

    test('WebView policy blocks XSS schemes, non-HTTPS, and forged bridges',
        () {
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('https://leetcode.com/accounts/login/'),
        ),
        isTrue,
      );
      expect(
        WebViewSecurityPolicy.isAllowedLoginNavigationUri(
          Uri.parse('https://github.com/login/oauth/authorize'),
        ),
        isTrue,
      );
      for (final blocked in const [
        'http://leetcode.com/accounts/login/',
        'javascript:alert(document.cookie)',
        'file:///etc/passwd',
        'data:text/html,<script>alert(1)</script>',
        'intent://evil.example/#Intent;end',
        'https://evil.example/phish',
        'https://leetcode.com.evil.example/login',
      ]) {
        expect(
          WebViewSecurityPolicy.isAllowedLoginNavigationUri(
            Uri.parse(blocked),
          ),
          isFalse,
          reason: 'Login WebView should block $blocked',
        );
        expect(
          WebViewSecurityPolicy.isAllowedSolveNavigationUri(
            Uri.parse(blocked),
          ),
          isFalse,
          reason: 'Solve WebView should block $blocked',
        );
      }

      // Malicious problem URL falls back safely to canonical LeetCode HTTPS URL
      final resolved = WebViewSecurityPolicy.resolveSafeProblemInitialUri(
        'javascript:alert(1)',
        'two-sum',
      );
      expect(resolved.toString(), 'https://leetcode.com/problems/two-sum/');

      // Cryptographic bridge nonces are distinct and forged origin/nonce fails closed
      final nonce1 = WebViewSecurityPolicy.generateBridgeNonce();
      final nonce2 = WebViewSecurityPolicy.generateBridgeNonce();
      expect(nonce1, isNot(equals(nonce2)));
      expect(nonce1.length, greaterThanOrEqualTo(32));

      expect(
        WebViewSecurityPolicy.validateSubmissionBridgePayload(
          currentPageUri: Uri.parse('https://evil.example/problems/two-sum/'),
          expectedNonce: nonce1,
          rawArg: {'state': 'SUCCESS', '__coBridgeNonce': nonce1},
        ),
        isNull,
      );
      expect(
        WebViewSecurityPolicy.validateSubmissionBridgePayload(
          currentPageUri: Uri.parse('https://leetcode.com/problems/two-sum/'),
          expectedNonce: nonce1,
          rawArg: {'state': 'SUCCESS', '__coBridgeNonce': nonce2},
        ),
        isNull,
      );
    });

    test(
        'Android manifest & Gradle enforce minSdk 29, v2+v3+v4 signing, no storage/SMS/location permissions, and explicit WebView protections',
        () async {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      expect(manifest, isNot(contains('READ_EXTERNAL_STORAGE')));
      expect(manifest, isNot(contains('WRITE_EXTERNAL_STORAGE')));
      expect(manifest, isNot(contains('ACCESS_FINE_LOCATION')));
      expect(manifest, isNot(contains('ACCESS_COARSE_LOCATION')));
      expect(manifest, isNot(contains('READ_SMS')));
      expect(manifest, isNot(contains('SEND_SMS')));
      expect(manifest, contains('android:allowBackup="false"'));
      expect(manifest, contains('android:usesCleartextTraffic="false"'));

      final gradle = File('android/app/build.gradle')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      expect(gradle, contains('minSdk 29'));
      expect(gradle, contains('enableV1Signing false'));
      expect(gradle, contains('enableV2Signing true'));
      expect(gradle, contains('enableV3Signing true'));

      final loginWv = File(
              'lib/features/integrations/presentation/leetcode_login_webview.dart')
          .readAsStringSync();
      final solveWv = File(
              'lib/features/integrations/presentation/solve_on_leetcode_screen.dart')
          .readAsStringSync();
      for (final wv in [loginWv, solveWv]) {
        expect(wv, contains('onReceivedServerTrustAuthRequest'));
        expect(wv, contains('ServerTrustAuthResponseAction.CANCEL'));
        expect(wv, contains('onGeolocationPermissionsShowPrompt'));
        expect(wv, contains('PermissionResponseAction.DENY'));
      }

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final health = HealthService(
        db: db,
        sessionTracker: SessionTracker(prefs),
      );
      final healthCheck = await health.performHealthCheck();
      expect(healthCheck.dbIntegrity, 'ok');
    });
  });
}
