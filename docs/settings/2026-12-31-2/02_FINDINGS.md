# Settings review 2026-12-31, second run: findings

## Coverage now

46 elements and knobs, the same on both clients: 28 reached by a row, an editor, a library spec or a recorded color
ruling, 5 not applicable, and 13 on the fixed-by-design register. No gap is left.

## Missing (SC)

None.

## Misplaced (SL)

None.

## Badly worded (SR)

None that this addon can fix. SR-1 of the last review is fixed. Its text said that every other row under a switch
already says so, which was wrong: the shared border rows under *Upstream items* do not.

## Upstream items

All three are open on `LibKa0s` already, so nothing is asked.

- **U-3** (LibKa0s#188, options-ui-§21 and §32). With *Show border* off, the rows of its block stay live and do not say
  "Needs Show border.": Bar style > *Bar* and > *Icon*, Icon style > *Border*, Text style > *Icon*. The switch and the
  rows come from one composed block.
- **U-4** (LibKa0s#187, options-ui-§21). The two fade sliders of the *Window* tab gray while *Fade windows and displays*
  is off and do not say so. Their words are the library's (options-ui-§24).
- **U-5** (LibKa0s#188, options-ui-§32). *Use class color* beside *Spark color* and beside *Glow color* say which switch
  they need and do not gray with it. A composed color pair has no field for that, which is U-1 of 2026-12-30.

## Side findings

None.

## Taste notes

Not questions, and nothing is proposed. Those of the two reviews before stand.

## For another part

Nothing: coverage, layout and words were all read in this run.

## Carried forward

- Every decision of `docs/settings/2026-12-30/` and `docs/settings/2026-12-31/` is ruled and built.
- **Issue #14** (other ways to mark the pandemic window) stays open. The register's row on the pandemic highlight names
  it.
