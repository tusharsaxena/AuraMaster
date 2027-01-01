# 03 — Evidence: Ka0s Aura Master (2026-12-31, third run)

All commands ran from the repo root at `450e078` on a clean tree. A census starts from `git ls-files`, and
its scope is stated.

## Cited lines, read again while this was written

| Citation | Text |
|---|---|
| `core/LifecycleSetup.lua:101` | `if NS.Presets then NS.Presets.OnCombatEnd() end` |
| `core/LifecycleSetup.lua:124` | `local function standDown()` |
| `core/LifecycleSetup.lua:144` | `local restored = not NS.Presets or NS.Presets.StandDown()` |
| `core/LifecycleSetup.lua:146` | `callIf(NS.Preview, "CancelFill")` |
| `core/LifecycleSetup.lua:148` | `if not (restored and hidden) then holdPending() end` |
| `core/LifecycleSetup.lua:220` | `NS.lifecycle = Lifecycle:New({` |
| `modules/Presets.lua:386` | `if Presets.IsPreviewing() then Presets.EndPreview(false) end` |
| `modules/Presets.lua:393` | `function Presets.StandDown()` |
| `modules/Presets.lua:394` | `local owed = Presets.IsPreviewing() and not Presets.EndPreview(false)` |
| `modules/Presets.lua:396` | `stopTestMode("stood down")` |
| `modules/EmptyWatch.lua:330` | `f = CreateFrame("Frame")` |
| `modules/TimedSpells.lua:135` | `f = CreateFrame("Frame")` |
| `modules/ContainerManager.lua:871` | `local SNAPSHOT_FIELDS = { "containers", "containerOrder", "nextContainerId" }` |
| `settings/Containers.lua:60` | `path = "container.name", page = PAGE, group = GROUP, subgroup = S_SHOWS, type = "string", dialogControl = "EditBox",` |
| `settings/Layout.lua:455` | `type = "string", dialogControl = "EditBox", maxLetters = 120, label = L["Frame name"],` |
| `settings/Text.lua:141` | `dialogControl = "EditBox", maxLetters = C.TEXT_TEMPLATE_MAX, wide = true, label = L["Custom template"],` |
| `settings/Text.lua:311` | `local box = NS.AceGUI:Create("EditBox")` |
| `settings/GeneralUserCategories.lua:210` | `local box = NS.AceGUI:Create("EditBox")` |
| `settings/GeneralUserCategories.lua:385` | `local box = NS.AceGUI:Create("EditBox")` |
| `settings/OptionsSetup.lua:410` | `NS.Helpers = lib:New(descriptor)` |
| `settings/OptionsSetup.lua:461` | `C_Timer.After(0, function()` |
| `settings/OptionsSetup.lua:471` | `ev:RegisterMessage(NS.MSG.CONTAINERS_CHANGED, function() NS.RequestPanelRefresh() end)` |
| `settings/PresetPicker.lua:647` | `f.owner:SetText("Ka0s Aura Master")` |
| `settings/Slash.lua:615` | `cli = SlashLib:New({` |
| `core/CoreSetup.lua:261` | `return lib.MakeCloseButton(parent, onClick, addonName)` |
| `core/DebugLogSetup.lua:185` | `NS.DebugLog = lib:New({` |
| `core/DebugLogSetup.lua:260` | `if NS.DebugLog.WatchLongFrames then NS.DebugLog:WatchLongFrames(true) end` |
| `core/PerfSetup.lua:30` | `NS.Perf = lib:New({` |
| `core/LauncherSetup.lua:87` | `NS.Launcher = Launcher:New({` |
| `core/SkinSetup.lua:643` | `Skin:RegisterOwner(addonName, {` |
| `tests/perf_budgets.lua:89` | `pickerHide                 = { bytes = 300, api = 0, widgets = 0, frames = 0, engines = 0, dressed = 0 },` |
| `tests/perf_budgets.lua:173` | `for name, bytes in pairs(FOREVER_BYTES) do CEIL[name].bytes = bytes end` |
| `tests/test_disabled.lua:227` | `test("disabled: enabled, the addon registers a non-empty set", function()` |
| `tests/test_disabled.lua:236` | `test("disabled: every registration the addon owns is UNREGISTERED, not gated", function()` |
| `tests/test_disabled.lua:339` | `test("disabled: nothing is left armed, and nothing arms itself afterwards", function()` |
| `tests/test_disabled.lua:429` | `test("disabled: every frame that was shown is hidden, at the source", function()` |
| `tests/test_disabled.lua:455` | `test("disabled: firing every baseline event writes nothing, says nothing and shows nothing", function()` |
| `tests/test_disabled.lua:495` | `local reached = mocks.__fireUnconditional(r.target, r.event, r.unit or "player")` |
| `tests/test_disabled.lua:496` | `assertTrue(reached >= 1, r.kind .. ":" .. r.event .. " reached no handler past the registry")` |
| `tests/test_disabled.lua:514` | `test("disabled: every reserved verb answers, and the bare /am opens the panel", function()` |
| `tests/test_disabled.lua:574` | `test("disabled: this addon's own feature verbs refuse on one line and reach no write seam", function()` |
| `tests/test_disabled.lua:599` | `test("disabled: the launcher's left-click opens the panel and its menu grays every feature toggle", function()` |
| `tests/test_disabled.lua:759` | `-- red under: standDown without Presets.StandDown` |
| `tests/test_disabled.lua:769` | `test("disabled: test mode ends with the stand-down, under either hold (AM-57)", function()` |
| `tests/test_disabled.lua:776` | `test("disabled: a Presets tab preview ends with the stand-down, the containers put back (AM-57)", function()` |
| `tests/test_disabled.lua:787` | `test("disabled: a restore combat holds runs when the fight ends, enabled again or not (AM-57)", function()` |
| `tests/test_disabled.lua:816` | `test("disabled: re-enabling restores the registration set, from the settings as they are NOW", function()` |
| `tests/test_disabled.lua:842` | `test("disabled: releasing one hold does not stand up an addon the other still holds down", function()` |
| `docs/automated-tests/RESULTS.md:227` | `\| 1000–1500 (on notice) \| 'modules/ContainerManager.lua' \| 1119 \| **Tracked: AM-42** (owner: tusharsaxena; ruled 2026...` |
| `docs/ARCHITECTURE.md:333` | `\| 'options-ui-§17' \| The "One resolver" clause: a unit-scoped container caches another unit's class. Each apply snaps...` |
| `docs/ARCHITECTURE.md:334` | `\| 'frame-layering-§3' \| Two levels are counted from a sibling, not the parent. The mouse blocker sits 'LAYERS.LEVEL.B...` |
| `docs/ARCHITECTURE.md:335` | `\| 'skinning-§9' (*Every option default follows the skin*) \| Container color defaults sit off the skin: 'text.glowColo...` |
| `docs/ARCHITECTURE.md:336` | `\| standalone-windows, *Fading in and out*; preview-mode's fade bullet \| Test mode's placeholders fade in but hide AT ...` |
| `docs/ARCHITECTURE.md:337` | `\| 'documentation-§6' (*Citing the repo's own code*, SHOULD, v2.102.x) \| The live docs cite this repo's own code as 'p...` |
| `CLAUDE.md:36` | `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.152.0 (MIT).` |
| `CLAUDE.md:37` | `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, ph:question,...` |
| `CLAUDE.md:38` | `LibKa0s forever: no.` |
| `libs/LibKa0s/Stepper.lua:247` | `timer = T.NewTimer(0, tick)` |
| `libs/LibKa0s/DebugLogTiming.lua:205` | `watch.frame = CreateFrame("Frame")` |
| `libs/LibKa0s/WidgetsDragHandle.lua:307` | `local host = CreateFrame("Frame", nil, UIParent)` |
| `libs/LibKa0s/OptionsScroll.lua:661` | `local f = CreateFrame("Frame", nil, UIParent)` |

