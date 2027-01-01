# 03 — Evidence: Ka0s Aura Master (2026-12-30)

All commands ran from the repo root at `30e77ca` on a clean tree. A census starts from `git ls-files`, and
its scope is stated.

## Cited lines, read again while this was written

| Citation | Text |
|---|---|
| `settings/PresetPicker.lua:710` | `local ev = NS.NewBusTarget and NS.NewBusTarget()` |
| `settings/PresetPicker.lua:713` | `ev:RegisterMessage(NS.MSG.CONFIG_CHANGED, function(_, payload)` |
| `settings/PresetPicker.lua:714` | `if type(payload) == "table" and payload.path == "locked" then repaint() end` |
| `settings/PresetPicker.lua:716` | `ev:RegisterMessage(NS.MSG.VISIBILITY_CHANGED, repaint)` |
| `settings/PresetPicker.lua:842` | `if NS.IsStoodDown and NS.IsStoodDown() then return false end` |
| `settings/PresetPicker.lua:873` | `function NS.HidePresetPicker(replaced)` |
| `core/LifecycleSetup.lua:139` | `callIf(NS, "HidePresetPicker")` |
| `settings/Layout.lua:613` | `if NS.FramePicker.PickFor(reopen, reopen) then` |
| `modules/FramePicker.lua:41` | `function FP.Start(pick, cancel)` |
| `modules/FramePicker.lua:93` | `--- overlay's OnUpdate goes with it, because a stood-down addon runs none; a canceled pick prints` |
| `settings/GeneralPresets.lua:74` | `local ok, msg, gray = P.BeginPreview(state.sel, state.look)` |
| `settings/GeneralPresets.lua:172` | `local line = L["Previewing %s (%s) on your screen in test mode. Move this panel aside to look. Nothing is saved until Apply; leaving this tab or closi…` |
| `modules/Presets.lua:262` | `NS.Preview.SetTestMode(true, "preset preview")` |
| `settings/General.lua:159` | `if v and NS.IsDisabled() then` |
| `settings/General.lua:163` | `if NS.Slash and NS.Slash.DisabledLine then NS.Print(NS.Slash.DisabledLine()) end` |
| `settings/General.lua:198` | `local WINDOW_ROWS = H.FadeRows({` |
| `settings/OptionsSetup.lua:410` | `NS.Helpers = lib:New(descriptor)` |
| `settings/OptionsSetup.lua:461` | `C_Timer.After(0, function()` |
| `settings/OptionsSetup.lua:470` | `local ev = NS.NewBusTarget()` |
| `settings/OptionsSetup.lua:471` | `ev:RegisterMessage(NS.MSG.CONTAINERS_CHANGED, function() NS.RequestPanelRefresh() end)` |
| `settings/Slash.lua:45` | `-- shows, whatever skin.pickerSeen says. A feature verb, refused while disabled (not in liveVerbs).` |
| `settings/Slash.lua:411` | `local started, c = NS.FramePicker.PickFor(function(picked, name)` |
| `settings/Slash.lua:597` | `cli = SlashLib:New({` |
| `core/SkinSetup.lua:489` | `offerTimer = _G.C_Timer.NewTimer(delay, function()` |
| `core/SkinSetup.lua:641` | `Skin:RegisterOwner(addonName, {` |
| `core/LauncherSetup.lua:87` | `NS.Launcher = Launcher:New({` |
| `core/CoreSetup.lua:46` | `KW.RegisterFade(addonName, function()` |
| `core/CoreSetup.lua:261` | `return lib.MakeCloseButton(parent, onClick, addonName)` |
| `core/DebugLogSetup.lua:176` | `NS.DebugLog = lib:New({` |
| `core/PerfSetup.lua:30` | `NS.Perf = lib:New({` |
| `core/LifecycleSetup.lua:216` | `NS.lifecycle = Lifecycle:New({` |
| `modules/Container.lua:752` | `if NS.IsStoodDown() or self.parked then return false, false end` |
| `tests/test_disabled.lua:220` | `local function disable(NS) NS.SetByPath("enabled", false) end` |
| `tests/test_disabled.lua:455` | `local reached = mocks.__fireUnconditional(r.target, r.event, r.unit or "player")` |
| `tests/test_disabled.lua:456` | `assertTrue(reached >= 1, r.kind .. ":" .. r.event .. " reached no handler past the registry")` |
| `docs/settings-panel.md:4` | `below are derived from the live schema ('NS.Schema', 324 rows as measured on 2026-12-28, as is every per-page row count below, on a profile with no ca…` |
| `docs/settings-panel.md:152` | `### General (31 rows, 'settings/General.lua', 'settings/GeneralSpells.lua', 'settings/GeneralUserCategories.lua', 'settings/GeneralDispel.lua')` |
| `docs/schema.md:273` | `'NS.Schema' holds **324** rows (as measured on 2026-12-28) across seven pages: General 32 (its Window tab's three 'general.*' fade rows and 'general.t…` |
| `DEPENDENCIES.md:115` | `git -C ../LibKa0s rev-parse --short v1.145.0   # verify: prints a commit (the tag on CLAUDE.md's Bundles line)` |
| `CLAUDE.md:34` | `Green gate before every commit: 'lua tests/run.lua', 'KA0S_KIT_CLIENT=forever lua tests/run.lua' (the addon serves Retail and WoW Forever, so the suit…` |
| `CLAUDE.md:36` | `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.150.0 (MIT).` |
| `CLAUDE.md:37` | `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, ph:question, reset, settings, volume-high.` |
| `CLAUDE.md:38` | `LibKa0s forever: no.` |
| `docs/ARCHITECTURE.md:190` | `## Event Subscriptions` |
| `docs/ARCHITECTURE.md:277` | `## The disabled state` |
| `docs/ARCHITECTURE.md:406` | `\| 'options-ui-§17' \| The "One resolver" clause: a unit-scoped container caches another unit's class. Each apply snapshots it ('ContainerClass:Snapsh…` |
| `docs/ARCHITECTURE.md:407` | `\| 'frame-layering-§3' \| Two levels are counted from a sibling, not the parent. The mouse blocker sits 'LAYERS.LEVEL.BLOCKER' under the engine's curr…` |
| `docs/ARCHITECTURE.md:408` | `\| 'skinning-§9' (*Every option default follows the skin*) \| Container color defaults sit off the skin: 'text.glowColorFromSkin' (SF-AM-1, U-10); a b…` |
| `docs/ARCHITECTURE.md:409` | `\| standalone-windows, *Fading in and out*; preview-mode's fade bullet \| Test mode's placeholders fade in but hide AT ONCE when the mode ends ('Previ…` |
| `docs/ARCHITECTURE.md:410` | `\| 'documentation-§6' (*Citing the repo's own code*, SHOULD, v2.102.x) \| The live docs cite this repo's own code as 'path:N[-M]' (144 citations, as m…` |
| `docs/automated-tests/RESULTS.md:202` | `Current as of ['20261226-134232'](20261226-134232/) — **this run's measurement, not its diff.** Max CCN **15** across 7471` |
| `docs/automated-tests/RESULTS.md:222` | `\| 1000–1500 (on notice) \| 'core/Database_Migrations.lua' \| 1298 \| Accepted — in the band since the skin steps through v15 (935 → 1076), now 1213 l…` |
| `docs/automated-tests/RESULTS.md:225` | `\| 1000–1500 (on notice) \| 'modules/Anchors_Snap.lua' \| 1164 \| Accepted — newly in the band at the 1.1.0 release run (a new file: the snap core for…` |
| `docs/automated-tests/RESULTS.md:231` | `\| 1000–1500 (on notice) \| 'settings/Schema.lua' \| 1025 \| Re-ruled 2026-12-08 (AMS-14): split planned, not accepted. Accepted at three release runs…` |
| `modules/Preview.lua:83` | `function Preview.SetTestMode(on, why, full)` |

