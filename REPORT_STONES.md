# Code Orbit — Stones, Exo-Hand, Deploy Finale & Rarity Badges Report

## 1. Summary & Build Order Commits

Implemented the original **Stones** reward system, **Exo-Hand** showcase, **Deploy** finale, **Production Trial**, **Rarity Badge Ladder**, **Singularity Architect** title + avatar frame, and **Exo-Hand Share Image Card** in strict sequential commits:

1. `4f515b8` — `refactor(core): consolidate shared streak helpers and 3/7/14/30/60/100 milestone list`
2. `1fe7ccb` — `feat(stones): add v7 tables, pure evaluateStones engine, anti-tamper reconciler, and Section 13 unit tests`
3. `58cb1ff` — `feat(stones): add Collection > Stones tab, 2x3 stone cards, rarity badge row, and detail sheet`
4. `99d5dc0` — `feat(stones): draw original matte-titanium Exo-Hand with cyan circuits and interactive hexagonal sockets`
5. `d836bec` — `feat(stones): implement 6 bespoke 60fps unlock animations with skip, haptics, and reduceMotion`
6. `aeebc44` — `feat(stones): add Draft-to-Beta stage-up celebration and sequential animation queue`
7. `89d798d` — `feat(stones): add 2s press-and-hold Deploy button and full-screen Deploy finale`
8. `32de905` — `feat(stones): add Production Trial 7-day dots, vector badge emblems, Singularity Architect title & avatar frame`
9. `b65c7e5` — `feat(stones): add Exo-Hand Share image card with PNG export and zero private data`
10. Step 10 commit (this commit) — Accessibility/frame-time optimization (`exo_hand_showcase.dart`), `database_connection_test.dart` schema v7 expectation, `stones_frame_timing_test.dart`, and `REPORT_STONES.md`.

---

## 2. Shared Sources of Truth (Section 1)

- **Streak Calculation:** Consolidated onto `StreakCalculator.calculateStreak` with shared `StreakCalculator.currentStreak()` and `StreakCalculator.bestStreak()` helpers (`lib/features/dashboard/domain/streak_calculator.dart`). `best >= current` invariant holds and `current` resets to `0` if no solve occurred today or yesterday.
- **Difficulty & Solve Totals:** Consolidated onto `computeStatsFromActivities` (`Total == Easy + Medium + Hard` everywhere).
- **Milestones:** Consolidated onto the shared `[3, 7, 14, 30, 60, 100]` day milestone list (`StreakFleetTier.sharedMilestones`, `insightsMilestones`, `milestoneDays`) across Fleet, Insights, Titles, and Next Milestone.

---

## 3. Design & Rule Decisions

- **Original Art & Zero Binary Bloat:** Every visual (`ExoHandPainter`, `StoneGemGraphic`, `StoneUnlockStageVisual`, `DeployFinaleOverlay`, `RarityBadgeEmblem`, `SingularityAvatarFrame`, `StoneShareCard`) is authored from scratch using `CustomPainter` / vector paths with zero Marvel terminology, zero gauntlet/knuckle-row/snap references, and zero copied bitmaps or videos. Total `assets/` size remains `1,200,460` bytes (~1.14 MB, fonts only, under the 3 MB cap).
- **`Stones` Tab Placement:** Placed `Tab(text: 'Stones')` at index 1 in `CollectionScreen` (`TabController(length: 6)`) right after `Constellations` so default tab index 0 preserves existing navigation expectations while making Stones immediately visible.
- **Constants Implemented:**
  - `kEnableCosmicShield = false` (`lib/features/stones/domain/stone_models.dart`) — optional streak-freeze flag kept disabled by default as requested.
  - `kTargetMediumMinutes = 30` (`lib/features/stones/domain/stone_models.dart`) — target solve duration for fast Medium solves on `compiler_stone`.
  - `kDailyCountStoneCap = 3` (`lib/features/stones/domain/stone_models.dart`) — per-day cap for count-based stones (not applied to streak calculation).
- **Uptime Persistence vs Display:** `evaluateStones` grants permanent unlock for `uptime_stone` when `bestSyncedStreak >= 100`, while locked `uptime_stone` progress displays live recomputed `currentSyncedStreak / 100`.
- **Additive & Reversible Database Migration:** Added Drift v7 tables `stone_state` (`StoneStates`), `badge_state` (`BadgeStates`), and `exo_state` (`ExoStates`) in `lib/core/database/tables/stone_tables.dart` with `AppDatabase.revertV7Tables()` and `HealthService.currentExpectedSchemaVersion = 7`. Progress is never stored — only unlock timestamps, highest seen stage, and animation-played flags; `StoneReconciliationService.reconcile` recomputes all state from `activities` and resets tampered rows.
- **Monetization & Debug Guard:** Stones cannot be purchased or skipped with Stardust. `StonesActionController.debugGrantTestUnlock` is strictly gated behind `kDebugMode` and acts only as a snapshot invalidation hook (never writes unearned unlocks).

