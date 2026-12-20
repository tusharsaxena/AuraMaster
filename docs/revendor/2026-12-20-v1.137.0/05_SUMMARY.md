# 05 Summary: LibKa0s v1.135.0 -> v1.137.0

Written 2026-12-20 by the PL-RV-AuraMaster re-vendor on `feat/2026-12-19-perf-loads-windows`. The run's plan decided everything (03_DECISIONS.md).

## The copy (the `PL-RV-AuraMaster: re-vendor LibKa0s v1.137.0` commit)
- Base v1.135.0 from the `CLAUDE.md` provenance line, cross-checked against `570b09c`. v1.136.0 was never vendored here; the range covers it. No span bundle (3h prints nothing), no base correction (Step 0 ok).
- Both payloads match `git -C ../LibKa0s archive v1.137.0` (commit `3a37d229`, a local tag not yet pushed): before the prune, `diff -r` is empty in content and in bytes for both payloads. After it, the library differs only by the undeclared icons and the voice packs.
- Minors: 23 files moved (01_DELTA.md 3c), seven of them new: `Stepper.lua` (new major `LibKa0s-Stepper-1.0`), `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `WidgetsSearchBox.lua`, `WidgetsLoading.lua`, `WidgetsVirtualList.lua`, `DebugLogTiming.lua`. Kit revision 76 -> 78. No file removed upstream.
- `CLAUDE.md:36` and `DEPENDENCIES.md:107` name v1.137.0. The icons line (`CLAUDE.md:37`) is unchanged; the prune removed 362 voice-pack files (no `LibKa0s sounds:` line) and no icon. README credits unchanged (the same Open Iconic and Phosphor icons ship). No dead stub mirror.

## Blockers, fixed in the copy commit
- The degraded stubs owe the new live members (`tests/test_surface_parity.lua`): `core/DebugLogSetup.lua` gains inert `CancelReport` (answers 0), `OpenTimer` (a timer whose `Mark` and `Done` do nothing), `TimingNote`, `Timings` (`{}`), `TimingSection`, `WatchLongFrames`; `settings/OptionsSetup.lua`'s no-op list gains `ViewSwitch` and `ForgetTabs`.
- `tests/run.lua` declares the kit's new `test_foreverdb_loads` suite (the inventory refuses it otherwise); its three cases join `docs/test-cases.md`, `docs/testing.md` and `docs/module-map.md`.
- `tests/test_disabled.lua`'s baseline settles the ForeverDB load scheduler's frame (made at file load, registered for `PLAYER_ENTERING_WORLD`) by firing the login event at it and counting it with the client's frames, as it already does for the Skin library's login retry frame.
- Two doc citations moved by the two-line stub list: `docs/ARCHITECTURE.md` (`settings/OptionsSetup.lua:467`) and `docs/midnight-quirks.md`'s addon-specific part (`settings/OptionsSetup.lua:432`).

## Delivered for free (class A)
- The icon browser's search box (clear mark, debounce, stepped warm), the shown-only skin repaint, the skin picker's first open on its list, the stepped settings font preload, and the hidden-page refresh contract (02_CANDIDATES.md).

## Adopted / declined
- B1-B7: adopt: PL-R-AuraMaster (steps 2-3 of this run).
- C1 (ForeverDB, Verdict, Feed surfaces): deferred, out of scope for this run. No GitHub issue filed.

## Gate (PL-RV-AuraMaster re-vendor)
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 244 files.
- `lua tests/run.lua`: 2682 passed, 0 failed, 1 skipped, 2683 total (also with `--jobs auto`).
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`: 2681 passed, 0 failed, 2 skipped, 2683 total (also with `--jobs auto`).
- `lua tests/perf.lua`: exit 0.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
- 1500-line cap: largest authored file `tests/test_presets_data.lua` at 1404 lines.

## Noted, not changed
- `docs/test-cases.md`'s Totals table sums to one fewer than the runner's total, before this re-vendor as after it (2679 against 2680 before; 2682 against 2683 now). Left for the next sync-docs pass.
