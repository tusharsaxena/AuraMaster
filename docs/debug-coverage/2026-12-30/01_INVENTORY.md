# Aura Master: debug coverage, inventory, 2026-12-30

- **Standard:** v2.153.1
- **Evaluated:** 0efcafcf4c7e2e5f17ab0dfee4d0f51e5411404a
- **Clients:** Retail and WoW Forever (`standards/ADDONS.md`), one codebase. Everything was measured under both kit profiles.
- **LibKa0s:** v1.150.0, vendored
- **The standard's text** was read from the sibling checkout, clean and equal to `origin/master` (2a41941c).

`main` marks a class debug-logging-§8 names. The rest is `minor`.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: a preview left over, the schema ladder, custom categories, the first build | `core/Database.lua:667`, `modules/Presets.lua:297`, `defaults/UserCategories.lua:475` | main |
| F2 | Turned off and on, with the half combat holds back | `core/LifecycleSetup.lua:67` | main |
| F3 | A container drawn: built, applied, or raised | `modules/ContainerManager.lua:273`, `:342`, `:431`, `modules/Container.lua:467` | main |
| F4 | A container shown, or hidden and why (its own switch, General visibility, the kind of place, the unit type, parked) | `modules/Container.lua:671`, `:684`, `:720`, `:751`, `:945` | main |
| F5 | An apply held by combat or by secret auras, and its flush | `modules/ContainerManager.lua:268` | main |
| F6 | Placement: on the screen, on another container, on a named frame, refused | `modules/Anchors.lua:307`, `:389`, `settings/Layout.lua:178` | main |
| F7 | A drag: lifted, snapped, dropped, held | `modules/Anchors_Snap.lua:1002`, `:1142` | main |
| F8 | Containers made, deleted, duplicated, copied, put back; each refusal | `modules/ContainerManager.lua:741`, `:757`, `:900`, `settings/Slash.lua:338` | main |
| F9 | Settings changes, and refused ones | `settings/Schema.lua:630`, `:921` | main |
| F10 | Presets: applied, previewed, ended, refused, failed part-way | `modules/Presets.lua:129`, `:159`, `:243`, `:272` | main |
| F11 | The profile switched, copied, reset | `core/AuraMaster.lua:330` | main |
| F12 | Whether spell lists apply to a unit | `modules/Container.lua:383` | main |
| F13 | Combat, loading screens and restriction changes | `core/AuraMaster.lua:105` | main |
| F14 | Weapon enchants added and redrawn | `modules/Container.lua:427`, `modules/ContainerManager.lua:606` | main |
| F15 | Test mode | `modules/Preview.lua:73` | minor |
| F16 | Custom categories made, renamed, deleted, refused | `defaults/UserCategories.lua:643`, `:672`, `:825` | minor |
| F17 | Learned timed spells | `modules/TimedSpells.lua:88`, `:241` | minor |
| F18 | Fonts primed, `/am redraw` | `modules/FontPrimer.lua:233`, `modules/ContainerManager.lua:678`, `:693` | minor |
| F19 | The first-run pickers: due, held by combat, shown | `settings/PresetPicker.lua:851`, `core/SkinSetup.lua:432` | minor |
| F20 | The frame picker | `modules/FramePicker.lua:71` | minor |
| F21 | Blizzard's own frames hidden | `modules/BlizzardFrames.lua:63` | minor |
| F22 | Settings pages opened | `settings/OptionsSetup.lua:435` | main |
| F23 | Errors a guarded call caught | `modules/Container.lua:36`, `modules/Style.lua:413`, `:429` | main |

There is no simulator. Test mode is the addon's preview.

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Event]` | `core/AuraMaster.lua:116` | combat, loading, restriction; with secrecy, lockdown and the queue | an edge |
| `[Migrate]` | `core/Database.lua:215`, `:368-598`, `:681`, `:713`, `core/Database_Migrations.lua:414`, `:512`, `:518`, `defaults/UserCategories.lua:475` | each step and stamp, a skipped record | when it ran; held until logging starts, the per-record lines not |
| `[Set]` | `settings/Schema.lua:561`, `:633`, `:791`, `:923`, `core/AuraMaster.lua:343`, `:350`, `modules/ContainerManager.lua:880`, `defaults/UserCategories.lua:486`, `:643`, `:677`, `:825`, `:863`, `:905` | a write, a refusal, a bulk act, categories | an event |
| `[Profile]` | `core/AuraMaster.lua:332` | the profile switched | an event |
| `[State]` | `core/LifecycleSetup.lua:67` | the held half of a stand-down | an event |
| `[Apply]` | `modules/ContainerManager.lua:273`, `:342`, `:434`, `:612`, `:678`, `:693`, `modules/BlizzardFrames.lua:63` | applied, held, failed, enchants redrawn, redraw | one per slice; the hold on change |
| `[Containers]` | `modules/ContainerManager.lua:743`, `:751`, `:771`, `:810`, `settings/Slash.lua:340` | made, deleted, put back, refused in combat | one per container |
| `[Presets]` | `modules/Presets.lua:39` (its helper) | applied, previewed, ended, refused in combat | an event |
| `[Preview]` | `modules/Preview.lua:34`, `:75`, `settings/General.lua:162` | test mode, and its refusals | an event |
| `[Anchor]` | `modules/Anchors.lua:57`, `:389`, `:409`, `:441`, `modules/Anchors_Snap.lua:375`, `:1012`, `modules/FramePicker.lua:79`, `settings/Layout.lua:178`, `:226` | screen fallback, drags, refused picks | on change, or an event |
| `[Filter]` | `modules/Container.lua:390` | spell lists on or off, and why | on change |
| `[Engine]`, `[Style]` | `modules/Container.lua:36`, `modules/Style.lua:413`, `:429`, `modules/Style_Text.lua:576` | an error that was caught, a refused template | once per error |
| `[Fonts]` | `modules/FontPrimer.lua:233`, `:238`, `:283`, `:296`, `:299` | fonts primed or refused, loading times | an event |
| `[Timed]` | `modules/TimedSpells.lua:88`, `:241` | learned, forgotten | an event |
| `[Cfg]` | `settings/OptionsSetup.lua:435` | a page refused in combat | an event |
| `[Init]` | `core/CoreSetup.lua:26`, `core/DebugLogSetup.lua:213` | an event the client refused; the summary | once |
| `[Perf]` | `core/PerfSetup.lua:81` | a capture's report, asked for by the player | on request |

Written by the library through the sinks the addon hands it: `[Debug]`, `[Lifecycle]`, `[Cmd]`, `[Cfg]`, `[Launcher]` and
`[TIMING]`. `docs/debug.md` lists every tag.

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| `state` | the switches, the holds, the apply queue, counts, primed fonts, the last loading screen |
| `profile config` | the profile settings that differ from the defaults |
| `auras` | every aura on the player, target, focus and pet, or that they are unreadable |
| `containers` | per container: identity, flags, filters, the applied plan, settings that differ, a prediction per aura |
| `timing` | the timed opens |
