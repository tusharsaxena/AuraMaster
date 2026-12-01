# 03 Decisions

The rulings come from Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`
(*Owner rulings*, asked upfront on 2026-12-01, and the lead's detail rulings under them). The re-vendor
skill's interview and its issue filing are skipped: the owner ruled upfront and no issues are filed
(owner rulings of 2026-11-06 and 2026-12-01). `plan-data/declined.tsv` lists no AuraMaster row.

| # | Candidate | Decision | Ruling | Item |
|---|---|---|---|---|
| C1 | `placespec`, the DragHandle unlock anchor | **adopted** | Owner: *DragHandle place spec (#120): adopt in all six*, AuraMaster among them. Lead: `place = { extent, grow }`, no `onDrop`, no `snap`; the test strip `dock = "anchor"`; every host move path calls `handle:Place()`; keep all three strip marks (AF-STRIP-AT); re-pin the moved cases; check the stacking constants against a flipped strip | PS-AM |

## How C1 was adopted (PS-AM)

- **The extent** is a plain frame of ours under the anchor (`placeExtent`): the block's span (the
  placeholder block while it previews, else `Anchors.RowSpan` from the corner `StripPoints` lines up
  with), its near edge pushed out past a shown name label. So a capped strip covers exactly what it
  covered before, and the order still reads strip, label, block; the characterization suite
  `tests/test_anchors_place.lua` pins the drawn rectangles on both sides of the change.
- **The grow** is the effective vertical growth, `"UP"` or `"DOWN"` (an attached container's is its
  parent's, L-6).
- **No `onDrop`, no `snap`.** `Snap.Drop` still attaches to the nine container points and
  `Anchors.SavePosition` still writes the point; the library snaps only to an extent's four sides.
- **Every move path places.** `Anchors.UpdateHandle` (every visibility pass: apply, layout, profile
  change, reset position, rename), `Anchors.Refit` (a skin repaint) and `Anchors.PlaceStrips` (the
  drop, and a locked test-mode pass) call `handle:Place()`.
- **Retired:** the strip's `SetPoint`, `SetWidth` and `ApplyWidth` in `placeHandle`, `labelPush`,
  `stripClear`, `edgesSecret`, the hud dock and its re-dock cache, and `PlaceTestStrip` (now
  `PlaceStrips`).
- **Feature-detected** on `KW.MODULES.WidgetsDragPlace >= 1`: without it a container has no handle,
  as without the library (the addon's existing degrade).
- **Kept:** the label shortening (`stripLabel`), which keeps a capped strip at its span inside
  `max(extent, Measure())`; the HANDLE frame level; the anchor's clamp, now centered and on the side
  the library picked; `stripOverhang` for `sideRoom`; the three marks and `settings` (it already
  drives the gear and every right-click, so `openSettings` adds nothing).
- **Visible changes that come with the library's placement.** The test strip sits beyond the drag
  strip and takes its slot when locked, as wide as the drag strip, and takes the mouse only while
  unlocked; the strip and the test strip flip under the block off the screen's top (both are the
  place spec's own behavior, which the ruling adopted).
- **Visible changes the ruling does not name: lead's call, the owner's OK owed at smoke** (PS-AM
  review, finding 3). The library centers the strip on its extent, so a strip wider than its element
  (a one-icon container) is centered on it rather than running on from the start corner. Two effects
  follow, both re-pinned in the suites: a behind follower's strip now reaches half its overhang toward
  its parent (`tests/test_anchors_strip.lua`), and the anchor's clamp reaches half the overhang past
  each end (`tests/test_anchors_handle.lua`). The place spec has no alignment option, so keeping the
  old start-corner run would mean not adopting it. The owner's OK is asked by smoke CONT-33, whose
  centered strip is called out there; a refusal reopens C1.
- **Secret geometry: the widths are configuration** (PS-AM review, findings 1 and 2). The library
  sizes the strip with `ApplyWidth(extent:GetWidth())` and the test strip with `handle:GetWidth() or
  extent:GetWidth()`, and on a secret anchor every frame of ours reads secret, so an engine read gave
  the drag strip its label's natural width and the test strip none (shown, but zero wide). The
  extent's `GetWidth` answers the span `placeExtent` set from configuration (`extentWidth`), plain or
  secret, which the library re-reads on its own show and hide placements, so both strips span the
  block as they did before PS-AM (`docs/midnight-quirks.md`: compute layout from configuration, never
  read it back). Pinned in `tests/test_anchors_place.lua` under `__layOut` and in
  `tests/test_anchors_teststrip.lua`. A container on secret geometry now shows its test strip at the
  block's width, where AD-88-AM hid it. One limit: on a secret anchor the test strip takes the
  extent's span, so beside an unlocked strip that overhangs its block (a one-icon container, whose
  label does not fit the icon) it is the block's width, not the drag strip's. A place-spec `width`
  (a number or getter the library floors `ApplyWidth` at and sizes docked strips to) would remove the
  host override; it is a LibKa0s follow-up for the owner to file.
- **Stacking constants against a flip.** `Anchors.STRIP_ROW` (the strip's 18 and its 2 gap) is the
  library's lone-handle reach (`GAP + HEIGHT`), and the flipped clamp reaches exactly one `STRIP_ROW`
  past the block's far edge (pinned). `furnitureRoom` still reserves the chain's room on the before
  side, so a root flipped at the screen's top can sit its strip against an after follower's block;
  the flip happens only at the screen's edge, so this is left as is and smoke CONT-35 watches it.

## Not applicable (no bespoke code to retire)

| # | Surface | Why not |
|---|---|---|
| N1 | `Core.PixelSize` | No read of PixelSize; the 1-unit edges are deliberately UI units |
| N2 | Tooltip minor 2 (`PlaceOr`, `FollowGrowth`, `HideFor`, `ShowLines`) | No tooltip placer of its own; the engine and the library place every tooltip |
| N3 | TooltipBlock | Adds no rows to client tooltips |
| N4 | `O.IconChooser`, `IB.Lease`, `IB.Resolve`, `fileIdOnly` | No icon picker, no stored icon; only the parity-stub blocker (fixed in RV124-AM) |
| N5 | `shownWhen {all=}` | Every switched row depends on one setting |
| N6 | Header mark badge, crop, shown flag | The PresetPicker's marks carry only settings and close |
| N7 | PageBanner's fourth act | The Containers banner has one action |
| N8 | Feed, FeedPreview, FeedModel | No toasts |
| N9 | ForeverDB | No runtime item, NPC or quest lookups |
| N10 | Verdict | Gear decisions, not auras |
| N11 | Sim stand-up, `Sim:Cover` | No simulator |
| N12 | Media `dash`, kit `keybindThroughTab` mock | No use |
| N13 | DragHandle `openSettings`, the optional X | `settings` already drives the gear and every right-click; the X disables the container, a real action, so it stays |

Icon declaration: unchanged (PS-AM draws no new catalog icon; no prune re-run needed).
