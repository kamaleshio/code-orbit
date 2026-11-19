# Performance Baseline & Audit Report (Phase 0)

Date: 2026-11-19
Environment: Docker (Ubuntu 22.04, Flutter 3.27.3, Dart 3.6.1, SQLite 3.37.2)

---

## 1. Speed & Database Baseline (Item 17, 20)

### 10,000-Row Dataset SQLite Query Benchmark
Measured inside Docker container via `test/benchmark/history_query_benchmark_test.dart`:
- **Dataset**: 10,000 `Activities` entries generated in SQLite memory database across 4 platforms, 5 topics, 3 difficulties, and chronological completion dates.
- **Batch Insertion Time**: 937 ms
- **Filter Query**: `SELECT * FROM activities WHERE platform = 'LeetCode' AND difficulty = 'Medium' AND completion_date >= '2026-06-01' ORDER BY completion_date DESC`
- **SQLite EXPLAIN QUERY PLAN (Baseline)**:
  ```
  SCAN activities
  USE TEMP B-TREE FOR ORDER BY
  ```
  *(Confirms full table scan and temporary B-tree creation for in-memory sorting due to lack of indexes).*
- **Query Latencies (20 iterations)**:
  - **Min**: 7.155 ms
  - **Median (p50)**: 13.060 ms
  - **95th Percentile (p95)**: 42.752 ms
  - **Max**: 42.752 ms

### Assets & Bundles Baseline
- **Raster Images**: 0 bytes (100% vector / CustomPainter)
- **Offline Fonts (`assets/fonts/`)**:
  - `Inter.ttf`: 876,576 bytes (856 KB)
  - `JetBrainsMono.ttf`: 187,208 bytes (182 KB)
  - `SpaceGrotesk.ttf`: 136,676 bytes (133 KB)
  - **Total Font Assets**: 1,200,460 bytes (1.14 MB)

### Test Suite Execution Baseline
- **Total Tests**: 24 tests
- **Linter**: `very_good_analysis` (0 warnings, 0 infos)
- **Format**: 63 files clean
- **Test Execution Time**: ~17 seconds inside container

---

## 2. Web & Mobile Baseline (Item 19)
- **Web Preview Setup**: Containerized multi-stage Nginx on port 8080.
- **Measured Limits**:
  - iOS builds cannot run in Docker (macOS + Xcode required).
  - Android emulator hardware virtualization inside Docker is unstable; real device / host adb recommended.
  - Notifications are native platform alarms and not supported on Web preview.
