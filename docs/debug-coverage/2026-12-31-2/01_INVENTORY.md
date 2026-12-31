# Aura Master: debug coverage, inventory, 2026-12-31, second check

- **Standard:** v2.154.0
- **Evaluated:** 7fde5357f8bd3e016972cd73924aa817bb91b986
- **Clients:** Retail and WoW Forever (`standards/ADDONS.md`), one codebase. Everything was measured under both kit profiles.
- **LibKa0s:** v1.152.0, vendored
- **The standard's text** was read in the sibling checkout, which is clean and equals its remote (e0d5927). Its
  `debug-logging.md` and `releasing.md` have not changed since v2.153.1.

This is the second check of the day. Since the first one (`docs/debug-coverage/2026-12-31/`) a stand-down ends test mode and
a preset preview (AM-57), the save boxes came out of the settings pages again, and eight settings rows say which switch
they need.

`main` marks a class debug-logging-§8 names. The rest is `minor`.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: a preview left over, the schema ladder, custom categories, the first build | `core/Database.lua:696`, `modules/Presets.lua:324`, `defaults/UserCategories.lua:476` | main |
| F2 | Turned off and on, with the half combat holds back | `core/LifecycleSetup.lua:67`, `:124` | main |
| F3 | A container drawn: built, applied, or raised | `modules/ContainerManager.lua:319`, `:388`, `:502`, `modules/Container.lua:478` | main |
| F4 | A container shown, or hidden and why (its own switch, General visibility, its own visibility, the kind of place, the unit type, parked) | `modules/Container.lua:766`, `:782`, `:999`, `modules/ContainerManager.lua:74` | main |
| F5 | An apply held by combat or by secret auras, and its flush | `modules/ContainerManager.lua:314` | main |
| F6 | Placement: on the screen, on another container, on a named frame, refused | `modules/Anchors.lua:340`, `:426`, `settings/Layout.lua:178` | main |
| F7 | A drag: lifted, snapped, dropped, held | `modules/Anchors_Snap.lua:1003`, `:1143` | main |
| F8 | Containers made, deleted, duplicated, copied, put back; each refusal | `modules/ContainerManager.lua:821`, `:842`, `:994`, `settings/Slash.lua:347` | main |
| F9 | Settings changes, and refused ones | `settings/Schema.lua:598`, `:867` | main |
| F10 | Presets: applied, previewed, ended, refused, failed part-way | `modules/Presets.lua:146`, `:176`, `:265`, `:298` | main |
| F11 | The profile switched, copied, reset | `core/AuraMaster.lua:330` | main |
| F12 | Whether spell lists apply to a unit | `modules/Container.lua:383` | main |
| F13 | Combat, loading screens and restriction changes | `core/AuraMaster.lua:105` | main |
| F14 | Weapon enchants added and redrawn | `modules/Container.lua:436`, `modules/ContainerManager.lua:683` | main |
| F15 | Test mode | `modules/Preview.lua:73` | minor |
| F16 | Custom categories made, renamed, deleted, refused | `defaults/UserCategories.lua:652`, `:690`, `:839`, `:605` | minor |
| F17 | Learned timed spells | `modules/TimedSpells.lua:88`, `:241` | minor |
| F18 | Fonts primed, `/am redraw` | `modules/FontPrimer.lua:233`, `modules/ContainerManager.lua:755`, `:773` | minor |
| F19 | The first-run pickers: due, held by combat, shown | `settings/PresetPicker.lua:866`, `core/SkinSetup.lua:432` | minor |
| F20 | The frame picker: started, not started, canceled | `modules/FramePicker.lua:71` | minor |
| F21 | Blizzard's own frames hidden | `modules/BlizzardFrames.lua:63` | minor |
| F22 | Settings pages opened | `settings/OptionsSetup.lua:435` | main |
| F24 | A panel control refused while the addon is stood down | `settings/Slash.lua:707` | minor |
| F25 | A text row or a category name stored, or refused, from its box | `settings/Schema.lua:867`, `defaults/UserCategories.lua:605` | minor |
| F26 | Test mode or a preview ended by a stand-down, with the restore that combat holds | `modules/Presets.lua:393`, `core/LifecycleSetup.lua:101`, `:144` | main |
| F23 | Errors a guarded call caught | `modules/Container.lua:36`, `modules/Style.lua:413`, `:429` | main |

