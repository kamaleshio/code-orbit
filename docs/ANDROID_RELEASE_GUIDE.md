# CodeOrbit Android Release & Signing Guide

This guide covers automated APK generation, Android release signing, GitHub Secrets setup, publishing public releases, verifying downloads, and preserving your signing identity across future updates.

- **Application Name:** CodeOrbit
- **Android Package ID:** `com.codeorbit.app`
- **Flutter SDK Version:** `3.27.3` (`.fvmrc` / Docker / GitHub Actions)
- **Public Releases Page:** https://github.com/kamaleshio/code-orbit/releases
- **Release Workflow:** [`.github/workflows/release-apk.yml`](../.github/workflows/release-apk.yml)
- **Release Helper Script:** [`scripts/release.ps1`](../scripts/release.ps1)

---

## 1. How Automated APK Generation Works

When a semantic version tag matching `v*` (for example `v1.0.0`) is pushed to GitHub:

1. **`validate-and-test` job (`ubuntu-latest`)**
   - Checks out the repository and parses `version:` from `pubspec.yaml` (`X.Y.Z+BUILD`).
   - Rejects malformed tags, tag-vs-`pubspec.yaml` mismatches, or duplicate tags that already have a published GitHub Release.
   - Installs Java 17 (Temurin) and Flutter `3.27.3` with dependency caching.
   - Runs `flutter pub get`, `flutter gen-l10n`, `dart run build_runner build --delete-conflicting-outputs`, `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-pub`, and `flutter test --no-pub -j 2 --timeout 90s`.
2. **`build-signed-apk` job (`ubuntu-latest`)**
   - Fails immediately if any of the 4 Android signing secrets are missing (release builds in `android/app/build.gradle` never fall back to `signingConfigs.debug`).
   - Decodes `ANDROID_KEYSTORE_BASE64` into `${RUNNER_TEMP}/release-keystore.jks` with `chmod 600` and points `CODEORBIT_KEYSTORE_PATH` at it.
   - Runs `flutter build apk --release` (minified and resource-shrunk per `android/app/build.gradle`), producing `build/app/outputs/flutter-apk/app-release.apk`.
   - Deletes the temporary keystore in an `if: always()` cleanup step immediately afterward.
   - Uses Android `apksigner` to verify the APK signature is valid and is **not** signed with `CN=Android Debug`.
   - Uses Android `aapt2` to verify `applicationId` (`com.codeorbit.app`), `versionName`, and `versionCode` match `pubspec.yaml`.
   - Renames the asset to `CodeOrbit-<tag>.apk` and generates `CodeOrbit-<tag>.apk.sha256`.
3. **`publish-release` job (`ubuntu-latest`, `contents: write`)**
   - Runs only on `push` events for `refs/tags/v*` (never on manual `workflow_dispatch` dry runs).
   - Creates the GitHub Release via `gh release create`, attaches `CodeOrbit-<tag>.apk` and `CodeOrbit-<tag>.apk.sha256`, includes APK size, SHA-256 checksum, installation steps, and auto-generated commit notes, and marks `v0.*` or `-alpha`/`-beta`/`-rc` tags as pre-releases.

---

## 2. Configure Android Release Signing (First-Time Setup)

CodeOrbit does not commit any keystore or `android/key.properties` file. Before your first release, generate a single dedicated upload/release keystore locally using `keytool` (from Java 17):

```powershell
# Store outside D:\codeorbit so it is never accidentally committed
$keystoreDir = "$env:USERPROFILE\.codeorbit-signing"
New-Item -ItemType Directory -Force -Path $keystoreDir | Out-Null

keytool -genkeypair -v `
  -keystore "$keystoreDir\codeorbit-release.jks" `
  -alias codeorbit `
  -keyalg RSA `
  -keysize 4096 `
  -validity 10000
```

When prompted, enter strong passwords for the keystore and key alias, and fill in your organization/name fields. Remember those exact values—you will need them in the next step.

### Encode the Keystore as Base64 (No Line Breaks)

```powershell
$bytes = [System.IO.File]::ReadAllBytes("$env:USERPROFILE\.codeorbit-signing\codeorbit-release.jks")
$b64 = [Convert]::ToBase64String($bytes)
Set-Clipboard -Value $b64
Write-Host "Base64 keystore copied to clipboard ($($b64.Length) chars). Clear clipboard after pasting into GitHub Secrets."
```

*(Clear your clipboard once saved in GitHub Secrets: `Set-Clipboard -Value ""`.)*

### Optional: Local Release Builds via `android/key.properties`

If you want to build signed release APKs locally without setting environment variables every time, create `android/key.properties` (already listed in `.gitignore`):

```properties
storeFile=C:/Users/kamal/.codeorbit-signing/codeorbit-release.jks
storePassword=YOUR_KEYSTORE_PASSWORD
keyAlias=codeorbit
keyPassword=YOUR_KEY_PASSWORD
```

`android/app/build.gradle` checks environment variables (`CODEORBIT_KEYSTORE_PATH`, `CODEORBIT_KEYSTORE_PASSWORD`, `CODEORBIT_KEY_ALIAS`, `CODEORBIT_KEY_PASSWORD`) first, then `android/key.properties`.

---

## 3. Add GitHub Repository Secrets

1. Open `https://github.com/kamaleshio/code-orbit/settings/secrets/actions`.
2. Click **New repository secret** and add all four secrets:

