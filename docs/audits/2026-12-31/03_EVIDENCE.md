# 03 — Evidence: Ka0s Aura Master (2026-12-31)

All commands ran from the repo root at `b8f736b` on a clean tree. A census starts from `git ls-files`, and
its scope is stated.

## Cited lines, read again while this was written

| Citation | Text |
|---|---|
| `core/AuraMaster.lua:188` | `if event == "PLAYER_REGEN_DISABLED" and NS.State.testMode then NS.Preview.SetTestMode(false, "combat started") end` |
| `core/AuraMaster.lua:263` | `if NS.Helpers and NS.Helpers.DropSaveDrafts then NS.Helpers.DropSaveDrafts() end` |
| `core/LifecycleSetup.lua:122` | `local function standDown()` |
| `core/LifecycleSetup.lua:139` | `callIf(NS, "HidePresetPicker")` |
| `core/LifecycleSetup.lua:141` | `callIf(NS.Preview, "CancelFill")` |
| `core/LifecycleSetup.lua:146` | `end` |
| `core/LifecycleSetup.lua:216` | `NS.lifecycle = Lifecycle:New({` |
| `modules/Presets.lua:261` | `onScreen = { name = name, look = look, profile = NS.db.profile }` |
| `modules/Presets.lua:262` | `NS.Preview.SetTestMode(true, "preset preview")` |
| `modules/Presets.lua:276` | `return nil, L["cannot end a preset preview during combat — your containers would not be rebuilt until combat ends"], true` |
| `modules/Presets.lua:337` | `function Presets.OnCombatStart()` |
| `modules/Presets.lua:346` | `stopTestMode("combat started")` |
| `modules/Container.lua:752` | `if NS.IsStoodDown() or self.parked then return false, false end` |
| `settings/GeneralPresets.lua:74` | `local ok, msg, gray = P.BeginPreview(state.sel, state.look)` |
| `settings/GeneralPresets.lua:87` | `local ok, msg, gray = NS.Presets.EndPreview(false)` |
| `settings/GeneralPresets.lua:172` | `local line = L["Previewing %s (%s) on your screen in test mode. Move this panel aside to look. Nothing is saved until Apply; leavi` |
| `settings/GeneralPresets.lua:209` | `function NS.PresetsTabLeft()` |
| `settings/General.lua:159` | `if v and NS.IsDisabled() then` |
| `settings/General.lua:163` | `if NS.Slash and NS.Slash.DisabledLine then NS.Print(NS.Slash.DisabledLine()) end` |
| `settings/Layout.lua:613` | `if NS.FramePicker.PickFor(reopen, reopen) then` |
| `modules/FramePicker.lua:93` | `--- overlay's OnUpdate goes with it, because a stood-down addon runs none; a canceled pick prints` |
| `settings/PresetPicker.lua:710` | `local ev = NS.NewBusTarget and NS.NewBusTarget()` |
| `settings/PresetPicker.lua:713` | `ev:RegisterMessage(NS.MSG.CONFIG_CHANGED, function(_, payload)` |
| `settings/PresetPicker.lua:716` | `ev:RegisterMessage(NS.MSG.VISIBILITY_CHANGED, repaint)` |
| `settings/PresetPicker.lua:873` | `function NS.HidePresetPicker(replaced)` |
| `settings/OptionsSetup.lua:196` | `applyDefault = function(row)` |
| `settings/OptionsSetup.lua:488` | `C_Timer.After(0, NS.FlushPanelRefresh)` |
| `settings/Slash.lua:597` | `cli = SlashLib:New({` |
| `core/DebugLogSetup.lua:176` | `NS.DebugLog = lib:New({` |
| `core/PerfSetup.lua:30` | `NS.Perf = lib:New({` |
| `core/LauncherSetup.lua:87` | `NS.Launcher = Launcher:New({` |
| `core/SkinSetup.lua:641` | `Skin:RegisterOwner(addonName, {` |
| `tests/test_disabled.lua:220` | `local function disable(NS) NS.SetByPath("enabled", false) end` |
| `tests/test_disabled.lua:455` | `local reached = mocks.__fireUnconditional(r.target, r.event, r.unit or "player")` |
| `tests/test_disabled.lua:456` | `assertTrue(reached >= 1, r.kind .. ":" .. r.event .. " reached no handler past the registry")` |
| `docs/ARCHITECTURE.md:190` | `## Event Subscriptions` |
| `docs/ARCHITECTURE.md:277` | `## The disabled state` |
| `docs/ARCHITECTURE.md:406` | `\| 'options-ui-§17' \| The "One resolver" clause: a unit-scoped container caches another unit's class. Each apply snapshots it ('Co` |
| `docs/ARCHITECTURE.md:407` | `\| 'frame-layering-§3' \| Two levels are counted from a sibling, not the parent. The mouse blocker sits 'LAYERS.LEVEL.BLOCKER' unde` |
| `docs/ARCHITECTURE.md:408` | `\| 'skinning-§9' (*Every option default follows the skin*) \| Container color defaults sit off the skin: 'text.glowColorFromSkin' (` |
| `docs/ARCHITECTURE.md:409` | `\| standalone-windows, *Fading in and out*; preview-mode's fade bullet \| Test mode's placeholders fade in but hide AT ONCE when the` |
| `docs/ARCHITECTURE.md:410` | `\| 'documentation-§6' (*Citing the repo's own code*, SHOULD, v2.102.x) \| The live docs cite this repo's own code as 'path:N[-M]' (` |
| `docs/automated-tests/RESULTS.md:202` | `Current as of ['20261226-134232'](20261226-134232/) — **this run's measurement, not its diff.** Max CCN **15** across 7471` |
| `docs/automated-tests/RESULTS.md:222` | `\| 1000–1500 (on notice) \| 'core/Database_Migrations.lua' \| 1298 \| Accepted — in the band since the skin steps through v15 (935` |
| `docs/automated-tests/RESULTS.md:225` | `\| 1000–1500 (on notice) \| 'modules/Anchors_Snap.lua' \| 1164 \| Accepted — newly in the band at the 1.1.0 release run (a new fil` |
| `docs/automated-tests/RESULTS.md:231` | `\| 1000–1500 (on notice) \| 'settings/Schema.lua' \| 1025 \| Re-ruled 2026-12-08 (AMS-14): split planned, not accepted. Accepted at ` |
| `docs/settings-panel.md:168` | `### General (32 rows, 'settings/General.lua', 'settings/GeneralSpells.lua', 'settings/GeneralUserCategories.lua', 'settings/Genera` |
| `docs/schema.md:273` | `'NS.Schema' holds **324** rows (as measured on 2026-12-28) across seven pages: General 32 (its Window tab's three 'general.*' fade` |
| `DEPENDENCIES.md:116` | `git -C ../LibKa0s rev-parse --short "$(sed -n 's/^Bundles.*) \(v[0-9.]*\) (MIT).*/\1/p' CLAUDE.md)"` |
| `CLAUDE.md:36` | `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.151.1 (MIT).` |
| `CLAUDE.md:37` | `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, ph:question, reset, setti` |
| `CLAUDE.md:38` | `LibKa0s forever: no.` |

