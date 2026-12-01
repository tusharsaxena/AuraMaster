# 02 Candidates

Discovery for this addon is in Ka0sAddonsCommonTasks
`docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json` (entry `"addon": "AuraMaster"`): one scan
and one skeptic, read-only, against v1.124.0. It found **one** candidate. Line numbers below are the ones
PS-AM re-verified after M1's copy, before the change.

## C1 `placespec`: the DragHandle unlock anchor

- **Surface.** `spec.place = { extent, grow, side, onDrop, snap }` on `KW.DragHandle` and
  `DockTestStrip(strip, { dock = "anchor", handle })` (LibKa0s#120; WidgetsDragHandle 18, Widgets 31,
  WidgetsDragPlace 1). The library places and sizes the strip: centered on the edge of its extent that
  the display grows away from, `DRAG_HANDLE.GAP` out, as wide as `max(extent width, Measure())`,
  flipped with its docked test strip when the stack would leave the screen (LibKa0s
  `docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.1-docs.md` :25-27, :37-39, :43, :45 and *The unlock
  anchor*).
- **Evidence (bespoke code it replaces).**
  - `modules/Anchors.lua:708-735`: the only `KW.DragHandle` call (settings, onClose, canDrag,
    `onDragStop = Snap.Drop`, onRefit), no place spec.
  - `modules/Anchors.lua:990-1011` `placeHandle`: the strip's `SetPoint` from `StripPoints`, pushed out
    by `labelPush`, then its width by `SetWidth(RowSpan)` when capped or `ApplyWidth(RowSpan)` when not,
    recording `stripOverhang` for `sideRoom`.
  - `modules/Anchors.lua:1028-1040` `clampToHandle`: the clamp reaching toward H1 (H0 for a behind
    follower) by the overhang.
  - `modules/Anchors.lua:1125-1129` `stripClear`, `:1175-1179` `edgesSecret`, `:1184-1209`
    `UpdateTestStrip` (`dock = "hud"`, `target = previewExtent`, `clear = stripClear`), `:1212`
    `PlaceTestStrip` (called from `modules/Anchors_Snap.lua:1162`).
- **Discovery's recommendation.** `owner` (visible change, effort L, risk high: secret rects on
  engine-attached containers, chain spacing, the clamp, the Snap.Drop flow, the `test_anchors_*`
  pins).
- **Not applicable (discovery's notApplicable, re-checked).** `Core.PixelSize`; Tooltip minor 2
  (`PlaceOr`, `FollowGrowth`, `HideFor`, `ShowLines`); TooltipBlock; `O.IconChooser`, `IB.Lease`,
  `IB.Resolve`, `fileIdOnly`; `shownWhen {all=}`; the header mark badge, crop and shown flag; the
  PageBanner's fourth act; Feed and FeedPreview; ForeverDB; Verdict; Sim stand-up and `Sim:Cover`; the
  media `dash` icon; the kit `keybindThroughTab` mock; DragHandle `openSettings` and the optional X on
  their own. None has bespoke code here to retire (03_DECISIONS.md, N1 to N13).
