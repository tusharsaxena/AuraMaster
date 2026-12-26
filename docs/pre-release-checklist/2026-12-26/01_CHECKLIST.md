# AuraMaster: pre-release checklist, 2026-12-26 (standard v2.142.0)

Last release: 2.1.0-release (2026-12-17), 44 commits since. HEAD 14532d7 on master.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | `git fetch` ok; branch master = default; `branch.dirty` empty (record left out); behind 0 (ahead 2: the B13 commit 1828e2a and the complexity commit 14532d7) |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:36 v1.142.0 = newest tag v1.142.0 (`git ls-remote`); byte-identity half rides B4 |
| releasing-§2.B3 | Standard reference current | pass | 3 places present (TOC X-Standard, README badge, CLAUDE.md Standards compliance); quirks stamps v2.142.0 = current v2.142.0 |
| releasing-§2.B4 | Four-suite battery | owed | owed — Step 2 |
| releasing-§2.B5 | Interface numbers current | pass | AuraMaster.toc `## Interface: 120107, 16001` (retail+forever shape); Retail 120107 = the owner's confirmed Live number (`interface=120107`); Forever 16001 = clients.md:18; badges 12.1.7 / 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present and expected, both stamped v2.142.0 |
| releasing-§2.B7 | Dual-client load clean | pass | docs/smoke-tests.md:150 INSTALL-12, Result at :156 `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`; both on/after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since tag | pass | `smoke.blocking` empty: 22 checks new since 2.1.0-release, all cleared |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/AuraMaster --state open --label bug --label severity:critical` and `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` false: Database.CurrentSchemaVersion() steps max 25 at tag and HEAD (core/Database.lua:611) |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a | No hot path changed (diffs read from 2.1.0-release). modules/Container.lua: FlowAnchorPoint replaces FlowSettings in Container:Apply's structure key (config-time apply, not UNIT_AURA); Style.lua/Style_Icons.lua crop runs in Style.Element from InitFrame (button init), not per aura; ContainerManager slices config-change apply passes; the Preview stepped fill is test mode, its idle warm a once-a-session out-of-combat Stepper job; core/DebugLogSetup.lua's long-frame watch is debug-gated (DebugLogTiming.lua). Vendored hot-marker files: majors not consumed or OnUpdate bodies unchanged. Since this morning's run: README, quirks stamps, the test-sim bundle, and 14532d7's CCN refactor of standDown, CM.FlushPending (the coalesced config apply), Preview.SetTestMode and warmOne (the idle warm), behavior unchanged and none of them a hot path |
| releasing-§2.B12 | Version named everywhere | owed | owed — Step 4 |
| releasing-§2.B13 | No doc drift outside README | pass | Report-only sync-docs analysis: this morning's run found 0 (comment citations, Documentation map both ways, docs half of slash parity); since then README, quirks stamps and docs/test-sim/2026-12-26/ (a store the map names); module-map line counts all match `wc -l`; the map now names docs/pre-release-checklist/ (1828e2a); 14532d7 re-pointed the file:line citations its refactor shifted, and the kit's citation suites (test_docs) pass |
| releasing-§2.B14 | CurseForge page matches repo | owed | owed — after the bump (`/dev-copilot:wow-update-curseforge-project apply`); published (TOC `## X-Curse-Project-ID: 1698345`), docs/curseforge.json tracked |
| releasing-§2.B15 | Test and sim data re-looked at | owed | owed — Step 1b |
| releasing-§2.B16 | README passes wow-readme check | pass | 278 lines; Usage: lead 0, Getting started 232, Presets 202, Test mode 95, Containers 160, Filters 227, Layout and style 141, Skins and fades 227, configuration line (README.md:179) 29, total 1313 (cap 1500); the configuration line names `/am config` (ecdd430); this morning's check otherwise 0 findings |
| releasing-§2.W1 | Older smoke debt | warn | 89 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | medium 0, low 0 bugs; 7 enhancements: #28 #26 #14 #13 #12 #9 #1 |
| releasing-§2.W3 | Screenshots older than the look | warn | Screenshots 2026-12-12; visual commits since: 44c0c7d icon art cropped 0.08, 0294086 #160 Filters keeps its tabs, 8853b0d preset picker loading state. Fix: `/dev-copilot:wow-screenshot-showcase` |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |

## Smoke checks new since 2.1.0-release (B8)