## E-1 — What moved since `30e77ca`

`git log 30e77ca..HEAD` prints 17 commits. Eleven carry a `Wow-Chain:` trailer;
the save-box commits (`1f50da7`, `c20968d`, `a240d3f`, `dcdead8`, `fa150e7`) and the docs step
(`89da45a`) carry none. That is why `prerelease.py holds` sent this run. `git diff --stat` over everything but
`libs/` and `docs/`: 24 files, 877 insertions, 185 deletions. In `libs/LibKa0s`: 5 files.

## E-2 — Nine starting states, then a disable

A scratch script outside the repo ran `tests/run.lua` up to its `Kit.run` call. For each state it built a fresh
environment, delivered the login events the library's own frames wait for, set the state up and wrote
`NS.SetByPath("enabled", false)`. *Left* is `mocks.__registrations()` after that.

| State | Registered before | Left | Timers armed |
|---|---|---|---|
| Plain | 24 | 1 | 0 |
| Unlocked | 32 | 1 | 0 |
| Test mode, full | 24 | 1 | 0 |
| Skin picker open | 24 | 1 | 0 |
| **Preset picker open** | 26 | **3** | 0 |
| Frame pick running | 24 | 1 | 0 |
| Presets tab preview | 24 | 1 | 0 |
| Settings panel open | 24 | 1 | 0 |
| A container hiding timeless auras | 24 | 1 | 0 |

