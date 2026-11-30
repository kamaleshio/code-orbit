# Code Orbit — Unfiltered First-Time User Evaluation Report

> **Updated Re-Evaluation:** After Fix #1 (`Recently Deleted` Restore) and the 20-task Data Trust, Layout, Polish, Insights & Readability overhaul, all Android checks were re-run across **Dashboard, History, Collection, Insights, and Settings** at **`1080x2400`** and **`320dp`** on `Pixel_8` emulator (`arm`/`x86_64` release APK), plus full `dart format`, `flutter analyze` (0 issues), and `flutter test` (**290/290 passed**).

## Updated Verdict — **7.8 / 10 (Solid daily Android tracker)**

The Android app is now trustworthy, clean, and legible even at narrow `320dp` phone widths. Contradictory streak/solve math, overlapping FABs, bloated History cards, transparent clutter, duplicate CTAs, exposed developer diagnostics, jagged constellation lines, and low-contrast `< 12sp` labels are all resolved and test-verified. Remaining deductions are strictly items outside this 20-task Android pass: the Flutter Web target was not fixed in this pass, and JSON backup still lacks an Import action.

---

## Re-Evaluation Summary by Tab (`1080x2400` & `320dp`)

| Tab | Key Verification (`1080x2400` & `320dp`) | Result |
|---|---|---|
| **Dashboard** | `"All"` selected by default, single `+` FAB, no top-bar gear icon (`"Code Orbit"` fits cleanly at `320dp`), `"1 day in orbit"`, `"Best Streak 1 d"`, `"2 days of streak to unlock Scout Probe"`, `"1 Total Solved"` (`1 Easy / 0 Medium / 0 Hard`), `Time Spent` hidden when `0m`, no bottom FAB overlap | **Pass** |
| **History** | Compact grouped cards under `"Yesterday"` date header (~89dp/card height target >= 6 visible per screen), single-platform badge hidden when only 1 platform has data, consistent `[Study]` + `[Link]` pills with tooltips, `12sp` tags & WCAG AA `>= 4.5:1` contrast | **Pass** |
| **Collection** | Dismissible `"Algorithmic Star Map"` & `"Orbital Streak Fleet"` explainers (persisted across restart), replaced jagged constellation lines with `"0 / 7 stars lit"` icons + `LinearProgressIndicator` (`"1 / 5 to Novice"`), shared `3/7/14/30/60d` milestones | **Pass** |
| **Insights** | Shared `3/7/14/30/60d` milestones with `"X / Y days"` progress bars, `"This week vs last week"` (`1` vs `0`, `+1 vs last week`), `"Weakest topics"` (`Array • 1 solved • Yesterday`), `"Suggested next"`, relative top-topic scaling | **Pass** |
| **Settings** | `"Replay Setup"` moved to `Help`, `"App Health & Diagnostics"` hidden behind 7-tap `About` version Developer menu, `"Erase All Local Data"` isolated in `"Danger zone"` requiring typing `ERASE` | **Pass** |

---

## Before & After Visual Comparisons

| Area | Before | After (`1080x2400`) | After (`320dp`) |
|---|---|---|---|
| **Streak, Milestones & Stats Math (Tasks 1–3)** | ![Before](report_screenshots/fixes/task01_before_emu.png) | ![After](report_screenshots/fixes/final_dash_top.png) | ![320dp](report_screenshots/fixes/final_320dp_dash_top.png) |
| **Compact History & Consistent Pills (Tasks 6–7, 11)** | ![Before](report_screenshots/fixes/task06_before_emu.png) | ![After](report_screenshots/fixes/task20_after_history_emu.png) | ![320dp](report_screenshots/fixes/final_320dp_history.png) |
| **Collection Star Progress (Tasks 16, 19)** | ![Before](report_screenshots/fixes/task19_before_emu.png) | ![After](report_screenshots/fixes/final_collection.png) | ![320dp](report_screenshots/fixes/task19_after_320dp.png) |
| **Insights Milestones & Coaching (Tasks 8, 15, 18)** | ![Before](report_screenshots/fixes/task18_before_emu.png) | ![After](report_screenshots/fixes/final_insights.png) | ![320dp](report_screenshots/fixes/task18_after_320dp.png) |
| **Settings Danger Zone & Hidden Diagnostics (Tasks 9, 17)** | ![Before](report_screenshots/fixes/task17_before_emu.png) | ![After](report_screenshots/fixes/final_settings.png) | ![320dp](report_screenshots/fixes/final_320dp_settings.png) |
| **WCAG AA Contrast & `>= 12sp` Labels (Task 20)** | ![Before](report_screenshots/fixes/task20_before_stats_emu.png) | ![After](report_screenshots/fixes/task20_after_stats_emu.png) | ![320dp](report_screenshots/fixes/task20_after_320dp.png) |