---

## 4. Verification, Accessibility & Frame-Time Profiling

### Static Analysis & Automated Test Suite
Ran `flutter analyze && flutter test` inside `codeorbit-builder` after the final code edit:
- `flutter analyze`: **`No issues found!`** (`258.8s`)
- `flutter test`: **`344` / `344` tests passed (`0` failures, `0` skipped)**, covering:
  - Unit tests (`test/unit/stone_evaluator_test.dart`, `test/unit/stats_consistency_test.dart`, `test/unit/database_connection_test.dart`, etc.)
  - Responsive `320dp @ 1.3x` text scale & overflow tests (`test/widget/stones_tab_test.dart`, `test/widget/stone_animations_test.dart`, `test/widget/badges_and_trial_test.dart`, `test/widget/stone_share_card_test.dart`)
  - Deploy 2s hold, early-release cancellation, `reduceMotion` linear bar, and replayability (`test/widget/deploy_finale_test.dart`)
  - Frame-timing benchmark (`test/benchmark/stones_frame_timing_test.dart`)

### Frame-Time Profiling (`test/benchmark/stones_frame_timing_test.dart`, 60 frames @ 16ms intervals in headless Dart test VM)
Replacing per-frame `MaskFilter.blur` in `ExoHandPainter` with a wide translucent bevel stroke, isolating the hand canvas in `RepaintBoundary`, and caching the 6 static `_HexSocketButton` widgets outside `AnimatedBuilder` reduced `ExoHand+StonesTab` frame time from `39.91ms` avg (`83.02ms` max) down to `17.00ms` avg (`35.07ms` max):

| Surface / Animation | Avg Frame Build+Paint (ms) | Max Frame (ms) |
| --- | --- | --- |
| `ExoHand+StonesTab` | `17.00` | `35.07` |
| `kernel_stone` unlock | `16.62` | `30.32` |
| `pointer_stone` unlock | `12.62` | `26.18` |
| `uptime_stone` unlock | `13.02` | `30.51` |
| `compiler_stone` unlock | `13.09` | `34.63` |
| `daemon_stone` unlock | `12.14` | `18.91` |
| `runtime_stone` unlock | `12.71` | `33.77` |
| `DeployFinale` | `12.14` | `29.75` |

*Note on emulator profiling:* `adb shell dumpsys gfxinfo com.codeorbit.app framestats` was also executed on `emulator-5554`, but Android `gfxinfo` reports `Total frames rendered: 0` after reset for Flutter's `SurfaceView` (Impeller/Skia renders off the Android View hierarchy), so Flutter's own 60-frame `WidgetTester` benchmark above provides the measured CPU build+paint timings.

### Emulator & Release APK Verification (`1080x2400` + `320dp`)
- Built release APK (`29.1 MB`) via `flutter build apk --release --target-platform android-x64 --dart-define=GITHUB_CLIENT_ID=Ov23liDGQLtAlhbHMhAb`.
- Installed and launched on `emulator-5554` (`Pixel_8`, `1080x2400`), verified clean-start state (`0 streak`, `0 solved`, `0 / 6 Stones slotted`), captured screenshots under `report_screenshots/` (`stones_step10_1080.png`, `stones_step10_detail.png`, `stones_step10_320dp.png`), and restored emulator display density cleanly.
- *Limitation note:* Changing `adb shell wm density 540` live on the Pixel 8 AVD did not re-scale the active Flutter `SurfaceView` (`stones_step10_320dp.png` stayed visually identical to `420dpi`), so true `320dp @ 1.3x` overflow and layout verification was enforced across the automated Flutter widget test suites (`stones_tab_test.dart`, `stone_animations_test.dart`, `badges_and_trial_test.dart`, `stone_share_card_test.dart`).

### Accessibility Audit (`lib/features/stones`)
- All text sizes are `>= 12sp` (`fontSize >= 12.0`).
- Every `AnimationController` disposes in `dispose()`.
- Every overlay/ambient animation checks both `UserProfile.reduceMotion` and `MediaQuery.maybeDisableAnimationsOf(context)`, and gates vibration on `UserProfile.hapticsEnabled`.
- Interactive hand sockets, Stone grid cards, Deploy hold/replay buttons, Trial day dots, Rarity Badges, Share button, and Singularity Avatar Frame expose semantic labels (`Semantics` + `ExcludeSemantics` inside painted graphics).
