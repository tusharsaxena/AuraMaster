# Analysis — 20261209-221736

- **Addon:** AuraMaster 1.1.0 (label `release gate`: the release-gate pass of the 2026-12-09 addon polish; not a `--release` run, since no version was bumped)
- **Verdict:** green, on both kit profiles
- **Commit:** 2fef346 (feat/2026-12-09-addon-polish), clean tree
- **Previous run:** 20261209-191535 (at f096c4e, 2 commits behind this one)

## Headline

All four suites pass and the verdict is green ([`manifest.json`](manifest.json)). The headless suite also passes under the Forever profile. The two functions the previous run found above CCN 15, `Preview.SetTestMode` (23) and `Anchors.UpdateTestStrip` (16), are now CCN 10 each, so max CCN is back to 15 and warnings to 0 ([`complexity.txt`](complexity.txt)). The release gate's conditions (all four suites at `pass`, zero functions above CCN 15, no blind or crashed files) now hold on this tree; `/dev-copilot:bump-version` still evaluates them from its own `--release` run before the tag.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-191535 |
|---|---|---|---|---|
| lint (gates commit and tag) | pass | 0 warnings / 0 errors in 243 files | [`lint.txt`](lint.txt) | none: 243 files, 0/0 |
| tests (gates commit and tag) | pass | 2662 passed, 1 skipped, 0 failed, 2663 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 2662 → 2663 |
| tests, Forever profile (gates commit and tag) | pass | 2661 passed, 2 skipped, 0 failed, 2663 total | no artifact: `KA0S_KIT_CLIENT=forever lua tests/run.lua`, bounded (console only) | total 2662 → 2663 |
| perf (recorded; gates the tag only) | pass | 14 scenarios, no failures | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | none in scenarios or api/iter |
| complexity (recorded; gates the tag only) | pass | see below | [`complexity.txt`](complexity.txt) | max CCN 23 → 15, warnings 2 → 0 |

**Complexity is reported in full**, because a single figure cannot be compared across a change in
size.

| Metric | Value |
|---|---|
| Total NLOC | 68022 |
| Functions | 7174 |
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

The roster lists AuraMaster as `Retail · Forever`, so the headless suite ran under both profiles (`clients-§6`). The Retail run wrote this bundle. The Forever run wrote nothing to disk; its console reported `2661 passed, 0 failed, 2 skipped, 2663 total`, figures that exist only as console output.

Every suite passed, so none needs a failure paragraph. The skips are the same as at the previous run:

- **Retail, 1 skip.** The diagnostics-contract case for an addon that opts out of logging; this addon keeps the default ([`tests.txt`](tests.txt)).
- **Forever, 2 skips.** That case, plus `v12: the frozen split is the shipped CC Root and CC Snare lists exactly`, which checks Retail data Forever does not ship.

A skip counts toward the total, never toward `passed`. At a release it reads as NOT EVALUATED.

## What moved

- **lint**: did not move. 0/0 over 243 files; the `.luacheckrc` exclusions are unchanged (`libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/automated-tests/`, `_dev/`).
- **tests**: 2662 → 2663 (+1). The new case is `coverage: the FULL state's flips while on are switches too: a line and a VISIBILITY_CHANGED each (TS-4)` in `test_debug_coverage.lua` (10 → 11, [`test-cases.md`](test-cases.md)). It is the characterization case written before the `SetTestMode` split, pinning the `on, full` / `on` / `off` [Preview] lines and one VISIBILITY_CHANGED per switch, which no case pinned before. `docs/test-cases.md` matches this bundle's inventory and the README badge reads 2662/2662.
- **perf**: 14 scenarios both runs, `failures` empty in both [`perf.json`](perf.json) files. api/iter did not move in any scenario. bytes/iter moved only in `applyPass` (107059.0 → 107077.0); every other scenario is identical. ms/iter is for orientation only and not compared across runs. The commits between the two runs touch no perf-bracketed path beyond the two refactored functions, which run on test-mode switches and the test strip, not on the aura path.
- **complexity**:
  - **Totals:** NLOC 67995 → 68022 and functions 7168 → 7174. The six new functions are the four helpers the split added (`refusedInCombat`, `holdFull`, `modeWord` in `modules/Preview.lua`; `testStripWanted` in `modules/Anchors.lua`) and the new test case's two closures.
  - **Averages:** avg NLOC 8.4 and avg CCN 2.4 held; avg tokens 77.3 → 77.2.
  - **Max CCN and warnings:** 23 → 15 and 2 → 0 ([`complexity.txt`](complexity.txt)). `Preview.SetTestMode` is CCN 10 at `modules/Preview.lua:64-79` and `Anchors.UpdateTestStrip` CCN 10 at `modules/Anchors.lua:1314-1330`. Both were guard and defaulting density; the split moved the combat refusal, the FULL hold and the log word into locals and replaced `x and true or false` with `not not x`, with no change in behavior (commit `2fef346`).
  - **Band:** 12 files, unchanged. `modules/Anchors.lua` 1371 → 1377 from the six-line helper.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. Both entries from 20261209-191535 were peeled at `2fef346`.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/Database_Migrations.lua` | 1298 | Accepted (carried forward) — frozen migration ladder, not tangle |
| 1000–1500 (on notice) | `defaults/Presets.lua` | 1009 | Accepted (carried forward) — preset data plus the pure builder |
| 1000–1500 (on notice) | `modules/Anchors.lua` | 1377 | Accepted (carried forward) — one concern; the test-strip code is the seam to peel if it grows (previous run's Action 3) |
| 1000–1500 (on notice) | `modules/Anchors_Snap.lua` | 1164 | Accepted (carried forward) — the snap pick and its geometry |
| 1000–1500 (on notice) | `modules/Container.lua` | 1027 | Accepted (carried forward) — one cohesive class |
| 1000–1500 (on notice) | `modules/ContainerManager.lua` | 1000 | Accepted (carried forward) — at the band floor |
| 1000–1500 (on notice) | `settings/Filters.lua` | 1019 | Accepted (carried forward) — one settings page |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1025 | Split planned (AMS-14), unchanged at 1025 lines, so its trigger has not fired |
| 1000–1500 (on notice) | `tests/test_pages_layout.lua` | 1009 | Accepted (carried forward) — suite file, case count |
| 1000–1500 (on notice) | `tests/test_presetpicker.lua` | 1197 | Accepted (carried forward) — suite file, case count |
| 1000–1500 (on notice) | `tests/test_presets_data.lua` | 1404 | Accepted (carried forward) — suite file, case count |
| 1000–1500 (on notice) | `tests/test_slash_verbs.lua` | 1151 | Accepted (carried forward) — suite file, case count |

The full dispositions are in [`../RESULTS.md`](../RESULTS.md), carried forward verbatim by the runner; this run adds none, because nothing newly crossed. This is not a release run, so it adds nothing to the three-release shelf life of any **Accepted** entry.

## Actions

1. The preview and simulation re-look (preview-mode, *Kept current at every release*) is still owed at the next `--release` run, as the previous run's Action 2 said. This run is not a release, so the `## Preview and simulation data` section is omitted (`automated-tests-§5`).
2. `modules/Anchors.lua` is at 1377 lines; the previous run's Action 3 (move the test-strip code to its own file on the next change that grows it) still stands.
