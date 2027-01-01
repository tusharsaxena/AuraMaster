# Settings review 2026-12-30: proposal

## The target panel

The pages, the rail, the tabs and their order stay. One tab gains one row, one section stays over a limit on purpose,
and the rest is wording and graying.

| Page > tab | Change |
|---|---|
| General > Master controls, Spell categories | default sentences (D-4) |
| General > Presets, Dispel colors, Window, Skin | none |
| Containers > General | default sentences (D-4) |
| Containers > Filters > General | default sentences (D-4) |
| Containers > Filters > Categories | *Spell categories* stays at 13 rows (D-3); default sentences (D-4) |
| Containers > Filters > Overrides | none |
| Containers > Filters > Situations | a new section *Combat* with *Container visibility* (D-2); default sentences (D-4) |
| Containers > Layout | *Mouse*, *Label*, *Position and growth* wording (D-7); default sentences (D-4) |
| Containers > Bar style, Icon style, Text style | D-4, D-5, D-6 and D-8 to D-11 |
| Profiles | none |

No stored path, default, range or saved value changes in any decision.

## Decisions

### D-1: adopt the fixed-by-design register (SC-1)

- **Question id:** `SETTINGS:gap:docs/settings-panel.md:fixed-by-design`
- **Now:** nothing written says which looks and behaviors are fixed on purpose.
- **Proposed:** `docs/settings-panel.md` gains `## Fixed by design` with the 12 rows drafted below.
- **Consequences:** documentation only. Later reviews stop asking about these rows until their *Re-open when* happens.
- **Recommendation:** adopt all 12.

### D-2: a combat rule for each container (SC-2)

- **Question id:** `SETTINGS:gap:modules/Container.lua:container visibility`
- **Now:** *General visibility* sets one combat rule for all containers.
- **Proposed:** the row below. *General visibility* keeps working and applies first.
- **Recommendation:** build. It is one row and one check in a pass that already runs when combat starts and ends.

| Field | Value |
|---|---|
| Element | whether one container shows in combat, out of combat or always |
| Kind | trigger |
| Control | a new dropdown, *Container visibility*: Always, Only in combat, Only out of combat. No *Never*: *Enable this container* does that |
| Label and tooltip | *Container visibility*: "When this container is shown. General visibility on the General page > Master controls applies as well. An unlocked container, or one in test mode, still shows so you can find it. Default: Always." |
| Default | Always, as today |
| Range and units | the three choices |
| Scope | per container, on the profile; copied with *Copy settings from*'s Filters part |
| Placement | Containers > Filters > Situations, a last section *Combat* |
| Hot path | no: read in the visibility pass, never per aura |
| Apply | `effect = "visibility"`, like the zone boxes beside it; it works in combat |
| Stored key | `container.filter.visibility`; an older profile has none and reads as Always, so no migration |
| Test | the show rule for each choice in and out of combat, with each *General visibility*, unlocked and in test mode; the schema counts |
| Smoke | one row: two containers with opposite rules on a training dummy, blank Result |
| Clients | both |
| Follow-ups | `docs/schema.md`, `docs/settings-panel.md`, the README's list of settings, a line in `/am diagnostics` |

### D-3: keep the *Spell categories* grid in one piece (SL-1)

- **Question id:** `SETTINGS:move:Containers.Filters/Categories`
- **Now:** 13 Show or Hide lines in one section on a buff container; the limit is 12.
- **Proposed:** keep it, with the reason recorded here and in `docs/settings-panel.md`: the lines are alike, a player
  scans them as one block, and *Show all* and *Hide all* act on the whole block.
- **The other way:** two sections, each with its own pair of buttons.
- **Recommendation:** keep.

### D-4: every row says its default (SR-1)

- **Question id:** `SETTINGS:words:every page/default sentence`
- **Now:** 162 rows give no default; the rows beside them, written by the library, do.
- **Proposed:** the sentences below, added by the library's own code at the hover. `NS.RegisterSchemaRows` marks each
  row the addon writes (`defaultAfter`), so no text is typed 162 times and a changed default changes its sentence.
  The sentence comes before a *Multiplied by ...* or *Needs ...* sentence.
- **Consequences:** tooltips only. One new test: every drawn row but *Name*, *Frame name* and the swatches says its
  default.
- **Recommendation:** fix.

