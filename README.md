# Code Orbit 🪐

A production-grade, offline-first mobile app for tracking daily coding practice across platforms (LeetCode, HackerRank, Codeforces, CodeChef, GeeksforGeeks, and more) with custom streaks, visual heatmaps, milestone confetti, and local reminder notifications.

The habit is an **orbit**. Every day of practice keeps you in orbit.

---

## ⚡ Tech Stack (v2)

- **Framework**: Flutter 3.27.3 (Dart 3.6.1), Material 3, Dark theme first (with dynamic theme support).
- **State Management**: `flutter_riverpod` + `riverpod_annotation` + `riverpod_generator` (code-generated providers & `AsyncNotifier`).
- **Local Storage**: `drift` + `drift_flutter` (SQLite), offline-first with real SQL queries for search, filters, statistics, and in-memory test databases.
- **Models**: `freezed` + `freezed_annotation` for immutable data structures.
- **Routing**: `go_router` with type-safe routing, transition animations, and custom 404 handler.
- **Notifications**: `flutter_local_notifications` + `timezone` + `flutter_timezone` for scheduled daily alarms.
- **Animations & Micro-interactions**: Custom vector `CustomPainter` logo, `flutter_animate`, `Hero` transitions, `confetti` milestone cannon, and `AppHaptics`.
- **Charts & Visualizations**: `fl_chart` for trend analysis, custom 12-week GitHub-style commit heatmap, and weekly satellite orbit indicator.
- **Fonts**: Bundled offline font families (`Space Grotesk`, `Inter`, `JetBrains Mono`) in `assets/fonts/`.
- **Quality**: `very_good_analysis` (zero warnings), unit tests, widget tests with screen boundary & font-scaling validation (320px, 360px, 412px @ 1.3x font scale).
- **DevOps**: Multi-stage Docker containerization (CI, APK, Web, Codegen) and Dev Container.

---

## 🚀 Quick Start (Docker)

Code Orbit requires **zero host dependencies** (no local Flutter, Dart, or Android SDK required). Everything runs inside reproducible Docker containers.

### Prerequisites
- Docker Engine & Docker Compose (or Docker Desktop)
- `make` (optional, for shortcut commands)

### Running CI (Format Check, Linter, & Test Suite)
```bash
docker compose run --rm ci
# Or using Makefile
make ci
```

### Running Test Suite with Coverage
```bash
docker compose run --rm test
# Or using Makefile
make test
```

### Building Release APK
The compiled APK will be output to `./dist/app-release.apk`:
```bash
docker compose run --rm apk
# Or using Makefile
make apk
```

### Running Web Preview
Builds and serves the web preview using high-performance Nginx:
```bash
docker compose up -d web
# Or using Makefile
make web
```
Navigate to `http://localhost:8080` in your browser. To stop the preview:
```bash
docker compose down
```

### Running Code Generation
Regenerate Drift, Freezed, and Riverpod files:
```bash
docker compose run --rm codegen
# Or using Makefile
make codegen
```

### Rollback Deployment
Roll back the web preview to a specific version tag:
```bash
make rollback TAG=v1.0.0
```

---

## 🛡️ Reliability, Observability & Ops (40-Checklist)

Code Orbit has been engineered against a comprehensive 40-point performance and reliability checklist. Complete details and evidence are available in [`docs/perf/final_audit.md`](docs/perf/final_audit.md).

- **In-App Diagnostics**: Accessible at `Settings` > `About` > `Diagnostics` (`/settings/diagnostics`). Provides real-time SQLite health (`PRAGMA quick_check;`), crash-free session rates, p95 query latency histograms, storage headroom, and rotated log export.
- **Incident Runbook**: Comprehensive failure recovery procedures documented in [`docs/RUNBOOK.md`](docs/RUNBOOK.md).
- **Blameless Post-Mortem**: Template available in [`docs/runbook/post_mortem_template.md`](docs/runbook/post_mortem_template.md).
- **Friday Deployment Guard**: Enforced via `lib/core/utils/friday_guard.dart`, `tool/check_friday_deploy.dart`, and `.github/workflows/release.yml`. Blocks releases on Friday (Asia/Kolkata timezone default) unless emergency override is provided.
- **Circuit Breakers & Timeouts**: Critical platform calls (`url_launcher`, notifications, exports) have bounded timeouts and state-machine circuit breakers (`closed`, `open`, `halfOpen`).
- **Crash Recovery**: Custom `AppRecoveryScreen` wired into `ErrorWidget.builder` and `runZonedGuarded`, eliminating white and red screens.

---

## 💻 Local Development (Host / Dev Container)

