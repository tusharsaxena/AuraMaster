Delta: LibKa0s v1.151.1 -> v1.152.0

Item SB-SET. Both payloads come from `git -C ../LibKa0s archive v1.152.0 LibKa0s testkit` (`91c9a84e`). The tag was local on
this day. If it moves before it is pushed, this is a refresh (`06_REFRESH_1.md`).

## Base

The `Bundles` line of `CLAUDE.md` names v1.151.1, and the newest bundle ends there. No span bundle is owed.

## Payload

Before the copy, `diff -rq` of the v1.151.1 tag against `libs/LibKa0s/` and `tests/_kit/` found nothing forked. The new tag
adds no file. One file leaves, `OptionsSaveBox.lua`, and four change with it: `LibKa0s.xml` and the three below. After the
copy every file here is the tag's, byte for byte.

| File | Old | New |
|---|---|---|
| `Options.lua` | 45 | 46 |
| `OptionsWidgets.lua` | 51 | 52 |
| `OptionsSaveBox.lua` | 2 | removed |
| `WidgetsSaveBox.lua` | 2 | 3 |

The test kit stays at revision 84, byte for byte.

## Contract changes

`O.SaveBox`, `O.SaveBoxState`, `O.DropSaveDrafts`, `row.saveBox` and `row.draftKey` are gone. A text row on a settings page
is AceGUI's own box again. `W.SaveBox` stays, for an addon's own windows.

## Changed here for it

- `core/AuraMaster.lua` no longer drops unsaved text on a profile change, and the Options stub loses the three members.
- Name, Frame name and Custom template are plain rows: no `draftKey`, and the descriptor's `set` and `applyDefault` are as
  they were, with the page redrawn on the next frame.
- Spell categories: Rename this category stores on Enter or Okay, and an empty name puts the stored one back. New
  category's name has its Create category button beside it again.
- `tests/test_save_boxes.lua` and `tests/save_box_bench.lua` are gone, with smoke checks PANEL-30, FILT-69 and FILT-70.

## Declarations

- **Icons:** the line is kept. This release draws no new icon.
- **Forever:** `no.` kept.
