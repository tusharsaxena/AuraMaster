# Test and sim mode re-look 2026-12-30: inventory

`/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.0), run by `/dev-copilot:wow-pre-release` on
branch `feat/2026-12-30-pre-release` at `61cefba`. The last re-look is `docs/test-sim/2026-12-26/`
(`2dbe3c2`). This bundle reads everything since it, `2dbe3c2..61cefba`, and re-checks the carried rows.

- **Standard:** Ka0s WoW Addon Standard **v2.153.1**, read from the sibling checkout, clean, HEAD `2a41941`
  equal to `git ls-remote origin master`. Read as what changed since v2.142.0, the version the
  last bundle checked against: all of `preview-mode`'s changes, and in `options-ui`, `skinning`,
  `standalone-windows`, `anti-patterns`, `clients`, `client-quirks` and `testing` the changed lines that
  speak of previews, samples, markers, simulators or tool windows. The verdicts on unchanged rules are
  carried from the earlier bundles.
- **Library:** LibKa0s **v1.150.0** (root `CLAUDE.md`). No simulator ships here, so the Sim document is not read.
- **Clients:** `retail+forever`. TOC `## Interface: 120107, 16001`, unchanged since the last bundle.
- **Deviations read:** `docs/ARCHITECTURE.md`, `## Documented deviations`. One row concerns test mode: the
  placeholders fade in but hide at once when the mode ends (TS2-1).
- **Earlier answers carried in:** TS2-4, TS-6 and TS-7, all deferred.

## What changed since 2026-12-26

The whole diff of `core/`, `modules/`, `settings/`, `defaults/`, `locales/` and the TOC was read.

| Commit | Change | Test or sim impact |
|---|---|---|
| `14532d7` | Four functions split to stay under CCN 15. In `modules/Preview.lua`, `SetTestMode` gave its switch to `switchTestMode`, and `warmOne` gave its count and pool to `warmCount` and `warmPool`. `ContainerManager.FlushPending` and `LifecycleSetup`'s `standDown` were split the same way | None. Read line by line: the same calls in the same order, under the same conditions |
| `1b5dce0`, `866ec0d` | Versions 2.1.1 and 2.2.0 | None |
| `347de52`, `65309a6` | General > Window gains **Tool window scale** (`general.toolScale`); three composed rows keep their own words before the library's default sentence | None on the containers. The row scales the library's own windows: debug console, copy, performance and skin picker |
| `30e77ca` and the re-vendors v1.143.0 to v1.150.0 | Library and kit | The skin picker opens at the tool window scale. The sample marker (`WidgetsMarker.lua`) is for export windows, and this addon has none |
| `0efcafc`, `ee7536e` | Seed research frozen for Retail 12.1.7.71586 and WoW Forever 1.60.1.71619 | **Closes TS2-4**: the currency suite reads the newest freeze by itself |

## 1.1 What the addon draws

Rows 1 to 75 of the earlier bundles stand. The span adds one state, row 76: the library's tool windows at
another scale. No container draws anything new, and there is no new event-driven feature.

## 1.2 Inventory of test and sim data

The two discovery searches were run again. Nothing appeared or went.

- **A. Test mode.** `Preview.SetTestMode(on, why, full)` (`modules/Preview.lua:83`) is the one switch behind
  `/am test on|full|off`, the Master controls row, the launcher entry, the skin picker's eye and the preset
  picker. It is session-only, refused in combat, and ended by combat start (`core/AuraMaster.lua:188`).
  Data: `C.PREVIEW_AURAS_BY_CLIENT` (`core/Constants.lua:457`), with 5 buffs, 6 debuffs and 3 weapon enchants
  per client, and the held `full` state of 16 (`Preview.FullSet`). Both are constant tables, so every toggle
  draws the same.
- **B. Unlock preview.** Strips and drag handles over live auras. Unlocking does not turn test mode on.
- **C. Simulator.** None.
- **D. One-shot previews.** The preset picker's preview, the skin picker's eye, and the Text section's Preview
  box (`C.TEXT_SAMPLE_AURAS_BY_CLIENT`, `core/Constants.lua:435`).
- **E. Sample people.** None. The placeholders name spells.
- **F. Suites.** `test_preview`, `test_preview_currency`, `test_preview_stepped`, `test_preview_warm`,
  `test_presets_preview`, `test_presetpicker_loading`, `test_anchors_teststrip`, `test_render_coverage`,
  `test_sample_names` and `test_fade`. Only `test_fade` changed, for Tool window scale.
- **G. Smoke rows.** The test-mode rows are signed off. FADE-14, the Tool window scale tooltip, is open. It is
  a settings row and not test data.
- **H. Docs.** `docs/scope.md`, `docs/slash-dispatch.md`, `docs/data-flow.md` and the README's Usage. The span
  changed no behavior they describe.

## 1.4 The client split

Nothing in the span exists on one client only. Each client has its own placeholder set.

**Currency.** `tests/test_preview_currency.lua` checks every placeholder and text sample for its id, name and
icon against its client's newest `docs/spell-research/<date>-<client>/raw/`. That is now
`2026-12-30-retail` (12.1.7.71586, the build line the TOC's 120107 names) and `2026-12-30-forever`
(1.60.1.71619). All pass on both. The sets themselves did not change.

The open seed questions do not touch these sets. They are about which ids the category lists hold, not whether
a spell exists.

## 1.5 Secret values and combat

Unchanged. Test mode refuses in combat and ends when it starts, so it never draws a secret value. The live
paths are driven with the kit's secret simulator by the suites the 2026-12-09 bundle lists.

## 1.7 Baseline

Run through `ka0s-bounded`, output kept out of the repo.

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua --jobs auto` | 2738 passed, 0 failed, 1 skipped | 2737 passed, 0 failed, 2 skipped |
| `luacheck .` | 0 warnings / 0 errors in 252 files | the same run |
| `python3 -m pytest -q tools/spell-research` | 457 passed, **1 failed** | the same run |

The failed test is `test_retail.py::RepoTest::test_the_newest_bundle_is_fully_ruled`. It was red before this
step and waits for the owner's seed answers. The addon's own suites and lint, which this command's baseline
names, are green. The full commit gate is not, so no code could be committed here. None needed to be.
