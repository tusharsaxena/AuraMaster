Delta: LibKa0s v1.124.1 -> v1.129.0

Written 2026-12-08 by RV-AuraMaster (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, milestone M6), before the copy. Steps 0 to 7 of `/dev-copilot:wow-revendor-libka0s`, non-interactive: the run's owner rulings stand in for the interview (`00_PLAN.md`, *Owner rulings*: the lead decides the adoptions; a decline is a row in the run's `DECLINES.md`, never a GitHub issue). The re-vendor also settles AMS-8 (review F-007 of `docs/reviews/2026-12-08/`: this addon carried v1.124.1 while two siblings shipped newer minors that win in a shared session), which M5 deferred here.

## Step 0: pre-flight (this addon)
- Newest single-tag bundle `docs/revendor/2026-12-02-v1.124.1/`, line 1 `Delta: LibKa0s v1.124.0 -> v1.124.1`.
- The re-vendor commit `4713bde` (`RV1241-AM: Re-vendor LibKa0s v1.124.1`) names v1.124.1; its parent's provenance line names v1.124.0: ok, no correction owed.

## Step 2: the library
- `git -C ../LibKa0s tag --sort=-v:refname | head -1`: `v1.129.0`, commit `1e8cca11` (annotated tag object `a47890cf`); `git -C ../LibKa0s ls-remote --tags origin v1.129.0` lists it (pushed).
- Payload: `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools | tar -x -C <scratch>/new`. `<scratch>/new/tools/prune-icons.lua` is present.

## 3a. Claimed version
- `grep -n '[Bb]undles' CLAUDE.md`: `36:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `4713bde`, whose `CLAUDE.md` names v1.124.1. `git log --format='%h %s' 4713bde..HEAD -- CLAUDE.md` lists nothing. The two agree.
- `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit | tar -x -C <scratch>/claimed`, then `diff -rq <scratch>/claimed/LibKa0s libs/LibKa0s` printed only `Only in <scratch>/claimed/LibKa0s/media/...` lines (the undeclared icons and `media/sounds`), and `diff -rq <scratch>/claimed/testkit tests/_kit` printed nothing: payload-matches. Base: **v1.124.1**.
- `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0`: 69 commits across the five releases v1.125.0, v1.126.0, v1.127.0, v1.128.0 and v1.129.0, none of which this addon vendored.
- `git -C ../LibKa0s diff --stat v1.124.1 v1.129.0`: 317 files changed, 247085 insertions, 2118 deletions (most of it the new Recipes data table and the library's own docs and tests).

## 3b. Actual version
`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` agrees with v1.124.1 on every file (3a's payload-matches is the byte-level proof). No disagreement.

## 3c. Per-file minor delta
The loop over `git -C ../LibKa0s show v1.129.0:LibKa0s/LibKa0s.xml`, printed for the files whose constant moved (every other file is unchanged; nothing was removed):

| File | old | new |
|---|---|---|
| `Core.lua` | `MINOR` 20 | 21 |
| `CorePixel.lua` | `PIXEL_MINOR` 2 | 3 |
| `TooltipBlock.lua` | `MINOR` 1 | 2 |
| `Lifecycle.lua` | `MINOR` 3 | 4 |
| `Bus.lua` | `MINOR` 2 | 3 |
| `Schema.lua` | `MINOR` 3 | 4 |
| `ForeverDB.lua` | `MINOR` 4 | 6 |
| `Recipes.lua` | (new) | `MINOR` 2 |
| `RecipesForever.lua` | (new) | `DATA_MINOR` 1 |
| `GatherNodes.lua` | (new) | `GATHER_MINOR` 1 |
| `Verdict.lua` | `MINOR` 3 | 4 |
| `VerdictSettings.lua` | `SETTINGS_MINOR` 2 | 3 |
| `Toast.lua` | `MINOR` 4 | 5 |
| `Feed.lua` | `MINOR` 4 | 5 |
| `FeedModel.lua` | `MODEL_MINOR` 6 | 8 |
| `FeedRow.lua` | `ROW_MINOR` 5 | 8 |
| `FeedRowFit.lua` | `FIT_MINOR` 2 | 3 |
| `FeedPreview.lua` | `PREVIEW_MINOR` 2 | 3 |
| `CalloutSettings.lua` | `SETTINGS_MINOR` 6 | 7 |
| `Charts.lua` | `MINOR` 3 | 4 |
| `Skin.lua` | `MINOR` 18 | 19 |
| `SkinAce.lua` | `ACE_MINOR` 9 | 10 |
| `Widgets.lua` | `MINOR` 31 | 32 |
| `WidgetsDragHandle.lua` | `DRAG_MINOR` 18 | 19 |
| `WidgetsCopyWindow.lua` | `COPY_MINOR` 7 | 8 |
| `WidgetsHeader.lua` | `HEADER_MINOR` 3 | 4 |
| `WidgetsDragPlace.lua` | `PLACE_MINOR` 2 | 3 |
| `Export.lua` | (new) | `MINOR` 1 |
| `ExportWindow.lua` | (new) | `WINDOW_MINOR` 1 |
| `DebugLog.lua` | `MINOR` 23 | 24 |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR` 15 | 17 |
| `DebugLogGates.lua` | `GATES_MINOR` 1 | 2 |
| `Slash.lua` | `MINOR` 23 | 24 |
| `Launcher.lua` | `MINOR` 11 | 12 |
| `Options.lua` | `MINOR` 39 | 40 |
| `OptionsWidgets.lua` | `WIDGETS_MINOR` 46 | 47 |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR` 7 | 8 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR` 1 | 2 |
| `OptionsMedia.lua` | `MEDIA_MINOR` 4 | 5 |
| `OptionsIconChooser.lua` | `CHOOSER_MINOR` 1 | 2 |
| `IconBrowser.lua` | `BROWSER_MINOR` 3 | 4 |
| `IconBrowserLease.lua` | (new) | `LEASE_MINOR` 1 |
| `Perf.lua` | `MINOR` 16 | 17 |
| `Sim.lua` | `MINOR` 6 | 7 |
| `SimPanel.lua` | `SIM_PANEL_MINOR` 11 | 12 |
| `SimPanelRender.lua` | `RENDER_MINOR` 4 | 5 |

