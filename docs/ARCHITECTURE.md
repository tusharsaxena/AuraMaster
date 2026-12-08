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
`modules/Container.lua:452`) that registers `UNIT_AURA` for its unit, gathers, sorts, lays out and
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
the optional LibDataBroker and LibDBIcon, and LibKa0s with fifteen modules bound by name, every
one of which degrades to a stub or a fallback when the library is absent. What each library is used for, and
what each LibKa0s setup file publishes: `docs/module-map.md` → *Libraries*.

## Module Map

Five source folders in the TOC's load order — `locales/` → `core/` → `defaults/` → `modules/` →
`settings/` (layout-§1) — 71 authored Lua files under them as measured on 2026-11-15: one locale, 18 core, 8 defaults, 26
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

Every non-vendored file, its responsibility and the full load order: `docs/module-map.md`.

### Presets

Five starting points for a profile's containers (spec
`docs/superpowers/specs/2026-11-14-auramaster-presets-design.md`): **Empty** (none), **Simple** (3),
**Intermediate** (8), **Advanced** (20, the owner's own setup) and **Healer** (9), each in **Bars** or
**Icons**, placed for the player's screen size and previewed on the real screen in test mode. Since
the owner's 2026-11-23 feedback (spec `docs/superpowers/specs/2026-11-23-preset-restack-design.md`) a
column's width is not scaled: every bar is 240 wide on every screen, and only the columns' places
follow the screen size; both side towers are restacked (top to bottom, Player buffs, short, Player
cooldowns, Player special (mine); Target buffs (mine), Target debuffs (mine), Target cooldowns, NPCs,
Target cooldowns, players, Target crowd control, Target special (mine)), and schema v23 (and v24, the
owner's second change that day: the special colors and the far pair)
(`core/Database_PresetRestack.lua`) carries that into a profile an older preset wrote, field by field
where the player has not changed it. Since the owner's 2026-11-26 request (spec
`docs/superpowers/specs/2026-11-26-preset-icon-time-text-design.md`) every icon container a preset
makes hides its time text (`icons.time.show = false`; the template, and so a container made by hand,
keeps it on), and schema v25, in the same file, hides it on an older preset's icon rows where it still
shows.

| File | Role |
|---|---|
| `defaults/Presets.lua` | `NS.PresetData`: the data (the seven stacks in a 1080-tall reference space, the containers by role, each preset's stacks) and the pure builder. `Build(name, look, W, H, picked)` answers the specs in creation order, a stack's head placed on `UIParent` (the corner, player and target heads by their CENTER on its CENTER, the owner's 2026-11-17 SmokeTest baseline) and every member attached to the one before it, flush by explicit points (a bar centered, an icon row from the side it starts; a call-out Automatic, flush under); `Realize(specs, keys, create)` walks them through a writer, filling each member's `attach.container` with the id its parent took. `CalloutRect(name, look, W, H)` answers the call-out block's unlocked test-mode rectangle, and `ROOM` the room around it (the spot both pickers open on, 75% up, the skin picker's and the preset picker's sizes, the margin). Writes each name as `[n] <name>`, `n` its place in creation order, the owner's numbering (spec section 17.4; not localized, the name after it is), and on every bars container the bar look of section 17.3 (`bars.bgAlpha` 0.5; `bars.colorMode` `"dispel"` on a HARMFUL one, `"static"` otherwise, both written so neither the template nor a skin decides), the owner's own One color fill (`bars.barColor`) on the roles that have one (Player special (mine) and Target special (mine) #393939, the owner's second 2026-11-23 change, Target crowd control orange, every cooldown role tan: Target cooldowns, players and NPCs, Intermediate's Target cooldowns and Player cooldowns in every preset; Weapon enchants purple; Player buffs, short keeps the template's blue since the owner's 2026-11-23 feedback), and icons of the owner's 24. Carries no spell ids and no appearance media but that bar look and the call-outs' look (spec section 15) |
| `modules/Presets.lua` | `NS.Presets`, the one writer: `Apply(name, look, mode)` through `ContainerManager.Create` / `.Delete` and `Categories.CreateUserCategory` (Advanced's two custom categories, reused by name on a re-apply, `ResolveCustom`); the preview (`BeginPreview`, `EndPreview`, `IsPreviewing`, `Previewed`, `RestoreStaleSnapshots`, `RestoreStaleSnapshot`, `OnCombatStart`, `OnCombatEnd`); the picker latches, the profile's and the account's (`PickerSeen`, `MarkPickerSeen`); the untouched-seed record (`RecordSeed`, `SeedUntouched`, `Fingerprint`); `OwnContainerCount`, `ParentSize` |
| `settings/PresetPicker.lua` | The first-run window (`NS.PresetPickerDue`, `NS.MaybeShowPresetPicker`, `NS.ShowPresetPicker`, `NS.HidePresetPicker`, `NS.PresetPickerHolding`, `NS.RefreshPresetPicker`; `NS.PresetPicker.Placement(W, H)`, where it opens), with its lock and test-mode buttons, its title marks on the library's `W.HeaderButtons` (standalone-windows, *Title-bar controls*, LibKa0s#86: left to right settings · close in the top-right corner, the close through `NS.MakeCloseButton`; the settings mark hides the picker first, a close as Not now is, since its MODAL strata would cover the panel, then opens the settings through the launcher's registered opener, Core's `OpenSettings`, and offers no skin picker on that close, since the skin picker is MODAL too and would cover the panel: it stays due for the next showing; where `NS.MakeCloseButton` answers nil (Core absent) a plain "x" is the close, still placed by HeaderButtons beside the gear; without the library the close alone, as before) and its footer line on the library's `W.Footer` (24 px, `FOOTER.HEIGHT`, on the window's bottom edge under a hairline, the body ending a row gap above it; standalone-windows, *The footer*, LibKa0s#89: its one line is "Change it later on General > Presets.", short enough for the footer's unwrapped line, and "The skin picker opens next." is a body line under the blurb while the skin picker is due), and the preset confirm, one StaticPopup behind two entry points: `NS.ConfirmPreset(name, look, mode)` applies (`/am preset <name>`, the tab with no preview of its own), `NS.ConfirmPreview(name, look, mode)` keeps the preview on screen while it asks, then keeps it (the tab). An answer decides what it writes when it is given, and the confirm goes down unanswered with the window and with every `NS.HidePresetPicker` (a profile event, the stand-down). Every close the player makes of the window prints the unlock hint once (spec section 17.5, `sayUnlockHint`) |
| `settings/GeneralPresets.lua` | The General page's **Presets** tab, its second tab after Master controls: `NS.RenderPresetsTab`, and `NS.PresetsTabLeft`, its `onLeave` |

- **Its own profile key**, `presets` (`docs/schema.md`): `pickerSeen` (default false, a skipRender
  settings row written through the seam; schema v19 sets it on every profile already `seeded`), `seedPrint` (no default: the fingerprint of what the Simple
  seed wrote, so the first-run picker skips its Replace confirm only over an untouched seed) and
  `previewSnapshot` (no default: present only while a preview is up). Nothing records which preset
  was applied.
- **And one account key**, `global.presets.pickerSeen` (spec section 18.5; default false, a
  skipRender row on General that `settings/Schema.lua` resolves against `db.global`, the one other
  `global.` row beside the minimap's). The picker is due while the profile's latch or this one is
  unset (`Presets.PickerSeen`), and every close the player makes sets both through `NS.SetByPath`
  (`Presets.MarkPickerSeen`). So a player whose profiles predate the presets (v19 marked each one
  seen) sees the picker exactly once per account, at the next login, on whatever profile is active,
  and a brand-new install's first close counts for the account too. No migration: an account from
  before it reads the default. General's Defaults leaves it alone (`vetoedFromPanelReset`,
  `settings/OptionsSetup.lua`), and `/am reset global.presets.pickerSeen` names it. The Replace
  confirm still guards the player's own containers: no seed fingerprint is stored on such a profile.
- **Preview is write-and-snapshot.** The first pick snapshots the registry and the custom categories
  into `presets.previewSnapshot` (`ContainerManager.Snapshot`), writes the preset in Replace mode and
  turns test mode on; a later pick restores the snapshot and writes the new preset, the first snapshot
  kept. Ending unkept restores it exactly, ids included (`ContainerManager.RestoreSnapshot`, the
  registry writer's restore act); keeping it in Replace drops it; keeping it in Add restores it, then
  applies the preset on top. `NS.Presets.Previewed()` answers the preset, its style and a token naming
  that one preview, so the picker and the tab each end only a preview they started. `Presets.Apply`
  itself settles a preview that is up (a restore, then the write), so no caller can leave a snapshot
  behind a confirmed preset; every end repaints the picker (`NS.RefreshPresetPicker`).
- **Every other end restores.** A `/reload` or a crash leaves the snapshot stored, and the next login
  restores it in every profile before the migration ladder (`Presets.RestoreStaleSnapshots`, first in
  `NS.RunMigrations`). A profile event restores the profile the preview was taken in, never the new
  one, before anything rebuilds (`Presets.RestoreStaleSnapshot`, first in `core/AuraMaster.lua`'s
  `prepareProfile`, then `NS.HidePresetPicker`). Combat's `PLAYER_REGEN_DISABLED` edge, before
  lockdown, restores at once; when an apply would have to wait anyway, test mode goes off and the
  restore is held to `PLAYER_REGEN_ENABLED`. One chat line says which.
- **The tab's leave hook.** A host tab in a page spec (the General page's `PAGE_SPEC`, where the
  Presets tab sits since spec section 16.4) or in a `NS.RegisterContainerSection` spec may carry
  `onLeave`. `settings/OptionsSetup.lua` records the tab drawn with one (`ctx.__tabLeave`) and calls
  it once when a later render draws another tab or another rail section, or when the panel hides
  (one `OnHide` hook per page context); a redraw of the same tab is not a leave. The library has no
  leave callback, so the page's `chrome`, which every render calls before a tab's content, a schema
  tab the library draws itself included, is where a tab click lands (`pageChrome`); a host tab's
  render and `Helpers.RenderContainerPage` check again.
- **Before the skin picker.** `addon:OnEnterWorld` shows the preset picker at once while it is due
  and arms no skin start; `NS.MaybeShowSkinPicker` answers `nil, "held"` while
  `NS.PresetPickerHolding()`, and every close of the preset picker sets both latches and then offers
  the skin picker. `rebuildProfile` offers the preset picker, then the skin picker, to a new, reset or
  copied profile. Another Ka0s addon's skin picker can still show over it, on the same spot
  (`docs/known-limitations.md`).
- **The placement after the owner's round 1** (spec sections 15 and 15.1). The side stacks (`left`,
  `right`, `far`) grow up: each head is the stack's bottom container, placed by its BOTTOMLEFT
  (BOTTOMRIGHT for a row growing left) on a base 740 down in the reference space (340 above the
  bottom at 1080 tall), with `layout.growV = "up"`, and each member joins the top of the one before
  it, so a tier's first role sits nearest the unit frames. The corner group still grows down, 46
  down (where it sits across since round 4: the right-hand cluster below). The call-outs
  (`middle`) hang by their TOP from the screen's center line, each line centered, colored like the
  owner's three (from no skin), with the owner's glow (black from no skin, intensity 1, thickness
  2, offset 1, -1, every glow leaf the template has stored, spec section 16.1) and no label. Since
  round 4 (spec section 18.3, `calloutRoom` and `calloutLayout`) the block's top sits at the preset
  picker's top (the picker's center 75% up, less half of `ROOM.pickerHeight`: 90 down at 1080 tall,
  12 at 768, 180 at 1440), no nearer the top edge than `ROOM.margin`, and it may overlap the picker;
  the builder takes the largest font from 36 down to 24 whose unlocked test-mode block ends above the
  bottom margin. At 1080 tall that is the owner's 36 for Advanced and for Healer.
- **The focus stack** (spec section 16.2). The focus roles (Intermediate's `fdeb`, Advanced's `fdeb`
  and `fbuff`, Healer's `healFocus` and `dispelFocus`) are a stack of their own, `focus`, no longer the
  far stack's tail: a container attached to another flows by its chain's head
  (`Anchors.EffectiveLayout`: axis and both growths), so under Target debuffs (all), an icon row,
  Advanced's focus bars were laid out across. Its head is placed on the screen (`attach.mode =
  "screen"`) and grows up like the side stacks; its column is `cornerLeft`'s, a `cluster` column
  moved with it, so Player debuffs and the focus containers share a left edge on every screen;
  its base sits 550 down in the reference space (`FOCUS_BASE`), high enough over the far stack that
  the two stay more than twice `C.SNAP_RADIUS` apart in test mode, locked or unlocked. On a 768-tall
  screen other containers still sit within one snap radius of it while unlocked
  (`docs/known-limitations.md`).
- **The player column and its mirror** (spec sections 18.1 and 18.2, the owner's round 4). The
  player stack's column (`left`) spans -480..-240 from the center line, `MIRROR` (240) left of it and
  40 clear of the call-out column (80 before), and the target column (`right`) starts `MIRROR` right
  of it, at +240, so the two mirror each other. Every column now hangs from the center line's `TOP`.
- **The right-hand cluster** (spec section 17.1 and 17.2, the owner's round 3, placed by section
  18.2; it overrides section 16.3's corner offsets). Every column that holds bars is `COL_W` (240)
  wide, Player cooldowns' width. The `cluster` columns hang from the center line, from the target
  column out, and end 1015 right of it (`CLUSTER_RIGHT`); where Player buffs' right edge would then
  sit nearer the screen's right edge than `EDGE_IN` (10), on 16:9 and narrower, `P.ClusterShift`
  moves the whole cluster left just enough to keep it 10 in (65 at 1920 x 1080), and `P.Columns`
  hands every `cluster` column that shift, so its gaps hold on every screen. On 21:9 no shift is
  needed and the target column sits at the mirror. Below about 1.47:1 (4:3, 5:4) `P.ScaleX` still
  narrows across so the cluster keeps right of the center line. From the right in:
  Player buffs (`cornerRight`), Weapon enchants under it;
  Player debuffs (`cornerLeft`, a `beside` stack) is not placed but attached, `attach.mode =
  "container"`, its `TOPRIGHT` to Player buffs' `TOPLEFT` with `CORNER_GAP` (5) between
  (`besideAttach`), in Icons too, where it follows Player buffs' row; the focus stack and the far
  stack under it on Player debuffs' left edge (`FOCUS_X`), their tops and bottoms more than twice
  `C.SNAP_RADIUS` apart; and the target stack (`right`) `TARGET_GAP` (50) left of that column, on
  the far stack's base, which the player stack shares. The call-out column is 400 wide (480 before),
  still wider than its widest test-mode line at 36. On 16:9 and narrower screens, where the cluster
  moves left, the target column still meets the call-out block (`docs/known-limitations.md`, with the
  measured figures).
- **The owner's 2026-11-23 feedback** (restack spec sections 3 and 4). `columnWidth` answers a column's
  own width, so bars are 240, the call-out line's fallback 400 and an Icons row ten of the owner's 24
  on every screen; a head is placed by its column's scaled place plus that unscaled width (a `mid`
  column by its middle, a side one by its left edge), `P.ClusterShift` keeps Player buffs' real right
  edge 10 in, and a `leftOf` column (Player debuffs', the focus and far stacks') keeps its right edge
  `CORNER_GAP` left of Player buffs' real left edge, so the three still share a left edge. Identical
  at 1080 tall. Where the scale is under 1 the columns overlap (`docs/known-limitations.md`). The
  player tower's head is now Player special (mine), [07]; the target tower's order is Target special
  (mine), crowd control, cooldowns players, cooldowns NPCs, debuffs, buffs, stealable, [10] to [16];
  Intermediate's player and target heads are its cooldowns. The far pair (the owner's second change
  that day) is headed by [18] Target buffs (all), placed by its top left `STACKS.far.lift` (48) over
  the far base, and [17] Target debuffs (all) hangs under it, TOPLEFT on BOTTOMLEFT, both growing
  down; a TIERS entry's `under` names the later head, and `P.Realize` links that forward reference
  through the consecutive ids both writers hand out, refusing a writer that breaks them.
- **Names and the bar look** (spec section 17.3 and 17.4). `Build` writes `[n] ` in front of each
  role's localized name, `n` its index in the tier's list in two digits (`[01]`, so a name sort keeps it), so creation order (`containerOrder`) is
  the numbering: each tier lists its roles in the owner's order (advanced-source.md's brackets), a
  shorter tier numbers 1..N with no gap, and a role the owner's profile lacks stands in the slot of
  the one it replaces. Add mode's " (2)" suffix still follows the whole name. `sizeTo` writes the
  bar look with the width on every bars container; an Icons preset has none.
- **The picker opens where the skin picker does, unlocked.** `place` mirrors the LibKa0s skin
  picker's `place()`: its CENTER 75% of the way up from `UIParent`'s BOTTOM, centered across, on
  `UIParent`'s height read at each showing, and the bare `CENTER` when it cannot be read.
  `Placement(W, H)` answers that rectangle, as tall as `ROOM.pickerHeight`, and reads no preset's
  call-outs; the call-out block starts at its top (spec section 18.3).
  Opening records the lock and unlocks through the seam `/am unlock` writes (`NS.SetByPath`
  `"locked"`); its two buttons show and flip the lock and test mode, and turning test mode off with
  a preview up ends it with a restore. Every pick of a preset or a style leaves the containers
  unlocked and test mode on, whatever the buttons were set to (spec section 19.1), and Empty is a
  preview like the others: the snapshot is taken and every container leaves the screen until Apply
  keeps the empty profile or a dismissal restores the player's own (spec section 19.2). Apply locks and turns test mode off; Not now, the close
  control, Escape and this addon's own hides put back the lock the window found and turn test mode
  off. Every preset's call-out block starts at the picker's top and runs down behind the window,
  which the owner accepts (spec section 18.3; `docs/known-limitations.md`).
- **The unlock hint** (spec section 17.5). Every close the player makes of the picker (Apply, Not
  now, the close control, Escape, and `/am preset <name>` with the window up, once its confirm is
  answered) prints one chat line, through `NS.Print` and its prefix, telling the player that `/am
  unlock` enters unlock mode. `state.open` marks a showing not yet closed, so a stray `OnHide` after
  the close prints no second line; `NS.HidePresetPicker` (a profile event, the stand-down) is this
  addon's hide, not the player's, and prints none.

### Per-client features

The addon serves Retail and WoW Forever from one codebase (clients-§1; the roster's Clients value is
`Retail · Forever`; `## Interface: 120105, 16001`). The client is asked in one place, `core/Compat.lua`,
through `LibKa0s-Compat-1.0`'s `IsForever`, `IsRetail`, `ClientKey` and `ForClient` (clients-§3);
without the library every answer is Retail's. Nothing else reads `WOW_PROJECT_*` or compares an
interface number. The headless suite runs under both kit profiles (clients-§6), and the kit's
missing-globals suite checks the tracked source against both clients' API sets.

**The spell categories are the per-client data, not per-client features.** Every category serves both
clients; what differs is the `spells` lists (clients-§5). Retail's are hand-curated in
`defaults/Categories_Retail.lua` (`NS.CategorySeedsRetail`, one `seed("<key>", "<HELPFUL|HARMFUL>", { ... })` list per
category, re-validated per build by `tools/spell-research/retail.py`). WoW Forever's are generated by
`tools/spell-research/forever.py` from Forever's own DB2 data into `defaults/Categories_Forever.lua`, which publishes
`NS.CategorySeedsForever`. Both load first. `defaults/Categories.lua` defines the categories with no ids of
their own, reads `ClientKey()` once at file load and fills each `spells` definition from the client's seed table,
never a filtered Retail one, so nothing that reads `Cat` asks which client it is on. **The gate** (clients-§4): a `spells` key in
`NS.CategorySeedsForever.EMPTY` is declared `clients = { "retail" }`, and `Cat.HELPFUL` / `Cat.HARMFUL`
are rebuilt through `ForClient`, so a gated category never enters the Filters grid, General > Spell
categories, `DefaultStates`, the schema rows or the compiler. On build 1.60.1.70938 **`EMPTY` is empty**:
every one of the 15 `spells` categories has a Forever list, so the gate removes nothing today. A re-run
that empties a category gates it with no code change.

| Feature | Retail | WoW Forever | Where |
|---|---|---|---|
| The 15 `spells` categories (Defensive cooldowns, Active mitigation, Raid cooldowns, Offensive cooldowns, Healing, Support, Group buffs, Movement, Utility, Stances, Racials; CC Loss of Control, CC Root, CC Snare, the Racials debuffs) | yes, Retail's own lists (`defaults/Categories_Retail.lua`) | yes, Forever's own lists (452 ids, every rank of each spell, under the nine Forever class keys plus `ALL` for the racials), derived offline from build 1.60.1.70938; a key in `EMPTY` would be absent (none is) | `defaults/Categories.lua` (`SEEDS`, `FOREVER_EMPTY`), `defaults/Categories_Retail.lua`, `defaults/Categories_Forever.lua` |
| The token and flag categories (Big defensives, External defensives, Important, Castable/Dispellable by you, Cancelable, Stealable / purgeable, Crowd control, Boss debuffs, Role debuffs, Priority, the Raid and dispellable rows, the source rows) | yes | yes, the same engine strings; whether each ever matches on Forever is unmeasured offline, so each has a FOREVER smoke check, and one the owner finds never matches is gated `retail` as a follow-up | `defaults/Categories.lua`; `docs/smoke-tests.md` |
| Dispel types, Weapon enchants, both Uncategorized rows | yes | yes (Forever has temporary weapon enchants: oils and stones) | `defaults/Categories.lua` |
| The cast-to-aura table (an add box's typed cast id rewritten to its aura, or a list of choices) | `defaults/CastToAura.lua` | `defaults/CastToAura_Forever.lua`, generated from the Forever build; its selector replaces `NS.CastToAura` once at load | `modules/CastAura.lua` (unchanged, reads `NS.CastToAura`) |
| The default skin of a fresh profile | Ka0s Default | WoW Forever | `NS.DEFAULT_SKIN = Skin:DefaultSkin()`, `core/SkinSetup.lua` |
| Containers, the aura engine, styles, anchors, General's hide-Blizzard-buffs/debuffs, settings panel, slash verbs, launcher, diagnostics, profiles | yes | yes (Forever ships the same `Blizzard_AuraContainer`; `BuffFrame` and `DebuffFrame` exist, and the smoke checks the hide) | `modules/`, `settings/`, `core/` |

## Settings Schema

`NS.Schema` holds **320** rows (as measured on 2026-11-15) across seven pages (General 28, Containers 5, Filters 57, Layout 41,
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
| `Ka0s_AuraMaster_ContainersChanged` (`NS.MSG.CONTAINERS_CHANGED`) | `modules/ContainerManager.lua` — create, delete, rename, duplicate, profile change (copy-from and reset positions are settings writes, announced by `CONFIG_CHANGED`) | none | `settings/OptionsSetup.lua:446` — `NS.RequestPanelRefresh`, a coalesced panel re-render (every banner lists containers); `modules/TimedSpells.lua:204` — `TS.Sync`, which starts or stops the timed-spell scan (a container added or removed can change whether any needs it) |
| `Ka0s_AuraMaster_ConfigChanged` (`NS.MSG.CONFIG_CHANGED`) | `settings/Schema.lua:637` — the write seam, once per write; never for a session row | `{ section, containerId, path }`; `containerId` nil for an addon-wide row, `path` the row written | `modules/ContainerManager.lua:910` — first `FontPrimer.PrimeAll` (a new font is drawn before anything is applied in it), then by the row's `effect`: `"visibility"` (the master enable, visibility, lock and alpha, a container's enable, its six `filter.zones` rows and its two `filter.unitFilter` rows) runs `ApplyVisibility()` at once, `"none"` queues nothing, `"view"` (the two `filter.situations` rows) runs `CM.ApplyViews` for that container at once, in combat too and never held, otherwise `RequestApply(containerId)` (nil re-applies all), a write to a flow or attachment path also re-applies every container following that one (`Anchors.Followers`), and a write to a container's attach points, mode or target also re-applies the container it attaches to (`requestParents`); `modules/TimedSpells.lua:203` — `TS.Sync`, the same re-sync (a filter write can change whether any container needs the scan) |
| `Ka0s_AuraMaster_VisibilityChanged` (`NS.MSG.VISIBILITY_CHANGED`) | `core/AuraMaster.lua` — entering the world, combat start and end; `modules/Preview.lua` — `Preview.SetTestMode`, when test mode switches on or off | none | `modules/ContainerManager.lua:923` — `ApplyVisibility()` over every container |
| `Ka0s_AuraMaster_TimedSpellsChanged` (`NS.MSG.TIMED_SPELLS_CHANGED`) | `modules/TimedSpells.lua` — a scan learned timed spells, or `/am forgettimed` emptied the set | none from a scan; `{ byPlayer = true }` from `/am forgettimed` | `modules/ContainerManager.lua` `CM.Init` — `RequestApply(nil, system)` over every container (their excluded ids moved); a scan's request is the addon's own, so a deferral of it prints no notice |

Four messages, well under the more-than-ten trigger for a separate `message-bus.md`.

## Slash Commands

`/am` with `/auramaster` as the long alias, dispatched by `LibKa0s-Slash-1.0` over the addon's own
ordered `NS.COMMANDS` (`settings/Slash.lua:39`). Twenty-seven verbs; `options` is an alias of `config`.
A bare `/am` runs `config`, opening the settings panel on its landing page (slash-commands-§4); `/am
help` prints the list.
`/am test` is the test mode's verb (preview-mode): unlocking no longer previews, so the placeholders
have a switch of their own, shared with the Master controls *Test mode* checkbox and the launcher
menu's *Test mode* entry. While it is on and unlocked, each strip reads its name and then an orange
TEST. Nothing draws a TEST over the placeholders: the owner removed that marker (D-14 of
Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, image-35, where it covered a bar's
name). The test mode's marker is LibKa0s-Widgets-1.0's amber mode strip (`Anchors.UpdateTestStrip`,
AD-88-AM, LibKa0s#88; preview-mode's *Where the strip sits*, v2.110.0, which retired WS-01's HUD
exemption): since PS-AM (LibKa0s#120) docked by the library on the container's drag strip
(`dock = "anchor"`): beyond the drag strip unlocked and in its slot locked, so outside the name label
and the block, as wide as the drag strip, and flipped with it when the stack would leave the
screen. It takes the mouse, its right-click the drag strip's, only while the drag strip shows. A
container whose top edge another joins carries none, so the strip sits on the top of each chain
(growing down, every container but an after follower; growing up, every container with no enabled
after follower above it), and the seam does not move (SS-3). It is placed again after a drop
(`Snap.Drop`, `Anchors.PlaceStrips`). The library reads every edge through its guarded measure, so a
block whose edges read secret (a container on a frame that holds an aura engine) still carries the
strip, unflipped.

| Command | What it does |
|---|---|
| `/am help` | List available commands |
| `/am config` | Open the settings panel (a bare `/am` does the same) |
| `/am skin` | Choose a skin: open the skin picker |
| `/am enable` | Turn Aura Master on (every enabled container shows again) |
| `/am disable` | Turn Aura Master off (hides every container) |
| `/am list` | List every setting and its current value (container settings read the selected container) |
| `/am get path` | Print a setting's current value |
| `/am set path value` | Set a setting |
| `/am reset path` | Reset one setting to its default |
| `/am resetall` | Reset every setting to defaults (a profile reset) |
| `/am profile [name]` | List profiles, current marked; with a name, switch to that existing profile (quotes stripped, case kept; an unknown name is refused, never created; refused in combat). The behavior is `LibKa0s-Slash-1.0`'s `CliProfile` (`docs/profiles.md`); answers while disabled |
| `/am containers` | List your containers in the debug console; the selected one is marked. A report (debug-logging-§15): one chat pointer line, written with logging off; none yet is one chat line (`docs/debug.md`) |
| `/am select id-or-name` | Choose the container settings apply to |
| `/am new [unit] [type] [style]` | Create a container (`player`/`target`/`focus`/`pet`, `buffs`/`debuffs`/`enchants`, `bars`/`icons`/`text`) |
| `/am delete id-or-name` | Delete a container |
| `/am preset [name] [bars\|icons] [add]` | Open the preset picker, or apply a preset behind its confirm |
| `/am lock` | Lock every container in place |
| `/am unlock` | Unlock containers so they can be dragged |
| `/am test [on\|off]` | Toggle test mode: placeholder auras on every container; refused in combat |
| `/am pick` | Attach the selected container to a frame by clicking it |
| `/am resetposition` | Move every container back to its default screen position |
| `/am forgettimed` | Forget which buffs were learned to have a duration |
| `/am redraw [light\|full]` | Repaint every container. `light` turns every live engine off and on again now, in any state, combat and aura secrecy included (the weapon-enchant flip, SP-AMX-01). `full` primes the fonts, does the same flip, then asks for one system apply of every container, which re-dresses every button in place; while combat or aura secrecy holds applies that part waits, the line says so and the usual deferral notice follows. A bare `/am redraw` runs `full` when nothing holds an apply, else `light` with a line saying a full one waits. While a perf capture stands the addon down, `full` and a bare `/am redraw` do nothing and say so, and `light` repaints 0. Neither form retires or builds an engine |
| `/am debug [on\|off\|diagnostics]` | Toggle the debug console; `on`/`off` enable or disable logging; `diagnostics` writes the diagnostic report, the same as `/am diagnostics` |
| `/am diagnostics` | Write the diagnostic report to the debug console (`docs/debug.md`); answers while disabled |
| `/am perf …` | Measure performance — bare `/am perf` opens the workflow |
| `/am version` | Print the addon version |

**While the addon is disabled** the eleven verbs that drive its features — `skin`, `new`, `delete`, `preset`,
`lock`, `unlock`, `test`, `pick`, `resetposition`, `forgettimed`, `redraw` — answer on one tagged line naming `/am enable` and
do nothing else (slash-commands-§2). Everything else keeps working, the bare `/am` included: it
opens the settings panel, which is the surface a player switches the addon back on from by hand. The
gate is `LibKa0s-Slash-1.0`'s, closed by the descriptor's `isEnabled` in `settings/Slash.lua` with
`liveVerbs` naming the live set as data; a verb added to `NS.COMMANDS` refuses by default.
The Master controls **Test mode** checkbox refuses a start the same way, on the same line, and the
launcher menu's *Test mode* entry is grayed; turning test mode off stays allowed.

Dispatch, the host verbs, the container-relative paths and the degraded path: `docs/slash-dispatch.md`.

`enable` and `disable` are **aliases, not state**: both write the Master controls Enable row's own
path through `NS.SetByPath`, so the verb and the checkbox cannot disagree. The dispatcher is
registered in `OnInitialize` and is never torn down, so every verb — `enable` above all — still
answers while the addon is disabled (slash-commands-§2). What disabling *does* do is
`## The disabled state`, below.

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
| `PLAYER_ENTERING_WORLD` | `core/AuraMaster.lua:62` (AceEvent, through `NS.SafeRegisterEvent`) | `OnEnterWorld` → `VISIBILITY_CHANGED`, `ContainerManager.FlushPending`, `FontPrimer.OnEnterWorld` (notes the time: the loading screen is still up; the primer's anchor only on a client that refused `LOADING_SCREEN_DISABLED`) |
| `LOADING_SCREEN_DISABLED` | `core/AuraMaster.lua:64` | `OnLoadingScreenEnd` → `FontPrimer.OnLoadingScreenEnd` (the loading screen's real end: arms the primer's world hide and refresh), then `CM.RequestEnchantReset("world")`: the weapon-enchant reset, 1.75 s later, whatever the primer did (SP-AMX-01) |
| `PLAYER_REGEN_DISABLED` | `core/AuraMaster.lua:65` | `OnCombatChanged` → `VISIBILITY_CHANGED` |
| `PLAYER_REGEN_ENABLED` | `core/AuraMaster.lua:66` | `OnCombatChanged` → `VISIBILITY_CHANGED`, `FlushPending`, `ReapplyStaleClass`, `BlizzardFrames.Apply`, `Anchors.ResolvePending` (a frame that appeared during combat) |
| `PLAYER_TARGET_CHANGED`, `PLAYER_FOCUS_CHANGED` | `core/AuraMaster.lua:67-68` | `OnUnitSwap` → `CM.ApplyViews` (each container on that unit switched to the view of its plan the new unit's reaction picks, spell-list views V2) → `RefreshUnit` → the engine's `UpdateAllAuras` → `CM.ApplyUnitGate` (the visibility pass of each container on that unit whose Unit type answer moved, filter situations S6) (bucket `unitSwap`); re-applies the class-colored containers of that unit when the new unit's class differs, or marks them stale, silently, while an apply must wait |
| `UNIT_PET` | `core/AuraMaster.lua:69` | `OnUnitPet` (player only) → `RefreshUnit("pet")` (bucket `unitSwap`); re-applies the class-colored pet containers when the pet's class differs, or marks them stale while an apply must wait |
| `ADDON_LOADED` | `core/AuraMaster.lua:70` | `OnAddonLoaded` → `Anchors.ResolvePending` (frame-attached containers) |
| `ADDON_RESTRICTION_STATE_CHANGED` | `core/AuraMaster.lua:72` | `OnRestrictionChanged` → `FlushPending`, `ReapplyStaleClass` (a deferred apply runs when secrecy lifts) |
| `ITEM_DATA_LOAD_RESULT`, `GET_ITEM_INFO_RECEIVED` | `core/AuraMaster.lua:75-76` | `OnItemDataLoaded` → `CM.OnWeaponItemData`: the item equipped in slot 16 or 17, loaded successfully, arms the weapon-enchant reset 0.5 s later. One debounced `C_Timer` serves both triggers and keeps the later deadline; when it fires, `CM.ResetEnchants` turns each live engine with enchant frames off and on again (`ContainerClass:ResetEnchants`), so the weapon names are drawn afresh (`docs/midnight-quirks.md` → *Weapon enchants*). `CM.StopListening` cancels it |
| `ZONE_CHANGED_NEW_AREA` | `core/AuraMaster.lua:79` | `OnZoneChanged` → `VISIBILITY_CHANGED`: a border crossing into another kind of place with no loading screen re-runs the visibility pass, whose zone gate (`ContainerClass:ShouldShow`, filter situations S3) reads `NS.Compat.InstanceType()` on every pass. Untraced |
| `UNIT_AURA` for `player` and `pet` | `modules/TimedSpells.lua` — the module's one private frame, `TS.unitFrame` (events-frames-taint-§1's carve-out: the vendored AceEvent has no `RegisterUnitEvent`), through `NS.SafeRegisterUnitEvent`; built once and reused, registered only while a container uses "without a duration", the addon is not suspended, and auras are readable (no combat lockdown, not secret), and unregistered by hand in `TS.Stop` | the frame's one `OnEvent` → `onUnitAura`: the client delivers only `player` and `pet`; the handler still proves the unit a safe key and compares it (defense in depth), then schedules a scan 0.5 s later (bucket `timedScan`). A scan that comes due after the gate closed is dropped too |
| `UNIT_AURA` for `player` and `pet`, and for `target` and `focus` | `modules/EmptyWatch.lua` — its two private frames, `EW.unitFrames[1]` (player, pet) and `[2]` (target, focus), the same carve-out, each filtering `UNIT_AURA` and nothing else, through `NS.SafeRegisterUnitEvent`; built once and reused, each registered only while a shown container on its units is unlocked and out of test mode, the addon is not suspended, combat has not started and auras are readable, and unregistered by hand in `EW.Stop` | the frames' one `OnEvent` only marks a pass due: one pass 0.2 s later (bucket `emptyPass`) re-predicts every watched container and re-runs the visibility pass of any whose answer changed |
| `PLAYER_TARGET_CHANGED`, `PLAYER_FOCUS_CHANGED` | `modules/EmptyWatch.lua` (AceEvent, on its own target) — while its target and focus frame is registered | `CM.ApplyViews(unit)` first (AceEvent runs this and `OnUnitSwap` in no set order, so the prediction never reads the old unit's view; a no-op when the view is already right), then the pass run at once, not 0.2 s later, folding in one already due: the engine redraws for the new unit in the same frame, so a follower hung from a parent that just emptied would otherwise sit on the engine's 1x1 rect for the delay |
| `UNIT_PET`, `UNIT_INVENTORY_CHANGED` | `modules/EmptyWatch.lua` (AceEvent, on its own target) — while its player and pet frame is registered | the same pass marked due, for the `player` unit only |
| `UNIT_FACTION`, `UNIT_FLAGS` for `target` and `focus` | `modules/ContainerManager.lua:864` — the module's one private frame, `CM.viewFrame` (the same carve-out), through `NS.SafeRegisterUnitEvent`; built once, hidden and reused, opened by `CM.StartListening` and unregistered by hand in `CM.StopListening` | `onViewEvent`: proves the unit a safe key, then `CM.ApplyViews(unit)`: a reaction change without a swap (a duel, mind control, an NPC turning hostile) switches the view; the two setters redraw, so no refresh follows; then `CM.ApplyUnitGate(unit)` re-runs the visibility pass of each container whose Unit type answer moved (filter situations S6). Combat-legal, never held. When a view moved, `EW.OnViewsMoved` re-predicts at once (gated on unlocked, out of combat and auras readable), so the empty prediction follows the engine |
| `UNIT_FACTION`, `UNIT_FLAGS` for `player` | `modules/ContainerManager.lua` — a second private frame, `CM.viewPlayerFrame`, built, opened and closed with `CM.viewFrame` (`RegisterUnitEvent` takes two units, and a second call replaces the first) | `onPlayerViewEvent`: proves the unit a safe key, then `CM.ApplyViews` for `target` and for `focus`, quietly, and one `EW.OnViewsMoved` if either moved: the player's own side changing (mind control) moves whether a target or focus can be assisted with no event for that unit (SV-05); then `CM.ApplyUnitGate` for `target` and for `focus`, since the same change moves their reaction to you |
| `PLAYER_REGEN_DISABLED`, `PLAYER_REGEN_ENABLED`, `ADDON_RESTRICTION_STATE_CHANGED` | `modules/TimedSpells.lua` (AceEvent, on its own target) — while a container uses "without a duration" and the addon is not suspended | `syncAuraListen`: `PLAYER_REGEN_DISABLED` closes the readable gate by itself (it fires before combat lockdown begins); the other two re-check it, dropping or restoring `UNIT_AURA`; reopening schedules one scan |
| AceDB `OnProfileChanged` / `OnProfileCopied` / `OnProfileReset` | `core/Database.lua:295-298` | `NS.OnProfileChanged` / `NS.OnProfileCopied` / `NS.OnProfileReset` → re-prepare the registry, trace the event once in its own words (a switch `[Profile] changed -> X`; a copy or a reset one `[Set]` line, debug-logging-§10), rebuild, re-render |
| AceDB `OnProfileShutdown` | `core/Database.lua:301` | `NS.OnProfileShutdown` → `NS.HidePresetPicker`, before a switch, while the profile being left is still the active one: the picker's lock goes back into that profile through the seam. No rebuild |
| AceDB `OnDatabaseShutdown` (`PLAYER_LOGOUT`, a `/reload` too) | `core/Database.lua:303` | `NS.OnDatabaseShutdown` → `NS.HidePresetPicker`, before the defaults are stripped and SavedVariables written: the lock the picker found (held only in the session) is saved, the window unmarked. No rebuild |

Each container's own `UNIT_AURA` belongs to its engine, and to each twin engine of a glowing Text
container, which takes the same `SetUnit` (`modules/Container.lua:446`); none of it is addon code.
The twelve `core/AuraMaster.lua` registrations are one module-level list, `LIFECYCLE_EVENTS`, which
`RegisterLifecycleEvents` and `UnregisterLifecycleEvents` both walk, so the stand-down and the
stand-up remove and restore the same list. With logging on, the world-entry, loading-screen, combat
and restriction handlers each write one `[Event]` line before acting (`traceEvent`,
`core/AuraMaster.lua:103`; `docs/debug.md` -> *The event trace*); the unit swaps, `ADDON_LOADED`,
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

## Skins

Every surface Aura Master draws paints through the `LibKa0s-Skin-1.0` facade with this addon as its
**owner** (skinning-§1 to §3; Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, the AM items).

- **The seam.** `core/SkinSetup.lua` registers the owner `"AuraMaster"` at file load with its read and
  write seams (`NS.SkinChoice`, `NS.WriteSkinChoice`, every half through `NS.SetByPath`) and its own
  `am.*` tokens (`NS.SKIN_TOKENS`: the colors no library token holds exactly, each drawn at today's
  value on Ka0s Default and following a library role token in every other skin). It publishes
  `NS.Skin`, `NS.SkinColor`, `NS.SkinEscape`, `NS.PanelEscape` and `NS.SkinPaintAce` /
  `NS.SkinPaintAceTree` / `NS.SkinOnRelease`; its degraded arm answers from `NS.SKIN_FALLBACK`, which
  `tests/test_skinsetup.lua` holds to the library's values. The choice is the profile's `skin` table,
  seven rows drawn by the library's Skin tab on General ([schema.md](schema.md),
  [settings-panel.md](settings-panel.md)). `NS.ApplySkinChoice` applies it right after `NS:InitDB`
  and on every profile event. A new profile wears the client's default skin (skinning-§2),
  `NS.DEFAULT_SKIN`: `Skin:DefaultSkin()` read once at file load, WoW Forever on the Forever client
  and Ka0s Default on Retail and without the library.
- **The HUD reads the skin at dress time.** The aura buttons are Blizzard's pooled engine buttons,
  whose geometry reads secret, so no recorded primitive ever touches them. `Style.SkinKey` resolves
  `hud.font` (every font block, through `Style.FontKey`) and `bar.texture` (the bar fill and
  background) while the element's "Use the skin's ..." companion is on, and the stored pick while it
  is off. While the Skin tab's Ignore fonts is on every font block draws its stored face, companion
  or override notwithstanding: the library's `S.Resolve` answers the stored value for `hud.font` then
  (LibKa0s v1.81.0, LK-01), so `Style.SkinKey` needs no check of its own, and a nil answer draws the
  stored pick. The composer's font pickers preview the same stored face. Since v1.81.0 each skin
  carries a HUD face of its own (WoW Default keeps Friz Quadrata; SKIN-4 lists them). Since
  schema v16 (the owner's rulings of 2026-11-01, reversing X4 and D1) the colors, borders, shadow and
  the text glow follow too, each under a companion of its own: `Style.Followed` answers a skin
  color shaped as a stored one (`hud.text`, `hud.label`, `bar.fill`, `bar.bg`, `bar.border`,
  `icon.border`, `am.textGlow`), `Style.BorderLook` a block's style, thickness and color, and
  `S.HudFont` puts the face, size, flags and shadow on one font object per string. A class color
  comes first and has no companion; dispel colors and the running-out and pandemic tints stay. Show
  border and sizes stay the player's. Schema v17 (the owner's smoke rulings SF-AM-1..3) took nine
  defaults back off the skin: the text glow's color, a bar's fill, background and border colors, the
  Text font color and the icon border colors ship off, owner overrides skinning-§9 allows (the owner,
  2026-11-22, over R-2, U-8 and U-9; *Documented deviations*), and a bar's Show border ships on
  (`Database.V17_MOVES`, `docs/schema.md`). Ka0s Default keeps this addon's pixels through two owner
  tokens: `am.iconBorderSize` (1 px) and `am.textGlow` (black). The gloss is the one recorded paint
  on a bar: `am.sheen`, a clear status bar laid over the visible fill, because `am.bar`'s own fill is
  the invisible elapsed part. Since LibKa0s
  v1.82.0 two follow the skin without being rewritten: a block on the skin's face draws at
  `S.HudFontSize(stored)`, scaled to Ka0s Default's width (D-09), and a Font flags of *From skin*
  (`"@skin"`, every block's default; schema v14 moved the old default OUTLINE onto it, D-07) draws
  `S.FontFlags`, the Skin tab's Font outline (`skin.outline`, applied by `NS.ApplySkinOutline`, D-06).
  A flag the player picked draws as picked.
  One `OnLooksChanged` listener (`modules/ContainerManager.lua`) primes the fonts and re-applies every
  container; under lockdown the apply waits for combat to end (D12). Schema v13 turned every stored
  companion on once (O2), which visibly changes Ka0s Default's HUD (X5): Oxanium and the Ka0s
  Default bar in place of Friz Quadrata and Blizzard. Schema v15 turned it back off, once, on every
  block whose stored face is the player's own (neither the skin's HUD face nor the template's Friz
  Quadrata), so the owner's Ka0s Kait Text containers and their glow came back (D-15). Schema v16
  turns it on again with every other companion; the stored face waits for the player to untick it.
- **The drag strips re-fit after a repaint.** The widget calls `Anchors.Refit` (its `onRefit`,
  DragHandle minor 8, D-12) after every repaint of the skin: a shown strip takes its label again in
  the new face (the shortened label is cached per face and scale) and, out of combat, is re-placed.
- **The unlock furniture** (the drag strip and its tooltips, the outline, the drag-to-attach marks,
  the frame picker) repaints from tokens on `OnLooksChanged`
  (`modules/Anchors.lua`, `Anchors_Snap.lua`, `Container.lua`, `FramePicker.lua`, `Preview.lua`); the
  strip's library parts follow the `owner` handed to `KW.DragHandle`.
- **The drag strip's marks** read, left to right, the "?", the settings gear and the close X, the X
  in the strip's corner (LibKa0s v1.107.0, DragHandle minor 15, AF-RV-AM; standalone-windows, *The
  drag strip's marks*). Through v1.106.0 they read gear, X, "?". The gear arrived with AD-86-AM
  (LibKa0s#86, DragHandle minor 14) and opens the Containers page on that container (`openSettings`,
  the strip's right click), not the panel's last page through the launcher's opener, and its tooltip
  names the container. The X disables that container (`disableContainer`, CX-3). The marks wear the
  window header's tints (`icon.tint` at rest, `text.link` under the pointer, `close.hot` for the X).
  Each further mark grows the widget's reserve by one mark's 14 px frame on each side
  (`handle:Reserve()`, 57 px a side with all three; 65 through v1.106.0's 18 px frames), so a
  capped strip shortens a long name sooner; a one-icon strip too narrow for the marks and a readable
  label keeps its natural width (`stripCapped`), so every strip has room.
- **Settings and tools.** The library paints the pages, the composed rows, the debug console, its
  copy window, the perf panel and the close marks for the owner already named. What this addon
  acquires itself, the `AuraMasterDropdown` widgets, the hand-built buttons, edit boxes and label,
  and the Profiles page, goes through `NS.SkinPaintAce` and `NS.SkinPaintAceTree`, and stays stock
  while **Ignore settings panel** is on. The pages' own markup (plan warnings, notes, the gold
  emphasis, the **See spells** link) colors through `NS.PanelEscape`, which answers Ka0s Default's
  bytes while that switch is on, so a stock page never carries skinned notes (D-03 of
  Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`). The debug console, its copy window,
  the perf panel and the drag strip are windows: they wear the skin whatever that switch says, and
  their strings obey Ignore fonts (D-01).
- **The first-run skin picker.** `NS.MaybeShowSkinPicker` shows `O.SkinPicker` two seconds after the
  first world entry and after every profile event while the profile's `skin.pickerSeen` is false and
  the addon stands up (O3); in combat it waits for `PLAYER_REGEN_ENABLED`. The login's two-second
  start (`NS.ArmSkinOffer`) and the one-time notice's combat retry are `C_Timer.NewTimer` handles the
  stand-down cancels (`NS.CancelSkinOffers`, slash-commands-§7), so neither wakes a stood-down addon
  or writes the notice record; a start canceled before it fired is offered again at the next world
  entry the addon stands up for (`NS.SkinOfferDropped`). Its preview is test mode
  (`spec.preview`, LibKa0s OptionsSkinPicker minor 11, R6-PV): AuraMaster has no main window, so a
  picker that shows with test mode off turns it on, the eye toggles it, and every close (Apply, Apply
  to all, the gear, the close control, Escape, `NS.HideSkinPicker`) puts back the state the picker
  opened with. Each switch is `Preview.SetTestMode(on, "skin picker")`, the one writer `/am test`, the
  launcher and the Master controls checkbox use, so a start in combat is refused there and the
  library undoes nothing. The player's close writes `pickerSeen`, and a close the addon makes
  (`NS.HideSkinPicker`) does not. `/am skin` (`NS.RunSkinVerb`, LibKa0s v1.82.0's `O.SkinVerb`, D-16) shows the same picker on
  demand, whatever `pickerSeen` says. Since LibKa0s v1.83.0 the picker also carries the Skin tab's
  Font, Texture, Font outline and Scope rows: a change previews and writes nothing, Apply or the gear
  saves it through `NS.WriteSkinChoice`, and a dismissal puts back what the window opened with.
- **EllesmereUI.** The library's provider: with source `eui` and its gate holding, EllesmereUI's
  facade paints; otherwise the addon wears its Ka0s skin and the Skin tab says why.
- **The gates.** The kit's `test_skin_values` (kit revision 50) fails on a typed color or texture the
  skin cannot reach, outside its own categories and the rows in `tests/skin_gate.lua`, each naming a
  cause id or, for a value that draws no look, a kit row category (`"unreachable default"`, owner U-6).
  The kit's `test_skin_switch` flips Ka0s Default against a probe skin and fails a surface
  `tests/skin_gate.lua` declares that drew the same; from kit revision 58 (LibKa0s v1.108.0) each setter
  family on its own. The bar's fill and background declare `expect = "texture"`, dressed with a
  `Style.Fetch` stand-in that answers each media key a path of its own (the harness loads no
  LibSharedMedia), and the gloss's carrier `am.sheen` is declared `clear = true`. The surfaces cover the
  HUD (fill, background, borders, gloss, every text, a Text line's pieces and glow, the name label), the
  unlock furniture, the preset picker window and the settings pages' markup.
- **Borders.** `Style.BorderLook` is the one reading. A bar's own border goes through `S.BarBorder`: a
  skin's None leaves Show border, the stored style and the thickness the player's, and a real style
  wins over all three. The icon beside a bar or a text line takes the same None, and keeps its own Show
  border, because Ka0s Default's icon style is a real Solid. An Icons element's border is the skin's.

## Frame layering

Strata picks a frame's tier and frame level orders it within the tier (frame-layering-§1 to §5). The
one layers table, `NS.Constants.LAYERS` in `core/Constants.lua`, names every strata and level band
the addon writes, and its header comment states the whole stack, including the tiers the library and
Blizzard own. The tiers:

- **HUD content (T1p).** Each container draws in the strata its player picked (`layout.strata`,
  default Medium) over its anchor's level `L` (`layout.level`). The engine and its buttons sit at
  `L+1` and up, and the name label at `L+20`. Inside one element, every frame is counted from the
  button: fill, spark, border, dispel edge, then the texts.
- **Edit chrome (T2).** The chrome stays in the container's strata. The unlocked outline sits at
  `L+30` and the drag strip at `L+50`. The strip ignores the
  container's opacity.
- **Modals (T6) and their child window (T7).** These belong to the library and Blizzard: the debug
  console, the perf panel and the StaticPopups at Dialog, and the console's copy window at
  Fullscreen.
- **Popups (T8).** The drag-time snap highlight sits at Fullscreen Dialog, alongside the library's
  menus and suggestion lists and the AceGUI pullouts.
- **Cursor (T9).** The frame picker sits at Tooltip, because it labels the frame under the cursor,
  and that frame's own tooltip would otherwise cover the label.

The Frame strata row's tooltip (Layout → Scale and strata) is the library's `O.StrataTooltip`. A player can still pick Dialog, so the
tooltip says what Dialog covers.

## Tooltip placement

standalone-windows *Tooltip placement* and *The drag strip's marks* (WowAddonStandards v2.115.0,
LibKa0s#92, AD-92-AM, AF-STRIP-AM) rule every tooltip this addon shows. Since AF-STRIP-AM it places
none itself: the strip's are the library's and the auras' are the client's.

- **The drag strip and its marks** (the "?", the settings gear and the X). The strip is a HUD's drag
  strip, chrome by the rule, and from LibKa0s v1.107.0 (WidgetsDragHandleTip minor 2) its tooltip,
  and each mark's, always opens centered above the strip through LibKa0s-Tooltip-1.0's
  `PlaceAttached`, below it only without room above. The owner ruled that placement for every strip on
  2026-11-19 (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/`, *Strip tooltip*), which
  overrules the SR2 answer of 2026-11-17 that had kept this addon's strip tooltips beside the strip.
  The library no longer reads a host `tooltipPlace`, so this addon's beside hook
  (`modules/Anchors_Tooltip.lua`, AD-92-AM) was deleted with its file in AF-STRIP-AM. The tooltip is
  owned by `UIParent` at `ANCHOR_NONE` and pinned by absolute points on `UIParent`, which the anchor's
  restricted tree accepts (`docs/midnight-quirks.md`). Each mark carries its own words: the "?" the
  strip's drag hint (`tooltipSpec`), the gear `settingsTooltipSpec` and the X `closeTooltipSpec`,
  which says the container's settings are kept and where to turn it back on.
  Where the strip's rect reads secret (a container attached under a parent holding auras), the
  library places the tooltip above the strip's nearest ancestor whose rect reads, by the same absolute
  point on `UIParent`, and hides it when none reads (LibKa0s v1.108.0, WidgetsDragHandleTip minor 3,
  LibKa0s#99, the owner's ruling R-3; SD-AM-99, DRAG-21). The retired hook's beside-the-container
  fallback is not needed. The cursor pin of 2026-10-03 and the retired `tooltipOwner = "cursor"` stay
  gone.
- **The library's own sites** follow the rule in the library. These are the preset picker's
  title-bar marks (`W.HeaderButtons`), every close (`AttachTitleTip`), the launcher's minimap tooltip
  (`PlaceLauncher`, launcher-§7), the skin picker, the sim panel and the menus.

Left as they are, out of the rule's scope (*What it does not bind*):

- **The aura buttons' tooltips.** The client places them. `Style.Bind(frame, "SetTooltipAnchorPoint",
  ...)` (`modules/Style.lua`) only hands Blizzard's aura engine the player's Layout → Mouse → Tooltip
  position. By the owner's ruling (option B, 2026-11-17) the setting keeps its six edge and corner
  choices and drops "At the cursor" (`C.TOOLTIP_ANCHORS`), and schema v20 moves a saved
  `ANCHOR_CURSOR` to `ANCHOR_BOTTOMLEFT` (`docs/schema.md`).
- **The settings pages' row tooltips** (every `tooltip =` in `settings/`). They are on the Settings
  canvas, which the library's options rows place.
- **Blizzard's frames** and the Ace libraries' own tooltips (`libs/`).
- **The frame picker's label** (`modules/FramePicker.lua`). It follows the cursor because it names
  the frame under it. It is an overlay label in the cursor tier, not a tooltip.

`tests/test_anchors_tooltip.lua` holds the strip to the rule. Its guard case also holds every TOC
file to no `ANCHOR_CURSOR` (the v20 migration is the one file allowed to name it), no retired
`tooltipOwner` and no `SetOwner` at an anchor of its own.

## Taint Notes

No secure template of our own: the only protected machinery is Blizzard's aura engine, and each
container's anchor opts in through `DisableUntrustedLayoutScriptsTemplate`. No structural work runs
while auras are secret or under combat lockdown (`ContainerManager.MustDefer`); visibility in combat
goes through the engine's `SetEnabled`, and so does the weapon-enchant reset (off, then on, only for
an engine that should be on); protected opens and frame-creating verbs are refused in
combat, and a teardown under lockdown is parked; every engine binding is `pcall`-guarded; no border
reads a secret size; and secret values never reach a string operation. The font primer's frame hangs
from `UIParent`, outside every anchor, and its one engine call, a follow-up `UpdateAllAuras`, is not
protected and skips a disabled engine. Every rule and the code that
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
`docs/superpowers/`.

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `scope.md` | What the addon does, and what it deliberately does not |
| `module-map.md` | Every non-vendored file, its one-line responsibility, and the TOC load order and why; the vendored libraries and what each is used for |
| `schema.md` | The profile and global SavedVariables shape, the container template, every default, the migration path; the settings schema's rules, both structural registries and the named non-setting state |
| `settings-panel.md` | The `Page \| Tabs \| Covers` table, the page → tab → row tree, per-option behavior and schema keys; the launcher |
| `data-flow.md` | Settings → filter plan → aura groups → the engine renders; the filter priority; lifecycle, deferral and the disabled state |
| `common-tasks.md` | Recipes for the changes made most often here, naming real files; the locale-routing rule and its one exemption |

### Conditional (documentation-§3, Tier 2)

| Doc | Status | Trigger |
|---|---|---|
| `perf-analysis/README.md` | Present | The performance harness is wired (`core/PerfSetup.lua`) |
| `slash-dispatch.md` | Present | 27 commands in `NS.COMMANDS`, over the eight-or-more threshold |
| `midnight-quirks.md` | Present | Clients includes Retail (documentation-§3, client-quirks-§1): the vendored `client-quirks` catalog block, then the addon's own client-version workarounds: 12.1 aura secrecy and the aura container engine, and the taint notes that follow from them |
| `forever-quirks.md` | Present | Clients includes Forever (`Retail · Forever`; documentation-§3, forever-quirks-§1): the vendored `forever-quirks` catalog block, then the addon's own WoW Forever section, which is empty |
| `compat-layer.md` | Present | 30 shims in `core/Compat.lua`, over the three-or-more threshold |
| `message-bus.md` | Not applicable | 4 messages in `NS.MSG`; the trigger is more than ten. The table lives in `## Message Bus` above |
| `profiles.md` | Present | AceDB profiles are user-visible: the Profiles sub-page is a profile control in the options UI |
| `debug.md` | Present | `/am diagnostics` (or `/am debug diagnostics`), the diagnostic report `modules/Diagnostics.lua` writes to the console |

### Verification and record (documentation-§3)

| Doc | Covers |
|---|---|
| `testing.md` | How to run the harness and lint; the green commit gate; the four suites and their checkpoints |
| `smoke-tests.md` | The in-game smoke-test suite |
| `test-cases.md` | The generated case inventory (authoritative pass count) |
| `performance.md` | The addon performance page |
| `automated-tests/README.md` | What the automated-test record is and how to produce it |
| `automated-tests/RESULTS.md` | One row per run; generated by the runner, never hand-edited apart from the watch list's `Disposition` column (automated-tests-§4) |

### Addon-specific (documentation-§3, Tier 3)

| Doc | Covers |
|---|---|
| `validate-seeds.md` | The seed-validation contract `/dev-copilot:validate-seeds AuraMaster <retail\|forever>` runs: each client's tools, files, ruling precedent, steps and gate |
| `known-limitations.md` | Every known limitation: what the player sees, why the client or the engine forces it, and the owner's ruling where one was made |
| `spell-research/` | Frozen per-build derivation bundles written by `tools/spell-research/research.py`, with `tools/spell-research/retail.py` (the Retail re-validation) or, for WoW Forever, `tools/spell-research/forever.py`; the dated bundles are not enumerated |

## Documented deviations

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| `options-ui-§17` | The "One resolver" clause: a unit-scoped container caches another unit's class. Each apply snapshots it (`ContainerClass:SnapshotClass` / `ResolveUnitClass`) and `Style.Color` paints from that snapshot, so after a target, focus or pet swap while auras are secret or under combat lockdown the container keeps the previous unit's class until it re-applies. Under lockdown alone (open world, auras readable) `ReapplyStaleClass` catches up on `PLAYER_REGEN_ENABLED`; while auras are secret it catches up when the restriction lifts (`ADDON_RESTRICTION_STATE_CHANGED`) | While auras are secret a re-dress is impossible: the engine dresses buttons in initializeFrame and forbids restyling them (DenyTaintedAccessWhenAurasAreSecret). Under combat lockdown alone, with auras readable, the wait is the addon's choice: `ContainerManager.MustDefer` holds every apply until combat ends, because an apply re-places the anchor and may retire and rebuild the engine, structural work that events-frames-taint-§2 keeps out of combat. Conforming there would take a second, restyle-only path that runs in combat beside the deferred apply, only to repaint a swatch that `ReapplyStaleClass` corrects on `PLAYER_REGEN_ENABLED`; audit docs/audits/2026-09-11 AM-03. Ratified by the owner 2026-09-12. | 2026-09-12 | The secret-auras half ends when the aura engine offers a class-color binding it resolves per button itself, or addon restyling of engine buttons becomes legal while auras are secret; the lockdown-only half ends when a restyle-only path may run under combat lockdown (`ContainerManager.MustDefer` stops holding a class-only re-dress). The row is retired when both halves have ended |
| `frame-layering-§3` | Two levels are counted from a sibling, not the parent. The mouse blocker sits `LAYERS.LEVEL.BLOCKER` under the engine's current level (`ContainerClass:ApplyBlocker`). Each text-glow twin sits `GLOW_GAP` under the main engine, and its holder `GLOW_HOLDER` under that (`modules/Container_Twins.lua`). With `L = 5` a holder sits below the anchor. | A later `layout.level` raises the anchor, but the engine does not follow it, so only the engine's own current level keeps the blocker under it. The twins must sit under the main's whole text-and-icon stack, which is a fixed gap below the main and not a band over the anchor. The holders carry glow copies only. | 2026-10-24, the owner accepted AUR-Z10 (the frame-layering run, item 030). The values are unchanged and named in `NS.Constants.LAYERS`. | The engine follows its anchor's level, or the glow stops using twin engines. |
| `skinning-§9` (*Every option default follows the skin*) | Container color defaults sit off the skin: `text.glowColorFromSkin` (SF-AM-1, U-10); a bar's background and border color (SF-AM-2); a bar's fill color, the Text font color, and the icon border color on icons, beside a bar and beside a text line (SF-AM-3). | The owner's smoke ruling of 2026-11-01, restored by the owner on 2026-11-22 over R-2, U-8 and U-9: blue bars on a dark background with dark borders in every skin (WoW Forever's `bar.fill` is brown). The R-2 pass of 2026-11-20 retired this row and migrated profiles (schema v21); v21 is retired and v22 takes its writes back. v17 and v22 cannot tell the addon's write from a player's tick beside the same color, and move both. | 2026-11-22 | The owner names these colors. A collection-wide follow-the-skin rule, sweep or audit is not a trigger |
| `documentation-§6` (*Citing the repo's own code*, SHOULD, v2.102.x) | The live docs cite this repo's own code as `path:N[-M]` (144 citations, as measured on 2026-11-15), not `path` plus a symbol or heading | `tests/test_docs.lua` already enforces what the rule is for: every `path:N` citation in `docs/*.md`, `DEPENDENCIES.md` and `README.md` must resolve to an existing file and a code line inside it, and must sit within 3 lines of a name its own sentence gives in backticks, so a line that moves under a citation turns the suite red instead of rotting silently. Owner ruling, sync-docs pass of 2026-11-06 | 2026-11-06 | `tests/test_docs.lua`'s citation checks are retired or weakened, or a citation form appears that they cannot check |

### Files over the 1500-line cap

No authored file is over the cap; the census is measured by tests/_kit/test_layout_cap.lua.