There is no simulator. Test mode is the addon's preview.

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Event]` | `core/AuraMaster.lua:116` | combat, loading, restriction; with secrecy, lockdown and the queue | an edge |
| `[Migrate]` | `core/Database.lua:679`, `:682`, `:684`, `:686`, `:712`, `:751` | one summary of the climb, the steps that changed something, a step that failed, the starter set | once per climb; held until logging starts |
| `[Migrate]` | `core/Database.lua:155`, `:215`, `core/Database_Migrations.lua:414`, `:512`, `:518`, `defaults/UserCategories.lua:476` | a record dropped, skipped or read as Automatic | an event; the category one is held until logging starts |
| `[Set]` | `settings/Schema_Bulk.lua:47`, `:136`, `:142`, `core/AuraMaster.lua:343`, `:350`, `modules/ContainerManager.lua:968`, `:985`, `defaults/UserCategories.lua:486`, `:605`, `:652`, `:690`, `:839`, `:877` | a write with its container, a refusal, a bulk act, categories | an event |
| `[Profile]` | `core/AuraMaster.lua:332` | the profile switched | an event |
| `[State]` | `core/LifecycleSetup.lua:67` | the held half of a stand-down | an event |
| `[Apply]` | `modules/ContainerManager.lua:319`, `:388`, `:491`, `:493`, `:495`, `:689`, `:755`, `:773`, `modules/BlizzardFrames.lua:63` | applied, held, failed, enchants redrawn, redraw | one per pass; the hold on change |
| `[Visible]` | `modules/ContainerManager.lua:85` | how many containers show, and why each other one does not | on change |
| `[Containers]` | `modules/ContainerManager.lua:175`, `:190`, `:823`, `:828`, `:836`, `:845`, `:859`, `settings/Slash.lua:349` | made, deleted, refused, set aside and removed | an event; a preset writes none |
| `[Cmd]` | `settings/Slash.lua:214`, `modules/ContainerManager.lua:765` | a typed word turned away, a full redraw skipped | an event |
| `[Presets]` | `modules/Presets.lua:39` (its helper), `:331`, `settings/PresetPicker.lua:872`, `:875`, `:885`, `settings/Slash.lua:707` | applied, previewed, ended, refused, failed, held by combat | an event |
| `[Skin]` | `core/SkinSetup.lua:443`, `:446` | the skin picker held by combat, and let go | an event |
| `[Preview]` | `modules/Preview.lua:34`, `:75`, `settings/Slash.lua:707` | test mode, and its refusals | an event |
| `[Anchor]` | `modules/Anchors.lua:92`, `:104`, `:426`, `:446`, `:478`, `modules/Anchors_Snap.lua:375`, `:1013`, `modules/FramePicker.lua:75`, `:80`, `:89`, `:93`, `:105`, `settings/Layout.lua:178`, `:226` | what a container waits for and where it lands, drags, picks | on change, or an event |
| `[Filter]` | `modules/Container.lua:390` | spell lists on or off, and why | on change |
| `[Engine]`, `[Style]` | `modules/Container.lua:36`, `:432`, `modules/Style.lua:413`, `:429`, `modules/Style_Text.lua:577` | an error that was caught, an enchant slot refused, a refused template | once per error |
| `[Fonts]` | `modules/FontPrimer.lua:233`, `:238`, `:283`, `:296`, `:299` | fonts primed or refused, loading times | an event |
| `[Timed]` | `modules/TimedSpells.lua:88`, `:241` | learned, forgotten | an event |
| `[Cfg]` | `settings/OptionsSetup.lua:435` | a page refused in combat | an event |
| `[Init]` | `core/CoreSetup.lua:26`, `core/DebugLogSetup.lua:222` | an event the client refused; the summary | once |
| `[Perf]` | `core/PerfSetup.lua:81` | a capture's report, asked for by the player | on request |

Written by the library through the sinks the addon hands it: `[Debug]`, `[Lifecycle]`, `[Cmd]`, `[Cfg]`, `[Launcher]` and
`[TIMING]`. `docs/debug.md` lists every tag.

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| `state` | the switches, the holds, the apply queue, counts, primed fonts, the last loading screen |
| `profile config` | the profile settings that differ from the defaults |
| `auras` | every aura on the player, target, focus and pet, or that they are unreadable |
| `containers` | per container: identity, flags with the reason it is hidden and where it is, filters and Situations settings, the applied plan, settings that differ, a prediction per aura |
| `timing` | the timed opens |