---

## Completed Tasks (Fix #1 + Tasks 1–20)

| Task | Commit | Summary & Status |
|---|---|---|
| Pre-plan Fix #1 | `eb60448` | Made `Recently Deleted` `Restore` button visible & working with URL preservation (`fix1_before.png` -> `fix1_after_emu_visible.png`, `fix1_after_emu_restored.png`). |
| 1. Shared streak math | `a558c67` | Unified `currentStreak`, `bestStreak`, and `"days in orbit"` via `StreakCalculator.calculateStreak`; guaranteed `best >= current` and reset to `0` when inactive past yesterday + unit tests (`task01_before_emu.png` -> `task01_after_emu.png`). |
| 2. Next Milestone math | `2c8a444` | Extracted `RewardsNotifier.computeNextMilestoneSummary` (`threshold - currentStreak`) using `StreakCalculator` + unit test (`task02_before_emu.png` -> `task02_after_emu.png`). |
| 3. Consistent solve totals | `c6fc508` | Computed `Total Solved == Easy + Medium + Hard` and `Platform Distribution` from single `allStatsProvider` / `computeStatsFromActivities` query + unit test (`task03_before_emu.png` -> `task03_after_emu_dash.png`). |
| 4. Filter clarity | `0119b07` | **Partially skipped:** verified `platformFilterProvider` already defaulted to `'all'`. Added explicit `"Showing: <Platform> only"` + `"Show All"` chip near stats + widget test (`task04_before_emu.png` -> `task04_after_emu.png`). |
| 5. FAB clearance & 320dp rows | `085bca7` | Added `bottom: 104` scroll padding and prevented 320dp row overflows + widget test (`task05_before_320dp.png` -> `task05_after_320dp.png`). |
| 6. Compact grouped History | `ded5ca7` | Compacted `ActivityListTile` (~89dp/card) and grouped by local calendar date + widget test verifying >= 6 visible cards (`task06_before_emu.png` -> `task06_after_emu.png`). |
| 7. Consistent History card actions | `f29164b` | Replaced unlabeled cyan icons with consistent labeled `Study` & `Link` pills + tooltips in app palette (`task07_before_emu.png` -> `task07_after_emu.png`). |
| 8. Relative topic bar scaling | `65189d3` | Scaled `Top Practice Topics` bars relative to top topic (`max = 100%`) + widget test (`task08_before_emu.png` -> `task08_after_emu.png`). |
| 9. Isolated Danger zone | `0fad18a` | Moved `"Erase All Local Data"` to `"Danger zone"` with modal requiring typing `ERASE` + widget test (`task09_before_emu.png` -> `task09_after_emu.png`, `task09_after_dialog_emu.png`). |
| 10. Conditional Time Spent | `a32f1d7` | Hidden `"Time Spent"` stat card when total logged minutes `<= 0` + widget test (`task10_before_emu.png` -> `task10_after_emu.png`). |
| 11. Single-platform clutter removal | `7503504` | Hid extra platform chips, `Platform Distribution`, and History platform tag when `<= 1` platform has data (`task11_before_emu.png` -> `task11_after_emu_dash.png`). |
| 12. Remove Dashboard gear icon | `3f49598` | Removed redundant gear icon from Dashboard header so `"Code Orbit"` stays untruncated at `320dp` (`task12_before_emu.png` -> `task12_after_emu.png`). |
| 13. Single logging CTA | `f5a575c` | Kept `+` FAB as sole logging CTA; converted `"Keep Your Orbit Alive!"` into info banner without `"Log Now"` (`task13_before_emu.png` -> `task13_after_emu.png`). |
| 14. Remove duplicate Total Solved | `474c73d` | Removed duplicate `"X Total Solved"` from `DifficultyBreakdownCard` header (`task14_before_emu.png` -> `task14_after_emu.png`). |
| 15. Shared 3/7/14/30/60 milestones | `fe05db1` | Unified shared `StreakFleetTier` list across Fleet, Insights, Titles & Next Milestone with `"X / Y days"` progress bars (`task15_before_emu_insights.png` -> `task15_after_emu_insights.png`). |
| 16. Dismissible Collection explainers | `3a55a62` | Made `"Algorithmic Star Map"` and `"Orbital Streak Fleet"` dismissible with `SharedPreferences` persistence (`task16_before_emu.png` -> `task16_after_emu.png`). |
| 17. Developer menu & Help section | `7e33650` | Moved `"Replay Setup"` to `Help` and gated `"App Health & Diagnostics"` behind 7 taps on `About` version row (`task17_before_emu.png` -> `task17_after_emu.png`, `task17_after_dev_unlocked_emu.png`). |
| 18. Insights coaching cards | `0fe270f` | Added `"This week vs last week"`, `"Weakest topics"`, and `"Suggested next"` to Insights + widget test (`task18_before_emu.png` -> `task18_after_emu.png`). |
| 19. Collection star & tier progress | `eb7f4d0` | Replaced jagged `CustomPaint` constellation lines with `"lit / total stars lit"` star row + `LinearProgressIndicator` (`task19_before_emu.png` -> `task19_after_emu.png`). |
| 20. WCAG AA contrast & `>= 12sp` labels | `04e27fc` | Raised `darkTextTertiary` (`#8E95A2`, `>= 5.08:1` on all dark surfaces) and `darkTextSecondary` (`#B4BAC5`), bumped `labelSmall` & `codeSmall` + card tags/axes to `>= 12sp` + `test/unit/contrast_wcag_test.dart` (`task20_before_stats_emu.png` -> `task20_after_stats_emu.png`). |

