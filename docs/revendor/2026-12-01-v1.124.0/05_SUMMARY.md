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

## M2: PS-AM, the DragHandle unlock anchor (LibKa0s#120)

Written 2026-12-01 by PS-AM. `02_CANDIDATES.md` lists discovery's one candidate, `03_DECISIONS.md`
records the owner's ruling (adopt) and how it was adopted, and `04_EXECUTION_PLAN.md` the item.

- **Adopted.** `Anchors.BuildHandle` passes `place = { extent, grow }` with no `onDrop` and no `snap`;
  the library centers and sizes the strip on the strip extent `placeExtent` makes (the block's span,
  past a shown label) and flips it with its test strip off the screen's edge. The test strip docks
  `dock = "anchor"` on the drag strip. `UpdateHandle`, `Refit` and `PlaceStrips` (the drop, a locked
  test-mode pass) call `handle:Place()`. Feature-detected on `WidgetsDragPlace >= 1`.
- **Retired.** The strip's `SetPoint`, `SetWidth` and `ApplyWidth`, `labelPush`, `stripClear`,
  `edgesSecret`, the hud dock and its re-dock cache, `PlaceTestStrip`.
- **Tests.** New suite `tests/test_anchors_place.lua` (4 characterization cases, green before the
  change, and 5 new-behavior cases). Re-pinned with the reason in the commit body: the strip's points
  (the library's centered point on the extent, the corner on the extent) in `test_anchors`,
  `test_anchors_handle`, `test_anchors_seam`, `test_anchors_label` and `test_anchors_column`; the clamp
  centered (`test_anchors_handle`, `test_anchors_strip`); the test strip's dock, slot and secret
  geometry (`test_anchors_teststrip`); the label-measure pins counting past the library's own fit
  (`test_anchors_width`); the overhang read from `Measure()` (`test_anchors_column`) and centered in
  `tests/presets_spans.lua`.
- **Gate.** `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 239 files. `ka0s-bounded lua
  tests/run.lua`: 2616 passed, 0 failed, 1 skipped, 2617 total. `KA0S_KIT_CLIENT=forever`: 2615 passed,
  0 failed, 2 skipped, 2617 total. `pytest -q tools/spell-research`: 458 passed. The 1500-line cap
  holds (`modules/Anchors.lua` 1312 lines). No perf scenario moved (`tests/perf.lua` counts engine
  calls only). `docs/test-cases.md` regenerated and the README badge set to 2616.
- **Smoke owed.** CONT-33 to CONT-36 in `docs/smoke-tests.md` (SM-PS-AM-1 to -4).
- **Icons.** No new catalog icon; the `LibKa0s icons:` line is unchanged.
