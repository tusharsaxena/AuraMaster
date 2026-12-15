# 05 Summary: LibKa0s v1.133.0 -> v1.134.0

Written 2026-12-15 by the FF-1 re-vendor on `feat/2026-12-15-fade-fold-marker`. The run's plan decided everything (03_DECISIONS.md).

## The copy (the `FF-1:` commit)
- Both payloads match `git -C ../LibKa0s archive v1.134.0` (commit `a7d4b3a8`, a local tag not yet pushed): `diff -rq` is empty both ways for `tests/_kit`, and for the library prints only the `Only in <scratch>/new/LibKa0s/media/...` lines of the undeclared icons and the voice files. The prune (`tools/prune-icons.lua` of the tag) kept the declared 15 icons, as before.
- `CLAUDE.md:36` and `DEPENDENCIES.md:107` name v1.134.0. The icons line is unchanged.
- The standard's reference: the TOC `X-Standard`, the README badge and the `CLAUDE.md` compliance section carry no version and already point at the standard; the two vendored quirks catalogs (`docs/midnight-quirks.md`, `docs/forever-quirks.md`) match v2.133.0's `client-quirks` and `forever-quirks` sections byte for byte (CR stripped) and are restamped v2.133.0.

## Re-pins
- `settings/OptionsSetup.lua`: the degraded Options stub carries `FadeRows` (an empty row list), for `tests/test_surface_parity.lua`.
- Three citations of `settings/OptionsSetup.lua` move by the stub's three lines.
- No suite pinned `KIT_VERSION` or a moved minor.

## Delivered for free (class A)
- The debug console, its copy window and the perf panel fade; the skin picker and the icon browser fade in.

## Adopted / declined
- B1 adopted in FF-2. B2 not applicable.

## Gate (FF-1)
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 243 files.
- `lua tests/run.lua`: 2665 passed, 0 failed, 1 skipped, 2666 total.
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`: 2664 passed, 0 failed, 2 skipped, 2666 total.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
