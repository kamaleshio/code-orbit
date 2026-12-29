# CodeOrbit — MobSF Security Remediation Report (`v1.3.1`)

- **Application:** CodeOrbit (`com.codeorbit.app`)
- **Repository:** `D:\codeorbit` (`https://github.com/kamaleshio/code-orbit`)
- **Baseline Audited APK (`v1.3.0+12`):** `CodeOrbit-v1.3.0.apk`, MobSF MD5 `02ee5f6130df54784ffaa9015a65ee1e`, Score **`54/100`** (`High: 2`, `Warning: 10`, `Info: 1`, `Secure: 2`)
- **Remediated Validation APK (`v1.3.1+13`):** `CodeOrbit-v1.3.1-validation.apk` (`75.0 MB`), SHA-256 `70c76b9dde3068f445ee798ae495f93c6594205e28ae418f016388164a32eae7`, MobSF MD5 `433919eecb9a81d85b197d6d3fe1676d`, Score **`60/100`** (`High: 1`, `Warning: 9`, `Info: 1`, `Secure: 2`)

> [!NOTE]
> The validation release APK (`v1.3.1+13`) was signed inside Docker using an ephemeral `/tmp` keystore deleted immediately after `apksigner` verification and MobSF inspection. Production release APKs must continue to be built exclusively via `.github/workflows/release-apk.yml` using the existing GitHub Actions signing secrets (`ANDROID_KEYSTORE_*`) so app update continuity is preserved.

---

## 1. Finding-by-Finding Remediation Matrix

