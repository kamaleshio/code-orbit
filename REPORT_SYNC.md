# Code Orbit Sync, GitHub & LeetCode Reliability Report

**Project:** Code Orbit (`d:\codeorbit`)  
**Date:** 2026-11-29  
**Latest Commit Series:** `f513a8d` -> `1ce9207` (`main`)

---

## 1. Fake Data Audit & Clean Start Verification

### Audit Findings (Before Fix)
1. **Cloud Sync Mock Device Entries (`lib/core/services/cloud_sync_service.dart`)** — Hardcoded mock secondary device records (e.g., `"Code Orbit Secondary (Tablet)"`) were fabricated instead of reflecting actual device sync state.
2. **Release Template Seeder (`lib/features/study_workspace/data/study_workspace_repository.dart`)** — `seedDefaultTemplatesIfEmpty()` inserted default `user_templates` rows (`is_default = 1`) in release code paths.
3. **Onboarding Prefills (`lib/features/onboarding/presentation/onboarding_screen.dart`)** — Placeholder personal values (`Kamalesh` / `kamalesh57`) appeared as default examples.
4. **Incomplete Reset (`lib/features/settings/presentation/controllers/settings_controller.dart`)** — `clearAllData()` did not purge all companion tables (`scratchpad_notes`, `sketches`, `topic_notes`, `user_templates`, `connected_accounts`, `repo_settings`, `reminder_settings`, `tombstones`, `deleted_entities`), `SecureStore`, and cosmetic/streak/goal `SharedPreferences` keys.

### Changes Applied (`f513a8d` & `1ce9207`)
- Removed hardcoded mock cloud device entries from `CloudSyncService`.
- Gated `seedDefaultTemplatesIfEmpty()` behind `if (!kDebugMode) return;` so release builds start empty.
- Added Drift DB migration (`v4 -> v5`, made idempotent for `v4 -> v6` in `1ce9207`): executes `DELETE FROM user_templates WHERE is_default = 1;` while leaving every `activities` row (`source = 'manual'` and `source = 'synced'`) untouched.
- **Suspicious Unproven Rows Decision:** Zero ambiguous `activities` rows needed manual user triage in schema migration because seeded data in release code paths was confined to `user_templates (is_default = 1)` rather than `activities`. All user/synced `activities` rows were preserved intact.
- Verified clean empty states for brand-new installs and post-`Erase All Local Data`: Dashboard (`0 streak`, `0 solved`, `0` Stardust), History (`No solves yet. Add your first problem`), Collection, and Insights all render empty cleanly (`test/unit/clean_start_test.dart`).

---

## 2. Step-by-Step Fixes & Commits

| Step | Scope | Commit |
| --- | --- | --- |
| 1 | Remove fake data, debug-only seeder, `v4->v5` migration, full `clearAllData()` reset | `f513a8d` |
| 2 | GitHub Device Flow without user Client ID (`kGithubClientId`), read-only `@username`, existing repo & create repo (`code-orbit-solutions`), test/disconnect | `09749d1` |
| 3 | Drift `v6` (`firstAcceptedAt`, `githubCommitUrl`, `lastSyncedSubmissionId`, `lastSyncAddedCount`), `titleSlug` dedup, `.toLocal()` normalization, 429/5xx backoff retry, startup auto-sync | `8042ce8` |
| 4 | `"Add Solved Problem"` chooser (`Solve on LeetCode` / `Log Manually`), WebView Accepted observer + GraphQL fallback, GitHub Contents API (`solutions/{Difficulty}/{0001-slug}/{0001-slug}.{ext}` + README), `pending_push` offline queue + backoff retry, History `"View on GitHub"` / `"Pending push"` chips | `3342ced` |
| 5 | Full-screen 2.5s skippable `AcceptedAndPushedOverlay` (`CustomPainter` checkmark -> flying file -> GitHub cloud ring pulse), light haptic, `"View commit"` + `"Continue"`, calm `"Saved. Will push when you are online."`, `reduceMotion` 300ms fade | `d50193f` |
| 6 | Explicit GitHub push consent prompt, `SessionWipeService` (Keystore + WebView `CookieManager` + `WebStorageManager`), secret redaction in `AppLogger`, explicit Privacy Policy copy | `28e5374` |
| 7 | Idempotent `v4->v6` column helper (`_addColumnIfMissing`), aligned tests, full `flutter analyze` + `317/317` passing suite | `1ce9207` |

