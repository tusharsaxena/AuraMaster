# 05 Summary: LibKa0s v1.132.0 -> v1.133.0

Written 2026-12-14 by the RV133-AM re-vendor on `feat/2026-12-13-issue-batch`. The run's brief decided everything (03_DECISIONS.md).

## The copy (the `RV133-AM:` commit)
- Both payloads match `git -C ../LibKa0s archive v1.133.0` (commit `07813e50`, a local tag not yet pushed): `diff -rq -x media` is empty both ways for the library, and `tests/_kit` is identical. The prune (`tools/prune-icons.lua` of the tag) kept the declared 15 icons and removed the rest and the voice files, as before.
- `CLAUDE.md:36` and `DEPENDENCIES.md:107` name v1.133.0. `CLAUDE.md:37` gains `expand` and `minimise`, which the console's mark draws; `libs/LibKa0s/media/icons/expand.tga` and `minimise.tga` now ship.
- README `## Credits`: the Open Iconic sentence names the debug console's minimize button.
- `docs/module-map.md`'s PresetPicker row records the carve-outs: the picker is a popup (D7), the containers are HUD displays with no title band (D8), and the console's mark is the library's (D9).

## Re-pins
- `tests/test_setups.lua` (declared == drawn) adds `expand` and the minimize key to the library-drawn set.
- `tests/prose_waivers.lua` waives `minimis` on `CLAUDE.md`, the library's catalog key.
- No suite pinned the console's title-bar offsets, order, minimum width or `DebugLogWindow` minor, so none of the consumer re-pins the LibKa0s CHANGELOG lists applied here.

## Delivered for free (class A)
- The debug console's minimize mark and fold (LK-139). Smoke: DIAG-23 (owner to run).

## Adopted / declined
- Nothing to adopt: no surface of this addon is in the rollout's adopting list.

## Gate
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 243 files.
- `lua tests/run.lua`: 2665 passed, 0 failed, 1 skipped, 2666 total.
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`: 2664 passed, 0 failed, 2 skipped, 2666 total.
