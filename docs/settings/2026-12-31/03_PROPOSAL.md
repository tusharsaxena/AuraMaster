# Settings review 2026-12-31: proposal

## The target panel

The panel as it is, in the same places: `docs/settings/2026-12-30/03_PROPOSAL.md` with its rulings applied. Eight
tooltips gain their ending, and one row grays.

## Decisions

### D-1: the last eight rows under a switch say what they need (SR-1)

- **Question id:** `SETTINGS:words:Containers.Layout and Text style/Label font and glow`
- **Now:** the *Font* rows of Layout > *Label* gray while *Show name label* is off and do not say why. *Use the skin's
  color* beside *Glow color* stays live and silent while *Glow behind the text* is off.
- **Proposed:** the seven font rows end "Needs Show name label." The glow row ends "Needs Glow behind the text." and
  grays with the other glow rows. The two color swatches are never grayed.
- **Consequences:** words on eight rows and the gray on one. No name, path or default changes.
- **Recommendation:** fix. Every other row under a switch already does this.

## The standards check

| Rule | Result |
|---|---|
| options-ui-§25, §27 (coverage, the register) | met |
| options-ui-§3, §7, §13, §14 (pages, headings, rail, band) | met |
| options-ui-§15, §16, §17 (*Master controls*, composed blocks, class color) | met |
| options-ui-§21, §32, §33 (words) | SR-1 |
| options-ui-§22, §24, §28, §31 (hidden controls, *Window*, one control per setting, names) | met |
| options-ui-§34 (density) | met, with one section kept by the owner |

## Trade-offs

None.

## Mockups

No tab gains or loses a row.

## Fixed-by-design draft

None: the register in `docs/settings-panel.md` holds every fixed element.