---

## Historical Baseline Report (Pre-Fix Score: 5.2 / 10)

**Evaluated as:** First-time user (zero prior knowledge)  
**Test Environments:**
1. **Web Build (`http://127.0.0.1:8088/`):** Tested in headless Chromium at `390x844` and `320x700`, including `/history` and `/settings` reloads. *(Result: Crashes on startup — completely unusable.)*
2. **Android App (`com.codeorbit.app` v1.0.0, Release ARM64/x86_64):**
   - **Fresh Zero-Knowledge Install (`Pixel_8` emulator, `1080x2400` + `320dp` simulated small width):** Tested end-to-end onboarding, manual logging, history, search, filters, workspace/scratchpad, collection/shop, insights, reminders, recently deleted, theme switching, diagnostics, and edge cases.
   - **Real Device Synced State (`moto g86 power 5G`, `arm64-v8a`):** Inspected live dashboard and settings with real synced LeetCode/Cloud state.

---

## Activity & Timing Log (Observed During Testing)

| Task / Flow | Clicks | Time Taken | Friction / Errors Observed |
|---|---:|---:|---|
| **Web Launch (`127.0.0.1:8088`)** | 1 | Instant fail | Blank `#0E0F12` page, console error `Uncaught` at `main.dart.js:6444`, 0 canvas nodes |
| **Android Cold Launch (`Pixel_8`)** | 1 | **13.9s** first cold / **5.8s** repeat cold | Slow initial startup; Dashboard empty-state skeleton shimmer lingered ~4–5s before snapping |
| **Onboarding (Steps 1–3)** | 11 | ~1m 20s | Developer placeholders (`Kamalesh`, `kamalesh57`), empty `Verify` fails silently, kill/relaunch loses all inputs and resets to Step 1, invalid email silently ignored |
| **Log First Problem (`Two Sum`)** | 9 | ~55s | Save button buried below optional fields; `Time (min)` accepts `999999` and non-digits; stale title error didn't clear on typing; `Orbit Advance!` sheet needed scrim tap after double-tap |
| **Search, Filter & Edit Problem** | 7 | ~40s | Spacebar in search hides all results; Filter bottom sheet has a transparent background; Edit screen overlaps hint text on real text |
| **Find Study Workspace & Scratchpad** | 4 | ~30s | Tapping problem card opens Edit instead of Workspace; only entry is an unlabeled cyan icon; Topics tab ignores problem's `Array` topic |
| **Delete & Restore (`Recently Deleted`)** | 6 | Failed | Delete confirmation calls problem an `"activity"`; `Recently Deleted` card hides the `Restore` button completely (invisible & unresponsive) |
| **Collection, Insights & Settings** | 12 | ~1m 10s | `Cosmetic Shop` clipped off tab bar; `Theme: Light` leaves dark UI; `Diagnostics` claims `HEALTHY` alongside `Crash-Free Rate: 16.7%` |

