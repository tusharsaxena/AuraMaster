# 05 Summary: LibKa0s v1.124.1 -> v1.129.0

Written 2026-12-08 by RV-AuraMaster (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, milestone M6). Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive under the run's owner rulings.

## The copy (`8161703`, with AMS-8)
- Base v1.124.1, from the `CLAUDE.md` provenance line, cross-checked against the last payload commit `4713bde` and a payload-matches diff (01_DELTA.md, 3a). No base correction owed (Step 0), and no span bundle (3h: every vendored tag has a bundle).
- Both payloads copied whole from `git -C ../LibKa0s archive v1.129.0` (`1e8cca11`). Before the prune, `diff -r --strip-trailing-cr` and `diff -r` (bytes) against the extract printed nothing for `libs/LibKa0s` and `tests/_kit`. Nothing removed upstream survived.
- 40 files moved a minor and six arrived new (01_DELTA.md, 3c); kit revision 68 -> 72. Hand-typed file lists: none, every harness reads `LibKa0s.xml`. No suite pinned a moved minor or the kit revision.
- `lua <scratch>/tools/prune-icons.lua .` kept the 13 declared icons; `sounds none (no LibKa0s sounds: line)`, 362 voice files removed from the fresh copy. The `LibKa0s icons:` line under the provenance line is unchanged, and so are the README credits (Open Iconic, Phosphor). No provenance split, no README provenance line, no dead stub mirror (`__releaseChrome`: none).
- `CLAUDE.md:36` rolled to v1.129.0; `DEPENDENCIES.md`'s clone-and-verify line names v1.129.0.
- Settles AMS-8 (review F-007 of `docs/reviews/2026-12-08/`): the addon no longer carries older minors than its siblings LootHistory (v1.128.0) and TradeCraft (v1.127.0).

## Blockers
None in 3g's sense. The surface-parity cases went red on three additions and were settled in the copy commit: the degraded Skin facade answers `Escape` (host copy color, bare text otherwise, pinned byte for byte against the live facade by a new case), and the Options and Slash stubs listed `SkinNoticeArm` and `PerfHeldLine` as having no caller (the first became an inert stub member in `49bd44b`).

## Delivered for free (class A)
The secret-size readers' `issecretvalue` guard; the docked test strip taking the drag strip's applied width on a secret anchor (the v1.124.0 bundle's "one limit"); the library's own flush-note gaps on the Skin tab; lint-only moves in ten majors.

## Adopted
- `place.width` (ISS-LK131): `3e5db3c`. Smoke CONT-37.
- `O.SkinNoticeArm` (LIB-PCS-25): `49bd44b`. No player-visible change.
- `TextRow{gapBelow}` and `Section{gapAbove}` (ISS-LK127): `4bd07f6`. Smoke PANEL-29 (two owner-visible pixel moves: the orange warnings' gap 10 -> 8, the last Dispel colors bullet 4 -> 8).

## Declined
Nine rows in Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/plan-data/declines/AuraMaster.md` (Footer `pixelStopAt`, `Skin.Escape`, Slash `isPerfHeld`, DebugLog `unchangedSuffix`, function tooltips, WidgetsHeader rest tint, Export, Recipes, kit revisions 71 and 72). No GitHub issue, by owner ruling.

## Skipped or unreached
None.

## Gate (at `4bd07f6`)
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 240 files.
- `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2635 passed, 0 failed, 1 skipped, 2636 total.
- `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2634 passed, 0 failed, 2 skipped, 2636 total.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
- The 1500-line cap holds (`test_layout_cap`). `docs/test-cases.md` and the README badge were regenerated in each commit that moved the count (2624 -> 2635).

## Smoke owed
CONT-37 and PANEL-29, on Retail and WoW Forever; their `Result:` lines are blank for the owner.
