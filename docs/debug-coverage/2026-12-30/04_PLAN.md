# Aura Master: debug coverage, plan, 2026-12-30

Status: awaiting rulings

## The rulings

None yet. The sixteen questions and the four for LibKa0s are in `docs/pre-release-checklist/attempt.json`, under the `debug`
step, with these ids.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Anchors.lua:fallbackKey` | yes | | | | |
| DC-2 | `DEBUG:unsafe:core/AuraMaster.lua:OnProfileCopied` | yes | | | | |
| DC-3 | `DEBUG:missing:modules/ContainerManager.lua:ApplyVisibility` | yes | | | | |
| DC-4 | `DEBUG:missing:core/Database.lua:climbLadder` | yes | | | | |
| DC-5 | `DEBUG:missing:modules/Container.lua:addEnchants` | yes | | | | |
| DC-6 | `DEBUG:missing:modules/Presets.lua:Apply` | yes | | | | |
| DC-7 | `DEBUG:missing:settings/Schema.lua:announceWrite:container.bars.bgColor` | no | | | | |
| DC-8 | `DEBUG:missing:modules/Anchors.lua:Place` | no | | | | |
| DC-9 | `DEBUG:missing:diagnostics:containers` | no | | | | |
| DC-10 | `DEBUG:missing:settings/PresetPicker.lua:MaybeShowPresetPicker` | no | | | | |
| DC-11 | `DEBUG:missing:settings/Slash.lua:runNew` | no | | | | |
| DC-12 | `DEBUG:missing:modules/Presets.lua:RestoreStaleSnapshots` | no | | | | |
| DC-13 | `DEBUG:noise:modules/Presets.lua:writeBody` | no | | | | |
| DC-14 | `DEBUG:noise:core/Database.lua:climbLadder` | no | | | | |
| DC-15 | `DEBUG:noise:modules/ContainerManager.lua:FlushPending` | no | | | | |
| DC-16 | `DEBUG:missing:core/AuraMaster.lua:OnUnitSwap` | no | | | | |
| L-1 | `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` | no | | | | |
| L-2 | `DEBUG:unsafe:LibKa0s/Stepper.lua:log` | no | | | | |
| L-3 | `DEBUG:noise:LibKa0s/OptionsWidgets.lua:throttledCommit` | no | | | | |
| L-4 | `DEBUG:missing:LibKa0s/Core.lua:SafeToString` | no | | | | |

## The counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 347 | |
| Lines in a steady state of 100 passes | 0 | |
| Lines in the diagnostics report, three containers | 113 | |