| Finding | Original Severity | Root Cause | Fix Implemented | Verification | Final Status |
|---|---|---|---|---|---|
| **M-01 / CBC Encryption (`p074z1/e.java` -> `p069x1/e.java`, CWE-649)** | **HIGH** | Upstream `flutter_secure_storage: 9.2.4` retains `StorageCipher18Implementation` (`AES/CBC/PKCS7Padding`) in its enum `StorageCipherFactory` even when `AES_GCM_NoPadding` is selected (`flutter_secure_storage: 10.3.4` also keeps `StorageCipherImplementationAES18`; v11 requires Dart >=3.7). | Added application-layer Android Keystore AES-256-GCM engine (`AesGcmCipherEngine` + `AndroidKeystoreKeyProvider` in `AesGcmVault.kt`), `MainActivity` `keystore_crypto` channel, and `SecureStore` versioned `co:gcm:v2:` envelope (`secure_envelope.dart`) with 96-bit `SecureRandom` IVs, 128-bit GCM auth tags, context AAD binding, transparent legacy migration, and non-wiping corruption rejection, layered atop `EncryptedSharedPreferences` + `AES_GCM_NoPadding`. | Kotlin JVM `AesGcmVaultTest` (5/5 passed), Dart `mobsf_v13_remediation_test.dart`, `security_remediation_test.dart`; MobSF rescan confirms zero app-owned CBC code (`p069x1/e.java` remains upstream library class). | **MITIGATED AND VERIFIED** (App layer upgraded to versioned Android Keystore AES-256-GCM; upstream plugin class tracked in `THIRD_PARTY_FINDINGS.md`) |
| **M-02 / Minimum Android SDK (`minSdk=23`)** | **HIGH** | `android/app/build.gradle` configured `minSdk 23`, allowing installation on unpatched Android 6.0–9.0 (`API 23–28`) devices. | Upgraded `minSdk 23` -> `minSdk 29` (Android 10+) in `android/app/build.gradle` while preserving `targetSdk 34` and `compileSdk 35`. | `aapt2 dump badging` (`sdkVersion:'29'`), MobSF rescan (`MIN_SDK: 29`, zero `vulnerable_os_version` HIGH findings), `mobsf_v13_remediation_test.dart`. | **FIXED AND VERIFIED** |
| **M-03 / APK Signing & Janus Warning (`v1=True`)** | **MEDIUM** (Warning) | `signingConfigs.release` retained `enableV1Signing true` alongside v2/v3, triggering MobSF's Janus warning. | Disabled legacy JAR signing (`enableV1Signing false`) while preserving `enableV2Signing true`, `enableV3Signing true`, and `enableV4Signing true` in `android/app/build.gradle`. | `apksigner verify --verbose` (`v1: false, v3: true`), MobSF rescan (`certificate_summary: {'high': 0, 'warning': 0, 'info': 1}`, Janus warning eliminated). | **FIXED AND VERIFIED** |
| **M-04 / Hardcoded Secrets & Entropy Strings (CWE-312, 10 Java files + 175 `SECRETS`)** | **MEDIUM** (Warning) | MobSF heuristics matched AndroidX/WorkManager/WebView/Notification constant column & bundle key names (`R0/d.java` -> `Q0/d.java`, `CustomTabsCallback.ONLINE_EXTRAS_KEY`, etc.) and Dart AOT symbol pool strings; `Ov23liDGQLtAlhbHMhAb` is a public GitHub Device Flow `client_id` (no `client_secret`). | Audited repository and verified zero embedded API secrets, private keys, or credentials; wrapped `SecureStore` credential reads with `SecureStorageCorruptionException` handling in `dashboard_screen.dart`, `settings_screen.dart`, and `github_auth_controller.dart`. | `credential_leak_test.dart`, `security_privacy_test.dart`, MobSF rescan (`SECRETS_COUNT: 172`, 0 real secrets). | **FALSE POSITIVE — EVIDENCE PROVIDED** |
| **M-05 / SQLite & Raw SQL (`CredentialDatabaseHelper.java`, `p041o0/c.java`, CWE-89)** | **MEDIUM** (Warning) | Upstream WebView/Room classes use static DDL/framework wrappers. App `MigrationManager` interpolated `VACUUM INTO '$backupFile'`, and internal helpers interpolated table/column strings. | Replaced `VACUUM INTO '$backupFile'` with parameterized `VACUUM INTO ?;` + path validation in `migration_manager.dart`; enforced `_sqlIdentifierRegex` allowlist in `AppDatabase._addColumnIfMissing` and explicit `allowedExtraTables` allowlist in `SettingsController.clearAllData`. | `mobsf_v13_remediation_test.dart` (SQLi payload, quotes, parameterized backup, rollback), `database_test.dart`, `database_v10_migration_test.dart`. | **MITIGATED AND VERIFIED** (App SQL hardened; upstream classes `FALSE POSITIVE — EVIDENCE PROVIDED`) |
| **M-06 / External Storage (`p072z/i.java`, CWE-276)** | **MEDIUM** (Warning) | Flagged class is `androidx.core.content.FileProvider` (`ShareFileProvider`, `exported=false`). App writes only to `getTemporaryDirectory()` (app-private cache). | Added `ExportService.resolveSafeTempExportFile` rejecting path separators, `..`, and control characters; confirmed zero storage permissions in merged manifest. | `mobsf_v13_remediation_test.dart` (path traversal checks), `aapt2 dump permissions`, merged manifest inspection. | **FALSE POSITIVE — EVIDENCE PROVIDED** |
| **M-07 / Insecure RNG (CWE-330)** | **MEDIUM** (Warning) | Kotlin stdlib `Random` / `ThreadLocalRandom`, Tink `ThreadLocal<SecureRandom>`, `BackgroundWorker`, and `ProfileInstallerInitializer` startup jitter (`p025j/O.java` -> `p026j/L.java`). | Verified all app security nonces (`WebViewSecurityPolicy.generateBridgeNonce`) and AES-GCM IVs (`AesGcmCipherEngine`) use `Random.secure()` / `java.security.SecureRandom`. | `AesGcmVaultTest.repeatedEncryptionsUseDistinctNonces`, `mobsf_v13_remediation_test.dart`. | **FALSE POSITIVE — EVIDENCE PROVIDED** |
| **M-08 / WebView XSS (`web_support.js:419`, CWE-79)** | **MEDIUM** (Warning) | Flagged `web_support.js` is the Flutter Web iframe helper (`flutter_inappwebview: 6.1.5`, latest), never executed on Android `WebView`. | Hardened `SolveOnLeetCodeScreen` (`isTrustedLeetCodeUri` guard before every `evaluateJavascript` call) and added explicit `onReceivedServerTrustAuthRequest` (`CANCEL`), `onCreateWindow` (`false`), `onGeolocationPermissionsShowPrompt` (`allow: false`), and `onPermissionRequest` (`DENY`) to both WebViews. | `mobsf_v13_remediation_test.dart`, `security_remediation_test.dart`. | **MITIGATED AND VERIFIED** (Android WebViews hardened; Web asset `FALSE POSITIVE — EVIDENCE PROVIDED`) |
| **M-09 / Exported System Components (`SystemJobService`, `ProfileInstallReceiver`)** | **MEDIUM** (Warning) | AndroidX WorkManager (`BIND_JOB_SERVICE`, system `signature`) and ProfileInstaller (`DUMP`, `signature|privileged`) components merged from AARs; `DiagnosticsReceiver` already removed. | Verified merged manifest: `exported_activities: 0`, `exported_providers: 0`, `MainActivity` has only `MAIN/LAUNCHER`, notification receivers `exported="false"`. | `merged_manifest_v1.3.1.txt`, MobSF rescan (`EXPORTED_COUNT` unchanged and verified safe). | **THIRD-PARTY — UPSTREAM ACTION REQUIRED** (Intended Android framework integration) |
| **M-10 / Network Security Trusts System CAs** | **MEDIUM** (Warning) | `res/xml/network_security_config.xml` uses `<certificates src="system" />` and `<base-config cleartextTrafficPermitted="false">`. | Retained system CA trust (avoiding brittle pins against rotating third-party certs) and preserved global cleartext block; added explicit WebView `ServerTrustAuthResponseAction.CANCEL`. | MobSF rescan (`network_summary: {'high': 0, 'warning': 1, 'info': 0, 'secure': 1}`). | **MITIGATED AND VERIFIED** |
| **M-11 / Native Binary Flags (`libsqlite3.so` Canary/Fortify)** | **HIGH** (Binary) | Upstream prebuilt ELF binaries from `sqlite3_flutter_libs: 0.5.42` (latest non-EOL compatible with Dart 3.6.1) and Jetpack `DataStore`. | Audited provenance across ABIs (`armeabi-v7a`, `arm64-v8a`, `x86_64`); retained multi-ABI compatibility without unsafe binary patching. | MobSF binary analysis rescan & `pubspec.lock` review. | **THIRD-PARTY — UPSTREAM ACTION REQUIRED** |
| **M-12 / Application Logging (CWE-532)** | **INFO** | AndroidX/Flutter/plugin diagnostics (`B/c.java`..`Y/c.java`, `flutter_inappwebview`). App `AppLogger` allowed `debug` logs in release mode and omitted JWT/PEM/Basic-auth patterns. | Suppressed `LogLevel.debug` and stripped `stackTrace` in `kReleaseMode` inside `AppLogger` & `LogRotationService`; expanded `_secretPattern` for Basic/Token `Authorization`, JWTs (`eyJ...`), PEM private keys, `x-api-key`, `github_token`, `passphrase`; sanitized `HealthService` DB errors to `error.runtimeType`. | `mobsf_v13_remediation_test.dart`, `app_logger_test.dart`, `security_privacy_test.dart`. | **MITIGATED AND VERIFIED** |

