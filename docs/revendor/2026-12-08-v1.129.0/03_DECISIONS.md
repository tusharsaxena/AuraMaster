# 03 Decisions

The rulings come from Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/00_PLAN.md` (*Owner rulings*, 2026-12-08: "Re-vendor adoptions: the lead decides. Adopt the clear-value candidates, each with a characterization test first and a green gate"; "Declines: no GitHub issue", recorded in the run's `DECLINES.md`) and `01_SPEC.md` §6 (the mandated adoptions). The skill's interview and its issue filing are skipped under those rulings. A clear win, for this run, retires host code or a deviation, regresses no behavior and is testable headlessly.

| # | Candidate | Decision | Ruling | Commit |
|---|---|---|---|---|
| C1 | `place.width` | **adopted** | Mandated (ISS-LK131) | `3e5db3c` |
| C2 | `O.SkinNoticeArm` | **adopted** | Mandated (LIB-PCS-25) | `49bd44b` |
| C3 | `TextRow{gapBelow}`, `Section{gapAbove}` | **adopted** | Mandated (ISS-LK127) | `4bd07f6` |
| C4 | `Footer{ pixelStopAt }` | declined | Lead: hardening that retires nothing; the run scoped `stopAt` to TradeCraft and PGFE | DECLINES row |
| C5 | `Skin.Escape` | declined | Lead: different shape, no gain | DECLINES row |
| C6 | Slash `isPerfHeld` | declined | Not applicable | DECLINES row |
| C7 | DebugLog `unchangedSuffix` | declined | Not applicable | DECLINES row |
| C8 | Function tooltips | declined | No site | DECLINES row |
| C9 | WidgetsHeader rest tint | declined | No ask | DECLINES row |
| C10 | Kit `afterSuite`, `__hooks` / `__fireHooks` | declined | No need | DECLINES row |
| - | `LibKa0s-Export-1.0` | declined | Whole-module, not applicable | DECLINES row |
| - | `LibKa0s-Recipes-1.0` | declined | Whole-module, not applicable | DECLINES row |

The declines are rows in Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/plan-data/declines/AuraMaster.md`, collated into the run's `DECLINES.md`; no GitHub issue was filed.

## How C1 was adopted

The place spec gains `width = function() return container.stripExtent and container.stripExtent.span end`, the span `placeExtent` sets from configuration. `extentWidth` and the `ext.GetWidth` override are gone, so the extent answers the engine's read like any frame; `ext.span` stays. `canPlaceStrip` gates on `WidgetsDragPlace >= 3`. This closes the "one limit" of `docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md` and the LibKa0s follow-up that bundle asked the owner to file (it became LibKa0s#131).

## How C2 was adopted

`NS.MaybeShowSkinNotice` makes one notice on its first ask, `O.SkinNoticeArm(NS.SkinPickerSpec, noticeStore, { isStoodDown = NS.IsStoodDown })`, and answers `notice.Ask()`. The library's default timer (`C_Timer.NewTimer`, five seconds) keeps the old cadence; `NS.CancelSkinOffers` calls `notice.Cancel()` and keeps `offerTimer` as the host's. The Options stub carries an inert `SkinNoticeArm`.

## How C3 was adopted

`gapBelow = true` at every listed site that still exists, found again by the kit's `flushNotes` over each page in the states that draw its notes (the Tier A and B lines of `inputs/issue-LK-127.md` had drifted by a few lines since the analysis). The follower note's hand-written `ROW_VSPACER` became the option. `SECTION_GAP` (10, three headings) became `Section{gapAbove = true}`, and `WARNINGS_GAP` (10) became `gapBelow` on the last orange warning: a 2 px move, owner sign-off asked by smoke PANEL-29. The last Dispel colors bullet takes the row gap (4 -> 8 px), also on PANEL-29. Left on purpose: the priority ranks' and the bullets' 4 px hairlines (documented intra-paragraph gaps) and the Text tab's `heading()` gap, which sits above its heading.