No cross-major skew: the addon is behind on exactly the files above, and the whole-folder copy brings every one level. Six files are new in the range: `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua` (v1.127.0), `IconBrowserLease.lua`, `Export.lua` and `ExportWindow.lua` (v1.129.0).

## 3d. Both diffs (before the copy)
- `diff -r --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s` and `diff -rq` (bytes) each list the same 42 changed files: content and bytes agree, so nothing differs in line endings alone. `Only in <scratch>/new/LibKa0s` for the six new files, the undeclared icons under `media/icons` and `media/sounds` (no `LibKa0s sounds:` line, so none ships). No `Only in libs/LibKa0s` line.
- `diff -rq <scratch>/new/testkit tests/_kit`: six files differ; `flush_notes.lua` and `mock_recipes.lua` are new. No `Only in tests/_kit` line.

## 3e. Consumption map
`grep -rnoE 'LibKa0s-[A-Za-z]+-1\.0' . --include='*.lua' --exclude-dir=libs --exclude-dir=tests`, majors by mention count: Bus 2, Compat 6, Core 4, DebugLog 2, Env 2, Launcher 5, Lifecycle 4, Media 3, Options 5, Perf 2, Pool 2, Schema 2, Skin 15, Slash 2, Widgets 10. The host reaches Callout, Feed, Verdict, Sim, IconBrowser and Tooltip through those facades or not at all; it names none of them directly.

Correction to the two previous bundles' 3e counts: `docs/revendor/2026-12-02-v1.124.1/01_DELTA.md` reported "Widgets (27 sites), Feed (5) and Callout (3)" from `grep ... . | grep -v '/libs/'`. Run from the repo root, `grep -r ... .` prints paths as `./libs/...` only with some greps; here it printed `libs/...` and the `/libs/` filter missed them, so those counts included the vendored library's own lookups. `--exclude-dir=libs` is the reliable form, and it is the one used above.

Moved majors this addon consumes: Core, Lifecycle, Bus, Schema, Skin, Widgets, DebugLog, Slash, Launcher, Options and Perf.