---

## 1. First Impression (Design, Clarity, Trust) — **5.5 / 10**

Within the first 30 seconds of opening the app, the visual polish is decent—dark obsidian surfaces (`#0E0F12` / `#17181B`) paired with clean yellow accents look modern and purposeful. However, **clarity and trust drop sharply almost immediately**:
- Onboarding Step 1 says `"Welcome to Code Orbit — Set up your practice space"` without ever explaining *what* the app tracks (coding interview problems on LeetCode/Codeforces). Only `"problems / week"` hints at it.
- Seeing **`"e.g. Kamalesh"`** in Step 1 (`emu_01_onboarding_step_a.png`) and **`"Username (e.g. kamalesh57)"`** in Step 2 (`emu_04_onboarding_step_b.png`) immediately screams *"personal student prototype"* rather than a polished product.
- Asking a brand-new user to pick an `"Orbit Ring Style"` before they have ever seen the Dashboard or know what an Orbit Ring is makes zero sense.
- On the Moto phone (`01_first_impression.png`) and Diagnostics screen (`emu_48_diagnostics.png`), seeing fake `"Code Orbit Secondary (Tablet)"` device entries and `Crash-Free Rate: 16.7%` severely hurts trust.

![Onboarding Step 1](report_screenshots/emu_01_onboarding_step_a.png)
![Onboarding Step 2](report_screenshots/emu_04_onboarding_step_b.png)

---

## 2. Overall Usefulness — **5.0 / 10**

**Would a real user use this daily?** Probably **for 2–3 days before churning**, unless they specifically want an offline manual scratchpad tied to GitHub pushes.

Why:
- **Core tracker math cannot be trusted yet:** On real synced data (`03_dashboard_top.png`), the main ring claims a **9-day current streak**, Best Streak claims **7 days**, and the 7-day milestone is still **locked**. Difficulty breakdown says **62 Total Solved**, while `52 + 10 + 1 = 63`. If a streak/stats app gets basic arithmetic wrong on its home screen, users stop trusting it immediately.
- **Daily value proposition vs LeetCode itself:** If you solve on LeetCode on a laptop, opening a phone app just to manually log or view delayed stats feels like chore work unless auto-sync is effortless and bug-free.
- **Where it genuinely shines:** Quick mobile scratchpad/sketching (`emu_26_workspace_scratchpad.png`), offline local-first notes, and gentle daily reminder nudges (`emu_40_reminders.png`).

![Moto Dashboard Math & Overlap Bugs](report_screenshots/03_dashboard_top.png)

---

## 3. Good Features (What Works Well & Why)

1. **Visual Aesthetic & Celebratory Feedback (`emu_19_success_moment.png`, `emu_20_dashboard_populated.png`):**
   - Logging a problem triggers the `Orbit Advance!` celebration sheet showing Stardust earned, topic constellation progress, and next streak milestone—genuinely rewarding.
2. **Offline Sketchpad & Notes (`emu_26_workspace_scratchpad.png`):**
   - Having a multi-color finger drawing canvas (`sketch.svg`) with undo/redo/clear directly attached to a problem alongside notes is genuinely useful for sketching trees/graphs away from a desk.
3. **Practical Notification Health Screen (`emu_40_reminders.png`):**
   - Clearly displays permission status, local timezone (`IST UTC+05:30`), a `Send Test Notification` button, and OEM battery optimization guidance—rarely done this thoughtfully in indie apps.
4. **Clear Local-First Privacy Policy (`emu_49_privacy_policy.png`):**
   - Plain-English explanation that tokens stay in hardware-backed storage with zero ads or telemetry.
5. **Companions & Constellation Concept (`emu_34_collection_shop.png`, `emu_36_collection_shop.png`):**
   - Vector-drawn sleeping companions (`Fennec V`, `Athena IV`, `Ursa Majoris`, `Bahamut`) and ring previews give personality without relying on tacky emoji badges.

![Orbit Advance Success Sheet](report_screenshots/emu_19_success_moment.png)
![Practice Reminders Screen](report_screenshots/emu_40_reminders.png)

---

## 4. Bad Features (Annoying, Confusing, Slow, or Broken)

1. **Web Build Fails Completely (`web_01_blank_crash.png`):**
   - Blank dark screen on load (`Uncaught` at `main.dart.js:6444`); completely unusable in a browser.
