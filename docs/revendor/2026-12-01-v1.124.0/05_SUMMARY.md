# 05 Summary: LibKa0s v1.113.0 -> v1.124.0

Written 2026-12-01 by RV124-AM (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, milestone M1). This bundle holds Steps 0 to 4 of `/dev-copilot:wow-revendor-libka0s`. The run decided candidates and adoptions upfront, so milestone M2 adds `02_CANDIDATES.md`, `03_DECISIONS.md` and `04_EXECUTION_PLAN.md` here and extends this summary (this addon's M2 item is PS-AM, the DragHandle place spec).

## The copy
- Both payloads copied whole from `git -C ../LibKa0s archive v1.124.0` (d77d4858). Before the prune, `diff -r --strip-trailing-cr` and `diff -rq` (bytes) against the extract printed nothing for `libs/LibKa0s` and `tests/_kit`.
- `lua <scratch>/tools/prune-icons.lua .` kept the 13 declared icons and removed the rest, and removed every voice pack (`sounds none (no LibKa0s sounds: line)`). After the prune the only difference from the extract is `Only in <scratch>/new/LibKa0s/media/...`. The tracked icon set does not change; Open Iconic's `media/icons/CREDITS.txt`, new in the payload, ships beside the Open Iconic icons. Nothing removed upstream survived (no `Only in libs/LibKa0s`).
- `CLAUDE.md:36` rolled to v1.124.0; the `LibKa0s icons:` line under it is unchanged. The README credits are unchanged (the shipped sets are still Open Iconic and Phosphor).
- Kit revision 60 -> 68.

## Blockers fixed in the same commit (01_DELTA.md, 3g)
1. `tests/run.lua`: the kit suite entry `{ name = "test_toc_paths", dir = "tests/_kit/" }`. The TOC paths gate passes on this addon's TOCs.
2. `settings/OptionsSetup.lua`: the degraded Helpers stub carries `IconChooser`, `IconChooserLease`, `IconChooserStandDown`, `IconChooserStandUp` and `IconChooserIsStoodDown` (Options 39), so `tests/test_surface_parity.lua` holds.
3. `DEPENDENCIES.md`: the kit citations re-cited to kit 68's lines (`vendor_sync.lua:599` and `:908`, `run-automated-tests.sh:176`, `:180`, `:102`, `:174`, `:109`).
4. The four-line stub addition moved three citations into `settings/OptionsSetup.lua`; they are re-cited (`docs/ARCHITECTURE.md` to `:446`, `docs/midnight-quirks.md` to `:408` outside the vendored block, the `settings/GeneralSpells.lua` comment to `:459`).

## Gate
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 238 files.
- `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2607 passed, 0 failed, 1 skipped, 2608 total.
- `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2606 passed, 0 failed, 2 skipped, 2608 total.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
- The 1500-line cap holds (the kit's `test_layout_cap` passes).

## Span
Tags v1.109.0, v1.111.0, v1.112.0 and v1.113.0 were vendored without a bundle; they are recorded in `../2026-12-01-v1.109.0-v1.113.0/`.
