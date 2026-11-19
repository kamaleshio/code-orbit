# Phase 4: Observability Report

## Executive Summary
Phase 4 implements a complete, zero-external-dependency, offline-first observability suite for Code Orbit. The app now tracks application health, crash-free sessions, p95 latency histograms, rolling error spikes, structured JSON logging, and UUID-based operation tracing across UI, providers, repositories, and DAOs. All diagnostic metrics are exposed to the user in a native `DiagnosticsScreen` located at Settings > About > Diagnostics (`/settings/diagnostics`), complete with rotated log export via system share sheet.

---

## 40-Checklist Items Addressed

### Item 21: App Health Check (`HealthService` & `DiagnosticsScreen`) - **DONE**
- **Implementation**:
  - `HealthService` (`lib/core/services/health_service.dart`) conducts asynchronous diagnostics:
    1. SQLite Database integrity: Runs `PRAGMA quick_check;` via Drift custom select.
    2. Schema migration verification: Confirms current active schema matches version `2`.
    3. Notifications readiness: Checks notification plugin initialization state.
    4. Disk storage headroom: Assesses remaining storage using `StorageGuard.getAvailableDiskSpaceMb()`.
    5. Session stability: Evaluates crash-free session rate from `SessionTracker`.
    6. System error spikes: Checks if active errors exceed the spike threshold.
  - UI: `DiagnosticsScreen` (`lib/features/settings/presentation/diagnostics_screen.dart`) and `DiagnosticsCards` (`lib/features/settings/presentation/widgets/diagnostics_cards.dart`) render color-coded status badges, real diagnostic telemetry, and manual refresh controls.
  - Web & Container: Phase 3 previously established `/healthz` on Nginx and Docker container `HEALTHCHECK`.
- **Proof & Tests**: `test/unit/health_service_test.dart` and `test/widget/diagnostics_screen_test.dart`.

### Item 22: Uptime & Session Tracking (`SessionTracker`) - **DONE**
- **Implementation**:
  - `SessionTracker` (`lib/core/services/session_tracker.dart`) tracks session health locally via `SharedPreferences`:
    - `session_total_count`: Total sessions launched.
    - `session_clean_exit_count`: Clean exits recorded via `AppLifecycleListener(onExitRequested: ...)`.
    - `session_abnormal_exit_count`: Detected on startup if previous session did not register a clean exit.
    - `crashFreeRate`: Calculated as `(total - abnormal) / total * 100`.
  - Zero external telemetry or network calls; fully offline and user-privacy compliant.
- **Proof & Tests**: `test/unit/session_tracker_test.dart`.

### Item 23: Alert on Error Spikes (`ErrorSpikeTracker`) - **DONE**
- **Implementation**:
  - `ErrorSpikeTracker` (`lib/core/services/error_spike_tracker.dart`) maintains a rolling 10-minute window of application error timestamps.
  - Triggers an alert when $\ge 5$ errors occur within any 10-minute period.
  - Integrated into global error boundaries in `lib/main.dart` (`FlutterError.onError` and `PlatformDispatcher.instance.onError`).
  - Renders a high-visibility warning banner in `SettingsScreen` and `DiagnosticsScreen` when an error spike is detected.
- **Proof & Tests**: `test/unit/error_spike_tracker_test.dart`.

### Item 24: Structured JSON Logs (`AppLogger`) - **DONE**
- **Implementation**:
  - `AppLogger` (`lib/core/utils/app_logger.dart`) provides zero-dependency JSON-formatted structured logging.
  - Emits JSON lines with fields: `timestamp`, `level`, `event`, `operationId`, `feature`, `durationMs`, `errorType`, `message`, `stackTrace`.
  - Maintains an in-memory ring buffer of the 100 most recent log entries.
  - Replaces all ad-hoc console logging across the codebase.
- **Proof & Tests**: `test/unit/app_logger_test.dart`.

### Item 25: Request / Operation IDs (`operationId` Propagation) - **DONE**
- **Implementation**:
  - UUID `operationId` is generated at the entry point of every UI mutation or background flow.
  - Propagated through:
    `ActivityController` $\rightarrow$ `ActivityRepository` $\rightarrow$ `ActivityDao` $\rightarrow$ `AppLogger`.
  - Verified that both successful writes and failing operations (e.g., SQLite constraint violations) log the exact same `operationId` across all architectural tiers.
- **Proof & Tests**: `test/unit/operation_id_propagation_test.dart`.

### Item 26: Track p95 Latency (`LatencyTracker`) - **DONE**
- **Implementation**:
  - `LatencyTracker` (`lib/core/services/latency_tracker.dart`) records execution times in a rolling sample buffer (up to 500 records per operation key).
  - Calculates min, max, avg, p50, p90, p95, and p99 latencies using percentile nearest-rank interpolation.
  - Integrated into DAO operations (`insertActivity`, `getDashboardStats`, `getHistoryPaged`).
  - Latency breakdown displayed in `DiagnosticsScreen`.
- **Proof & Tests**: `test/unit/latency_tracker_test.dart`.

### Item 33: Rotate Logs (`LogRotationService`) - **DONE**
- **Implementation**:
  - `LogRotationService` (`lib/core/services/log_rotation_service.dart`) writes structured JSON lines to disk.
  - Implements size-capped file rotation: maximum 256 KB per file, keeping up to 5 rotation files (`app_log_0.json` to `app_log_4.json`).
  - Oldest files are automatically pruned when rotation limit is reached.
  - Integrated with `AppLogger.addListener` in `lib/main.dart`.
  - Diagnostics screen provides a one-click "Export Diagnostics Logs" action via `share_plus`.
- **Proof & Tests**: `test/unit/log_rotation_test.dart`.

---

## Test Verification

All 73 unit, widget, and integration tests passed cleanly inside Docker CI:
```
00:19 +73: All tests passed!
```
- Total tests: **73** (up from 52 in Phase 3)
- `flutter analyze`: **0 warnings, 0 errors**
- `dart format`: **100% compliant**
