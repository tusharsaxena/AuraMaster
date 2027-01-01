# 03 — Evidence: Ka0s Aura Master (2026-12-31, second run)

All commands ran from the repo root at `2f89254` on a clean tree. A census starts from `git ls-files`, and
its scope is stated.

## Cited lines, read again while this was written

| Citation | Text |
|---|---|
| `core/AuraMaster.lua:188` | `if event == "PLAYER_REGEN_DISABLED" and NS.State.testMode then NS.Preview.SetTestMode(false, "combat started") end` |
| `core/LifecycleSetup.lua:122` | `local function standDown()` |
| `core/LifecycleSetup.lua:139` | `callIf(NS, "HidePresetPicker")` |
| `core/LifecycleSetup.lua:141` | `callIf(NS.Preview, "CancelFill")` |
| `core/LifecycleSetup.lua:146` | `end` |
| `core/LifecycleSetup.lua:216` | `NS.lifecycle = Lifecycle:New({` |
| `modules/Presets.lua:287` | `NS.Preview.SetTestMode(true, "preset preview")` |
| `modules/Presets.lua:367` | `if not Presets.IsPreviewing() then return end` |
| `modules/Presets.lua:374` | `heldForCombat = true` |
| `modules/EmptyWatch.lua:330` | `f = CreateFrame("Frame")` |
| `modules/ContainerManager.lua:871` | `local SNAPSHOT_FIELDS = { "containers", "containerOrder", "nextContainerId" }` |
| `settings/PresetPicker.lua:845` | `listenToggles(f)` |
| `settings/PresetPicker.lua:896` | `if not (f and NS.FadeShown(f)) then return dropToggles() end` |
| `settings/General.lua:161` | `if v and NS.Slash.RefuseWhileDown("Preview", "test mode") then return end` |
| `settings/GeneralPresets.lua:98` | `return NS.Slash.RefuseWhileDown("Presets", "preset")` |
| `settings/Layout.lua:615` | `if NS.Slash.RefuseWhileDown("Anchor", "frame pick") then return end` |
| `settings/Layout.lua:619` | `if SettingsPanel and SettingsPanel.Close then pcall(SettingsPanel.Close, SettingsPanel, true) end` |
| `settings/OptionsSetup.lua:410` | `NS.Helpers = lib:New(descriptor)` |
| `settings/OptionsSetup.lua:461` | `C_Timer.After(0, function()` |
| `settings/Slash.lua:615` | `cli = SlashLib:New({` |
| `settings/Slash.lua:703` | `function Sl.RefuseWhileDown(tag, what)` |
| `core/CoreSetup.lua:261` | `return lib.MakeCloseButton(parent, onClick, addonName)` |
| `core/DebugLogSetup.lua:185` | `NS.DebugLog = lib:New({` |
| `core/PerfSetup.lua:30` | `NS.Perf = lib:New({` |
| `core/LauncherSetup.lua:87` | `NS.Launcher = Launcher:New({` |
| `core/SkinSetup.lua:643` | `Skin:RegisterOwner(addonName, {` |
| `tests/perf_budgets.lua:42` | `-- rounded up (a byte ceiling never below 200). A count that has to grow moves its row in the same` |
| `tests/perf_budgets.lua:43` | `-- commit, and the commit says why.` |
| `tests/perf_budgets.lua:77` | `pickerHide                 = { bytes = 200, api = 0, widgets = 0, frames = 0, engines = 0, dressed = 0 },` |
| `tests/perf_budgets.lua:102` | `filtersTabSituations       = { bytes = 379400, api = 2, widgets = 20, frames = 0, engines = 0, dressed = 0 },` |
| `tests/perf_budgets.lua:104` | `railLayout                 = { bytes = 137500, api = 9, widgets = 11, frames = 0, engines = 0, dressed = 0 },` |
| `tests/perf_budgets.lua:105` | `layoutTabPositionandgrowth = { bytes = 310700, api = 2, widgets = 30, frames = 0, engines = 0, dressed = 0 },` |
| `tests/perf_budgets.lua:108` | `layoutTabScaleandstrata    = { bytes = 105200, api = 2, widgets = 9, frames = 0, engines = 0, dressed = 0 },` |
| `tests/test_disabled.lua:283` | `test("disabled: the preset picker, once opened, leaves nothing registered (AM-52, AM-55)", function()` |
| `tests/test_disabled.lua:298` | `test("disabled: a preset picker still fading out leaves nothing registered (AM-52)", function()` |
| `tests/test_disabled.lua:495` | `local reached = mocks.__fireUnconditional(r.target, r.event, r.unit or "player")` |
| `tests/test_disabled.lua:496` | `assertTrue(reached >= 1, r.kind .. ":" .. r.event .. " reached no handler past the registry")` |
| `tests/test_disabled.lua:680` | `test("disabled: the Presets tab's picks and Apply refuse on one line and preview nothing (AM-53)", function()` |
| `tests/test_disabled.lua:726` | `test("disabled: Layout's Pick a frame... refuses on one line and starts no overlay (AM-53)", function()` |
| `docs/automated-tests/RESULTS.md:222` | `\| 1000–1500 (on notice) \| 'core/Database_Migrations.lua' \| 1298 \| **Tracked: AM-42** (owner: tusharsaxena; ruled 2026-12-` |
| `docs/automated-tests/RESULTS.md:227` | `\| 1000–1500 (on notice) \| 'modules/ContainerManager.lua' \| 1119 \| **Tracked: AM-42** (owner: tusharsaxena; ruled 2026-12-` |
| `docs/automated-tests/RESULTS.md:235` | `\| 1000–1500 (on notice) \| 'tests/test_slash_verbs.lua' \| 1151 \| **Tracked: AM-42** (owner: tusharsaxena; ruled 2026-12-31` |
| `docs/ARCHITECTURE.md:333` | `\| 'options-ui-§17' \| The "One resolver" clause: a unit-scoped container caches another unit's class. Each apply snapshots i` |
| `docs/ARCHITECTURE.md:334` | `\| 'frame-layering-§3' \| Two levels are counted from a sibling, not the parent. The mouse blocker sits 'LAYERS.LEVEL.BLOCKER` |
| `docs/ARCHITECTURE.md:335` | `\| 'skinning-§9' (*Every option default follows the skin*) \| Container color defaults sit off the skin: 'text.glowColorFromS` |
| `docs/ARCHITECTURE.md:336` | `\| standalone-windows, *Fading in and out*; preview-mode's fade bullet \| Test mode's placeholders fade in but hide AT ONCE w` |
| `docs/ARCHITECTURE.md:337` | `\| 'documentation-§6' (*Citing the repo's own code*, SHOULD, v2.102.x) \| The live docs cite this repo's own code as 'path:N[` |
| `CLAUDE.md:36` | `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.152.0 (MIT).` |
| `CLAUDE.md:37` | `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, ph:question, reset, ` |
| `libs/LibKa0s/Stepper.lua:295` | `tick = function()` |
| `libs/LibKa0s/WidgetsDragHandle.lua:307` | `local host = CreateFrame("Frame", nil, UIParent)` |
| `libs/LibKa0s/OptionsScroll.lua:661` | `local f = CreateFrame("Frame", nil, UIParent)` |

