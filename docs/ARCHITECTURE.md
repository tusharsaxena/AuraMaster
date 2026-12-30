# Architecture — Ka0s Aura Master

The engineer's hub for this addon. Each mandated section summarizes and links out; the detail lives
in the topic docs registered under [Documentation map](#documentation-map) (documentation-§3).

## Overview

Ka0s Aura Master draws player-built aura **containers**. A container is one unit (`player`,
`target`, `focus`, `pet` — `core/Constants.lua:39`), one aura type (`HELPFUL` or `HARMFUL` — `:45`;
the player's temporary weapon enchants are the buff category `weaponEnchants`, schema v5) and one style (`bars`, `icons` or
`text` — `:49`), plus its filters, placement and look. A profile holds any number of them; a fresh
profile is seeded with the Simple preset's three (`NS.PresetData`, `defaults/Presets.lua`; schema v19).
The four-container starter set it replaced, `NS.STARTER_CONTAINERS`, is retired; the headless harness
keeps that set as a test fixture (`tests/starters_fixture.lua`), handed to the first profile each test
environment prepares.

**The design is dictated by one client fact.** On Retail 12.1 an addon cannot read aura data while
auras are secret — combat, encounters, Mythic+ and PvP (`core/Secrets.lua`, `docs/midnight-quirks.md`).
So this addon reads no aura at all. Every container is a Blizzard **AuraContainer**
(`CreateFrame("AuraContainer", nil, anchor, "CustomAuraContainerTemplate")`,
`modules/Container.lua:469`) that registers `UNIT_AURA` for its unit, gathers, sorts, lays out and
animates its buttons in Blizzard's own code. A Text container with Glow on adds `C.TEXT_GLOW_TWINS`
twin engines with the same content, offset around the main and dressed in the glow color
(`modules/Container_Twins.lua`), since no addon code can copy the engine's secret text. The addon's
job is to **declare** what each container shows and **dress** each button the engine creates:

```
settings row ─► NS.SetByPath ─► CONFIG_CHANGED ─► ContainerManager.RequestApply (next frame, coalesced)
   ─► wait while auras are secret or combat lockdown is on
   ─► Container:Apply ─► FilterCompiler.Compile ─► aura groups + candidate filters
   ─► build the engine (new shape) or update it in place (same shape)
   ─► engine creates buttons ─► initializeFrame ─► Style.Element dresses them ─► engine renders
```

There is therefore **no per-aura Lua path while auras are secret**: no timer and no `OnUpdate`
driving a bar. There are two aura-driven Lua paths, both only out of combat with auras readable:
the readable-state timed-spell scan (`modules/TimedSpells.lua`), bracketed `timedScan`, which runs
only while a container shows auras without a duration; and the empty-container prediction
(`modules/EmptyWatch.lua`), bracketed `emptyPass`, which runs only while containers are unlocked and
out of test mode. The full pipeline is in `docs/data-flow.md`.

### Libraries

Everything is vendored under `libs/`: LibStub and CallbackHandler, the Ace3 stack, LibSharedMedia,
the optional LibDataBroker and LibDBIcon, and LibKa0s with sixteen modules bound by name (as measured on 2026-12-25; the table in `docs/module-map.md` → *Libraries* names them), every
one of which degrades to a stub or a fallback when the library is absent. What each library is used for, and
what each LibKa0s setup file publishes: `docs/module-map.md` → *Libraries*.

## Module Map

Five source folders in the TOC's load order — `locales/` → `core/` → `defaults/` → `modules/` →
`settings/` (layout-§1) — 71 authored Lua files under them as measured on 2026-12-13: one locale, 19 core, 8 defaults, 25
modules and 18 settings. The load-bearing positions are annotated at their TOC lines:
`core/MediaSetup.lua` before `core/Constants.lua` (the monospace face), `core/Compat.lua` before
`defaults/` (Categories and CastToAura_Forever ask `ClientKey` and `ForClient` at file load), `core/CoreSetup.lua` before
anything that prints, `core/SkinSetup.lua` after it and before every frame builder (the skin owner registers at file load, skinning-§1), `core/PerfSetup.lua` before every module that takes `NS.Perf` as an upvalue,
`defaults/Categories_Forever.lua` and `defaults/Categories_Retail.lua` before `defaults/Categories.lua` (the two clients' seeds),
`defaults/CastToAura.lua` before `defaults/CastToAura_Forever.lua` (its selector replaces `NS.CastToAura`),
`defaults/Categories.lua` before `defaults/Profile.lua` (the template's category states) and
`defaults/UserCategories.lua` directly after it (the `NS.Categories` upvalue),
`modules/Style_Text.lua` before `modules/Style_TextGlow.lua` (which decorates `NS.Style.Text` at file
load),
`modules/Anchors_Attach.lua` before `modules/Anchors.lua` (which binds `NS.AnchorsAttach` at file load),
`modules/Anchors_SnapRect.lua` after `modules/Anchors_Attach.lua` (it binds `FlowGrowth` at file load) and
before `modules/Anchors_Snap.lua`,
`modules/Anchors_Snap.lua` after all three (it binds `NS.AnchorsAttach`'s pair table and
`NS.AnchorsSnapRect` at file load and extends `Anchors` as `Anchors.Snap`),
`settings/OptionsSetup.lua` before every page file (the composers run at file load),
`settings/GeneralPresets.lua` after it and before `settings/General.lua` (which binds
`NS.RenderPresetsTab` and `NS.PresetsTabLeft` into its page spec at file load), and
`settings/GeneralUserCategories.lua` (read by `settings/GeneralSpells.lua` at file load), then
`settings/GeneralSpells.lua`, then `settings/GeneralDispel.lua` (which reads its bullet constants), all
before `settings/General.lua`, which registers their rows after its own.
The Settings tree's order is the TOC's own registration order: General, then Containers, then Profiles. Filters, Layout, Bars, Icons and Text are sections of the Containers page (#6) with no tree entry; they load after `settings/OptionsSetup.lua` in any order, and the rail's order is `SECTION_ORDER` there.

The engine-facing modules: `modules/FilterCompiler.lua` with `modules/FilterViews.lua` (settings →
groups, pure), `modules/Container.lua` (one main engine) with `modules/Container_Twins.lua` (a glowing
Text container's twin engines, right after it by convention only, resolving its peers at call time),
`modules/ContainerManager.lua` (the registry and
the deferred apply), `modules/Style.lua` with `Style_Border.lua`, `Style_Bars.lua`, `Style_Icons.lua`, `Style_Text.lua`,
`Style_TextGlow.lua` and `modules/TextTemplate.lua`, placement in `modules/Anchors.lua` with
`Anchors_Attach.lua`, `Anchors_Snap.lua` and `Anchors_SnapRect.lua`,
`modules/EmptyWatch.lua`, `modules/FontPrimer.lua` and `modules/Preview.lua` (the session-only test
mode). How they place, attach, preview, unlock and drag a container: `docs/data-flow.md` →
[*Placement, preview and drag in brief*](data-flow.md#placement-preview-and-drag-in-brief).

Five presets seed and restack a profile's containers (`defaults/Presets.lua`, `settings/GeneralPresets.lua`,
`settings/PresetPicker.lua`), and the addon serves Retail and WoW Forever from one codebase, asking the
client only in `core/Compat.lua` (clients-§3). Every non-vendored file, its responsibility, the full load
order, the presets and the per-client feature table (clients-§4): `docs/module-map.md`.

## Settings Schema

`NS.Schema` holds **324** rows (as measured on 2026-12-28) across seven pages (General 32, Containers 5, Filters 57, Layout 41,
Bars 89, Icons 50, Text 50), plus one runtime row per user category. It drives the panel,
`/am list|get|set|reset` and the resets through one write seam, `NS.SetByPath`.

- **Containers registry** (architecture-§5): keys `containers`, `containerOrder`, `nextContainerId`,
  `seeded`; writer `modules/ContainerManager.lua` (with `Database.NewContainerData`); load pass
  `Database.PrepareProfile`.
- **User spell categories registry:** keys `userCategories`, `userCategoryOrder`; writer
  `defaults/UserCategories.lua`; load pass `Cat.SyncUserCategories`.
- **Named non-setting state:** `global.timedSpells` (owner `modules/TimedSpells.lua`; writers
  `TS.Scan`, `TS.Forget`), `AuraMasterPerfDB` (owner `core/PerfSetup.lua`; writer the library's
  `P.Save`) and `global.minimap.minimapPos` (owner `core/LauncherSetup.lua`; writer LibDBIcon-1.0).

Every row rule and carve-out, each registry's surfaces and every writer: `docs/schema.md` →
*Settings schema, registries and named non-setting state*.

## Locale routing, and its one exemption

Every user-visible string routes through `NS.L`, keyed by its English text (localization-§2), and
`tests/test_locale.lua` fails on a routed string with no `enUS` line and on an `enUS` line nothing
routes. The one exemption is a user category's name, enforced at the draw by `Cat.LabelOf`. The
rule and its guard: `docs/common-tasks.md` → *Locale routing, and its one exemption*.

## Filter priority

`modules/FilterCompiler.lua` ranks, highest first: the whitelist shows, the blacklist hides, a
category set to Show shows, categories all set to Hide hide, and an aura in no category shows.
`FC.ExplainSpell` answers the same question for one spell id. The rank table, how it compiles to
aura groups and the retired `onlyShown` toggle: `docs/data-flow.md` → *Filter priority*.

Every group carries three views: ids, blizzard and every (`group.views`). Where Blizzard applies
spell ids to the container's unit and aura type, the engine holds the ids view, exactly as compiled. Where it does not (debuffs on the player or
the pet always; buffs on a target or focus you cannot assist, and debuffs on one you can), it holds
the view the container's Situations setting picks (`filter.situations`): the every view, every aura
passing the base and in no Hidden Blizzard, Dispel or Who cast it category, once, through the
trailing remainder slot (the default), or the blizzard view (`modules/FilterViews.lua`), where spell
categories, Uncategorized, the Overrides lists and the catch-all match nothing and only the Blizzard
categories set to Show draw, each aura once. Player and pet debuffs follow the Players setting; a
target or focus follows Players or NPCs by `NS.Compat.IsPlayerUnit`, the stricter setting when that
is not knowable. `FC.IdsMode`, `NS.Compat.IdsApply` and the setting choose the view
(`ContainerClass:ResolveView`), and `ContainerClass:ApplyView` switches a live engine on a swap, a
reaction change or a Situations write, in combat too. The Filters section says so in its orange
warning and in a NOTE on Categories and Overrides that points to its last tab, **Situations**, which
holds, first, on a target or focus container the Unit type gate (`filter.unitFilter`: NPCs or players
by `NS.Compat.IsPlayerUnit`, friendly, neutral or hostile by `NS.Compat.UnitReactionKind`; filter
situations S6), then the setting (the dropdowns its `FC.IdsMode` calls for) and the six zone
checkboxes (`filter.zones`, the gate in `ContainerClass:ShouldShow`). Blizzard's predicate and the switch:
`docs/midnight-quirks.md` → *Spell-id filters apply only where Blizzard's predicate allows them*.

## Message Bus

A closed bus on AceEvent messages (`core/Bus.lua`, architecture-§4). Every receiver subscribes on its
own target from `NS.NewBusTarget()`, so no two receivers can clobber each other. The catalog below
is declared through `LibKa0s-Bus-1.0`'s `Catalog`, which validates the four wire names at load and
hands back a strict copy: a mistyped `NS.MSG` key raises at the call site, for a publisher as well
as a subscriber. Without the library the same table is used plain, and a mistyped key reads nil
(the one thing a degraded install loses here). `NS.NewBusTarget()` stays this addon's own untracked
factory, not the major's stand-down record: every receiver stands down in its own module (issue #20). There is
deliberately **no aura-data message**: the engine owns `UNIT_AURA` and nothing here reads an aura to
pass on.

| Message | Sender | Payload | Consumers |
|---|---|---|---|
| `Ka0s_AuraMaster_ContainersChanged` (`NS.MSG.CONTAINERS_CHANGED`) | `modules/ContainerManager.lua` — create, delete, rename, duplicate, profile change (copy-from and reset positions are settings writes, announced by `CONFIG_CHANGED`) | none | `settings/OptionsSetup.lua:495` — `NS.RequestPanelRefresh`, a coalesced panel re-render (every banner lists containers); `modules/TimedSpells.lua:204` — `TS.Sync`, which starts or stops the timed-spell scan (a container added or removed can change whether any needs it) |
| `Ka0s_AuraMaster_ConfigChanged` (`NS.MSG.CONFIG_CHANGED`) | `settings/Schema.lua:637` — the write seam, once per write; never for a session row | `{ section, containerId, path }`; `containerId` nil for an addon-wide row, `path` the row written | `modules/ContainerManager.lua:1027` — first `FontPrimer.PrimeAll` (a new font is drawn before anything is applied in it), then by the row's `effect`: `"visibility"` (the master enable, visibility, lock and alpha, a container's enable, its six `filter.zones` rows and its two `filter.unitFilter` rows) runs `ApplyVisibility()` at once, `"none"` queues nothing, `"view"` (the two `filter.situations` rows) runs `CM.ApplyViews` for that container at once, in combat too and never held, otherwise `RequestApply(containerId)` (nil re-applies all), a write to a flow or attachment path also re-applies every container following that one (`Anchors.Followers`), and a write to a container's attach points, mode or target also re-applies the container it attaches to (`requestParents`); `modules/TimedSpells.lua:203` — `TS.Sync`, the same re-sync (a filter write can change whether any container needs the scan) |
| `Ka0s_AuraMaster_VisibilityChanged` (`NS.MSG.VISIBILITY_CHANGED`) | `core/AuraMaster.lua` — entering the world, combat start and end; `modules/Preview.lua` — `Preview.SetTestMode`, when test mode switches on or off | none | `modules/ContainerManager.lua:1040` — `ApplyVisibility()` over every container |
| `Ka0s_AuraMaster_TimedSpellsChanged` (`NS.MSG.TIMED_SPELLS_CHANGED`) | `modules/TimedSpells.lua` — a scan learned timed spells, or `/am forgettimed` emptied the set | none from a scan; `{ byPlayer = true }` from `/am forgettimed` | `modules/ContainerManager.lua` `CM.Init` — `RequestApply(nil, system)` over every container (their excluded ids moved); a scan's request is the addon's own, so a deferral of it prints no notice |

Four messages, the four rows above (as measured on 2026-12-08), well under the more-than-ten trigger for a separate `message-bus.md`.

## Slash Commands

`/am` with `/auramaster` as the long alias, dispatched by `LibKa0s-Slash-1.0` over the addon's own
ordered `NS.COMMANDS` (`settings/Slash.lua:39`). Twenty-seven verbs as measured on 2026-12-08, each named in
`docs/slash-dispatch.md` → *The verbs*; `options` is an alias of `config`. A bare `/am` runs `config`, opening the settings panel on its landing page (slash-commands-§4); `/am
help` prints the list. `enable` and `disable` write the Master controls Enable row's own path, and the
dispatcher is never torn down, so while the addon is disabled the eleven feature verbs (as measured on 2026-12-08) refuse on one
tagged line naming `/am enable` and every other verb keeps answering (slash-commands-§2). The command
table, the test mode's verb and strip, the disabled surface, dispatch, the host verbs, the
container-relative paths and the degraded path: `docs/slash-dispatch.md`.

## Launcher

One LibDataBroker `launcher` object, built by `core/LauncherSetup.lua` through `LibKa0s-Launcher-1.0`
and registered with LibDBIcon under the folder name (launcher-§1). Left click opens the settings
panel; right click opens the library's context menu with three checkboxes, *Enabled*, *Locked* and
*Test mode*, each wired to the same `NS.Slash` handler its verb runs (launcher-§2, LibKa0s-Launcher
minor 4; no *Show window*, as the addon has no primary window), then two buttons, *Open settings*
and *Open skin selector* (the descriptor's `openSkinPicker`, which runs `NS.RunSkinVerb`, what
`/am skin` runs; LibKa0s-Launcher minor 6, SF-F2). While disabled, *Locked*, *Test mode* and *Open
skin selector* are grayed. The Minimap button row stores LibDBIcon's own `global.minimap.hide`. The hover
tooltip is the library's (enabled, locked and test-mode status and the fixed click hints, drawn
while disabled too); the descriptor only answers its questions. Both broker libraries are
optional. The full table and the reasons:
`docs/settings-panel.md` → *Launcher*.

## Event Subscriptions

| Event | Registered by | Handler → effect |
|---|---|---|
| `PLAYER_ENTERING_WORLD` | `core/AuraMaster.lua:64` (AceEvent, through `NS.SafeRegisterEvent`) | `OnEnterWorld` → `VISIBILITY_CHANGED`, `ContainerManager.FlushPending`, `FontPrimer.OnEnterWorld` (notes the time: the loading screen is still up; the primer's anchor only on a client that refused `LOADING_SCREEN_DISABLED`) |
| `LOADING_SCREEN_DISABLED` | `core/AuraMaster.lua:66` | `OnLoadingScreenEnd` → `FontPrimer.OnLoadingScreenEnd` (the loading screen's real end: arms the primer's world hide and refresh), then `CM.RequestEnchantReset("world")`: the weapon-enchant reset, 1.75 s later, whatever the primer did (SP-AMX-01) |
| `PLAYER_REGEN_DISABLED` | `core/AuraMaster.lua:67` | `OnCombatChanged` → `VISIBILITY_CHANGED` |
| `PLAYER_REGEN_ENABLED` | `core/AuraMaster.lua:68` | `OnCombatChanged` → `VISIBILITY_CHANGED`, `FlushPending`, `ReapplyStaleClass`, `BlizzardFrames.Apply`, `Anchors.ResolvePending` (a frame that appeared during combat) |
| `PLAYER_TARGET_CHANGED`, `PLAYER_FOCUS_CHANGED` | `core/AuraMaster.lua:69-70` | `OnUnitSwap` → `CM.ApplyViews` (each container on that unit switched to the view of its plan the new unit's reaction picks, spell-list views V2) → `RefreshUnit` → the engine's `UpdateAllAuras` → `CM.ApplyUnitGate` (the visibility pass of each container on that unit whose Unit type answer moved, filter situations S6) (bucket `unitSwap`); re-applies the class-colored containers of that unit when the new unit's class differs, or marks them stale, silently, while an apply must wait |
| `UNIT_PET` | `core/AuraMaster.lua:71` | `OnUnitPet` (player only) → `RefreshUnit("pet")` (bucket `unitSwap`); re-applies the class-colored pet containers when the pet's class differs, or marks them stale while an apply must wait |
| `ADDON_LOADED` | `core/AuraMaster.lua:72` | `OnAddonLoaded` → `Anchors.ResolvePending` (frame-attached containers) |
| `ADDON_RESTRICTION_STATE_CHANGED` | `core/AuraMaster.lua:74` | `OnRestrictionChanged` → `FlushPending`, `ReapplyStaleClass` (a deferred apply runs when secrecy lifts) |
| `ITEM_DATA_LOAD_RESULT`, `GET_ITEM_INFO_RECEIVED` | `core/AuraMaster.lua:77-78` | `OnItemDataLoaded` → `CM.OnWeaponItemData`: the item equipped in slot 16 or 17, loaded successfully, arms the weapon-enchant reset 0.5 s later. One debounced `C_Timer` serves both triggers and keeps the later deadline; when it fires, `CM.ResetEnchants` turns each live engine with enchant frames off and on again (`ContainerClass:ResetEnchants`), so the weapon names are drawn afresh (`docs/midnight-quirks.md` → *Weapon enchants*). `CM.StopListening` cancels it |
| `ZONE_CHANGED_NEW_AREA` | `core/AuraMaster.lua:81` | `OnZoneChanged` → `VISIBILITY_CHANGED`: a border crossing into another kind of place with no loading screen re-runs the visibility pass, whose zone gate (`ContainerClass:ShouldShow`, filter situations S3) reads `NS.Compat.InstanceType()` on every pass. Untraced |
| `UNIT_AURA` for `player` and `pet` | `modules/TimedSpells.lua` — the module's one private frame, `TS.unitFrame` (events-frames-taint-§1's carve-out: the vendored AceEvent has no `RegisterUnitEvent`), through `NS.SafeRegisterUnitEvent`; built once and reused, registered only while a container uses "without a duration", the addon is not suspended, and auras are readable (no combat lockdown, not secret), and unregistered by hand in `TS.Stop` | the frame's one `OnEvent` → `onUnitAura`: the client delivers only `player` and `pet`; the handler still proves the unit a safe key and compares it (defense in depth), then schedules a scan 0.5 s later (bucket `timedScan`). A scan that comes due after the gate closed is dropped too |
| `UNIT_AURA` for `player` and `pet`, and for `target` and `focus` | `modules/EmptyWatch.lua` — its two private frames, `EW.unitFrames[1]` (player, pet) and `[2]` (target, focus), the same carve-out, each filtering `UNIT_AURA` and nothing else, through `NS.SafeRegisterUnitEvent`; built once and reused, each registered only while a shown container on its units is unlocked and out of test mode, the addon is not suspended, combat has not started and auras are readable, and unregistered by hand in `EW.Stop` | the frames' one `OnEvent` only marks a pass due: one pass 0.2 s later (bucket `emptyPass`) re-predicts every watched container and re-runs the visibility pass of any whose answer changed |
| `PLAYER_TARGET_CHANGED`, `PLAYER_FOCUS_CHANGED` | `modules/EmptyWatch.lua` (AceEvent, on its own target) — while its target and focus frame is registered | `CM.ApplyViews(unit)` first (AceEvent runs this and `OnUnitSwap` in no set order, so the prediction never reads the old unit's view; a no-op when the view is already right), then the pass run at once, not 0.2 s later, folding in one already due: the engine redraws for the new unit in the same frame, so a follower hung from a parent that just emptied would otherwise sit on the engine's 1x1 rect for the delay |
| `UNIT_PET`, `UNIT_INVENTORY_CHANGED` | `modules/EmptyWatch.lua` (AceEvent, on its own target) — while its player and pet frame is registered | the same pass marked due, for the `player` unit only |
| `UNIT_FACTION`, `UNIT_FLAGS` for `target` and `focus` | `modules/ContainerManager.lua:981` — the module's one private frame, `CM.viewFrame` (the same carve-out), through `NS.SafeRegisterUnitEvent`; built once, hidden and reused, opened by `CM.StartListening` and unregistered by hand in `CM.StopListening` | `onViewEvent`: proves the unit a safe key, then `CM.ApplyViews(unit)`: a reaction change without a swap (a duel, mind control, an NPC turning hostile) switches the view; the two setters redraw, so no refresh follows; then `CM.ApplyUnitGate(unit)` re-runs the visibility pass of each container whose Unit type answer moved (filter situations S6). Combat-legal, never held. When a view moved, `EW.OnViewsMoved` re-predicts at once (gated on unlocked, out of combat and auras readable), so the empty prediction follows the engine |
| `UNIT_FACTION`, `UNIT_FLAGS` for `player` | `modules/ContainerManager.lua` — a second private frame, `CM.viewPlayerFrame`, built, opened and closed with `CM.viewFrame` (`RegisterUnitEvent` takes two units, and a second call replaces the first) | `onPlayerViewEvent`: proves the unit a safe key, then `CM.ApplyViews` for `target` and for `focus`, quietly, and one `EW.OnViewsMoved` if either moved: the player's own side changing (mind control) moves whether a target or focus can be assisted with no event for that unit (SV-05); then `CM.ApplyUnitGate` for `target` and for `focus`, since the same change moves their reaction to you |
| `PLAYER_REGEN_DISABLED`, `PLAYER_REGEN_ENABLED`, `ADDON_RESTRICTION_STATE_CHANGED` | `modules/TimedSpells.lua` (AceEvent, on its own target) — while a container uses "without a duration" and the addon is not suspended | `syncAuraListen`: `PLAYER_REGEN_DISABLED` closes the readable gate by itself (it fires before combat lockdown begins); the other two re-check it, dropping or restoring `UNIT_AURA`; reopening schedules one scan |
| AceDB `OnProfileChanged` / `OnProfileCopied` / `OnProfileReset` | `core/Database.lua:295-298` | `NS.OnProfileChanged` / `NS.OnProfileCopied` / `NS.OnProfileReset` → re-prepare the registry, trace the event once in its own words (a switch `[Profile] changed -> X`; a copy or a reset one `[Set]` line, debug-logging-§10), rebuild, re-render |
| AceDB `OnProfileShutdown` | `core/Database.lua:301` | `NS.OnProfileShutdown` → `NS.HidePresetPicker`, before a switch, while the profile being left is still the active one: the picker's lock goes back into that profile through the seam. No rebuild |
| AceDB `OnDatabaseShutdown` (`PLAYER_LOGOUT`, a `/reload` too) | `core/Database.lua:303` | `NS.OnDatabaseShutdown` → `NS.HidePresetPicker`, before the defaults are stripped and SavedVariables written: the lock the picker found (held only in the session) is saved, the window unmarked. No rebuild |

Each container's own `UNIT_AURA` belongs to its engine, and to each twin engine of a glowing Text
container, which takes the same `SetUnit` (`modules/Container.lua:463`); none of it is addon code.
The twelve `core/AuraMaster.lua` registrations are one module-level list, `LIFECYCLE_EVENTS`, which
`RegisterLifecycleEvents` and `UnregisterLifecycleEvents` both walk, so the stand-down and the
stand-up remove and restore the same list. With logging on, the world-entry, loading-screen, combat
and restriction handlers each write one `[Event]` line before acting (`traceEvent`,
`core/AuraMaster.lua:105`; `docs/debug.md` -> *The event trace*); the unit swaps, `ADDON_LOADED`,
the two item events and `ZONE_CHANGED_NEW_AREA` (a border crossing, which fires on every zone
border) do not. The weapon-enchant reset writes one `[Apply]` line when it fires.

The font primer (`modules/FontPrimer.lua`) registers no event of its own. It runs from
`CM.StartListening` (the login's `CM.Init` and every stand-up, before the first build), from the
`CONFIG_CHANGED` handler before the apply is requested, and from `CM.Announce` before a profile
switch or a registry change is built. A priming that drew a new font arms two `C_Timer` handles, the
1 s hide and the 0.5 s follow-up refresh; `CM.StopListening` cancels both through `FontPrimer.Stop`.
A priming before the first loading screen ends arms neither. The client fires
`PLAYER_ENTERING_WORLD` while the loading screen is still up and `LOADING_SCREEN_DISABLED` when it
ends, so `addon:OnLoadingScreenEnd` calls `FontPrimer.OnLoadingScreenEnd`, which first runs a
priming pass (a font the client refused under the loading screen is tried again, FP-07) and then arms
them at 2 s and 1.5 s when anything was primed since the last loading screen. `FontPrimer.OnEnterWorld` only notes
the time for the report's gap line, and arms them itself only on a client that refused
`LOADING_SCREEN_DISABLED`.

**Frame-paced work** (performance-§13; the 2026-12-19 perf audit's fixes, `docs/performance.md`).
Four things that used to land in one frame are spread over frames, and none of them runs in the
login, world-entry or combat-end frame:

- *Test mode's placeholders.* A visibility or apply pass opens `Preview.BeginPass` and closes
  `Preview.EndPass`. Inside it `Preview.Show` dresses up to `Preview.SYNC_SLICE` placeholders and
  `Preview.SYNC_CONTAINERS` containers inline and queues the rest (a queued container counts as
  previewing for its strips, which measure its placed extent), which a `LibKa0s-Stepper-1.0` stepper dresses `Preview.STEP_SLICE` a frame
  (a large FULL set split across frames). The stepper pauses in combat; a stand-down cancels it
  (`Preview.CancelFill`).
- *The placeholder pools.* `CM.Init` ends with `Preview.QueueWarm`, the Stepper library's
  `WhenIdle`: about 5 s after the world entry, never in combat, the current style's pools are built
  in steps and released, so the first `/am test` acquires rather than creates. The library's own
  idle frame registers `PLAYER_ENTERING_WORLD` once and unregisters it on the first one; that frame
  is the library's, not one of the rows above.
- *A preset write.* `Presets` writes through `CM.Batch`, which holds every `CM.Announce` made inside
  it and makes one at the end: one sync, one font priming, one `CONTAINERS_CHANGED`. The picker
  shows LibKa0s-Widgets' loading line while `CM.Busy` or `Preview.Filling` holds, and folds a pick
  less than 0.35 s after the last pick into one trailing preview of the latest (the first pick of a
  burst previews at once).
- *The apply pass.* `CM.FlushPending` applies `CM.APPLY_SLICE` containers a frame, in registry
  order, once a pass starts owing more than `CM.APPLY_WHOLE`; the rest stay pending for the queue's
  own next frame, under the same holds (combat, secrecy, the stand-down). The startup build stays
  whole.

**Every registration goes through one helper** (events-frames-taint-§1): `NS.SafeRegisterEvent`, which
is `LibKa0s-Core-1.0`'s `SafeRegisterEvent`, published by `core/CoreSetup.lua`. That covers every row
above and the stand-down's pending `PLAYER_REGEN_ENABLED`, except the unit frames' `UNIT_AURA` (TimedSpells' one, EmptyWatch's two) and ContainerManager's two `UNIT_FACTION` / `UNIT_FLAGS` frames, which
go through its unit-event twin, `NS.SafeRegisterUnitEvent`. A name the client does not know costs only
itself: the rest of the block still registers, and the name is appended once to `NS.RejectedEvents`.
Where a player sees it: the `[Init]` line that `/am debug` writes adds `rejected events: A, B` when
the list is not empty (`core/DebugLogSetup.lua`), and a name refused while logging is on is traced as
`[Init] event <NAME> rejected by this client` when it happens. What a refused name costs is written
up in `docs/midnight-quirks.md` ("An unknown event name raises").

**Every row in this table is gone while the addon is stood down** — unregistered, not gated. The one
exception is `PLAYER_REGEN_ENABLED`, which a stand-down that combat refused re-registers on its own
handler until the combat-restricted half finishes; see below.

## The disabled state

Disabled means not running (slash-commands-§7). One `LibKa0s-Lifecycle-1.0` latch holds two named
holds, `disabled` (persisted) and `perf` (session-only). Standing down unregisters the lifecycle
events and every module's subscriptions and timers, turns every container off and hands Blizzard's
frames back, finishing the combat-restricted half on `PLAYER_REGEN_ENABLED`; standing up rebuilds
from current state. What stands down, what survives and the library-absent path:
`docs/data-flow.md` → *The disabled state*.

## Skins, frame layering and tooltip placement

Every surface paints through the `LibKa0s-Skin-1.0` facade with this addon as its owner, registered
at file load by `core/SkinSetup.lua` (skinning-§1 to §3); one layers table, `NS.Constants.LAYERS`
in `core/Constants.lua`, names every strata and level band the addon writes (frame-layering-§1 to
§5); and the addon places no tooltip itself: the drag strip's are the library's and the auras' are
the client's (standalone-windows *Tooltip placement*). The seam, the borders, the tiers and every
tooltip site: `docs/appearance.md`.

Every aura icon is game icon art and is cropped through the library (skinning-§11, LibKa0s
v1.138.0): `NS.CropIcon`, `NS.IconFloor` and `NS.ICON_CROP`, bound in `core/CoreSetup.lua` to
`LibKa0s-Core-1.0`'s `CropIcon`, `IconFloor` and `ICON_CROP` (0.08), with the same shapes for a
degraded install. The player's Icon zoom (`bars.iconZoom`, `text.iconZoom`, `icons.zoom`) is floored at
the crop when it draws (`Style.LayoutIcon`, `modules/Style_Icons.lua`'s `layoutIcon`), never when it
is saved, so a stored value below 0.08 draws at 0.08 and the sliders start there. The Icons style's
aspect crop is taken inside it through `CropIcon`'s sub-rect. The addon writes no crop number and no
`|T` icon markup of its own.

## Taint Notes

No secure template of our own: the only protected machinery is Blizzard's aura engine, and each
container's anchor opts in through `DisableUntrustedLayoutScriptsTemplate`. No structural work runs
while auras are secret or under combat lockdown (`ContainerManager.MustDefer`); visibility in combat
goes through the engine's `SetEnabled`, and so does the weapon-enchant reset (off, then on, only for
an engine that should be on); protected opens and frame-creating verbs are refused in
combat, and a teardown under lockdown is parked; every engine binding is `pcall`-guarded; no border
reads a secret size; and secret values never reach a string operation. The font primer's frame hangs
from `UIParent`, outside every anchor, and its one engine call, a follow-up `UpdateAllAuras`, is not
protected and skips a disabled engine. Each anchor's fader (`ContainerClass:AnchorFader`) is secure:
it fades in only, hides at once and does nothing in combat. Every rule and the code that
keeps it: `docs/midnight-quirks.md` → *Taint notes*.

## Known Limitations

Units stop at player, target, focus and pet. Nothing structural happens while auras are secret or
under lockdown, so settings changes, teardown and class colors wait for it to lift. The engine bounds
what a Text line can do, which spell-id filters it honors, and when a non-Solid border redraws. A
handful of user-category trade-offs were accepted by the owner. A font a media addon registers
after login is not primed until the next settings change or `/reload`. A container on a named frame
cannot be dragged, and an attached one whose position reads secret jumps to the cursor when its drag
starts. A Text line's glow costs `C.TEXT_GLOW_TWINS` twin engines, each with its own `UNIT_AURA`
work; a twin could break a sort tie differently from its main, runs its loop a few frames out of
phase, and under a hand-set Width its ring and paired shadow are clipped at its own box.
On WoW Forever the spell lists are derived offline from the game's data until combat logs
confirm them (#26), the token and flag categories are unmeasured until the smoke run, and a profile
does not carry over from the other client. A preset's Player debuffs (all) shares its column with
the focus and far stacks, so a heavy debuff load can grow it into the focus stack in play, and in
Icons its row follows Player buffs (all)'s off that column; the target column meets the call-out
block on 16:9 and narrower screens; Advanced (Bars)'s target stack runs off the top of a 768-tall
screen in test mode; every preset's call-out block starts at the preset picker's top and runs
behind it, as the owner accepted; tall unit frames or action bars can reach the side stacks' base;
on a 768-tall 5:4 screen Player debuffs (all)'s Icons drag strip reaches the call-out block; and on
a 768-tall screen, while unlocked, other containers sit within snap range of the focus stack. The
account's preset-picker latch lives in that account's SavedVariables, so each WoW account, and each
client, sees the picker once. Add mode's containers repeat the preset's
numbers beside the player's own.
Another Ka0s addon's skin picker can show over the preset picker, on the same spot. Every
limitation, its cause and any ruling: `docs/known-limitations.md`.

## Documentation map

Every `.md` under `docs/` appears in exactly one table below (documentation-§3). Frozen and
generated directories are named once and never enumerated: `docs/audits/`, `docs/reviews/`,
`docs/automated-tests/<run>/`, `docs/perf-analysis/<run>/`, `docs/revendor/<date>-v<tag>/` (a
span bundle is `<date>-v<A>-v<B>/`, and the one untagged bundle is `docs/revendor/2026-09-12/`),
`docs/superpowers/`, `docs/test-sim/<date>/` (the test and sim mode re-looks of `/dev-copilot:wow-test-sim-mode-data`, whose `04_PLAN.md` ledger alone moves after approval), `docs/settings-rework/<date>/` (the settings reworks, whose command `/dev-copilot:wow-settings` has replaced). The kit's prose gate skips both stores since kit revision 73. `docs/settings/<date>/` holds the settings reviews of `/dev-copilot:wow-settings` (coverage, layout and words), whose `04_PLAN.md` alone moves after the rulings. `docs/pre-release-checklist/<date>/` holds the records of `/dev-copilot:wow-release-checklist`, one bundle a day, frozen once a release tag carries it. `docs/debug-coverage/<date>/` holds the debug coverage checks of `/dev-copilot:wow-debug-coverage`, whose `04_PLAN.md` alone moves after the rulings. A new spec and plan pair in `docs/superpowers/` takes the documentation-§3 shape,
`specs/<date>-<topic>-design.md` and `plans/<date>-<topic>.md`, with research under `research/`;
the files added before 2026-12-08 that break it keep their names, as renaming them is forbidden.

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `scope.md` | What the addon does, and what it deliberately does not |
| `module-map.md` | Every non-vendored file, its one-line responsibility, and the TOC load order and why; the presets; the per-client feature table (clients-§4); the vendored libraries and what each is used for |
| `schema.md` | The profile and global SavedVariables shape, the container template, every default, the migration path; the settings schema's rules, both structural registries and the named non-setting state |
| `settings-panel.md` | The `Page \| Tabs \| Covers` table, the page → tab → row tree, per-option behavior and schema keys; the launcher |
| `data-flow.md` | Settings → filter plan → aura groups → the engine renders; the filter priority; lifecycle, deferral and the disabled state |
| `common-tasks.md` | Recipes for the changes made most often here, naming real files; the locale-routing rule and its one exemption |

### Conditional (documentation-§3, Tier 2)

| Doc | Status | Trigger |
|---|---|---|
| `perf-analysis/README.md` | Present | The performance harness is wired (`core/PerfSetup.lua`) |
| `slash-dispatch.md` | Present | 27 commands in `NS.COMMANDS` (as measured on 2026-12-08), over the eight-or-more threshold |
| `midnight-quirks.md` | Present | Clients includes Retail (documentation-§3, client-quirks-§1): the vendored `client-quirks` catalog block, then the addon's own client-version workarounds: 12.1 aura secrecy and the aura container engine, and the taint notes that follow from them |
| `forever-quirks.md` | Present | Clients includes Forever (`Retail · Forever`; documentation-§3, forever-quirks-§1): the vendored `forever-quirks` catalog block, then the addon's own WoW Forever section, which is empty |
| `forever-probes.md` | Present | Clients includes Forever and the port carries unanswered probes (documentation-§3, forever-quirks-§1): P1 to P5, whether each Blizzard token and aura flag category ever matches on WoW Forever (FOREVER-6 to FOREVER-10) |
| `compat-layer.md` | Present | 29 shims in `core/Compat.lua` (as measured on 2026-12-16; shim 15 is retired), over the three-or-more threshold |
| `message-bus.md` | Not applicable | 4 messages in `NS.MSG` (as measured on 2026-12-08); the trigger is more than ten. The table lives in `## Message Bus` above |
| `profiles.md` | Present | AceDB profiles are user-visible: the Profiles sub-page is a profile control in the options UI |
| `debug.md` | Present | `/am diagnostics` (or `/am debug diagnostics`), the diagnostic report `modules/Diagnostics.lua` writes to the console |
| `known-limitations.md` | Present | `## Known Limitations` passed roughly 60 lines (documentation-§3's spill rule): every known limitation, what the player sees, why the client or the engine forces it, and the owner's ruling where one was made; the hub keeps a summary |
| `taint.md` | Not applicable | `## Taint Notes` is 14 lines, under the roughly-60-line trigger; the rules and the code that keeps each live in `docs/midnight-quirks.md` → *Taint notes* |

### Verification and record (documentation-§3)

| Doc | Covers |
|---|---|
| `testing.md` | How to run the harness and lint; the green commit gate; suite order and `--jobs`; the four suites and their checkpoints |
| `smoke-tests.md` | The in-game smoke-test suite |
| `test-cases.md` | The generated case inventory (authoritative pass count) |
| `performance.md` | The addon performance page |
| `automated-tests/README.md` | What the automated-test record is and how to produce it |
| `automated-tests/RESULTS.md` | One row per run; generated by the runner, never hand-edited apart from the watch list's `Disposition` column (automated-tests-§4) |

### Addon-specific (documentation-§3, Tier 3)

| Doc | Covers |
|---|---|
| `appearance.md` | The skin seam and borders, the frame layering tiers, and every tooltip site and who places it |
| `curseforge.json` | The CurseForge-only project settings (categories, flags, relations, logo hash) that `/dev-copilot:wow-update-curseforge-project` manages; absent keys are unmanaged |
| `validate-seeds.md` | The seed-validation contract `/dev-copilot:wow-validate-seeds AuraMaster <retail\|forever>` runs: each client's tools, files, ruling precedent, steps and gate |
| `spell-research/` | Frozen per-build derivation bundles written by `tools/spell-research/research.py`, with `tools/spell-research/retail.py` (the Retail re-validation) or, for WoW Forever, `tools/spell-research/forever.py`; the dated bundles are not enumerated |

## Documented deviations

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| `options-ui-§17` | The "One resolver" clause: a unit-scoped container caches another unit's class. Each apply snapshots it (`ContainerClass:SnapshotClass` / `ResolveUnitClass`) and `Style.Color` paints from that snapshot, so after a target, focus or pet swap while auras are secret or under combat lockdown the container keeps the previous unit's class until it re-applies. Under lockdown alone (open world, auras readable) `ReapplyStaleClass` catches up on `PLAYER_REGEN_ENABLED`; while auras are secret it catches up when the restriction lifts (`ADDON_RESTRICTION_STATE_CHANGED`) | While auras are secret a re-dress is impossible: the engine dresses buttons in initializeFrame and forbids restyling them (DenyTaintedAccessWhenAurasAreSecret). Under combat lockdown alone, with auras readable, the wait is the addon's choice: `ContainerManager.MustDefer` holds every apply until combat ends, because an apply re-places the anchor and may retire and rebuild the engine, structural work that events-frames-taint-§2 keeps out of combat. Conforming there would take a second, restyle-only path that runs in combat beside the deferred apply, only to repaint a swatch that `ReapplyStaleClass` corrects on `PLAYER_REGEN_ENABLED`; audit docs/audits/2026-09-11 AM-03. Ratified by the owner 2026-09-12. | 2026-09-12 | The secret-auras half ends when the aura engine offers a class-color binding it resolves per button itself, or addon restyling of engine buttons becomes legal while auras are secret; the lockdown-only half ends when a restyle-only path may run under combat lockdown (`ContainerManager.MustDefer` stops holding a class-only re-dress). The row is retired when both halves have ended |
| `frame-layering-§3` | Two levels are counted from a sibling, not the parent. The mouse blocker sits `LAYERS.LEVEL.BLOCKER` under the engine's current level (`ContainerClass:ApplyBlocker`). Each text-glow twin sits `GLOW_GAP` under the main engine, and its holder `GLOW_HOLDER` under that (`modules/Container_Twins.lua`). With `L = 5` a holder sits below the anchor. | A later `layout.level` raises the anchor, but the engine does not follow it, so only the engine's own current level keeps the blocker under it. The twins must sit under the main's whole text-and-icon stack, which is a fixed gap below the main and not a band over the anchor. The holders carry glow copies only. | 2026-10-24, the owner accepted AUR-Z10 (the frame-layering run, item 030). The values are unchanged and named in `NS.Constants.LAYERS`. | The engine follows its anchor's level, or the glow stops using twin engines. |
| `skinning-§9` (*Every option default follows the skin*) | Container color defaults sit off the skin: `text.glowColorFromSkin` (SF-AM-1, U-10); a bar's background and border color (SF-AM-2); a bar's fill color, the Text font color, and the icon border color on icons, beside a bar and beside a text line (SF-AM-3). | The owner's smoke ruling of 2026-11-01, restored by the owner on 2026-11-22 over R-2, U-8 and U-9: blue bars on a dark background with dark borders in every skin (WoW Forever's `bar.fill` is brown). The R-2 pass of 2026-11-20 retired this row and migrated profiles (schema v21); v21 is retired and v22 takes its writes back. v17 and v22 cannot tell the addon's write from a player's tick beside the same color, and move both. | 2026-11-22 | The owner names these colors. A collection-wide follow-the-skin rule, sweep or audit is not a trigger |
| standalone-windows, *Fading in and out*; preview-mode's fade bullet | Test mode's placeholders fade in but hide AT ONCE when the mode ends (`Preview.Hide` finishes the holder's fade and hides it; TS2-1 of `docs/test-sim/2026-12-16/`) | The same visibility pass that ends the preview re-enables the live aura engine (`ContainerClass:ApplyVisibility`), so a fade-out would draw the placeholders over the real auras replacing them; the display itself is not hiding, its content changes back to live. The shape the rule's secure carve-out gives a display on the engine's ancestry (in only, hide at once) | 2026-12-16, the test/sim re-look's call, under the owner's pre-release approval | A fader API that can hold the engine's re-enable until a fade-out ends |
| `documentation-§6` (*Citing the repo's own code*, SHOULD, v2.102.x) | The live docs cite this repo's own code as `path:N[-M]` (144 citations, as measured on 2026-11-15), not `path` plus a symbol or heading | `tests/test_docs.lua` already enforces what the rule is for: every `path:N` citation in `docs/*.md`, `DEPENDENCIES.md` and `README.md` must resolve to an existing file and a code line inside it, and must sit within 3 lines of a name its own sentence gives in backticks, so a line that moves under a citation turns the suite red instead of rotting silently. Owner ruling, sync-docs pass of 2026-11-06 | 2026-11-06 | `tests/test_docs.lua`'s citation checks are retired or weakened, or a citation form appears that they cannot check |

### Files over the 1500-line cap

No authored file is over the cap; the census is measured by tests/_kit/test_layout_cap.lua.
