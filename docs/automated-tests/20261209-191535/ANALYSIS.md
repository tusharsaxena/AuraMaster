# Analysis — 20261209-191535

- **Addon:** AuraMaster 1.1.0 (the 2026-12-09 addon-polish record, not a release run)
- **Verdict:** green, on both kit profiles
- **Commit:** f096c4e (feat/2026-12-09-addon-polish), clean tree
- **Previous run:** 20261115-144535 (at acb5545, 162 commits behind this one)

## Headline

All four suites pass and the verdict is green ([`manifest.json`](manifest.json)). The headless suite also passes under the Forever profile. Since the previous record, 162 commits landed: the presets rounds, the settings rework, the test-sim fixes (TS-1 to TS-5), the LibKa0s v1.130.0 re-vendor and the combat-refusal pass. Over that span the suite grew 2520 → 2662 cases, lint grew 226 → 243 files at 0/0, and perf grew 12 → 14 scenarios. There is one thing to act on. Complexity now warns on two functions: `Preview.SetTestMode` at CCN 23 and `Anchors.UpdateTestStrip` at CCN 16. Both came from the test-sim work. Neither fails this run or blocks a commit, but together they block the next **tag**, which needs zero functions above CCN 15.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261115-144535 |
|---|---|---|---|---|
| lint (gates commit and tag) | pass | 0 warnings / 0 errors in 243 files | [`lint.txt`](lint.txt) | files 226 → 243, still 0/0 |
| tests (gates commit and tag) | pass | 2661 passed, 1 skipped, 0 failed, 2662 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 2520 → 2662 |
| tests, Forever profile (gates commit and tag) | pass | 2660 passed, 2 skipped, 0 failed, 2662 total | no artifact: `KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh --suite tests --no-bundle` (console only) | total 2520 → 2662 |
| perf (recorded; gates the tag only) | pass | 14 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | scenarios 12 → 14 |
| complexity (recorded; gates the tag only) | pass | see below | [`complexity.txt`](complexity.txt) | max CCN 15 → 23, warnings 0 → 2 |

**Complexity is reported in full**, because a single figure cannot be compared across a change in
size.

| Metric | Value |
|---|---|
| Total NLOC | 67995 |
| Functions | 7168 |
| Avg NLOC / function | 8.4 |
| Avg CCN | 2.4 |
| Max CCN | 23 |
| Avg tokens / function | 77.3 |
| Warnings (CCN > 15) | 2 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 12 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The roster lists AuraMaster as `Retail · Forever`, so the headless suite ran under both profiles (`clients-§6`). The Retail run wrote this bundle. The Forever run (`KA0S_KIT_CLIENT=forever`, `--suite tests --no-bundle`) wrote nothing to disk. Its console reported `tests pass — 2660 passed, 0 failed, 2 skipped, 2662 total` and a green verdict. Those Forever figures exist only as console output, and this bundle has no artifact for them.

Every suite passed, so none needs a failure paragraph. The run had two kinds of skip, and both were present before this run.

- **Retail, 1 skip.** The diagnostics-contract case for an addon that opts out of logging. It skips because this addon keeps the default ([`tests.txt`](tests.txt)).
- **Forever, 2 skips.** The same diagnostics-contract case, plus `v12: the frozen split is the shipped CC Root and CC Snare lists exactly`. That case checks Retail data, which Forever does not ship.

A skip counts toward the total, never toward `passed`. At a release it reads as NOT EVALUATED.

Complexity passes as a suite because warnings do not fail a run. The two warnings above CCN 15 are still the finding of this record (see the watch list). Blind files and crashed files are both 0, so the figures are sighted and measured.

## What moved

