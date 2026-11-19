# Phase 5: Resilience Report

## Executive Summary
Phase 5 implements comprehensive resilience engineering across Code Orbit. External calls, platform interactions, database migrations, lifecycle events, and UI actions are now protected against timeouts, cascading failures, accidental duplicate clicks, mid-transaction failures, and application-level crashes. A branded recovery UI replaces default error screens, and Docker containers now enforce graceful shutdown grace periods and image rollback capabilities.

---

## 40-Checklist Items Addressed (Phase 5)

| # | Item | Status | Files Changed | Proof / Verification Command |
|---|---|---|---|---|
| 27 | Request Timeouts | **DONE** | `lib/core/utils/async_timeout.dart`, `lib/core/utils/url_validator.dart`, `lib/core/services/notification_service.dart`, `lib/features/history/presentation/widgets/activity_list_tile.dart` | `test/unit/async_timeout_test.dart` passes. Verified timeouts on `url_launcher`, notifications, and queries with friendly `OperationTimeoutException`. |
| 29 | Circuit Breakers | **DONE** | `lib/core/services/circuit_breaker.dart`, `lib/core/services/notification_service.dart`, `lib/features/settings/presentation/settings_screen.dart` | `test/unit/circuit_breaker_test.dart` passes. Verified `closed` $\rightarrow$ `open` (after 3 failures) $\rightarrow$ `halfOpen` (after cooldown) $\rightarrow$ `closed`/`open`. Persistent actionable warning banner rendered in Settings. |
| 31 | Auto-restart & Recovery Screen | **DONE** | `lib/core/widgets/app_recovery_screen.dart`, `lib/main.dart`, `docker-compose.yml` | `test/widget/app_recovery_screen_test.dart` passes. Docker container `restart: unless-stopped`. Branded `AppRecoveryScreen` wired into `ErrorWidget.builder` and `runZonedGuarded`. |
| 36 | Client-side Rate Limit / Throttling | **DONE** | `lib/core/utils/action_throttler.dart`, `lib/features/activity/presentation/add_edit_activity_screen.dart`, `lib/features/settings/presentation/settings_screen.dart` | `test/unit/action_throttler_test.dart` passes. Double-taps on activity save, reminder toggles, and CSV exports throttled within 800ms window. |
| 37 | Graceful Shutdown & Transactional Writes | **DONE** | `lib/core/database/daos/activity_dao.dart`, `lib/main.dart`, `docker-compose.yml` | `test/unit/transactional_write_test.dart` passes. `AppLifecycleListener` flushes WAL checkpoints on pause/detach. Multi-entry batch inserts run inside SQLite transaction; mid-transaction failure aborts completely. `stop_grace_period: 10s` in Docker Compose. |
| 38 | One-Click Rollback & Safe Migrations | **DONE** | `lib/core/database/migration_manager.dart`, `lib/core/database/app_database.dart`, `Makefile` | `test/unit/migration_rollback_test.dart` passes. Pre-migration SQLite backup taken before upgrades; deliberately failing migration automatically restores previous state. `make rollback TAG=<version>` added to Makefile. |

---

## Detailed Implementation Breakdown

### 1. Request Timeouts (Item 27)
- **`AsyncTimeout` utility** (`lib/core/utils/async_timeout.dart`):
  - Wraps Futures with strict timeout bounds (URL launching: 4s, Notifications: 5s, DB queries: 6s, CSV exports: 8s).
  - Emits structured JSON error logs via `AppLogger` upon timeout expiration.
  - Throws domain `OperationTimeoutException` or returns configured `onTimeout` fallbacks to avoid hanging UI threads.
- Unified URL launch operations via `UrlValidator.launchWebUrl` across the entire app.

### 2. Circuit Breakers (Item 29)
- **`CircuitBreaker` state machine** (`lib/core/services/circuit_breaker.dart`):
  - Implements `closed`, `open`, and `halfOpen` states.
  - Automatically trips to `open` after 3 consecutive failures, shedding downstream load for a 30-second reset timeout.
  - Transitions to `halfOpen` for probe verification; probe success resets to `closed`, while probe failure immediately re-trips.
