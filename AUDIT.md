# CodeOrbit Comprehensive Engineering Audit (`AUDIT.md`)

**Branch:** `audit/codeorbit-v2` (branched from `main` at `7e768e6`, snapshot commit `788333c`)  
**Audited At:** 2026-12-16  
**DB Backups Created:** `D:\codeorbit_backup\{code_orbit_backup_v1.db, code_orbit_backup_v2.db, code_orbit_backup_v4.db}`  

---

## 0. Phase 0 Environment Check

| Check | Result |
|---|---|
| Host OS / Shell | Windows (PowerShell 5.1); host Dart SDK in WinGet; no host `flutter.bat` |
| Host Android Platform-Tools | Present at `C:\Users\kamal\AppData\Local\Android\Sdk\platform-tools\adb.exe` |
| Docker Toolchain (`codeorbit-test`) | **Flutter 3.27.3**, Dart **3.6.1**, DevTools 2.40.2 |
| `flutter doctor -v` (Docker) | Android toolchain **OK** (SDK `/opt/android-sdk`, OpenJDK 17.0.21, licenses accepted); Chrome/Linux desktop N/A; Network resources **OK** |
| Release Signing Config | `android/key.properties` not present on disk (`android/app/build.gradle:115-118` blocks unsigned release APK builds as designed) |
| `dart pub outdated` | Core deps current (`drift 2.28.2`, `flutter_riverpod 2.6.1`, `dio 5.7.0`, `flutter_secure_storage 9.2.4`, `workmanager 0.5.2`); `connectivity_plus` is **not** installed |

---

## 1. Feature -> Files -> Tables -> Providers / Services Dependency Map

### Database Tables (`lib/core/database/app_database.dart:23-45`, `schemaVersion = 7`)
1. `activities` (`lib/core/database/tables/activities_table.dart`) — `ActivityDao` (`activity_dao.dart`)
2. `reminder_settings` (`reminder_settings_table.dart`) — `ReminderSettingsDao`
3. `connected_accounts` (`connected_accounts_table.dart`) — `ConnectedAccountDao`
4. `scratchpad_notes` (`scratchpad_notes_table.dart`) — `ScratchpadDao`
5. `sketches` (`sketches_table.dart`) — `ScratchpadDao`
6. `topic_notes` (`topic_notes_table.dart`) — `StudyWorkspaceDao`
7. `user_templates` (`user_templates_table.dart`) — `StudyWorkspaceDao`
8. `repo_settings` (`repo_settings_table.dart`) — `RepoSettingsDao`
9. `stone_state`, `badge_state`, `exo_state` (`stone_tables.dart`) — `StoneDao`
10. `tombstones` — Created outside Drift via raw SQL in `UndoService._initTable()` (`lib/core/services/undo_service.dart:97-125`).