## 3f. Kit revision
`grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua`: 72 and 68. The pairing rule (LibKa0s v1.9.0+ with kit revision 11+) holds, and the two payloads move together in one commit. No suite in this addon pins `KIT_VERSION` (`grep -rn KIT_VERSION tests --include='*.lua' | grep -v _kit/`: nothing).

## 3g. Contract delta
Read for the eleven moved majors above, from the newest document of each at v1.129.0 (`git -C ../LibKa0s ls-tree --name-only v1.129.0 docs/api/<Major>/`, then each header's *What changed* sections back to the version this addon carried):

- **Lifecycle 4, Bus 3, Schema 4, Perf 17, Launcher 12, Charts 4**: "Lint only; the contract does not move" (`LKA-7`: the library's top-level `.luacheckrc` ignore removed, receivers written `_`).
- **Core 21.3** (`docs/api/Core/version-21.3-docs.md`): `Core.PixelStop(root)` and `Core.RefreshPixels()` (ISS-LK132), opt-in; the size readers ask `issecretvalue` first (`LKA-25`), no member change. "What a consumer owes at its re-vendor: nothing unless it hosts pixel-true widgets under a frame it does not own."
- **Widgets 32.4.7.19.3.8.8.8.4.2.3**: `place.width` (ISS-LK131) and `Footer` `opts.pixelStopAt` (ISS-LK132), both opt-in. The document names this addon as the `place.width` adopter.
- **Skin 19...10**: `Skin.Escape(token, text, owner)` (`LIB-TC-35`), opt-in.
- **DebugLog 24.17.2.5**: the `unchangedSuffix` descriptor field (`LIB-CM-17`), opt-in; the identity header names Export. No member change.
- **Slash 24.2**: the descriptor field `isPerfHeld`, the constant `PERF_HELD_LINE`, the locale key `STRINGS.PERF_HELD` and a new **instance** member `Sl:PerfHeldLine()` (`LIB-ABT-6`, `LIB-PCS-10`). A by-name Slash stub held by `Kit.assertSurfaceParity` must add the member or list it in `ignore`: this addon's `tests/test_surface_parity.lua:105` checks `NS2.Slash.__cli`, so it is read at the gate after the copy.
- **Options 40...5.2**: `O.TextRow(..., { gapBelow })` and `O.Section(..., { gapAbove })` (ISS-LK127), function tooltips (ISS-LK133), `lib.CreateMediaPicker` (`LIB-LKST-17`), `O.SkinNoticeArm` (`LIB-PCS-25`) and the icon browser's `fileIdOnly` row (`LIB-ORB-17`). New lib-level members; `tests/test_surface_parity.lua:46` checks this addon's Options stub (`NS2.Helpers`) against them at the gate after the copy.

No sentence under an existing surface this addon uses changed, and no MUST appeared that its current code is written before. `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit`: nothing. The one non-opt-in behavior change in the range under a consumed major, the ForeverDB `Available()` answering `false, "combat"` in combat (`LKA-21`), does not reach this addon: it names no ForeverDB lookup. **Blockers: none.** (A surface-parity case going red on a new member is the stub mirroring an addition, fixed in the copy commit, not a contract change.)

## 3h. Unrecorded vendored tags
The audit's listing (vendored tags since the store's horizon `2026-09-12`, against the recorded ones) prints nothing: every tag vendored has a bundle, the newest `2026-12-02-v1.124.1`. Nothing to write.

## 3i. The icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md`: `37:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, settings, volume-high.`, the next non-blank line after the provenance line. Decided by the run: it stays as it is, since none of the mandated adoptions (place width, `SkinNoticeArm`, the #127 gaps) draws a new icon. The shipped sets (Open Iconic, Phosphor) do not change, so the README credits stay. The owner's in-client smoke is the backstop for a name the host forgot to declare (hand lists have drifted before: KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`).

## 3j. Tests assuming the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:483-484` opens `info.tga`, a declared icon; `tests/test_vendor_sync.lua:10` is a comment. No blocker.

## Hand-typed file lists
None: `tests/run.lua:21`, `tests/perf.lua:47`, `tests/test_optionssetup.lua:395`, `tests/test_slash.lua:464` and `tests/test_loadorder.lua:230` all read `Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml")`, so the six new files load in the tag's own order with no list to extend.
