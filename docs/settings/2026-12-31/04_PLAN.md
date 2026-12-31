Status: closed
Lenses: coverage, layout, words

# Settings review 2026-12-31: plan

## Rulings

| Decision | Findings | Question id | Ruling | Date |
|---|---|---|---|---|
| D-1 | SR-1 | `SETTINGS:words:Containers.Layout and Text style/Label font and glow` | yes, as recommended: fix | 2026-12-31 |

## Final layout

The panel as it was: no row moves, comes or goes, so the counts per section and tab stay.

## Claude's calls

- The composed *Font* block takes the ending through its composer's `needs`, as the text tabs do. The two rows the
  addon adds to it already carried the same ending.
- *Use the skin's color* beside *Glow color* takes its ending and its gray on its own row. The composed swatch and
  class-color box beside it are left as they were: the ruling does not name them.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SR-1 | fix | `settings/Layout.lua`, `settings/Text.lua` | `tests/test_settings_words.lua` | SETLAYOUT-18 | done | `D-1 (2026-12-31):` |