## E-1 — What moved

- **The standard:** `git -C ../WowAddonStandards diff --stat 2a41941 HEAD`: 13 files, 122 insertions, 17 deletions. In the rule
  text: anti-pattern #151, `options-ui-§36`, the save-box part of standalone-windows, the file count in `library-stack`, and one
  line of `open-evolutions`.
- **The addon:** `git log 2f89254..HEAD` prints ten commits. `git diff --stat` over the shipped Lua: `core/LifecycleSetup.lua`,
  `modules/Presets.lua`, `modules/Preview.lua` (a comment), `settings/Layout.lua`, `settings/Text.lua`.

## E-2 — Sixteen starting states, then a stand-down

A scratch script outside the repo ran `tests/run.lua` up to its `Kit.run` call and used the baseline of
`tests/test_disabled.lua`. For each state, and for each hold, it built a fresh environment, set the state up, then wrote
`NS.SetByPath("enabled", false)` or took the `perf` hold. *Left* is `mocks.__registrations()` after that. Both holds gave the
same table.

| State | Registered before | Left | Timers armed | Test mode, preview after | Containers as before |
|---|---|---|---|---|---|
| Plain | 24 | 1 | 0 | off, none | yes |
| Unlocked | 32 | 1 | 0 | off, none | yes |
| Test mode | 24 | 1 | 0 | off, none | yes |
| Test mode, full set | 24 | 1 | 0 | off, none | yes |
| Unlocked, then test mode, before a frame has passed | 24 | 1 | 0 | off, none | yes |
| Skin picker open (`/am skin`) | 24 | 1 | 0 | off, none | yes |
| Preset picker open | 26 | 1 | 0 | off, none | yes |
| Preset picker, picks clicked fast | 26 | 1 | 0 | off, none | yes |
| Frame pick running | 24 | 1 | 0 | off, none | yes |
| Presets tab preview | 24 | 1 | 1 | off, none | yes |
| Presets tab preview, before it is applied | 24 | 1 | 1 | off, none | yes |
| Settings page asked for | 24 | 1 | 0 | off, none | yes |
| A container shown only in combat | 24 | 1 | 0 | off, none | yes |
| A container on the timed filter | 29 | 1 | 0 | off, none | yes |
| An apply pending | 24 | 1 | 0 | off, none | yes |
| Debug logging on | 24 | 1 | 1 | off, none | yes |

