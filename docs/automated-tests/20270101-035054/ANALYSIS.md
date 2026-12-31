# Analysis — 20270101-035054

- **Addon:** AuraMaster 2.2.0 → 2.3.0 (release run)
- **Verdict:** green
- **Commit:** bf0df85 (feat/2026-12-30-pre-release)
- **Previous run:** 20261226-134232 (the 2.2.0 release run)

## Headline

**Release gate passed for 2.3.0.** All four suites pass on a clean tree under the Retail profile, no function is above CCN 15, and there are no blind or crashed files ([`manifest.json`](manifest.json)). The headless suite also passes under the Forever profile: 2787 passed, 2 skipped, 0 failed, 2789 total (console of `KA0S_KIT_CLIENT=forever lua tests/run.lua`, which writes no bundle). Nothing here blocks the release.

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 256 files |
| Tests | PASS | 0 failed of 2789 (2788 passed, 1 skipped) |
| Perf | PASS | 14 scenarios, budgets 76/76 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |
| Forever tests | PASS | 0 failed of 2789 (2787 passed, 2 skipped) |

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-134232 |
|---|---|---|---|---|
| lint | pass (gates the run, the commit and the tag) | 0 warnings / 0 errors in 256 files | [`lint.txt`](lint.txt) | 4 more files, still clean |
| tests | pass (gates the run, the commit and the tag) | 2788 passed, 1 skipped, 0 failed, 2789 total (Retail). Forever: 2787 passed, 2 skipped, 0 failed, 2789 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 55 more cases |
| perf | pass (recorded; gates the tag, not the commit) | 14 scenarios, budgets 76/76 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same 14 scenarios and 76 checks; see below |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | larger, not denser |

| Metric | Value |
|---|---|
| Total NLOC | 71693 |
| Functions | 7624 |
| Avg NLOC / function | 8.3 |
| Avg CCN | 2.4 |
| Max CCN | 15 |
| Avg tokens / function | 76.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 13 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass. The case skipped on both profiles is the diagnostics contract's opt-out case, which does not apply because this addon's report turns logging on. Forever also skips the v12 frozen-list case, which holds Retail data ([`tests.txt`](tests.txt) and the Forever console).

## What moved

- **lint:** 252 to 256 files, 0/0 both times.
- **tests:** 2734 to 2789 cases. Three suites are new in [`test-cases.md`](test-cases.md): `test_container_visibility`, `test_debug_coverage_flows` and `test_settings_words`.
- **perf, scenarios:** API calls per iteration are identical and bytes per iteration agree to within one byte ([`perf.json`](perf.json)). Nearly every ms figure is lower. The previous run was made while other release runs loaded the machine, so that is not read as a speedup.
- **perf, frame budgets:** 76 checks, none over. The nearest to its ms budget is `testModeFill20` at 6.976 of 10. Every check also holds bytes and API calls, so none rests on ms alone.
  - Five checks carry new ceilings, set in `85bdcdb` (AM-58) with the reason for each: `pickerHide`, `railLayout`, `layoutTabPositionandgrowth` and `layoutTabScaleandstrata` on bytes, and `filtersTabSituations` on widgets (19 to 25, the new Combat section).
  - `generalTabWindow` draws 8 widgets, up from 7, and is now at its ceiling of 8. The new row there is Tool window scale (`347de52`).
  - Two byte figures moved a lot inside unchanged ceilings: `iconsTabBorder` 202816 to 368576 (ceiling 874200) and `railText` 1290148 to 641173 (ceiling 1316000). Their widget and API counts did not change. The cause was not looked into.
- **complexity:** NLOC up 1503 and functions up 153, with the averages for NLOC and CCN unchanged. That is growth, not density.
- **files in the band:** 14 to 13. `settings/Schema.lua` left it with the split in `8c169ed`; nothing entered.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

The full dispositions are in [`RESULTS.md`](../RESULTS.md)'s watch list. In short:

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/Database_Migrations.lua` | 1298 | Tracked: AM-42 |
| 1000–1500 (on notice) | `defaults/Presets.lua` | 1009 | Tracked: AM-42 |
| 1000–1500 (on notice) | `modules/Anchors.lua` | 1414 (was 1377) | Tracked: AM-42; 11 lines under its re-check trigger of 1425 |
| 1000–1500 (on notice) | `modules/Anchors_Snap.lua` | 1165 (was 1164) | Tracked: AM-42 |
| 1000–1500 (on notice) | `modules/Container.lua` | 1122 (was 1068) | Tracked: AM-42; trigger 1150 |
| 1000–1500 (on notice) | `modules/ContainerManager.lua` | 1215 (was 1119) | Tracked: AM-42; looked at again in AM-59, trigger 1300 |
| 1000–1500 (on notice) | `modules/FilterCompiler.lua` | 1024 | Accepted, second release run in the band |
| 1000–1500 (on notice) | `settings/Filters.lua` | 1092 (was 1075) | Tracked: AM-42; trigger 1150 |
| 1000–1500 (on notice) | `settings/GeneralSpells.lua` | 1030 | Accepted, second release run in the band |
| 1000–1500 (on notice) | `tests/test_pages_layout.lua` | 1009 | Tracked: AM-42 |
| 1000–1500 (on notice) | `tests/test_presetpicker.lua` | 1222 (was 1206) | Tracked: AM-42 |
| 1000–1500 (on notice) | `tests/test_presets_data.lua` | 1404 | Tracked: AM-42 |
| 1000–1500 (on notice) | `tests/test_slash_verbs.lua` | 1151 | Tracked: AM-42 |

No tracked file has reached its re-check trigger.

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The bundle is `docs/test-sim/2026-12-31-2/`, made for this release on 2026-12-31 and still holding at this commit.
- **Files reviewed:** test-mode data and its routes: `modules/Preview.lua`, `modules/Presets.lua`, `core/Constants.lua`, `core/AuraMaster.lua`, `core/LifecycleSetup.lua`; simulator: none; suites: `tests/test_preview.lua`, `tests/test_preview_currency.lua`, `tests/test_preview_stepped.lua`, `tests/test_preview_warm.lua`, `tests/test_presets_preview.lua`, `tests/test_presetpicker_loading.lua`, `tests/test_anchors_teststrip.lua`, `tests/test_render_coverage.lua`, `tests/test_sample_names.lua`, `tests/test_fade.lua`, `tests/test_disabled.lua`, `tests/test_container_visibility.lua`. The list joins this bundle's inventory with the two it carries forward, `docs/test-sim/2026-12-30/` and `docs/test-sim/2026-12-31/`.
- **Commits since the previous release touching them:** 10, merges left out (`<since>` is the `2.2.0-release` tag).
- **Note:** No sample data or scenario needed a change. The look's one row, TS3-1 (P3), corrected four docs and reworded smoke row FADE-11 in `b2fb25a`; FADE-11's Result is blank and waits for the owner. The owner left two P3 rows for later on 2026-12-31: TS-6, the Text style's running-out blink does not show in test mode, and TS-7, a placeholder shows no tooltip. No P1 or P2 row is open.

## Actions

1. `modules/FilterCompiler.lua` and `settings/GeneralSpells.lua`: if either is still in the band at the next release run, it owes a split or a tracked ID (automated-tests-§4). New here.
2. `modules/Anchors.lua`: 11 more lines reach AM-42's re-check trigger. The seam is the drag handle and its unlock furniture, into a sibling file.