### Dev Container
Open the workspace in **VS Code** or **Cursor** and select **"Reopen in Container"**. The container automatically configures:
- Flutter 3.27.3 & Dart 3.6.1
- OpenJDK 17 & Android SDK Tools
- SQLite3 native development headers
- VS Code Dart & Flutter extensions
- Port forwarding for 8080 (Web Preview)

### Local Flutter (If Installed)
```bash
# Get dependencies
flutter pub get

# Run code generation
dart run build_runner build --delete-conflicting-outputs

# Run tests
flutter test

# Run app
flutter run
```

---

## 🌐 Connected Accounts & GitHub Auto-Push (LeetHub-Neo Native)

Code Orbit features native integrations for competitive programming tracking and auto-pushing solutions to GitHub, bringing the full behavior of the **LeetHub-Neo** extension to mobile:

### 1. Platform Support & Honesty
- **LeetCode Public Mode**: Fetches public statistics, totals by difficulty (Easy/Medium/Hard), submission calendar, and recent accepted solutions without requiring user credentials.
- **LeetCode Authenticated Mode**: Opt-in mode capturing session credentials (`LEETCODE_SESSION` & `csrftoken`) via an in-app browser or manual token paste. Fetches full accepted history, solution source code, and runtime/memory percentiles. Credentials live exclusively in hardware-backed secure storage.
- **Codeforces**: Official REST API integration for user ratings, accepted submissions, and topic tags with rate limiting (1 req / 2s).
- **Tier B Platforms (HackerRank, CodeChef, GeeksforGeeks)**: Honestly labeled as manual log entry and profile links. Zero scraping or fake "connected" claims.

### 2. Low-Level GitHub Auto-Push Pipeline
- **OAuth Device Flow**: Secure authentication without storing client secrets in the app.
- **Atomic Git Data API Commits**: Commits solution files, problem `README.md`, `memo.txt`, vector `sketch.svg`, and published notes in a single atomic Git commit tree without local git CLI binaries.
- **Customizable Layouts**: Supports standard root difficulty folders (`LeetCode/Easy/`), language-separated folders, or timestamped structures with commit message templates.
- **Topic Sync**: Auto-generates `Topics/<topic>/README.md`, `problems.json`, and language templates on GitHub.

### 3. Study Workspace
- **Problem Tab**: Problem statement view and details.
- **Scratchpad & Vector Sketches**: Multi-sketch canvas with independent undo/redo histories and SVG export, saved locally and synced on submission.
- **Topics & Templates**: Pre-bundled and user-owned code templates across Python, C++, Java, JavaScript, and Go.

### 4. Background Sync & Detection
- Periodic background synchronization via Android `WorkManager` (minimum 15-minute cadence).
- Automatic resume sync when the app returns to the foreground.
- Manual "Sync Now" for immediate backfill and retry.

---

## 📐 Project Structure

```
lib/
├── app.dart                    # MaterialApp.router configuration & theme bindings
├── main.dart                   # Entry point, timezone init, provider scope
├── core/
│   ├── database/               # Drift SQLite database definition, tables & DAOs
│   ├── errors/                 # AppFailure & error handling
│   ├── router/                 # GoRouter typed routes & error screen
│   ├── services/               # Notifications, export (CSV), haptics
│   ├── theme/                  # Colors, typography, spacing, radii, theme data
│   └── widgets/                # Reusable vector widgets (OrbitLogo, AppButton, etc.)
└── features/
    ├── activity/               # Add / Edit / Delete activities & filters
    ├── dashboard/              # Streak calculator, orbit ring, heatmap, stats
    ├── history/                # Searchable, filterable activity history
    ├── insights/               # Visual analytics, weekly trend charts, distribution
    ├── onboarding/             # 3-step vector onboarding flow with permission request
    ├── settings/               # Reminder settings, CSV export, data management
    └── splash/                 # Vector logo draw & bracket entrance animation
```

---

## ⚠️ Known Limits & Honest Documentation

1. **iOS Builds in Docker**: iOS compilation requires Apple's proprietary toolchain (Xcode, macOS SDK, and code-signing identity) and cannot run inside Linux Docker containers. For iOS builds, clone the repository on macOS and run `flutter build ipa`.
2. **Android Emulators in Docker**: Hardware-accelerated nested virtualization for Android emulators inside containers is unstable across diverse host OS configurations. For development testing, connect a physical Android device via USB debugging or use a host-side Android emulator (`adb connect`).
3. **Web Preview Limitations**: Web preview is designed for layout inspection, visual testing, and rapid UI review. Local notifications (`flutter_local_notifications`) and certain native SQLite file locks are simulated or inactive on Web builds.

---

## 📜 License & Copyright

Copyright (c) 2026 Code Orbit Contributors. All rights reserved. Dynamic copyright handled automatically in-app via `DateTime.now().year`.