## E-1 — The picker's surviving subscriptions (AM-52, AM-55)

A scratch script outside the repo ran `tests/run.lua` up to its `Kit.run` call, built a fresh environment and
counted `mocks.__registrations()` at four points. It changed the switch through `NS.SetByPath("enabled", …)`.

| Point | Count | What is left of the addon's own |
|---|---|---|
| Enabled, picker never opened | 27 | |
| Disabled, picker never opened | 4 | `message:Ka0s_AuraMaster_ContainersChanged` (the settings panel) |
| Enabled, picker open | 29 | |
| Disabled, picker opened before | 6 | the same, plus `message:Ka0s_AuraMaster_ConfigChanged` and `message:Ka0s_AuraMaster_VisibilityChanged` |

The other three left in both disabled rows are `frame:ADDON_LOADED`, `frame:PLAYER_ENTERING_WORLD` and
`frame:PLAYER_LOGIN`. They belong to LibKa0s' Skin and Stepper frames, which drop them on the login event the
script never fired; `tests/test_disabled.lua`'s baseline settles both. Armed timers at the last point: 0.

`grep -n -i 'preset' tests/test_disabled.lua` finds only `MarkPickerSeen` and the verb list, so no case opens
the window.

## E-2 — Controls that start while disabled (AM-53)