| Secret Name | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Single-line Base64 output from Step 2 |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password chosen during `keytool -genkeypair` |
| `ANDROID_KEY_ALIAS` | Key alias (e.g. `codeorbit`) |
| `ANDROID_KEY_PASSWORD` | Key password for that alias |

GitHub Actions automatically masks secret values in workflow logs and clears the decoded keystore from `${RUNNER_TEMP}` after Gradle exits.

---

## 4. Create and Publish a New Release

1. Ensure `main` has all intended changes merged and committed.
2. Update `version:` in `pubspec.yaml` before releasing:
   - First public release (`1.0.0+1`): already set to `version: 1.0.0+1`.
   - Future updates **must** increment both the semantic version and the integer Android `versionCode` (for example `1.0.1+2`, `1.1.0+3`). Android rejects upgrades whose `versionCode` is not strictly greater than the installed version.
3. Run the release helper script from `D:\codeorbit` on branch `main`:

```powershell
.\scripts\release.ps1 -Version 1.0.0
```

`release.ps1` verifies clean Git status, `main` branch, `pubspec.yaml` alignment, and non-duplicate tags, then creates an annotated tag `v1.0.0` and pushes only the tag to `origin`. Wait 5–10 minutes for GitHub Actions to publish the release.

*(To test the full CI build and signing configuration manually without publishing a release, trigger **Release Android APK** via the GitHub Actions UI using **Run workflow** (`workflow_dispatch`).)*

---

## 5. How Users Download & Install the APK

1. Open https://github.com/kamaleshio/code-orbit/releases.
2. Under the latest release, expand **Assets** and tap **`CodeOrbit-vX.Y.Z.apk`**.
3. Open the downloaded `.apk` from Android Downloads/Files.
4. Allow **Install unknown apps** for the browser or Files app if Android prompts, then tap **Install**.

---

## 6. Verify APK Checksum & Signing Certificate

### Windows PowerShell Checksum Check
Download both `CodeOrbit-vX.Y.Z.apk` and `CodeOrbit-vX.Y.Z.apk.sha256` into the same folder, then run:

```powershell
$expected = (Get-Content .\CodeOrbit-v1.0.0.apk.sha256).Split(' ')[0].ToUpperInvariant()
$actual = (Get-FileHash .\CodeOrbit-v1.0.0.apk -Algorithm SHA256).Hash.ToUpperInvariant()
if ($actual -eq $expected) { "SHA-256 MATCH: $actual" } else { throw "CHECKSUM MISMATCH" }
```

### Linux / macOS Checksum Check

```bash
sha256sum -c CodeOrbit-v1.0.0.apk.sha256
```

### APK Certificate Fingerprint Verification

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\build-tools\34.0.0\apksigner.bat" verify --print-certs .\CodeOrbit-v1.0.0.apk
```

Confirm the printed SHA-256 certificate digest matches your original release keystore (`keytool -list -v -keystore codeorbit-release.jks -alias codeorbit`).

---

## 7. Preserving Your Signing Key for Future Updates

Android binds app identity to `(applicationId, signing certificate)`. Because CodeOrbit's package ID is `com.codeorbit.app`:

- **Never regenerate or overwrite `codeorbit-release.jks`.** If a future APK is signed with a different key, Android refuses in-place updates (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`) and forces users to uninstall first—wiping their local Drift SQLite practice database, sketches, and notes.
- Store offline backups of `codeorbit-release.jks`, its alias, and both passwords in **at least two independent secure locations** (e.g., an encrypted password manager attachment plus an encrypted offline USB/archive). Never store keystores inside Git repositories.

---

## 8. Troubleshooting Failed Builds

| Symptom | Cause & Fix |
|---|---|
| `Missing required Android signing secrets` | One or more of the 4 `ANDROID_KEYSTORE_*` secrets are missing or empty in GitHub Repository Settings -> Secrets -> Actions. |
| `Decoded keystore file is empty` or `Keystore was tampered with, or password was incorrect` | Re-encode `codeorbit-release.jks` as single-line Base64 without line breaks and verify `ANDROID_KEYSTORE_PASSWORD` / `ANDROID_KEY_PASSWORD` / `ANDROID_KEY_ALIAS`. |
| `Version mismatch: tag 'vX.Y.Z' targets 'X.Y.Z', but pubspec.yaml version is '...'` | Update `version: X.Y.Z+N` in `pubspec.yaml` on `main`, commit/push `main`, and re-run `release.ps1` with a new unused tag. |
| `GitHub Release 'vX.Y.Z' already exists` | Never reuse or overwrite an existing release tag. Bump `version:` (and increment `+BUILD`) and cut a new tag. |
| `dart format` or `flutter analyze` or `flutter test` failed | Run the Docker CI check locally before merging to `main`: `docker compose run --rm ci`. |