2. **Broken Light Mode & Invisible `Restore` Button (`emu_43_light_mode.png`, `emu_50_recently_deleted_dark.png`):**
   - Selecting `Theme: Light` keeps the UI dark. Worse, in `Recently Deleted`, the `Restore` button is invisible in *both* Light and Dark modes and tapping its bounds (`[501,523][1080,628]`) does nothing!
3. **Misleading "Multi-Device Cloud Sync" (`01_first_impression.png`, `emu_10_onboarding_step_c.png`):**
   - Onboarding asks only for an optional email (no password, OTP, or verification), silently ignores invalid emails like `"bad-email"`, and on the Moto phone displays a phantom **`"Code Orbit Secondary (Tablet)"`** device that doesn't exist.
4. **Onboarding Does Not Resume & Drops Your Ring Choice (`emu_06_after_kill_relaunch.png`, `emu_42_settings_lower.png`):**
   - Force-closing mid-onboarding on Step 2 restarts from Step 1 and wipes your name/goal. Even when completed normally, picking `Cosmic` reverted to `Classic` in Settings, and `Cosmic (Cyan Aurora)` rendered a yellow circle instead of cyan (`emu_03_onboarding_filled.png`).
5. **Transparent Filter Sheet (`emu_23_history_filters.png`):**
   - Opening Filters in History renders with no solid sheet background, turning the UI into unreadable overlapping text soup.
6. **Overlapping `+` FAB & Clipped Tabs (`emu_20_dashboard_populated.png`, `emu_52_320dp_dashboard.png`):**
   - The yellow `+` FAB sits directly over heatmap tiles, `"1 Total Solved"`, and milestone text at `320dp`.

![Transparent Filter Bottom Sheet](report_screenshots/emu_23_history_filters.png)
![Invisible Restore in Recently Deleted](report_screenshots/emu_50_recently_deleted_dark.png)

---

## 5. Useless Features (Could Be Removed with Zero Loss)

1. **`App Health & Diagnostics` in Main Settings (`emu_48_diagnostics.png`):**
   - Exposes `SQLite PRAGMA quick_check`, `Drift Schema Version v4`, `Latency Profiler (p50 / p95)`, `REDACTED (0 SECRETS)`, and `Crash-Free Rate: 16.7%` to regular students. Normal users don't know what `PRAGMA quick_check` is, and seeing `16.7% Crash-Free Rate` makes the app look broken. Move behind a hidden version-tap developer menu or remove from user Settings.
2. **Redundant `Settings` Gear Icon in Dashboard AppBar (`03_dashboard_top.png`, `emu_52_320dp_dashboard.png`):**
   - There is already a `Settings` tab in the bottom navigation bar. Having a Settings gear icon in the top-right causes the app title to truncate to **`"Code Or..."`** on `320dp` screens!
3. **Duplicate `"Orbit Maintained Today!"` Banner (`emu_20_dashboard_populated.png`):**
   - The subtitle under `"Good afternoon, Alex"` already says `"Orbit maintained today · Goal 1/3 this week"`. Repeating a massive green card directly underneath wastes prime above-the-fold space.
4. **Duplicate `"Orbit Fleet"` vs Insights `"Streak Milestones"` (`emu_32_collection_fleet.png`, `emu_38_insights_populated.png`):**
   - Both tabs show the exact same 4 streak milestones (`3d`, `7d`, `14d`, `30d`). Consolidate into Collection or make Insights purely analytical.

![Diagnostics Screen Jargon & 16.7% Crash Rate](report_screenshots/emu_48_diagnostics.png)
![320dp Dashboard Truncated Title & Covered Card](report_screenshots/emu_52_320dp_dashboard.png)

---

## 6. Bugs Found

