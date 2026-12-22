Delta: LibKa0s v1.137.0 -> v1.138.0

Written 2026-12-22 by the IR-RV-AuraMaster re-vendor on `feat/2026-12-21-is-redesign-lk140` (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`), non-interactive: the run's plan decides the adoptions. The tag is `v1.138.0` at `7ad5fbc1`, a local tag not yet pushed.

## 3a. Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` -> `CLAUDE.md:36` named v1.137.0.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> its `CLAUDE.md` names v1.137.0. They agree.
- `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit` diffed against the payload: `tests/_kit` matches; `libs/LibKa0s` differs only by the undeclared icons and the pruned voice packs (`media/sounds/callout`). Base v1.137.0.
- `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0`: 22 commits (IR-LK-ICON, IR-LK-140..143, IR-LK-153..162, IR-LK-REV, IR-LK-REL).
- Step 0 (this addon): newest single-tag bundle `2026-12-20-v1.137.0` states base v1.135.0, and the provenance before `4dd10aa` was v1.135.0: ok. No base correction.

## 3b. Actual version

The minors before the copy matched v1.137.0 (3a's payload diff). No skew.

## 3c. Per-file minor delta (files the tag's `LibKa0s.xml` and `LibKa0sForever.xml` list; only the ones that moved)

| File | v1.137.0 | v1.138.0 |
|---|---|---|
| CoreIcon.lua | (new) | local ICON_MINOR = 1 |
| TooltipBlock.lua | local MAJOR, MINOR = "LibKa0s-TooltipBlock-1.0", 3 | local MAJOR, MINOR = "LibKa0s-TooltipBlock-1.0", 4 |
| TooltipBlockRoles.lua | (new) | local ROLES_MINOR = 1 |
| FeedModel.lua | local MODEL_MINOR = 8 | local MODEL_MINOR = 9 |
| FeedRow.lua | local ROW_MINOR = 8 | local ROW_MINOR = 9 |
| WaypointArrowProvider.lua | (new) | local PROVIDER_MINOR = 1 |
| SkinPaintExtras.lua | local EXTRAS_MINOR = 19 | local EXTRAS_MINOR = 20 |
| SkinPaintTitle.lua | (new) | local TITLE_MINOR = 1 |
| SkinPaintControls.lua | local CONTROLS_MINOR = 21 | local CONTROLS_MINOR = 22 |
| SkinEUI.lua | local EUI_MINOR = 5 | local EUI_MINOR = 6 |
| Widgets.lua | local MAJOR, MINOR = "LibKa0s-Widgets-1.0", 34 | local MAJOR, MINOR = "LibKa0s-Widgets-1.0", 35 |
| WidgetsReorder.lua | local REORDER_MINOR = 7 | local REORDER_MINOR = 8 |
| WidgetsAutocomplete.lua | local AUTOCOMPLETE_MINOR = 8 | local AUTOCOMPLETE_MINOR = 9 |
| WidgetsHeader.lua | local HEADER_MINOR = 7 | local HEADER_MINOR = 8 |
| WidgetsReorderPool.lua | (new) | local POOL_MINOR = 1 |
| WidgetsVirtualBand.lua | (new) | local BAND_MINOR = 1 |
| Export.lua | local MAJOR, MINOR = "LibKa0s-Export-1.0", 1 | local MAJOR, MINOR = "LibKa0s-Export-1.0", 2 |
| ExportWindow.lua | local WINDOW_MINOR = 2 | local WINDOW_MINOR = 3 |
| DebugLog.lua | local MAJOR, MINOR = "LibKa0s-DebugLog-1.0", 26 | local MAJOR, MINOR = "LibKa0s-DebugLog-1.0", 27 |
| DebugLogDiagnostics.lua | local DIAG_MINOR = 18 | local DIAG_MINOR = 19 |
| Options.lua | local MAJOR, MINOR = "LibKa0s-Options-1.0", 42 | local MAJOR, MINOR = "LibKa0s-Options-1.0", 43 |
| OptionsFlow.lua | local FLOW_MINOR = 4 | local FLOW_MINOR = 5 |
| OptionsIdSuggest.lua | local SUGGEST_MINOR = 2 | local SUGGEST_MINOR = 3 |
| OptionsIdList.lua | local IDLIST_MINOR = 9 | local IDLIST_MINOR = 10 |
| OptionsTabbed.lua | local TABBED_MINOR = 4 | local TABBED_MINOR = 5 |
| OptionsScroll.lua | local SCROLL_MINOR = 14 | local SCROLL_MINOR = 15 |
| OptionsNav.lua | local NAV_MINOR = 7 | local NAV_MINOR = 8 |
| OptionsIconChooser.lua | local CHOOSER_MINOR = 2 | local CHOOSER_MINOR = 3 |
| IconBrowserWindow.lua | local WINDOW_MINOR = 3 | local WINDOW_MINOR = 4 |
| ForeverDB.lua | local MAJOR, MINOR = "LibKa0s-ForeverDB-1.0", 8 | local MAJOR, MINOR = "LibKa0s-ForeverDB-1.0", 10 |
| ForeverDBCreatures.lua | local CREATURES_MINOR = 2 | local CREATURES_MINOR = 3 |
| ForeverDBLoad.lua | local LOAD_MINOR = 1 | local LOAD_MINOR = 2 |
| Recipes.lua | local MAJOR, MINOR = "LibKa0s-Recipes-1.0", 2 | local MAJOR, MINOR = "LibKa0s-Recipes-1.0", 3 |
| RecipesForever.lua | local DATA_MINOR = 1 | local DATA_MINOR = 2 |

Six files are new: `CoreIcon.lua`, `TooltipBlockRoles.lua`, `WaypointArrowProvider.lua`, `SkinPaintTitle.lua`, `WidgetsReorderPool.lua`, `WidgetsVirtualBand.lua`. No file removed upstream. The ForeverDB and Recipes rows now load from the new second aggregate `LibKa0sForever.xml` (LibKa0s#153), which this addon does not ship (3i).

## 3d. Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` and `diff -r` are empty for both payloads, both directions. After the prune the library differs only by the undeclared icons, the voice packs and the seven Forever files.

## 3e. Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` outside `libs/` and `tests/`: unchanged from v1.137.0. No lookup of `LibKa0s-ForeverDB-1.0` or `LibKa0s-Recipes-1.0` in the addon's code (`tests/test_disabled.lua:202` reads ForeverDB's load frame only if the major is present; with `forever: no` it is absent and the block is skipped).

## 3f. Kit revision

`Kit.VERSION` 78 -> 81 (`tests/_kit/framework.lua:20`). Both payloads move together (the pairing rule).

## 3g. Contract delta and blockers

The v1.138.0 CHANGELOG's "What a consumer owes" lines name re-pins of minors, `MODULES` sets and surface-parity stubs. Against this addon:

### Blockers (fixed in the re-vendor commit)

- `tests/test_surface_parity.lua` (parity: the Options stub): the live Options instance gains `KeepProbe` (LibKa0s `OptionsTabbed.lua:345`, minor 5, `docs/api/Options` at v1.138.0). `settings/OptionsSetup.lua`'s no-op list gains `"KeepProbe"`.
- Two doc citations: `DEPENDENCIES.md:63` cited `tests/_kit/vendor_sync.lua:599` and `:908`, which moved with kit 80/81 (now `:807` `git -C … show` and `:1154` `git ls-files -s`); `docs/ARCHITECTURE.md:157` cited `settings/OptionsSetup.lua:467`, moved by the two-line stub addition to `:469`.
- `DEPENDENCIES.md:115`'s verify command names v1.138.0.

No host-supplied `__Attach*` member's call site moved.

## 3h. Unrecorded vendored tags

The 3h listing prints `v1.30.0` only: it is recorded by the undated `docs/revendor/2026-09-12/` bundle's line 1 (a folder name with no tag), as the v1.77.0 bundle already noted. No span bundle.

## 3i. Declarations

- `LibKa0s icons:` (`CLAUDE.md:37`) kept unchanged: v1.138.0 adds no library-drawn icon and no media change (`git -C ../LibKa0s diff --stat v1.137.0 v1.138.0 -- LibKa0s/media` is empty).
- No `LibKa0s sounds:` line (none).
- New: `LibKa0s forever: no.` at `CLAUDE.md:38`, directly under the icons line (the run's plan: `no` everywhere but TradeCraft and Item Search). Aura Master reads neither ForeverDB nor Recipes (`DEPENDENCIES.md:27`). The TOC lists `libs\LibKa0s\LibKa0s.xml` only.

## 3j. Tests assuming the whole icon folder

`tests/test_optionssetup.lua:501` opens `info.tga`, a declared icon. No blocker.

### Blocker found at the gate (fixed in the re-vendor commit)

- `tests/perf.lua`: `railLayout`'s bytes measured 134,737 on both kit profiles against a 134,700 ceiling (`tests/perf_budgets.lua`). The figure moved with the payload alone; the row is re-pinned to 137,500 (the file's rule: the larger profile plus about 2%, rounded up) with a dated RE-PINNED note.
