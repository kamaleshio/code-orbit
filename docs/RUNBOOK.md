# Code Orbit – Production Incident Runbook (Item 39)

This runbook provides actionable, step-by-step guidance for diagnosing, remediating, and preventing incidents across the Code Orbit mobile application and its Docker-based web preview infrastructure.

---

## Quick Reference Escalation & Diagnostics

1. **In-App Telemetry**: Navigate to `Settings` > `About` > `Diagnostics` (`/settings/diagnostics`) to inspect:
   - Database health (`PRAGMA quick_check;`)
   - Schema version
   - Crash-free session rate
   - p95/p90 latency percentiles
   - Storage headroom
   - Export structured logs via system share sheet
2. **Container Logs**:
   - Web preview: `docker compose logs --tail=100 -f web`
   - Nginx health endpoint: `curl -I http://localhost:8080/healthz`
3. **Rollback**:
   - `make rollback TAG=<version>`

---

## Incident Scenarios

### 1. App Will Not Start / White Screen / Boot Crash
- **Symptom**: Application displays an infinite splash screen, flashes white, or terminates immediately on launch.
- **Diagnosis**:
  1. Check structured logs via `AppLogger` or Android `logcat -s flutter`.
  2. Inspect whether `SessionTracker` flagged an abnormal termination on prior launch.
  3. Determine if database initialization in `AppDatabase` encountered an unmigrated table or locking issue (`databaseProvider`).
- **Fix**:
  1. The app automatically intercepts unhandled errors with `AppRecoveryScreen` via `ErrorWidget.builder` and `runZonedGuarded`. Tap **Restart Code Orbit** on the recovery screen.
  2. If the SQLite database file cannot be opened, the app's `MigrationManager` / `HealthService` detects the condition. Clear corrupted session state or reinstall if cache is unreadable.
- **Prevention**:
  - All startup routines in `main.dart` are bounded with `AsyncTimeout`.
  - Non-critical services (`NotificationService`, `LogRotationService`) initialize asynchronously without blocking initial frame render.

---

### 2. Database Integrity or Migration Error (`SQLITE_CORRUPT`, Schema Mismatch)
- **Symptom**: Queries throw SQLite errors, `PRAGMA quick_check;` reports errors, or records fail to save.
- **Diagnosis**:
  1. Open `Settings` > `Diagnostics` to view SQLite integrity check status.
  2. Check `AppLogger` records for `event: migration_aborted_rolling_back` or `dao_insert_failed`.
- **Fix**:
  1. Code Orbit takes an automatic backup snapshot (`code_orbit_backup_v{version}.db`) before every schema upgrade using `VACUUM INTO`.
  2. In case of migration failure, `MigrationManager.migrateWithRollback` restores the pre-migration snapshot automatically.
  3. If manual reset is necessary, navigate to `Settings` > `Clear Everything` to reset tables cleanly.
- **Prevention**:
  - All migrations are versioned and audited (`schemaVersion = 2`).
  - Batch mutations in `ActivityDao.insertActivitiesBatch` execute inside SQLite transactions with automatic rollback on error.

---

### 3. Daily Reminders Not Firing
- **Symptom**: User scheduled a reminder (e.g. 20:00), but notifications never appear on device.
- **Diagnosis**:
  1. Open `Settings` > `Reminders`. Check if the **Reminders Paused (Circuit Open)** banner is visible.
  2. Verify notification permission in Android / iOS system settings:
     - Android 13+ (API 33+): `POST_NOTIFICATIONS` runtime permission.
     - Android 12+ (API 31+): Exact alarm permission (`SCHEDULE_EXACT_ALARM`).
  3. OEM Battery Optimization: Android OEM task killers (MIUI, OneUI) may suppress background timers if the app is not battery-unrestricted.
- **Fix**:
  1. If circuit breaker tripped due to consecutive exceptions: Tap **Reset** on the reminder warning banner in Settings.
  2. Re-grant notification permissions in system settings.
  3. Disable aggressive battery optimization for Code Orbit under device Settings > Apps > Code Orbit > Battery > Unrestricted.