| Tab | Rows | Default to add |
|---|---|---|
| General > Master controls | 2 | *Hide Blizzard buffs* off; *Hide Blizzard debuffs* off |
| General > Spell categories | 3 | *Main hand* on; *Off hand* on; *Ranged* on |
| Containers > General | 4 | *Enable this container* on; *Unit* Player; *Aura type* Buffs; *Style* Bars |
| Containers > Filters > General | 6 | *Cast by* Anyone; *Duration* Any duration; *Maximum duration (seconds, 0 = no limit)* 0 seconds; *Sort by* Time remaining; *Direction* Normal; *Maximum auras per group (0 = no limit)* 0 |
| Containers > Filters > Categories | 3 | *Hide enchants without a duration* on; *On NPCs* Every aura, once; *On players* Every aura, once |
| Containers > Filters > Situations | 8 | *Open world* on; *Dungeons* on; *Scenarios and delves* on; *Raids* on; *Battlegrounds* on; *Arenas* on; *Unit type* All; *Reaction* All |
| Containers > Layout > Scale and strata | 4 | *Container scale* 1; *Container opacity* 100%; *Frame strata* Medium; *Frame level* 5 |
| Containers > Layout > Position and growth | 18 | *Attach to* Screen; *Screen anchor point* Center; *This container anchor point* Center; *X position* 0; *Y position* 0; *Parent container* None; *Parent container anchor point* Automatic (Bottom left); *This container anchor point* Automatic (Top left); *Named frame anchor point* Bottom left; *This container anchor point* Top left; *X offset* 0; *Y offset* 0; *Fill* Columns (fill top to bottom first); *Per row or column (0 = one line)* 0; *Grow horizontally* Right; *Grow vertically* Down; *Spacing (px)* 2 px; *Line spacing (px)* 2 px |
| Containers > Layout > Mouse | 5 | *Click-through* off; *Show tooltips* on; *Tooltips in combat* on; *Tooltip position* Below, to the left; *Right-click to cancel* on |
| Containers > Layout > Label | 6 | *Show name label* off; *Use the skin's color* on; *Use the skin's shadow* on; *Justify* AUTO; *X offset* 0; *Y offset* 0 |
| Containers > Bar style > Bar | 11 | *Width (px)* 220 px; *Height (px)* 18 px; *Color by* One color; *Drains toward* Toward the left; *Smooth animation* off; *Use the skin's color* off; *Use the skin's color* off; *Use the skin's color* off; *Show spark* on; *Spark width (px)* 8 px; *Show the spark on auras without a duration* on |
| Containers > Bar style > Name text | 7 | *Show* on; *Use the skin's color* on; *Use the skin's shadow* on; *Justify* Left; *Anchor point* Left; *X offset* 4; *Y offset* 0 |
| Containers > Bar style > Time text | 8 | *Show* on; *Use the skin's color* on; *Use the skin's shadow* on; *Justify* Right; *Anchor point* Right; *X offset* -4; *Y offset* 0; *Time format* Blizzard (1 unit, 90 s -> 1 m) |
| Containers > Bar style > Stack text | 7 | *Show* on; *Use the skin's color* on; *Use the skin's shadow* on; *Justify* Right; *Anchor point* Bottom right; *X offset* -1; *Y offset* 1 |
| Containers > Bar style > Icon | 5 | *Icon position* Left of the bar; *Icon size (0 = bar height)* 0; *Icon gap (px)* 1 px; *Icon zoom* 0.08; *Use the skin's color* off |
| Containers > Bar style > Pandemic | 3 | *Recolor the time in the pandemic window* off; *Pandemic window (seconds left)* 5; *Highlight the pandemic window* off |
| Containers > Icon style > General | 8 | *Width (px)* 32 px; *Height (px)* 32 px; *Icon zoom* 0.08; *Show cooldown swipe* on; *Reverse the swipe* off; *Draw the swipe's edge* on; *Swipe darkness* 60%; *Blizzard countdown numbers* off |
| Containers > Icon style > Border | 2 | *Use the skin's color* off; *Color the border by dispel type* on |
| Containers > Icon style > Time text | 8 | *Show* on; *Use the skin's color* on; *Use the skin's shadow* on; *Justify* Center; *Anchor point* Bottom; *X offset* 0; *Y offset* -12; *Time format* Blizzard (1 unit, 90 s -> 1 m) |
| Containers > Icon style > Stack text | 7 | *Show* on; *Use the skin's color* on; *Use the skin's shadow* on; *Justify* Right; *Anchor point* Bottom right; *X offset* -1; *Y offset* 1 |
| Containers > Icon style > Pandemic | 3 | *Recolor the time in the pandemic window* off; *Pandemic window (seconds left)* 5; *Highlight the pandemic window* off |
| Containers > Text style > General | 9 | *Size to fit* on; *Width (px)* 220 px; *Height (px)* 16 px; *Custom template* $spellname$[ x$stacks$][ - $remainingduration$]; *Justify* Left; *Vertical justify* Middle; *X offset* 2; *Y offset* 0; *Time format* Blizzard (1 unit, 90 s -> 1 m) |
| Containers > Text style > Text | 13 | *Use the skin's color* off; *Use the skin's shadow* on; *Glow behind the text* off; *Use the skin's color* off; *Intensity* 100%; *Thickness (px)* 2 px; *X offset* 1; *Y offset* -1; *Color the dispel type* off; *Backdrop in the dispel color* off; *Backdrop opacity* 35%; *Edge in the dispel color* off; *Edge thickness (px)* 1 px |
| Containers > Text style > Icon | 5 | *Icon position* Hidden; *Icon size (0 = line height)* 0; *Icon gap (px)* 2 px; *Icon zoom* 0.08; *Use the skin's color* off |
| Containers > Text style > Pandemic | 3 | *Recolor the time in the pandemic window* off; *Pandemic window (seconds left)* 5; *Blink in the pandemic window* off |
| Containers > Text style > Animation | 4 | *Effect* None; *Seconds per cycle* 1; *Faded to* 30%; *Bounce height (px)* 3 px |