- **lint**: still 0/0, now over 243 files instead of 226 ([`lint.txt`](lint.txt)). The 17 new files include the preset restack migration (`core/Database_PresetRestack.lua`) and new suite files. The `.luacheckrc` exclusions did not change: `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/automated-tests/`, `_dev/`.
- **tests**: 2520 → 2662 (+142). Diffing the two [`test-cases.md`](test-cases.md) inventories by file shows new suites and growth in existing ones:
  - **New suites:** `test_anchors_place.lua` (13), `test_anchors_teststrip.lua` (10), `test_anchors_settings.lua` (5), `test_database_restack.lua` (13), `test_presetpicker_titlebar.lua` (12), `test_preset_icon_time.lua` (7), `test_defaults_v22.lua` (7), `test_settings_refuse_combat.lua` (7), `test_pages_flush_notes.lua` (6), `test_presets_look.lua` (5), `test_preview_currency.lua` (3), `test_presetpicker_selected.lua` (3), `test_sample_names.lua` (2), `test_pages_stray_rows.lua` (2), `test_toc_paths.lua` (2).
  - **Growth in existing suites:** `test_skin_switch.lua` 34 → 46, `test_preview.lua` 32 → 37, `test_presetpicker.lua` 48 → 53, `test_presets_cluster.lua` 9 → 13 and `test_slash_verbs.lua` 60 → 64, plus smaller moves elsewhere.
  - **Shrinkage:** `test_presets_data.lua` 29 → 27, `test_slash.lua` 35 → 34 and `test_anchors_tooltip.lua` 6 → 5.
  - **Skips:** 1 on Retail and 2 on Forever, the same as before.
  - **Docs:** `docs/test-cases.md` matches this bundle's inventory, and the README badge reads 2661/2661, which equals the Totals row.
- **perf**: 12 → 14 scenarios. The two new ones are `viewSwap` and `viewSwapAbsent`, each at 0 api/iter and 0 bytes/iter ([`perf.json`](perf.json)).
  - **Engine calls:** api/iter did not move in any of the 12 scenarios both runs share.
  - **Allocation:** bytes/iter moved only in the noise. `applyPass` went 107062.5 → 107059.0, `restyle` 50646.1 → 50682.0, and `restyleText` and `restyleTextGlow` each moved by 0.1. The rest are identical: `compile` 4136.0, `visibilityPass` 384.0, `unitSwap` 0.0, the three probe scenarios 384.0–384.5, and `unitAuraFiltered` and `emptyWatchAura` 0.0.
  - **Timing:** ms/iter is for orientation only and is not compared across runs. The whole run took 74074 → 113762 ms per `manifest.json`.
- **complexity**:
  - **Totals:** NLOC 63807 → 67995 and functions 6723 → 7168 ([`complexity.txt`](complexity.txt)).
  - **Averages:** avg NLOC per function held at 8.4 and avg CCN at 2.4. Avg tokens per function went 76.8 → 77.3. The addon grew without getting denser on average.
  - **Max CCN and warnings:** max CCN went 15 → 23 and warnings 0 → 2. This is a real move, not a newly measured function: the previous run was sighted too, with 0 blind files.
  - **`Preview.SetTestMode`:** went over at TS-4 (`b6b65a7`, the FULL state for `/am test full`). It is now CCN 23 at `modules/Preview.lua:38-64`.
  - **`Anchors.UpdateTestStrip`:** went over at TS-2 (`07eb0c7`, the TEST badge when LibKa0s is absent). It is now CCN 16 at `modules/Anchors.lua:1308-1324`.
  - **Band:** 11 → 12 files. `defaults/Presets.lua` (858 → 1009) and `tests/test_pages_layout.lua` (979 → 1009) entered. `defaults/Categories.lua` left (1399 → 675) after RS-02 moved the Retail seed lists to `defaults/Categories_Retail.lua`.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|
| `Anchors.UpdateTestStrip` | 16 | `modules/Anchors.lua` | **Peel next** (new): blocks the release gate. Guard density, not tangle |
| `Preview.SetTestMode` | 23 | `modules/Preview.lua` | **Peel next** (new): blocks the release gate. Mostly defaulting and guarding around three real branches |

Both are newly crossed at this run. The runner left their Disposition cells blank, and this record rules each one **Peel next**. `lizard` counts every `and`/`or` as a decision, so the two scores come mostly from normalizing (`x and true or false`) and nil-guard idioms, not from nested control flow.