- INSTALL-12 (docs/smoke-tests.md:150, new since tag): cleared
- PLR-1 (docs/smoke-tests.md:4336, new since tag): cleared
- PLR-2 (docs/smoke-tests.md:4337, new since tag): cleared
- PLR-3 (docs/smoke-tests.md:4338, new since tag): cleared
- PLR-4 (docs/smoke-tests.md:4339, new since tag): cleared
- PLR-5 (docs/smoke-tests.md:4340, new since tag): cleared
- PLR-6 (docs/smoke-tests.md:4341, new since tag): cleared
- PLR-7 (docs/smoke-tests.md:4342, new since tag): cleared
- PLR-8 (docs/smoke-tests.md:4343, new since tag): cleared
- PLR-9 (docs/smoke-tests.md:4344, new since tag): cleared
- PLR-10 (docs/smoke-tests.md:4345, new since tag): cleared
- PLR-11 (docs/smoke-tests.md:4346, new since tag): cleared
- IRR-1 (docs/smoke-tests.md:4358, new since tag): cleared
- IRR-2 (docs/smoke-tests.md:4359, new since tag): cleared
- IRR-3 (docs/smoke-tests.md:4360, new since tag): cleared
- IRR-4 (docs/smoke-tests.md:4361, new since tag): cleared
- IRR-5 (docs/smoke-tests.md:4362, new since tag): cleared
- IRR-6 (docs/smoke-tests.md:4363, new since tag): cleared
- IRR-7 (docs/smoke-tests.md:4364, new since tag): cleared
- IRR-8 (docs/smoke-tests.md:4365, new since tag): cleared
- IRR-9 (docs/smoke-tests.md:4366, new since tag): cleared
- IRR-10 (docs/smoke-tests.md:4367, new since tag): cleared

## Older open smoke checks (W1), by theme

Each is not cleared (blank, failed or no Result line) at HEAD.

- INSTALL (2): INSTALL-2, INSTALL-11
- SLASH (1): SLASH-5a
- PANEL (1): PANEL-28
- CONT (3): CONT-28, CONT-29, CONT-30
- LAYOUT (1): LAYOUT-39
- DRAG (1): DRAG-19
- STYLE (1): STYLE-31
- TEXT (3): TEXT-6, TEXT-37, TEXT-38
- SKIN (15): SKIN-35, SKIN-36, SKIN-46, SKIN-47, SKIN-48, SKIN-49, SKIN-50, SKIN-51, SKIN-52, SKIN-53, SKIN-55, SKIN-56, SKIN-57, SKIN-58, SKIN-59
- PRESETS (45): PRESETS-1, PRESETS-2, PRESETS-3, PRESETS-4, PRESETS-5, PRESETS-6, PRESETS-9, PRESETS-10, PRESETS-11, PRESETS-12, PRESETS-13, PRESETS-14, PRESETS-15, PRESETS-17, PRESETS-18, PRESETS-19, PRESETS-20, PRESETS-21, PRESETS-22, PRESETS-24, PRESETS-26, PRESETS-27, PRESETS-28, PRESETS-29, PRESETS-31, PRESETS-32, PRESETS-33, PRESETS-34, PRESETS-36, PRESETS-37, PRESETS-38, PRESETS-39, PRESETS-40, PRESETS-41, PRESETS-42, PRESETS-43, PRESETS-45, PRESETS-46, PRESETS-47, PRESETS-48, PRESETS-49, PRESETS-50, PRESETS-51, PRESETS-53, PRESETS-54
- FOREVER (15): FOREVER-1, FOREVER-2, FOREVER-3, FOREVER-4, FOREVER-5, FOREVER-6, FOREVER-7, FOREVER-8, FOREVER-9, FOREVER-10, FOREVER-11, FOREVER-12, FOREVER-13, FOREVER-14, FOREVER-15
- GLYPH (1): GLYPH-1

## Files changed since the base 2.1.0-release (B11)

Newest perf bundle: docs/perf-analysis/20261210-115611 (2026-12-10); it predates the tag, so the base is the tag.