### Dependency Matrix
| Feature | Core Files | Tables Read/Written | Providers / Services |
|---|---|---|---|
| **Dashboard** | `dashboard_screen.dart`, `dashboard_controller.dart`, `streak_calculator.dart`, `dashboard_header.dart`, `difficulty_breakdown_card.dart`, `heatmap_12_weeks.dart`, `count_up_text.dart`, `weekly_orbit_ring.dart` | `activities`, `connected_accounts`, `repo_settings` (direct DAO), `stone_state`, `badge_state`, `exo_state`, `tombstones` | `allActivitiesStreamProvider`, `dashboardStatsProvider`, `allStatsProvider`, `userProfileProvider`, `rewardsProvider`, `pendingGitHubPushCountProvider`, `stonesSnapshotProvider`, `weeklyGoalProvider`, `platformFilterProvider`, `leetCodeImportPreferencesProvider`, `backgroundImportProvider`, `lastSyncedAtProvider`, `syncCoordinatorProvider`, `githubSyncPipelineProvider`, `undoServiceProvider`, `secureStoreProvider` |
| **History & Activity** | `history_screen.dart`, `activity_list_tile.dart`, `history_filter_sheet.dart`, `activity_repository.dart`, `activity_controller.dart`, `add_edit_activity_screen.dart`, `add_problem_chooser.dart` | `activities`, `tombstones` | `activityRepositoryProvider`, `allActivitiesStreamProvider`, `filteredActivitiesStreamProvider`, `activityByIdProvider` (duplicated!), `pagedActivitiesProvider`, `activityFilterProvider`, `undoServiceProvider`, `syncCoordinatorProvider` |
| **LeetCode Sync** | `leetcode_queries.dart`, `leetcode_public_client.dart`, `leetcode_auth_client.dart`, `leetcode_mapper.dart`, `leetcode_error_mapper.dart`, `deduplicator.dart`, `sync_engine.dart`, `connected_accounts_controller.dart`, `connect_account_sheet.dart`, `connected_accounts_screen.dart`, `leetcode_login_webview.dart`, `leetcode_manual_cookie_dialog.dart`, `solve_on_leetcode_screen.dart`, `leetcode_submission_detector.dart` | `activities`, `connected_accounts`, `repo_settings`, `tombstones` (raw SQL) | `leetCodePublicClientProvider`, `leetCodeAuthClientProvider`, `syncEngineProvider`, `syncCoordinatorProvider`, `backgroundImportProvider`, `leetCodeImportPreferencesProvider`, `connectedAccountsStreamProvider`, `SecureStore`, `CircuitBreaker` (`leetcode_public`, `leetcode_auth`) |
| **GitHub Auth & Push** | `github_auth_client.dart`, `github_auth_controller.dart`, `git_data_client.dart`, `github_file_formatter.dart`, `path_builder.dart`, `github_repo_link_parser.dart`, `github_http_logger.dart`, `github_repo_importer.dart`, `github_sync_pipeline.dart`, `github_repo_screen.dart` | `activities`, `repo_settings`, `scratchpad_notes`, `sketches`, `connected_accounts`, `tombstones` | `gitDataClientProvider`, `githubAuthClientProvider`, `githubRepoImporterProvider`, `githubSyncPipelineProvider`, `repoSettingsStreamProvider`, `gitHubLastPushSummaryProvider`, `pendingGitHubPushCountProvider`, `gitHubUserFutureProvider`, `githubDeviceFlowProvider`, `gitHubReconnectRequiredProvider`, `gitHubRepoSkippedProvider`, `SecureStore`, `CircuitBreaker` (`github_auth`, `github_git_data`) |
| **Collection, Stones, Exo-Hand & PNG** | `collection_screen.dart`, `rewards_catalog.dart`, `rewards_service.dart`, `stone_models.dart`, `stone_evaluator.dart`, `stone_reconciliation_service.dart`, `stones_controller.dart`, `stones_tab.dart`, `exo_hand_showcase.dart`, `exo_hand_painter.dart`, `stone_gem_painter.dart`, `stone_detail_sheet.dart`, `stone_share_card.dart`, `stone_unlock_overlay.dart`, `stone_unlock_painters.dart`, `stone_stage_up_overlay.dart`, `deploy_finale_overlay.dart`, `deploy_hold_button.dart`, `singularity_avatar_frame.dart`, `rarity_badge_emblem.dart` | `activities`, `stone_state`, `badge_state`, `exo_state`, SharedPreferences | `stoneDaoProvider`, `stoneReconciliationServiceProvider`, `stonesSnapshotProvider`, `stonesActionControllerProvider`, `rewardsProvider`, `userProfileProvider` |
| **Study Workspace & Scratchpad** | `study_workspace_screen.dart`, `study_workspace_controller.dart`, `study_workspace_repository.dart`, `sketch_model.dart`, `sketch_canvas.dart`, `scratchpad_view.dart`, `problem_statement_view.dart`, `code_viewer.dart`, `topics_view.dart`, `default_templates.dart`, `html_markdown_parser.dart` | `activities`, `scratchpad_notes`, `sketches`, `topic_notes`, `user_templates` | `studyWorkspaceRepositoryProvider`, `problemNoteStreamProvider`, `sketchesStreamProvider`, `topicNoteStreamProvider`, `topicTemplatesStreamProvider`, `activityByIdProvider` (`study_workspace_screen.dart:13`) |
| **Insights** | `insights_screen.dart` | `activities` | `allActivitiesStreamProvider`, `allStatsProvider`, `syncCoordinatorProvider` |
| **Settings & Diagnostics** | `settings_screen.dart`, `settings_controller.dart`, `diagnostics_screen.dart`, `diagnostics_cards.dart`, `recently_deleted_screen.dart`, `reminders_screen.dart`, `export_service.dart`, `session_wipe_service.dart`, `health_service.dart`, `user_profile_service.dart` | All 11 tables + `tombstones`/`deleted_entities`, SharedPreferences, `SecureStore` | `settingsRepositoryProvider`, `weeklyGoalProvider`, `reminderSettingsStreamProvider`, `userProfileProvider`, `cloudSyncProvider`, `healthServiceProvider`, `ExportService`, `SessionWipeService` |
| **Background Sync** | `background_sync_service.dart`, `main.dart:93-95`, `app.dart:29-63` | `activities`, `connected_accounts`, `repo_settings`, `scratchpad_notes`, `sketches` | `BackgroundSyncService` (WorkManager isolate builds separate `AppDatabase`, `SyncEngine`, `GitDataClient`, `GitHubSyncPipeline`) |

