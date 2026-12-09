# 02 — Proposal: Ka0s Aura Master settings panel (2026-12-09)

Phase 2a of `/dev-copilot:wow-settings-rework`. It is checked against the Ka0s WoW Addon Standard
**v2.128.0** and built on LibKa0s **v1.129.0**. The evidence is in `01_INVENTORY.md`, and the
row numbers (#) below are that inventory's.

The panel already went through item 020 and the #6 rail, and most of it holds up. This proposal is
small on purpose. It makes six moves, three of them open decisions. No schema path, default, range or
choice set moves, so stored values and profiles need no migration. Only `page`, `group`, `subgroup`,
`solo` and declaration order change, plus the words that name a moved tab.

## 1. What is confusing now

| # | Where | What the player meets | Evidence |
|---|---|---|---|
| D-1 | Bar style | Seven tabs under the rail. The bar's own look is split: Size, Fill and Spark on *General*, Background and Border on *Background and border* | rows 132–161, `settings/Bars.lua:27`, `:92`, `:112`. options-ui-§13 (six tabs at most with a rail), options-ui-§16 (one tab per status-bar surface) |
| D-2 | Bar style and Text style → Icon; Icon style → Border; Text style → Font | The tab name read again as the first heading: *Icon* › *Icon* and *Icon border*; *Border* › *Border*; *Font* › *Font* (and the *Font* tab also holds *Glow* and *Dispel type*) | rows 205–215, 302–312, 224–231, 279–301. options-ui-§7 (MUST), options-ui-§16 (a text tab is *Text*) |
| D-3 | Layout → Label | *Justify*, *X offset* and *Y offset* sit unheaded under *Show name label*, then *Font*. Every other text element reads Show / Font / Placement | rows 119–131, `settings/Layout.lua:559-590`. options-ui-§7 |
| D-4 | General → Blizzard frames | A whole tab for one line of two checkboxes | rows 9–10, `settings/General.lua:140-154`. options-ui-§13 (a tab holds at least two lines) |
| D-5 | Containers → General | *Name* and *Enable this container* share an unheaded first line | rows 29–30, `settings/Containers.lua:56-75`. options-ui-§7 |

## 2. The proposed layout

Pages and tabs not named here stay exactly as they are: the landing page, Profiles, Filters (all four
tabs), Layout's first three tabs, Icon style's General, Time text, Stack text and Pandemic, Text style's
General, Pandemic and Animation, and every Name, Time and Stack text tab on Bar style.

### General (page)

**If Q1 is accepted** (recommended):

```
[ Master controls ][ Presets ][ Spell categories ][ Dispel colors ][ Skin ]
Master controls  [Enable Aura Master]  [General visibility]
                 [Master scale]        [Master opacity]
                 [Lock frame]          [Debug console]
                 [Minimap button]      [Test mode]
                 [Hide Blizzard buffs] [Hide Blizzard debuffs]   <- moved: MasterControls{ extra = ... }
                 [Reset position]      [Reset all settings]
```

- **Moves:** `hideBlizzardBuffs` (9) and `hideBlizzardDebuffs` (10) leave the *Blizzard frames* group.
  They are passed to `H.MasterControls` as its `extra` rows. The first carries `startsLine`, so the
  pair opens its own line after *Test mode* and before the closing reset pair. Their paths, `onChange`
  and `effect` are unchanged, and so are their labels and tooltips, which are the host's own.
- **Gone:** the *Blizzard frames* tab. The Presets tab's `before` changes from *Blizzard frames* to
  *Spell categories*, so it stays second.
- **Stays:** Presets, Spell categories, Dispel colors and Skin, unchanged. The Defaults button resets
  the same set of rows, so its tooltip is not rewritten.
- **The rule it fixes:** options-ui-§13 (a tab holds at least two lines), through options-ui-§15's
  `extra` slot.

**If Q1 is declined:** General stays as it is, and options-ui-§13's SHOULD is recorded as a
deviation row (Q1 gives the wording).

### Containers → General (rail entry)

**If Q2 (a) is accepted** (recommended):

```
[Enable this container]                                    <- leads alone, unheaded (solo)
-- Name and what it shows --
[Name]       [Unit]
[Aura type]  [Style]
[Duplicate container] [Delete container…]                  <- afterGroup, unchanged
-- Copy settings from --  [Source] [What to copy] / [Copy onto this container]   <- unchanged
```

- **Moves:** `container.enabled` (30) is declared first and gets `solo`. `container.name` (29) is
  declared after it, in the subgroup, which is renamed from *What it shows, and how* to
  *Name and what it shows*.
- **The rule it fixes:** options-ui-§7 (U-05b: one leading master switch may sit unheaded, and only
  one).
- **Stays:** the band, the acts and *Copy settings from*. The Defaults tooltip keeps its list
  (Enable this container, Unit, Aura type and Style; the name is kept).

**If Q2 (b) is chosen:** no move, and a deviation row against options-ui-§7.

### Layout → Label (tab)

```
[Show name label]                                          <- master switch, unheaded (unchanged)
-- Font --       the composed font block (unchanged)
-- Placement --  [Justify] [X offset] / [Y offset]         <- moved: subgroup added, declared after the font block
```

- **Moves:** `container.label.justifyH`, `.x` and `.y` (120–122) get `subgroup = Placement`. They are
  declared after the font block (`settings/Layout.lua:586`), so the tab matches the Name, Time and
  Stack text tabs: Show / Font / Placement. Their `disabledIf` (needs the label) is unchanged.
- **The rule it fixes:** options-ui-§7 (U-05b).

### Bar style (rail entry)

```
[ Bar ][ Name text ][ Time text ][ Stack text ][ Icon ][ Pandemic ]          <- 6 tabs, from 7
Bar      -- Size --        [Width (px)] [Height (px)]
         -- Fill --        the composed bar block, then Color by, Drains toward, Smooth animation
         -- Background --  the composed bar block on the background leaves, then Color by   <- moved from Background and border
         -- Border --      the composed border block                                         <- moved from Background and border
         -- Spark --       Show spark, Spark width / Spark color, Use class color / Show the spark on auras without a duration   <- moved after Border
Icon     -- Size and position --  [Icon position] [Icon size] / [Icon gap] [Icon zoom]      <- renamed from Icon
         -- Border --             the composed border block on the icon's leaves            <- renamed from Icon border
```

- **Moves:** rows 148–161 change group from *Background and border* to the first tab's group. The Spark
  rows (143–147) are declared after the Border block. That gives options-ui-§16's block order for a
  styled tab: Size, Fill, Background, Border, then effects. The *Background and border* tab is gone.
- **Renames:** the first tab's label (Q3, **Bar** recommended, *General* kept if Q3 says so). Icon tab
  subsections: *Icon* → *Size and position*, *Icon border* → *Border* (rows 205–215).
- **The rules it fixes:** options-ui-§13 (six tabs at most with a rail), options-ui-§16 (one tab per
  status-bar surface; block order), options-ui-§7 (no subsection restates its tab).
- **Stays:** Name text, Time text, Stack text and Pandemic. The Defaults set is still the whole rail
  entry, so the tooltip is unchanged.

### Icon style (rail entry)

```
[ General ][ Border ][ Time text ][ Stack text ][ Pandemic ]                 <- unchanged
Border   [Show border] / [Border style] [Border thickness (px)] / ... / [Color the border by dispel type]   <- no subsection heading
```

- **Moves:** the Border block (224–231) loses its `subgroup`, so nothing restates the tab. The tab holds
  one subject, the icon's border, and options-ui-§7 lets a one-subject tab carry no heading.
- **Stays:** the tab itself. Icons is not a status bar, so options-ui-§16's one-tab-per-surface clause
  does not reach it, and a *Border* tab is where a player looks for the border.

### Text style (rail entry)

```
[ General ][ Text ][ Icon ][ Pandemic ][ Animation ]                         <- Font renamed Text
Text     -- Font --  -- Glow --  -- Dispel type --         (rows unchanged)
Icon     -- Size and position --  -- Border --             (as on Bar style)
```

- **Renames:** the *Font* tab becomes **Text**, so its *Font* heading no longer restates it, and the
  tab's name now covers *Glow* and *Dispel type* (options-ui-§16: a tab styling a surface's text is
  named *Text*). The Icon tab subsections change as on Bar style (302–312).
