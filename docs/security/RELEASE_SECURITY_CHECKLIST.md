# CodeOrbit — Android Release Security Checklist (`v1.3.1+13`)

Use this checklist before committing, tagging, or publishing a production release via `.github/workflows/release-apk.yml`.

---

## 1. Code, Secrets & Storage
- [x] Zero hardcoded API keys, OAuth secrets, passwords, session cookies, or keystores committed to Git (`Ov23liDGQLtAlhbHMhAb` is a public Device Flow `client_id` only).
- [x] `SecureStore` encrypts tokens/cookies with Android Keystore-backed AES-256-GCM (`co:gcm:v2:`, 96-bit `SecureRandom` IVs, 128-bit GCM tags, slot AAD binding) layered atop `FlutterSecureStorage` (`EncryptedSharedPreferences`, `RSA_ECB_OAEPwithSHA_256andMGF1Padding`, `AES_GCM_NoPadding`).
- [x] Corrupted/unauthenticated `co:gcm:v2:` records throw `SecureStorageCorruptionException` and fail closed without wiping user practice data or returning empty credentials.
- [x] Legacy unversioned tokens/cookies migrate transparently on first read to `co:gcm:v2:`.
- [x] SQLite tables store zero credentials; `MigrationManager` uses parameterized `VACUUM INTO ?;`; DAO dynamic identifiers and table lists are allowlisted.

## 2. Logging, WebView & Export Isolation
- [x] `AppLogger` and `LogRotationService` suppress `LogLevel.debug` and omit stack traces in `kReleaseMode`, while redacting Bearer/Basic/Token `Authorization`, JWTs, PEM keys, cookies, API keys, emails, and E.164 phone numbers.
- [x] `LeetCodeLoginWebView` and `SolveOnLeetCodeScreen` enforce `https://` allowlists, `MIXED_CONTENT_NEVER_ALLOW`, `thirdPartyCookiesEnabled: false`, `allowFileAccess: false`, `isInspectable: kDebugMode`, `ServerTrustAuthResponseAction.CANCEL`, popup blocking, permission denial, and trusted-origin + `Random.secure()` nonce checks for JS bridges.
- [x] `ExportService` writes exports exclusively inside app-private cache (`getTemporaryDirectory()`) with `resolveSafeTempExportFile` traversal validation.

## 3. Android Manifest, SDK & Signing
- [x] Package ID preserved: `com.codeorbit.app`.
- [x] `minSdkVersion = 29` (Android 10+), `targetSdkVersion = 34`, `compileSdkVersion = 35`.
- [x] `allowBackup="false"`, `fullBackupContent="false"`, `dataExtractionRules="@xml/data_extraction_rules"`, `usesCleartextTraffic="false"`, `@xml/network_security_config`.
- [x] `DiagnosticsReceiver` removed; all app-owned notification receivers explicitly `android:exported="false"`; `MainActivity` exposes only `MAIN/LAUNCHER`.
- [x] Release signing disables legacy v1 (`enableV1Signing false`) and enables `v2`, `v3`, and `v4`; production keystore stays exclusively in GitHub Actions Secrets (`ANDROID_KEYSTORE_*`).

## 4. Pre-Release Commands (Required Before Tagging)
- [x] `dart format --output=none --set-exit-if-changed .` (0 changed)
- [x] `flutter analyze --no-pub` (0 issues)
- [x] `flutter test --no-pub -j 2 --timeout 90s` (485/485 passed)
- [x] `(cd android && ./gradlew :app:testDebugUnitTest)` (`AesGcmVaultTest`: 5/5 passed)
- [x] Validation release APK built, verified with `apksigner` + `aapt2`, and rescanned with MobSF (`433919eecb9a81d85b197d6d3fe1676d`, Score `60/100`)
- [ ] Manual device verification of CI-signed `v1.3.1` upgrade over `v1.3.0`, WebView LeetCode login/solve, and Keystore AES-256-GCM migration on Android 10+ hardware before public release announcement.