- **The one left** is `message:Ka0s_AuraMaster_ContainersChanged` (`settings/OptionsSetup.lua:471`), the settings page's refresh.
- **The timers** are the settings page's next-frame redraw (`settings/OptionsSetup.lua:461`) after a tab preview, and the library
  stepper's (`libs/LibKa0s/Stepper.lua:247`) with debug logging on.
- **`OnUpdate`** on a shown frame: none, except the library's long-frame watch while debug logging is on.
- **Frames still shown, by who made them:** the library's text measurer (`WidgetsDragHandle.lua:307`), font preload
  (`OptionsScroll.lua:661`) and long-frame watch (`DebugLogTiming.lua:205`), and two kinds of bare event frame with nothing
  registered (`modules/EmptyWatch.lua:330`, `modules/TimedSpells.lua:135`), kept for the next enable as the rule asks. None draws
  anything.
- **Events:** `PLAYER_REGEN_DISABLED`, `PLAYER_REGEN_ENABLED`, `PLAYER_TARGET_CHANGED`, `GROUP_ROSTER_UPDATE`,
  `ZONE_CHANGED_NEW_AREA` and `PLAYER_ENTERING_WORLD`, sent after each stand-down: no stored value changed, no chat line. With nothing
  registered these reach no handler, so this shows the client's view only; `tests/test_disabled.lua:495-496` sends every
  baseline event past the registry and asserts that each reached a handler.

**Disabled during a fight**, then the fight ends:

| Up when the fight began | Left during it | Left after it | Containers as before |
|---|---|---|---|
| Nothing; the preset picker held; the skin picker held; a Presets tab preview | `PLAYER_REGEN_ENABLED` and the settings refresh, in each | the settings refresh, in each | yes, in each |

**Slash, disabled, through the real dispatcher.** Every row of `NS.COMMANDS` but `enable` and `resetall`. Normal answer: the bare
`/am`, `help`, `config`, `disable`, `list`, `get`, `set`, `reset`, `profile`, `containers`, `select`, `debug`, `diagnostics`,
`debug diagnostics`, `perf`, `version`. The one refusal line: `skin`, `new`, `delete`, `preset`, `lock`, `unlock`, `test`,
`pick`, `resetposition`, `forgettimed`, `redraw`. The stored data was the same after all of them, and `enable` then turned the addon
on. The suite drives `resetall`.

## E-3 — The conformance suite, step by step

`tests/test_disabled.lua`: 1 at `:227`; 2 and 3 at `:236`; 4 at `:339`; 5 at `:429`; 6 at `:455` with the reach check at
`:495-496`; 7 at `:514` and `:574`; 8 at `:599`; 9 at `:816`; 10 at `:842`. The addon ships no key binding, so that half of
step 8 has nothing to test.

## E-4 — Text boxes

- `grep -nE '"EditBox"|InputBoxTemplate|OnEditFocusLost|OnEnterPressed|SaveBox|SaveDraft|SearchBox'` over the 72 loaded files: nine
  lines. Six are the boxes cited above, two their `OnEnterPressed`, and one is a list of names in the skin's fallback
  (`core/SkinSetup.lua`).
- All six are in `settings/` page files. No hit for `InputBoxTemplate`, `OnEditFocusLost`, `SaveBox` or `SaveDraft`.