- **Words:** `locales/enUS.lua:137` and its user `settings/GeneralDispel.lua:51` change
  *(Text style > Font)* to *(Text style > Text)*.

### Locale keys (enUS, in the file's own key order)

- **Added:** *Bar* (if Q3 picks it), *Size and position*, *Name and what it shows* (if Q2 (a)).
- **Removed** once unused: *Background and border*, *Icon border*, *Blizzard frames* (if Q1), *What it
  shows, and how* (if Q2 (a)). The old *(Text style > Font)* string is replaced by its
  *(Text style > Text)* form.
- `tests/test_locale.lua`'s unused-key case catches any key left behind.

## 3. Why it stays inside the standard

| Check | Section | Verdict |
|---|---|---|
| Landing page | options-ui-§5 | Not touched |
| General page, Master controls first, the canonical set | options-ui-§15, anti-pattern #68 | The set is untouched. Q1 adds two **extras** through `MasterControls{ extra }`, after *Test mode* and before the reset pair, each on a line of their own (`startsLine`). Both are addon-wide, player-facing switches, and that is two, the most allowed. Neither is a performance or simulator knob |
| Keybindings tab | options-ui-§20, anti-pattern #98 | No `Bindings.xml`, so no tab is owed. Unchanged |
| Profiles | options-ui-§3 | Not touched |
| Tab strip: one tab per group, the ceiling, the minimum size, page-wide Defaults, unpersisted tab state | options-ui-§13, anti-pattern #69 | Bar style goes from 7 to 6, within the six-tab ceiling for a rail. General goes from 6 to 5, within eight. Every tab holds two lines or more once Blizzard frames is gone. Each Defaults button keeps its blast radius, the page or the rail entry, because no row changes `page`. Tab state stays session-only |
| Subsection headings: the unheaded master switch, no restating, the one-row merge | options-ui-§7, anti-pattern #71 | D-2, D-3 and D-5 are fixed. No subgroup is split by another one, because each moved block stays contiguous. No heading is builder-drawn by this proposal |
| Sub-page count | options-ui-§4 | Three, Profiles counted. Unchanged |
| Labels: case, units, location strings, dependent rows | options-ui-§21 | New headings and the new tab label are sentence case, and two subjects are joined with *and*. `:137` is rewritten. No dependent row moves away from its parent's tab |
| Hidden sections | options-ui-§22 | The Icon tabs keep `shownWhen` on every row under *Icon position*. Layout's attach subsections are unchanged |
| Class-color companions | options-ui-§17 | Every composed swatch keeps its companion beside it. Moving rows changes no `startsLine` |
| Reorder lists | options-ui-§18, anti-pattern #75 | None on the panel. Unchanged |
| Skin tab | skinning-§3 | Still last on General, keyed by Appearance |
| Test mode switch | preview-mode, options-ui-§15 | Unchanged, still composed beside *Minimap button* |
| Default keys | launcher-§6 | No bindings. Unchanged |
| Defaults and migration | savedvariables | No path, default or stored shape moves. A group or subgroup change is not a stored path (options-ui-§15's own contrast) |
| Case inventory and badge | testing-§5 | The case count moves with the new strip-order cases, so `docs/test-cases.md` and the README badge are regenerated in Phase 2b |
| Doc homes | documentation-§3 | `docs/settings-panel.md`, `docs/smoke-tests.md` and the others listed under *Phase 2b scope* |
| Composed words | options-ui-§15, §16, anti-pattern #106 | No composed label or tooltip is rewritten. The two extras' words are the host's own, as they are today |
| The library-absent load | options-ui-§1 | See trade-off T-2: Q1 moves two host rows into a composer, so a degraded load loses them like the other composed rows |

Nothing in the proposal deviates silently. Q1 (b), Q2 (b) and Q3 (*General*) are the three choices
that would each need a deviation row in `docs/ARCHITECTURE.md` → `## Documented deviations`, and each
is spelled out with its open decision.

## 4. The trade-offs

- **T-1. One long Bar tab against seven short ones.** The merged Bar tab holds 30 rows under five
  headings, where General held 16 and Background and border 14. *Choice: merge.* The standard asks
  for it twice (the rail's tab ceiling and one tab per status-bar surface). The player's question,
  "how does my bar look", then has one answer, and the subsections keep the scroll readable.
- **T-2. Q1 and the library-absent load.** Today the two Blizzard rows are host rows and survive a
  load without LibKa0s. As `MasterControls` extras they are composed, and the hollow stub answers
  none (options-ui-§1). On such a load `/am set hideBlizzardBuffs` stops finding a row. The stored
  value is still read, from the AceDB defaults, so the frames still hide. The `tests/degraded_env.lua`
  counts move by two and the delta is attributed to *Master controls*. *Choice: accept.* A degraded
  load loses every composed row already, and the effect the player sees is unchanged.
- **T-3. Consistency across the three style sections.** After Q3 (*Bar*), Bar style opens on *Bar*
  while Icon style and Text style open on *General*. *Choice: Bar.* Each name describes what its tab
  holds, and options-ui-§16 names the bar tab. Item 020 and S-1's reason for *General*, a two-slider
  tab that did not earn its place, no longer applies once the tab holds the whole bar.
- **T-4. A *Text* tab beside General's *Text template*.** Renaming Font to *Text* puts two "text"
  words on one page. *Choice: rename.* The standard names it, the *Font* heading inside becomes
  meaningful, and *Text template* sits under General as a subsection, not as a tab.
- **T-5. Icon style keeps its Border tab.** Folding it into General, as Bar style folds its border,
  would make the three style sections more alike. *Choice: keep the tab, drop the heading.* There is
  no tab-count pressure (five tabs), the status-bar clause does not reach an icon, and a *Border* tab
  is where a player looks. This differs from Bar style, and the difference is stated here.
- **T-6. Library-owned words.** None moves. Every composed label, the Skin tab's words and the reset
  pair's are untouched, so nothing needs to change upstream.
- **T-7. Test churn.** These cases pin the layout and move with it: `tests/test_pages_tabs.lua`
  (strip order), `test_pages_bars.lua`, `test_pages_text.lua` (`L["Font"]` as a tab, lines 73, 436,
  660–661, 676), `test_pages_icons.lua`, `test_pages_layout.lua`, `test_pages_general.lua`,
  `test_pages_containers.lua`, `test_options_descriptor.lua`, `test_debug_coverage.lua`,
  `test_pages_presets.lua`, `test_style_text_icon.lua` and `degraded_env.lua`. Watch for any case
  that only passed while a widget sat on the first tab: Bar style's old *Background and border*
  cases now select *Bar*.
- **T-8. Smoke records.** About 22 rows name a moved tab in a step path (`docs/smoke-tests.md`:
  PANEL-2, PANEL-20, CONT-5, LAYER-1, LAYER-6, PRESETS-27, PRESETS-30, SETLAYOUT-1, SETLAYOUT-5,
  SKIN-9, SKIN-31, SKIN-38, SKIN-40, SKIN-44, SKIN-45, SKIN-48, STYLE-9, STYLE-11, STYLE-12, TEXT-6,
  TEXT-19, TEXT-30 and TEXT-38). They keep their sign-offs and get new step paths. PANEL-2 (the General
  strip) and the Bar style layout row are rewritten, and each owes a new sign-off.

## 5. Side findings

These are reported only. Nothing here changes unless the owner says so.

- **S-1. A location string breaks options-ui-§21.** `locales/enUS.lua:899`, drawn by
  `settings/PresetPicker.lua:673`, reads *Change it later on General > Presets.* The addon also has a
  General rail entry and General tabs, so the rule asks for *the General page > Presets*.
- **S-2. Smoke-row drift.** `docs/smoke-tests.md` PANEL-2 lists the General strip without *Presets*.
  PANEL-20's path still reads *General → Display*, the tab's name before item 020. If the rework goes
  ahead, Phase 2b corrects both anyway.
- **S-3. Builder-drawn headings over schema rows.** Filters → Categories draws *Where spell lists
  don't apply* (`settings/Filters.lua:966`) over rows 81–82. Filters → Situations draws *Which units*
  and *Show in* (`:986`, `:993`) over rows 83–90. None of those rows declares a `subgroup`.
  options-ui-§7 says a subsection heading "is declared by the row … never drawn by a builder". The fix
  would declare the subgroups on the rows and draw the heading through a heading-only copy, as
  `settings/Text.lua:325` already does. Nothing visible changes. Layout's *Growth* and Text's *Text
  template* already declare theirs.
- **S-4. The Containers Defaults tooltip adds to a sentence the standard fixes.** options-ui-§13 says
  that on a page with a nav rail the tooltip "reads, exactly" one sentence. options-ui-§14 asks the
  tooltip to name a row reset there that is drawn elsewhere. `settings/Containers.lua:277` keeps the
  sentence and adds *On General: Enable this container, Unit, Aura type and Style; its name is kept.*
  The standard does not say whether an addendum like that is allowed. This is recorded as a standard
  gap, and no change is made.
- **Standard gaps recorded** (in the run's gap file, for standard v2.129.0):
  - **G-1.** options-ui-§7 admits a leading master switch but not a leading **selector** whose value
    picks the subsections below it (options-ui-§22): Layout's *Attach to* and Text's *Effect*.
  - **G-2.** options-ui-§13 (U-07: a rail entry's first tab is *General*) and options-ui-§16 (U-10a: a
    status-bar surface's one tab is *Bar*) give two names when the rail entry **is** the styled
    surface. That is Q3.
  - **G-3.** S-4 above.
- **No library gap.** LibKa0s v1.129.0 expresses every move here: `MasterControls{ extra }`, composer
  `subgroup` (or none), `solo`, `startsLine` and declaration order.

## 6. Open decisions

Each comes with a recommendation. Everything else above is Claude's call and is recorded as such.

- **Q1. Fold General → Blizzard frames into Master controls as its two extras?**
  - **(a) Yes.** Recommended. The tab drops to one line under the strip and the switches sit where a
    player looks first (options-ui-§13, §15).
  - **(b) No.** Keep the tab and ratify a deviation row:
    `| options-ui-§13 | General → Blizzard frames is a one-line tab | <owner's reason> | 2026-12-09 | a third Blizzard-frame row is added, or the tab is merged |`.
- **Q2. Containers → General's first line.**
  - **(a) Enable this container leads alone, and Name joins the subsection, renamed *Name and what it
    shows*.** Recommended (options-ui-§7, U-05b).
  - **(b) Keep Name beside Enable, unheaded** (the feedback #2 layout), and ratify a deviation row
    against options-ui-§7.
- **Q3. Bar style's merged first tab: *Bar* or *General*?**
  - **(a) *Bar*.** Recommended. options-ui-§16 names it, and it says what the tab holds.
  - **(b) *General*.** This keeps S-1's name and matches Icon style and Text style. It needs a
    deviation row against options-ui-§16 (U-10a), or it waits on G-2's resolution upstream.

## Phase 2b scope (once approved)

This is for the record. Phase 2b was not run.

- **Rows:** `settings/Bars.lua`, `settings/Icons.lua`, `settings/Text.lua`, `settings/Layout.lua`,
  `settings/General.lua` (Q1), `settings/Containers.lua` (Q2). The header comment of each file is
  updated too.
- **Words:** `locales/enUS.lua` keys as listed above, and `settings/GeneralDispel.lua:51`.
- **Tests:** the files in T-7, plus one strip-order case for each changed page, each with a
  `-- red under:` comment. Then `docs/test-cases.md` and the README badge are regenerated.
- **Docs:** `docs/settings-panel.md` (the page table, the Bar style, Icon style, Text style and Layout
  sections, and General), `docs/smoke-tests.md` (T-8), `docs/common-tasks.md`, `docs/module-map.md`,
  `docs/scope.md`, `docs/data-flow.md`, `docs/debug.md`, `docs/performance.md`, `README.md` and
  `docs/ARCHITECTURE.md` wherever they name a moved tab.
- **Gate:** `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0, `lua tests/run.lua` and
  `KA0S_KIT_CLIENT=forever lua tests/run.lua` green, and `python3 -m pytest -q tools/spell-research`.