- core/CoreSetup.lua
- core/DebugLogSetup.lua (debug-named)
- core/LifecycleSetup.lua; in file: OnUpdate
- defaults/CastToAura_Forever.lua
- defaults/Categories.lua
- libs/LibKa0s/Callout.lua (vendored); in file: OnUpdate
- libs/LibKa0s/CalloutSettings.lua (vendored)
- libs/LibKa0s/CoreIcon.lua (vendored)
- libs/LibKa0s/DebugLog.lua (vendored) (debug-named)
- libs/LibKa0s/DebugLogDiagnostics.lua (vendored) (debug-named)
- libs/LibKa0s/DebugLogTiming.lua (vendored) (debug-named) markers in diff: OnUpdate; in file: OnUpdate
- libs/LibKa0s/Export.lua (vendored)
- libs/LibKa0s/ExportChat.lua (vendored)
- libs/LibKa0s/ExportWindow.lua (vendored)
- libs/LibKa0s/Feed.lua (vendored); in file: OnUpdate
- libs/LibKa0s/FeedInput.lua (vendored)
- libs/LibKa0s/FeedModel.lua (vendored)
- libs/LibKa0s/FeedPreview.lua (vendored)
- libs/LibKa0s/FeedRow.lua (vendored)
- libs/LibKa0s/ForeverDB.lua (vendored)
- libs/LibKa0s/GatherNodes.lua (vendored)
- libs/LibKa0s/IconBrowser.lua (vendored)
- libs/LibKa0s/IconBrowserSources.lua (vendored)
- libs/LibKa0s/IconBrowserWindow.lua (vendored)
- libs/LibKa0s/Options.lua (vendored)
- libs/LibKa0s/OptionsFlow.lua (vendored)
- libs/LibKa0s/OptionsIconChooser.lua (vendored)
- libs/LibKa0s/OptionsIdList.lua (vendored)
- libs/LibKa0s/OptionsIdSuggest.lua (vendored)
- libs/LibKa0s/OptionsMedia.lua (vendored)
- libs/LibKa0s/OptionsNav.lua (vendored)
- libs/LibKa0s/OptionsScroll.lua (vendored)
- libs/LibKa0s/OptionsSkinPicker.lua (vendored); in file: OnUpdate
- libs/LibKa0s/OptionsSkinPickerQueue.lua (vendored)
- libs/LibKa0s/OptionsTabbed.lua (vendored)
- libs/LibKa0s/Recipes.lua (vendored)
- libs/LibKa0s/RecipesForever.lua (vendored)
- libs/LibKa0s/Skin.lua (vendored); in file: OnUpdate
- libs/LibKa0s/SkinEUI.lua (vendored)
- libs/LibKa0s/SkinPaintControls.lua (vendored)
- libs/LibKa0s/SkinPaintExtras.lua (vendored)
- libs/LibKa0s/SkinPaintTitle.lua (vendored)
- libs/LibKa0s/Stepper.lua (vendored)
- libs/LibKa0s/Toast.lua (vendored)
- libs/LibKa0s/TooltipBlock.lua (vendored); in file: tooltip fill
- libs/LibKa0s/TooltipBlockRoles.lua (vendored)
- libs/LibKa0s/VerdictGear.lua (vendored)
- libs/LibKa0s/VerdictScore.lua (vendored)
- libs/LibKa0s/WaypointArrow.lua (vendored); in file: OnUpdate
- libs/LibKa0s/WaypointArrowProvider.lua (vendored)
- libs/LibKa0s/WaypointArrowSettings.lua (vendored)
- libs/LibKa0s/Widgets.lua (vendored)
- libs/LibKa0s/WidgetsAutocomplete.lua (vendored); in file: OnUpdate
- libs/LibKa0s/WidgetsHeader.lua (vendored)
- libs/LibKa0s/WidgetsLoading.lua (vendored)
- libs/LibKa0s/WidgetsReorder.lua (vendored); in file: OnUpdate
- libs/LibKa0s/WidgetsReorderPool.lua (vendored)
- libs/LibKa0s/WidgetsSearchBox.lua (vendored)
- libs/LibKa0s/WidgetsVirtualBand.lua (vendored)
- libs/LibKa0s/WidgetsVirtualList.lua (vendored)
- locales/enUS.lua
- modules/Anchors.lua
- modules/Container.lua; in file: OnUpdate, UNIT_AURA
- modules/ContainerManager.lua
- modules/Diagnostics.lua (debug-named)
- modules/FilterCompiler.lua
- modules/Presets.lua
- modules/Preview.lua
- modules/Style.lua
- modules/Style_Icons.lua
- settings/Bars.lua
- settings/Filters.lua
- settings/GeneralSpells.lua
- settings/Icons.lua
- settings/OptionsSetup.lua
- settings/PresetPicker.lua
- settings/Text.lua

