# Aura Master: debug coverage, fix list, 2026-12-30

Sixteen rows, six of them blocking. Every row is for both clients. No row is in the newest audit (`docs/audits/2026-12-30`),
and no earlier bundle exists. "On change" goes through the console's change gate, so a repeat of the same line is not written.

## Blocks a release

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Anchors.lua:fallbackKey` | F6 | `modules/Anchors.lua:42`, `:57`, `:64` | debug-logging-§4, §9 |
| DC-2 | `DEBUG:unsafe:core/AuraMaster.lua:OnProfileCopied` | F1, F3, F7, F8, F10, F11, F16 | `core/AuraMaster.lua:350`, `core/Database.lua:215`, `core/Database_Migrations.lua:414`, `:512`, `:518`, `defaults/UserCategories.lua:475`, `:486`, `:677`, `:825`, `modules/Presets.lua:56`, `:165`, `:302`, `:327`, `modules/ContainerManager.lua:612`, `:904`, `modules/Anchors_Snap.lua:1150`, `modules/Style_Text.lua:576` | debug-logging-§4 |
| DC-3 | `DEBUG:missing:modules/ContainerManager.lua:ApplyVisibility` | F4 | `modules/ContainerManager.lua:487`, `:563`, `:431`, `modules/Container.lua:751`, `:945` | debug-logging-§8 |
| DC-4 | `DEBUG:missing:core/Database.lua:climbLadder` | F1 | `core/Database.lua:674` | debug-logging-§8 |
| DC-5 | `DEBUG:missing:modules/Container.lua:addEnchants` | F14 | `modules/Container.lua:435` | debug-logging-§8 |
| DC-6 | `DEBUG:missing:modules/Presets.lua:Apply` | F10 | `modules/Presets.lua:54`, `:129`, `:159`, `:255`, `:272`, `settings/PresetPicker.lua:256`, `:259`, `:290`, `:494`, `:867` | debug-logging-§8 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-1 | Every placement joins the key `Anchors.fallback.` and the container's id, with logging off too | The key is made once per container and kept, or is made only while logging is on. The lines do not change | every placement of every container; 497 keys in the measured session with logging off | logging off: a hundred placements turn no id to text; a fallback is still said once, and again after the container has landed |
| DC-2 | Names and values are turned to text, and three strings are put together (the copy's title, a drag's outcome, a template's key), before the debug check | Values are passed as they are, since the console turns them to text itself and safely. The three strings are built only while logging is on. The lines do not change | once per act, except the template's key, which repeats for each button drawn with a refused template | logging off: no text is built on a debug call's own lines in a profile copy, a rename, a settings copy, a drop and a refused template |
| DC-3 | Nothing. A container that hides leaves no line | `[Visible] 2 of 4 shown; hidden: #2 'Target buffs' (unit type: hostile only), #4 'Procs' (only in combat)`. The reasons are: switched off, General visibility, this kind of place, unit type, set aside until combat ends | on change, one line per pass; two per fight for a player whose containers follow combat; target swaps write one only when a container appears or goes | each reason played alone and together; 100 passes with nothing changed write nothing; logging off builds nothing |
| DC-4 | Chat only: the step failed and the settings were left as they were | The same news in the log: `[Migrate] v24 -> v25 failed, settings put back: <error>`, held until logging starts | once per login, only when a step fails | a step that raises gives the line after `[Init]`, and the settings are as they were |
| DC-5 | Nothing. The error is caught and dropped | `[Engine] AddItemEnchantment (offHand): <error>`, or `returned no frame` | once per slot and error | a slot that raises and one that answers nothing give a line each; ten rebuilds repeat neither |
| DC-6 | Only a combat refusal met inside the module is logged. A preset that fails part-way, the other refusals and the picker's own combat refusals are said on screen only | `[Presets] apply advanced (bars, replace) refused: <reason>`, `[Presets] preview healer failed, containers put back: <reason>`, `[Presets] picker refused (in combat)` | one line per refused act | each refusal and a failure half-way through give one line with its reason; the combat line is not written twice |

### The recommendations

- **DC-1.** Yes. It repeats on every visibility pass and nobody reads the result.
- **DC-2.** Yes. The cost is small, but the rule has no smaller size, and the console already does this work.
- **DC-3.** Yes. "My container vanished" is the likeliest report, and today neither the log nor the report can answer it. The 2026-09-29 ruling stays: the swap events themselves are not traced, only what they changed.
- **DC-4.** Yes. It is written at login, before logging can be on, so it goes through the queue that holds such lines.
- **DC-5.** Yes. Every other engine call in this file already logs its error once; this one drops it, and the enchant is simply missing.
- **DC-6.** Yes. Replace deletes first, so a failure half-way is the worst thing this flow can do, and it leaves no trace.