---

## 2. Specific Pattern & Grep Audit

### 2.1 Limits, `.take(`, `pageSize`, and Hardcoded Bounds
- `dashboard_screen.dart:782`: `displayedActivities.take(3)`
- `insights_screen.dart:94`: `weakest.take(3)`; `:1054`: `sortedTopics.take(6)`
- `github_repo_screen.dart:874`: `titles.take(8)`
- `diagnostics_screen.dart:112`: `recentLogs.reversed.take(30)`
- `leetcode_public_client.dart:174`: `int limit = 20` on `recentAcSubmissionList`; `:224`: `'limit': 10` on `searchProblemset`
- `leetcode_auth_client.dart:283, 428, 446-447`: `pageSize = 20`, `limit = 20`, `maxPages: since == null ? null : (limit / 20).ceil().clamp(1, 100)`
- `platform_provider.dart:83`: `int limit = 20`
- `sync_engine.dart:295`: `pageSize: 20`; `:401`: `limit: useFullLeetCodeFetch ? 2000 : 100`
- `solve_on_leetcode_screen.dart:215, 278`: `limit: 5`
- `codeforces_client.dart:149, 167, 187, 204`: `limit: 5000`, `pageSize = 1000`
- `activity_dao.dart:269, 324, 368, 374`: `limit = 30`, `LIMIT $limit` (`10`)
- `activity_controller.dart:190`: `pageSize = 30`
- `github_sync_pipeline.dart:541`: `const batchSize = 20`
- `git_data_client.dart:265, 308`: `perPage = 30`, `perPage: 100`

### 2.2 `HapticFeedback` & Orbit Ring Style Usages
- `lib/core/utils/haptics.dart:3-15` calls `HapticFeedback.*` directly without checking `UserProfile.hapticsEnabled`. Called from ~35 sites (`app_button.dart:128,395`, `app_snackbar.dart:16,33,50,67`, `undo_service.dart:415`, `add_edit_activity_screen.dart`, `dashboard_screen.dart:796`, `history_screen.dart:76`, `onboarding_screen.dart`, `collection_screen.dart`, `success_moment_sheet.dart`, `settings_screen.dart` including line `1256` on the haptics toggle, `diagnostics_screen.dart`, `recently_deleted_screen.dart`, `reminders_screen.dart`, `study_workspace_screen.dart`, `problem_statement_view.dart`, `code_viewer.dart`, `scratchpad_view.dart`, `sketch_canvas.dart`, `topics_view.dart`, stone overlays).
- `orbitRingStyle` is stored in `user_profile_service.dart:9,27,70,137,160,203-211` (`'profile_orbit_ring_style'`), exposed in `onboarding_screen.dart:900-1028` and `settings_screen.dart:1128-1155`, and only checked once at `settings_screen.dart:725,738`. Dead ring-skin models exist in `rewards_catalog.dart:274-321` & `rewards_service.dart:357-390`.

