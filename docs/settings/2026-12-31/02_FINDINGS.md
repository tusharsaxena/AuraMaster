# Settings review 2026-12-31: findings

## Coverage now

46 elements and knobs, the same on both clients: 28 reached by a row, an editor, a library spec or a recorded color
ruling, 5 not applicable, and 13 on the fixed-by-design register. No gap is left.

## Missing (SC)

None.

## Misplaced (SL)

None. *Container visibility* sits with the other rules for when a container shows, last on *Situations*.

## Badly worded (SR)

- **SR-1** (P3). **Eight rows that do nothing while a switch is off do not say so.** The seven *Font* rows of Layout >
  *Label* come from one composed block with no `needs` (`settings/Layout.lua:576`), so they gray while *Show name label*
  is off and their tooltips do not say why. The five other rows of that tab end "Needs Show name label." since D-7 of the
  last review, whose finding SR-5 named only those five. The same goes for *Use the skin's color* beside *Glow color* on
  Text style > *Text* (`settings/Text.lua:407`): the other glow rows end "Needs Glow behind the text." and this one does
  not, nor does it gray. Rule: options-ui-§21, *Dependent rows*, and options-ui-§32.

## Upstream items

U-1 and U-2 of the last review stand. The owner ruled that both are reported on `LibKa0s`.

## Side findings

None.

## Taste notes

Not questions, and nothing is proposed. Those of the last review stand.

- *Show tooltips* and *Right-click to cancel* say "Does nothing while Click-through is on." where a row under a switch
  that is off would say "Needs". The owner ruled those words.

## For another part

Nothing: coverage, layout and words were all read in this run.

## Carried forward

- Every decision of `docs/settings/2026-12-30/` is ruled and built, so none is carried over.
- **Issue #14** (other ways to mark the pandemic window) stays open. The register's row on the pandemic highlight names
  it.
