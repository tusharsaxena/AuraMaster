Delta: LibKa0s v1.150.0 -> v1.151.0

Item SB-AM-01 of the save box run (Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`). Both payloads come from
`git -C ../LibKa0s archive v1.151.0 LibKa0s testkit tools` (`ac03634a`). The tag was local on this day:
`git -C ../LibKa0s ls-remote --tags origin v1.151.0` prints nothing. If it moves before it is pushed, this is a refresh
(`06_REFRESH_1.md`).

## Base

`grep -n 'Bundles' CLAUDE.md` names v1.150.0. `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `30e77ca`, whose
`CLAUDE.md` names v1.150.0 too, and the newest bundle (`2026-12-30-v1.150.0`) ends there. No span bundle is owed and no
base needs correcting.

## Payload before the copy

`diff -rq` of the v1.150.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons, the `callout` sound
pack and the ten Forever files are missing here. Nothing had forked. After the copy, `diff -r` of the v1.151.0 tag against
both folders was empty, in content and in bytes, before the prune.

## Per-file minors

`git -C ../LibKa0s diff --stat v1.150.0 v1.151.0 -- LibKa0s testkit tools` names five files.

| File | Old | New |
|---|---|---|
| `Options.lua` | 43 | 44 |
| `OptionsWidgets.lua` | 49 | 50 |
| `OptionsSaveBox.lua` | new | 1 |
| `WidgetsSaveBox.lua` | new | 1 |
| `LibKa0s.xml` | | loads the two new files |

The test kit stays at revision 84, byte for byte.

## Contract changes under the majors this addon looks up

`LibKa0s-Options-1.0` and `LibKa0s-Widgets-1.0` are both looked up here.

- **A `dialogControl = "EditBox"` row is a save box.** Three rows are one: `container.name` (`settings/Containers.lua`),
  `container.attach.frame` (`settings/Layout.lua`) and `container.text.template` (`settings/Text.lua`).
- **What a draft is kept by.** `d.get` of the parent path answers the selected container's own stored table (or its
  `attach` / `text` section), the same one twice, so unsaved text is kept per container and no row needs a `draftKey`.
- **A row's `set` may say whether it stored.** The descriptor's `set` (`settings/OptionsSetup.lua`) answered nothing, so the
  library compares the stored value before and after instead. That misreads one accepted write: a name the addon makes
  unique back to the one already stored. SB-AM-02 makes it answer.

## Blockers, fixed in this commit

- **A profile change, copy or reset owes `O.DropSaveDrafts()`.** `core/AuraMaster.lua`'s `prepareProfile` calls it first.
  Case: `tests/test_lifecycle.lua`.
- **The library-absent stub** lacked the three new members; `settings/OptionsSetup.lua` answers them with no-ops
  (`tests/test_surface_parity.lua`).

No suite pins an Options or OptionsWidgets minor. `tests/run.lua` reads its load list from `LibKa0s.xml`, so it needed no
new name.

## Declarations

- **Icons:** the line is kept. The save box's check mark is `confirm`, which is declared.
- **Forever:** `no.` kept, and no TOC names `LibKa0sForever.xml`.
