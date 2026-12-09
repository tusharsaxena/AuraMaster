# 01 — Inventory and diagnosis: Ka0s Aura Master settings panel (2026-12-09)

Phase 1 of `/dev-copilot:wow-settings-rework`, read-only on addon code. No earlier
`docs/settings-rework/` bundle exists, so this is the first. The panel has had two layout passes
before this one, item 020 (2026-10-24) and the #6 Containers-page rail. Both are recorded in
`docs/settings-panel.md`, and this bundle builds on them rather than redoing them.

- **Standard:** Ka0s WoW Addon Standard **v2.128.0 (2026-12-08)**. `standards/STANDARDS.md` and the
  sections `options-ui`, `skinning`, `preview-mode`, `launcher`, `savedvariables`, `localization`,
  `testing`, `documentation` and `anti-patterns` were fetched with `curl` from the standards repo's
  `master` on 2026-12-09. The sibling `../WowAddonStandards` checkout was not used, because it is on
  a feature branch and not on `master`.
- **Library:** LibKa0s **v1.129.0**, as vendored (`CLAUDE.md` provenance line). Read for the
  renderer's rules: `libs/LibKa0s/OptionsFlow.lua`, and `libs/LibKa0s/OptionsTabbed.lua` (tabbed minor 3).
- **Documented deviations** (`docs/ARCHITECTURE.md`): four rows, `options-ui-§17`,
  `frame-layering-§3`, `skinning-§9` and `documentation-§6`. None of them covers the layout. The
  `options-ui-§17` row is about the class cache, and the `skinning-§9` row is about color defaults.
- **Latest audit** (`docs/audits/2026-12-08/`, standard v2.127.0) and **review**
  (`docs/reviews/2026-12-08/`): neither files a settings-layout finding.

## How the inventory was measured

The rows come from the live schema and not from `docs/settings-panel.md`. A scratch script loaded the
addon the way `tests/run.lua` does: the vendored library and the TOC files, the starter fixture,
`OnInitialize`, `OnEnable` and the first timer flush. It then walked `NS.Schema` in declaration
order. The result is **320 rows**, on the harness's profile with no categories of the player's own.
Each such category adds one `container.filter.categories.<key>` row at runtime. Per page: general 28,
containers 5, filters 57, layout 41, bars 89, icons 50, text 50. That matches the 320 that
`docs/settings-panel.md` measured on 2026-12-08.

The **Read by** column comes from a grep of each row's leaf key (`.leaf`, `"leaf"`) across the
`core/` and `modules/` files that own that kind of setting. The style modules own `container.bars|icons|text`,
the filter compiler and container modules own `container.filter`, the anchor and container modules
own the layout, and every file is searched for a global row. Readers that iterate a table say so.
The first four files are listed. `settings/` is not listed, because every row is read there through
the panel and the CLI.

## Pages and tabs today

