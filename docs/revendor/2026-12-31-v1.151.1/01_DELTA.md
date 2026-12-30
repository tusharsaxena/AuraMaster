Delta: LibKa0s v1.151.0 -> v1.151.1

The libka0s step of the pre-release chain. Both payloads come from `git -C ../LibKa0s archive v1.151.1 LibKa0s testkit
tools` (`9c695040`). The tag was local on this day: `git -C ../LibKa0s ls-remote --tags origin v1.151.1` prints nothing.
If it moves before it is pushed, this is a refresh (`06_REFRESH_1.md`).

## Base

`grep -n 'Bundles' CLAUDE.md` names v1.151.0. `git log -1 --format=%h -- libs/LibKa0s tests/_kit` is `1f50da7`, whose
`CLAUDE.md` names v1.151.0 too. The bundle before this one states v1.150.0 as its base, and so does the provenance line at
`1f50da7^`. Every tag vendored since the first bundle is recorded (96 of 96), so no span bundle is owed.

## Payload before the copy

`diff -rq` of the v1.151.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons, the `callout` sound
pack and the ten Forever files are missing here. Nothing had forked. After the copy, `diff -r` of the v1.151.1 tag against
both folders was empty, in content and in bytes, before the prune.

## Per-file minors

Every file `LibKa0s.xml` loads, old against new. Four moved, and `git -C ../LibKa0s diff --stat v1.151.0 v1.151.1 -- LibKa0s
testkit` names the same four.

| File | Old | New |
|---|---|---|
| `Options.lua` | 44 | 45 |
| `OptionsWidgets.lua` | 50 | 51 |
| `OptionsSaveBox.lua` | 1 | 2 |
| `WidgetsSaveBox.lua` | 1 | 2 |

The test kit stays at revision 84, byte for byte.

## Contract changes under the majors this addon looks up

`LibKa0s-Options-1.0` and `LibKa0s-Widgets-1.0` moved, and both are looked up here. The two versions of each document in
`../LibKa0s/docs/api/` were compared.

- **`applyDefault` may answer.** Options 44: "Reset one row. Same reasoning." Options 45 adds: "exactly `false` says the row
  was left alone, and a page's Defaults keeps its unsaved text." The surface and its argument did not move. See Blockers.
- **`O.DropSaveDrafts(rows)`** forgets by place. This addon calls it with no argument only (`core/AuraMaster.lua`), which
  forgets everything as before.
- **The green two seconds belong to the key.** No case here expected `saved` inside them.

## Blockers, fixed in this commit

- **The descriptor's `applyDefault` dropped the answer** (`settings/OptionsSetup.lua`). `NS.ApplyDefault` answers false for a
  row that carries `noReset`, and the descriptor returned nothing, so Defaults on the Containers page wiped unsaved text in
  Name, a row it never resets. It now passes the answer on, and answers false for the two rows the panel's resets skip.
  Case: `tests/test_save_boxes.lua`, "Defaults keeps unsaved text in Name". It failed on v1.151.0, and on v1.151.1 before the
  fix.

No suite pins an Options, OptionsWidgets or save box minor, and no stub member is new.

## Declarations

- **Icons:** the line is kept. This release draws no new icon.
- **Forever:** `no.` kept. No code here reads ForeverDB, Recipes or GatherNodes, and no TOC names `LibKa0sForever.xml`.