- **Notification Protection & UI**:
  - Integrated into `NotificationService` scheduling, canceling, and permission checks.
  - Exposed via `notificationCircuitBreakerProvider`.
  - When open, `SettingsScreen` renders a prominent warning banner with real cooldown status and a working "Reset" button.

### 3. Auto-Restart on Crash & Recovery Screen (Item 31)
- **Branded Recovery Screen** (`lib/core/widgets/app_recovery_screen.dart`):
  - Replaces default Flutter red/grey error boxes via `ErrorWidget.builder = (details) => AppRecoveryScreen(details: details);`.
  - Styled with Code Orbit dark theme, Orbit logo, friendly reassuring message ("No practice data was lost"), collapsible diagnostic stack trace, and a working "Restart Code Orbit" button.
- **Root Error Guarding**:
  - `main()` executes inside `runZonedGuarded` with global exception forwarding to `AppLogger` and `errorSpikeTracker`.
  - Container reliability enforced via `restart: unless-stopped` in `docker-compose.yml`.

### 4. Client-Side Throttling & Rate Limiting (Item 36)
- **`ActionThrottler`** (`lib/core/utils/action_throttler.dart`):
  - Prevents rapid double-taps and concurrent invocation on critical actions.
  - Applied to `AddEditActivityScreen` form submission (`save_activity`), `SettingsScreen` reminder toggle (`toggle_reminder`), and CSV export (`export_data`).

### 5. Graceful Shutdown & Transactional Writes (Item 37)
- **Lifecycle Integration** (`lib/main.dart`):
  - `AppLifecycleListener` handles `onPause`, `onDetach`, and `onExitRequested`.
  - Flushes SQLite write-ahead log journals via `PRAGMA wal_checkpoint(TRUNCATE);` before exiting and closes database connection cleanly.
- **Transactional Atomic Batching** (`lib/core/database/daos/activity_dao.dart`):
  - Added `insertActivitiesBatch` executing within `transaction(() async { ... })`.
  - Verified by unit tests that an abort/exception mid-transaction rolls back all batch entries completely, leaving the SQLite database untouched.
- **Docker Compose**:
  - Added `stop_grace_period: 10s` to prevent abrupt SIGKILL terminations.

### 6. One-Click Rollback & Safe Migrations (Item 38)
- **`MigrationManager`** (`lib/core/database/migration_manager.dart`):
  - Takes a pre-migration snapshot (`VACUUM INTO 'code_orbit_backup_v$from.db'`) before executing schema upgrades.
  - Invokes rollback restorations if any migration step fails.
  - Verified with deliberately corrupt SQL migrations.
- **Makefile Deployment Target**:
  - Added `make rollback TAG=<version>` for rolling back Docker preview images to specific version tags.

---

## Real Measurements & Gate Verification

| Metric | Phase 4 | Phase 5 | Delta |
|---|---|---|---|
| **Total Test Suite** | 73 tests | **94 tests** | **+21 tests (+28.8%)** |
| **Dart Format** | 100% compliant | **100% compliant** (105 files clean) | Clean |
| **Flutter Analyze** | 0 warnings | **0 warnings, 0 errors** | Clean |
| **Docker CI Execution** | Clean (exit code 0) | **Clean (exit code 0)** | Passed |
| **Third-Party Dependencies** | 0 new packages | **0 new packages** | Strict rule preserved |

### Verification Command & Output
```bash
$ docker compose run --rm ci
...
[INFO] Succeeded after 1m 32s with 994 outputs (2056 actions)
Formatted 105 files (0 changed) in 3.46 seconds.
Analyzing app...
No issues found! (ran in 14.7s)
...
00:44 +94: All tests passed!
```

---

## Limits & What Could Not Be Verified in Docker
- Native Android 13+ runtime notification permissions and exact alarm triggers cannot be fired inside a headless Linux Docker container without physical hardware or an attached Android device. Tests use mocked platform channels and SQLite in-memory test harnesses.
- iOS-specific Darwin notifications require macOS and Xcode, which cannot be hosted inside Docker on Windows/Linux hosts.
