# Settings review 2026-12-30: findings

## Coverage now

46 elements and knobs, the same on both clients: 27 fully reached by a row, an editor, a library spec or a recorded
color ruling, 5 not applicable, and 14 with a piece no control in the panel reaches. Of those 14, one is worth a new
setting (SC-2) and the other 13 belong on a fixed-by-design register that does not exist yet (SC-1).

These are coverage items and not violations: this is the addon's first bundle that covers coverage
(options-ui-§25, *Commencement*).

## Missing (SC)

- **SC-1** (P3). **No fixed-by-design register.** `docs/settings-panel.md` has no `## Fixed by design` section, which
  options-ui-§27 asks of every addon. `03_PROPOSAL.md` drafts 12 rows for 13 elements, because the two drag elements
  share one.
- **SC-2** (P2). **A container cannot be limited to combat, or to out of combat, on its own.** *General visibility* on
  the General page is one rule for every container (`modules/Container.lua:671`, read in `ShouldShow` at `:751`). A
  container has rules for zones and for unit types (Filters > *Situations*), and none for combat. A player who wants
  the target's debuffs only in combat and long buffs only out of combat has to pick one rule for both. Rule:
  options-ui-§25 (*what an addon shows*). The pieces are there: the pass that applies the rule already runs at the
  start and end of combat (`core/AuraMaster.lua:178`) and is allowed in combat.

## Misplaced (SL)

- **SL-1.** Filters > *Categories* on a buff container has a section of 13 like choices, *Spell categories*, plus
  *Hide enchants without a duration* and one line for each category the player made. That is over options-ui-§34's 12.
  It is a Show and Hide grid that a player scans as one block, which is the exception that section names, but the
  exception needs the owner's ruling. No other section or tab is over a limit. Kind: regroup or keep.

Nothing else is out of place. The layout approved on 2026-12-09 is in the code as it was approved.

## Badly worded (SR)

### Every tab

