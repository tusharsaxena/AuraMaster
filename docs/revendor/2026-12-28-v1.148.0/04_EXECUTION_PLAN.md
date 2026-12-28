# Execution plan

One commit, RV-AM.

1. The payload whole, the provenance line, the prunes by `tools/prune-icons.lua`.
2. Tests first, red without the row: `tests/test_fade.lua` (the fourth row, its default, a write through the
   addon's seam, `W.ToolScale`, and an open console resized at once) and `tests/test_optionssetup.lua` (a composed row
   says its default once).
3. `toolScale = true` in `settings/General.lua`, `toolScale = 1` in `defaults/Profile.lua`. An added key, so no schema step.
4. Restamp `defaultAfter` on the rows whose words are this addon's (`settings/Bars.lua`, `settings/Text.lua`): without it
   the library leaves the default sentence out.
5. The pins `01_DELTA.md` lists, docs, and smoke rows FADE-12 and FADE-13.
