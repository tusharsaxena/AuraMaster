# Settings review 2026-12-31, second run: inventory

- **Addon:** Ka0s Aura Master 2.2.0 (`AuraMaster.toc`), branch `feat/2026-12-30-pre-release`, read at `7534711`.
- **Vendored LibKa0s:** v1.152.0 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.154.0
- **Standard's source:** the sibling checkout `../WowAddonStandards` at `e0d5927`, equal to `origin/master`. Since
  v2.153.1 its options-ui section gained one rule, options-ui-§36 (a settings page has no save box). The rest of the
  section reads as it did.
- **Clients:** `retail+forever`.
- **Follows:** `docs/settings/2026-12-31/`, closed: its one decision is ruled and built.
- **How it was read:** this inventory starts from the one before it and lists what changed since `44e630d`. Every row
  of the live schema (`NS.Schema`) was then read again as its hover draws it, on a headless load of each client, for
  its label's length, its ending, its default sentence and whether it grays or hides. Page, tab, section, path, label
  and dependence are the same on both clients.

## What changed since the last inventory

| Change | Where | What a player sees |
|---|---|---|
| The save boxes are gone (LibKa0s v1.152.0) | *Name*, *Frame name*, *Custom template*, *Rename this category* | the game's own text box again: Enter or its Okay stores the text |
| The add box is gone | General > *Spell categories*, `settings/GeneralUserCategories.lua` | *New category's name* beside the **Create category** button, as before the save boxes |
| D-1 of the last review | Layout > *Label*, Text style > *Text* | eight rows say which switch they need, and *Use the skin's color* under *Glow* grays |
| Disabling ends test mode and a preset preview | `modules/Presets.lua`, `core/LifecycleSetup.lua` | no row changed |
| Debug lines | `core/`, `modules/`, `settings/` | nothing on the panel |

## Settings rows

325 rows: General 32, Containers 5, Filters 58, Layout 41, Bar style 89, Icon style 50, Text style 50. The table of
2026-12-30, with the changes the 2026-12-31 inventory lists, stands for every row but the text boxes and the eight rows
above.

- **Label length:** no label is over 40 characters.
- **Defaults:** every row says its default, but the color swatches and the empty boxes.

## Density (options-ui-§34)

| Page > tab | Sections (rows) | Result |
|---|---|---|
| Filters > Categories, a buff container | Spell categories (13, one switch and the player's own) | over, kept by the owner on 2026-12-31 |
| every other tab | as in the last inventory | within |

## Elements and knobs

The 46 of the last inventory. Nothing new is drawn and no new value decides anything: the code added since holds debug
lines, the order a disable tears things down in, and the text boxes above. The 12 rows of `docs/settings-panel.md` >
*Fixed by design* stand, and none of their triggers has happened.

## Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua`, sharded and serial | 2788 passed, 0 failed, 1 skipped | 2787 passed, 0 failed, 2 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 256 files | the same run |
| `python3 -m pytest -q tools/spell-research` | 458 passed | the same run |
| `lua tests/perf.lua` | 76 checks, 0 over | 76 checks, 0 over |

The first Retail run of `tests/perf.lua` had one time budget over (`testModeFill20`, 10.2 of 10 ms) while other suites
shared the machine. The rerun read 5.9 ms.
