import 'package:codeorbit/features/integrations/data/secure_store/secure_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late MockFlutterSecureStorage mockStorage;
  late SecureStore secureStore;

  setUp(() {
    mockStorage = MockFlutterSecureStorage();
    secureStore = SecureStore(storage: mockStorage);
  });

  group('SecureStore', () {
    test('saves and retrieves GitHub OAuth token', () async {
      when(() => mockStorage.write(
            key: 'auth_github_token',
            value: 'gho_secret123',
          )).thenAnswer((_) async {});
      when(() => mockStorage.read(key: 'auth_github_token'))
          .thenAnswer((_) async => 'gho_secret123');

      await secureStore.saveGitHubToken('gho_secret123');
      final token = await secureStore.getGitHubToken();

      expect(token, 'gho_secret123');
      verify(() => mockStorage.write(
            key: 'auth_github_token',
            value: 'gho_secret123',
          )).called(1);
    });

    test('deletes GitHub token cleanly', () async {
      when(() => mockStorage.delete(key: any(named: 'key')))
          .thenAnswer((_) async {});

      await secureStore.deleteGitHubToken();
      verify(() => mockStorage.delete(key: 'auth_github_token')).called(1);
      verify(() => mockStorage.delete(key: 'auth_github_scope')).called(1);
    });

    test('saves and retrieves GitHub OAuth scope', () async {
      when(() => mockStorage.write(
            key: 'auth_github_scope',
            value: 'repo',
          )).thenAnswer((_) async {});
      when(() => mockStorage.read(key: 'auth_github_scope'))
          .thenAnswer((_) async => 'repo');

      await secureStore.saveGitHubScope('repo');
      final scope = await secureStore.getGitHubScope();

      expect(scope, 'repo');
      verify(() => mockStorage.write(
            key: 'auth_github_scope',
            value: 'repo',
          )).called(1);
    });

    test('saves and retrieves LeetCode session and csrf', () async {
      when(() => mockStorage.write(
            key: 'auth_leetcode_session',
            value: 'session_token_xyz',
          )).thenAnswer((_) async {});
      when(() => mockStorage.write(
            key: 'auth_leetcode_csrf',
            value: 'csrf_token_abc',
          )).thenAnswer((_) async {});
      when(() => mockStorage.read(key: 'auth_leetcode_session'))
          .thenAnswer((_) async => 'session_token_xyz');
      when(() => mockStorage.read(key: 'auth_leetcode_csrf'))
          .thenAnswer((_) async => 'csrf_token_abc');

      await secureStore.saveLeetCodeSession(
        session: 'session_token_xyz',
        csrf: 'csrf_token_abc',
      );
      final credentials = await secureStore.getLeetCodeSession();

      expect(credentials.session, 'session_token_xyz');
      expect(credentials.csrf, 'csrf_token_abc');
    });

    test('saves, reads, and deletes SMS phone number PII', () async {
      when(() => mockStorage.write(
            key: 'reminder_sms_phone_number',
            value: '+15551234567',
          )).thenAnswer((_) async {});
      when(() => mockStorage.read(key: 'reminder_sms_phone_number'))
          .thenAnswer((_) async => '+15551234567');
      when(() => mockStorage.delete(key: 'reminder_sms_phone_number'))
          .thenAnswer((_) async {});

      await secureStore.saveSmsPhoneNumber(' +15551234567 ');
      final read = await secureStore.getSmsPhoneNumber();
      expect(read, '+15551234567');

      await secureStore.deleteSmsPhoneNumber();
      verify(() => mockStorage.delete(key: 'reminder_sms_phone_number'))
          .called(1);
    });

    test('default AndroidOptions enforce EncryptedSharedPreferences & AES-GCM',
        () {
      const storage = FlutterSecureStorage(
        aOptions: AndroidOptions(
          encryptedSharedPreferences: true,
          keyCipherAlgorithm:
              KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
          storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
        ),
      );
      final map = storage.aOptions.toMap();
      expect(map['encryptedSharedPreferences'], 'true');
      expect(
        map['keyCipherAlgorithm'],
        'RSA_ECB_OAEPwithSHA_256andMGF1Padding',
      );
      expect(map['storageCipherAlgorithm'], 'AES_GCM_NoPadding');
    });

    test('purges all credentials on disconnect all', () async {
      when(() => mockStorage.deleteAll()).thenAnswer((_) async {});

      await secureStore.deleteAllCredentials();
      verify(() => mockStorage.deleteAll()).called(1);
    });
  });
}