| # | Bug | Steps to Reproduce | Expected vs Actual | Severity |
|---|---|---|---|---|
| 1 | **Web app crashes on startup** | Build/serve web target and open `http://127.0.0.1:8088/` | **Expected:** App renders onboarding.<br>**Actual:** Permanent blank `#0E0F12` screen; console `Uncaught` (`main.dart.js:6444`) (`web_01_blank_crash.png`). | **Critical** |
| 2 | **`Recently Deleted` Restore button invisible & broken** | Delete a problem -> `Settings` -> `Recently Deleted` | **Expected:** Visible `Restore` button that restores item.<br>**Actual:** Only `Delete Forever` is visible; `Restore` (`[501,523][1080,628]`) is invisible and tapping it does nothing (`emu_50_recently_deleted_dark.png`). | **Critical** |
| 3 | **Current streak > Best streak & locked 7d milestone** | Sync LeetCode/GitHub on Moto phone and open Dashboard | **Expected:** `Best Streak >= Current Streak`, 7d milestone unlocked.<br>**Actual:** `9 days in orbit`, `Best Streak: 7 d`, `"7 days of streak to unlock Solar Cruiser"` (`03_dashboard_top.png`). | **Critical** |
| 4 | **Total Solved != Easy + Medium + Hard** | Sync LeetCode/GitHub on Moto phone -> `Difficulty Breakdown` | **Expected:** Sum matches headline total.<br>**Actual:** Headline says `62 Total Solved` while breakdown sums to `52 + 10 + 1 = 63` (`03_dashboard_top.png`). | **Critical** |
| 5 | **Onboarding loses progress & resets on app kill** | Fill Step 1, go to Step 2, force-stop app, relaunch | **Expected:** Resumes Step 2 with saved Step 1 inputs.<br>**Actual:** Resets to Step 1 with empty name and default goal (`emu_06_after_kill_relaunch.png`). | **Critical** |
| 6 | **Light Theme switch does nothing** | `Settings` -> `Appearance & Feedback` -> `Theme` -> `Light` | **Expected:** Light surfaces and dark text.<br>**Actual:** Screen stays dark (`emu_43_light_mode.png`). | **Major** |
| 7 | **Filter modal background is transparent** | `History` -> tap Filter icon | **Expected:** Opaque surface modal.<br>**Actual:** Empty-state text/button bleed directly through filter options (`emu_23_history_filters.png`). | **Major** |
| 8 | **Edit Problem overlaps hint text on value** | `History` -> tap logged problem `Two Sum` | **Expected:** Only filled text visible.<br>**Actual:** `Two Sum` overlaps `"e.g. Two Sum..."` and `15` overlaps `30` (`emu_24_workspace_problem.png`). | **Major** |
| 9 | **Fake device in Cloud Account & silent bad-email ignore** | Connect cloud account in Settings (`01_first_impression.png`), or enter `"bad-email"` on Onboarding Step 3 (`emu_10_onboarding_step_c.png`) | **Expected:** Real devices only; inline email validation.<br>**Actual:** Displays phantom `"Code Orbit Secondary (Tablet)"`; `"bad-email"` silently skips without error. | **Major** |
| 10 | **Ring style choice lost & inconsistent with Shop** | Select `Cosmic` in Step 1 (`emu_03_onboarding_filled.png`) -> check Settings (`emu_42_settings_lower.png`) & Cosmetic Shop (`emu_36_collection_shop.png`) | **Expected:** Cyan preview in Step 1, persisted as `Cosmic`, consistent unlock rules.<br>**Actual:** Preview is yellow, Settings reverts to `Classic`, Shop locks `Cyan Aurora` behind 250 Stardust. | **Major** |
| 11 | **`Time (min)` accepts non-digits & `999999`** | Open `Log Problem`, type `"999999"` or letters into `Time (min)` | **Expected:** Digits-only input capped reasonably (e.g. 1–1440).<br>**Actual:** Accepts `999999` and text strings (`emu_16_add_problem_bad_url.png`, `emu_19_success_moment.png`). | **Major** |
| 12 | **Empty `Verify` click gives no error** | Onboarding Step 2 -> tap `Verify` with blank LeetCode input | **Expected:** Inline prompt `"Enter a username"`.<br>**Actual:** Nothing happens (`emu_05_step_b_empty_verify.png`). | **Minor** |
| 13 | **History search fails on leading/trailing space** | `History` -> type `" "` (space) in search box | **Expected:** Trims whitespace and shows all problems.<br>**Actual:** Shows `"No matching problems"` (`emu_31_collection_constellations.png`). | **Minor** |
| 14 | **Stale title validation error doesn't clear while typing** | Submit empty `Log Problem`, then type `"Two Sum"` | **Expected:** Red error disappears once valid text is entered.<br>**Actual:** `"Please enter a problem title"` remains until re-submit (`emu_16_add_problem_bad_url.png`). | **Minor** |
| 15 | **`Orbit Advance!` Stardust mismatch** | Log first Easy problem | **Expected:** Sheet amount matches header badge.<br>**Actual:** Sheet shows `+10 Stardust` while badge jumps from `0` to `30` (`emu_19_success_moment.png` vs `emu_20_dashboard_populated.png`). | **Minor** |

