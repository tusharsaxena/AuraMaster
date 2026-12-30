# Summary: LibKa0s v1.150.0 -> v1.151.0

- **Base:** v1.150.0, from the provenance line. Options 43 to 44, OptionsWidgets 49 to 50, OptionsSaveBox 1 and
  WidgetsSaveBox 1 new. Test kit 84, unchanged.
- **Blockers, fixed:** drafts dropped on a profile change, copy and reset; three members on the library-absent stub.
- **Correction to `01_DELTA.md`:** it says no row needs a `draftKey`. `container.name` does: `d.get("container")` answers
  nil here (`LibKa0s-Schema-1.0`'s `Read` never answers a root), so its unsaved text was dropped at a redraw. Fixed in
  SB-AM-02.
- **Adopted:** `O.SaveBox` on the two text boxes this addon makes, *Rename this category* and *New category's name* (an add
  box; the Create category button is gone).
- **Exempt:** the Text page's Preview (read-only), the library's Add a spell lines (their own Add button), and the Profiles
  page's New box (drawn by AceDBOptions). No window here holds a text box, so `W.SaveBox` has no caller.
- **Declarations:** icons and forever lines kept. No TOC line and no README credit changed.
- **Owed in game:** PANEL-30, FILT-69 and FILT-70.
- **Open upstream:** the tag is local until the run's merge. A redraw asked for on the next frame, the usual way out of a
  widget's own callback, ends the green two seconds after one frame, because only a redraw inside the save carries them
  over. This addon runs its redraw inside the save.
