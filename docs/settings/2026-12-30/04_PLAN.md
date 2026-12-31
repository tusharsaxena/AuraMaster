Status: closed
Lenses: coverage, layout, words

# Settings review 2026-12-30: plan

## Rulings

The owner answered all twelve on 2026-12-31, through `docs/pre-release-checklist/attempt.json`. Every answer is the
recommendation as shown.

| Decision | Findings | Question id | Ruling | Date |
|---|---|---|---|---|
| D-1 | SC-1 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | yes: adopt all 12 rows as fixed | 2026-12-31 |
| D-2 | SC-2 | `SETTINGS:gap:modules/Container.lua:container visibility` | yes: build | 2026-12-31 |
| D-3 | SL-1 | `SETTINGS:move:Containers.Filters/Categories` | yes: keep it in one section | 2026-12-31 |
| D-4 | SR-1 | `SETTINGS:words:every page/default sentence` | yes: fix | 2026-12-31 |
| D-5 | SR-2 | `SETTINGS:words:Containers.Styles/Use the skin's color` | yes: fix | 2026-12-31 |
| D-6 | SR-3 | `SETTINGS:words:Containers.Bar and Icon style/text tabs` | yes: fix | 2026-12-31 |
| D-7 | SR-4, SR-5, SR-6 | `SETTINGS:words:Containers.Layout/Mouse, Label, Position and growth` | yes: fix | 2026-12-31 |
| D-8 | SR-7 | `SETTINGS:words:Containers.Bar style/Bar` | yes: fix | 2026-12-31 |
| D-9 | SR-8 | `SETTINGS:words:Containers.Bar and Text style/Icon` | yes: fix | 2026-12-31 |
| D-10 | SR-9 | `SETTINGS:words:Containers.Styles/Pandemic` | yes: fix | 2026-12-31 |
| D-11 | SR-10, SR-11, SR-12 | `SETTINGS:words:Containers.Icon and Text style/swipe and effects` | yes: fix | 2026-12-31 |
| D-12 | U-1, U-2 | `SETTINGS:words:LibKa0s/composed rows` | yes: report it, once for all | 2026-12-31 |

## Final layout

As `03_PROPOSAL.md` shows it: no answer changed a condition. Pages, rail, tabs and their order stay.

| Page > tab | Sections and rows after the change |
|---|---|
| Containers > Filters > Situations | *Which units* 2, *Show in* 6, *Combat* 1 (new: *Container visibility*). 3 sections, 9 rows |
| Containers > Filters > Categories, a buff container | *Spell categories* stays at 13 rows and one line per category of the player's own, over options-ui-§34's 12, kept by D-3 |
| every other tab | the same rows in the same places |

## Claude's calls

- D-4 is built first, because every other tooltip change carries its sentence, then D-2, D-1 with D-3, and the wording.
- D-4 stamps every row the addon writes, so the name of a category in a Show or Hide grid says "Default: Show." as well.
- A fixed ending ("Needs ...", "Multiplied by ...") is a row's own `tail` field in `settings/Schema.lua`, so the default
  sentence always comes before it.
- D-9's new *Icon zoom* tooltip is also on Icon style > General, as the proposal says; its other rows are D-11's.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-4 | SR-1 | fix | `settings/Schema.lua`, `settings/Bars.lua`, `settings/Icons.lua`, `settings/Text.lua`, `settings/Layout.lua` | `tests/test_settings_words.lua` | SETLAYOUT-11 | done | `D-4:` |
| D-2 | SC-2 | build | `settings/Filters.lua`, `modules/Container.lua`, `defaults/Profile.lua`, `core/Constants.lua`, `modules/Diagnostics.lua` | `tests/test_container_visibility.lua` | FILT-71 | done | `D-1 + D-2 + D-3:` |
| D-1 | SC-1 | fixed | `docs/settings-panel.md` | none: documentation | none | done | `D-1 + D-2 + D-3:` |
| D-3 | SL-1 | keep | `docs/settings-panel.md` | none: documentation | none | done | `D-1 + D-2 + D-3:` |
| D-5 | SR-2 | fix | `settings/Schema.lua` | `tests/test_settings_words.lua` | SETLAYOUT-12 | done | `D-5 to D-11:` |
| D-6 | SR-3 | fix | `settings/Schema.lua`, `settings/Bars.lua`, `settings/Icons.lua` | `tests/test_settings_words.lua` | SETLAYOUT-13 | done | `D-5 to D-11:` |
| D-7 | SR-4, SR-5, SR-6 | fix | `settings/Layout.lua` | `tests/test_settings_words.lua` | SETLAYOUT-14 | done | `D-5 to D-11:` |
| D-8 | SR-7 | fix | `settings/Bars.lua` | `tests/test_settings_words.lua` | SETLAYOUT-15 | done | `D-5 to D-11:` |
| D-9 | SR-8 | fix | `settings/Bars.lua`, `settings/Icons.lua`, `settings/Text.lua` | `tests/test_settings_words.lua` | SETLAYOUT-15 | done | `D-5 to D-11:` |
| D-10 | SR-9 | fix | `settings/Bars.lua`, `settings/Icons.lua`, `settings/Text.lua` | `tests/test_settings_words.lua` | SETLAYOUT-16 | done | `D-5 to D-11:` |
| D-11 | SR-10, SR-11, SR-12 | fix | `settings/Icons.lua`, `settings/Text.lua` | `tests/test_settings_words.lua` | SETLAYOUT-17 | done | `D-5 to D-11:` |
| D-12 | U-1, U-2 | report | none | none | none | done | the main session files it on `LibKa0s` |