## E-1 — What moved since `b8f736b`

- `git log 082e1bb..HEAD` prints 17 commits; `082e1bb` is the last audit's own. Fifteen carry a `Wow-Chain:` trailer.
  `1a0fa09` (README and one comment) and `bc0b1b1` (LibKa0s v1.152.0) do not, and `prerelease.py holds` names the second as
  the reason for this run.
- `git diff --shortstat 082e1bb HEAD -- . ':!libs' ':!docs'`: 59 files, 2325 insertions, 1269 deletions.
- `core/LifecycleSetup.lua` is not among them.

## E-2 — Starting states, then a disable

A scratch script outside the repo ran `tests/run.lua` up to its `Kit.run` call and used the baseline of
`tests/test_disabled.lua`. For each state it built a fresh environment, set the state up and wrote
`NS.SetByPath("enabled", false)`. *Left* is `mocks.__registrations()` after that.

| State | Registered before | Left |
|---|---|---|
| Plain | 24 | 1 |
| Unlocked | 32 | 1 |
| Test mode; test mode full | 24 | 1 |
| Skin picker open (`/am skin`) | 24 | 1 |
| Preset picker open | 26 | 1 |
| Frame pick running | 24 | 1 |
| Presets tab preview | 24 | 1 |
| Settings page open | 24 | 1 |
| A container shown only in combat | 24 | 1 |
| A container on the timed filter | 24 | 1 |
| An apply pending | 24 | 1 |
| An enchant redraw asked for | 24 | 1 |
| Capture's hold first, then the switch | 1 | 1 |
| Preset picker held by combat, still in combat | 25 | 2 |
| Skin picker held by combat, still in combat | 25 | 2 |

