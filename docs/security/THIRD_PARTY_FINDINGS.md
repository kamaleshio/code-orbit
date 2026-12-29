# CodeOrbit — Third-Party & Framework MobSF Findings Classification

This document classifies every MobSF observation in `CodeOrbit-v1.3.1-validation.apk` (`433919eecb9a81d85b197d6d3fe1676d`) that originates inside third-party dependencies, Jetpack/AndroidX libraries, or Flutter's runtime/asset bundle rather than CodeOrbit application code.

---

## 1. Decompiled Class Provenance & Classification

| MobSF Rule | Decompiled Path(s) (`v1.3.1`) | Exact Upstream Origin | Verification & Classification |
|---|---|---|---|
| `cbc_padding_oracle` (**HIGH**, CWE-649) | `p069x1/e.java` (was `p074z1/e.java` in `v1.3.0`) | `flutter_secure_storage: 9.2.4` — `StorageCipher18Implementation` (`AES/CBC/PKCS7Padding`) | **THIRD-PARTY — UPSTREAM ACTION REQUIRED:** Retained in R8 solely via `StorageCipherFactory` enum reference. `SecureStore` uses Android Keystore `AES-256-GCM` (`AesGcmCipherEngine`) + `AES_GCM_NoPadding` + `EncryptedSharedPreferences`. `flutter_secure_storage 10.3.4` still bundles `StorageCipherImplementationAES18`; `11.2.0` requires Dart >=3.7 (unavailable on Flutter `3.27.3`). |
| `android_hardcoded` (**WARNING**, CWE-312) | `Q0/d.java`, `FlutterLocalNotificationsPlugin.java`, `NotificationDetails.java`, `URLCredentialContract.java`, `ClientCertResponse.java`, `HttpAuthResponse.java`, `BackgroundWorker.java`, `SharedPreferenceHelper.java`, `WorkManagerCall.java`, `p052s/a.java` | `androidx.work.impl.model.Preference` (`"Preference(key=..."`), `flutter_local_notifications: 18.0.1`, `flutter_inappwebview_android: 1.1.3`, `workmanager: 0.5.2`, `androidx.browser.customtabs.CustomTabsCallback` (`ONLINE_EXTRAS_KEY = "online"`) | **FALSE POSITIVE — EVIDENCE PROVIDED:** All 10 files contain field names, SharedPreferences key labels, SQLite column constants, or bundle keys — zero passwords, tokens, or private keys. |
| `SECRETS` (`172` string hits) | `classes.dex` / `libapp.so` string pool | Flutter AOT snapshot, ICU locale symbols, `WorkDatabase` Room hashes, `flutter_secure_storage` preference key label (`"VGhpcyBp..."`) | **FALSE POSITIVE — EVIDENCE PROVIDED:** Automated string & symbol concatenation artifacts from Flutter AOT + AndroidX Room schemas; zero secrets present. |
| `android_sql_raw_query` (**WARNING**, CWE-89) | `CredentialDatabaseHelper.java`, `p039n0/c.java` | `flutter_inappwebview_android: 1.1.3` (static HTTP-auth DDL constants), `androidx.sqlite.db.framework.FrameworkSQLiteDatabase` (AndroidX Room wrapper) | **FALSE POSITIVE — EVIDENCE PROVIDED:** Both upstream classes expose standard SQLite framework primitives without user-controlled SQL concatenation. |
| `android_read_write_external` (**WARNING**, CWE-276) | `p072z/i.java` | `androidx.core.content.FileProvider` (used by `share_plus: 10.1.4` `ShareFileProvider`, `android:exported="false"`) | **FALSE POSITIVE — EVIDENCE PROVIDED:** Framework `FileProvider` parser references `Environment.getExternalStorageDirectory()` if `<external-path>` were configured; CodeOrbit never requests external storage permissions and writes exports only to `getTemporaryDirectory()`. |
| `android_insecure_random` (**WARNING**, CWE-330) | `Q1/a.java`, `Q1/b.java`, `R1/a.java`, `BackgroundWorker.java`, `p002a1/b.java`, `p026j/L.java` | `kotlin.random.*`, Google Tink `ThreadLocal` wrapper (`c1/b.java` -> `p002a1/b.java`), `workmanager: 0.5.2`, `androidx.profileinstaller.ProfileInstallerInitializer` | **FALSE POSITIVE — EVIDENCE PROVIDED:** Non-cryptographic delay jitter (`ProfileInstaller` 5s startup delay) and Kotlin stdlib helpers; cryptographic keys/IVs in Tink, `flutter_secure_storage`, and CodeOrbit's `AesGcmVault` / `WebViewSecurityPolicy` use `java.security.SecureRandom` / `Random.secure()`. |
| `js_dom_xss_sink` (**WARNING**, CWE-79) | `assets/flutter_assets/packages/flutter_inappwebview_web/assets/web/web_support.js:419` | `flutter_inappwebview_web: 1.1.2` (bundled under `flutter_inappwebview: 6.1.5`, latest) | **FALSE POSITIVE — EVIDENCE PROVIDED:** Web-platform iframe CSS helper ignored on Android native `WebView`. |
| `exported_protected_permission_not_defined` (**WARNING**) | `androidx.work.impl.background.systemjob.SystemJobService`, `androidx.profileinstaller.ProfileInstallReceiver` | AndroidX `work-runtime` & `profileinstaller` merged manifests | **THIRD-PARTY — UPSTREAM ACTION REQUIRED:** Protected by OS `signature` (`BIND_JOB_SERVICE`) and `signature|privileged` (`DUMP`) permissions required by Android JobScheduler and ART Baseline Profiles. |
| `api_gps` (**INFO**) | `R0/y.java` (`Q0/y.java`), `p025j/D.java` | `androidx.appcompat.app.TwilightManager` | **FALSE POSITIVE — EVIDENCE PROVIDED:** AppCompat night-mode utility checks `ACCESS_COARSE_LOCATION`/`ACCESS_FINE_LOCATION` before calling `LocationManager`; CodeOrbit neither declares nor requests location permissions. |
| Binary Missing Stack Canary (**HIGH** binary) / Missing Fortify (**WARNING** binary) | `lib/{armeabi-v7a,arm64-v8a,x86_64}/libsqlite3.so`, `lib/*/libdatastore_shared_counter.so` | `sqlite3_flutter_libs: 0.5.42` & Jetpack `DataStore` AAR | **THIRD-PARTY — UPSTREAM ACTION REQUIRED:** All 13 native ELF objects are PIE + NX + stripped (`libflutter.so` is also fortified + canary-enabled). `sqlite3_flutter_libs: 0.5.42` is the latest pre-EOL release for Dart `3.6.1`. |

---

## 2. Dependency Audit (`pubspec.lock`)

- **OSV-Scanner & Trivy Baseline:** Checked against `pubspec.lock` (`0` reported CVEs in prior project scan; `pubspec.lock` dependencies were preserved unchanged during `v1.3.1` hardening).
- **Direct Security-Relevant Dependencies:**
  - `flutter_secure_storage: 9.2.4` — Compatible with Flutter `3.27.3` / `compileSdk 35`; `10.3.4` requires `compileSdk 36` and still keeps `StorageCipherImplementationAES18`; `11.2.0` requires Dart >=3.7.
  - `flutter_inappwebview: 6.1.5` — Current latest stable release on `pub.dev`.
  - `dio: 5.11.1` — HTTPS-only API client using system CAs and `GitHubRedactingLogInterceptor`.
  - `drift: 2.28.2` + `sqlite3_flutter_libs: 0.5.42` — Parameterized SQLite queries; upgrade to `0.6.0+eol` intentionally avoided (`+eol`).
  - `workmanager: 0.5.2` + `flutter_local_notifications: 18.0.1` — Configured with `allowBackup="false"`, `DiagnosticsReceiver` removed, and notification receivers `exported="false"`.