*Justify* on the name label reads "Default: centered on bars and text, left on icons." instead, because its stored
value stands for that rule.

### D-5: *Use the skin's color* says that class color wins (SR-2)

- **Question id:** `SETTINGS:words:Containers.Styles/Use the skin's color`
- **Proposed:** the library's sentence, with each row's own names: "Draw this text in the skin's HUD text color. The
  Font color swatch is not read while this is on, and Use class color comes first." The bar, background, border and glow
  boxes name their own surface and swatch.
- **Consequences:** `NS.FollowRow` takes the surface's name. *Use the skin's shadow* reads "Draw this text with the skin's
  shadow. Font shadow is not read while this is on.", as in the library.
- **Recommendation:** fix.

### D-6: rows under a text's *Show* gray while it is off (SR-3)

- **Question id:** `SETTINGS:words:Containers.Bar and Icon style/text tabs`
- **Now:** the rows still move and nothing on the screen changes.
- **Proposed:** while *Show* is off, every row below it grays, except the font color swatch, and the *Placement* rows,
  *Time format* and the two *Use the skin's* boxes end with "Needs Show.".
- **Consequences:** five tabs, one helper shared by both files. Rows that already gray for another reason keep it.
- **Recommendation:** fix.

### D-7: Layout wording (SR-4, SR-5, SR-6)

- **Question id:** `SETTINGS:words:Containers.Layout/Mouse, Label, Position and growth`
- **Proposed:**

| Row | New tooltip (the default sentence comes with D-4) | Grays while |
|---|---|---|
| Click-through | "Let the mouse pass through this container: no tooltips and no clicks. Use it where a container lies over a unit frame or open ground you point at." | never |
| Show tooltips | "Show an aura's tooltip when you point at it. While this is on, the container's whole area takes the mouse, so mouseover targeting and mouseover macros do not reach what is under it. Does nothing while Click-through is on." | *Click-through* is on |
| Tooltips in combat | "Keep showing tooltips while you are in combat. Needs Show tooltips." | *Show tooltips* is off, or *Click-through* is on |
| Tooltip position | "Where the tooltip appears. Needs Show tooltips." | the same |
| Right-click to cancel | "Right-click one of your own buffs or weapon enchants to cancel it. Does nothing while Click-through is on." | *Click-through* is on |
| Label: *Justify*, *X offset*, *Y offset*, both *Use the skin's* boxes | today's words, then "Needs Show name label." | as today |
| Spacing (px) | "Gap between the auras in a line, in pixels." | never |
| Line spacing (px) | "Gap between two rows or columns, in pixels. Also the gap to a container attached where a new row or column would start." | never |

- **Recommendation:** fix.

### D-8: the spark row's name (SR-7)

- **Question id:** `SETTINGS:words:Containers.Bar style/Bar`
- **Now:** *Show the spark on auras without a duration*.
- **Proposed:** *Show spark on permanent auras*: "A permanent aura's bar is full and never moves. Turn this off to hide
  its spark; a timed bar's spark then sits just inside its moving edge. Needs Show spark." It grays while *Show spark* is
  off.