- The one left everywhere is `message:Ka0s_AuraMaster_ContainersChanged`, the settings page's refresh. The second one in the last
  two rows is `event:PLAYER_REGEN_ENABLED`, the pending stand-down `slash-commands-§7` allows.
- **Timers:** none, but for the two states that touch the settings page: its next-frame redraw
  (`settings/OptionsSetup.lua:461`) after a tab preview, and the library's stepped page draw (`libs/LibKa0s/Stepper.lua:295`) with the
  page open.
- **`OnUpdate`** on a shown frame: 0 in every state.
- **Frames** outside combat and with the settings page closed: the ones left were created by `libs/LibKa0s/WidgetsDragHandle.lua:307`
  (text measurer), `libs/LibKa0s/OptionsScroll.lua:661` (font preload) and `modules/EmptyWatch.lua:330` (event frames, nothing
  registered). The last are kept for the next enable, as the rule asks.
- Six game events sent after the disable, combat start among them: no stored value changed and nothing was printed.
- `tests/test_disabled.lua:495-496` sends every baseline event past the registry and asserts that each reached a handler.

Slash, disabled: the bare `/am`, `help`, `config`, `version`, `debug`, `diagnostics`, `perf`, `get`, `set`, `list`, `reset`, `disable` and
`enable` gave their normal answer. `new`, `test`, `pick`, `skin` and `lock` each gave one line, *Ka0s Aura Master is disabled —
enable it with /am enable*. `resetall` was not in the probe; the suite drives it.

## E-3 — Test mode and a tab preview across a disable and a fight (AM-57)

The same script, through `/am test`, `/am disable` and `/am enable`, and `NS.Presets.BeginPreview("simple", "bars")`.

| Moment | Test mode run | Preview run |
|---|---|---|
| `/am disable`, then combat starts: handlers reached | 0 | 0 |
| Test mode then | on | on |
| Previewing then | no | **yes** |
| `/am enable` in combat, then combat ends: test mode | **on** | **on** |
| Containers showing samples | **4** | **3** |
| Stored containers | the player's four | **the preset's three** |

`grep -n 'BeginPreview' tests/test_disabled.lua` prints nothing.

## E-4 — The frame budgets (AM-58)

- `ka0s-bounded lua tests/perf.lua`, run twice on the Retail profile, exit 1 both times. The five byte and widget figures were the same.
  The first run also put `testModeFill20` and `pickAdvancedBarsWrite` over their **time** budget; the second did not, with several
  other suites on the machine. Those two are not findings.
- Five breaches of the second run:

```
budget: pickerHide frame OVER ms=0.010/32 bytes=232/200 ... over=bytes
budget: filtersTabSituations transition OVER ms=1.230/32 ... widgets=25/20 over=widgets
budget: railLayout transition OVER ms=1.787/32 bytes=137745/137500 ... over=bytes
budget: layoutTabPositionandgrowth transition OVER ms=2.356/32 bytes=311126/310700 ... over=bytes
budget: layoutTabScaleandstrata transition OVER ms=1.536/32 bytes=105211/105200 ... over=bytes
```

- The same file, run on `git archive` copies of earlier commits:

| Commit | `pickerHide` bytes | `filtersTabSituations` widgets | `railLayout` bytes | Position and growth | Scale and strata |
|---|---|---|---|---|---|
| `082e1bb`, `4199454` | 168 | 19 | 136785 | 308486 | 104251 |
| `5dd2dff` (AM-52) | **232** | 19 | 136785 | 308486 | 104251 |
| `8c169ed` (AM-42) | 232 | 19 | 136785 | 308486 | 104251 |
| `ff8552b` (D-4) | 232 | 19 | **137745** | **311126** | **105211** |
| `0e28227` (D-2) | 232 | **25** | 137745 | 311126 | 105211 |

  Some of these runs were also over a time budget, on a busy machine; the count of breaches is therefore not quoted.

## E-5 — The rulings carried out since the last audit

