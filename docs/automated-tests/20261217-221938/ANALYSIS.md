# Analysis — 20261217-221938

- **Addon:** AuraMaster 2.0.0 → 2.1.0 (release run, `--release 2.1.0`; the manifest's `addonVersion` is 2.0.0 because the run gates the bump before any file changes)
- **Verdict:** green, on both kit profiles
- **Commit:** 01fb6cc (feat/2026-12-17-release-2.1.0), clean tree
- **Previous run:** 20261210-233456 (the 2.0.0 release run, at 1aaa5ea)

## Headline

All four suites pass and the verdict is green ([`manifest.json`](manifest.json)). The headless suite also passes under the Forever profile. All six release-gate conditions hold: lint, tests, perf and complexity at `pass`, zero functions above CCN 15, and `blindFiles` 0 and `crashedFiles` 0. Since 2.0.0 the suite grew by 15 cases, most of them the new `test_fade.lua`, and perf did not move. Two things need acting on: the `settings/Schema.lua` split (AMS-14) was owed before this release and has not landed, and `modules/Anchors_Snap.lua` has now been Accepted at three consecutive release runs (see Actions).

The first gate run on 2026-12-17 (`20261217-214718`, the same commit) was refused as part of the collection-wide release, which stopped because 15 of the 21 addons failed the gate. That run passed every gate here, so this repo has no REL-FIX commits. Its record is in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/AuraMaster/`. This run is the re-run, and it is the release bundle.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-233456 |
|---|---|---|---|---|
| lint (gates commit and tag) | pass | 0 warnings / 0 errors in 244 files | [`lint.txt`](lint.txt) | files 243 → 244 (`tests/test_fade.lua`) |
| tests (gates commit and tag) | pass | 2679 passed, 1 skipped, 0 failed, 2680 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 2665 → 2680 |
| tests, Forever profile (gates the tag) | pass | 2678 passed, 2 skipped, 0 failed, 2680 total | no artifact: `KA0S_KIT_CLIENT=forever lua tests/run.lua`, bounded (console only) | total 2665 → 2680 |
| perf (recorded; gates the tag only) | pass | 14 scenarios, no failures | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | none in scenarios, api/iter or bytes/iter |
| complexity (recorded; gates the tag only) | pass | see below | [`complexity.txt`](complexity.txt) | NLOC 68040 → 68485, functions 7178 → 7218 |

**Complexity is reported in full**, because a single figure cannot be compared across a change in
size.

| Metric | Value |
|---|---|
| Total NLOC | 68485 |
| Functions | 7218 |
| Avg NLOC / function | 8.4 |
| Avg CCN | 2.4 |
| Max CCN | 15 |
| Avg tokens / function | 77.3 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 12 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The roster lists AuraMaster as `Retail · Forever`, so the headless suite ran under both profiles (`clients-§6`). The Retail run wrote this bundle. The Forever run wrote nothing to disk; its console reported `2678 passed, 0 failed, 2 skipped, 2680 total`.

Every suite passed, so none needs a failure paragraph. The skips are the same as at the previous run:

- **Retail, 1 skip.** The diagnostics-contract case for an addon that opts out of logging; this addon keeps the default ([`tests.txt`](tests.txt)).
- **Forever, 2 skips.** That case, plus `v12: the frozen split is the shipped CC Root and CC Snare lists exactly`, which checks Retail data Forever does not ship.

A skip counts toward the total, never toward `passed`.

## What moved

- **lint**: 0/0 both runs, over 243 → 244 files; the new file is `tests/test_fade.lua`. Same `.luacheckrc` exclusions.
- **tests**: 2665 → 2680 (+15), per [`test-cases.md`](test-cases.md):
  - `test_fade.lua` is new, with 14 cases: the window fade (LibKa0s#98), the General > Window rows and test mode's fade-in holder.
  - `test_framepicker.lua` 15 → 16 (the stand-down stops only this addon's pick), `test_preview.lua` 37 → 38, `test_pages_situations.lua` 11 → 12 and `test_pages_bars.lua` 15 → 16 (the LibKa0s#135 S-3 and S-4 rows).
  - `test_compat.lua` 37 → 35 and `test_skin_surfaces.lua` 7 → 6: the frame picker moved to LibKa0s-Widgets' `FramePick`, so `Compat.GetMouseFocus` and the addon's own overlay paint went, and their cases with them.
- **perf**: 14 scenarios both runs, `failures` empty in both [`perf.json`](perf.json) files. api/iter and bytes/iter are identical in every scenario. ms/iter is for orientation only and not compared across runs.
- **complexity**:
  - **Totals:** NLOC 68040 → 68485 and functions 7178 → 7218, from the fade seam, the new suite and the S-3/S-4 rows.
  - **Averages:** avg NLOC 8.4 and avg CCN 2.4 held; avg tokens 77.2 → 77.3.
  - **Max CCN and warnings:** 15 and 0, unchanged ([`complexity.txt`](complexity.txt)).
  - **Band:** the same 12 files. Three line counts moved: `modules/Container.lua` 1027 → 1051, `settings/Filters.lua` 1019 → 1040 and `modules/Anchors.lua` 1377 → 1373.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. A release run cannot have one: the gate it passed is zero functions above CCN 15.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/Database_Migrations.lua` | 1298 | Accepted (carried forward): frozen migration ladder, not tangle. Second release run in the band (2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `defaults/Presets.lua` | 1009 | Accepted (carried forward): preset data plus the pure builder. Second release run in the band |
| 1000–1500 (on notice) | `modules/Anchors.lua` | 1373 | Accepted (carried forward): one concern; the test-strip code is the seam to peel if it grows. Second release run in the band |
| 1000–1500 (on notice) | `modules/Anchors_Snap.lua` | 1164 | Accepted (carried forward), **third consecutive release run** (1.1.0, 2.0.0, 2.1.0): a fix or a tracked deviation ID is now owed (anti-pattern #53) |
| 1000–1500 (on notice) | `modules/Container.lua` | 1051 | Accepted (carried forward): one cohesive class. Second release run in the band |
| 1000–1500 (on notice) | `modules/ContainerManager.lua` | 1000 | Accepted (carried forward): at the band floor. Second release run in the band |
| 1000–1500 (on notice) | `settings/Filters.lua` | 1040 | Accepted (carried forward): one settings page. Second release run in the band |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1025 | Split planned (AMS-14), **overdue**: the trigger fired at the 2.0.0 release run and the split was owed before this release; it has not landed |
| 1000–1500 (on notice) | `tests/test_pages_layout.lua` | 1009 | Accepted (carried forward): suite file, case count. Second release run in the band |
| 1000–1500 (on notice) | `tests/test_presetpicker.lua` | 1197 | Accepted (carried forward): suite file, case count. Second release run in the band |
| 1000–1500 (on notice) | `tests/test_presets_data.lua` | 1404 | Accepted (carried forward): suite file, case count. Second release run in the band |
| 1000–1500 (on notice) | `tests/test_slash_verbs.lua` | 1151 | Accepted (carried forward): suite file, case count. Second release run in the band |

The full dispositions are in [`../RESULTS.md`](../RESULTS.md); each cell there now ends with its 2.1.0 carry-forward and release-run count. Nothing newly crossed at this run.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21 addons)
- **Files reviewed:**
  - Test-mode data: `modules/Preview.lua`, `tests/test_presets_preview.lua`, `tests/test_preview.lua`, `tests/test_preview_currency.lua`, `tests/test_sample_names.lua`, `tools/spell-research/fixtures/combatlog-sample.txt`, `core/SkinSetup.lua`, `defaults/Categories_Retail.lua`, `modules/Style.lua`, `tools/spell-research/sid_scan.py`. Dropped as a false match: `media/screenshots/showcase/social-preview.png` (a showcase image).
  - Simulator: none (no file name matches `sim`, and no file loads `LibKa0s-Sim-1.0`)
  - Suites: `tests/test_presets_preview.lua`, `tests/test_preview.lua`, `tests/test_preview_currency.lua`
- **Commits since `2.0.0-release` touching them:** 2 (`992ec4b`, `2c236f6`), against 6 that touched `core/`, `modules/` or `settings/`
- **Note:** Refreshed by the TS2 pass of the 2026-12-16 pre-release run (`docs/test-sim/2026-12-16/`, run by `/dev-copilot:wow-test-sim-mode-data`, merged 2026-12-17): `2193d92` (TS2-0, the re-look), `992ec4b` (TS2-1, test mode fades its placeholders in through a holder; `modules/Preview.lua`, `core/Constants.lua`, `tests/test_fade.lua`), `0188acd` (TS2-2, the stand-up fade seen in test mode, smoke FADE-11) and `53daa33` (TS2-3, a case for test mode held across a stand-down and stand-up). The placeholder tables live in `core/Constants.lua`, which the discovery heuristic does not match.

## Showcase

Showcase: captured at 7210eae (2026-12-12), 6 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `settings/Schema.lua`: the AMS-14 split (the bulk bracket and stored-value equality to `settings/Schema_Bulk.lua`) was owed before this release and is still owed. 2.1.0 ships with it overdue.
2. `modules/Anchors_Snap.lua`: Accepted at three consecutive release runs (1.1.0, 2.0.0, 2.1.0). Peel the pair pick into its own file, or record a tracked deviation ID for it, before the next release (anti-pattern #53). New here.
3. `modules/Anchors.lua` is at 1373 lines; the standing action (move the test-strip code to its own file on the next change that grows it) still holds.
