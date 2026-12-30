Delta: LibKa0s v1.149.0 -> v1.150.0

Written before the copy, as step `libka0s` of a `/dev-copilot:wow-pre-release` run. Both payloads come from
`git -C ../LibKa0s archive v1.150.0 LibKa0s testkit tools`.

## Base

`grep -n 'Bundles' CLAUDE.md` names v1.149.0. `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `65309a6`, and
`git show 65309a6:CLAUDE.md` names v1.149.0 too. The newest bundle (`2026-12-29-v1.149.0`) states base v1.148.0, and
`git show 65309a6^:CLAUDE.md` agrees, so there is no base to correct.

Every tag this addon vendored since its first bundle has one: 94 vendored, 94 recorded, none left over. No span bundle is
owed.

## Payload before the copy

`diff -rq` of the v1.149.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons, the `callout` sound
pack and the ten Forever files are missing here. Nothing had forked, and the bytes agree as well.

## Per-file minors

Read from every file that the tag's `LibKa0s.xml` and `LibKa0sForever.xml` list. One moved:

| File | v1.149.0 | v1.150.0 | Here |
|---|---|---|---|
| `ForeverDBCreatures.lua` | 5 | 6 | Pruned under `LibKa0s forever: no.`, so it does not reach this addon |

What is left in `libs/LibKa0s/` is byte for byte what v1.149.0 left.

## Test kit

`Kit.VERSION` 83 -> 84. Two files differ: `framework.lua` (the number) and `degradation.lua` (`RecipeTaught` joins the
ForeverDB members a stub answers with nil). Both payloads are copied in one commit, so the pairing rule holds.

## Contract changes under the majors this addon looks up

None. The only major that moved is ForeverDB, and
`grep -rnE 'ForeverDB|Recipes|GatherNodes' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing.

## Blockers

None. No suite pins `KIT_VERSION` or a ForeverDB minor. The one suite that opens an icon file
(`tests/test_optionssetup.lua:501`) opens `info`, which is declared.

## Declarations

- **Icons:** kept. The nine names the tag's `docs/releasing.md` table asks of every host are there, with `copy`, `clear`,
  `minimise` and `expand` for the debug console (`core/DebugLogSetup.lua:13`). The addon draws `ph:question`, `close` and
  `settings` itself (`modules/Anchors.lua:741`, `:742`, `:751`). `eye` is the skin picker's preview button
  (`core/SkinSetup.lua:385` passes `preview`).
- **Forever:** `no.` kept, on the empty grep above. `AuraMaster.toc:29` loads `LibKa0s.xml`, and no TOC names
  `LibKa0sForever.xml`.