| Page (tree) | Tabs, in strip order | Notes |
|---|---|---|
| Ka0s Aura Master (landing) | untabbed | `settings/About.lua`, the library's `BuildLandingPage` (options-ui-§5, §13 exemption) |
| General | Master controls · Presets · Blizzard frames · Spell categories · Dispel colors · Skin | 6 tabs, no rail. No Keybindings tab, because there is no `Bindings.xml` |
| Containers | band: Container picker and New container. Rail: General · Filters · Layout · *one* style entry | One page per container (#6). The rail lists Bar style, Icon style or Text style for the selected container's style only |
| ↳ General (rail) | General | Name, Enable this container, *What it shows, and how*; Duplicate and Delete (afterGroup); *Copy settings from* |
| ↳ Filters (rail) | General · Categories · Overrides · Situations | Overrides and Situations are host tabs |
| ↳ Layout (rail) | Scale and strata · Position and growth · Mouse · Label | Position and growth is a host tab keyed by its group |
| ↳ Bar style (rail) | General · Background and border · Name text · Time text · Stack text · Icon · Pandemic | **7 tabs under a rail** |
| ↳ Icon style (rail) | General · Border · Time text · Stack text · Pandemic | 5 tabs |
| ↳ Text style (rail) | General · Font · Icon · Pandemic · Animation | 5 tabs. General is a host tab keyed by its group |
| Profiles | untabbed | AceConfigDialog (options-ui-§3) |

Sub-page count (options-ui-§4), Profiles included: three subcategories (General, Containers,
Profiles). That is under the five that call for a load-on-demand options addon.

## 1.1 The row inventory

The flags column lists only `solo`, `skipRender`, `disabledIf` and `shownWhen`. `auraTypes` (Filters),
`sessionOnly` (Debug console, Test mode) and `noReset` (`container.name`) are in the scratch dump and
are named in the diagnosis where they matter.

| # | Path | Page | Tab (`group`) | Subsection (`subgroup`) | Type | solo / skipRender / disabledIf / shownWhen | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|
| 1 | `enabled` | general | Master controls | — | bool | — | LifecycleSetup.lua, Anchors.lua, Anchors_Snap.lua, Container.lua … | every container (show/hide, size, opacity, drag handles) |
| 2 | `visibility` | general | Master controls | — | string | — | Container.lua, ContainerManager.lua, Diagnostics.lua | every container (show/hide, size, opacity, drag handles) |
| 3 | `scale` | general | Master controls | — | number | — | Anchors_Attach.lua, Container.lua | every container (show/hide, size, opacity, drag handles) |
| 4 | `alpha` | general | Master controls | — | number | — | Container.lua | every container (show/hide, size, opacity, drag handles) |
| 5 | `locked` | general | Master controls | — | bool | — | LauncherSetup.lua, Container.lua, Diagnostics.lua, EmptyWatch.lua | every container (show/hide, size, opacity, drag handles) |
| 6 | `state.debugConsole` | general | Master controls | — | bool | — | NS.State (session) | debug console window |
| 7 | `global.minimap.shown` | general | Master controls | — | bool | — | core/LauncherSetup.lua (via LibDBIcon `minimap.hide`) | minimap button |
| 8 | `state.testMode` | general | Master controls | — | bool | — | NS.State (session) | every container (placeholder auras) |
| 9 | `hideBlizzardBuffs` | general | Blizzard frames | — | bool | — | BlizzardFrames.lua | Blizzard's buff/debuff frames |
| 10 | `hideBlizzardDebuffs` | general | Blizzard frames | — | bool | — | BlizzardFrames.lua | Blizzard's buff/debuff frames |
| 11 | `enchantSlots.mainHand` | general | Spell categories | — | bool | skipRender | Compat.lua, Constants.lua, FilterCompiler.lua | data source: which weapon slots feed the Weapon enchants category (every container) |
| 12 | `enchantSlots.offHand` | general | Spell categories | — | bool | skipRender | Compat.lua, Constants.lua, FilterCompiler.lua | data source: which weapon slots feed the Weapon enchants category (every container) |
| 13 | `enchantSlots.ranged` | general | Spell categories | — | bool | skipRender | Compat.lua, Constants.lua, FilterCompiler.lua | data source: which weapon slots feed the Weapon enchants category (every container) |
| 14 | `dispelColors.Magic` | general | Dispel colors | — | color | — | Constants.lua, Style_Bars.lua | palette read by two surfaces: bar fill/background by dispel type, text dispel word/backdrop/edge |
| 15 | `dispelColors.Curse` | general | Dispel colors | — | color | — | Constants.lua | palette read by two surfaces: bar fill/background by dispel type, text dispel word/backdrop/edge |
| 16 | `dispelColors.Disease` | general | Dispel colors | — | color | — | Constants.lua | palette read by two surfaces: bar fill/background by dispel type, text dispel word/backdrop/edge |
| 17 | `dispelColors.Poison` | general | Dispel colors | — | color | — | Constants.lua | palette read by two surfaces: bar fill/background by dispel type, text dispel word/backdrop/edge |
| 18 | `dispelColors.Bleed` | general | Dispel colors | — | color | — | Constants.lua | palette read by two surfaces: bar fill/background by dispel type, text dispel word/backdrop/edge |
| 19 | `skin.source` | general | Appearance | — | string | skipRender | SkinSetup.lua | skin: every surface the addon draws, and the settings panel |
| 20 | `skin.skin` | general | Appearance | — | string | skipRender | Database.lua, Database_Migrations.lua, SkinSetup.lua | skin: every surface the addon draws, and the settings panel |
| 21 | `skin.ignorePanel` | general | Appearance | — | bool | skipRender | Database_Migrations.lua, SkinSetup.lua | skin: every surface the addon draws, and the settings panel |
| 22 | `skin.ignoreFonts` | general | Appearance | — | bool | skipRender | Database_Migrations.lua, SkinSetup.lua | skin: every surface the addon draws, and the settings panel |
| 23 | `skin.font` | general | Appearance | — | string | skipRender | Database.lua, Database_Migrations.lua, SkinSetup.lua, Container.lua … | skin: every surface the addon draws, and the settings panel |
| 24 | `skin.texture` | general | Appearance | — | string | skipRender | SkinSetup.lua, Style.lua, Style_Bars.lua | skin: every surface the addon draws, and the settings panel |
| 25 | `skin.outline` | general | Appearance | — | string | skipRender | SkinSetup.lua, Container.lua, Style.lua | skin: every surface the addon draws, and the settings panel |
| 26 | `skin.pickerSeen` | general | Appearance | — | bool | skipRender | AuraMaster.lua, Database_Migrations.lua, SkinSetup.lua, Presets.lua | skin: every surface the addon draws, and the settings panel |
| 27 | `presets.pickerSeen` | general | Master controls | — | bool | skipRender | AuraMaster.lua, Database_Migrations.lua, SkinSetup.lua, Presets.lua | window latch: first-run picker |
| 28 | `global.presets.pickerSeen` | general | Master controls | — | bool | skipRender | AuraMaster.lua, Database_Migrations.lua, SkinSetup.lua, Presets.lua | window latch: first-run picker |
| 29 | `container.name` | containers | General | — | string | — | Database.lua, Anchors.lua, Container.lua, ContainerManager.lua … | identity: pickers, name label |
| 30 | `container.enabled` | containers | General | — | bool | — | Anchors.lua, Anchors_Snap.lua, Container.lua, Diagnostics.lua … | the container (shown at all) |
| 31 | `container.unit` | containers | General | What it shows, and how | string | — | Container.lua, ContainerManager.lua, Diagnostics.lua, EmptyWatch.lua … | data source: which auras the container reads |
| 32 | `container.auraType` | containers | General | What it shows, and how | string | — | Database.lua, Container.lua, ContainerManager.lua, Diagnostics.lua … | data source: which auras the container reads |
| 33 | `container.style` | containers | General | What it shows, and how | string | — | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, ContainerManager.lua … | which style section draws it (bars/icons/text) |
| 34 | `container.filter.castBy` | filters | General | What to show | string | — | Diagnostics.lua, FilterCompiler.lua | decision: which auras survive, order, cap, where shown |
| 35 | `container.filter.durationMode` | filters | General | What to show | string | — | Diagnostics.lua, FilterCompiler.lua | decision: which auras survive, order, cap, where shown |
| 36 | `container.filter.maxDuration` | filters | General | What to show | number | — | Diagnostics.lua, EmptyWatch.lua, FilterCompiler.lua | decision: which auras survive, order, cap, where shown |
| 37 | `container.filter.categories.defensives` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 38 | `container.filter.categories.bigDefensive` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 39 | `container.filter.categories.externals` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 40 | `container.filter.categories.activeMitigation` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 41 | `container.filter.categories.raidCDs` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 42 | `container.filter.categories.offensiveCDs` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 43 | `container.filter.categories.healing` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 44 | `container.filter.categories.support` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 45 | `container.filter.categories.groupBuffs` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 46 | `container.filter.categories.movement` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 47 | `container.filter.categories.utility` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 48 | `container.filter.categories.stances` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 49 | `container.filter.categories.racials` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 50 | `container.filter.categories.important` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 51 | `container.filter.categories.castable` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 52 | `container.filter.categories.cancelable` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 53 | `container.filter.categories.stealable` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 54 | `container.filter.categories.weaponEnchants` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 55 | `container.filter.categories.uncategorized` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 56 | `container.filter.categories.hardCC` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 57 | `container.filter.categories.ccRoot` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 58 | `container.filter.categories.ccSnare` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 59 | `container.filter.categories.racialDebuffs` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 60 | `container.filter.categories.crowdControl` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 61 | `container.filter.categories.boss` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 62 | `container.filter.categories.role` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 63 | `container.filter.categories.priority` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 64 | `container.filter.categories.raid` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 65 | `container.filter.categories.raidInCombat` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 66 | `container.filter.categories.groupDispellable` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 67 | `container.filter.categories.dispellable` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 68 | `container.filter.categories.dispels` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 69 | `container.filter.categories.magic` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 70 | `container.filter.categories.curse` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 71 | `container.filter.categories.disease` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 72 | `container.filter.categories.poison` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 73 | `container.filter.categories.bleed` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 74 | `container.filter.categories.fromNonPlayers` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 75 | `container.filter.categories.fromPlayers` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 76 | `container.filter.categories.uncategorizedDebuffs` | filters | Categories | — | string | skipRender | FilterCompiler.lua, Diagnostics.lua (iterate `filter.categories`) | decision: which auras survive, order, cap, where shown |
| 77 | `container.filter.hidePermanentEnchants` | filters | Categories | — | bool | skipRender | Diagnostics.lua, FilterCompiler.lua | decision: which auras survive, order, cap, where shown |
| 78 | `container.filter.sortMethod` | filters | General | Order and cap | string | — | Container.lua, Diagnostics.lua, FilterCompiler.lua | decision: which auras survive, order, cap, where shown |
| 79 | `container.filter.sortDirection` | filters | General | Order and cap | string | — | Container.lua, Diagnostics.lua, FilterCompiler.lua | decision: which auras survive, order, cap, where shown |
| 80 | `container.filter.maxAuras` | filters | General | Order and cap | number | — | Diagnostics.lua, FilterCompiler.lua | decision: which auras survive, order, cap, where shown |
| 81 | `container.filter.situations.npcs` | filters | Categories | — | string | — | Container.lua | decision: which auras survive, order, cap, where shown |
| 82 | `container.filter.situations.players` | filters | Categories | — | string | — | Container.lua | decision: which auras survive, order, cap, where shown |
| 83 | `container.filter.zones.none` | filters | Situations | — | bool | — | Container.lua, ContainerManager.lua (iterate `filter.zones`) | decision: which auras survive, order, cap, where shown |
| 84 | `container.filter.zones.party` | filters | Situations | — | bool | — | Container.lua, ContainerManager.lua (iterate `filter.zones`) | decision: which auras survive, order, cap, where shown |
| 85 | `container.filter.zones.scenario` | filters | Situations | — | bool | — | Container.lua, ContainerManager.lua (iterate `filter.zones`) | decision: which auras survive, order, cap, where shown |
| 86 | `container.filter.zones.raid` | filters | Situations | — | bool | — | Container.lua, ContainerManager.lua (iterate `filter.zones`) | decision: which auras survive, order, cap, where shown |
| 87 | `container.filter.zones.pvp` | filters | Situations | — | bool | — | Container.lua, ContainerManager.lua (iterate `filter.zones`) | decision: which auras survive, order, cap, where shown |
| 88 | `container.filter.zones.arena` | filters | Situations | — | bool | — | Container.lua, ContainerManager.lua (iterate `filter.zones`) | decision: which auras survive, order, cap, where shown |
| 89 | `container.filter.unitFilter.kind` | filters | Situations | — | string | — | Container.lua, FilterCompiler.lua | decision: which auras survive, order, cap, where shown |
| 90 | `container.filter.unitFilter.reaction` | filters | Situations | — | string | — | Container.lua | decision: which auras survive, order, cap, where shown |
| 91 | `container.layout.scale` | layout | Scale and strata | — | number | — | Anchors_Attach.lua, Container.lua | container frame (scale, opacity, layer) |
| 92 | `container.layout.alpha` | layout | Scale and strata | — | number | — | Container.lua | container frame (scale, opacity, layer) |
| 93 | `container.layout.strata` | layout | Scale and strata | — | string | — | Container.lua | container frame (scale, opacity, layer) |
| 94 | `container.layout.level` | layout | Scale and strata | — | number | — | Anchors.lua, Container.lua, Container_Twins.lua | container frame (scale, opacity, layer) |
| 95 | `container.attach.mode` | layout | Position and growth | — | string | — | Anchors.lua, Anchors_Snap.lua, ContainerManager.lua | container frame position |
| 96 | `container.position.relativePoint` | layout | Position and growth | Screen | string | shownWhen | Anchors.lua, Anchors_Attach.lua | container frame position |
| 97 | `container.position.point` | layout | Position and growth | Screen | string | shownWhen | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, Style.lua | container frame position |
| 98 | `container.position.x` | layout | Position and growth | Screen | number | shownWhen | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, ContainerManager.lua … | container frame position |
| 99 | `container.position.y` | layout | Position and growth | Screen | number | shownWhen | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, ContainerManager.lua … | container frame position |
| 100 | `container.attach.container` | layout | Position and growth | Another container | number | shownWhen | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, ContainerManager.lua | container frame position |
| 101 | `container.attach.relPoint` | layout | Position and growth | Another container | string | shownWhen | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, ContainerManager.lua | container frame position |
| 102 | `container.attach.childPoint` | layout | Position and growth | Another container | string | shownWhen | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, ContainerManager.lua | container frame position |
| 103 | `container.attach.frame` | layout | Position and growth | Named frame | string | shownWhen | Anchors.lua | container frame position |
| 104 | `container.attach.relativePoint` | layout | Position and growth | Named frame | string | shownWhen | Anchors.lua, Anchors_Attach.lua | container frame position |
| 105 | `container.attach.point` | layout | Position and growth | Named frame | string | shownWhen | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, Style.lua | container frame position |
| 106 | `container.attach.x` | layout | Position and growth | Offset | number | shownWhen | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, ContainerManager.lua … | container frame position |
| 107 | `container.attach.y` | layout | Position and growth | Offset | number | shownWhen | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, ContainerManager.lua … | container frame position |
| 108 | `container.layout.axis` | layout | Position and growth | Growth | string | disabledIf | Anchors.lua, Anchors_Attach.lua, Container.lua, ContainerManager.lua | arrangement of the auras in the container |
| 109 | `container.layout.perLine` | layout | Position and growth | Growth | number | — | Anchors_Attach.lua, Container.lua | arrangement of the auras in the container |
| 110 | `container.layout.growH` | layout | Position and growth | Growth | string | disabledIf | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, Container.lua … | arrangement of the auras in the container |
| 111 | `container.layout.growV` | layout | Position and growth | Growth | string | disabledIf | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, Container.lua … | arrangement of the auras in the container |
| 112 | `container.layout.spacing` | layout | Position and growth | Growth | number | — | Anchors_Attach.lua, Container.lua | arrangement of the auras in the container |
| 113 | `container.layout.lineSpacing` | layout | Position and growth | Growth | number | — | Anchors_Attach.lua, Container.lua | arrangement of the auras in the container |
| 114 | `container.behavior.clickThrough` | layout | Mouse | — | bool | — | Style.lua | mouse: tooltip and clicks on the container |
| 115 | `container.behavior.tooltips` | layout | Mouse | Tooltips | bool | — | Style.lua | mouse: tooltip and clicks on the container |
| 116 | `container.behavior.tooltipInCombat` | layout | Mouse | Tooltips | bool | — | Style.lua | mouse: tooltip and clicks on the container |
| 117 | `container.behavior.tooltipAnchor` | layout | Mouse | Tooltips | string | — | Style.lua | mouse: tooltip and clicks on the container |
| 118 | `container.behavior.cancelOnRightClick` | layout | Mouse | Clicks | bool | — | Style.lua | mouse: tooltip and clicks on the container |
| 119 | `container.label.show` | layout | Label | — | bool | — | Container.lua, Style.lua | the container name label |
| 120 | `container.label.justifyH` | layout | Label | — | string | disabledIf | Anchors.lua, Anchors_Attach.lua | the container name label |
| 121 | `container.label.x` | layout | Label | — | number | disabledIf | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, ContainerManager.lua … | the container name label |
| 122 | `container.label.y` | layout | Label | — | number | disabledIf | Anchors.lua, Anchors_Attach.lua, Anchors_Snap.lua, ContainerManager.lua … | the container name label |
| 123 | `container.label.font.font` | layout | Label | Font | string | disabledIf | Container.lua, Style.lua | the container name label |
| 124 | `container.label.font.fontSize` | layout | Label | Font | number | disabledIf | Style.lua | the container name label |
| 125 | `container.label.font.fontColor` | layout | Label | Font | color | — | Style.lua | the container name label |
| 126 | `container.label.font.useClassColorFont` | layout | Label | Font | bool | disabledIf | Style.lua | the container name label |
| 127 | `container.label.font.fontFlags` | layout | Label | Font | string | disabledIf | Style.lua | the container name label |
| 128 | `container.label.font.fontShadow` | layout | Label | Font | bool | disabledIf | Style.lua | the container name label |
| 129 | `container.label.font.fontFromSkin` | layout | Label | Font | bool | disabledIf | Style.lua | the container name label |
| 130 | `container.label.font.fontColorFromSkin` | layout | Label | Font | bool | disabledIf | Style.lua | the container name label |
| 131 | `container.label.font.fontShadowFromSkin` | layout | Label | Font | bool | disabledIf | Style.lua | the container name label |
| 132 | `container.bars.width` | bars | General | Size | number | — | Preview.lua, Style.lua | bar: its body |
| 133 | `container.bars.height` | bars | General | Size | number | — | Preview.lua, Style.lua | bar: its body |
| 134 | `container.bars.barTexture` | bars | General | Fill | string | disabledIf | Style_Bars.lua | bar: its body |
| 135 | `container.bars.barAlpha` | bars | General | Fill | number | — | Style_Bars.lua | bar: its body |
| 136 | `container.bars.barColor` | bars | General | Fill | color | — | Style_Bars.lua | bar: its body |
| 137 | `container.bars.useClassColorBar` | bars | General | Fill | bool | — | Style_Bars.lua | bar: its body |
| 138 | `container.bars.barTextureFromSkin` | bars | General | Fill | bool | — | Style_Bars.lua | bar: its body |
| 139 | `container.bars.colorMode` | bars | General | Fill | string | — | Style_Bars.lua | bar: its body |
| 140 | `container.bars.drain` | bars | General | Fill | string | — | Style_Bars.lua | bar: its body |
| 141 | `container.bars.smooth` | bars | General | Fill | bool | — | Style_Bars.lua | bar: its body |
| 142 | `container.bars.barColorFromSkin` | bars | General | Fill | bool | — | Style_Bars.lua | bar: its body |
| 143 | `container.bars.spark` | bars | General | Spark | bool | — | Style_Bars.lua | bar: spark |
| 144 | `container.bars.sparkWidth` | bars | General | Spark | number | — | Style_Bars.lua | bar: spark |
| 145 | `container.bars.sparkColor` | bars | General | Spark | color | — | Style_Bars.lua | bar: spark |
| 146 | `container.bars.useClassColorSpark` | bars | General | Spark | bool | — | Style_Bars.lua | bar: spark |
| 147 | `container.bars.sparkTimeless` | bars | General | Spark | bool | — | Style_Bars.lua | bar: spark |
| 148 | `container.bars.bgTexture` | bars | Background and border | Background | string | disabledIf | Style_Bars.lua | bar: background |
| 149 | `container.bars.bgAlpha` | bars | Background and border | Background | number | — | Style_Bars.lua | bar: background |
| 150 | `container.bars.bgColor` | bars | Background and border | Background | color | — | Style_Bars.lua | bar: background |
| 151 | `container.bars.useClassColorBg` | bars | Background and border | Background | bool | — | Style_Bars.lua | bar: background |
| 152 | `container.bars.bgTextureFromSkin` | bars | Background and border | Background | bool | — | Style_Bars.lua | bar: background |
| 153 | `container.bars.bgColorFromSkin` | bars | Background and border | Background | bool | — | Style_Bars.lua | bar: background |
| 154 | `container.bars.bgColorMode` | bars | Background and border | Background | string | — | Style_Bars.lua | bar: background |
| 155 | `container.bars.borderShow` | bars | Background and border | Border | bool | disabledIf | Style_Border.lua, Style_Icons.lua | bar: border |
| 156 | `container.bars.borderStyle` | bars | Background and border | Border | string | disabledIf | Style_Border.lua | bar: border |
| 157 | `container.bars.borderSize` | bars | Background and border | Border | number | disabledIf | Style_Border.lua | bar: border |
| 158 | `container.bars.borderColor` | bars | Background and border | Border | color | — | Style_Border.lua | bar: border |
| 159 | `container.bars.useClassColorBorder` | bars | Background and border | Border | bool | — | Style_Bars.lua, Style_Border.lua, Style_Icons.lua | bar: border |
| 160 | `container.bars.borderStyleFromSkin` | bars | Background and border | Border | bool | — | Style_Border.lua | bar: border |
| 161 | `container.bars.borderColorFromSkin` | bars | Background and border | Border | bool | — | Style_Border.lua | bar: border |
| 162 | `container.bars.name.show` | bars | Name text | — | bool | solo | Container.lua, Style.lua, Style_Bars.lua, Style_Border.lua … | bar: name text |
| 163 | `container.bars.name.font` | bars | Name text | Font | string | disabledIf | Container.lua, FontPrimer.lua, Style.lua, Style_Text.lua … | bar: name text |
| 164 | `container.bars.name.fontSize` | bars | Name text | Font | number | — | Style.lua | bar: name text |
| 165 | `container.bars.name.fontColor` | bars | Name text | Font | color | — | Style.lua | bar: name text |
| 166 | `container.bars.name.useClassColorFont` | bars | Name text | Font | bool | — | Style.lua, Style_Text.lua | bar: name text |
| 167 | `container.bars.name.fontFlags` | bars | Name text | Font | string | — | Style.lua | bar: name text |
| 168 | `container.bars.name.fontShadow` | bars | Name text | Font | bool | disabledIf | Style.lua | bar: name text |
| 169 | `container.bars.name.fontFromSkin` | bars | Name text | Font | bool | — | Style.lua | bar: name text |
| 170 | `container.bars.name.fontColorFromSkin` | bars | Name text | Font | bool | — | Style.lua | bar: name text |
| 171 | `container.bars.name.fontShadowFromSkin` | bars | Name text | Font | bool | — | Style.lua | bar: name text |
| 172 | `container.bars.name.justify` | bars | Name text | Placement | string | — | Style.lua | bar: name text |
| 173 | `container.bars.name.point` | bars | Name text | Placement | string | — | Style.lua | bar: name text |
| 174 | `container.bars.name.x` | bars | Name text | Placement | number | — | ContainerManager.lua, Style.lua, Style_Bars.lua, Style_Text.lua | bar: name text |
| 175 | `container.bars.name.y` | bars | Name text | Placement | number | — | ContainerManager.lua, Style.lua, Style_Text.lua | bar: name text |
| 176 | `container.bars.time.show` | bars | Time text | — | bool | solo | Container.lua, Style.lua, Style_Bars.lua, Style_Border.lua … | bar: time text |
| 177 | `container.bars.time.font` | bars | Time text | Font | string | disabledIf | Container.lua, FontPrimer.lua, Style.lua, Style_Text.lua … | bar: time text |
| 178 | `container.bars.time.fontSize` | bars | Time text | Font | number | — | Style.lua | bar: time text |
| 179 | `container.bars.time.fontColor` | bars | Time text | Font | color | — | Style.lua | bar: time text |
| 180 | `container.bars.time.useClassColorFont` | bars | Time text | Font | bool | — | Style.lua, Style_Text.lua | bar: time text |
| 181 | `container.bars.time.fontFlags` | bars | Time text | Font | string | — | Style.lua | bar: time text |
| 182 | `container.bars.time.fontShadow` | bars | Time text | Font | bool | disabledIf | Style.lua | bar: time text |
| 183 | `container.bars.time.fontFromSkin` | bars | Time text | Font | bool | — | Style.lua | bar: time text |
| 184 | `container.bars.time.fontColorFromSkin` | bars | Time text | Font | bool | — | Style.lua | bar: time text |
| 185 | `container.bars.time.fontShadowFromSkin` | bars | Time text | Font | bool | — | Style.lua | bar: time text |
| 186 | `container.bars.time.justify` | bars | Time text | Placement | string | — | Style.lua | bar: time text |
| 187 | `container.bars.time.point` | bars | Time text | Placement | string | — | Style.lua | bar: time text |
| 188 | `container.bars.time.x` | bars | Time text | Placement | number | — | ContainerManager.lua, Style.lua, Style_Bars.lua, Style_Text.lua | bar: time text |
| 189 | `container.bars.time.y` | bars | Time text | Placement | number | — | ContainerManager.lua, Style.lua, Style_Text.lua | bar: time text |
| 190 | `container.bars.timeFormat` | bars | Time text | Countdown | string | — | Style.lua, Style_Bars.lua, Style_Text.lua | bar: time text (and duration tokens) |
| 191 | `container.bars.stacks.show` | bars | Stack text | — | bool | solo | Container.lua, Style.lua, Style_Bars.lua, Style_Border.lua … | bar: stacks text |
| 192 | `container.bars.stacks.font` | bars | Stack text | Font | string | disabledIf | Container.lua, FontPrimer.lua, Style.lua, Style_Text.lua … | bar: stacks text |
| 193 | `container.bars.stacks.fontSize` | bars | Stack text | Font | number | — | Style.lua | bar: stacks text |
| 194 | `container.bars.stacks.fontColor` | bars | Stack text | Font | color | — | Style.lua | bar: stacks text |
| 195 | `container.bars.stacks.useClassColorFont` | bars | Stack text | Font | bool | — | Style.lua, Style_Text.lua | bar: stacks text |
| 196 | `container.bars.stacks.fontFlags` | bars | Stack text | Font | string | — | Style.lua | bar: stacks text |
| 197 | `container.bars.stacks.fontShadow` | bars | Stack text | Font | bool | disabledIf | Style.lua | bar: stacks text |
| 198 | `container.bars.stacks.fontFromSkin` | bars | Stack text | Font | bool | — | Style.lua | bar: stacks text |
| 199 | `container.bars.stacks.fontColorFromSkin` | bars | Stack text | Font | bool | — | Style.lua | bar: stacks text |
| 200 | `container.bars.stacks.fontShadowFromSkin` | bars | Stack text | Font | bool | — | Style.lua | bar: stacks text |
| 201 | `container.bars.stacks.justify` | bars | Stack text | Placement | string | — | Style.lua | bar: stacks text |
| 202 | `container.bars.stacks.point` | bars | Stack text | Placement | string | — | Style.lua | bar: stacks text |
| 203 | `container.bars.stacks.x` | bars | Stack text | Placement | number | — | ContainerManager.lua, Style.lua, Style_Bars.lua, Style_Text.lua | bar: stacks text |
| 204 | `container.bars.stacks.y` | bars | Stack text | Placement | number | — | ContainerManager.lua, Style.lua, Style_Text.lua | bar: stacks text |
| 205 | `container.bars.icon` | bars | Icon | Icon | string | — | Preview.lua, Style.lua, Style_Bars.lua, Style_Border.lua … | bar: its icon |
| 206 | `container.bars.iconSize` | bars | Icon | Icon | number | shownWhen | Style.lua, Style_Text.lua | bar: its icon |
| 207 | `container.bars.iconGap` | bars | Icon | Icon | number | shownWhen | Style_Bars.lua, Style_Text.lua | bar: its icon |
| 208 | `container.bars.iconZoom` | bars | Icon | Icon | number | shownWhen | Style.lua | bar: its icon |
| 209 | `container.bars.iconBorderShow` | bars | Icon | Icon border | bool | shownWhen | Style_Border.lua | bar: its icon |
| 210 | `container.bars.iconBorderStyle` | bars | Icon | Icon border | string | disabledIf / shownWhen | Style_Border.lua | bar: its icon |
| 211 | `container.bars.iconBorderSize` | bars | Icon | Icon border | number | disabledIf / shownWhen | Style_Border.lua | bar: its icon |
| 212 | `container.bars.iconBorderColor` | bars | Icon | Icon border | color | shownWhen | Style_Border.lua | bar: its icon |
| 213 | `container.bars.useClassColorIconBorder` | bars | Icon | Icon border | bool | shownWhen | Style.lua, Style_Border.lua | bar: its icon |
| 214 | `container.bars.iconBorderStyleFromSkin` | bars | Icon | Icon border | bool | shownWhen | Style_Border.lua | bar: its icon |
| 215 | `container.bars.iconBorderColorFromSkin` | bars | Icon | Icon border | bool | shownWhen | Style_Border.lua | bar: its icon |
| 216 | `container.bars.expiringColorOn` | bars | Pandemic | Time color | bool | — | Style.lua, Style_Text.lua | bar: time text color in the pandemic window |
| 217 | `container.bars.expiringThreshold` | bars | Pandemic | Time color | number | — | Style.lua, Style_Text.lua | bar: time text color in the pandemic window |
| 218 | `container.bars.expiringColor` | bars | Pandemic | Time color | color | — | Style.lua, Style_Text.lua | bar: time text color in the pandemic window |
| 219 | `container.bars.pandemic` | bars | Pandemic | Highlight | bool | — | Style_Bars.lua, Style_Icons.lua | bar: pandemic-window wash (engine) |
| 220 | `container.bars.pandemicColor` | bars | Pandemic | Highlight | color | — | Style_Bars.lua, Style_Icons.lua | bar: pandemic-window wash (engine) |
| 221 | `container.icons.width` | icons | General | Size | number | — | Preview.lua, Style.lua | icon: its body |
| 222 | `container.icons.height` | icons | General | Size | number | — | Preview.lua, Style.lua | icon: its body |
| 223 | `container.icons.zoom` | icons | General | Size | number | — | Style_Icons.lua | icon: its body |
| 224 | `container.icons.borderShow` | icons | Border | Border | bool | — | Style_Border.lua, Style_Icons.lua | icon: border |
| 225 | `container.icons.borderStyle` | icons | Border | Border | string | disabledIf | Style_Border.lua | icon: border |
| 226 | `container.icons.borderSize` | icons | Border | Border | number | disabledIf | Style_Border.lua | icon: border |
| 227 | `container.icons.borderColor` | icons | Border | Border | color | — | Style_Border.lua | icon: border |
| 228 | `container.icons.useClassColorBorder` | icons | Border | Border | bool | — | Style_Bars.lua, Style_Border.lua, Style_Icons.lua | icon: border |
| 229 | `container.icons.borderStyleFromSkin` | icons | Border | Border | bool | — | Style_Border.lua | icon: border |
| 230 | `container.icons.borderColorFromSkin` | icons | Border | Border | bool | — | Style_Border.lua | icon: border |
| 231 | `container.icons.dispelBorder` | icons | Border | Border | bool | — | Style_Icons.lua | icon: dispel-type coloring |
| 232 | `container.icons.cooldown` | icons | General | Cooldown | bool | — | Style_Icons.lua | icon: cooldown swipe |
| 233 | `container.icons.cooldownReverse` | icons | General | Cooldown | bool | — | Style_Icons.lua | icon: cooldown swipe |
| 234 | `container.icons.cooldownEdge` | icons | General | Cooldown | bool | — | Style_Icons.lua | icon: cooldown swipe |
| 235 | `container.icons.swipeAlpha` | icons | General | Cooldown | number | — | Style_Icons.lua | icon: cooldown swipe |
| 236 | `container.icons.blizzardNumbers` | icons | General | Cooldown | bool | — | Style_Icons.lua | icon: cooldown swipe |
| 237 | `container.icons.time.show` | icons | Time text | — | bool | solo | Container.lua, Style.lua, Style_Bars.lua, Style_Border.lua … | icon: time text |
| 238 | `container.icons.time.font` | icons | Time text | Font | string | disabledIf | Container.lua, FontPrimer.lua, Style.lua, Style_Text.lua … | icon: time text |
| 239 | `container.icons.time.fontSize` | icons | Time text | Font | number | — | Style.lua | icon: time text |
| 240 | `container.icons.time.fontColor` | icons | Time text | Font | color | — | Style.lua | icon: time text |
| 241 | `container.icons.time.useClassColorFont` | icons | Time text | Font | bool | — | Style.lua, Style_Text.lua | icon: time text |
| 242 | `container.icons.time.fontFlags` | icons | Time text | Font | string | — | Style.lua | icon: time text |
| 243 | `container.icons.time.fontShadow` | icons | Time text | Font | bool | disabledIf | Style.lua | icon: time text |
| 244 | `container.icons.time.fontFromSkin` | icons | Time text | Font | bool | — | Style.lua | icon: time text |
| 245 | `container.icons.time.fontColorFromSkin` | icons | Time text | Font | bool | — | Style.lua | icon: time text |
| 246 | `container.icons.time.fontShadowFromSkin` | icons | Time text | Font | bool | — | Style.lua | icon: time text |
| 247 | `container.icons.time.justify` | icons | Time text | Placement | string | — | Style.lua | icon: time text |
| 248 | `container.icons.time.point` | icons | Time text | Placement | string | — | Style.lua | icon: time text |
| 249 | `container.icons.time.x` | icons | Time text | Placement | number | — | ContainerManager.lua, Style.lua, Style_Bars.lua, Style_Text.lua | icon: time text |
| 250 | `container.icons.time.y` | icons | Time text | Placement | number | — | ContainerManager.lua, Style.lua, Style_Text.lua | icon: time text |
| 251 | `container.icons.timeFormat` | icons | Time text | Countdown | string | — | Style.lua, Style_Bars.lua, Style_Text.lua | icon: time text (and duration tokens) |
| 252 | `container.icons.stacks.show` | icons | Stack text | — | bool | solo | Container.lua, Style.lua, Style_Bars.lua, Style_Border.lua … | icon: stacks text |
| 253 | `container.icons.stacks.font` | icons | Stack text | Font | string | disabledIf | Container.lua, FontPrimer.lua, Style.lua, Style_Text.lua … | icon: stacks text |
| 254 | `container.icons.stacks.fontSize` | icons | Stack text | Font | number | — | Style.lua | icon: stacks text |
| 255 | `container.icons.stacks.fontColor` | icons | Stack text | Font | color | — | Style.lua | icon: stacks text |
| 256 | `container.icons.stacks.useClassColorFont` | icons | Stack text | Font | bool | — | Style.lua, Style_Text.lua | icon: stacks text |
| 257 | `container.icons.stacks.fontFlags` | icons | Stack text | Font | string | — | Style.lua | icon: stacks text |
| 258 | `container.icons.stacks.fontShadow` | icons | Stack text | Font | bool | disabledIf | Style.lua | icon: stacks text |
| 259 | `container.icons.stacks.fontFromSkin` | icons | Stack text | Font | bool | — | Style.lua | icon: stacks text |
| 260 | `container.icons.stacks.fontColorFromSkin` | icons | Stack text | Font | bool | — | Style.lua | icon: stacks text |
| 261 | `container.icons.stacks.fontShadowFromSkin` | icons | Stack text | Font | bool | — | Style.lua | icon: stacks text |
| 262 | `container.icons.stacks.justify` | icons | Stack text | Placement | string | — | Style.lua | icon: stacks text |
| 263 | `container.icons.stacks.point` | icons | Stack text | Placement | string | — | Style.lua | icon: stacks text |
| 264 | `container.icons.stacks.x` | icons | Stack text | Placement | number | — | ContainerManager.lua, Style.lua, Style_Bars.lua, Style_Text.lua | icon: stacks text |
| 265 | `container.icons.stacks.y` | icons | Stack text | Placement | number | — | ContainerManager.lua, Style.lua, Style_Text.lua | icon: stacks text |
| 266 | `container.icons.expiringColorOn` | icons | Pandemic | Time color | bool | — | Style.lua, Style_Text.lua | icon: time text color in the pandemic window |
| 267 | `container.icons.expiringThreshold` | icons | Pandemic | Time color | number | — | Style.lua, Style_Text.lua | icon: time text color in the pandemic window |
| 268 | `container.icons.expiringColor` | icons | Pandemic | Time color | color | — | Style.lua, Style_Text.lua | icon: time text color in the pandemic window |
| 269 | `container.icons.pandemic` | icons | Pandemic | Highlight | bool | — | Style_Bars.lua, Style_Icons.lua | icon: pandemic-window wash (engine) |
| 270 | `container.icons.pandemicColor` | icons | Pandemic | Highlight | color | — | Style_Bars.lua, Style_Icons.lua | icon: pandemic-window wash (engine) |
| 271 | `container.text.autoSize` | text | General | Size | bool | — | Style.lua, Style_Text.lua | text line: its body |
| 272 | `container.text.width` | text | General | Size | number | disabledIf | Preview.lua, Style.lua | text line: its body |
| 273 | `container.text.height` | text | General | Size | number | disabledIf | Preview.lua, Style.lua | text line: its body |
| 274 | `container.text.template` | text | General | Text template | string | — | Style_Text.lua, TextTemplate.lua | text line: its body |
| 275 | `container.text.justifyH` | text | General | Placement | string | — | Style_Text.lua, Style_TextGlow.lua, TextTemplate.lua | text line: its body |
| 276 | `container.text.justifyV` | text | General | Placement | string | — | Style_Text.lua | text line: its body |
| 277 | `container.text.x` | text | General | Placement | number | — | ContainerManager.lua, Style.lua, Style_Bars.lua, Style_Text.lua | text line: its body |
| 278 | `container.text.y` | text | General | Placement | number | — | ContainerManager.lua, Style.lua, Style_Text.lua | text line: its body |
| 279 | `container.text.font.font` | text | Font | Font | string | disabledIf | Container.lua, FontPrimer.lua, Style.lua, Style_Text.lua … | text line: its font/glow |
| 280 | `container.text.font.fontSize` | text | Font | Font | number | — | Style.lua | text line: its font/glow |
| 281 | `container.text.font.fontColor` | text | Font | Font | color | — | Style.lua | text line: its font/glow |
| 282 | `container.text.font.useClassColorFont` | text | Font | Font | bool | — | Style.lua, Style_Text.lua | text line: its font/glow |
| 283 | `container.text.font.fontFlags` | text | Font | Font | string | — | Style.lua | text line: its font/glow |
| 284 | `container.text.font.fontShadow` | text | Font | Font | bool | disabledIf | Style.lua | text line: its font/glow |
| 285 | `container.text.font.fontFromSkin` | text | Font | Font | bool | — | Style.lua | text line: its font/glow |
| 286 | `container.text.font.fontColorFromSkin` | text | Font | Font | bool | — | Style.lua | text line: its font/glow |
| 287 | `container.text.font.fontShadowFromSkin` | text | Font | Font | bool | — | Style.lua | text line: its font/glow |
| 288 | `container.text.glow` | text | Font | Glow | bool | — | Container_Twins.lua, Style.lua, Style_TextGlow.lua | text line: its font/glow |
| 289 | `container.text.glowColor` | text | Font | Glow | color | — | Style_TextGlow.lua | text line: its font/glow |
| 290 | `container.text.useClassColorGlow` | text | Font | Glow | bool | — | Style_TextGlow.lua | text line: its font/glow |
| 291 | `container.text.glowColorFromSkin` | text | Font | Glow | bool | — | Style_TextGlow.lua | text line: its font/glow |
| 292 | `container.text.glowIntensity` | text | Font | Glow | number | disabledIf | Style_TextGlow.lua | text line: its font/glow |
| 293 | `container.text.glowThickness` | text | Font | Glow | number | disabledIf | Container_Twins.lua, Style_TextGlow.lua | text line: its font/glow |
| 294 | `container.text.glowX` | text | Font | Glow | number | disabledIf | Container_Twins.lua, Style_TextGlow.lua | text line: its font/glow |
| 295 | `container.text.glowY` | text | Font | Glow | number | disabledIf | Container_Twins.lua, Style_TextGlow.lua | text line: its font/glow |
| 296 | `container.text.timeFormat` | text | General | Text template | string | — | Style.lua, Style_Bars.lua, Style_Text.lua | text line: time text (and duration tokens) |
| 297 | `container.text.dispelTypeColor` | text | Font | Dispel type | bool | disabledIf | Style_Text.lua | text line: dispel-type coloring |
| 298 | `container.text.dispelBackdrop` | text | Font | Dispel type | bool | — | Style_Text.lua | text line: dispel-type coloring |
| 299 | `container.text.dispelBackdropAlpha` | text | Font | Dispel type | number | disabledIf | Style_Text.lua | text line: dispel-type coloring |
| 300 | `container.text.dispelEdge` | text | Font | Dispel type | bool | — | Style_Text.lua | text line: dispel-type coloring |
| 301 | `container.text.dispelEdgeSize` | text | Font | Dispel type | number | disabledIf | Style_Text.lua | text line: dispel-type coloring |
| 302 | `container.text.icon` | text | Icon | Icon | string | — | Preview.lua, Style.lua, Style_Bars.lua, Style_Border.lua … | text line: its icon |
| 303 | `container.text.iconSize` | text | Icon | Icon | number | shownWhen | Style.lua, Style_Text.lua | text line: its icon |
| 304 | `container.text.iconGap` | text | Icon | Icon | number | shownWhen | Style_Bars.lua, Style_Text.lua | text line: its icon |
| 305 | `container.text.iconZoom` | text | Icon | Icon | number | shownWhen | Style.lua | text line: its icon |
| 306 | `container.text.iconBorderShow` | text | Icon | Icon border | bool | shownWhen | Style_Border.lua | text line: its icon |
| 307 | `container.text.iconBorderStyle` | text | Icon | Icon border | string | disabledIf / shownWhen | Style_Border.lua | text line: its icon |
| 308 | `container.text.iconBorderSize` | text | Icon | Icon border | number | disabledIf / shownWhen | Style_Border.lua | text line: its icon |
| 309 | `container.text.iconBorderColor` | text | Icon | Icon border | color | shownWhen | Style_Border.lua | text line: its icon |
| 310 | `container.text.useClassColorIconBorder` | text | Icon | Icon border | bool | shownWhen | Style.lua, Style_Border.lua | text line: its icon |
| 311 | `container.text.iconBorderStyleFromSkin` | text | Icon | Icon border | bool | shownWhen | Style_Border.lua | text line: its icon |
| 312 | `container.text.iconBorderColorFromSkin` | text | Icon | Icon border | bool | shownWhen | Style_Border.lua | text line: its icon |
| 313 | `container.text.expiringColorOn` | text | Pandemic | Time color | bool | disabledIf | Style.lua, Style_Text.lua | text line: time text color in the pandemic window |
| 314 | `container.text.expiringThreshold` | text | Pandemic | Time color | number | disabledIf | Style.lua, Style_Text.lua | text line: time text color in the pandemic window |
| 315 | `container.text.expiringColor` | text | Pandemic | Time color | color | — | Style.lua, Style_Text.lua | text line: time text color in the pandemic window |
| 316 | `container.text.expiringBlink` | text | Pandemic | Time color | bool | disabledIf | Style.lua, Style_Text.lua | text line: time text color in the pandemic window |
| 317 | `container.text.anim` | text | Animation | Loop | string | — | Style_Text.lua, Style_TextGlow.lua | text line: loop animation |
| 318 | `container.text.animSpeed` | text | Animation | Loop | number | shownWhen | Style_Text.lua | text line: loop animation |
| 319 | `container.text.animIntensity` | text | Animation | Loop | number | shownWhen | Style_Text.lua | text line: loop animation |
| 320 | `container.text.animBounce` | text | Animation | Loop | number | shownWhen | Style_Text.lua | text line: loop animation |

### Library drop-ins

| Drop-in | Rows | Where its `page`, `group` and words come from |
|---|---|---|
| `H.MasterControls` (`settings/General.lua:54`) | 1–8, plus the Reset position and Reset all settings pair from the `masterTail` afterGroup hook | `page = "general"`. The group is the library's `MASTER_GROUP` (*Master controls*), and every label and tooltip is the composer's (options-ui-§15). The host binds behavior by path |
| `H.FontGroup` | the Font block on Name, Time and Stack text (Bars, Icons), Text → Font, Layout → Label | the host's spec gives the page, group and subgroup. The words are the composer's (options-ui-§16) |
| `H.BarGroup` | Bars → Fill, and Bars → Background (a bar block on the background leaves) | the host's spec |
| `H.BorderGroup` | Bars → Border, Bars → Icon border, Icons → Border, Text → Icon border | the host's spec. The Border style tooltip is replaced through `tooltips` (B2-3) |
| `H.ColorPair` | Spark color, Glow color | the host's spec |
| `H.AppearanceTab` (`settings/General.lua:295`) | 19–26 (all `skipRender`) | a host tab keyed by the *Appearance* group, drawn by the library as the **Skin** tab, last (skinning-§3). Its words are the library's |
| `BuildLandingPage` (`settings/About.lua`) | none | the landing page (options-ui-§5) |
| AceConfigDialog Profiles | none | `settings/Profiles.lua` (options-ui-§3) |

### Host tabs and hooks

| Page or section | `opts.tabs` | Hooks |
|---|---|---|
| General | Presets (`before = Blizzard frames`), Spell categories (`before = Dispel colors`), Dispel colors (keyed by its group), Skin (keyed by Appearance, `before = false`) | `afterGroup[Master controls] = masterTail` (the reset pair) |
| Containers → General | General (keyed by its group), drawing its rows with `afterGroup[General] = afterRows` (Duplicate and Delete, then *Copy settings from*) | none |
| Filters | Categories (keyed), Overrides (`before = Situations`), Situations (keyed) | `pairWith[maxDuration]` (presets), `afterGroup[General]` (the engine note and the priority block), `intro` (engine warnings) |
| Layout | Position and growth (keyed): the attach rows, the facing-growth hint, then a builder-drawn *Growth* heading over `withoutSubgroup` copies (`settings/Layout.lua:756-771`) | `pairWith` (frame picker) |
| Bar style | none | none |
| Icon style | none | none |
| Text style | General (keyed): the Size rows, the fit note, a heading-only copy of *Text template*, the template picker, Custom, Time format, Preview, Placement and its notes, and *Template reference* (`settings/Text.lua:361-384`) | `afterGroup[Icon] = iconNote`, `afterGroup[Pandemic] = pandemicNote` |

**Defaults buttons.** General restores the General rows of the profile, and skips the minimap row
and the account latch (`vetoedFromPanelReset`, `settings/OptionsSetup.lua:45`). Its tooltip says so.
Containers restores the rail entry selected on the left (`H.RestoreDefaults(ctx.activeSection)`,
`settings/Containers.lua:281`). Its tooltip is the options-ui-§13 sentence followed by a second
sentence, *On General: Enable this container, Unit, Aura type and Style; its name is kept.*

**Optional-library registration.** No page skips registration when an optional library is missing.
Each builder returns nil only without `Settings.RegisterCanvasLayoutSubcategory`.

### Duplicates

None. Every control is drawn once.

- *Test mode* is one row. The launcher menu's *Test mode* entry and `/am test` write it through the
  same writer, `Preview.SetTestMode`.
- *Weapon slots* (General → Spell categories, `enchantSlots.*`) and the *Weapon enchants* category
  (Filters → Categories) are two different settings. The first is the profile's data source. The
  second is each container's Show or Hide. Each names the other's location in its tooltip
  (`locales/enUS.lua:339-340`).
- *Dispel colors* (General) is one palette read by two surfaces. Every row that reads it names
  `the General page > Dispel colors`.

### Location strings (`locales/enUS.lua`, ` > ` paths)

`:132`, `:797` (General page > Dispel colors); `:137` (**Text style > Font**); `:212`, `:223`, `:226`,
`:633` (General page > Spell categories); `:323`, `:324`, `:339`, `:340` (Filters > Categories);
`:427`, `:429` (the General page > Master controls); `:800`, `:802`, `:806` (General page > Dispel
colors); `:899` (**General > Presets**). The two in bold are touched below: `:137` because its tab is
renamed, and `:899` because it breaks the location-string rule (side finding S-1). Dependent-row
tails: *Needs Show cooldown swipe.* on Blizzard countdown numbers (same tab).

## 1.2 The renderer's rules, read from LibKa0s v1.129.0

- **Tab order.** `partition` buckets every row of the page by `group`, in first-seen declaration order
  (`libs/LibKa0s/OptionsTabbed.lua:45-56`). `collectTabs` makes one tab per group in that order
  (`:93-100`). The TOC load order of the settings files, and the declaration order inside each file,
  therefore decide the strip. A row's group is counted for its tab even when the row is
  `skipRender`.
- **Host tabs.** A host tab keyed by a group takes that group's place and may relabel it. Any other
  host tab is inserted before its `before` key, or appended at the end (`OptionsTabbed.lua:83-115`).
- **Subsection headings.** `startSubgroup` draws `O.Section(row.subgroup)` whenever a row's
  subgroup differs from the last one drawn (`libs/LibKa0s/OptionsFlow.lua:107-112`). The tracker is
  cleared only at a group boundary (`:91`). A subgroup that comes back after another one therefore
  draws its heading twice. The heading is drawn before the `skipRender` test (`:368-371`), so a
  subgroup made only of `skipRender` rows still draws its heading.
- **Rows with no `subgroup`.** No heading is drawn (`:108`) and the tracker is not reset. An unheaded
  row that follows a subgroup is drawn under that subgroup's heading. This is how a master switch
  leads a tab unheaded, and it is why an unheaded row must come first.
- **Hooks.** `endSubgroup` runs after a subgroup's last row, then `endGroup` runs after the group's
  last row. Both flush the pending line first, both fire once per render, and both run for a
  `skipRender` last row too (`OptionsFlow.lua:160-191`, `:383-384`). A host-drawn widget moves with
  the hook it is keyed by.
- **Composer extras** (`libs/LibKa0s/OptionsCompose.lua:311-324`): an `extra` row keeps its own `path` and
  takes the block's page, group and subgroup. `MasterControls` appends extras after the canonical
  rows (`libs/LibKa0s/OptionsComposeMaster.lua:218`), before the reset pair that its afterGroup hook draws.

## 1.3 Diagnosis

Each point gives its evidence: the row, its tab and the surface it changes. "Stays" means the point
was checked and needs no change.

**D-1. Bar style has seven tabs under a nav rail.** The strip reads General · Background and border ·
Name text · Time text · Stack text · Icon · Pandemic (`settings/Bars.lua:27-28`). options-ui-§13
(U-06b) asks for at most six on a page with a rail, because its strip is about 120 px narrower, and
says to merge tabs past that. The seventh tab exists because one surface, the bar, is split across
two tabs. General holds its Size, Fill and Spark. *Background and border* holds its Background and
Border. options-ui-§16 (U-10a) names exactly this shape: a status-bar surface has **one** tab with
*Fill*, *Background* and *Border*, and not a tab per group. A player looking for the bar's border
finds it one tab away from the bar's fill, under a name that does not say "bar".

**D-2. Three subsection headings restate their tab** (options-ui-§7, MUST: "A `subgroup` MUST NOT
restate its tab's name, stems included").
- Bar style → **Icon** tab, subsection **Icon** (rows 205–208, `settings/Bars.lua:174-182`), then
  **Icon border** (209–215, `:187`). Text style → **Icon** tab: the same two (302–312,
  `settings/Text.lua:451-465`). The player clicks *Icon* and reads *Icon* again, then *Icon border*.
- Icon style → **Border** tab, subsection **Border** (224–231, `settings/Icons.lua:46`). The tab holds
  one subject, the border block and its dispel-color option. A one-subject tab needs no heading
  (options-ui-§7: "a tab holding a checkbox and a slider about one thing needs no heading").
- Text style → **Font** tab, subsection **Font** (279–287, `settings/Text.lua:388`). The tab also holds
  *Glow* and *Dispel type*, so it is the whole look of the text, not only its font.
  options-ui-§16 (U-10d): "A tab styling a surface's text is named *Text*". The *Font* heading is the
  composed block's own name and stays.

**D-3. Layout → Label: three setting rows sit unheaded below the master switch.** *Show name label*
(119) leads unheaded, as options-ui-§7 allows a master switch to. *Justify*, *X offset* and
*Y offset* (120–122, `settings/Layout.lua:566-580`) follow it with no heading, and then comes the
*Font* subsection. options-ui-§7 (U-05b): the leading master switch "is the only **setting** row that
may" sit unheaded. Every other text element in the addon (Name, Time and Stack text on Bars and Icons)
reads *Show* / *Font* / *Placement*. The Label tab reads *Show* / (placement, unheaded) / *Font*.

**D-4. General → Blizzard frames is a one-line tab.** Two checkboxes, *Hide Blizzard buffs* and
*Hide Blizzard debuffs* (9–10, `settings/General.lua:140-154`), draw as one line.
options-ui-§13 (U-06a, SHOULD): "A tab holds at least two lines. A section of one line is a
subsection of a related tab". None of the listed exceptions applies: it is not the first tab, not
Keybindings, not the only tab and not a host editor. For an aura-frame replacement, hiding Blizzard's
own buff and debuff frames is an addon-wide switch the player looks for beside *Enable Aura Master*.
That is the case options-ui-§15's `extra` slot exists for: at most two such switches, appended after
the canonical set.

**D-5. Containers → General: two setting rows lead the tab unheaded.** *Name* (29) and *Enable this
container* (30) share the first line with no heading. *What it shows, and how* (31–33) follows
(`settings/Containers.lua:56-80`). Only the enable switch qualifies as the leading master switch
(options-ui-§7, U-05b). *Name* is the container's identity, and it is the one row that the owner's
feedback #2 layout put first. This is a judgment call, so it is raised as an open decision rather
than decided.

**D-6. Checked and kept.**
- *Pandemic* holds rows for two surfaces: the time text's color (*Time color*) and the engine's wash
  over the bar or icon (*Highlight*). That is the design guideline's own case. A feature with its own
  switches that reaches more than one surface gets its own tab. The tab is named for the feature, in
  all three style sections, and two subsections keep the surfaces apart. **Stays.**
- *Spell categories* (General) holds the inputs to each container's Filters → Categories verdict, so
  one decision's inputs are split across two pages. They are profile-wide lists, shared by every
  container. On the Containers page, whose band retargets every row to the selected container
  (options-ui-§14), they would read as one container's setting. Each side's tooltip and its *See
  spells* link name the other's location. **Stays.**
- *Position and growth* leads with *Attach to* (95), unheaded. It is a selector: its value picks
  which of the *Screen*, *Another container* and *Named frame* subsections is drawn (options-ui-§22).
  It does not turn everything below it off, because *Growth* always shows. options-ui-§7 admits a
  leading master switch and says nothing of a leading selector. **Stays**, and the gap is recorded
  for the standard (`02_PROPOSAL.md`, *Side findings*). The same reading covers *Effect* under
  Text style → Animation, which leads its tab's only subsection.
- *Mouse* leads with *Click-through* (114). It overrides every other row of the tab (no tooltips, no
  clicks), so it is the tab's master switch (item 020). *Clicks* is a one-row subsection (118), which
  options-ui-§7 (U-05c) says SHOULD merge. Merging it would put *Right-click to cancel* under the
  *Tooltips* heading, a different subject, and *Clicks* names that subject. **Stays.**
- *Countdown* (Time text on Bars and Icons, `timeFormat`) is a one-row subsection. It sits between
  *Placement* and the next tab. Merged into *Placement*, it would sit under a heading about position.
  **Stays.**
- Filters → General draws *What to show* and *Order and cap* (item 020, AUR-L02). Neither restates
  General. **Stays.**
- Landing, Profiles and the Master controls set are not reorganized (options-ui-§5, §3, §15).
