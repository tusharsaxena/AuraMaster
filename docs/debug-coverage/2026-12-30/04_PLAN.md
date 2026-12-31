# Aura Master: debug coverage, plan, 2026-12-30

Status: closed

## The rulings

The owner answered every row on 2026-12-31: yes, as recommended. DC-1 to DC-16 are built here. L-1 to L-4 went to the
library: they were filed there on the same day, and nothing in this addon waits for them.

The sixteen are one commit. Its rows share files in a chain (`modules/ContainerManager.lua` alone carries DC-2, DC-3,
DC-10, DC-11, DC-13 and DC-15), so no row could be committed without part of
another's.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Anchors.lua:fallbackKey` | yes | yes | a container that cannot attach says what it waits for and why; placing containers with logging off builds no text | DIAG-24 | `DC-1 to DC-16` |
| DC-2 | `DEBUG:unsafe:core/AuraMaster.lua:OnProfileCopied` | yes | yes | with logging off no debug line's arguments are turned into text on the way | none, nothing to see | `DC-1 to DC-16` |
| DC-3 | `DEBUG:missing:modules/ContainerManager.lua:ApplyVisibility` | yes | yes | a container that hides or shows says so once; one rule that hides every container; the unit type gate; nothing is asked for the log's sake | DIAG-25 | `DC-1 to DC-16` |
| DC-4 | `DEBUG:missing:core/Database.lua:climbLadder` | yes | yes | a step that failed at login names its error after [Init]; an old account's ladder | DIAG-28 | `DC-1 to DC-16` |
| DC-5 | `DEBUG:missing:modules/Container.lua:addEnchants` | yes | yes | a weapon-enchant slot the engine refuses is one line per slot and reason | none, the client cannot be made to refuse one | `DC-1 to DC-16` |
| DC-6 | `DEBUG:missing:modules/Presets.lua:Apply` | yes | yes | a preset that is refused or fails says which one and why | DIAG-26 | `DC-1 to DC-16` |
| DC-7 | `DEBUG:missing:settings/Schema.lua:announceWrite:container.bars.bgColor` | no | yes | a container's setting names the container, a color its fields and a spell list its size | DIAG-27 | `DC-1 to DC-16` |
| DC-8 | `DEBUG:missing:modules/Anchors.lua:Place` | no | yes | a container that cannot attach; a loop, a frame closed to add-ons and an ordinary placement | DIAG-24 | `DC-1 to DC-16` |
| DC-9 | `DEBUG:missing:diagnostics:containers` | no | yes | the report says why a container is hidden and where it is; the Situations settings that differ; a settings stamp | DIAG-25 | `DC-1 to DC-16` |
| DC-10 | `DEBUG:missing:settings/PresetPicker.lua:MaybeShowPresetPicker` | no | yes | work combat holds is said when it is held and when it is let go | DIAG-26 | `DC-1 to DC-16` |
| DC-11 | `DEBUG:missing:settings/Slash.lua:runNew` | no | yes | a typed command the addon turns away; a frame pick that is canceled | DIAG-27 | `DC-1 to DC-16` |
| DC-12 | `DEBUG:missing:modules/Presets.lua:RestoreStaleSnapshots` | no | yes | what login settles before logging can be on; a preview's snapshot put back at login | DIAG-28 | `DC-1 to DC-16` |
| DC-13 | `DEBUG:noise:modules/Presets.lua:writeBody` | no | yes | a preset is one line with the ids it made; a preview's end is one line | DIAG-26 | `DC-1 to DC-16` |
| DC-14 | `DEBUG:noise:core/Database.lua:climbLadder` | no | yes | a new account's ladder is one line; an old account's ladder | DIAG-28 | `DC-1 to DC-16` |
| DC-15 | `DEBUG:noise:modules/ContainerManager.lua:FlushPending` | no | yes | a pass drawn in steps is one [Apply] line | DIAG-26 | `DC-1 to DC-16` |
| DC-16 | `DEBUG:missing:core/AuraMaster.lua:OnUnitSwap` | no | yes | none, a page of `docs/debug.md` (*Not traced on purpose*) | none | `DC-1 to DC-16` |
| L-1 | `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` | no | yes | the library's | none | filed upstream |
| L-2 | `DEBUG:unsafe:LibKa0s/Stepper.lua:log` | no | yes | the library's | none | filed upstream |
| L-3 | `DEBUG:noise:LibKa0s/OptionsWidgets.lua:throttledCommit` | no | yes | the library's | none | filed upstream |
| L-4 | `DEBUG:missing:LibKa0s/Core.lua:SafeToString` | no | yes | the library's | none | filed upstream |

Every test is in `tests/test_debug_coverage_flows.lua`, under "coverage:". Run against the code of 44e630d, all but one
failed. The one that passed guards the new line against being built while logging is off.

## The counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 347 | 263 |
| Lines in a steady state of 100 passes | 0 | 0 |
| Lines in the diagnostics report, three containers | 113 | 115 |

The same on both clients. The check after the change is `docs/debug-coverage/2026-12-31/`.