- **`Anchors.UpdateTestStrip`:** straight-line code with four normalizations, plus two `on and not …` tests.
- **`Preview.SetTestMode`:** has three real branches: the combat refusal, the full-state redress loop and the moved switch. The rest is guards.

In each function, moving the predicates or the refusal and redress into locals brings it under 16 without changing behavior. A refactor here stays inside performance-§11's limits, and the existing preview and test-strip suites already cover it.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/Database_Migrations.lua` | 1298 | Accepted (carried) |
| 1000–1500 (on notice) | `defaults/Presets.lua` | 1009 | Accepted (new): preset data plus the pure builder, max CCN 15 (`place`) |
| 1000–1500 (on notice) | `modules/Anchors.lua` | 1371 | Accepted (carried) |
| 1000–1500 (on notice) | `modules/Anchors_Snap.lua` | 1164 | Accepted (carried) |
| 1000–1500 (on notice) | `modules/Container.lua` | 1027 | Accepted (carried) |
| 1000–1500 (on notice) | `modules/ContainerManager.lua` | 1000 | Accepted (carried) |
| 1000–1500 (on notice) | `settings/Filters.lua` | 1019 | Accepted (carried) |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1025 | Re-ruled 2026-12-08 (AMS-14): split planned (carried) |
| 1000–1500 (on notice) | `tests/test_pages_layout.lua` | 1009 | Accepted (new): suite file, 53 cases, max CCN 13 |
| 1000–1500 (on notice) | `tests/test_presetpicker.lua` | 1197 | Accepted (carried) |
| 1000–1500 (on notice) | `tests/test_presets_data.lua` | 1404 | Accepted (carried) |
| 1000–1500 (on notice) | `tests/test_slash_verbs.lua` | 1151 | Accepted (carried) |

The full disposition text for each row is in `RESULTS.md`. Several carried entries grew a lot without new rulings:

- `modules/Anchors.lua`: 1081 → 1371, the PS-AM place spec and the test strip.
- `core/Database_Migrations.lua`: 1214 → 1298.
- `tests/test_presetpicker.lua`: 1074 → 1197.
- `tests/test_slash_verbs.lua`: 1034 → 1151.

Their dispositions describe a single concern and still hold. But `modules/Anchors.lua` is now 129 lines under the 1500 cap and contains one of the two warned functions, so the test-strip code is the obvious seam to peel next. `settings/Schema.lua` is unchanged at 1025 lines, so its AMS-14 trigger ("the first change that adds lines to this file") has not fired.

This is not a release run, so it adds nothing to the three-release shelf life of any **Accepted** entry. The last release run was 20261009-191725 (1.0.1 → 1.1.0).

## Actions

1. `modules/Preview.lua` (`Preview.SetTestMode`, CCN 23) and `modules/Anchors.lua` (`Anchors.UpdateTestStrip`, CCN 16): peel both under CCN 16 before the next version bump. The tag gate needs zero functions above CCN 15 (`automated-tests-§3`), and `/dev-copilot:bump-version` will refuse while either remains. This is new here, and is recorded as side finding S-6 for AuraMaster in the 2026-12-09 addon-polish plan.
2. The preview and simulation re-look (preview-mode, *Kept current at every release*) is owed at the next release run, not this one. This run is not a release, so the template omits the `## Preview and simulation data` section (automated-tests-§5). For whoever runs that bump: since `1.1.0-release`, 24 commits have touched the test-mode data and its suites (`modules/Preview.lua`, `core/Constants.lua`, `tests/test_preview.lua`, `tests/test_preview_currency.lua`). They include TS-1 to TS-5 (Forever's own placeholder spells, the TEST badge, the pandemic wash, the FULL state, two-digit stacks and two-hour timers). That points to a **Refreshed** answer citing those commits, but the bump has to make that call. AuraMaster ships no simulator.
3. `modules/Anchors.lua` is at 1371 lines and still growing (1081 → 1371 over this span). If the next test-strip or place-spec change adds to it, move the test-strip code (`Anchors.UpdateTestStrip`, `Anchors.CarriesTestStrip`, `Anchors.HideTestStrip`, `buildTestStrip`) into a file of its own rather than growing this one. This is new here.