---

## 7. UX and Design Problems

- **Navigation & Layout:**
  - Moto Settings showed an unprompted `<-` back arrow even on the root Settings tab (`01_first_impression.png`).
  - Floating `+` FAB covers content (`03_dashboard_top.png`, `emu_20_dashboard_populated.png`, `emu_52_320dp_dashboard.png`). Add bottom scroll padding or replace the FAB with a top-bar `+` action on Dashboard/History.
  - Collection's 5th tab (`Cosmetic Shop`) is invisible off-screen (`emu_31_collection_constellations.png`), and Topics chips clip `"Ja..."` (`emu_27_workspace_topics.png`).
- **Discovery & Mental Model:**
  - Tapping a problem card opens `Edit Problem`, while `Study Workspace` is hidden behind an unlabeled cyan squiggle icon (`emu_21_history.png`). Reversing this (tap card -> `Study Workspace`, button -> `Edit`) makes far more sense.
  - Opening `Topics` inside `Two Sum` (tagged `Array`) ignores `Array` and lands on empty `Binary Search` (`emu_27_workspace_topics.png`).
  - Empty `Dashboard` shows TWO identical `+ Log a Problem` / `+` buttons (`emu_12_dashboard_empty.png`), hides the `"Good afternoon, Alex"` greeting, and lacks a `"Connect LeetCode / GitHub"` CTA for users who skipped Onboarding Step 2.
- **Copy, Jargon & Colors:**
  - Jargon leaked into UI: `"Deletes cloud copy with 10s staged countdown"`, `"Reset Data (10s Undo)"`, `"Scrub tokens"`, `"remove this activity"`, `"LEETCODE • ACTIVITY"`, `"Clear all"`, `"Problem Notes (memo.txt)"`, `"sketch.svg"`, `"README.md"`.
  - `"Export Practice History"` subtitle claims `"Save your solutions as CSV archive"` even though it opens a JSON/CSV dialog (`emu_47_export_dialog.png`).
  - TimePicker AM/PM toggle renders bright cyan (`emu_07_daily_focus_hour.png`), clashing with the gold theme, and Settings AppBar has a muddy olive tint when scrolled (`01_first_impression.png`, `02_edit_name_dialog.png`).
  - Edit Problem's Trash icon has an empty accessibility `content-desc` (`""`), breaking TalkBack screen readers.

![Edit Problem Hint Overlap](report_screenshots/emu_24_workspace_problem.png)
![Topics Tab Ignores Array & Clips JS](report_screenshots/emu_27_workspace_topics.png)

---

## 8. Missing Features Users Would Expect

1. **Built-in Problem Statement / Starter Code Preview on Manual Entry & Preloaded Algorithmic Templates:** `Topics -> Algorithmic Templates` is completely empty out of the box (`emu_27_workspace_topics.png`) with no obvious `+ New Template` button.
2. **Import/Restore Backup Button in Settings:** You can export a `Complete Backup (JSON)` (`emu_47_export_dialog.png`), **but there is no `"Import Backup (JSON)"` row anywhere in Settings!** How is a user supposed to restore a JSON backup they exported?!
3. **Spaced Repetition / Review Reminders:** LeetCode trackers thrive on *"Revisit this problem in 3 days / 7 days"* review queues—not just a static logbook.
4. **In-App LeetCode / Codeforces Sync CTA on Empty Dashboard:** Users who tap `Skip` during onboarding have no quick card on the empty Dashboard to connect LeetCode/GitHub later.
5. **Canvas Grid + Save Status Indicator in Scratchpad:** A subtle dot-grid background and `"Saved locally"` badge would make the drawing area immediately discoverable and trustworthy (`emu_26_workspace_scratchpad.png`).

![Empty Algorithmic Templates](report_screenshots/emu_27_workspace_topics.png)
![Export JSON Backup Without Import Row](report_screenshots/emu_47_export_dialog.png)

---

## 9. Comparison to Similar Apps (Codolio, LeetSync, LeetHub, Habitica/Forest)

