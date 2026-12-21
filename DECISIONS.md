# Engineering Decisions (`DECISIONS.md`)

Recorded autonomously per Section 0.1.5 before implementing Phase 2–12 fixes on branch `audit/codeorbit-v2`.

1. **Git Branching & Baseline Snapshot**
   - Decision: Created branch `audit/codeorbit-v2` from `main` (`7e768e6`) and committed the pre-existing uncommitted worktree state (`788333c`) cleanly before Phase 1 writes, leaving `main` completely untouched. All subsequent phases commit sequentially on `audit/codeorbit-v2`.
   - Backups: Copied `code_orbit_backup_v1.db`, `code_orbit_backup_v2.db`, and `code_orbit_backup_v4.db` into `D:\codeorbit_backup\`.

2. **Database Schema Evolution (v7 -> v8, Additive & Non-Destructive)**
   - Decision: Keep the legacy `activities` table compatible during transition while introducing normalized core tables in **schemaVersion 8** (`problems`, `solve_records`, `github_push_state`, `sync_state`, `retry_queue`, `problem_catalog`, `recommendation_history`, `stones_owned`, `stones_equipped`, and registered `tombstones`).
   - Migration: Additive `onUpgrade` creates new tables and backfills `problems`, `solve_records`, and `github_push_state` from existing `activities`, `scratchpad_notes`, and `sketches` rows inside a single transaction, copying `stone_state`/`exo_state` into `stones_owned`/`stones_equipped` cleanly and setting `code_source = 'manual'` when `activities.source == 'manual'` or `'remote'` when synced with code. Every existing user row survives intact, verified directly against copied fixtures of `code_orbit_backup_v1.db`, `v2.db`, and `v4.db`.
   - Repository isolation: `AppDatabase` and DAOs are accessed strictly via repository classes (`ProblemRepository`, `SyncStateRepository`, `GitHubPushRepository`, `ActivityRepository`, `StudyWorkspaceRepository`, `StonesRepository`, `RecommendationRepository`, `SettingsRepository`). UI screens and Riverpod providers subscribe only to repository streams/methods.

3. **Networking & Typed Errors**
   - Decision: Introduce a single `ApiClient` in `lib/core/network/api_client.dart` backed by `Dio` with a sealed `AppNetworkError` hierarchy (`DeviceOffline`, `DnsFailure`, `Timeout`, `ServerUnavailable`, `AuthFailure`, `RateLimited`, `InvalidResponse`, `PartialFailure`, `LocalDatabaseFailure`).
   - Reachability: Perform a lightweight HTTP/HEAD or API endpoint check against the actual service instead of relying on `connectivity_plus` or catch-all exception mapping. Only genuine socket/DNS errors emit `DeviceOffline`/`DnsFailure`.
   - Single-flight & Persistent Retry: Maintain per-source async locks (`leetcode`, `codeforces`, `github`) and deduplicate concurrent identical GETs via an in-flight `Future` map; enqueue transient failed pushes/syncs into `retry_queue`.

4. **GitHub Authentication & Push Mechanism**
   - Decision: Use **GitHub OAuth Device Flow** with Client ID `Ov23liDGQLtAlhbHMhAb` read via `String.fromEnvironment('GITHUB_CLIENT_ID', defaultValue: 'Ov23liDGQLtAlhbHMhAb')` — zero client secret, requires no custom Android deep-link redirect activity, handles headless resumption cleanly via `WidgetsBindingObserver`, and exposes `X-OAuth-Scopes` accurately (`public_repo` default; `repo` only when private repository mode is explicitly selected with explanation).
   - Push mechanism:
     - Single/small file updates (1–2 files or explicit repair): **Contents API** (`GET /repos/{owner}/{repo}/contents/{path}` -> obtain `sha` -> `PUT` base64 content with `sha` on updates, skipping if content SHA/hash matches `last_pushed_content_hash`, retrying once on `409`/`422` SHA mismatch by re-fetching remote SHA).
     - Multi-file batch (>2 files / atomic folder commit): **Git Data API** (`blobs -> tree with base_tree -> commit -> updateRef`) creating one meaningful commit per batch while still checking `treeSha == baseTreeSha` to prevent empty commits and storing verified `commitSha` + `last_pushed_sha` per solve record.

5. **LeetCode Tiered Import (Resolving "46 vs 20")**
   - Decision: Implement explicit 3-tier architecture because unauthenticated LeetCode `recentAcSubmissionList` is capped server-side at ~20 records and never returns submission source code:
     - **Tier 1 (Username only)**: `matchedUser` profile stats (`totalSolved`, difficulty counts) + public `recentAcSubmissionList` + `questionDetail` metadata (`difficulty`, `topicTags`, `questionFrontendId`). Honestly displays DB-derived breakdown (`Detected: X`, `Imported: Y`, `With Code: Z`, `Need Code: W`, `Failed: F`) and `"Public profile says X solved. Public API exposed Y. Z need Tier 2 or manual import."`
     - **Tier 2 (User-initiated authenticated/file import)**: Option (a) Paste own `LEETCODE_SESSION` + `csrftoken` cookie (stored encrypted in `SecureStore`, never logged, one-tap clear) OR in-app session WebView (reads `HttpOnly` cookies via `CookieManager`); Option (b) Import LeetCode JSON/CSV data export file cleanly via file picker/parser (never bypassing anti-bot protections or scraping HTML).
     - **Tier 3 (Manual code entry/edit)**: In-app code editor/paste directly marks `code_source = 'manual'` and `code_locally_edited_at = now()`, protected from remote empty overwrites.

6. **Settings Cleanup & Reduced Motion**
   - Decision: Remove the Haptic Feedback setting, `UserProfile.hapticsEnabled` field, `AppHaptics` wrapper, and all `HapticFeedback.*` calls cleanly while leaving legacy SharedPreferences key `'settings_haptics_enabled'` ignored safely on read/cleared on full reset. Remove Orbit Ring Style selector & styling branches completely, fixing a single consistent orbital ring aesthetic while retaining full Exo-Hand & Stone collection visuals. Centralize Reduced Motion in `motionPolicyProvider` (`userReduceMotion || MediaQuery.disableAnimationsOf(context)`).

7. **Stones, Exo-Hand & 1080x1350 PNG Share**
   - Decision: Replace all duplicated stone painters (`_StoneScenePainter._drawHexGem`, plain SVG card icons lacking stage differentiation, empty `ExoHandPainter` sockets) with one `StoneDefinitionRegistry`, one `StoneWidget(definition, state, size)`, one `HandSlotLayout`, and one shared `ExoHandWidget(equippedStones, motionPolicy)` rendered across Collection showcase, Deploy finale, and `StoneShareCard` (`1080x1350` logical/pixel fixed offscreen capture target via `RepaintBoundary.toImage(pixelRatio: 3.0)` with preloaded local asset fonts & zero clipping).

8. **Scratchpad Canvas & Partial Eraser**
   - Decision: Represent strokes in normalized `0.0..1.0` canvas-space coordinates (`CanvasPoint(x, y, pressure)`) inside an immutable command history (`DrawStrokeCommand`, `PartialEraseCommand`, `ClearCanvasCommand`) rendered with two `CustomPainter` layers (cached committed `Picture`/`RepaintBoundary` + `ValueNotifier<LiveStroke?>` active stroke repainting with Catmull-Rom / quadratic midpoint smoothing + Ramer-Douglas-Peucker / distance decimation). Partial eraser computes exact line-segment vs circle-sweep intersections along the eraser path, splitting hit strokes cleanly at entry/exit intersection points and storing atomic before/after stroke snapshots in one undoable command. JSON format remains backward-compatible with legacy `{color, width, points:[{x,y}]}` records.

9. **Daily Recommendation & Curated Keyword Glossary**
   - Decision: Fetch public LeetCode problem catalog metadata cleanly into `problem_catalog` via `problemsetQuestionList` (working offline cleanly from cache and showing an explicit empty-offline state if cache is empty — zero fake problems shipped), compute deterministic date-seeded recommendations using the 7-factor + skip-penalty formula logged to `recommendation_history`, and ship a curated bundled `TopicConceptGlossary` mapping real LeetCode topic tags cleanly without fabricating problem statements.
