# 05 Summary: LibKa0s v1.134.0 -> v1.135.0

Written 2026-12-16 by the R8B-RV1 re-vendor on `feat/2026-12-16-owner-feedback-r8b`. The run's brief decided everything (03_DECISIONS.md).

## The copy (the `R8B-RV1:` commit)
- Both payloads match `git -C ../LibKa0s archive v1.135.0` (commit `ec4c6d03`, a local tag not yet pushed): `diff -rq` is empty for `tests/_kit`, and for the library prints only the `Only in <scratch>/new/LibKa0s/media/...` lines of the undeclared icons and the voice files. The prune (`tools/prune-icons.lua` of the tag) kept the declared icons, as before.
- Minors: Core 21 -> 22, Widgets 32 -> 33, WidgetsHeader 6 -> 7, OptionsComposeMaster 3 -> 4. Kit revision 76 unchanged.
- `CLAUDE.md:36` and `DEPENDENCIES.md:107` name v1.135.0. The icons line is unchanged.
- The standard's reference: the TOC `X-Standard`, the README badge and the `CLAUDE.md` compliance section carry no version and already point at the standard; the two vendored quirks catalogs (`docs/midnight-quirks.md`, `docs/forever-quirks.md`) match v2.134.0's `client-quirks` and `forever-quirks` sections byte for byte (CR stripped) and are restamped v2.134.0.

## Re-pins and stubs
- None owed: no suite pins a moved minor or the old *Lock frame* sentence; no Core-table stub (03 3g).

## Delivered for free (class A)
- The library windows' grips follow Core 22 (no host lock passed to them here).

## Adopted / declined
- B1 not applicable: AuraMaster builds no resize grip of its own, so R8B-GRIP is skipped.

## Gate (R8B-RV1)
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 244 files.
- `lua tests/run.lua`: 2676 passed, 0 failed, 1 skipped, 2677 total.
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`: 2675 passed, 0 failed, 2 skipped, 2677 total.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