- **Consequences:** `docs/known-limitations.md`, `docs/midnight-quirks.md` and STYLE-3 quote the old label and follow.
- **Recommendation:** fix.

### D-9: the icon beside a bar or a line of text (SR-8)

- **Question id:** `SETTINGS:words:Containers.Bar and Text style/Icon`
- **Proposed:**

| Today | New label | New tooltip |
|---|---|---|
| Icon size (0 = bar height) | *Icon size (px, 0 = bar height)* | "Width and height of the icon, in pixels. 0 makes it as tall as the bar." |
| Icon size (0 = line height) | *Icon size (px, 0 = line height)* | "Width and height of the icon, in pixels. 0 makes it as tall as the line." |
| Icon gap (px) | *Icon spacing (px)* | "Gap between the icon and the bar, in pixels." (text: "and the text") |
| Icon zoom | stays | "How much is cut off each edge of the icon: 0.10 is a tenth. The lowest value already hides the art's own border." Also on Icon style > General. |

- **Consequences:** two smoke rows quote the old labels and follow. Paths stay.
- **Recommendation:** fix.

### D-10: the Pandemic tabs (SR-9)

- **Question id:** `SETTINGS:words:Containers.Styles/Pandemic`
- **Proposed:** *Pandemic window (seconds left)* grays while nothing uses it, and ends "Needs Recolor the time in the
  pandemic window." on bars and icons, and "Needs Recolor the time in the pandemic window or Blink in the pandemic
  window." on text. *Pandemic-window time color* and *Pandemic-window highlight color* gain the matching sentence and are
  never grayed. On Text, the two switches end "Needs a duration field in the template.".
- **Recommendation:** fix.

### D-11: the cooldown swipe and the text effects (SR-10, SR-11, SR-12)

- **Question id:** `SETTINGS:words:Containers.Icon and Text style/swipe and effects`
- **Proposed:**

| Today | New label | New tooltip or change |
|---|---|---|
| Swipe darkness | *Swipe opacity* | "Opacity of the shaded part of the icon. Needs Show cooldown swipe." |
| Reverse the swipe; Draw the swipe's edge; Blizzard countdown numbers | stay | each ends "Needs Show cooldown swipe." |
| the four rows above | | gray while *Show cooldown swipe* is off |
| Seconds per cycle | *Cycle duration (seconds)* | "How long one pulse, blink or bounce lasts." |
| Faded to | *Faded opacity* | "Opacity of the line at the low point of a pulse or blink." |
| Backdrop opacity | stays | "Opacity of the backdrop behind the text. Needs Backdrop in the dispel color." |
| Edge thickness (px) | stays | "How thick the edge is, in pixels. Needs Edge in the dispel color." |

- **Consequences:** `docs/smoke-tests.md` quotes *Seconds per cycle* and *Faded to* once each and follows.
- **Recommendation:** fix.

### D-12: report the library's gaps (U-1, U-2)

- **Question id:** `SETTINGS:words:LibKa0s/composed rows`
- **Proposed:** one issue on `LibKa0s`, the same one the KickCD and AbsorbTracker reviews of today ask for, with one more
  line: a composed group that can gray its rows and not only say *Needs*. Nothing changes here.
- **Recommendation:** report it, once for all.

D-4 goes first, because every other tooltip change carries its sentence. The rest do not depend on one another.

## The standards check

| Rule | Result |
|---|---|
| options-ui-§25, §27 (coverage, the register) | SC-1, SC-2 |
| options-ui-§3, §7, §13, §14 (pages, headings, rail, band) | met |
| options-ui-§15 (*Master controls*) | met; the two game-frame switches are the allowed extras |
| options-ui-§16, §17 (composed blocks, class color) | met; the register's own-color rows stand |
| options-ui-§20 (*Keybindings*) | does not apply: no bindings |
| options-ui-§21, §32, §33 (words) | SR-1 to SR-12 |
| options-ui-§22 (hidden controls) | met |
| options-ui-§24 (*Window*, with *Tool window scale*) | met |
| options-ui-§28 (one control per setting) | met |
| options-ui-§31 (names, orphans) | met |
| options-ui-§34 (density) | SL-1 |
| options-ui-§35 (label length) | SR-7 |

## Trade-offs

- **Two combat rules.** After D-2 a container can be hidden by its own rule or by the general one. The tooltip names the
  other, and `/am diagnostics` prints both.
