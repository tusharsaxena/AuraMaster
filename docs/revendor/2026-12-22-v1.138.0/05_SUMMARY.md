# 05 Summary: LibKa0s v1.137.0 -> v1.138.0

Written 2026-12-22 by the IR-RV-AuraMaster re-vendor on `feat/2026-12-21-is-redesign-lk140`. The run's plan decided everything (03_DECISIONS.md).

## The copy (the `IR-RV-AuraMaster: re-vendor LibKa0s v1.138.0` commit)
- Base v1.137.0 from the `CLAUDE.md` provenance line, cross-checked against the last payload commit. No span bundle (3h prints only v1.30.0, recorded by the undated 2026-09-12 bundle), no base correction (Step 0 ok).
- Both payloads match `git -C ../LibKa0s archive v1.138.0` (a local tag not yet pushed): before the prune, `diff -r` is empty in content and in bytes for both payloads.
- Minors: 34 files moved (01_DELTA.md 3c), six of them new (`CoreIcon.lua`, `TooltipBlockRoles.lua`, `WaypointArrowProvider.lua`, `SkinPaintTitle.lua`, `WidgetsReorderPool.lua`, `WidgetsVirtualBand.lua`). Kit revision 78 -> 81. No file removed upstream.
- `CLAUDE.md:36` and `DEPENDENCIES.md:115` name v1.138.0. The icons line is unchanged (prune: 15 declared, 18 files kept, no icon removed). New line `LibKa0s forever: no.` at `CLAUDE.md:38`: the prune removed `LibKa0sForever.xml` and its six files (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`); the TOC does not list `LibKa0sForever.xml`. The prune removed the 362 voice-pack files (no sounds line). README credits unchanged (the same Open Iconic and Phosphor icons ship). No dead stub mirror.

## Blockers, fixed in the copy commit
- `settings/OptionsSetup.lua`: the degraded Options stub's no-op list gains `KeepProbe` (parity with OptionsTabbed minor 5).
- `tests/perf_budgets.lua`: `railLayout` bytes ceiling 134,700 -> 137,500 (measured 134,737 on both profiles).
- Doc citations: `DEPENDENCIES.md:63` (`tests/_kit/vendor_sync.lua:807` and `:1154`), `docs/ARCHITECTURE.md:157` (`settings/OptionsSetup.lua:469`).

## Delivered for free (class A)
- #140 header title bound, #160 kept tab bodies and the first visit above the fold, #154 stepped diagnostics (where opted in), the S.Font role (02_CANDIDATES.md).

## Adopted / deferred
- B1 icon crop + zoom floor, B2 #160 deviations, B3 #161 reorder pool: adopt: this run (IR-R-AuraMaster).
- B4 TooltipBlock roles, B5 stepped export, C1 (waypoint provider, VirtualBand, ForeverDB/Recipes surfaces): deferred, out of scope. No GitHub issue filed.

## Gate
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 252 files.
- `lua tests/run.lua` (bounded): 2723 passed, 0 failed, 1 skipped, 2724 total (also with `--jobs auto`).
- `KA0S_KIT_CLIENT=forever lua tests/run.lua` (bounded): 2722 passed, 0 failed, 2 skipped, 2724 total (also with `--jobs auto`).
- `lua tests/perf.lua`: exit 0 on both profiles after the re-pin. One Forever run of three went 32.571 ms against 32 on `pickAdvancedBarsWrite` (wall clock, with other workers loading the machine); the two reruns were clean.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
- 1500-line cap: the layout cap suite passes.

## Noted, not changed
- `tests/test_disabled.lua:196-207` settles the ForeverDB load frame only when the major is present; with `forever: no` it never is, so the block is now inert. Its comment still describes v1.137.0. Left for IR-R-AuraMaster's docs step.