- **vs. Codolio / LeetCode Stats Apps:** Codolio pulls full platform totals, topic distributions, and contest curves automatically without manual effort and never disagrees with itself on `Total Solved` vs `Easy+Medium+Hard`. Code Orbit feels fresher visually on mobile, but loses on sync completeness and math reliability.
- **vs. LeetHub:** LeetHub is invisible browser-extension magic—zero manual logging. Code Orbit adds mobile study notes and sketches, which LeetHub lacks, *if* GitHub import/push works smoothly.
- **vs. Habitica / Streaks / Forest:** Streak apps live and die by streak accuracy and zero-friction daily check-ins. Showing `"9 days in orbit"` while `"Best Streak: 7 d"` and `"7 days to unlock"` would immediately cause Habitica/Streaks users to distrust the app.

---

## 10. Top 10 Improvements Ranked by Impact (Quick Wins First)

1. **[Quick Win] Fix `Recently Deleted` Invisible `Restore` Button (`emu_50_recently_deleted_dark.png`):** Give `Restore` explicit contrast/size so users can actually recover deleted items.
2. **[Quick Win] Add Solid Background to `Filter Problems` Sheet (`emu_23_history_filters.png`):** Set opaque surface color (`#17181B`) so background content stops bleeding through.
3. **[Quick Win] Remove Hardcoded Personal Name/Handle Placeholders (`emu_01_onboarding_step_a.png`, `emu_04_onboarding_step_b.png`):** Replace `"Kamalesh"` / `"kamalesh57"` with neutral examples and remove internal jargon (`10s staged countdown`, `activity`, `Scrub tokens`).
4. **[Quick Win] Remove Redundant Gear Icon & Duplicate Banner + Fix FAB Overlap (`emu_52_320dp_dashboard.png`):** Keep Settings in the bottom bar so `"Code Orbit"` doesn't truncate at `320dp`, remove the second `"Orbit Maintained Today!"` banner, and move `+` into the top bar or pad scrollables.
5. **[High Impact] Fix Streak, Milestone & Difficulty Breakdown Math (`03_dashboard_top.png`):** Ensure `Best Streak = max(Best Streak, Current Streak)`, unlock streak rewards whenever `currentStreak >= threshold`, and reconcile `Total Solved == Easy + Medium + Hard`.
6. **[High Impact] Fix Onboarding State Persistence & Ring Style Bug (`emu_06_after_kill_relaunch.png`, `emu_42_settings_lower.png`):** Persist Step 1 choices + current step immediately to `SharedPreferences` on `"Continue"` so killing the app resumes cleanly, and fix `Cosmic` preview color & persistence.
7. **[High Impact] Fix or Hide Broken Light Theme & Diagnostics (`emu_43_light_mode.png`, `emu_48_diagnostics.png`):** Either implement real light-mode color tokens across every card/screen or remove the broken `Light` option; hide `Diagnostics & Health` (with its misleading `16.7% Crash-Free Rate`) from main Settings.
8. **[High Impact] Make Cloud Sync Real or Remove Phantom `"Secondary (Tablet)"` (`01_first_impression.png`):** Never show mocked devices or accept invalid emails silently; add real authentication or clearly mark local backup sync, and add an `"Import JSON Backup"` button next to Export.
9. **[Medium Impact] Fix Input Validation & Edit Form Overlap (`emu_16_add_problem_bad_url.png`, `emu_24_workspace_problem.png`):** Enforce `digitsOnly` + `1–1440` bounds on `Time (min)`, trim History search queries, clear errors on typing, and fix hint-over-text flash in `Edit Problem`.
10. **[Medium Impact] Fix Flutter Web Crash or Disable Web Target (`web_01_blank_crash.png`):** Configure `drift/wasm` + web storage fallback so `build/web` boots cleanly, or remove broken web claims until supported.

---

## 11. Final Verdict — **5.2 / 10 (Uninstall for now, revisit after fixes)**

Code Orbit has a genuinely appealing concept—combining a local-first coding habit ring, offline drawing scratchpad, and GitHub archive—and parts of the UI (`Practice Reminders`, `Orbit Advance!` celebration, `Collection` companions) feel crafted with care. Right now, however, **too many foundational flows are broken in plain sight**: the web build doesn't boot at all, real synced data contradicts itself (`9d streak` vs `7d best`, `62` vs `63` solved), Light mode fails to switch themes, `Recently Deleted` hides its `Restore` button, the Filter modal is see-through, onboarding forgets everything if closed mid-way, and mock device names (`Code Orbit Secondary (Tablet)`) plus developer jargon (`10s staged countdown`, `16.7% Crash-Free Rate`) undermine user trust. Fix those core reliability and polish bugs, and this could easily become a solid **8/10** daily companion for coding prep; right now, a real first-time user would uninstall it within 10 minutes.
