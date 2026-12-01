# 04 Execution plan

Milestone M2 of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/` holds one item for
this addon, on `feat/2026-12-01-revendor-libka0s-v1-124`, after RV124-AM.

| Item | What | Depends on | Effort | Smoke |
|---|---|---|---|---|
| PS-AM | The DragHandle unlock anchor: `spec.place = { extent, grow }` (no `onDrop`, no `snap`), the test strip docked `dock = "anchor"`, `handle:Place()` on every move path, the host's strip `SetPoint`, width and hud-dock code retired (C1) | RV124-AM | L | CONT-33 to CONT-36 (SM-PS-AM-1 to -4) |

Steps, in order:

1. Characterization first: `tests/test_anchors_place.lua` resolves the strip to a rectangle against
   the anchor (capped strip on its span, past a label, growing down, up and left) and passes on the
   pre-change code.
2. New-behavior cases in the same suite: the place spec handed over, a natural-width strip centered,
   the test strip's slot locked and unlocked, the flip and its clamp, the drop placing again.
3. Implement in `modules/Anchors.lua` (`placeExtent`, `placeHandle`, `clampToHandle`, `UpdateHandle`,
   `UpdateTestStrip`, `PlaceStrips`), `modules/Anchors_Snap.lua` (`Snap.Drop`) and
   `modules/Preview.lua` (the extent's plain `width`).
4. Re-pin the cases that moved, each justified in the commit body.
5. Gate: luacheck 0/0, both kit profiles green, `pytest tools/spell-research`, the 1500-line cap;
   regenerate `docs/test-cases.md` and the README badge; smoke checks into `docs/smoke-tests.md`.
6. Commit `PS-AM: ...`.
