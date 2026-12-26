# Analysis — 20261226-134232

- **Addon:** AuraMaster 2.1.1 → 2.2.0 (release run)
- **Verdict:** green
- **Commit:** 318d26b (master)
- **Previous run:** 20261226-114238 (the 2.1.1 release run, earlier today)

## Headline

This is the 2.2.0 release run. The owner ruled on 2026-12-26 that every addon ships as 2.2.0, so the untagged 2.1.1 release is re-versioned rather than followed by a new one; the code is the same. All four suites pass on a clean tree under the Retail profile, no function is above CCN 15, and there are no blind or crashed files ([`manifest.json`](manifest.json)), so all six release-gate conditions hold. The headless suite also passes under the Forever profile: 2732 passed, 2 skipped, 0 failed, 2734 total (console of `KA0S_KIT_CLIENT=forever lua tests/run.lua`, which writes no bundle). The eleven files owed a fix or a tracked deviation ID at 2.1.1 are still owed, and the AMS-14 split of `settings/Schema.lua` has still not landed.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-114238 |
|---|---|---|---|---|
| lint | pass (gates the run and the commit) | 0 warnings / 0 errors in 252 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass (gates the run and the commit) | 2733 passed, 1 skipped, 0 failed, 2734 total (Retail). Forever: 2732 passed, 2 skipped, 0 failed, 2734 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged at 2734 cases |
| perf | pass (recorded; gates the tag, not the commit) | 14 scenarios, budgets 76/76 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | API and byte figures unchanged; ms figures noisy (machine load, see below) |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | unchanged: NLOC 70190, functions 7471, avg CCN 2.4, max 15 |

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

- **Code:** nothing. The two commits since the previous run (`1b5dce0` Release 2.1.1, `318d26b` the pre-release record) touch only the version strings, the README and docs.
- **lint, tests, complexity:** identical figures; ten functions at CCN 15, none over.
- **perf:** the same 14 scenarios with identical API and byte figures; ms/iter moved in both directions with no code change (`applyPass` 2.163 → 2.521, `unitSwap` 0.0033 → 0.0060, `probeOverheadOff` 0.0404 → 0.0337, `emptyWatchAura` 0.00011 → 0.00007), so the swing is machine load from the release runs going on in parallel, not a regression. All 76 frame-budget checks within.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

The 14 rows and their dispositions are in [`RESULTS.md`](../RESULTS.md)'s watch list, every one unchanged in size since the 2.1.1 run. 2.2.0 re-versions the untagged 2.1.1, so the release-run counts do not move. In short:

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/FilterCompiler.lua` | 1024 | Accepted, first release run in the band (2.1.1, re-cut as 2.2.0) |
| 1000–1500 (on notice) | `settings/GeneralSpells.lua` | 1030 | Accepted, first release run in the band (2.1.1, re-cut as 2.2.0) |
| 1000–1500 (on notice) | `modules/Anchors_Snap.lua` | 1164 | Fourth release run Accepted; fix or deviation ID owed since 2.1.0 |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1025 | AMS-14 split still owed |
| 1000–1500 (on notice) | `core/Database_Migrations.lua`, `defaults/Presets.lua`, `modules/Anchors.lua`, `modules/Container.lua`, `modules/ContainerManager.lua`, `settings/Filters.lua`, `tests/test_pages_layout.lua`, `tests/test_presetpicker.lua`, `tests/test_presets_data.lua`, `tests/test_slash_verbs.lua` | 1009–1404 | Third release run Accepted (2.0.0, 2.1.0, 2.2.0): fix or deviation ID owed |

## Preview and simulation data

- **Answer:** Current (carried from the 2.1.1 release run)
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` for 2.1.1 (the owner delegated the answer to the run lead); this re-version adds no code, so the answer stands
- **Files reviewed:** test-mode data: `modules/Preview.lua`, `core/Constants.lua` (the placeholder tables, which the discovery heuristic misses), `core/SkinSetup.lua`, `defaults/Categories_Retail.lua`, `modules/Style.lua`, `tools/spell-research/fixtures/combatlog-sample.txt`; simulator: none (no file name matches `sim`, and no file loads `LibKa0s-Sim-1.0`); suites: `tests/test_presets_preview.lua`, `tests/test_preview.lua`, `tests/test_preview_currency.lua`, `tests/test_preview_stepped.lua`, `tests/test_preview_warm.lua`, `tests/test_sample_names.lua`.
- **Commits since the previous release touching them:** 7 (against 13 that touched `core/`, `modules/` or `settings/`; `<since>` is the `2.1.0-release` tag); none since the 2.1.1 release run.
- **Note:** The test and sim re-look of 2026-12-26 (`docs/test-sim/2026-12-26/`) found the span's one test-mode change, the stepped fill, already covered by its own suites, and proposed nothing; the lead ruled Current, citing that bundle.

## Showcase

Showcase: captured at 7210eae (2026-12-12), 21 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. The ten files on their third release run Accepted and `modules/Anchors_Snap.lua` on its fourth: each owes a split or a tracked deviation ID (anti-pattern #53). Carried from the 2.1.1 run, no tracking yet.
2. `settings/Schema.lua`: the AMS-14 split (`settings/Schema_Bulk.lua`) is still owed.