- **SR-1.** **162 rows never say their default** (options-ui-§32, #146). They are the rows this addon writes itself.
  The library adds *Default: <value>.* to the rows it composes, so on *Bar* a player reads a default for *Bar opacity*
  and none for *Height (px)*. The 25 color swatches with no default are allowed, *Name* has no default to state, and
  *Frame name* has nothing stored. `03_PROPOSAL.md` lists the sentences. The one place to fix it is
  `NS.RegisterSchemaRows` (`settings/Schema.lua:350`), which already stamps each row's default.
- **SR-2.** **The 14 *Use the skin's color* boxes this addon writes leave out that class color wins.** They read "Draw this
  in the skin's look. Font color is not read while this is on." (`settings/Schema.lua:327`). With *Use class color* on
  as well, the class color is drawn (`Style.Followed`, `modules/Style.lua:90`), and the player sees no reason why. The
  library's own box says "... and Use class color comes first."

### Containers > Bar style and Icon style: Name, Time and Stack text

- **SR-3.** With *Show* off, the text is not drawn, but the rows below still move: the four *Placement* rows, *Time
  format* and most of the font block (`settings/Bars.lua:141`, `settings/Icons.lua:85`). The font rows say *Needs
  Show.*; the *Placement* rows, *Time format* and the two *Use the skin's* boxes do not. Layout > *Label* already
  grays its rows the same way. Rule: options-ui-§21 (dependent rows). Five tabs.

### Containers > Layout

- **SR-4** (*Mouse*). *Tooltips in combat* and *Tooltip position* do nothing while *Show tooltips* is off, and all
  four rows do nothing while *Click-through* is on (`modules/Style.lua:754`, `:766`). None is grayed and none says so.
  *Show tooltips* also runs to 439 characters and *Click-through* to 274, both on the same point.
- **SR-5** (*Label*). The rows gray while *Show name label* is off, but *Justify*, the two offsets and the two *Use
  the skin's* boxes do not say *Needs Show name label.* (`settings/Layout.lua:590`).
- **SR-6** (*Position and growth*). *Spacing (px)* and *Line spacing (px)* say "The gap between two auras in a line."
  and "The gap between two rows or columns." The glossary form names the unit. *Line spacing (px)* also sets the space
  to a container attached below or beside this one, which nothing says.

### Containers > Bar style

- **SR-7** (*Bar*). *Show the spark on auras without a duration* is 42 characters, over options-ui-§35's 40. It also
  does nothing while *Show spark* is off, is not grayed and does not say so (`settings/Bars.lua:131`).
- **SR-8** (*Icon*, and the *Icon* tab of Text style). *Icon gap (px)* is a form options-ui-§33 lists as wrong; the
  form is *Icon spacing (px)*. *Icon size (0 = bar height)* and *Icon size (0 = line height)* have no unit. *Icon
  zoom* says "Crop the icon's border art.", which does not say what a higher number does.

### Containers > the three Pandemic tabs

- **SR-9.** *Pandemic window (seconds left)* stays live while nothing uses it: on bars and icons, while *Recolor the
  time in the pandemic window* is off; on text, while that and *Blink in the pandemic window* are both off
  (`settings/Bars.lua:234`, `settings/Icons.lua:128`, `settings/Text.lua:494`). It and the two colors do not say what
  they need. On Text, the two switches gray without a duration field in the template, and do not say why.

### Containers > Icon style > General

- **SR-10.** *Reverse the swipe*, *Draw the swipe's edge*, *Swipe darkness* and *Blizzard countdown numbers* do
  nothing while *Show cooldown swipe* is off, and none is grayed. Only the last says so (`settings/Icons.lua:70` to
  `:76`). *Swipe darkness* sets an opacity, for which the word is *opacity* (options-ui-§33).

### Containers > Text style

- **SR-11** (*Animation*). *Seconds per cycle* puts its unit in the name; the form is *Cycle duration (seconds)*.
  *Faded to* does not say it is an opacity (`settings/Text.lua:518`, `:521`).
- **SR-12** (*Text*). *Backdrop opacity* and *Edge thickness (px)* gray with their switches but do not say what they
  need (`settings/Text.lua:437`).

## Upstream items

- **U-1** (LibKa0s, options-ui-§21). A composed group has a field for the words *Needs <label>.* and none to gray its
  rows, so each addon that wants both loops over the returned rows, as `settings/Layout.lua` does for the name label.
- **U-2** (LibKa0s, options-ui-§32 and §33). The same wording gaps the KickCD and AbsorbTracker reviews of today
  report: the color swatches of a class-color pair say only their own label, and the *Skin* tab's rows have no default
  sentence.

## Side findings

- While the addon is disabled, *Presets* and *Pick a frame...* still start their feature. Today's audit has it as
  AM-53, already before the owner. Not asked again here.
- The row counts in `docs/settings-panel.md` are one short for General. Today's audit has it as AM-54.
- `tests/perf.lua`'s `testModeFill20` took 10.7 ms against a ceiling of 10, on a loaded machine.
- Test mode needs no new sample data for anything proposed here.

## Taste notes

Not questions, and nothing is proposed.

- *Fill* (rows or columns) and *Direction* (the sort) are short for what they do. Their tooltips say it.
- The two dropdowns named *Preset* (the *Presets* tab, and beside *Maximum duration*) are on different pages.
- *Hide enchants without a duration* starts with *Hide*, a form the glossary keeps for a condition. It is one: turning
  it around would also turn the saved value around.
- The General page's *Defaults* tooltip says "to its addon default" where the standard's sentence says "to its
  default".
- *Horizontal nudge, in pixels.* on the offsets is friendly and clear.

## For another part

Nothing: coverage, layout and words were all read in this run.

## Carried forward

- **S-3 of the 2026-12-09 bundle** (headings drawn by a builder on *Filters*) is fixed: the headings come from the rows
  (smoke row FILT-68).
- **S-4 of the 2026-12-09 bundle** (the Containers page's *Defaults* tooltip adds a sentence to the standard's own) is a
  gap in the standard and stays as it was recorded. No change is proposed.
- **Issue #14** (other ways to mark the pandemic window) stays open. Register row F-2 names it.