---

## 2. Modified & Added Files

### Modified
- `.github/workflows/release-apk.yml` (default manual input tag `v1.3.1`)
- `android/app/build.gradle` (`minSdk 29`, `enableV1Signing false`, `junit:4.13.2` test dependency)
- `android/app/src/main/kotlin/com/codeorbit/app/MainActivity.kt` (`com.codeorbit.app/keystore_crypto` channel)
- `lib/core/constants/app_strings.dart` (`appVersion = '1.3.1'`)
- `lib/core/database/app_database.dart` (`_sqlIdentifierRegex` guard in `_addColumnIfMissing`)
- `lib/core/database/migration_manager.dart` (parameterized `VACUUM INTO ?;` + path safety guard)
- `lib/core/services/export_service.dart` (`resolveSafeTempExportFile` path traversal guard)
- `lib/core/services/health_service.dart` (`error.runtimeType` redaction)
- `lib/core/services/log_rotation_service.dart` (release-mode debug suppression + `redactedCopy()` enforcement)
- `lib/core/utils/app_logger.dart` (expanded secret/JWT/PEM/Basic-auth regex + release policy suppression)
- `lib/features/dashboard/presentation/dashboard_screen.dart` (`SecureStorageCorruptionException` handling)
- `lib/features/integrations/data/secure_store/secure_store.dart` (versioned `co:gcm:v2:` envelope, legacy migration, non-wiping corruption handling)
- `lib/features/integrations/presentation/controllers/github_auth_controller.dart` (`SecureStorageCorruptionException` handling)
- `lib/features/integrations/presentation/leetcode_login_webview.dart` (TLS reject, popup deny, geolocation/media permission deny)
- `lib/features/integrations/presentation/solve_on_leetcode_screen.dart` (origin guard before `evaluateJavascript`, TLS reject, popup/permission deny)
- `lib/features/settings/presentation/controllers/settings_controller.dart` (`allowedExtraTables` allowlist)
- `lib/features/settings/presentation/settings_screen.dart` (`SecureStorageCorruptionException` handling)
- `pubspec.yaml` (`version: 1.3.1+13`)
- `test/security/security_remediation_test.dart`
- `test/unit/phase_3_onboarding_settings_test.dart`