### 2.3 Connectivity Checks & Catch-All Network Error Strings
- `connectivity_plus` is **absent** from `pubspec.yaml` and unused across `lib/`.
- However, generic `catch (_)` blocks falsely tell users *"Check your internet connection"* on any unexpected exception:
  - `connected_accounts_controller.dart:603-608` (`refreshAllAndCheckStatus` catches all non-`TimeoutException` exceptions -> `'Sync failed. Check your internet connection and retry.'`)
  - `dashboard_screen.dart:109`, `history_screen.dart:111`, `insights_screen.dart:181`, `settings_screen.dart:695`, `stones_tab.dart:151`, `collection_screen.dart:240,630,970` all display `'Sync failed. Please check your connection and retry.'`.

### 2.4 Reproduction / Trace of the "46 vs 20" LeetCode Bug (with Unauthenticated API Reality)
**Public (Unauthenticated) GraphQL Behavior Verified (`lib/features/integrations/data/leetcode/leetcode_queries.dart`, `leetcode_public_client.dart`):**
1. **`matchedUser` profile query (`leetcode_queries.dart:6-45`)**: Returns `submitStatsGlobal.acSubmissionNum` (`All` = **46** total solved, plus Easy/Medium/Hard counts, calendar counts, tag counts). **No submission slugs or code.**
2. **Written into DB (`sync_engine.dart:120, 141, 249-250, 510-511`)**: `connected_accounts.platform_total_solved = 46`.
3. **`recentAcSubmissions` query (`leetcode_queries.dart:80-89`)**: `LeetCodePublicClient.fetchRecentAcceptedSubmissions` (`leetcode_public_client.dart:173-182`) sends `limit: 100` (from `sync_engine.dart:401`), or `limit: 2000` if `reconcileUnmatched`. **LeetCode's unauthenticated `recentAcSubmissionList` server-side cap returns at most `20` recent submissions.**
4. **Resulting local counts**: `fetched 20 -> unique <=20 (via ActivityDeduplicator slug merge) -> stored <=20 -> Dashboard Total Solved shows <=20` (because `computeStatsFromActivities` at `dashboard_controller.dart:18-88` counts rows in `activities` and never sets `StreakStats.headlineTotalSolved`), while `DashboardScreen` banner (`dashboard_screen.dart:275-294, 1559-1572`) displays `"20 of 46 solves imported."`
5. **Authenticated Tier 2 issues**: `SyncCoordinator.syncPlatform`, `ConnectAccountSheet`, and `ConnectedAccountsScreen` still wrap `syncAccount` in `.timeout(Duration(seconds: 45))` (`connected_accounts_controller.dart:505`, `connect_account_sheet.dart:72`, `connected_accounts_screen.dart:45`), aborting large history imports cleanly while misreporting `"15 seconds"`. Multi-language `(slug, language)` results from `LeetCodeAuthClient` are collapsed in `SyncEngine` by `(platform, slug)` alone, overwriting earlier language code.

---

## 3. Audit Findings Catalog