The same harness, addon disabled first, `NS.IsStoodDown()` true:

- `NS.FramePicker.PickFor()` returned true, `IsActive()` was true and one `OnUpdate` was armed.
- `NS.Presets.BeginPreview("simple", "bars")` returned true. Afterwards `NS.State.testMode` was true,
  `IsPreviewing()` was true, 0 container anchors were shown and 0 chat lines were printed.
- `NS.Presets.EndPreview(false)` returned true and turned test mode off.

`settings/Layout.lua:613` and `settings/GeneralPresets.lua:74` call these with no disabled check before them.
`/am pick` and `/am preset` are refused in `tests/test_disabled.lua`'s feature-verb case.

## E-3 — The watch list (AM-42)

`grep -nE '^\| (1000|over)' docs/automated-tests/RESULTS.md` prints 14 rows, `:222-235`. Thirteen open with
*Accepted*. `settings/Schema.lua` (`:231`) opens with *Re-ruled 2026-12-08 (AMS-14): split planned, not accepted*.

- Eleven rows contain *a fix or a tracked deviation ID is now owed*. Ten date it to 2.1.1, and
  `modules/Anchors_Snap.lua` (`:225`) to 2.1.0.
- `modules/FilterCompiler.lua` (`:228`) and `settings/GeneralSpells.lua` (`:230`) read *this stays its first release
  run in the band*.
- The release runs, from `git log -- docs/automated-tests/RESULTS.md`: `2121729` (1.1.0), `b1af447` (2.0.0),
  `930670c` (2.1.0), `1b5dce0` (2.1.1), `866ec0d` (2.2.0). 2.2.0 re-versions the untagged 2.1.1, so the two are
  one release.

## E-4 — The hub (AM-25)

An `awk` over `docs/ARCHITECTURE.md` that counts lines from each `## ` heading to the next: Overview 43, Module Map 43,
Settings Schema 18, Message Bus 21, Slash Commands 11, **Event Subscriptions 87**, Taint Notes 14, Known
Limitations 27, Documentation map 57, Documented deviations 13. The file is 414 lines (`wc -l`).

## E-5 — Stale facts (AM-54)

Counting `NS.Schema` by page in the harness: General **32**, Containers 5, Filters 57, Layout 41, Bars 89, Icons 50,
Text 50, total 324. `#NS.COMMANDS` is 27 and `NS.MSG` has 4. The headings in `docs/settings-panel.md` agree except
General, which says 31. A `grep` over the live root docs and `docs/*.md` (no dated store) for a LibKa0s
tag that claims to be the current one: only `DEPENDENCIES.md:115` and `CLAUDE.md:36`, and they disagree.

