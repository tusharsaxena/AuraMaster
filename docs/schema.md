# Schema — what is persisted

Two SavedVariables globals (`AuraMasterDB`, `AuraMasterPerfDB`, `AuraMaster.toc:7`) and nothing else
(savedvariables-§4). Every default is hardcoded in exactly one file, `defaults/Profile.lua`
(savedvariables-§2); the settings schema reads its defaults from there rather than repeating them.

## `AuraMasterDB` — the AceDB database

Created by `NS.InitDB` (`core/Database.lua:292`) as `AceDB:New("AuraMasterDB", NS.defaults, true)`:
the third argument puts every character on the shared `Default` profile until the player chooses
otherwise (`docs/profiles.md`).

### `profile` — per profile

| Key | Type | Default | Meaning |
|---|---|---|---|
| `enabled` | bool | `true` | Enable Aura Master — gates every container |
| `visibility` | string | `"always"` | General visibility: `always` / `inCombat` / `outOfCombat` / `never` |
| `scale` | number | `1.0` | Master scale, multiplied into each container's own |
| `alpha` | number | `1.0` | Master opacity (the row's label; the path stays `alpha`), multiplied into each container's own |
| `locked` | bool | `true` | Lock frame; unlocked shows the drag handles and an outline; live auras keep drawing |
| `hideBlizzardBuffs` | bool | `false` | Reparent `BuffFrame` away (out of combat) |
| `hideBlizzardDebuffs` | bool | `false` | Reparent `DebuffFrame` away (out of combat) |
| `general` | map | `{ fade = true, fadeIn = 0.2, fadeOut = 0.2, toolScale = 1 }` | General → Window (LibKa0s#98): whether this addon's windows and displays fade, and the fade-in and fade-out times in seconds (0 to 1, 0 = at once). Read by the library's fader at every show and hide (`NS.RegisterFade`). `toolScale` (LibKa0s#167) is Tool window scale, the size of the library's own windows for this addon (0.5 to 2), read through the same source. Additive: no schema step |
| `categorySpells` | map | `{}` | `[categoryKey] = { [spellId] = true (added) \| false (removed) }`, layered over the client's starter lists (`defaults/Categories_Retail.lua` or `defaults/Categories_Forever.lua`) and shared by every container (schema v2) and edited on General → Spell categories. Written whole through the `categorySpells` carve-out |
| `dispelColors` | map | the palette below | One color per dispel type (`Magic`, `Curse`, `Disease`, `Poison`, `Bleed`; no `None` since schema v5, feedback #7) for a bar's fill or background colored by dispel type (an icon's dispel border keeps Blizzard's own colors); shared by every container (schema v2) and edited on General → Dispel colors |
| `enchantSlots` | map | `{ mainHand = true, offHand = true, ranged = true }` | Which weapon slots the `weaponEnchants` category draws (schema v3, B3); shared by every container, like `categorySpells`. A container showing enchants with every slot off falls back to all three |
| `userCategories` | map | `{}` | `[categoryKey] = { key =, name =, auraType = "HELPFUL" \| "HARMFUL" }` — one record per category the player made (schema v6, issue #10). The key is `user` plus ten base-36 characters, minted by `Cat.NewUserKey` and never moved again, so a rename is a `name` write alone. `Cat.SyncUserCategories` materializes each record into `Cat.HELPFUL`/`Cat.HARMFUL`, the container template and the schema; a record whose key falls outside the reserved `user` namespace, or whose aura type or name is unusable, is SKIPPED and left on disk (`Cat.UnusableUserRecords` is what the panel offers to forget). The spell list is not here — it is `categorySpells[key]`, like every other category's |
| `userCategoryOrder` | array | `{}` | The user categories' declaration order, and their only ordering source (`pairs` over the records varies between logins, and the compiler emits one engine group per shown category in declaration order). Reconciled against the records on every sync, exactly as `containerOrder` is against `containers`: dangling keys dropped, duplicates dropped, records with no entry appended in key order |
| `containers` | map | `{}` | `[id] = container` (the template below); written at runtime only by `modules/ContainerManager.lua`, and on load by `Database.PrepareProfile` (repair and first-run seeding) |
| `containerOrder` | array | `{}` | Container ids in display order |
| `nextContainerId` | number | `1` | The next id to hand out |
| `skin` | table | `{ source = "ka0s", skin = NS.DEFAULT_SKIN, ignorePanel = true, ignoreFonts = false, font = "", texture = "", outline = "hud", pickerSeen = false, fullSkinReset = false }` | The skin this addon wears (skinning-§2: per addon, per profile), drawn by General → Skin and written only through `NS.WriteSkinChoice` (`core/SkinSetup.lua`), which writes each half through `NS.SetByPath`. `source` is `ka0s` or `eui` (EllesmereUI); `skin` is a registered Ka0s skin key, starting on the client's default skin (`NS.DEFAULT_SKIN`, `Skin:DefaultSkin()` read once in `core/SkinSetup.lua`: `forever` on WoW Forever, `ka0s` on Retail and without the library); `ignorePanel` and `ignoreFonts` are the Scope's two exceptions; `font` and `texture` are LibSharedMedia keys over the skin's default (`""` keeps the skin's); `outline` is the Skin tab's Font outline, `all`, `hud` (the default since LibKa0s v1.83.0, D-10; a stored choice stays) or `off` (LibKa0s v1.82.0, ruling D-06), applied with `Skin:SetOutline` at load, on every profile event and on its row's write; `pickerSeen` is the first-run skin picker's memory; `fullSkinReset` is the record of schema v16's step, with no row. Eight skip-render rows of the General page's Appearance group, so `/am get\|set skin.*` reaches each |
| `seeded` | bool | `false` | The first containers (the Simple preset, schema v19) have been created once; deleting them all does not bring them back |
| `presets` | table | `{ pickerSeen = false }` | `modules/Presets.lua`'s own key; the local `profilePresets` (and `Presets.RecordSeed`) make the table when a profile has none yet. `pickerSeen`: this profile has closed the first-run preset picker; the picker is due while this or the account's `global.presets.pickerSeen` (below) is unset (presets spec section 18.5). A skipRender settings row (`settings/General.lua`, the twin of `skin.pickerSeen`), so `/am get\|set\|reset presets.pickerSeen` reaches it; written through `NS.SetByPath` by `Presets.MarkPickerSeen` (every close the player makes of the picker: Apply, Not now, the close control, Escape, and `/am preset <name>` with the window up), and set on every profile already `seeded` by the schema v19 step; every such close sets the account's latch too. `seedPrint` has no default: a number, the fingerprint of the containers and order the Simple seed wrote, written by `Presets.RecordSeed` (from `Database.PrepareProfile`, after the seed) and cleared by `Presets.MarkPickerSeen`; the first-run picker skips its Replace confirm only while the player's own containers still match it (`Presets.SeedUntouched`). `previewSnapshot` has no default: present only while a preset preview is up, it holds deep copies of `containers`, `containerOrder`, `nextContainerId`, `userCategories`, `userCategoryOrder` and `categorySpells`. Written by `Presets.BeginPreview` (a pick on the picker or the Presets tab takes it), cleared by `Presets.EndPreview` (keep, or a restore: Not now, Stop preview, a tab leave, combat, and `Presets.Apply` over a preview) and by the local `restoreInto`, which `Presets.RestoreStaleSnapshot` (a profile event) and `Presets.RestoreStaleSnapshots` (the login, before the ladder) reach |

### `global` — account-wide

| Key | Type | Default | Meaning |
|---|---|---|---|
| `schemaVersion` | number | `0` | The migration stamp (savedvariables-§1), owned by `NS.RunMigrations`. Defaults to 0, never the current version: AceDB backfills the default onto a legacy account with no stamp, and strips a stored value equal to its default at logout; 0 is safe against both. See Migration path |
| `minimap` | table | `{ hide = false }` | **LibDBIcon-1.0's own table**, handed straight to `:Register` (launcher-§3). Owned by `core/LauncherSetup.lua`, which hands it to `LibKa0s-Launcher-1.0` as the descriptor's `minimap` field. The CLI row is `global.minimap.shown` (inverted onto `hide` by `settings/Schema.lua`); `hide` and `minimapPos` are storage, not rows. `hide` is the Minimap button row's storage; `minimapPos` is written by LibDBIcon-1.0 when the player drags the button, through the LibKa0s-Launcher seam, and no addon code writes it (named non-setting state, `docs/ARCHITECTURE.md` → Settings Schema). Global, not profile, on purpose: a profile switch must not move the player's buttons. Surviving a reset is a separate guarantee and a property of the setting rather than of the store (launcher-§3): neither `Reset all settings` nor General's **Defaults** button may un-hide a button the player hid, and the second of those would have, so the options descriptor vetoes the row. Nothing seeds it but this declaration (architecture-§5) |
| `presets` | table | `{ pickerSeen = false }` | The first-run preset picker's **account** latch (presets spec section 18.5): `pickerSeen` is true once the picker was closed on any profile of this account, so a player whose profiles predate the presets (the v19 step marked each one seen) is offered it exactly once, on whatever profile is active. A skipRender row on General (`global.presets.pickerSeen`, `settings/General.lua`), resolved against `db.global` by `settings/Schema.lua`'s `resolveRoot` and `NS.DefaultFor`; written through `NS.SetByPath` by `Presets.MarkPickerSeen`, beside the profile's `presets.pickerSeen`, on every close the player makes. General's Defaults leaves it alone (`vetoedFromPanelReset`, `settings/OptionsSetup.lua`); `/am reset global.presets.pickerSeen` names it. No migration: an account from before it reads the default |
| `timedSpells` | map | `{}` | `[spellId] = true` for every buff `modules/TimedSpells.lua` has seen carry a duration; account-wide because it is a fact about the game. Learned data, not a setting: written at runtime only by its owner, `modules/TimedSpells.lua` (`TS.Scan` learns, `TS.Forget` behind `/am forgettimed` empties it), and backfilled on load by `NS.RunMigrations`. Named in `docs/ARCHITECTURE.md` → Settings Schema (architecture-§5) |

## The container template

A container is created at runtime, so it cannot be an AceDB default. `NS.CONTAINER_TEMPLATE`
(`defaults/Profile.lua:194`) is deep-copied for every new container (`Database.NewContainerData`), and
every stored container is backfilled from it on load (`Database.PrepareProfile`, below). Each stored
container also carries its own `id`. The render path reads its fallbacks from the template too: a leaf
that is missing or garbage when a container is drawn falls back to the template's value for that same
path, never to a number restated in `modules/`.

### Identity

| Key | Default | Values |
|---|---|---|
| `name` | `"Container"` (a new one becomes `"Container N"`) | any non-blank string, unique across the registry |
| `enabled` | `true` | bool |
| `unit` | `"player"` | `player`, `target`, `focus`, `pet` |
| `auraType` | `"HELPFUL"` | `HELPFUL`, `HARMFUL` (`ENCHANT` retired by schema v5) |
| `style` | `"bars"` | `bars`, `icons`, `text` |

### `filter`

| Key | Default | Meaning |
|---|---|---|
| `categories` | every category key → `"show"` | `[categoryKey] = "show" \| "hide"` (schema v3); built from `NS.Categories.DefaultStates()`, so a key added later backfills as Show — which is how a category the player creates reaches every stored container, `Cat.CreateUserCategory` running `Database.PrepareProfile` itself so the key is there before the grid is next drawn. A delete clears the key from every container of every stored profile (`Cat.DeleteUserCategory`). Show is a positive claim, not merely "not excluded" — see `docs/ARCHITECTURE.md` → Filter priority. Since v2 one `healing` key stands where `coreHealing` and `lesserHealing` were |
| `whitelist` | `{}` | `[spellId] = true` — always shown; beats the blacklist (owner's 2026-09-15 filter-priority revision, `modules/FilterCompiler.lua` rank 1) |
| `blacklist` | `{}` | `[spellId] = true` — never shown, unless the whitelist also names it |
| `castBy` | `"any"` | `any`, `mine`, `others` |
| `durationMode` | `"any"` | `any`, `timed`, `timeless` |
| `maxDuration` | `0` | seconds; `0` is no limit |
| `hidePermanentEnchants` | `true` | skip enchants that never expire; lives on the Categories group since schema v3 (B3) |
| `sortMethod` | `"expirationOnly"` | `default`, `expiration`, `expirationOnly`, `name`, `nameOnly`, `bigDefensive`, `important`, `unitFrameDebuff`, `applied` |
| `sortDirection` | `"normal"` | `normal`, `reverse` |
| `maxAuras` | `0` | per group; `0` is no limit |
| `situations.npcs` / `.players` | `"every"` / `"every"` | `every`, `blizzard`: where Blizzard won't apply spell lists (filter situations S2), what NPCs and players draw — every aura once, or only the Blizzard categories set to Show. Validated; their rows take the `view` effect. No schema step: the load backfill stamps them into every stored container |
| `zones.none` / `.party` / `.scenario` / `.raid` / `.pvp` / `.arena` | `true` (all six) | bool: the `IsInInstance()` instance types the container shows in (Open world, Dungeons, Scenarios and delves, Raids, Battlegrounds, Arenas; filter situations S3). Validated; their rows take the `visibility` effect |
| `visibility` | `"always"` | `always`, `inCombat`, `outOfCombat`: the container's own combat rule (settings review 2026-12-30, D-2), beside the profile's `visibility`; both must allow. Validated; its row takes the `visibility` effect. No schema step: the load backfill stamps it into every stored container |
| `unitFilter.kind` / `.reaction` | `"all"` / `"all"` | `all`, `npc`, `player` / `all`, `friendly`, `neutral`, `hostile`: the Unit type gate (filter situations S6), which units a target or focus container shows for, by `UnitIsPlayer` and by `UnitReaction(unit, "player")` in three bands; ignored on player and pet containers. Validated; their rows take the `visibility` effect |

### `position` and `attach`

| Key | Default | Meaning |
|---|---|---|
| `position.point` / `.relativePoint` | `"CENTER"` / `"CENTER"` | Screen placement, used in `screen` mode; set by dragging |
| `position.x` / `.y` | `0` / `0` | Pixels; a new container is staggered down by `(id - 1) % 8 × 30` |
| `attach.mode` | `"screen"` | `screen`, `container`, `frame` |
| `attach.container` | `0` | target container id (`0` = none) |
| `attach.frame` | `""` | target global frame name |
| `attach.point` / `.relativePoint` | `"TOPLEFT"` / `"BOTTOMLEFT"` | corners for the `frame` mode |
| `attach.childPoint` / `.relPoint` | absent / absent | the points a container attached to another joins it by, in the `container` mode (batch 11 G2): its own point and the parent's, absolute WoW points (`TOPLEFT` … `BOTTOMRIGHT`), each absent for **Automatic** and never declared in the template, so a backfill never stamps a pick. Their rows (Parent container anchor point, This container anchor point) are `nilAs = "auto"`: the panel and `/am get` read an absent point as `auto`, the row's default is `auto`, and `auto` is written as absent (`NS.DefaultFor`, `NS.GetSetting`); `/am set` takes the nine names in any case or `auto` (the row's `cliParse`). Automatic takes the matching half of the default pair (`Anchors.AutoPoints`, G3), so one picked point leaves the other automatic. A pair that is one of batch 9's nine sides under the parent's growth keeps that side's seam and spread; any other is free, placed at X/Y alone (`Anchors.AttachEdge`, G5). A stored value that is not one of the nine points is read as Automatic on load (`normalizeAttach`). Written by schema v11 from the old `attach.edge` |
| `attach.x` / `.y` | `0` / `0` | offsets for the `frame` mode; in the `container` mode a nudge added on top of the seam gap, which is the child's own `layout.spacing` (its `lineSpacing` when it fills rows) along the chain, and its gap across (`spacing` when it fills rows, `lineSpacing` when it fills columns) on a side (`Anchors.SeamOffset`, batch 8 SS-1/SS-2, batch 9 AP-2). The template's `0` / `-4` before schema v8 |
| `attach.edge` | removed by v11 | batch 9's side, `"<side>-<align>"` relative to the chain's flow (E2). Schema v11 dropped `after-start` and converted every other side to `attach.childPoint` / `.relPoint`; nothing reads it after the ladder |

### `layout` and `behavior`

| Key | Default | | Key | Default |
|---|---|---|---|---|
| `layout.axis` | `"vertical"` | | `behavior.tooltips` | `true` |
| `layout.growH` | `"right"` | | `behavior.tooltipAnchor` | `"ANCHOR_BOTTOMLEFT"` |
| `layout.growV` | `"down"` | | `behavior.tooltipInCombat` | `true` |
| `layout.spacing` | `2` | | `behavior.clickThrough` | `false` |
| `layout.lineSpacing` | `2` | | `behavior.cancelOnRightClick` | `true` |
| `layout.perLine` | `0` (one line) | | | |
| `layout.scale` | `1.0` | | | |
| `layout.alpha` | `1.0` | | | |
| `layout.strata` | `"MEDIUM"` | | | |
| `layout.level` | `5` | | | |

### `label`

The optional name label (batch 8 NL-1..NL-4, owner feedback #8). Additive: `Database.PrepareProfile`
backfills it onto every stored container, so it needs no schema step.

| Key | Default | Meaning |
|---|---|---|
| `label.show` | `false` | draw the container's `name` where its drag strip sits, locked or unlocked; while unlocked the strip moves out past it (D6) |
| `label.justifyH` | `"AUTO"` | `"LEFT"`, `"CENTER"` or `"RIGHT"` once picked (batch 9 LJ-1). `"AUTO"` (`C.LABEL_JUSTIFY_AUTO`) is no pick: the style's default, Bars and Text `CENTER`, Icons `LEFT` (`RIGHT` when growing left, mirrored for a follower on its parent's behind side, whose label lines up with the edge that faces the parent), resolved by `Anchors.LabelJustify` and never written. A value, not nil, so the row's path resolves against the template (architecture-§5); an unknown stored value reads as `"AUTO"` |
| `label.x` / `.y` | `0` / `0` | pixels, a nudge from that spot (-200 to 200) |
| `label.font` | the six font leaves, `"Ka0s Prototype"` 12, gold `{ r=1, g=0.82, b=0, a=1 }`, `"@skin"` (From skin), no shadow, no class color, and `fontFromSkin`, `fontColorFromSkin` and `fontShadowFromSkin` `true` | the strip's own look; a class color follows the container's unit; while `fontFromSkin` is on the label draws in the skin's `hud.font` and the stored face is kept, not read (X3); `fontColorFromSkin` draws `hud.label` |

### `bars`

| Key | Default | Key | Default |
|---|---|---|---|
| `width` | `220` | `height` | `18` |
| `barTexture` | `"Ka0s Default"` | `barAlpha` | `1.0` |
| `barTextureFromSkin` | `true` (the fill draws the skin's `bar.texture`; `barTexture` is kept, not read, X3) | | |
| `barColor` | `{ r=0.20, g=0.55, b=0.95, a=1 }` | `useClassColorBar` | `false` |
| `barColorFromSkin` | `false` (on: the fill draws the skin's `bar.fill`; a class color comes first; schema v17, SF-AM-3, the owner's override of 2026-11-22) | | |
| `colorMode` | `"static"` (`static`, `dispel`: tinted by the profile's `dispelColors`) | | |
| `drain` | `"left"` (`left`, `right`) | `smooth` | `false` |
| `bgTexture` | `"Ka0s Default"` | `bgAlpha` | `1.0` |
| `bgTextureFromSkin` | `true` (the background draws the skin's `bar.texture`; `bgTexture` is kept, not read, X3) | | |
| `bgColor` | `{ 0, 0, 0, 0.5 }` | `useClassColorBg` | `false` |
| `bgColorFromSkin` | `false` (on: the background draws the skin's `bar.bg`; schema v17, SF-AM-2, the owner's override of 2026-11-22) | | |
| `bgColorMode` | `"static"` (`static`, `dispel`: tinted by the profile's `dispelColors`, feedback #7) | | |
| `borderShow` | `true` (schema v17, SF-AM-2) | `borderStyle` | `"Solid"` |
| `borderSize` | `1` | `borderColor` | `{ 0, 0, 0, 1 }` |
| `borderStyleFromSkin` | `true` (`S.BarBorder`: a skin's None leaves `borderShow`, `borderStyle` and `borderSize` the player's; its real `bar.borderStyle` and `bar.borderSize` win over all three) | `borderColorFromSkin` | `false` (on: `bar.border`; schema v17, SF-AM-2: dark in every skin, an owner override, U-9 of 2026-11-20) |
| `useClassColorBorder` | `false` | `icon` | `"LEFT"` (`LEFT`, `RIGHT`, `NONE`) |
| `iconSize` | `0` (= bar height) | `iconGap` | `1` |
| `iconZoom` | `0.08` | `iconBorderShow` | `false` |
| `iconBorderStyle` | `"Solid"` | `iconBorderSize` | `1` |
| `iconBorderColor` | `{ 0, 0, 0, 1 }` | `useClassColorIconBorder` | `false` |
| `iconBorderStyleFromSkin` | `true` (`icon.borderStyle` and the owner token `am.iconBorderSize`; a skin's None leaves the stored style and thickness; `iconBorderShow` stays the player's) | `iconBorderColorFromSkin` | `false` (on: `icon.border`; schema v17, SF-AM-3, the owner's override of 2026-11-22) |
| `spark` | `true` | `sparkWidth` | `8` |
| `sparkColor` | `{ 1, 1, 1, 0.9 }` | `useClassColorSpark` | `false` |
| `sparkTimeless` | `true` (`false`: no spark on an aura without a duration) | `name` | text block: size 11, `LEFT`, x 4, y 0, justify `LEFT` |
| `time` | text block: size 11, `RIGHT`, x −4, y 0, justify `RIGHT` | `stacks` | text block: size 10, `BOTTOMRIGHT`, x −1, y 1, justify `RIGHT` |
| `timeFormat` | `"blizzard"` (`blizzard`, `short`, `long`) | `expiringColorOn` | `false` |
| `expiringThreshold` | `5` | `expiringColor` | `{ 1, 0.25, 0.25, 1 }` |
| `pandemic` | `false` | `pandemicColor` | `{ 1, 0.85, 0.10, 1 }` |

The profile's `dispelColors` defaults (`C.DEFAULT_DISPEL_COLORS`, `core/Constants.lua:325`): Magic `{0.20, 0.60, 1.00}`, Curse `{0.60, 0.00, 1.00}`, Disease
`{0.60, 0.40, 0.00}`, Poison `{0.00, 0.60, 0.00}`,
Bleed `{0.80, 0.10, 0.10}`, all alpha 1. An aura
with no dispel type takes the surface's own color instead (feedback #7); schema v5 clears a stored
`None` leaf.

### `icons`

| Key | Default | Key | Default |
|---|---|---|---|
| `width` | `32` | `height` | `32` |
| `zoom` | `0.08` | `dispelBorder` | `true` |
| `borderShow` | `true` | `borderStyle` | `"Solid"` |
| `borderSize` | `1` | `borderColor` | `{ 0, 0, 0, 1 }` |
| `useClassColorBorder` | `false` | `cooldown` | `true` |
| `borderStyleFromSkin` | `true` (`icon.borderStyle`; a skin's None leaves the stored style and thickness) | `borderColorFromSkin` | `false` (on: `icon.border`; schema v17, SF-AM-3, the owner's override of 2026-11-22) |
| `cooldownReverse` | `false` | `cooldownEdge` | `true` |
| `swipeAlpha` | `0.6` | `blizzardNumbers` | `false` |
| `time` | text block: size 11, `BOTTOM`, x 0, y −12, justify `CENTER` | `stacks` | text block: size 11, `BOTTOMRIGHT`, x −1, y 1, justify `RIGHT` |
| `timeFormat` | `"blizzard"` | `expiringColorOn` | `false` |
| `expiringThreshold` | `5` | `expiringColor` | `{ 1, 0.25, 0.25, 1 }` |
| `pandemic` | `false` | `pandemicColor` | `{ 1, 0.85, 0.10, 1 }` |

### `text`

The Text style (issue #2). `autoSize` (true: Size to fit, batch 8 AS-1..AS-3 -- the size follows
the line's content, `Style.Text.AutoSize`, and `width`/`height` stand only when it cannot be measured;
Text-only, batch 9 E6: schema v8 stamps `false` on every Text container stored before it, and v9
removes the value from bars and icons containers), `width` (220), `height` (16); `template`
(`"$spellname$[ x$stacks$][ - $remainingduration$]"`, validated by `modules/TextTemplate.lua`; a
refused stored template draws the default); `justifyH` (`"LEFT"`; `"CENTER"` on a template of more
than one piece STACKS it, one centered row per field, text outside `[ ]` not drawn — feedback #1,
`Style.Text.Stacked`), `justifyV` (`"MIDDLE"`), `x` (2), `y` (0); `font` (the six canonical font leaves, `fontFromSkin` and
`fontShadowFromSkin` `true` and `fontColorFromSkin` `false` (SF-AM-3, schema v17), size 12); `timeFormat` (`"blizzard"`); the icon — `icon` (`"NONE"`), `iconSize` (0 = the line's height),
`iconGap` (2), `iconZoom` (0.08) and the composed icon-border block (`iconBorderShow` false,
`iconBorderStyle` `"Solid"`, `iconBorderStyleFromSkin` true, `iconBorderSize` 1, `iconBorderColor`
black, `iconBorderColorFromSkin` false since schema v17, `useClassColorIconBorder` false); the loop — `anim` (`"none"`, `"pulse"`, `"blink"`, `"bounce"`), `animSpeed` (1.0 s per cycle),
`animIntensity` (0.3, the lowest alpha), `animBounce` (3 px); the pandemic window — `expiringColorOn`
(false), `expiringThreshold` (5), `expiringColor`, `expiringBlink` (false); by dispel type (feedback
#7, each opt-in) — `dispelTypeColor` (false: the `$dispeltype$` word in the profile's `dispelColors`),
`dispelBackdrop` (false), `dispelBackdropAlpha` (0.35), `dispelEdge` (false), `dispelEdgeSize` (1 px);
the glow behind the text (text glow, owner 2026-10-15; glyph glow addendum 2026-10-16: a ring of
glow-colored copies of each letter, drawn live by `C.TEXT_GLOW_TWINS` twin engines; off, and added to
the font's outline and shadow, never in place of them) — `glow` (false; on or off is part of the
structure key, so it builds or retires the twins), `glowColor` (black, `{ 0, 0, 0, 1 }`),
`glowColorFromSkin` (false since schema v17, SF-AM-1, black in every skin, an owner override, U-10 of 2026-11-20; on: the owner token `am.textGlow`, black under Ka0s
Default and `glow.color` under every other skin), `useClassColorGlow` (false, the swatch's class-color companion), `glowIntensity` (1, 0.05 to 1:
each copy's alpha is the color's alpha × it), `glowThickness` (2, 1 to 6 px: the ring's radius),
`glowX` (1) and `glowY` (-1), -20 to 20 px, shifting the whole ring; the defaults are the owner's
(2026-11-14; 0.5, 4, -4 and 0 before), set to the look the glow should have when turned on although it
ships off.
An existing container gains the block, and these leaves, by the ordinary backfill; there is no
schema-version bump.

### The text block

Every Bars and Icons text element (`bars.name`, `bars.time`, `bars.stacks`, `icons.time`,
`icons.stacks`) has the six canonical font leaves (options-ui-§16) and then its placement: `show`
(`true`), `font` (`"Ka0s Prototype"`), `fontSize`, `fontColor` (`{ 1, 1, 1, 1 }`),
`useClassColorFont` (`false`), `fontFlags` (`"@skin"`, From skin: the Skin tab's Font outline decides,
LibKa0s v1.82.0, ruling D-07; any other value is the client flag drawn as picked), `fontShadow`
(`false`), then the face's
"Use the skin's font" companion `fontFromSkin` (`true`: the face is the skin's `hud.font` and `font` is
kept, not read; X3, DECISIONS D2 of the skinning rollout), `point`, `x`, `y`, `justify` (the Text
style's `text.font` carries the six font leaves and the three companions only). `fontColorFromSkin`
(`true`: the skin's `hud.text`, or `hud.label` on the name label; `false` on the Text style's `text.font`,
SF-AM-3) and `fontShadowFromSkin` (`true`: the
skin's HUD shadow, or none) each keep their stored value for when they go off. A class color comes
first. Sizes take no companion (cause L11). While
`fontFromSkin` is on the text draws at `S.HudFontSize(fontSize)`, the stored size scaled by the skin's
HUD size over Ka0s Default's (D-09), so it is as wide in every skin; the stored `fontSize` is never
rewritten, and with the companion off, or under Ignore fonts, it draws as stored.

## The first containers

A brand-new profile is seeded once with the **Simple** preset in **Bars** (schema v19, presets spec
section 7): `seedStarters` in `core/Database.lua` builds it with `NS.PresetData.Build("simple", "bars",
w, h)` on UIParent's size and hands the specs to `NS.PresetData.Realize`, the same walk
`Presets.Apply` makes, so a stack member attaches to the id its head took. Only the writer differs:
the seed writes the profile being prepared, merging each spec over the template, where Apply goes
through `ContainerManager.Create`.

| Name | Unit | Type | Style | Where |
|---|---|---|---|---|
| [01] Player buffs (all) | player | HELPFUL | bars | The right-hand cluster's outermost column's head, hung from the center line and moved left only where it would end nearer the right edge than 10 (presets spec section 18.2); every buff but the weapon enchants |
| [02] Weapon enchants | player | HELPFUL | bars | Attached under Player buffs (all); only the `weaponEnchants` category |
| [03] Player debuffs (all) | player | HARMFUL | bars | Attached beside it, its top right to Player buffs (all)'s top left; every debuff |

Each name carries its number in the owner's order (presets spec section 17.4); the name after it is
localized, the number is not.

Before v19 a new profile got four starter containers instead (Player buffs, Player debuffs, Target
debuffs (mine), Player cooldowns); a profile seeded with them keeps them. The headless harness still
hands that set to the first profile each test environment prepares, as a fixture
(`tests/starters_fixture.lua`).

## Session state (not persisted)

`NS.State` (`core/State.lua`): `debug` (the console's logging flag), `activeContainerId` (which
container every `container.` path resolves against) and `testMode` (every container shows its
placeholder auras; switched only by `Preview.SetTestMode`, ended when combat starts or the addon stands
down). All three reset
at every `/reload`. Unlocking does not preview: it makes containers draggable while live auras keep
drawing. The schema reaches the session state through two `sessionOnly` rows, `state.debugConsole`
and `state.testMode`, which write nothing to the database.

## `AuraMasterPerfDB` — the capture ring

A second top-level global, owned by `LibKa0s-Perf-1.0` and named in `core/PerfSetup.lua:37`. It
holds the most recent in-game perf captures in the library's record schema, outside the AceDB tree
so a profile copy, reset or switch never touches it (performance-§5). This addon writes nothing to
it directly. Recorded data a vendored library writes, not a setting: its owner (`core/PerfSetup.lua`)
and its one writer (the library's `P.Save`, behind `/am perf finish`) are named in
*Settings schema, registries and named non-setting state*, below (architecture-§5).

## Settings schema, registries and named non-setting state

`NS.Schema` holds **325** rows (as measured on 2026-12-31) across seven pages: General 32 (its Window tab's three `general.*` fade rows and `general.toolScale`, its Dispel colors tab's five, its
Spell categories tab's three `enchantSlots` rows, its Skin tab's eight `skin.*` rows and the preset picker's two skipRender
latches, `presets.pickerSeen` and `global.presets.pickerSeen`, among them), Containers 5 (`N-1`, batch 7 — split
out of General's own tab), Filters 58, Layout 41 (the Label tab's thirteen among them, batch 8 and B9 LJ-1; batch 9's Side row replaced by batch 11's two anchor-point rows),
Bars 89, Icons 50 and Text 50 (its `autoSize` among them; the 34 "Use the skin's ..." companions, the
`...FromSkin` rows, are spread across Layout, Bars, Icons and Text). The
AceConfig-drawn Profiles page carries none. That is the count on a profile with no categories of the
player's own; **the schema is a live table, not a frozen one**, and each user category adds one
`container.filter.categories.<key>` row at runtime (`NS.RegisterSchemaRows(rows, beforePath)` inserts
it in schema order, `NS.UnregisterSchemaRows(pred)` takes it down again on a profile switch, and
`NS.Schema` is rebuilt in place so the live reference the options descriptor and the CLI hold stays
the same table — the rest of this file). It drives the panel,
`/am list|get|set|reset` and the resets; one write seam, `NS.SetByPath` (`settings/Schema.lua:867`),
is where the panel, the CLI, the Defaults buttons and a drag handle all land. It resolves the
container, validates against it, runs the row's optional `normalize` hook, writes, reacts and
announces, in that order.
The name row's hook stores container names unique, case-insensitively. A bulk copy or reset (a page's
Defaults, Reset all, `ContainerManager.CopyFrom`, `ContainerManager.ResetPositions`) runs inside
`NS.Bulk`'s bracket: the seam mutes its per-row `[Set]` line, tallies the rows each write changed as
it stores them, and the act logs one `[Set] <act> <scope>: N rows` line. An act that an error stops
still logs that line once, ending ` (stopped by an error)`. A whole-profile reset is logged by
`NS.OnProfileReset` alone, as `[Set] reset profile '<name>' to defaults` with no row count
(debug-logging-§10 allows omitting it). A reset re-seeds the starter containers, so counting rows not
at default would overcount. AceDB also gives no hook before the wipe, so the Profiles page's reset
cannot cheaply snapshot the rows it changes (this file, `docs/profiles.md`).

Almost every row belongs to one container, so container rows use a **relative path**:
`container.bars.width` resolves against the container the settings banner has selected
(`NS.State.activeContainerId`), falling back to the first one. Addon-wide rows keep absolute paths
(`enabled`, `hideBlizzardBuffs`). **Two rows resolve outside the profile entirely.**
`global.presets.pickerSeen` is the preset picker's account latch, read and written in `db.global` as
stored (above). `global.minimap.shown` names LibDBIcon's own key in the GLOBAL store,
`global.minimap.hide`, so the seam answers and writes it directly, inverting on the way (the path and the row say shown, the
stored key says hidden) and telling `NS.Launcher` so the button moves at once. A row's `default` is never typed in a page file —
`NS.RegisterSchemaRows` stamps it from `defaults/Profile.lua`, and `NS.ValidateSchema` proves every
path resolves. Three whole-set carve-outs (`container.filter.whitelist`, `.blacklist`, and the
profile-wide `categorySpells`) and nine whole-section paths (`container.filter`, `.layout`, `.behavior`,
`.label`, `.position`, `.bars`, `.icons`, `.text`, `.attach`) are written through the same seam and
normalized there. A drag, a drop's attach or detach, a copy between containers, a position reset and a
delete's fallback to the screen all write that way.

The addon holds one structural registry, the containers (architecture-§5). No schema row addresses
it, and none can, since a row is a leaf.

- **Storage keys:** the profile's `containers` (members keyed by numeric id, each stamped with its
  `c.id`), `containerOrder` (display order), `nextContainerId` (the id counter) and `seeded` (the
  sentinel recording that first-run seeding has run).
- **Registry writer:** `modules/ContainerManager.lua`. `ContainerManager.Create`, `.Delete` and
  `.Duplicate` (through `Create`) make every runtime membership change, and
  `Database.NewContainerData` mints the id and stamps `c.id` for it. `NewContainerData` has no
  other caller, so it is part of the writer. `ContainerManager.RestoreSnapshot` is the writer's
  fourth act: it puts back, ids included, the `containers`, `containerOrder` and `nextContainerId`
  that `ContainerManager.Snapshot` copied before a preset preview (`modules/Presets.lua`), and hands
  the snapshot's category half to that registry's own writer, `Cat.RestoreUserCategories`.
- **Load pass:** `Database.PrepareProfile` (`core/Database.lua`), run from `NS.RunMigrations` at
  initialization and from `NS.OnProfileChanged` on AceDB's profile changed, copied and reset
  callbacks, and from nowhere else. Ahead of it in both paths, a preset preview a /reload, a crash or
  a profile event interrupted is restored: `Presets.RestoreStaleSnapshots` at the top of
  `NS.RunMigrations` (every stored profile, before the ladder), and `Presets.RestoreStaleSnapshot` at
  the top of `core/AuraMaster.lua`'s `prepareProfile` (the profile just left and the one now active).
  Both go through `ContainerManager.RestoreSnapshot`, quiet, so the pass that follows prepares what
  came back. The pass itself runs `seedStarters`, `normalizeKeys`, `backfillContainers`
  (which also runs `normalizeAttach` on each container: a stored `attach.childPoint` or
  `attach.relPoint` that is not one of the nine WoW points is removed, so it reads as Automatic, with
  one `[Migrate]` debug line), the `nextContainerId` bump and `rebuildOrder`.

A member field a row addresses goes through `NS.SetByPath` with a container id even when
ContainerManager is the caller: rename, copy-from, position reset and a delete's fallback to the
screen. The per-container `container.filter.whitelist` and `.blacklist` sets, and the profile-wide
`categorySpells` set, are values the seam takes whole at its carve-out paths, not registries. Only
its named writer and load pass write the registry, so it is compliant and carries no Documented
deviations row.

The addon holds a second structural registry since issue #10, the player's own spell categories. No
schema row addresses the registry itself; the row each member GETS is an ordinary category row.

- **Storage keys:** the profile's `userCategories` (one record per category, keyed by a `user…` key
  that is minted once and never moves) and `userCategoryOrder` (declaration order, their only
  ordering source). The member's spell list is not part of the registry — it is
  `categorySpells[key]`, the same carve-out every other category's edits live in.
- **Registry writer:** `defaults/UserCategories.lua`. `Cat.CreateUserCategory`, `Cat.RenameUserCategory`,
  `Cat.DeleteUserCategory` and `Cat.ForgetUnusableUserRecords` make every membership change, and
  `Cat.NewUserKey` mints the key for `Create` and has no other caller. `Cat.RestoreUserCategories`
  puts back a preset preview's snapshot of `userCategories`, `userCategoryOrder` and `categorySpells`
  whole (the copy `Cat.SnapshotUserCategories` took), called only by `ContainerManager.RestoreSnapshot`;
  in play, on the active profile, the spell edits go back through `NS.SetByPath("categorySpells", ...)`
  after the records are stored and synced; a quiet restore (the login, a profile event, a profile not in
  use after a switch) writes `categorySpells` directly, because the carve-out's normalizer reads the
  active profile's records, which are not in place at those moments. Nothing else writes a record,
  and **nothing anywhere writes `rec.auraType` but `Create`**, which is what makes a category's aura
  type immutable: it is the absence of an act rather than a refusal.
- **Load pass:** `Cat.SyncUserCategories(profile)`, run from `NS.RunMigrations` after the whole schema
  ladder and before `Database.PrepareProfile`, from `core/AuraMaster.lua`'s `prepareProfile` (so a
  profile switch, copy and reset all pass through it), and from each act above. In both of the first
  two paths it runs after the stale preview restore (`Presets.RestoreStaleSnapshots` before the
  ladder, `Presets.RestoreStaleSnapshot` first in `prepareProfile`), whose quiet
  `Cat.RestoreUserCategories` leaves the materializing to it. It tears the previous
  set down and builds the new one as ONE act over four mirrors — the two definition lists, the
  container template's `filter.categories`, and the schema rows — because a stale definition left
  behind makes `Cat.IsSpellCategory(deadKey)` true and quietly takes ids out of the complement
  `Uncategorized` is defined against. Not at panel render: a row that existed only while the panel was
  open would be invisible to `/am get|set|list`, to a page's Defaults and to the resets.

**Materialized into the shipped lists, deliberately.** A stored record becomes an ordinary
`spells`-kind definition inside `Cat.HELPFUL` or `Cat.HARMFUL`, inserted in front of that aura type's
Weapon enchants or Uncategorized row. Every reader was then already correct for it: `Cat.Find` and
therefore `Cat.AuraTypeOf`'s key form, `modules/FilterCompiler.lua`'s `categorizedUnion`,
`settings/Filters.lua`'s grids, the CLI. The alternative — a parallel path per reader — would have
been five places to keep in agreement rather than one rebuild per profile change. **The keys live in a
reserved `user` namespace** (`Cat.IsUserKey`) that no shipped key may take, asserted by
`tests/test_defaults.lua`; a stored record outside it is refused rather than materialized, because a
record keyed `healing` is a claim on a shipped category's identity and the next sync's teardown would
take the SHIPPED category's container-template entry down with it.

The surfaces this added, all read by name rather than duplicated:

| Surface | Answers |
|---|---|
| `Cat.AuraTypeOf(defOrKey)` | Which aura type a category holds, from `def.auraType` or through `Cat.Find` |
| `Cat.LabelOf(def)` | A category's name AS SHOWN — a shipped label routed through `NS.L`, a user label never. THE labeling rule; every drawing site asks it, and the panel's `(yours)` marker wraps it rather than copying it |
| `Cat.IsUserCategory(defOrKey)` / `Cat.IsUserKey(key)` | Whether the player made it; whether a key sits in the reserved namespace (structural, not a guess at how the key was made) |
| `Cat.CreateUserCategory` / `RenameUserCategory` / `DeleteUserCategory` | The three acts, each refusing anything without a stored record and anything outside the namespace |
| `Cat.SnapshotUserCategories` / `Cat.RestoreUserCategories` | The category half of a preset preview's snapshot and its exact restore, asked for only by `ContainerManager.Snapshot` and `.RestoreSnapshot` |
| `Cat.UnusableUserRecords` / `Cat.ForgetUnusableUserRecords` | The records the sync refuses, and the way to be rid of them |
| `Cat.SanitizeUserName` / `Cat.CharCount` / `Cat.USER_NAME_MAX` | The stored form of a player-supplied name, capped in CHARACTERS — the same count `EditBox:SetMaxLetters` applies, so the box and the store cannot disagree |
| `Cat.SyncUserCategories` / `Cat.UserCategoryOrder` / `Cat.HasUserRecord` / `Cat.UserKeysInUse` / `Cat.NewUserKey` / `Cat.UserCategoryNameTaken` | The load pass, the order reconcile, the record test `settings/Schema.lua` asks before a `categorySpells` write, and the key machinery |
| `Database.EachProfile(db, fn)` | Every stored profile, the inactive ones included — the schema ladder's own walk, published so the delete sweep reaches the same set rather than growing a second walk that drifts |
| `NS.CategoryRow(def)` | One category's Show/Hide row, exported by `settings/Filters.lua` so the runtime rows are built by the same function as the shipped ones |
| `NS.RegisterSchemaRows(rows, beforePath)` / `NS.UnregisterSchemaRows(pred)` | Insert rows in schema order, and remove them again |
| `FC.ClaimingCategories(Cat, auraType, filter, edits, id)` | Which categories hold a spell id — `ExplainSpell`'s own answer, published so the overlap guardrail cannot drift from it |
| `NS.GeneralSpells.MarkedName` / `.RestoreStarters` / `.Select` | The one `(yours)` marker, muted gold included, that both surfaces read, the restore ACT behind the button's absence, and the Filters section's per-row link |

The addon holds three pieces of named non-setting state (architecture-§5). The first is learned
data that no control sets and no row addresses.

- **Storage key:** `global.timedSpells` (`db.global.timedSpells`), `[spellId] = true` for every buff
  seen carrying a duration. It is account-wide, so a profile switch, copy or reset never touches it.
- **Owner:** `modules/TimedSpells.lua`.
- **Writers:** `TS.Scan` adds the id of each newly seen timed buff. The readable-state scan reaches
  it: `scanTick`, 0.5 s after a player or pet `UNIT_AURA` or after the readable gate reopens.
  `TS.Forget` replaces the set with `{}`, and `/am forgettimed` reaches it (`runForgetTimed` in
  `settings/Slash.lua`). That is the owner's forget operation. Nothing else writes it. `store()`
  lazily creates the empty table on first read and is not a writer, and neither is the load pass
  (`NS.RunMigrations` backfills it, as does the no-AceDB fallback in `NS.InitDB`). The two compile
  sites in `modules/Container.lua` and `settings/OptionsSetup.lua` hand it to `FilterCompiler.Compile`,
  which only reads it.

The second is recorded data that a vendored library writes into a key the addon hands it: the perf
capture ring. No control sets it and no row addresses it.

- **Storage key:** `AuraMasterPerfDB`, a SavedVariables global of its own (`AuraMaster.toc:7`),
  outside the AceDB tree, so a profile switch, copy or reset never touches it (performance-§5).
- **Owner:** `core/PerfSetup.lua`, which hands the key to `LibKa0s-Perf-1.0` as the descriptor's
  `sv`.
- **Writers:** the library's `P.Save`, and nothing else. `/am perf finish` reaches it. It appends the
  finished capture, drops the oldest record once the ring holds more than ten (the library's
  `DEFAULT_RING`, since this addon sets no `ring`), and discards a ring stored under an older record
  schema. No addon code writes it, and no verb clears it.

The third is the minimap button's position, which a vendored library writes into a table the addon
hands it. No control sets it and no row addresses it.

- **Storage key:** `global.minimap.minimapPos` in the table `core/LauncherSetup.lua` hands out,
  `db.global.minimap`, the same account-wide table as the Minimap button row's `hide`, so a profile
  switch, copy or reset never touches it (launcher-§3).
- **Owner:** `core/LauncherSetup.lua`, which hands `db.global.minimap` to `LibKa0s-Launcher-1.0` as the
  descriptor's `minimap` field, resolved at call time (core/LauncherSetup.lua:105).
- **Writers:** LibDBIcon-1.0, when the player drags the button, reached through the LibKa0s-Launcher
  seam, and nothing else. No addon code writes it, and no verb or reset clears it.

SavedVariables shape, every default and the migration path: the rest of this file.

## How the schema paths map onto this shape

A schema row's `path` is absolute into `profile` (`enabled`, `hideBlizzardBuffs`), absolute into
`global` — which **two** rows are, `global.minimap.shown` and `global.presets.pickerSeen` — or
**container-relative**: `container.bars.width` means `profile.containers[activeId].bars.width`,
where `activeId` is `NS.State.activeContainerId` or, when nothing is selected, the first container in
`containerOrder` (`NS.ActiveContainer`, `settings/Schema.lua:203`). `NS.DefaultFor(path)` reads the
same path out of the template (for `container.` paths), `NS.defaults.global` (for `global.` paths) or
`NS.defaults.profile` (the rest), and `NS.ValidateSchema` fails any row whose path resolves against none of them. The panel tree and the row
list per page are in `docs/settings-panel.md`.

`global.minimap.shown` is the exception, and it is one branch in each seam rather than a second
resolver. The path is the CLI name and reads in the row's own sense, true while the button shows;
the storage is LibDBIcon's own `global.minimap.hide`, which never moves (no `shown` key is stored,
so no SavedVariables migration exists — anti-pattern #81). `NS.GetSetting` answers `not hide`,
`NS.SetByPath` stores `not value` and calls `NS.Launcher:SetShown`, and `NS.DefaultFor` inverts
`NS.defaults.global.minimap.hide` so the shipped default still comes from the one declaration. The
path is spelled once, as `NS.MINIMAP_PATH` in `settings/Schema.lua`, verbatim and with no profile
prefix, because the table is LibDBIcon's and lives outside any profile. The storage key is not a
path: `/am get global.minimap.hide` answers `Setting not found`. Its `effect` is
`"none"`: the button is not a container, and the seam already moved it.

**Some category rows are registered at runtime.** `container.filter.categories.<key>` has one row per
category, and the player's own categories are not known at load, so `Cat.SyncUserCategories` builds
theirs through `settings/Filters.lua`'s exported `NS.CategoryRow` — the same function the shipped rows
come from, so the two cannot drift in `grid`, `skipRender`, `printLabel`, `auraTypes` or `values` —
and registers them with `NS.RegisterSchemaRows(rows, beforePath)`. The `beforePath` is the row the
definitions were inserted in front of (Weapon enchants on buffs, Uncategorized on debuffs), because
the Categories tab draws each grid in SCHEMA order: an appended row would draw below Uncategorized and
break its "last" rule. `NS.UnregisterSchemaRows(pred)` takes them down again — a profile switch
replaces one set of user categories with another, and a row left from the old set fails
`NS.ValidateSchema`, answers `/am get` for a category this profile does not have, and draws a live
Show/Hide cell whose click writes a key nothing will ever compile. The definitions, the rows and the
container-template keys are therefore torn down and rebuilt as one act. `NS.Schema` is rebuilt in
place, same table identity, because `settings/OptionsSetup.lua` and `settings/Slash.lua` both hold a
live reference to it.

A row may also declare `effect`, which tells `modules/ContainerManager.lua` what a write needs beyond
the stored value. `"visibility"` (the master `enabled`, `visibility`, `locked` and `alpha`,
`container.enabled`, `container.filter.visibility`, the six `container.filter.zones.*` rows and the two
`container.filter.unitFilter.*` rows) runs the combat-legal visibility
pass and queues no apply. Only the show ladder reads a container's `enabled`; `Container:Apply`
never does. `"none"` (`hideBlizzardBuffs`,
`hideBlizzardDebuffs`, `container.name`) queues nothing, because the row's `onChange` is its whole
effect. `"view"` (`container.filter.situations.npcs` and `.players`) marks a write that changes
which view a container's groups use where spell lists don't apply: ContainerManager runs
`CM.ApplyViews` for that container at once, in combat too, and queues no apply (no plan reads them).
A Blizzard-frame toggle made under lockdown still waits: `BlizzardFrames.Apply` catches it
up on `PLAYER_REGEN_ENABLED`, and the row's `onChange` prints the combat deferral line through
`ContainerManager.NoteDeferred`, under the same once-per-stretch rule a held apply follows. Absent,
the write re-applies its container, or every container for a global row. A `sessionOnly` row
announces nothing at all. Master `scale` is deliberately unmarked: `SetScale` runs in
`Container:Apply`.

A few row fields are this addon's own, beyond the library's row shape. Each has one named reader:

- `noReset`: the restore walk skips the row, and `NS.ApplyDefault` refuses it by answering false
  (`container.name`; `/am reset container.name` prints LibKa0s-Slash's `NO_DEFAULT` line,
  "container.name has no default to restore").
- `printLabel`: `/am get` and `/am list` print the value's label before the stored value
  (`formatValue` in `settings/Slash.lua`; the Filters category rows).
- `grid`: the `ChoiceGrid` on Filters → Categories that draws the row (`blizzard`, `custom`, `dispel`
  or `who`). Those rows also carry the library's `skipRender`, so the flow engine draws nothing for
  them.
- `panelGet`: the value the panel shows instead of the stored one (`panelRead` in
  `settings/OptionsSetup.lua`). Fill and both growth rows use it to show the inherited flow of a
  container attached to another. `/am get` and every module read the stored value.
- `confirmWrite(value, id)`: a panel write that must be confirmed first (`confirmFirst` in
  `settings/OptionsSetup.lua`). Answering a StaticPopup key and its text hands the write to that
  popup instead of storing it; nil writes at once. The Attach to and Parent container rows use it for a
  growth conflict (`AURAMASTER_ATTACH_FLOW`, batch 9 GC-1). `/am set` and the resets never ask.
- `userCategory`: the row belongs to a category the player made, so `NS.UnregisterSchemaRows` can
  find again exactly the rows `Cat.SyncUserCategories` owns. A shipped row carries the field as nil,
  never false.
- `coverage = "engine-only" | "preview-only"`: exempts a Bars, Icons or Text row from one half of
  `tests/test_render_coverage.lua`'s walk. Each use carries a comment saying why: `bars.smooth`,
  `bars.pandemic`, `icons.pandemic` and `text.expiringBlink` act only through the engine.

A row's `validate(value, id)` and its optional `normalize(value, id)` hook are both handed the id of
the container the write targets: the one a caller names, else the selected one. `NS.SetByPath`
resolves that id first and then validates, so a bad value is still refused before a missing container
is. `normalize` runs after both, just before the write. Whatever it returns is what gets stored, and
it is also the value `onChange` and the announcement see. A row's `onChange(value, id, old)` receives
the value the write replaced. The `container.name` row uses it to store the
trimmed name made unique by `ContainerManager.UniqueName`, and that comparison ignores case (`buffs`
next to `Buffs` becomes `buffs (2)`). The rule covers every writer, whether that is the panel,
`/am set`, `ContainerManager.Rename` or a reset.

The write seam also takes nine **whole sections**: `container.filter`, `.layout`, `.behavior`,
`.label`, `.position`, `.bars`, `.icons`, `.text` and `.attach` (`SECTIONS` in `settings/Schema.lua`). `NS.SetByPath("container.position", tbl, id)`
stores a deep copy of `tbl` in place of the section. First it backfills the copy from the template, so
no key can be dropped. Then it runs the spell-set carve-outs under that section, and then every row
`validate` under it. A single rejection refuses the whole write, and nothing gets stored. Once the
section is written, `onChange` fires for each row whose leaf actually changed, compared by
`FilterCompiler.Signature`. The write logs one `[Set]` line that renders the stored table (for example
`container.position = {point=TOP, relativePoint=CENTER, x=5, y=0}`), built only while debug is on, and
sends one `CONFIG_CHANGED` whose `path` is the section path. `container.attach` is written whole by a
drag's drop (issue #22, `modules/Anchors_Snap.lua`'s `Snap.Drop`, through `NS.AttachByDrop`); its
path re-applies the container's followers and the container it names, as a write to its mode, target
or points does.

**A bulk copy or reset is one line** (debug-logging-§10). `NS.Bulk` brackets every act that
rewrites a set of rows wholesale. That covers a page's Defaults and Reset all (the library's
`bulkBegin`/`bulkEnd`, LibKa0s-Options minor 16), `CliResetAll` (Slash minor 8), and
`ContainerManager.CopyFrom` and `ContainerManager.ResetPositions` (`NS.Bulk.Run`). While a bracket
is open, the seam's two log sites, the per-write `[Set]` line and the section line, are muted. Each
write instead tallies the rows it changed at the moment it stores them, before any `onChange` runs,
so the count is what was stored even when an `onChange` raises. The change test is
LibKa0s-Schema-1.0's `SameValue`: `==` first, so a `-0` over a `0` is no change, then tables by
content. A library-less build runs a host port of the same `SameValue`, so both builds count the
same N on the same act (#21). A section write
counts each row and carve-out under it that changed. The act then logs one
`[Set] <act> <scope>: N rows` line, such as `[Set] reset bars: 2 rows`,
`[Set] copy container 2→1 (all): 14 rows` or `[Set] reset positions: 3 rows`. N is the rows actually
changed, not the library's `count`, so a Defaults press on a page already at its defaults logs
`0 rows`. Validation, `onChange` and `CONFIG_CHANGED` still run per write. The mute is a depth
counter, so a bracket inside another sums into it and the act logs once. An act that an error stops
(`bulkEnd` handed an `err`) still logs its line exactly once, with ` (stopped by an error)` on the
end, such as `[Set] reset bars: 1 rows (stopped by an error)`. The mute is then released and the
error re-raised unchanged. When any level reports `info.profileReset`, the bracket logs nothing and
`NS.OnProfileReset` logs the reset as `[Set] reset profile '<name>' to defaults`, with no count
(`docs/profiles.md` says why). An act run through `NS.Bulk.Run(act, scope, fn)` reports that it
reset the profile by setting `info.profileReset = true` on the `info` table `fn` is handed; what `fn`
returns is ignored.

With LibKa0s present the bracket is LibKa0s-Schema-1.0's: `NS.Bulk.Begin`, `End` and `Run` are the
Schema instance's `BulkBegin`, `BulkEnd` and `BulkRun`, the seam tallies through its `BulkAdd` and
tests its `InBulk`. The same instance supplies the path primitives (`SplitPath`, `Read`, `Write`), the
row index behind `NS.FindSchemaRow` (`FindRow`, re-indexed by `AddRows` and `Reindex`), and the shape
check behind `NS.ValidateSchema` (`Validate`, its shape errors plus its unresolved paths). The
library's registry keeps the FIRST row registered on a duplicate path, and its `Validate` reports the
duplicate. The instance is published as `NS.SchemaRuntime` for the tests. The host bodies of all of
it stay as the library-absent arm, the bracket's and `SameValue`'s in `settings/Schema_Bulk.lua` and
the rest in `settings/Schema.lua`. `tests/degraded_env.lua` exercises them,
and they answer as the library does: Read and Write treat a path with no segment past its root as
nothing, the index keeps
the first row on a duplicate path, the change test is a port of `SameValue`, and the validator
reports a duplicate. `tests/test_schema.lua` runs each of those cases in both builds.

### Write seam: why AuraMaster keeps SetByPath

Issue #21 set two triggers for re-evaluating the write seam: LibKa0s-Schema-1.0 gaining the
post-validate `row.normalize` hook, and a second addon needing it. Both fired (Schema minor 2,
ConsumableMaster). The decision is to keep `NS.SetByPath` and **not** adopt the library's `S.Set`.

- `NS.SetByPath` has front branches with no row-shaped equivalent in `S.Set`: the minimap row's
  inversion onto LibDBIcon's `hide` in the global store, the spell-set carve-outs' whole-set
  normalizers, and the all-or-nothing whole-section writes. `NS.CheckWrite` is a dry run that must
  mirror all three.
- A library-less build keeps the host seam in any case. Adopting `S.Set` would give the live and the
  degraded build two different write paths for the same rows.

**Re-check trigger:** LibKa0s-Schema gains a resolve hook for container-relative paths plus section
writes, or the standard makes Set adoption a requirement.

`NS.CheckWrite(path, value, id)` answers whether `NS.SetByPath` would store a value. It runs the same
checks on a copy (a row's `validate`, a carve-out's normalizer, or a section's backfill, carve-outs
and row validation) and stores and announces nothing, so it is not a second write seam.
`ContainerManager.CopyFrom` uses it to stay all or nothing: it checks every section it copies (and,
for a whole copy, the unit, aura type and style) before writing any of them, so one corrupt source
section refuses the whole copy and leaves the target untouched, with no `CONFIG_CHANGED` sent.

### Issue #21: the record

The LibKa0s v1.55.0 re-vendor decided "not now" for this adoption (decision D4 in
`docs/revendor/2026-09-23-v1.55.0/03_DECISIONS.md`, a frozen record left as written). The v1.56.0
re-vendor adopted nothing and handed the item on (`docs/revendor/2026-09-23-v1.56.0/05_SUMMARY.md`).
The reversal came from the collection-wide review and standards-audit remediation
(`Ka0sAddonsCommonTasks/docs/2026-09-23-REVIEW_AND_STANDARDS_AUDIT_REMEDIATION/`, item `AM-15`), and
the adoption landed as `AM-15` (cf91fe1, with its review fix b94dd6a: primitives, registry, bracket,
`SameValue` and `Validate`) and `AM-16` (75f2f19, `writeThrough`). The JC-9 move landed with it: a
`NS.Bulk.Run` act that reset the profile sets `info.profileReset = true`, and what the act returns is
ignored. On 2026-09-26
the owner asked for #21 to be finished, and the `I21-` commits made the library-absent arm match the
library case for case.

One compare is deliberately not the library's. `fireSectionChanges`, which decides which rows'
`onChange` a whole-section write fires, still compares leaves by `FilterCompiler.Signature`. Issue #21
names only the tally's change test. Switching this one would stop a position row's `onChange` firing
for `-0` written over `0`, which is a behavior change and not a refactor.

**Re-check trigger:** the write seam's own trigger above, since adopting `S.Set` would retire this
compare with the rest of the seam.

## Migration path

The account-wide ladder is `SCHEMA_STEPS` in `core/Database.lua:374`: one `{ to = N, apply = fn }`
row per stored-shape change, applied in order by `NS.RunMigrations` while
`global.schemaVersion < to`. A climb leaves one `[Migrate]` summary in the log (from which version to
which, how many steps ran and how many changed something), then the per-profile line of each step that
changed that profile, the 20 newest at most (`STEP_LINES_MAX`), and the error of a step that failed. A
step that changed nothing in a profile writes no line for it, so a new account's whole climb is one
line. The ladder runs at `OnInitialize`, before logging can be on, so all of these go through the
console's at-enable queue (`NS.DebugLog.DebugAtEnable`) and land after `[Init]` when logging is turned
on.

The stamp follows savedvariables-§1 as ruled at WowAddonStandards v2.65.0:

- **The runner owns the stamp.** `NS.RunMigrations` is the only writer of `global.schemaVersion`,
  and its target is `NS.SCHEMA_VERSION` (`Database.CurrentSchemaVersion()`, the last step's `to`).
- **The default is 0.** `defaults/Profile.lua` declares `schemaVersion = 0`, and a new step never
  changes it. AceDB backfills a declared default onto a legacy account with no stamp, so a
  current-version default would read every old database as already migrated. AceDB also strips a
  stored value equal to its default at logout, so a stamp equal to a non-zero default would vanish
  and the next build's step would be skipped. 0 is safe against both.
- **The stamp advances only past a clean step.** Each step runs as `pcall(step.apply, NS.db)`. A
  step that raises stops the ladder with the stamp where it was, prints one chat line
  (`<addon>: migration to schema vN failed; your settings were left as they were. <error>`), and
  the rest of `NS.InitDB` still runs, so the addon loads on what the completed steps left. The next
  load retries from the failed step.
- **A step is all or nothing.** Before each step `climbLadder` snapshots every stored profile and
  the global (metatables kept), and a step that raises is put back from it **in place**, so the
  tables AceDB handed out as `NS.db.profile` and `NS.db.global` stay the ones every module holds and
  a profile the step added is removed. That is what makes the failure line true when the step had
  already rewritten the profiles before the one it raised in, and why the retry at the next load
  starts from the same state rather than re-running over a half-applied step.
- **Per profile.** A step walks every stored profile through `eachProfile` (the raw `sv.profiles`,
  the inactive ones included), never the active profile alone, and is never gated by the
  account-wide stamp alone.
- **Idempotent on a fresh default profile.** A fresh install starts at stamp 0 and runs every step
  over its default profile before `Database.PrepareProfile` seeds the starter containers, so each
  step must leave that profile unchanged (`tests/test_migrations.lua`).

- **Schema v1** is the shape the addon shipped with at 0.1.0.
- **Schema v2** (`Database.MigrateV2`) runs over **every** stored profile: AceDB's raw
  `sv.profiles`, the inactive ones included, or the no-AceDB fallback's one profile. It logs one
  `[Migrate] v2 profile '<name>'` line for each profile it changed, and stamps `global.schemaVersion` to `2`.
  - The container key rules `PrepareProfile` applies (below) run first, so a string twin of a
    numeric id and a non-numeric key are dropped before any merge and never supply a palette or an
    editor.
  - `profile.categorySpells` (new): the union of every container's added ids. A starter id stays
    removed (`false`) only if every container that had an edit for that category removed it; a
    container with no edit for the category has no say. `container.filter.categorySpells` is deleted.
  - `coreHealing` + `lesserHealing` → `healing`: their spell edits merge by the rule above (a
    container's two lists count as one editor). A container's state becomes `show` if either was
    `show`, else `hide` if either was `hide`, else `""`. Both old keys leave `filter.categories`.
  - `profile.dispelColors` (new): copied from the first container in `containerOrder` colored by
    dispel type, else the first container that carries a palette, else the defaults, and completed
    from the defaults. `bars.dispelColors` is deleted from every container.
  - `layout.strata`: a stored `"MEDIUM"` (the v1 default) becomes `"HIGH"`; any other value is kept.
  - Additive keys ride the ordinary backfill with no step.
- **Schema v3** (`Database.MigrateV3`, `core/Database_Migrations.lua:404`) runs over **every** stored profile,
  same reach as v2. It logs one `[Migrate] v3 profile '<name>'` line for each profile it changed, and
  stamps `global.schemaVersion` to `3`. Only a container whose `auraType` is a known one
  (`HELPFUL`/`HARMFUL`/`ENCHANT`) is converted; a missing or corrupt `auraType` is left completely
  alone rather than half-converted, does not count toward the step's "over N container(s)" total,
  and logs its own `[Migrate] v3 container '<id>' skipped: unrecognized auraType <value>` line — a
  silently skipped container is the kind of thing only its player would ever notice.
  - The old three-state category model (`""` no effect / `"show"` whitelist / `"hide"` exclude)
    became two states, Show / Hide (defaults/Categories.lua documents what each does today). The
    old `"show"` state meant "draw ONLY the categories set to show" — a state the new model has no
    room for, so mapping `""` → `"show"` verbatim would silently WIDEN what an already-stored
    container draws. The old intent is written out longhand instead, per container, over
    `NS.Categories.For(container.auraType)`'s FILTERABLE keys (below): if ANY of them was `"show"`,
    every one NOT `"show"` (an unset `""` or an explicit `"hide"`) becomes `"hide"` — the longhand of
    the old whitelist. With no `"show"` present, only the unset `""` rows become `"show"`; an explicit
    `"hide"` is left exactly as it was, since the old model already excluded it with no whitelist
    active. `ENCHANT` containers have no categories and are skipped entirely. This runs only while at
    least one filterable category of the container's type is still unset (`""` or missing) — an
    already-fully-decided container (every filterable key `"show"` or `"hide"`) is the fixed point and
    is left untouched, which is what makes a second run a no-op.
  - **Filterable keys exclude `kind == "enchant"` categorically**, not merely because none existed in
    `NS.Categories.For`'s lists when the step was written. An enchant row (`weaponEnchants`, added by task B3) is a
    container capability — "does this container have weapon-enchant slots" — not a filter over auras:
    it matches no aura and joins no aura group, the same reason `modules/FilterCompiler.lua`'s own
    `splitCategories` skips that kind. So it never counts toward "was this container narrowed", is
    never swept to `"hide"` by that decision, and contributes no ids (already true via the
    `kind == "spells"` check below). Without this exclusion, a container with no `filter.categories`
    table at all is the sharpest failure: the whitelist lift has nothing to act on yet, so
    `filter.includeEnchants`'s lift (below) is the one that creates the table, holding only
    `weaponEnchants` — and the next run over that container would see exactly one category at
    `"show"`, read it as narrowed, and sweep every other category to `"hide"`, a near-total blackout
    of a container the player never touched. The exclusion holds whether `kind == "enchant"` exists in
    `def` or not, so it needed no revisiting when B3 landed.
  - Categories are not a partition of the aura space, so "hide everything not whitelisted" cannot
    fully reproduce the old exclusive whitelist purely by category state: an aura that also matched a
    category the sweep above just turned to `"hide"` would need rescuing. Originally (schema v3's
    first cut) that rescue was done here, by copying the ids of every `"show"` **spells** category
    onto `filter.whitelist`. The owner's 2026-09-15 filter-priority revision made that unnecessary:
    a Show now beats a Hide on the same aura for every category kind, not only `spells`
    (`modules/FilterCompiler.lua` rank 3 — "in at least one Show category" rescues an aura even if it
    is also in a Hide category), so the compiler itself does this rescue on every compile, and this
    migration step copies no ids at all. (An aura in no category at all now drawing, when the old
    exclusive whitelist excluded it, is still inherent to the new model and is not fixed by anything
    here. Schema v3 shipped a per-container "only these categories" toggle for that — RETIRED by
    schema v4, below, in favor of `categories.uncategorized`.)
  - `filter.includeEnchants` (the old weapon-enchant boolean) becomes the `weaponEnchants` category
    row (`"show"` when the flag was true, `"hide"` otherwise, including when the key was never set),
    and the old key is deleted; `ENCHANT` containers never read the old flag and are left alone. Runs
    AFTER the category-whitelist lift above, and only when `categories.weaponEnchants` is not already
    set (idempotency: `includeEnchants` is nil by the second run, so an unconditional write would
    re-stamp `"hide"` and silently drop a container already migrated to `"show"` on any re-run — a
    restored backup, a copied profile, a re-applied step). When this step was written, `weaponEnchants` was not yet
    one of `NS.Categories.For`'s keys (task B3 then added the category definition and wired the
    compiler and UI to it; this step only wrote the stored key ahead of that); the categorical
    `kind == "enchant"` exclusion above is what keeps this order safe now that B3 has added it.
- **Schema v4** (`Database.MigrateV4`, `core/Database_Migrations.lua`, batch 7 fix rounds 2 and 3) runs over
  **every** stored profile, same reach as v2/v3. It logs one `[Migrate] v4 profile '<name>'` line
  for each profile it changed, naming how many containers converted and how many lost the capability, and
  `Database.CurrentSchemaVersion()` answers `4`. The owner retired the per-container "Only these
  categories" toggle (`filter.onlyShown`) entirely: `categories.uncategorized = "hide"` (buffs) or
  `categories.uncategorizedDebuffs = "hide"` (debuffs, batch 7 `U-1`..`U-5`, restored fix round 3;
  `docs/data-flow.md` → Filter priority) means what the toggle used to mean, on either aura type —
  Hide always reproduces it exactly, whether or not the category's union is empty (fix round 3's
  `hasUnion` gate only changes what SHOW does, not what Hide does). For a container with
  `filter.onlyShown == true`:
  - **HELPFUL or HARMFUL**: the matching `categories.<key>` is set `"hide"`, preserving the toggle's
    old effect — the container keeps drawing only what it categorized rather than silently widening
    the moment the toggle's own catch-all suppression disappears with the key.
  - **ENCHANT**: neither converted nor counted as lost. An ENCHANT container compiled to no aura
    groups at all (`FC.Compile`'s `compileEnchant`, retired with the aura type at schema v5), so its `onlyShown` — however it got set — never
    did anything; the dead key is still cleared, just not narrated as a loss.
  - **Any other, unrecognized `auraType`**: there is no `uncategorized` category to migrate onto for
    a shape this migration does not know, so nothing can be invented to stand in for it. The
    container LOSES the "only these categories" narrowing — an unclaimed aura reaches the ordinary
    catch-all again, same as any container that never had the toggle on. This is counted (`lost`),
    named (`{ id, name, auraType }`), and told to the player directly with an ungated `NS.Print` line
    naming every such container — not left to `NS.Debug`, which a player may never have enabled, and
    not done silently.
  Either way `filter.onlyShown` is cleared — the key means nothing any more and
  `NS.CONTAINER_TEMPLATE` no longer carries it. A container where the toggle was already off or
  absent is untouched entirely, not even the dead-key clear (idempotent: nothing at `true` to act on
  on a second run either).
- **Schema v5** (`Database.MigrateV5`, `core/Database_Migrations.lua`, feedback #6, 2026-09-19) runs over
  **every** stored profile and logs one `[Migrate] v5 profile '<name>'` line for each it changed, plus one
  `[Migrate] v5 container '<key>' (<name>)` line per container it converts. The **Weapon enchants aura type retires**: weapon enchants are the buff category
  `weaponEnchants` only. Every container with `auraType == "ENCHANT"` becomes an **enchant-only buff
  container** — `auraType = "HELPFUL"`, `unit = "player"` (enchants are only ever the player's), and
  `filter.categories = Cat.EnchantOnlyStates()` (every buff category Hide but Weapon enchants,
  Uncategorized included) — the whole category map is REPLACED, not merged, so any debuff-category
  state the container held resets to its default (harmless on a buff container; it only matters if the
  container is later switched to Debuffs). A non-empty `filter.whitelist` is CLEARED too (fix round 1):
  `FC.Compile`'s "Always shown" group draws a whitelist's spells regardless of category state, and did
  nothing under the old `ENCHANT` aura type only because the compiler returned before any list was
  read, so keeping it would have the migrated container draw those buffs alongside its enchants —
  exactly what "shows only Weapon enchants" rules out. One extra `[Migrate]` line names the container
  and how many ids were dropped. `filter.hidePermanentEnchants`, the name, the style, every styling
  block and the position carry over untouched. Such a container compiles to the enchant slots and no
  aura group, and `FC.Compile` does not call it one that can never match. The step also clears the
  profile's `dispelColors.None` leaf, if present (`core/Database_Migrations.lua:490`): an aura with no dispel
  type takes the surface's own color now (feedback #7), so nothing reads a None swatch any longer.
  The v3 and v4 steps keep their `ENCHANT` handling, because an old profile climbs them before it
  reaches v5.
- **Schema v6** (`Database.MigrateV6`, `core/Database_Migrations.lua`, issue #10 checkpoint 3, 2026-09-20) runs
  over **every** stored profile and logs one `[Migrate] v6 profile '<name>'` line for each it changed;
  `Database.CurrentSchemaVersion()` answers `6`. It stamps the two keys a player's own spell
  categories live in — `userCategories` and `userCategoryOrder` — and **converts nothing**: both are
  maps the player fills, so absence and emptiness are indistinguishable and every read of them is
  nil-safe. The row exists because a stored-shape change takes a ladder row in the same change
  (toc-file-§2) and because a later step can then say "a profile at v6 or later carries these keys"
  without re-deriving it. Idempotent in the strongest sense: it creates only what is absent and
  replaces only a non-table leaf.
- **Schema v7** (`Database.MigrateV7`, `core/Database_Migrations.lua`, owner 2026-09-25) runs over **every**
  stored profile and logs one `[Migrate] v7 profile '<name>'` line for each it changed;
  `Database.CurrentSchemaVersion()` answers `7`. It retires the `consumables` buff category and
  seeds the three that arrived with it so that no stored container draws differently: each
  container's `groupBuffs` takes its `support` state (the raid buffs were Support's), and `stances`
  and `racials` take its `uncategorized` state (those auras were on no list), a stored state or an
  absent source being left alone. The debuff-side `racialDebuffs` is `"hide"` on a container that
  Hides `hardCC` or `softCC` (seven of its eight ids are in those lists — `softCC` split by v12 —, and a Show claim beats a
  Hide) and `"show"` on any other container carrying either key. `consumables` is deleted from every container and from
  `categorySpells`; a player's Support edit on a group buff, and a Utility edit on Shadowmeld, move
  to the new category unless it already holds its own. Idempotent: the seeds are `== nil` tests.
- **Schema v8** (`Database.MigrateV8`, `core/Database_Migrations.lua`, batch 8, owner 2026-09-25, D5/D8) runs over
  **every** stored profile and logs one `[Migrate] v8 profile '<name>'` line for each it changed;
  `Database.CurrentSchemaVersion()` answers `8`. The seam between a container and the container it is
  attached to is now the child's own spacing, and `attach.x` / `attach.y` nudge on top of it, so a
  container in the `container` mode whose offsets are still the old template default `0` / `-4` has
  them reset to `0` / `0`. An absent offset counts as that old default. Any other value is the
  player's own and is kept, and a `frame` or `screen` container keeps its offsets whatever they are.
  The same step stamps `text.autoSize = false` (Size to fit off, AS-3/D7) on every stored container
  whose `style` is `"text"` and that has no value of its own (batch 9 E6: Size to fit is Text-only),
  creating a missing or non-table `text` block for it, so a hand-sized layout does not move when the
  backfill would hand it the template's `true`; a fresh install walks no containers, so its starters
  and every later container read `true`.
  Idempotent: a second run finds `0` / `0` and a stored `autoSize`, and changes nothing. It is
  unreleased, so the later batch 8 tasks extend this same step (D8).
- **Schema v9** (`Database.MigrateV9`, `core/Database_Migrations.lua`, batch 9, owner 2026-09-25, E6/MG-1) runs over
  **every** stored profile and logs one `[Migrate] v9 profile '<name>'` line for each it changed;
  `Database.CurrentSchemaVersion()` answers `9`. It removes `text.autoSize` from every container whose
  `style` is not `"text"` (no stored style is the template's bars): an early v8 build stamped it on
  every container whatever its style, and Size to fit is Text-only. The backfill after the ladder then
  hands such a container the template's `true`, the same as one that climbed from before v8, so every
  path reaches the same state. A Text container's value is kept, and a missing `text` block is not
  created. It stamps `attach.edge = "after-start"` on every container with an `attach` table whose
  `edge` is missing or not one of the nine tokens (batch 9 E2, MG-1), container mode or not, so a
  later switch to Another container keeps today's placement: `after-start` gives exactly the points
  every attachment had before (pinned by a test for all eight axis, growH and growV combinations). A
  known side is the player's own. It also resets a `screen` container's old `0` / `-4` offsets to
  `0` / `0` (an absent offset counts as that old default, as in v8): nothing reads them on the screen,
  but a later switch to Another container added the 4px back on top of the seam. A `frame` container
  keeps its offsets. Idempotent: a second run finds nothing to remove, every side known and no screen
  `0` / `-4`. The attach side and the screen reset joined this step after a first v9 build had been
  pushed, so an install that ran that build carries v9 without them; v10 re-runs them.
- **Schema v10** (`Database.MigrateV10`, `core/Database_Migrations.lua`, batch 10, owner 2026-09-25, F7) runs
  over **every** stored profile and logs one `[Migrate] v10 profile '<name>'` line for each it changed;
  `Database.CurrentSchemaVersion()` answers `10`. It re-runs exactly v9's two late halves, with v9's
  rules: `attach.edge = "after-start"` on every container with an `attach` table whose `edge` is
  missing or not one of the nine tokens, and a `screen` container's old `0` / `-4` (absent counts as
  that old default) reset to `0` / `0`. It does not repeat v9's Size to fit removal, which every v9
  build ran. On a profile a full v9 already migrated it changes nothing, and a second run changes
  nothing. Tests climb from v8, from a full v9 and from an early v9 profile missing both halves
  (`tests/test_migrations.lua`).
- **Schema v11** (`Database.MigrateV11`, `core/Database_Migrations.lua`, batch 11, owner 2026-09-26, G4) runs
  over **every** stored profile and logs one `[Migrate] v11 profile '<name>'` line for each it changed;
  `Database.CurrentSchemaVersion()` answers `11`. It turns batch 9's side into two absolute points:
  an `attach.edge` equal to `after-start` (or not one of the nine tokens, which v9 and v10 read as
  `after-start`) is dropped, so the container becomes Automatic and takes G3's default; any other side
  is converted to the points it resolved to at v10, exactly as batch 10 placed it (its edge resolver,
  since removed, over the batch 9 design table that `Anchors_Attach.lua`'s `EDGE_PAIRS` still holds and
  the step freezes as `v10Pair`) under the container's effective layout (its chain root's axis and
  growth read from that profile's own containers, its own per-line count, and `behind` read as
  `after` at the same align while it was more than one aura wide), and stored as
  `attach.childPoint` / `attach.relPoint`, so a side the owner picked never moves. Points already
  stored are kept. `attach.edge` is removed from every container with an `attach` table, whatever its
  mode. The conversion is frozen inside the step and never calls the live anchor code. Accepted
  consequence: a container dropped to Automatic takes G3's default, so a Text follower justified
  Center or to its end side, and an Icons or Bars follower under a Text parent justified Center, may
  move to the center or the end (G4 names the Text-under-Text case); every other one stays put. Idempotent: a
  second run finds no `attach.edge`. Tests climb from v1, v8, v9 and v10 (`tests/test_migrations.lua`).
- **Schema v12** (`Database.MigrateV12`, `core/Database_Migrations.lua`, owner 2026-10-04) runs over **every**
  stored profile and logs one `[Migrate] v12 profile '<name>'` line for each it changed;
  `Database.CurrentSchemaVersion()` answers `12`. It splits the debuff category `softCC` (Soft CC,
  roots & snares) into `ccRoot` (CC Root) and `ccSnare` (CC Snare); `hardCC` keeps its key and is
  relabeled CC Loss of Control, which stores nothing. Every container that stored a `softCC` state
  gets that state on BOTH new keys (a key already stored is kept) and loses `softCC`, so no container
  draws differently; one that stored none is left to the backfill's Show. The player's
  `categorySpells.softCC` edits follow their ids: to `ccRoot` for an id the split put there, to
  `ccSnare` for any other id the old row shipped, and to both for an id it never shipped (one the
  player added), an edit already on the destination being kept; `categorySpells.softCC` is removed.
  The split is frozen inside the step as the 14 root and 45 snare ids it was (the old row's 57 plus the two Shaman totem auras added with it), and a test pins it to
  the shipped lists. Idempotent: a second run finds no `softCC`
  (`tests/test_database_categories.lua`).
- **Schema v13** (`Database.MigrateV13`, `core/Database_Migrations.lua`, the skinning rollout's AM-03,
  the owner's ruling O2) runs over **every** stored profile and logs one `[Migrate] v13 profile '<name>'`
  line for each it changed. It puts the HUD back on the skin, once, for
  every player: on every stored container, each "Use the skin's ..." companion of
  `Database.SKIN_PICKS` (the two bar textures, `bars.barTextureFromSkin` and `bars.bgTextureFromSkin`, and
  the `fontFromSkin` of every font block: `bars.name`, `bars.time`, `bars.stacks`, `icons.time`,
  `icons.stacks`, `text.font`, `label.font`) is set on through LibKa0s-Skin-1.0's `ResetToSkin`, or
  directly without the library. A companion that is not yet a bool is seeded `false` first, so
  `ResetToSkin` never writes its `"@skin"` sentinel into a pick. The picks themselves, the borders,
  sizes, flags and colors are untouched (v16 moves the rest), and an absent block is not created. The
  template defaults every companion to `true` (X3), so a new container follows the skin too. The stamp
  makes it once: a companion the player turns off afterwards stays off (`tests/test_skin_hud.lua`).
- **Schema v14** (`Database.MigrateV14`, `core/Database_Migrations.lua`, AM-01 of the 2026-10-30 skin
  fonts run, LibKa0s v1.82.0, ruling D-07 and its Addendum 01) runs over **every** stored profile and
  logs one `[Migrate] v14 profile '<name>'` line for each profile it changed.
  On every stored container, a `fontFlags` of `Database.FLAG_BLOCKS` (`bars.name`, `bars.time`,
  `bars.stacks`, `icons.time`, `icons.stacks`, `text.font`, `label.font`) equal to the old default
  `"OUTLINE"` becomes `"@skin"`, From skin, which draws OUTLINE under the Font outline's default, so
  nothing changes on screen. Any other flag counts as the player's pick and stays; an absent block or
  flag is left alone. The stamp makes it once: an OUTLINE picked afterwards stays
  (`tests/test_skin_flags.lua`).
- **Schema v16** (`Database.FollowSkin`, `core/Database_Migrations.lua`, FS-AM-FLIP, the owner's rulings
  of 2026-11-01) runs over **every** stored profile and from every `Database.PrepareProfile`, gated per
  profile on `skin.fullSkinReset` through `Skin.FollowOnce`, and logs one `[Migrate] v16 profile '<name>'`
  line for a profile it moved. It sets every key of `Database.SKIN_FOLLOW_LEAVES`: each companion of the
  textures, border styles, font faces, font colors and shadows, and each Font flags leaf to `"@skin"`.
  The nine leaves schema v17 moved off the skin (the glow, bar and icon border colors, a bar's fill and
  background colors, the Text font color) are no longer listed, so a profile v16 reaches today leaves
  them at their defaults. Every stored color,
  pick and size is kept; a class color, a dispel or running-out color and the Scope are not listed.
  `fontFromSkin` is listed, so v15's own faces follow the skin again until the player turns it off.
  `skin.fullSkinReset` has no schema row, so no Defaults path walks it. Containers are keyed by number,
  which FollowOnce's dotted paths cannot reach, so it walks a view with string keys.
- **Schema v15** (`Database.MigrateV15`, `core/Database_Migrations.lua`, AM-03 of the same run, the
  owner's ruling D-15) runs over **every** stored profile and logs one `[Migrate] v15 profile '<name>'`
  line for each it changed; `Database.CurrentSchemaVersion()` answers `15`. v13 put every text block on the skin's
  face, so the owner's Text containers stopped drawing their stored Ka0s Kait and the glow behind the
  text, tuned against it, smeared (image-36, image-37; the glow code never changed). On every stored
  container, a block of `Database.FLAG_BLOCKS` whose `fontFromSkin` is on and whose stored `font` is
  a face of the player's own, neither the profile's skin's own `hud.font` (resolved through
  `Skin:ResolveSkin`, `Database.DEFAULT_HUD_FACE`, Ka0s Prototype, without the library) nor the
  template's `"Friz Quadrata TT"`, which no player picked, has `fontFromSkin` turned off, so the stored
  face draws again at its stored size. The face, the glow, sizes, flags and colors are untouched. The
  stamp makes it once: a companion ticked again afterwards stays on (`tests/test_skin_glow_restore.lua`).
- **Schema v17** (`Database.MigrateV17`, `core/Database_Migrations.lua`, the owner's smoke rulings
  SF-AM-1..3 of 2026-11-01) runs over **every** stored profile and logs one `[Migrate] v17 profile '<name>'`
  line for a profile it moved. Nine defaults left the skin (`Database.V17_MOVES`): `text.glowColorFromSkin`,
  `bars.bgColorFromSkin`, `bars.borderColorFromSkin`, `bars.barColorFromSkin`,
  `bars.iconBorderColorFromSkin`, `icons.borderColorFromSkin`, `text.iconBorderColorFromSkin` and
  `text.font.fontColorFromSkin` go from `true` to `false`, and `bars.borderShow` from `false` to `true`.
  On every stored container a leaf still holding the old default takes the new one, and any other
  value stays. v16 wrote explicit values, so an old default and a pick of the same value read alike and
  both move (the deviation `docs/ARCHITECTURE.md` records). None of the nine is in
  `Database.SKIN_FOLLOW_LEAVES` any more, so v16 no longer turns them on (`tests/test_defaults_v17.lua`).
- **Schema v18** (`Database.RetireFonts`, `core/Database_Migrations.lua`, R3-FRIZ of the owner's third
  smoke round) runs over **every** stored profile and logs one `[Migrate] v18 profile '<name>'` line for a
  profile it moved. LibKa0s v1.85.0 deleted `Ka0s Friz Quadrata TT` (R3-L7) and WoW Default draws
  `Ka0s Ubuntu` (R3-L6), so every stored string naming the deleted face, at any depth (a container's
  face, the skin override), becomes `Ka0s Ubuntu`. Blizzard's own `Friz Quadrata TT`, the template's,
  stays (`tests/test_migrations.lua`).
- **Schema v19** (`Database.MigrateV19`, `core/Database_Migrations.lua`, presets spec section 9) runs over
  **every** stored profile and logs one `[Migrate] v19 profile '<name>'` line for a profile it marked.
  A profile already `seeded` gets `presets.pickerSeen = true`, so a current player is not shown the
  first-run preset picker once per profile, and keeps its containers (the old four-container starter
  set included). Since the owner's round 4 (presets spec section 18.5) that player sees it exactly
  once per account instead, through the account latch `global.presets.pickerSeen` (above), which
  needs no step: an account from before it reads the default, false.
  The step keys on `seeded`, not on the stamp: a fresh install climbs the whole ladder before its
  first seeding, so its profile is still unseeded at v19 and sees the picker
  (`tests/test_presets_seed.lua`).
- **Schema v20** (`Database.MigrateV20`, `core/Database_Migrations.lua`, AD-92-AM, LibKa0s#92, the
  owner's ruling option B of 2026-11-17) runs over **every** stored profile and logs one
  `[Migrate] v20 profile '<name>'` line for a profile it moved. "At the cursor" left the aura tooltip
  position (`C.TOOLTIP_ANCHORS`), so every stored container whose `behavior.tooltipAnchor` is
  `"ANCHOR_CURSOR"` takes the default, `C.TOOLTIP_ANCHOR_DEFAULT` (`"ANCHOR_BOTTOMLEFT"`). Any other
  pick stays (`tests/test_migrations.lua`).
- **Schema v21 is retired** (the owner, 2026-11-22): its step only advances the stamp. From 2026-11-20
  until then, never released, it turned six companions on wherever they were off beside the template's
  color and recorded `skin.defaultsFollow` on each profile (SD-SK-AM, R-2, U-8, U-9), which turned the
  owner's blue bars the skin's brown on WoW Forever.
- **Schema v22** (`Database.RestoreOwnColors`, `core/Database_Migrations.lua`) undoes that over **every**
  stored profile carrying `skin.defaultsFollow`, and logs one `[Migrate] v22 profile '<name>'` line for a
  profile it moved. On each stored container a companion in `Database.OWN_COLORS`
  (`bars.barColorFromSkin`, `bars.bgColorFromSkin`, `bars.iconBorderColorFromSkin`,
  `icons.borderColorFromSkin`, `text.iconBorderColorFromSkin`, `text.font.fontColorFromSkin`) that is on
  beside the template's color (absent, or every channel equal, a missing channel the template's) goes
  off, and the record is cleared, so it runs once. A companion on beside a color of its own stays; a
  profile without the record is untouched (`tests/test_defaults_v22.lua`).
- **Schema v23** (`Database.RestackPresets`, `core/Database_PresetRestack.lua`, the owner's 2026-11-23
  preset feedback) runs over **every** stored profile on the parent's size (`Presets.ParentSize`), and
  logs one `[Migrate] v23 profile '<name>'` line for a profile it changed. A container is a
  preset role only by the exact name the v22 builder wrote (`[NN] <name>`), and a field changes only
  while it still holds that builder's value: Player buffs, short's fill gray to the template's blue
  and the cooldown roles' (Player cooldowns in every preset, Target cooldowns, NPCs, Intermediate's
  Target cooldowns) the template's blue to tan, only while One color, off the skin and the class color,
  in the old color exactly; a preset bar's `bars.width` to 240 only while it is `floor` or `ceil` of 240
  at the old horizontal scale (`min(H / 1080, W / 1693.6)`; 1 where the parent cannot be read); and a
  tower's order and numbers (Advanced's player and target towers, Intermediate's two) only while its
  whole old chain is there, each role once by name, each member's `attach` on the one before it,
  nothing else attached to any of them; and a stack head still placed on the screen exactly where the
  v22 builder's own arithmetic (frozen in the file) put it on this parent moves to where a fresh apply
  puts it now (`NS.PresetData.HeadPlace`; the focus and far heads 589 to 629 on the owner's screen),
  before the restack, so a tower's new head takes that place ([17] Target debuffs (all), the far
  head, to the far column's base as placed since APR-02, frozen: v24 turns that pair round). A restacked tower's slots keep their `attach` and `position`
  (the head's place, each member's points and offsets), the roles move between them with their ids,
  spells and settings, `name` takes the new number, and `containerOrder` is refilled where it held the
  chain in order. An untouched seed (`presets.seedPrint`) is re-recorded. The old names, colors and
  scale are frozen in the file (`tests/test_database_restack.lua`, against `tests/presets_v22_fixture.lua`).
  v23 is fixed as it first ran (66a4833): a client may already have stamped it.
- **Schema v24** (`Database.TurnFarPair`, the same file, the owner's second 2026-11-23 change) runs over
  **every** stored profile after v23, so a profile from v22 runs both and one a v23 build stamped runs
  it alone, and logs one `[Migrate] v24 profile '<name>'` line for a profile it changed.
  Under v23's rule: Player special (mine) (by the name v23 leaves, [07] restacked or [09] where its
  tower stayed) from the template's blue and [10] Target special (mine) from gray to #393939, by the
  fill rule; and the far pair, [17] Target debuffs (all) on the screen with [18] Target buffs (all)
  hung on it by BOTTOMLEFT to TOPLEFT, both growing up, turns round, [18] placed where a fresh apply
  puts it and [17] hung under it, TOPLEFT on BOTTOMLEFT, both growing down, only while both are there
  once, [17] at the v22 place or v23's move of it, and nothing else hangs from either.
- **Schema v25** (`Database.HidePresetIconTime`, the same file, the owner's 2026-11-26 request, spec
  `docs/superpowers/specs/2026-11-26-preset-icon-time-text-design.md`) runs over **every** stored
  profile and logs one `[Migrate] v25 profile '<name>'` line for a profile it changed. Every icon
  container a preset builds now writes `icons.time.show = false` (`defaults/Presets.lua`, `sizeTo`);
  the template keeps `true`, so a container made by hand still shows it. A stored container is a
  preset's icon row by its shape and name: `style = "icons"` and a name a builder wrote, `[NN] <role>`
  with `NN` a number the first numbered builder (2026-11-15 to the 2026-11-17 rebuild, which wrote
  one digit below 10 until 3edb6ac, read as two), the v22 or the current builder gave that role
  (frozen in the file, every role an icon row can be, never a text role), alone or with the ` (N)`
  suffix an Add apply gives a name in use. Its `icons.time.show` goes to `false` only while it is `true` or missing (the template's
  `true`, which the backfill would write): a stored `false` stays, and a player who turned Show off and
  on again stores the same `true` and is moved with the untouched ones, and so is a preset bars row
  the player switched to Icons on the Style row (it stores the template's `true`, where the same
  switch on this build also keeps Show on: accepted, as it is a small preset-named icon row, the case
  the owner asked for). A container whose `icons` or
  `icons.time` is not a table, a bars or text container, and an icon container of any other name are
  untouched (`tests/test_preset_icon_time.lua`).
- **Migration lesson (batch 10 F7): a step already pushed is never extended again.** A step's
  version stamp is written once per account, so a half added to a step after any build carrying it
  has been pushed never reaches an install that already ran that build: the owner's v9 install
  stamped 9 before the attach side and the screen reset were folded in, and both were skipped.
  While a step exists only in local, unpushed commits it may still grow; once the branch carrying it
  has been pushed, a new stored-shape change takes a new step with the next version, even when the
  earlier step is unreleased.
- **An additive change needs no step.** `Database.PrepareProfile` (`core/Database.lua:269`) runs after
  the ladder on every `InitDB` and on every profile change: it backfills every stored container from
  the template with `== nil` tests (a stored `false` survives, savedvariables-§5), normalizes string
  ids to numbers, rebuilds `containerOrder` to exactly the ids that exist, raises `nextContainerId`
  past the highest id, and seeds the Simple preset on a profile whose `seeded` flag is unset.
  A container key that is neither a number nor a numeric string (a hand-edited file) is dropped,
  with one `[Migrate] dropped container key` debug line each, so the profile still loads. So is a
  numeric string whose id is already stored as a number: the numeric key is the form the addon
  writes, so the string twin is the stale copy and never overwrites it. The load path's backfill
  also repairs: a stored value that is not a table where the template holds a section (a
  hand-edited `position = "junk"`) is replaced by the template's section. A whole-section write
  through `NS.SetByPath` backfills without that repair, so a malformed section is refused, not
  silently fixed.
  A new category key reaches every container the same way, through `DefaultStates()`. A category a
  player creates is the one exception to the value: `Cat.CreateUserCategory` seeds **Hide** into every
  container already stored before this backfill runs, so only containers made later take the template's
  Show (the backfill fills a missing key and leaves the seeded one alone).
- **A rename, removal or type change needs a step** in the same change that makes it: append the
  next rung (`to` one above the last step's), transform the stored value, and remember that containers live in every
  profile, not only the active one (`docs/common-tasks.md` has the recipe).
