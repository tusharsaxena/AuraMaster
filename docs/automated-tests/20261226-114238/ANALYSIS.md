# Analysis — 20261226-114238

- **Addon:** AuraMaster 2.1.0 → 2.1.1 (release run)
- **Verdict:** green
- **Commit:** 14532d7 (master)
- **Previous run:** 20261217-221938 (the 2.1.0 release run)

## Headline

This is the 2.1.1 release run. All four suites pass on a clean tree under the Retail profile, no function is above CCN 15, and there are no blind or crashed files ([`manifest.json`](manifest.json)), so all six release-gate conditions hold. The headless suite also passes under the Forever profile: 2732 passed, 2 skipped, 0 failed, 2734 total (console of `KA0S_KIT_CLIENT=forever lua tests/run.lua`, which writes no bundle). The first gate run on 2026-12-26 (`20261226-112500`, at `1828e2a`) was refused with four functions above CCN 15 (`CM.FlushPending` 21, `standDown` 17, `Preview.SetTestMode` 16, `warmOne` 16); `14532d7` split them with behavior unchanged, and this is the run the gate passed on. The refused bundle was not kept. Seven files in the 1000–1500 band reach their third release run Accepted and are owed a fix or a tracked deviation ID.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-221938 |
|---|---|---|---|---|
| lint | pass (gates the run and the commit) | 0 warnings / 0 errors in 252 files | [`lint.txt`](lint.txt) | 244 → 252 files |
| tests | pass (gates the run and the commit) | 2733 passed, 1 skipped, 0 failed, 2734 total (Retail). Forever: 2732 passed, 2 skipped, 0 failed, 2734 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2680 → 2734 cases |
| perf | pass (recorded; gates the tag, not the commit) | 14 scenarios, budgets 76/76 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | frame budgets new (none at the previous run); `applyPass` bytes 107059 → 105379 |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | NLOC 68485 → 70190, functions 7218 → 7471; avg CCN 2.4 held, max 15 held |

| Metric | Value |
|---|---|
| Total NLOC | 70190 |
| Functions | 7471 |
| Avg NLOC / function | 8.3 |
| Avg CCN | 2.4 |
| Max CCN | 15 |
| Avg tokens / function | 76.6 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass.

## What moved

- **lint:** still 0/0, over 8 more files (244 → 252): the new suites of the perf run (stepped fill, idle warm, apply slices, kept tabs and their kin).
- **tests:** 2680 → 2734 cases ([`test-cases.md`](test-cases.md)): the stepped test-mode fill and idle warm, the apply pass in slices, the batched preset write, the paged Spell categories list, kept Filters tabs, the icon crop and the re-vendor contract cases.
- **perf:** the same 14 scenarios ([`perf.txt`](perf.txt)); `applyPass` 1.876 → 2.163 ms/iter with 30 calls/iter unchanged and bytes 107059 → 105379, `restyle` 1.489 → 1.768 ms/iter, the rest within noise; API and byte figures otherwise unchanged. New this run: 76 frame-budget checks (performance-§13), all within, each holding its deterministic bytes, API, frame and widget ceilings as well as ms.
- **complexity:** max CCN 15 held, ten functions at 15 (none over); the four the refused run warned on now measure 15 or less after `14532d7`. Two files newly in the 1000–1500 band: `modules/FilterCompiler.lua` (1024) and `settings/GeneralSpells.lua` (1030), both from `aa20bd6`'s claim index and paged list.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

The 14 rows and their dispositions are in [`RESULTS.md`](../RESULTS.md)'s watch list. In short:

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/FilterCompiler.lua` | 1024 | Accepted, new this run |
| 1000–1500 (on notice) | `settings/GeneralSpells.lua` | 1030 | Accepted, new this run |
| 1000–1500 (on notice) | `modules/Anchors_Snap.lua` | 1164 | Fourth release run Accepted; fix or deviation ID owed since 2.1.0 |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1025 | AMS-14 split still owed |
| 1000–1500 (on notice) | `core/Database_Migrations.lua`, `defaults/Presets.lua`, `modules/Anchors.lua`, `modules/Container.lua`, `modules/ContainerManager.lua`, `settings/Filters.lua`, `tests/test_pages_layout.lua`, `tests/test_presetpicker.lua`, `tests/test_presets_data.lua`, `tests/test_slash_verbs.lua` | 1009–1404 | Third release run Accepted (2.0.0, 2.1.0, 2.1.1): fix or deviation ID now owed |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the run lead)
- **Files reviewed:** test-mode data: `modules/Preview.lua`, `core/Constants.lua` (the placeholder tables, which the discovery heuristic misses), `core/SkinSetup.lua`, `defaults/Categories_Retail.lua`, `modules/Style.lua`, `tools/spell-research/fixtures/combatlog-sample.txt`; simulator: none (no file name matches `sim`, and no file loads `LibKa0s-Sim-1.0`); suites: `tests/test_presets_preview.lua`, `tests/test_preview.lua`, `tests/test_preview_currency.lua`, `tests/test_preview_stepped.lua`, `tests/test_preview_warm.lua`, `tests/test_sample_names.lua`.
- **Commits since the previous release touching them:** 7 (against 13 that touched `core/`, `modules/` or `settings/`; `<since>` is the `2.1.0-release` tag)
- **Note:** The test and sim re-look of 2026-12-26 (`docs/test-sim/2026-12-26/`) found the span's one test-mode change, the stepped fill, already covered by its own suites, and proposed nothing; the lead ruled Current, citing that bundle. The 7 commits: `1d613d4` (stepped test-mode fill), `8b50a7a` (idle placeholder warm), `8853b0d` (batched preset write), `8df5b6d` (apply pass in slices), `ff8921d` (their review fixes), `44c0c7d` (icon crop) and `14532d7` (the CCN split).

## Showcase

Showcase: captured at 7210eae (2026-12-12), 19 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. The ten files on their third release run Accepted and `modules/Anchors_Snap.lua` on its fourth: each owes a split or a tracked deviation ID (anti-pattern #53). New here, no existing tracking.
2. `settings/Schema.lua`: the AMS-14 split (`settings/Schema_Bulk.lua`) is still owed.
