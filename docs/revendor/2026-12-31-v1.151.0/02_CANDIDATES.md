# Candidates: LibKa0s v1.150.0 -> v1.151.0

One, and it was decided before the re-vendor (standard v2.154.0, options-ui-§36; the owner's ruling of 2026-12-31).

- **`O.SaveBox`** (OptionsSaveBox 1; `docs/api/Options/version-44.5.50.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.1-docs.md`)
  for the two AceGUI edit boxes `settings/GeneralUserCategories.lua` makes itself: *Rename this category* and *New
  category's name*.

Not candidates, with the exemption each falls under:

- **Preview** (`settings/Text.lua`): a disabled box that only shows the rendered line. It is not input.
- **Add a spell** (`settings/GeneralSpells.lua`, `settings/Filters.lua`): the library's own `O.IdList` line, which has its
  own Add button and is the library's to move.
- **Profiles → New**: drawn by AceDBOptions and AceConfigDialog, not by this addon.

`W.SaveBox` has no use here: no window of this addon's own holds a text box.