| ID | Symptom | Root Cause (`file:line`) | Severity | Fix Phase |
|---|---|---|---|---|
| **DB-01** | Schema lacks separate normalized `problems`, `solve_records`, `github_push_state`, `sync_state`, `retry_queue`, `recommendation_history`, `problem_catalog` tables & UNIQUE constraints | `activities` holds mixed problem+solve+push columns without `UNIQUE(platform, platform_problem_id)`; `connected_accounts` & `sketches` lack UNIQUE keys; `tombstones` is lazy raw SQL (`activities_table.dart:12-52`, `app_database.dart:23-36`, `undo_service.dart:97-125`) | **High** | Phase 2.1 |
| **DB-02** | Multi-step DB writes lack atomic transactions & `MigrationManager` backup path fails on mobile | `MigrationManager` uses relative `VACUUM INTO` (`migration_manager.dart:21-33`); `onRollback` unused (`app_database.dart:79-83`); `SyncEngine` (`369-530`), `UndoService` (`215-305`), `GitHubSyncPipeline` (`558-627`), `StoneReconciliationService` (`89-204`) lack wrapping transactions | **High** | Phase 2.1 |
| **DB-03** | `RepoSettingsDao.watchSettings()` crashes with `StateError` if row absent (fresh install / post-erase) | Uses `.watchSingle()` on empty table (`repo_settings_dao.dart:39-42`, `settings_controller.dart:88`) | **High** | Phase 2.1 |
| **DB-04** | UI screens & controllers bypass repositories and call DAOs/tables directly | `dashboard_screen.dart:124`, `onboarding_screen.dart:289`, `github_repo_screen.dart:474`, `solve_on_leetcode_screen.dart:209`, `activity_controller.dart:133-155`, `study_workspace_screen.dart:13-17`, `export_service.dart:166` | **Medium** | Phase 2.1 / 11 |
| **NET-01** | Non-network failures falsely reported as `"Sync failed. Check your internet connection"` & timeouts claim `"15 seconds"` on 45s timers | Catch-all `catch (_)` in `connected_accounts_controller.dart:603-608` & UI screens (`dashboard_screen.dart:109`, `history_screen.dart:111`, etc.); hardcoded `"15s"` string on 45s timeouts (`connected_accounts_controller.dart:505-512`) | **High** | Phase 2.2 |
| **NET-02** | `CircuitBreaker` trips on non-transient 4xx/`FormatException`, not shared across clients/isolates, & `ApiClient` lacks jitter/dedup/persistent retry queue | Each client instantiates separate Dio & breaker (`leetcode_public_client.dart:23-44`, `leetcode_auth_client.dart:23-49`, `git_data_client.dart:135-161`, `background_sync_service.dart:33-52`); no sealed typed error hierarchy or in-flight GET dedup | **High** | Phase 2.2 |
| **NET-03** | `CodeforcesClient._get` lacks retry/backoff on `429`/`5xx`; `GitDataClient.getRef`/`getFileContent` bypass `_runWithRetry` | `codeforces_client.dart:79-117`, `git_data_client.dart:603-632, 739-759` | **Medium** | Phase 2.2 |
| **LC-01** | 46 vs 20 mismatch lacks honest Tier 1/2/3 breakdown, file import fallback (JSON/CSV export), and clear UI counts from DB | Public `recentAcSubmissionList` caps at 20 (`leetcode_public_client.dart:174`); Dashboard banner hides detailed Imported/With-Code/Need-Code/Failed breakdown & lacks LeetCode data-export import path | **High** | Phase 3 |
| **LC-02** | Authenticated LeetCode sync re-scans all pages every run, killed by 45s UI timeout, and overwrites multi-language solves | `useFullLeetCodeFetch` ignores `since` whenever `mode == 'authenticated'` (`sync_engine.dart:261-264`); UI applies 45s timeout (`connected_accounts_controller.dart:505`); `ActivityDeduplicator` merges by `(platform, slug)` overwriting other language (`sync_engine.dart:607`) | **High** | Phase 3 |
| **LC-03** | Missing-code problems not clearly listed/actionable as existing problem records needing manual/file/Tier-2 code | Missing-code dialog in `github_repo_screen.dart:874` truncates `.take(8)` and lacks manual code / file import / Tier 2 retry actions | **Medium** | Phase 3 |
| **GH-01** | GitHub repo creation doesn't wait for verifying `GET /repos/{owner}/{repo}`, and `GitHubFileFormatter` ignores `useLanguageFolders`/`useTimestampFilenames` | `git_data_client.dart:363-393` returns `POST /user/repos` without verification GET; `github_file_formatter.dart:186-207` skips `GitHubPathBuilder.buildSolutionFilePath`; `GitDataClient.listUserRepositories` uses single `page=1` (`git_data_client.dart:303-312`) | **Medium** | Phase 4 |
| **GH-02** | GitHub push doesn't distinguish small Contents API updates vs batch Git Data commits with per-file verification & SHA-conflict retry on Contents PUT | `git_data_client.dart:645-705` has no 409-SHA-refresh retry in `putFileContent`; `github_sync_pipeline.dart` lacks full pushed/updated/unchanged/skipped/failed breakdown + failed-only retry | **Medium** | Phase 4 |
| **REF-01** | Concurrent pull-to-refresh / Sync Now / tap calls can race across `DashboardScreen`, `HistoryScreen`, `InsightsScreen`, `CollectionScreen`, `SettingsScreen` | Each screen manages independent `_isSyncing` booleans and directly calls `refreshAllAndCheckStatus()` or `engine.syncAccount` without UI-level single-flight controller (`dashboard_screen.dart:77`, `settings_screen.dart:670`) | **Medium** | Phase 5 |
| **SET-01** | Haptic Feedback toggle doesn't work & haptics must be removed globally; Orbit Ring Style is dead/partial chrome | `haptics.dart:3-15` fires `HapticFeedback.*` on ~35 sites ignoring `hapticsEnabled`; `orbitRingStyle` (`user_profile_service.dart:9`, `onboarding_screen.dart:900`, `settings_screen.dart:1128`) only colors 1 avatar ring | **Medium** | Phase 6 |
| **SET-02** | Reduced Motion ignored by `EmptyState`, `DashboardScreen` confetti, `AppButton`, `SuccessMomentSheet`, and half the animations split between `MediaQuery` vs `UserProfile` | No single `motionPolicyProvider`; `empty_state.dart:30`, `dashboard_screen.dart:88`, `app_button.dart:72`, `animated_check_badge.dart:21` animate when reduced motion is enabled | **Medium** | Phase 6 |
| **SET-03** | CSV export misses `solved_at`, `has_solution`, `language`, `url`, `platform_id` columns, misses UTF-8 BOM, uses LF instead of CRLF, and `clearAllData` leaks stale prefs | `export_service.dart:39-58, 220-255` exports 9 older columns without BOM; `settings_controller.dart:109-130` deletes wrong key `'user_display_name'` instead of `'profile_display_name'` | **Medium** | Phase 6 |
| **STN-01** | Stone artwork duplicated across 6 places; Exo-Hand showcase (`redGauntletPhoto`+SVGs) doesn't match Share Card (`ExoHandPainter`); `ExoHandPainter` doesn't render slotted stone gems at all | `stones_tab.dart:392`, `exo_hand_showcase.dart:305`, `stone_gem_painter.dart:9`, `stone_unlock_painters.dart:351`, `exo_hand_painter.dart:116`, `stone_share_card.dart:146`; `capturePngBytes` uses `pixelRatio: 2.5` at `360px` instead of `1080x1350`; `_fullStackPreview` defaults `true` (`exo_hand_showcase.dart:41`) | **High** | Phase 7 |
| **PAD-01** | **Drawing in Scratchpad throws `UnsupportedError`!** Plus no partial eraser, undo/redo wiped on save rebuild, and raw pixel coords break on resize/rotation | `sketch_canvas.dart:83-84` mutates `List.unmodifiable(_strokes)`; no geometry partial eraser (`sketch_canvas.dart:156` clears all); `scratchpad_view.dart:308` rebuilds `initialModel` resetting `_undoStack` | **Critical** | Phase 8 |
| **REC-01** | Daily Recommendation feature & public LeetCode catalog cache do not exist | No catalog table/fetch/scoring engine (`insights_screen.dart:40` has basic coach heuristic only); `study_workspace_repository.dart:181` skips default templates in release builds (`if (!kDebugMode) return;`) | **High** | Phase 9 |
| **INFO-01** | Curated Keyword/Topic Glossary missing; Problem Info view lacks explicit "Concepts for this topic" and offline statement fallback clarity | `topics.dart` has enum names only; `problem_statement_view.dart:164` parses `notes` only | **Medium** | Phase 10 |
| **SCR-01** | `DiagnosticsScreen` shows hardcoded fake integration metrics; `StorageGuard` returns fake `100MB`; `CloudSyncNotifier` simulates fake network delays; `Insights` draws stub bars on zero-solve weeks | `diagnostics_screen.dart:138`, `diagnostics_cards.dart:165-175`, `storage_guard.dart:24-53`, `cloud_sync_service.dart:161,214,294`, `insights_screen.dart:778` | **High** | Phase 11 |