The one left everywhere is `message:Ka0s_AuraMaster_ContainersChanged`, the settings panel's refresh. The two
extra ones are `message:Ka0s_AuraMaster_ConfigChanged` and `message:Ka0s_AuraMaster_VisibilityChanged` (AM-52).

Every event of the *before* set was then sent straight to its handler, past the registry. In eight states:
nothing written, nothing printed. In the Presets tab state the combat handler restored the player's containers
and said so. In the client no event reaches a handler that is unregistered, which is the cause of AM-57.

## E-3 — Test mode and a tab preview across a disable (AM-57)

The same script, driven through `/am test`, `/am disable` and `/am enable`. *Anchors* counts shown container
anchors.

| Moment | Test mode on | Anchors | Real aura engines on |
|---|---|---|---|
| `/am test` | yes | 4 | 0 |
| `/am disable` | **yes** | 0 | 0 |
| Combat starts: 0 handlers reached | **yes** | 0 | 0 |
| `/am enable` in combat | **yes** | 0 | 0 |
| Combat ends | **yes** | 4, sample auras | 0 |

- Control, with the addon left on: combat start turns test mode off, and 4 engines are on.
- With the `perf` hold in place of the switch, test mode is likewise still on when the hold is released in combat.

A preview of *Simple* in bars, with four containers of the player's own:

| Moment | Stored containers | Previewing |
|---|---|---|
| Before | Player buffs, Player debuffs, Target debuffs (mine), Player cooldowns | no |
| `BeginPreview("simple", "bars")` | [01] Player buffs (all), [02] Weapon enchants, [03] Player debuffs (all) | yes |
| `/am disable`, combat starts, the tab is left | the preset's three; `EndPreview(false)` refuses | yes |
| Combat ends | the preset's three | yes |
| `/am enable` | the preset's three | yes |
| Container 1 renamed *Edited*; the next combat starts | the player's four; the rename is gone | no |

`grep -nE 'ShowPresetPicker|BeginPreview|FramePicker.PickFor' tests/test_disabled.lua` prints nothing.
`Presets.RestoreStaleSnapshots` restores a snapshot at login, so nothing is lost for good.

## E-4 — Controls that start while disabled (AM-53)

The same harness, addon disabled first, `NS.IsStoodDown()` true:

- `NS.FramePicker.PickFor()` returned true and `IsActive()` was true.
- `NS.Presets.BeginPreview("simple", "bars")` returned true. Afterwards `NS.State.testMode` and `IsPreviewing()`
  were true, and 0 chat lines were printed.

`grep -rn 'IsDisabled()' core modules settings` finds no check in `settings/Layout.lua` or
`settings/GeneralPresets.lua`.

## E-5 — The watch list (AM-42) and the hub (AM-25)

- `docs/automated-tests/RESULTS.md` has 14 band rows, `:222-235`. Thirteen open with *Accepted*; eleven of those say
  *a fix or a tracked deviation ID is now owed*. `modules/FilterCompiler.lua` (`:228`) and
  `settings/GeneralSpells.lua` (`:230`) are at their first release run.
- `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l`: 14 files at 1000 lines or more, the
  same 14, the largest 1404.
- An `awk` over the hub, lines from each `## ` heading to the next: Overview 43, Module Map 43,
  **Event Subscriptions 87**, Documentation map 57, Known Limitations 27, the rest 26 or fewer. 414 in all.