- **More gray rows.** A player who sets up a text before showing it has to tick *Show* first.
- **Familiar names go.** Five labels change. The slash paths keep their names.
- **Longer tooltips.** The default adds a few words to 162 rows; the two longest tooltips on *Mouse* get much shorter.

## Mockups

Containers > Filters > Situations (D-2):

```text
 --- Which units ---
 Unit type [ All          v ]     Reaction [ All           v ]
 --- Show in ---
 [x] Open world                   [x] Dungeons
 [x] Scenarios and delves         [x] Raids
 [x] Battlegrounds                [x] Arenas
 --- Combat ---
 Container visibility [ Always    v ]
```

Containers > Layout > Mouse with *Click-through* on (D-7), gray rows in brackets:

```text
 [x] Click-through
 --- Tooltips ---
 ( [x] Show tooltips )            ( [x] Tooltips in combat )
 ( Tooltip position [ Below, to the left v ] )
 --- Clicks ---
 ( [x] Right-click to cancel )
```

## Fixed-by-design draft

Every row waits for the owner (D-1). The colors that keep their own value (the expiring color, the dispel colors, the
swipe's black, the spark's art) are on the skin gate's list in `tests/skin_gate.lua` and are not repeated.

| # | Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|---|
| F-1 | Height of the bar's spark | `modules/Style_Bars.lua:330` | twice the bar's height | The art fades out toward its ends, so this height puts its bright part on the bar at any size. *Spark width (px)* sets the rest. | A player wants a spark that stays inside the bar. | pending |
| F-2 | Form of the pandemic highlight | `modules/Style_Bars.lua:97`, `modules/Style_Icons.lua:57` | a flat wash over the whole bar or icon | The game turns one region on and off for the addon; a wash is the form that works on both at any size. | Issue #14 is taken up. | pending |
| F-3 | Colors and thickness of an icon's dispel border | `modules/Style_Icons.lua:100` | the game's colors; as thick as your border, 1 px without one | The owner ruled on 2026-09-13 that *Dispel colors* does not drive icons, so they match the game's own frames. | A player asks for their own dispel colors on icons. | pending |
| F-4 | Stack count of a single stack | `modules/Style_Text.lua:405` | not written below 2 | The game writes the count on bars and icons and leaves out a 1. Text containers do the same, so the three styles agree. | The game lets an addon pick the lowest count it writes. | pending |
| F-5 | Space between a bar's name and its time | `modules/Style_Bars.lua:314` | 4 px | It only stops a long name from touching the time. The offsets place both texts. | The two texts touch at a font size the panel offers. | pending |
| F-6 | Inset and height of the name label | `modules/Anchors.lua:896`, `:912` | 4 px; as tall as the drag strip | The label takes the drag strip's place, so nothing moves when a container is locked. *X offset* and *Y offset* move it. | The label's font no longer fits that height. | pending |
| F-7 | Space between stacked rows of a text, and around a fitted box | `core/Constants.lua:336`, `:340` | 2 px and 2 px | They keep outlines from touching or being cut off. *Size to fit* off gives the box any size. | An outline is cut off at a font size the panel offers. | pending |
| F-8 | Speed and low point of the pandemic blink | `core/Compat.lua:328` | a step each 0.25 seconds, down to 10% | The game draws it from a list of points, more for a longer window. This is the pace measured to run smoothly on both clients. | A player finds the blink too fast or too faint. | pending |
| F-9 | Distances that attach and detach a dragged container, and the size of the marks | `core/Constants.lua:169`, `:178`, `modules/Anchors_Snap.lua:380` | 24 and 128; dots 10 px, line 2 px | The owner set the second distance after two in-game rounds. Holding Shift turns attaching off for one drag. | A container attaches or lets go by accident. | pending |
| F-10 | Outline of an unlocked, empty container | `modules/Container.lua:823` | 1 px | It shows only while unlocked, to mark where the first aura will be. Its color follows the skin. | The outline cannot be seen under one of the skins. | pending |
| F-11 | The full test set of 16 auras | `modules/Preview.lua:149` | `/am test full` only | It is a check for long lists, not a way to play, and it ends with the session. The *Test mode* box shows the normal set. | A player needs more or fewer sample auras than 16. | pending |
| F-12 | When the preset picker opens, and its width | `settings/PresetPicker.lua:101`, `:840` | once, 300 px wide | It is a first-run window. *Presets* on the General page and `/am preset` reach the same choices later. | Issue #28 (a first-run tour) replaces it. | pending |