## E-6 — Gates

| Command | Output |
|---|---|
| `lua tests/run.lua` | 2738 passed, 0 failed, 1 skipped, 2739 total, exit 0 |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2737 passed, 0 failed, 2 skipped, exit 0 |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 252 files, exit 0; `tests/` in scope, no top-level `ignore` |
| `python3 -m pytest -q tools/spell-research` | 458 passed, 6 subtests passed |
| `bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | 0 warnings, 70282 NLOC / 7479 functions, average CCN 2.4, max 15, exit 0 |

The complexity record (`20261226-134232`, commit `318d26b`) read 70190 NLOC, 7471 functions, max 15. The drift is
92 lines and 8 functions, with nothing newly over a threshold and no file newly in the band.

## E-7 — Frame budgets

`ka0s-bounded lua tests/perf.lua`, four runs, with other work on the machine (load average 10.6 to 17.5 on 16 cores):

| Run | Exit | Over |
|---|---|---|
| 1 | 1 | `testModeFill20` 10.344 ms of 10 |
| 2 | 1 | `pickAdvancedBarsWrite` 32.151 ms of 32 |
| 3 | 0 | none |
| 4 | 0 | none |

`testModeFill20` read 9.768, 8.835 and 9.739 ms in the other three. Every byte, call, frame and widget count was under
its ceiling in all four runs. Take the figure again on a quiet machine at the release run.

## E-8 — Vendoring

- `git -C ../LibKa0s archive v1.150.0 LibKa0s testkit`, extracted to scratch, then `diff -r` both ways.
- Ship folder: no `differ` line and nothing only in the addon. Only in the tag: undeclared icons,
  `media/sounds/callout`, and the Forever files (`ForeverDB*.lua`, `GatherNodes.lua`, `Recipes.lua`,
  `RecipesForever.lua`, `LibKa0sForever.xml`), which `LibKa0s forever: no.` prunes.
- Test kit: empty diff.
- Re-vendor bundles, by AUDIT.md's script: 93 tags vendored since the first bundle, 0 unrecorded.

## E-9 — Sweeps over the loaded Lua

Scope: `git ls-files '*.lua'` without `libs/`, `tests/` and `tools/`. Every one of these files is in the TOC.

- Line endings, over the whole tracked set with no exclusion: 0 files disagree with the pin.
- `SetFrameStrata("`, literal `SetFrameLevel`, `SetAtlas`, `LSM30_`, `EllesmereUIDB`, `stockDefault`, `onPreview`,
  `WOW_PROJECT_` in code: no hit.
- `C_Timer.After(`: one, `settings/OptionsSetup.lua:461`. Every other timer is a kept `C_Timer.NewTimer`.
- `SetScript("OnUpdate"`: `modules/Anchors_Snap.lua` only, set while a drag runs and cleared after it.
- Settings vocabulary (AUDIT.md check l): no hit in a label.
- Writes into `db.profile` or `db.global` by a literal path outside the seam: no hit.
- `media/`: `logos/` and `screenshots/` only.
- Over the 1500-line cap (`tests/` in, `libs/` and `tests/_kit/` out): 0.
- Files on disk against the TOC: `tools/spell-research/fixtures/*.lua` are the only tracked Lua outside
  `libs/` and `tests/` that the TOC does not load, and they are test fixtures.

## E-10 — Record and register

- `gh issue list --state all --limit 200 --json …`: 32 issues. `state:will-not-do`: #5, #8, #20.
- Local and remote release tags match, 1.0.0 to 2.2.0. `2.2.0-release` is on `dee3e52`.
- The vendored blocks in `docs/midnight-quirks.md` and `docs/forever-quirks.md` are identical to `client-quirks.md` and
  `forever-quirks.md` at the audited commit, stamp v2.153.1.

## Not run

- Anything in the game client. Smoke rows and probes are the owner's.
