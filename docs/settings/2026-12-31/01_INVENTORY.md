# Settings review 2026-12-31: inventory

- **Addon:** Ka0s Aura Master 2.2.0 (`AuraMaster.toc`), branch `feat/2026-12-30-pre-release`, read at `baf1dfd`.
- **Vendored LibKa0s:** v1.151.1 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.153.1
- **Standard's source:** the sibling checkout `../WowAddonStandards` at `2a41941`, equal to `origin/master`. Its
  options-ui section is the one the last review read.
- **Clients:** `retail+forever`.
- **Follows:** `docs/settings/2026-12-30/`, closed: its twelve decisions are ruled and built.
- **How it was read:** this inventory starts from the 2026-12-30 one and lists only what changed since `4c0b358`, the
  commit that one read. Every row of the live schema (`NS.Schema`) was then read again as its hover draws it, on a
  headless Retail load, for the label length, a dependent row's ending and the length of its tooltip. The rows that differ on
  WoW Forever did not change.

## What changed since the last inventory

| Change | Where | What a player sees |
|---|---|---|
| Save boxes, LibKa0s v1.151.1 | *Name*, *Frame name*, *Custom template*, *Rename this category* | the box stores on Enter or its own **Save**, and shows what is not saved |
| The add box | General > *Spell categories*, `settings/GeneralUserCategories.lua` | **Add** inside the *New category's name* box; the *Create category* button is gone |
| Refusals while the addon is off | *Presets* and *Pick a frame...*, `Sl.RefuseWhileDown` in `settings/Slash.lua` | one chat line, and the control keeps its value |
| The last review's decisions | `docs/settings/2026-12-30/04_PLAN.md` | one new row, seven new names, the default in every tooltip, more rows that gray |

## Settings rows

325 rows: General 32, Containers 5, Filters 58, Layout 41, Bar style 89, Icon style 50, Text style 50. The table in the
2026-12-30 inventory stands for every row but these:

| Page > tab | Section | Path | Now |
|---|---|---|---|
| Filters > Situations | *Combat* | `container.filter.visibility` | new: *Container visibility*, Always, Only in combat or Only out of combat; default Always |
| Bar style > Bar | *Spark* | `container.bars.sparkTimeless` | *Show spark on permanent auras* |
| Bar style > Icon | *Size and position* | `container.bars.iconSize`, `.iconGap` | *Icon size (px, 0 = bar height)*, *Icon spacing (px)* |
| Icon style > General | *Cooldown* | `container.icons.swipeAlpha` | *Swipe opacity* |
| Text style > Icon | *Size and position* | `container.text.iconSize`, `.iconGap` | *Icon size (px, 0 = line height)*, *Icon spacing (px)* |
| Text style > Animation | *Loop* | `container.text.animSpeed`, `.animIntensity` | *Cycle duration (seconds)*, *Faded opacity* |
| Layout > Mouse; the text and Pandemic tabs | all | D-5 to D-11 of the last review | new words, and gray while the switch above is off |

## Density (options-ui-§34)

| Page > tab | Sections (rows) | Result |
|---|---|---|
| Filters > Situations | Which units (2), Show in (6), Combat (1) | within |
| Filters > Categories, a buff container | Spell categories (13, one switch and the player's own) | over, kept by the owner on 2026-12-31 |
| every other tab | as on 2026-12-30 | within |

## Elements and knobs

The 46 of the last inventory. The combat rule of a container is reached by a row now, and the 13 that no control reaches
are the 12 rows of `docs/settings-panel.md` > *Fixed by design*. Nothing new is drawn since.

## Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua`, sharded and serial | 2793 passed, 0 failed, 1 skipped | 2792 passed, 0 failed, 2 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 257 files | the same run |
| `python3 -m pytest -q tools/spell-research` | 458 passed | the same run |