## Does not block

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-7 | `DEBUG:missing:settings/Schema.lua:announceWrite:container.bars.bgColor` | F9 | `settings/Schema.lua:633`, `:667`, `:681`, `:883`, `:914` | debug-logging-§10 |
| DC-8 | `DEBUG:missing:modules/Anchors.lua:Place` | F6 | `modules/Anchors.lua:327`, `:335` | debug-logging-§8 |
| DC-9 | `DEBUG:missing:diagnostics:containers` | F4, F6, F1 | `modules/Diagnostics.lua:374`, `:438`, `:576`, `core/DebugLogSetup.lua:213`, `docs/debug.md:73`, `:77` | debug-logging-§14 |
| DC-10 | `DEBUG:missing:settings/PresetPicker.lua:MaybeShowPresetPicker` | F5, F10, F19 | `settings/PresetPicker.lua:853`, `core/SkinSetup.lua:439`, `modules/Presets.lua:345`, `modules/ContainerManager.lua:113`, `:139` | debug-logging-§8 |
| DC-11 | `DEBUG:missing:settings/Slash.lua:runNew` | F8, F16, F18, F20 | `settings/Slash.lua:213`, `:316`, `:328`, `:380`, `:414`, `:441`, `:450`, `modules/ContainerManager.lua:747`, `:758`, `:902`, `modules/FramePicker.lua:88`, `defaults/UserCategories.lua:629`, `:632`, `:672` | debug-logging-§8 |
| DC-12 | `DEBUG:missing:modules/Presets.lua:RestoreStaleSnapshots` | F1 | `modules/Presets.lua:302`, `modules/ContainerManager.lua:810`, `defaults/UserCategories.lua:475`, `:486` | debug-logging-§8 |
| DC-13 | `DEBUG:noise:modules/Presets.lua:writeBody` | F10 | `modules/ContainerManager.lua:751`, `:771`, `:810`, `defaults/UserCategories.lua:905`, `modules/Presets.lua:137`, `:284` | debug-logging-§10 |
| DC-14 | `DEBUG:noise:core/Database.lua:climbLadder` | F1 | `core/Database.lua:368`, `:681` | debug-logging-§10, §8 |
| DC-15 | `DEBUG:noise:modules/ContainerManager.lua:FlushPending` | F3 | `modules/ContainerManager.lua:434` | debug-logging-§10 |
| DC-16 | `DEBUG:missing:core/AuraMaster.lua:OnUnitSwap` | F3, F4, F6, F12 | `docs/debug.md:365` | debug-logging-§8 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-7 | `[Set] container.bars.bgColor = <secret>` for any color, spell list or set of spells, and `[Set] container.layout.scale = 1.2` with no word on which container | `[Set] container.bars.bgColor #1 = {a=1, b=0.3, g=0.2, r=0.1}`, `[Set] container.filter.whitelist #1 = 12 entries`, `[Set] container.layout.scale #1 = 1.2` | the same lines as today | a color, a list, spell categories and a plain value on two containers; with logging off no table is walked |
| DC-8 | `[Anchor] container 6: frame target unavailable, screen fallback`, also when the frame was there and the client refused the anchor. Nothing when it lands later | `[Anchor] container 6: SomeFrame not found, on the screen for now`, `[Anchor] container 6: the client refused SomeFrame (<error>), on the screen for now`, `[Anchor] container 6: placed on SomeFrame after all` | on change per container; the landing only after a fallback | missing, refused and landed late, each once; 100 loads of other addons write nothing more |
| DC-9 | `shows=no` with no reason. The boxes for kinds of place, the unit type choices and the spell list situations are left out, though `docs/debug.md` says filters print in full. The header gives one schema version | `shows=no (this kind of place)`, `placed=screen` when it differs from the setting, and one line when any of them differs from the defaults: `#1 situations: hidden in party, raid; unit type npc/hostile`. The header reads `schema v24 (code v25)` when the two differ | in the report; at most one line more per container | each reason and each setting shows; a container at its defaults adds no line; the report stays under its cap |
| DC-10 | Nothing when a picker, the end of a preview or a deleted container has to wait for combat to end | `[Presets] picker held: in combat`, `[Presets] restore held until combat ends`, `[Skin] picker held: in combat`, `[Containers] 2 set aside until combat ends`, and `[Containers] 2 set aside now removed` | per event, a few per session at most | each held and then released; one line each way |
| DC-11 | Chat only, or nothing | `[Cmd] refused new banana: unknown word`, `[Cmd] refused delete nobody: no such container`, `[Cmd] full redraw skipped: a capture is running`, `[Anchor] frame pick canceled`, `[Set] user category refused: no name` | per event | each played; one line each |
| DC-12 | The lines exist but can never be seen: they are written at login, before logging can be on | The same text, held until logging starts: `[Presets] restored the preview snapshot left in profile 'Default'`, `[Migrate] user category 'x' skipped and left on disk: <reason>` | once per login, only when it happened | a login with a leftover preview and one with a bad record, logging turned on afterwards: both lines are there |
| DC-13 | A preset writes a line per container deleted and made, then its own summary: 26 lines ahead of `applied advanced (bars, replace): 6 deleted, 20 created`. Ending a preview writes four lines | The summary alone, with the new ids: `[Presets] applied advanced (bars, replace): 6 deleted, 20 created (#9-#28)`. A preview's end is one line: `[Presets] preview ended (restored): 6 containers`. A container made or deleted by hand keeps its line | takes about 90 of the 347 lines of the measured session | the Advanced preset writes one line; `/am new` and `/am delete` still write theirs; a failure half-way still says so (DC-6) |
| DC-14 | A new account climbs every step: 32 lines that all say 0 containers, then `at-enable queue full: 8 later lines dropped`. The steps dropped are the newest ones | `[Migrate] v0 -> v25: 23 steps, nothing to change`, and a step's own line only when it changed something | once per login that migrates; takes up to 31 lines from it | a new account gives one line; an old one gives the steps that changed something and the summary; nothing is dropped |
| DC-15 | `[Apply] applied 4 container(s)` five times for 20 containers | `[Apply] applied 20 container(s) in 5 steps`, when the last step is done or the rest has to wait | one per apply; takes 8 lines from the measured session | 20 containers give one line; a pass cut short by combat says how many were done |
| DC-16 | The paragraph *Left out on purpose* has no heading, reason or date per flow, and two flows are missing from it | A section `## Not traced on purpose` with the five rows below | never | none; words only |