- **Prevention**:
  - `NotificationService` validates permissions before scheduling and handles permission denial gracefully.
  - Alarms are configured with `AndroidScheduleMode.exactAllowWhileIdle` to fire reliably across Android Doze modes.

---

### 4. CSV Export Fails
- **Symptom**: Tapping "Export Activities to CSV" shows an error snackbar or fails to present the system share sheet.
- **Diagnosis**:
  1. Inspect available disk storage via `StorageGuard`. If storage is under 10 MB, `StorageGuard` raises `StorageFullException`.
  2. Check `AsyncTimeout` logs for `operation_timeout` on export (capped at 8 seconds).
  3. Verify share sheet platform intent availability.
- **Fix**:
  1. Free up device storage if device storage is critically constrained (<10 MB).
  2. Re-attempt export; `ActionThrottler` prevents duplicate concurrent export workers.
- **Prevention**:
  - CSV string generation runs in a background compute isolate (`compute(ExportService.generateCsv, ...)`) to prevent UI frame freezing on datasets with thousands of activities.

---

### 5. Storage Full (`SQLITE_FULL` / Pre-flight Guard)
- **Symptom**: Problem saves fail with `StorageFullException` or friendly snackbar: "Device storage is critically full".
- **Diagnosis**:
  1. `StorageGuard.checkAvailableStorage()` performs a pre-flight probe write before write operations.
  2. Diagnostics screen displays real available megabytes.
- **Fix**:
  1. User frees device storage space.
  2. Code Orbit automatically caps structured diagnostic log files at 256 KB x 5 rotation files (1.28 MB maximum total).
- **Prevention**:
  - Log rotation service automatically deletes oldest log chunks when rotation limit is reached.
  - Zero arbitrary cache expansion; fonts and vector assets are pinned and bundled.

---

### 6. Continuous Integration (CI) Failure
- **Symptom**: GitHub Actions or local `make ci` fails with non-zero exit code.
- **Diagnosis**:
  1. Run `docker compose run --rm ci` to view the unified output.
  2. Check which phase failed:
     - `dart format --output=none --set-exit-if-changed .`: Formatting violation.
     - `flutter analyze`: Strict `very_good_analysis` linter violation.
     - `flutter test`: Unit, widget, or benchmark test regression.
- **Fix**:
  1. Format code: `docker compose run --rm ci bash -c "dart format ."`
  2. Fix analysis issues: Run `flutter analyze` inside container to see line and rule name.
  3. Fix failing test: Run specific test file: `flutter test test/unit/path_to_test.dart`.
- **Prevention**:
  - CI environment is 100% containerized in Docker, preventing "works on my machine" version skew.

---

### 7. Web Preview Unhealthy / Down
- **Symptom**: `http://localhost:8080` returns 502 Bad Gateway, 404, or fails to connect.
- **Diagnosis**:
  1. Check container health status: `docker compose ps`
  2. Check Nginx rate-limiting status in `/var/log/nginx/` (configured at 60 req/min).
  3. Curl the internal healthcheck: `curl -I http://localhost:8080/healthz` (should return HTTP 200 OK).
- **Fix**:
  1. Restart web replicas: `docker compose restart web`
  2. Rebuild clean container image: `docker compose build --no-cache web && docker compose up -d web`
- **Prevention**:
  - 2 stateless replicas load-balanced behind Nginx in `docker-compose.yml`.
  - Docker `HEALTHCHECK` with automated health recovery and `restart: unless-stopped`.

---

### 8. Bad Release Rollback
- **Symptom**: A deployed version introduced a bug and must be immediately reverted to the previous known good release.
- **Diagnosis**:
  1. Identify the last healthy release tag from GitHub releases or Git tags (`git tag -l`).
- **Fix**:
  1. Run the rollback Makefile command:
     ```bash
     make rollback TAG=v1.0.0
     ```
  2. If using Docker container deployment:
     ```bash
     docker tag codeorbit:v1.0.0 codeorbit:latest
     docker compose up -d web
     ```
  3. The database migration architecture ensures backward compatibility: SQLite snapshots taken prior to upgrade can be restored if schema revisions conflict.
- **Prevention**:
  - Deployments on Friday are blocked by `FridayGuard` (Asia/Kolkata timezone default) unless authorized with an emergency override reason.