## E-6 — Stale facts, closed (AM-54)

- The command at `DEPENDENCIES.md:116`, run in `sh`, prints `0dbaf844`, the commit of v1.151.1.
- `NS.Schema` by page: General 32, Containers 5, Filters 57, Layout 41, Bars 89, Icons 50, Text 50, total 324. Every
  heading in `docs/settings-panel.md` agrees. `#NS.COMMANDS` is 27 and `NS.MSG` has 4.
- The cast table on Retail: 62 rewrites and 607 choices, as `modules/CastAura.lua` now says.

## E-7 — Gates

| Command | Output |
|---|---|
| `ka0s-bounded lua tests/run.lua --jobs 4` | 2772 passed, 0 failed, 1 skipped, 2773 total, exit 0 |
| the same with `KA0S_KIT_CLIENT=forever` | 2771 passed, 0 failed, 2 skipped, 2773 total, exit 0 |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 254 files, exit 0; `tests/` in scope, no top-level `ignore` |
| `python3 -m pytest -q tools/spell-research` | 458 passed, 6 subtests passed, exit 0 |
| `bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | 0 warnings, 70804 NLOC / 7581 functions, average CCN 2.4, max 15, exit 0 |
| `ka0s-bounded lua tests/perf.lua` | 76 checks, 0 over, exit 0 |

The complexity record (`20261226-134232`, commit `318d26b`) read 7471 functions, max 15. The drift is 110
functions, with nothing newly over a threshold and no file newly in the band.

## E-8 — Vendoring

- `git -C ../LibKa0s archive v1.151.1 LibKa0s testkit`, extracted to scratch, then `diff -r`.
- Ship folder: no `differ` line and nothing only in the addon. Only in the tag: undeclared icons,
  `media/sounds/callout`, and the ten Forever files that `LibKa0s forever: no.` prunes.
- Test kit: empty diff.
- `git -C ../LibKa0s tag --list 'v1.151*'` prints both tags. The chain's main session reports that neither is on the
  remote.
- Re-vendor bundles, by AUDIT.md's script: 95 tags vendored since the first bundle, 0 unrecorded.

## E-9 — Sweeps over the loaded Lua

Scope: `git ls-files '*.lua'` without `libs/`, `tests/` and `tools/`. Every one of these files is in the TOC.

- Line endings, over the whole tracked set with no exclusion: 0 files disagree with the pin.
- `SetFrameStrata("`, literal `SetFrameLevel`, `SetAtlas`, `LSM30_`, `EllesmereUIDB`, `stockDefault`, `onPreview`,
  `GetBuildInfo`, `SendChatMessage`: no hit. `WOW_PROJECT_`: one comment.
- `MakeCloseButton(`: the one wrapper (`core/CoreSetup.lua:261`) and two calls to it.
- `SetText` with a glyph or one of the words Copy, Clear, Close, Lock: no hit.
- `Create("EditBox")`: two save boxes in `settings/GeneralUserCategories.lua` and the read-only Preview in
  `settings/Text.lua`.
- `git ls-files media`: `logos/` and `screenshots/` only.

## E-10 — Record and register

- `gh issue list --state all --limit 200 --json …`: 32 issues. `state:will-not-do`: #5, #8, #20.
- `2.2.0-release` resolves to `dee3e52` locally and on the remote.
- The vendored blocks in `docs/midnight-quirks.md` (279 lines) and `docs/forever-quirks.md` (272) hold no line that is
  missing from `client-quirks.md` and `forever-quirks.md` at the audited commit. Stamp v2.153.1.
- `options-ui-§36`: no hit in the published standard. The local branch `feat/2026-12-31-save-boxes` of the
  standards repo adds it, in the commits titled *standard v2.154.0*.

## Not run

- Anything in the game client. Smoke rows and probes are the owner's. AM-57 was measured on the kit's mocks and read in
  the code; it has not been seen in the client.