- **AM-52, AM-55:** the preset picker row of E-2. Cases at `tests/test_disabled.lua:283` and `:298`.
- **AM-53:** `NS.Slash.RefuseWhileDown` has three callers: `settings/General.lua:161`, `settings/GeneralPresets.lua:98` and
  `settings/Layout.lua:615`. Cases at `tests/test_disabled.lua:680` and `:726`, under both holds.
- **AM-25:** an `awk` over the hub, lines from each `## ` heading to the next: Documentation map 57, Overview 43, Module Map 43, the
  rest 27 or fewer, Event Subscriptions 13. 341 lines in all.
- **AM-42:** `docs/automated-tests/RESULTS.md:222-235` has 14 rows: eleven *Tracked: AM-42*, two *Accepted* at their first
  release run (`FilterCompiler`, `GeneralSpells`), and `settings/Schema.lua`, split and leaving at the next run.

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

`git show <commit>:modules/ContainerManager.lua | wc -l`: 1119 at `baf1dfd`, 1215 at `1faa3ef`.

## E-7 — Gates

| Command | Output |
|---|---|
| `ka0s-bounded lua tests/run.lua --jobs 4` | 2784 passed, 0 failed, 1 skipped, 2785 total, exit 0 |
| the same with `KA0S_KIT_CLIENT=forever` | 2783 passed, 0 failed, 2 skipped, 2785 total, exit 0 |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 256 files, exit 0; `tests/` in scope, no top-level `ignore` |
| `python3 -m pytest -q tools/spell-research` | 458 passed, 6 subtests passed, exit 0 |
| `bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | 0 warnings, 71599 NLOC / 7614 functions, average CCN 2.4, max 15, exit 0 |
| `ka0s-bounded lua tests/perf.lua` | 76 checks, 5 over, exit 1 (E-4) |

The complexity record (`20261226-134232`, commit `318d26b`) read 7471 functions, max 15. The drift is 143 functions, with nothing
newly over a threshold and no file newly in the band.

## E-8 — Vendoring

- `git -C ../LibKa0s archive v1.152.0 LibKa0s testkit` (`91c9a84e`), extracted to scratch, then `diff -r`.
- Ship folder: no `differ` line and nothing only in the addon. Only in the tag: undeclared icons, `media/sounds/callout`, and ten
  Forever files.
- Test kit: empty diff.
- `git -C ../LibKa0s ls-remote --tags origin v1.152.0` prints nothing.
- Re-vendor bundles, by AUDIT.md's script: 96 tags vendored, 0 unrecorded.

## E-9 — Sweeps over the loaded Lua

Scope: `git ls-files '*.lua'` without `libs/`, `tests/` and `tools/`, 72 files. A `diff` against the TOC's list is empty.

- Line endings, over the whole tracked set with no exclusion: 0 of 1656 files disagree with the pin.
- `SetFrameStrata("`, `SetAtlas`, `LSM30_`, `EllesmereUIDB`, `stockDefault`, `onPreview`, `GetBuildInfo`, `SendChatMessage`: no hit.
  `WOW_PROJECT_`: one comment.
- `SaveBox`, `SaveDraft`, `options-ui-§36`: no hit here, in the live docs or in the tests.
- `MakeCloseButton(`: the one wrapper (`core/CoreSetup.lua:261`) and two calls to it.
- `SetText` with a glyph or one of the words Copy, Clear, Close, Lock, Settings, Reset: no hit.
- Bus messages: four names, all in `core/Bus.lua`; no literal at a call site.
- `git ls-files media`: `logos/` and `screenshots/` only.

## E-10 — Record and register

- `gh issue list --state all --limit 200 --json …`: `state:will-not-do` is on #5, #8 and #20. Every issue has a `state:` label.
- `2.2.0-release` resolves to `dee3e52` locally and on the remote.
- The vendored blocks in `docs/midnight-quirks.md` (324 lines) and `docs/forever-quirks.md` (307) hold no line that is missing from
  their catalogs at the audited commit. Stamp v2.153.1.
- Rows in the loaded schema by page: General 32, Containers 5, Filters 58, Layout 41, Bars 89, Icons 50, Text 50, total 325.
  `#NS.COMMANDS` is 27 and `NS.MSG` has 4.

## Not run

- Anything in the game client. Smoke rows and probes are the owner's. AM-57 was measured on the kit's mocks and read in the
  code; it has not been seen in the client.
- `tests/perf.lua` on the WoW Forever profile.
