# Analysis — 20261210-233456

- **Addon:** AuraMaster 1.1.0 → 2.0.0 (release run, `--release 2.0.0`; the manifest's `addonVersion` is 1.1.0 because the run gates the bump before any file changes)
- **Verdict:** green, on both kit profiles
- **Commit:** 1aaa5ea (feat/2026-12-10-release-2.0.0), clean tree
- **Previous run:** 20261209-221736 (at 2fef346, 13 commits behind this one); previous release run 20261009-191725 (1.1.0)

## Headline

All four suites pass and the verdict is green ([`manifest.json`](manifest.json)). The headless suite also passes under the Forever profile. All six release-gate conditions hold: lint, tests, perf and complexity at `pass`, zero functions above CCN 15, and `blindFiles` 0 and `crashedFiles` 0. Nothing moved since the previous run apart from two new skin-picker cases from the LibKa0s v1.131.0 re-vendor. One thing needs acting on: `settings/Schema.lua` is still in the 1000–1500 band, and that fires its planned split's trigger (see Actions).

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-221736 |
|---|---|---|---|---|
| lint (gates commit and tag) | pass | 0 warnings / 0 errors in 243 files | [`lint.txt`](lint.txt) | none: 243 files, 0/0 |
| tests (gates commit and tag) | pass | 2664 passed, 1 skipped, 0 failed, 2665 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 2663 → 2665 |
| tests, Forever profile (gates the tag) | pass | 2663 passed, 2 skipped, 0 failed, 2665 total | no artifact: `KA0S_KIT_CLIENT=forever lua tests/run.lua`, bounded (console only) | total 2663 → 2665 |
| perf (recorded; gates the tag only) | pass | 14 scenarios, no failures | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | none in scenarios or api/iter |
| complexity (recorded; gates the tag only) | pass | see below | [`complexity.txt`](complexity.txt) | NLOC 68022 → 68040, functions 7174 → 7178 |

**Complexity is reported in full**, because a single figure cannot be compared across a change in
size.

| Metric | Value |
|---|---|
| Total NLOC | 68040 |
| Functions | 7178 |
| Avg NLOC / function | 8.4 |
| Avg CCN | 2.4 |
| Max CCN | 15 |
| Avg tokens / function | 77.2 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 12 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The roster lists AuraMaster as `Retail · Forever`, so the headless suite ran under both profiles (`clients-§6`). The Retail run wrote this bundle. The Forever run wrote nothing to disk; its console reported `2663 passed, 0 failed, 2 skipped, 2665 total`.

Every suite passed, so none needs a failure paragraph. The skips are the same as at the previous run:

- **Retail, 1 skip.** The diagnostics-contract case for an addon that opts out of logging; this addon keeps the default ([`tests.txt`](tests.txt)).
- **Forever, 2 skips.** That case, plus `v12: the frozen split is the shipped CC Root and CC Snare lists exactly`, which checks Retail data Forever does not ship.

A skip counts toward the total, never toward `passed`.

## What moved

- **lint**: did not move. 0/0 over 243 files, same `.luacheckrc` exclusions.
- **tests**: 2663 → 2665 (+2). Both new cases are in `test_skin_picker.lua` (27 → 29, [`test-cases.md`](test-cases.md)): a new profile whose skin picker is closed by the close control, or by Escape, with no choice wears the client's default skin. They came with the LibKa0s v1.131.0 re-vendor (`32b3e56`).
- **perf**: 14 scenarios both runs, `failures` empty in both [`perf.json`](perf.json) files. api/iter did not move in any scenario. bytes/iter moved only in `applyPass` (107077.0 → 107059.0, back to the figure of 20261209-191535); every other scenario is identical. ms/iter rose about 35% across the board, which tracks host load (every bounded slot was busy when the run queued) rather than code: the only addon source change between the runs is a comment in `core/Compat.lua`. ms/iter is for orientation only and not compared across runs.
- **complexity**:
  - **Totals:** NLOC 68022 → 68040 and functions 7174 → 7178, from the two new test cases' closures.
  - **Averages:** avg NLOC 8.4, avg CCN 2.4 and avg tokens 77.2 all held.
  - **Max CCN and warnings:** 15 and 0, unchanged ([`complexity.txt`](complexity.txt)).
  - **Band:** 12 files, unchanged, with the same line counts.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. A release run cannot have one: the gate it passed is zero functions above CCN 15.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/Database_Migrations.lua` | 1298 | Accepted (carried forward): frozen migration ladder, not tangle. First release run in the band |
| 1000–1500 (on notice) | `defaults/Presets.lua` | 1009 | Accepted (carried forward): preset data plus the pure builder. First release run in the band |
| 1000–1500 (on notice) | `modules/Anchors.lua` | 1377 | Accepted (carried forward): one concern; the test-strip code is the seam to peel if it grows. First release run in the band |
| 1000–1500 (on notice) | `modules/Anchors_Snap.lua` | 1164 | Accepted (carried forward): the snap pick and its geometry. Second release run in the band (1.1.0, 2.0.0) |
| 1000–1500 (on notice) | `modules/Container.lua` | 1027 | Accepted (carried forward): one cohesive class. First release run in the band |
| 1000–1500 (on notice) | `modules/ContainerManager.lua` | 1000 | Accepted (carried forward): at the band floor. First release run in the band |
| 1000–1500 (on notice) | `settings/Filters.lua` | 1019 | Accepted (carried forward): one settings page. First release run in the band |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1025 | Split planned (AMS-14). Its trigger, "the next release run that finds it still in the band", fired at this run; the split is owed before the next release |
| 1000–1500 (on notice) | `tests/test_pages_layout.lua` | 1009 | Accepted (carried forward): suite file, case count. First release run in the band |
| 1000–1500 (on notice) | `tests/test_presetpicker.lua` | 1197 | Accepted (carried forward): suite file, case count. First release run in the band |
| 1000–1500 (on notice) | `tests/test_presets_data.lua` | 1404 | Accepted (carried forward): suite file, case count. First release run in the band |
| 1000–1500 (on notice) | `tests/test_slash_verbs.lua` | 1151 | Accepted (carried forward): suite file, case count. First release run in the band |

The full dispositions are in [`../RESULTS.md`](../RESULTS.md). Nothing newly crossed at this run. The only authored change there is the `settings/Schema.lua` cell, which now records that its trigger fired. No **Accepted** entry has reached three consecutive release runs: `modules/Anchors_Snap.lua` is at two, and every other entry entered the band after the 1.1.0 release.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:**
  - Test-mode data: `modules/Preview.lua`, `tests/test_presets_preview.lua`, `tests/test_preview.lua`, `tests/test_preview_currency.lua`, `tests/test_sample_names.lua`, `tools/spell-research/fixtures/combatlog-sample.txt`, `core/SkinSetup.lua`, `defaults/Categories_Retail.lua`, `modules/Style.lua`, `tools/spell-research/sid_scan.py`
  - Simulator: none (no file name matches `sim`, and no file loads `LibKa0s-Sim-1.0`)
  - Suites: `tests/test_presets_preview.lua`, `tests/test_preview.lua`, `tests/test_preview_currency.lua`
- **Commits since the previous release touching them:** 49 (since `1.1.0-release`), against 142 that touched `core/`, `modules/` or `settings/`
- **Note:** Refreshed by the 2026-12-09 test-sim pass (`docs/test-sim/2026-12-09/`, run by `/dev-copilot:wow-test-sim-mode-data`). Its fix commits, each touching discovered files: `1626dbb` (TS-1, Forever's test-mode placeholders name Forever's own spells; `tests/test_preview.lua`, `tests/test_preview_currency.lua`), `07eb0c7` (TS-2, a TEST badge on each root when LibKa0s is absent; `modules/Preview.lua`), `91c48d3` (TS-3, the pandemic wash on the running-out placeholder; `modules/Preview.lua`, `tests/test_preview.lua`), `b6b65a7` (TS-4, `/am test full`; `modules/Preview.lua`, `tests/test_preview.lua`) and `97eda79` (TS-5, two-digit stacks and two-hour timers in the full state; `modules/Preview.lua`, `tests/test_preview.lua`). The placeholder tables themselves live in `core/Constants.lua` (`C.PREVIEW_AURAS_BY_CLIENT`, `C.TEXT_SAMPLE_AURAS_BY_CLIENT`), which the discovery heuristic does not match; TS-1 and TS-3 touched it.

## Actions

1. `settings/Schema.lua`: the AMS-14 split (the bulk bracket and stored-value equality to `settings/Schema_Bulk.lua`) is owed before the next release; this release run fired its trigger.
2. `modules/Anchors.lua` is at 1377 lines; the standing action (move the test-strip code to its own file on the next change that grows it) still holds.