---

## 3. How LeetCode Accepted Detection & Fallback Work (and Fragile Points)

### Detection Pipeline (`SolveOnLeetCodeScreen` + `LeetCodeSolveRecorder`)
1. **Primary Event Observer (In-App WebView):**
   - On page load finish (`onLoadStop`), injects a JavaScript hook wrapping `window.fetch` and `XMLHttpRequest.prototype.open`/`send`.
   - Watches strictly for responses matching `/submissions/detail/*/check/`.
   - When `state == 'SUCCESS'` or `status_code` is populated, extracts code via `window.monaco.editor.getModels()` (falling back to `.view-lines .view-line` DOM text) and selected language button (`button[id*="lang"], button[data-cy="lang-select"]`), posting JSON to Flutter via `onLeetCodeCheck`.
2. **Fallback Poller (`_pollRecentAcceptedFallback`):**
   - Captures a baseline most-recent `titleSlug` submission ID when opening the problem (`_baselineLatestSubmissionId`).
   - Allows manual `"Check"` trigger or GraphQL recent-Accepted lookup (using connected LeetCode username or logged-in WebView `/graphql` `userStatus`) to catch an Accepted solve if the page reload missed the XHR hook.
3. **Accepted-Only Guard (`LeetCodeSubmissionCheckEvent.isAccepted`):**
   - Only `isCompleted && (statusCode == 10 || statusMsg.toLowerCase() == 'accepted')` triggers database save and GitHub push.
   - Wrong Answer, Time Limit Exceeded, Runtime Error, and Compile Error increment an attempt banner locally and **never** save a solve, push to GitHub, or play the success overlay.
4. **Deduplication & Push Durability:**
   - Re-solving updates the single row matching `(platform, titleSlug)` via `ActivityDeduplicator`, preserving `firstAcceptedAt`.
   - On GitHub failure or offline state, the activity persists locally with `githubSyncState = 'pending_push'` and queues `retryPendingWithBackoff()`.

### Fragile Points
- **LeetCode Frontend Selectors & Editor Internals:** LeetCode can rename Monaco globals (`window.monaco.editor.getModels()`), DOM fallback classes (`.view-lines .view-line`), or language switcher attributes (`button[data-cy="lang-select"]`). If LeetCode obfuscates Monaco models, fallback DOM scraping may miss off-screen virtualized lines in very long files.
- **Submission Polling Endpoint Structure:** Relying on `/submissions/detail/{id}/check/` fields (`status_code == 10`, `status_msg`, `code`, `lang`, `status_runtime`, `status_memory`) assumes LeetCode preserves its existing check response contract.
- **Public Recent-AC Fallback Visibility:** If a user keeps their LeetCode profile private and hasn't stored a session cookie, public `recentAcSubmissionList` GraphQL fallback cannot verify new submissions independently of the WebView XHR hook.

### LeetCode Terms-of-Service Note
- Automated scraping or continuous background polling of LeetCode endpoints can violate LeetCode's Terms of Service. Code Orbit mitigates this by:
  - Running zero automated submission polling unless the user explicitly opens a problem inside `"Solve on LeetCode"` or manually triggers sync/check;
  - Observing only the user's own manual submit inside an interactive WebView session;
  - Using exponential backoff on rate limits (`429`/`5xx`) rather than aggressive retries;
  - Still, any third-party integration reading LeetCode GraphQL endpoints or intercepting WebView responses carries inherent ToS and breakage risk if LeetCode restricts client access.

---

## 4. Test Results & Verification Scope

Verified after final code edit (`1ce9207`) inside `codeorbit-builder`:

- **Static Analysis:** `flutter analyze` -> **`No issues found!`** (0 errors, 0 warnings, 0 infos)
- **Full Test Suite:** `flutter test` -> **`+317` passed, `0` failed, `0` skipped**