### The recommendations for these

- **DC-7.** Yes. The word is wrong as well as unhelpful: a plain color is not a secret, and a reader would look for a taint problem that is not there.
- **DC-8.** Yes. The two causes need different answers, and today both read as missing.
- **DC-9.** Yes. Those settings are the first to suspect when a container hides, and the report leaves them out.
- **DC-10.** Yes. Each is rare, and each looks like nothing happened.
- **DC-11.** Yes. A copied log then shows what the player tried. The library already does this for its own commands.
- **DC-12.** Yes. The first one explains containers that changed overnight. The line per container inside a migration step stays as it is, by the note in docs/debug.md.
- **DC-13.** Yes. The summary already says it, and trying four presets in the picker pushes a hundred lines through the console.
- **DC-14.** Yes. The queue holds 32 lines, so the newest steps, the ones worth reading, are lost today.
- **DC-15.** Yes. The steps are how the work is spread over frames, not something a reader asks about.
- **DC-16.** Yes. The next check looks for that heading.

### Better left untraced (DC-16)

| Flow | Why |
|---|---|
| Target, focus and pet swaps | They fire too often in a dungeon (ruled 2026-09-29). What they change has its own line. |
| `ADDON_LOADED`, zone borders and item data | The same ruling. DC-3 and DC-8 write what they changed. |
| Each pass of the empty prediction and the timed-spell scan | They run on every aura change. A scan that learns something has its line. |
| A follower placed again behind its parent | New. It follows a line that is already there, and it would repeat on each pass. |
| Changing tabs on a settings page | New. It changes nothing, and the setting that is changed there has its line. |

## For LibKa0s

- **L-1** `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` (`libs/LibKa0s/DebugLogTiming.lua:121`): A timed open formats its parts and its line before the console checks whether logging is on. This addon times the preset picker, a preset and test mode. Proposed: the counts stay, and the text is built only while logging is on.
- **L-2** `DEBUG:unsafe:LibKa0s/Stepper.lua:log` (`libs/LibKa0s/Stepper.lua:238`): A finished stepped job formats its line before it calls the addon's sink. This addon's test mode uses it. Proposed: the format and its values are handed to the sink as they are.
- **L-3** `DEBUG:noise:LibKa0s/OptionsWidgets.lua:throttledCommit` (`libs/LibKa0s/OptionsWidgets.lua:1008`): Dragging in a color picker writes a `[Set]` line per throttled step. Proposed: one line for the color that was kept.
- **L-4** `DEBUG:missing:LibKa0s/Core.lua:SafeToString` (`libs/LibKa0s/Core.lua:71`): A plain table prints as `<secret>`. The comment there says that no caller passes one, but a color setting does (DC-7). Proposed: a plain table prints as `<table>`.

None of the four blocks this addon.

## Side findings

None.