## E-5 — Frame budgets

`ka0s-bounded lua tests/perf.lua`, once on each kit profile: `budget: 76 checks, 0 over (factor 2)`, exit 0, both times.

## E-6 — File lengths (AM-59)

`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l`, 1000 lines or more: 13 files.

| File | Lines | Trigger in its row |
|---|---|---|
| `modules/Anchors.lua` | 1414 | 1425 |
| `tests/test_presets_data.lua` | 1404 | 1450 |
| `core/Database_Migrations.lua` | 1298 | 1400, or the next migration step |
| `tests/test_presetpicker.lua` | 1222 | 1300 |
| **`modules/ContainerManager.lua`** | **1215** | **1200** |
| `modules/Anchors_Snap.lua` | 1165 | 1250 |
| `tests/test_slash_verbs.lua` | 1151 | 1250 |
| `modules/Container.lua` | 1122 | 1150 |
| `settings/Filters.lua` | 1092 | 1150 |
| `settings/GeneralSpells.lua` | 1030 | not tracked |
| `modules/FilterCompiler.lua` | 1024 | not tracked |
| `tests/test_pages_layout.lua` | 1009 | 1100 |
| `defaults/Presets.lua` | 1009 | 1100, or the next preset |

`tests/test_disabled.lua` is next, at 998.

## E-7 — Gates

| Command | Output |
|---|---|
| `ka0s-bounded lua tests/run.lua --jobs 4` | 2788 passed, 0 failed, 1 skipped, 2789 total, exit 0 |
| the same with `KA0S_KIT_CLIENT=forever` | 2787 passed, 0 failed, 2 skipped, 2789 total, exit 0 |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 256 files, exit 0; `tests/` in scope, no top-level `ignore` |
| `python3 -m pytest -q tools/spell-research` | 458 passed, 6 subtests passed, exit 0 |
| `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | 0 warnings, 71693 NLOC / 7624 functions, average CCN 2.4, max 15, exit 0 |

The complexity record (`20261226-134232`, commit `318d26b`) read 7471 functions, max 15. The drift is 153 functions, with nothing
newly over a threshold and no file newly in the band. `blindFiles` and `crashedFiles` are 0 there.

## E-8 — Vendoring

- `git -C ../LibKa0s archive v1.152.0 LibKa0s testkit` (`dab58d1d`), extracted to scratch, then `diff -r`.
- Ship folder: no `differ` line and nothing only in the addon. Only in the tag: undeclared icons, `media/sounds/callout`, and ten
  Forever files.
- Test kit: empty diff.
- `ls-remote --tags origin 'v1.152.0*'` lists the tag, at the same commit. It is the newest on the remote.
- Re-vendor bundles, by AUDIT.md's script: 96 tags vendored, 0 unrecorded.

## E-9 — Sweeps over the loaded Lua

Scope: `git ls-files '*.lua'` without `libs/`, `tests/` and `tools/`, 72 files. A `diff` against the TOC's list is empty.

- Line endings, over the whole tracked set with no exclusion: 0 of 1673 files disagree with the pin.
- `SetFrameStrata("`, `SetAtlas`, `LSM30_`, `EllesmereUIDB`, `stockDefault`, `onPreview`, `GetBuildInfo`, `SendChatMessage`,
  `ForeverDB`, `hooksecurefunc`, `DevTools_Dump`, `UIFrameFade`: no hit. `WOW_PROJECT_`: one comment.
- `MakeCloseButton(`: the one wrapper (`core/CoreSetup.lua:261`) and two calls to it.
- `RegisterCallback`: AceDB's five profile and database callbacks, which are setup.
- `C_Timer`: `NewTimer` throughout, and the one `After` above.
- Bus messages: no literal at a call site.
- `git ls-files media`: `logos/` and `screenshots/` only.

## E-10 — Record and register

- `gh issue list --state all --limit 200 --json …`: 32 issues, each with a `state:` label; `state:will-not-do` on #5, #8 and #20.
- `2.2.0-release` resolves to `dee3e52` locally and on the remote.
- The vendored blocks in `docs/midnight-quirks.md` and `docs/forever-quirks.md` lack no line of their published catalogs.
- An `awk` over the hub: 341 lines, Documentation map 57, Overview 43, Module Map 43, the rest 27 or fewer.

## Not run

- Anything in the game client. Smoke rows and probes are the owner's. AM-57's fix was measured on the kit's mocks and read in the
  code; STATE-7 and STATE-8 are its in-game checks.
