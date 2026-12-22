# 05 Summary: LibKa0s v1.138.0 -> v1.139.0

Written 2026-12-22 by the FU-RV-AuraMaster re-vendor on `feat/2026-12-22-ir-followups`. The run's spec decided everything (03_DECISIONS.md).

## The copy (the `FU-RV-AuraMaster: re-vendor LibKa0s v1.139.0` commit)
- Base v1.138.0 from the `CLAUDE.md` provenance line, cross-checked against the last payload commit `4b74ceb`. No span bundle (3h prints only v1.30.0, recorded by the undated 2026-09-12 bundle), no base correction (Step 0 ok).
- Both payloads match `git -C ../LibKa0s archive v1.139.0` (a local tag not yet pushed, `d4f23162`): every shared file is byte-identical; the library differs only by the pruned paths below. (The pre-prune diff run was malformed by a shell quoting slip and the prune ran before it; the post-prune `diff -r` shows no `differ` line and no `Only in libs/LibKa0s` line, which covers the same ground, and `tests/test_vendor_sync.lua` passes.)
- Minors: 8 files moved (01_DELTA.md 3c), one new (`ExportChat.lua`). Kit revision 81, unchanged. No file removed upstream.
- `CLAUDE.md:36` and `DEPENDENCIES.md:115` name v1.139.0. Icons line unchanged (17 icon files kept). `LibKa0s forever: no.` kept: the prune removed `LibKa0sForever.xml` and its six files, and the voice packs (no sounds line). README credits unchanged (the same Open Iconic and Phosphor icons ship). No dead stub mirror.

## Blockers, fixed in the copy commit
- `settings/OptionsSetup.lua`: the degraded Options stub's no-op list gains `KeepOwn` and `KeepDefer` (parity with OptionsTabbed minor 6).
- Doc citations moved by those two lines: `docs/ARCHITECTURE.md:157` (`settings/OptionsSetup.lua:471`) and `docs/midnight-quirks.md:1124` (`settings/OptionsSetup.lua:434`, the addon's own section, outside the vendored block).

## Delivered for free (class A)
- The VirtualBand re-entrant redraw fix (FU-LK-VB) and the FU-LK-REV review fixes.

## Adopted / declined
- Nothing adopted; four candidates recorded as "deferred, out of scope" (03_DECISIONS.md). No issues filed.

## Gate
- `ka0s-bounded lua tests/run.lua`: 2733 passed, 0 failed, 1 skipped (2734); `KA0S_KIT_CLIENT=forever`: 2732 passed, 0 failed, 2 skipped; the same with `--jobs auto` on both profiles.
- `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 252 files.
- `tests/perf.lua`: exit 0 (76 checks, 0 over) on the default profile; `KA0S_KIT_CLIENT=forever`: exit 0.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
