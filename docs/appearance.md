# Appearance — Ka0s Aura Master

The skin seam, the frame layering and the tooltip placement, moved whole out of
`docs/ARCHITECTURE.md` to keep the hub an index (documentation-§3). A Tier 3 doc, registered in
`docs/ARCHITECTURE.md` → Documentation map.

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
- **The unlock furniture** (the drag strip and its tooltips, the outline, the drag-to-attach marks)
  repaints from tokens on `OnLooksChanged`
  (`modules/Anchors.lua`, `Anchors_Snap.lua`, `Container.lua`, `Preview.lua`); the
  strip's library parts follow the `owner` handed to `KW.DragHandle`. The frame picker is
  LibKa0s-Widgets' `FramePick` (since the v1.132.0 re-vendor), painted for this owner at each pick's
  start: the outline in `am.pick`, the frame name in `text.accent`, the hints in `cover.text`
  (`modules/FramePicker.lua` hands it the owner, the edge token and the words).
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
  start (`NS.ArmSkinOffer`) is a `C_Timer.NewTimer` handle, and the one-time notice's combat retry is
  the library's (`O.SkinNoticeArm`, LibKa0s v1.129.0, handed `NS.IsStoodDown`); the stand-down cancels
  both (`NS.CancelSkinOffers`, slash-commands-§7), so neither wakes a stood-down addon or writes the
  notice record; a start canceled before it fired is offered again at the next world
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
  default Medium) over its anchor's level `L` (`layout.level`). The engine and test mode's placeholder
  holder sit at `L+1`, the buttons and placeholders at `L+2` and up, and the name label at `L+20`. Inside one element, every frame is counted from the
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
- **The frame picker's label** (LibKa0s-Widgets' `FramePick`, started by `modules/FramePicker.lua`). It follows the cursor because it names
  the frame under it. It is an overlay label in the cursor tier, not a tooltip.

`tests/test_anchors_tooltip.lua` holds the strip to the rule. Its guard case also holds every TOC
file to no `ANCHOR_CURSOR` (the v20 migration is the one file allowed to name it), no retired
`tooltipOwner` and no `SetOwner` at an anchor of its own.