Key covered test areas:
- Repo link parsing (`test/integrations/github_repo_link_parser_test.dart`)
- Language extension mapping, 4-digit padding, slug sanitization (`test/unit/github_path_builder_test.dart`)
- `solutions/{Difficulty}/{id:04d}-{slug}/` path builder, README template, `Add:` vs `Update:` commit messages (`test/integrations/github_file_formatter_test.dart`)
- Mocked GitHub Contents API (`putFileContent`), unchanged content hash skip, offline `pending_push` -> online single retry (`test/integrations/github_sync_pipeline_test.dart`)
- Mocked GitHub OAuth Device Flow (`test/integrations/github_auth_client_test.dart`)
- Mocked LeetCode GraphQL & Auth clients + 429/5xx backoff + dedup + sync engine (`test/integrations/leetcode_client_test.dart`, `test/integrations/sync_engine_test.dart`, `test/unit/activity_deduplicator_test.dart`)
- Accepted-only guard rejecting Wrong Answer / TLE and preserving single row on re-solve (`test/integrations/leetcode_submission_detector_test.dart`)
- `AcceptedAndPushedOverlay` 2.5s choreography, tap-to-skip, calm offline `pendingPush` text, `reduceMotion` 300ms fade, `320px @ 1.3x` responsiveness (`test/widget/accepted_and_pushed_overlay_test.dart`)
- Token/cookie redaction in `AppLogger`, clean JSON/CSV exports, credential & WebView wipe in `SessionWipeService` (`test/integrations/security_privacy_test.dart`, `test/security/credential_leak_test.dart`)
- Clean start zero-state & `clearAllData()` reset (`test/unit/clean_start_test.dart`)

---

## 5. Emulator Screenshots (`report_screenshots/`)

All UI flows below were built (`flutter build apk --release --target-platform android-x64 --split-per-abi`), signed, installed, and verified on Android `emulator-5554`:

- **Clean Start & Reset (Step 1):**
  - [sync_step1_onboarding.png](report_screenshots/sync_step1_onboarding.png)
  - [sync_step1_fresh_dash.png](report_screenshots/sync_step1_fresh_dash.png)
  - [sync_step1_fresh_history.png](report_screenshots/sync_step1_fresh_history.png)
  - [sync_step1_fresh_collection.png](report_screenshots/sync_step1_fresh_collection.png)
  - [sync_step1_fresh_insights.png](report_screenshots/sync_step1_fresh_insights.png)
  - [sync_step1_after_erase.png](report_screenshots/sync_step1_after_erase.png)
- **GitHub Device Flow UI & Empty Client ID Guard (Step 2):**
  - [sync_step2_github_connect.png](report_screenshots/sync_step2_github_connect.png)
  - [sync_step2_empty_client_id_error.png](report_screenshots/sync_step2_empty_client_id_error.png)
- **LeetCode Sync & Offline Error Handling (Step 3):**
  - [sync_step3_connected_accounts.png](report_screenshots/sync_step3_connected_accounts.png)
  - [sync_step3_connect_final.png](report_screenshots/sync_step3_connect_final.png)
  - [sync_step3_connect_result.png](report_screenshots/sync_step3_connect_result.png)
- **Add Problem Chooser & Solve on LeetCode (Step 4):**
  - [sync_step4_add_chooser.png](report_screenshots/sync_step4_add_chooser.png)
  - [sync_step4_solve_leetcode.png](report_screenshots/sync_step4_solve_leetcode.png)
- **Success Celebration UI (Step 5 - Manual Flow):**
  - [sync_step5_manual_success.png](report_screenshots/sync_step5_manual_success.png)
- **Privacy Policy & Account/WebView Scrubbing (Step 6):**
  - [sync_step6_privacy_policy.png](report_screenshots/sync_step6_privacy_policy.png)
  - [sync_step6_disconnect_dialog.png](report_screenshots/sync_step6_disconnect_dialog.png)
  - [sync_step6_disconnect_done.png](report_screenshots/sync_step6_disconnect_done.png)

---

## 6. Unverified Live Network Flows (Blocked in Environment)

The following external end-to-end interactions could **not** be executed live in this environment and were therefore verified via unit/widget tests against mocked HTTP clients instead:

1. **Live GitHub OAuth Device Flow & Repository Push:** `kGithubClientId` is empty (`''`) pending an OAuth App Client ID provided via `--dart-define=GITHUB_CLIENT_ID=...` (or setting the constant), and the emulator had no external internet access (Wi-Fi `!`).
2. **Live LeetCode GraphQL Fetch & In-App WebView Submit-to-Push:** Without external network access and an interactive signed-in LeetCode account on the emulator, live `/submissions/detail/{id}/check/` interception and the triggered `AcceptedAndPushedOverlay` after a real browser submit could not run end-to-end on the device (the `AcceptedAndPushedOverlay` choreography, skip, offline copy, and `reduceMotion` were verified via `test/widget/accepted_and_pushed_overlay_test.dart`, while the manual log celebration was verified live on `emulator-5554`).