### Added
- `android/app/src/main/kotlin/com/codeorbit/app/AesGcmVault.kt`
- `android/app/src/test/kotlin/com/codeorbit/app/AesGcmVaultTest.kt`
- `lib/features/integrations/data/secure_store/secure_envelope.dart`
- `test/security/mobsf_v13_remediation_test.dart`
- `docs/security/MOBSF_BASELINE_AUDIT.md`
- `docs/security/MOBSF_REMEDIATION_REPORT.md`
- `docs/security/SECURITY_TEST_RESULTS.md`
- `docs/security/THIRD_PARTY_FINDINGS.md`
- `docs/security/RELEASE_SECURITY_CHECKLIST.md`

---

## 3. Summary of Upgrades, Migrations, Build & Verification

- **Upgraded Dependencies:** None (`pubspec.lock` preserved unchanged; `flutter_secure_storage 10.3.4` was evaluated and found to still bundle `StorageCipherImplementationAES18` while introducing `compileSdk 36`, and `11.2.0` requires Dart >=3.7).
- **Removed Permissions:** None required removal; verified zero external-storage, SMS, or location permissions exist (`INTERNET`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`, `POST_NOTIFICATIONS`, `WAKE_LOCK`, `ACCESS_NETWORK_STATE`, `FOREGROUND_SERVICE` each map directly to active sync/notification/WorkManager features).
- **Encryption Migration:** `SecureStore` transparently upgrades legacy unversioned values from `FlutterSecureStorage` into Android Keystore-backed AES-256-GCM envelopes (`co:gcm:v2:`) on first read without data loss, while rejecting corrupted or unauthenticated payloads (`SecureStorageCorruptionException`) instead of wiping or returning empty strings.
- **Database Migration:** Schema remains at v11 (`app_database.dart`) with existing practice data, streaks, notes, and sync states preserved; `MigrationManager` now uses parameterized `VACUUM INTO ?;`.
- **WebView Security:** Added trusted-origin re-checks before `evaluateJavascript`, explicit TLS error rejection (`ServerTrustAuthResponseAction.CANCEL`), popup blocking (`onCreateWindow => false`), and geolocation/media permission denial on top of `MIXED_CONTENT_NEVER_ALLOW`, `allowFileAccess: false`, `thirdPartyCookiesEnabled: false`, `safeBrowsingEnabled: true`, `isInspectable: kDebugMode`, and `Random.secure()` bridge nonces.
- **Android Manifest & Signing:** `minSdk = 29`, `targetSdk = 34`, `compileSdk = 35`; `enableV1Signing false`, `enableV2Signing true`, `enableV3Signing true`, `enableV4Signing true`.
- **Build & Validation Results:**
  - `dart format --output=none --set-exit-if-changed .`: **PASS** (`307 files, 0 changed`).
  - `flutter analyze --no-pub`: **PASS** (`No issues found!`).
  - `flutter test --no-pub -j 2 --timeout 90s`: **PASS** (`485 passed, 0 failed`).
  - `./gradlew :app:testDebugUnitTest`: **PASS** (`AesGcmVaultTest`: `5 passed, 0 failed`).
  - `flutter build apk --no-pub --debug` & `flutter build apk --no-pub --release`: **PASS** (`app-release.apk`, `75.0 MB` / SHA-256 `70c76b9dde3068f445ee798ae495f93c6594205e28ae418f016388164a32eae7`).
- **Remaining Risks:**
  1. Dropping Android 6.0–9.0 (`API 23–28`) compatibility due to `minSdk = 29`.
  2. Upstream third-party prebuilts (`flutter_secure_storage: 9.2.4` `StorageCipher18Implementation` enum class, `libsqlite3.so` canary flag in `sqlite3_flutter_libs: 0.5.42`, and `web_support.js` web-only asset) remain outside direct app ownership.
  3. Physical Android device smoke testing (real Keystore AES-256-GCM encryption/migration round-trip, LeetCode WebView login/solve, and production CI-signed APK install over `v1.3.0`) should be verified before publishing `v1.3.1`.
