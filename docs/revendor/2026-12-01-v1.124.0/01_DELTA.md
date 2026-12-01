Delta: LibKa0s v1.113.0 -> v1.124.0

Recorded before the copy. The payload was taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools | tar -x -C <scratch>/new` (tag commit d77d4858, the newest tag by `git -C ../LibKa0s tag --sort=-v:refname | head -1`). This is a new re-vendor, item RV124-AM of the cross-repo run Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`. The run decided candidates and adoptions upfront (its milestone M2), so this bundle covers Steps 0 to 4 only; M2 adds `02_CANDIDATES.md` to `04_EXECUTION_PLAN.md`.

## Step 0 pre-flight (this addon)
- The newest single-tag bundle, `docs/revendor/2026-11-20-v1.108.0/`, states `Delta: LibKa0s v1.107.0 -> v1.108.0`. The line was rolled to v1.108.0 by 78fd943 (SD-RV-AM), whose parent named v1.107.0. The base is ok and needs no correction.
- Tags vendored after that bundle went unrecorded (v1.109.0, v1.111.0, v1.112.0, v1.113.0): see 3h and the span bundle `../2026-12-01-v1.109.0-v1.113.0/`.

## 3a Base
- `grep -n 'Bundles' CLAUDE.md` gave `36:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.113.0 (MIT).`
- The last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is 6033a05 (GLYPH-01, an icon-declaration change), and its `CLAUDE.md` names v1.113.0. The two agree.
- `git -C ../LibKa0s archive v1.113.0 LibKa0s testkit | tar -x -C <scratch>/claimed`, then `diff -rq <scratch>/claimed/LibKa0s libs/LibKa0s` printed only `Only in <scratch>/claimed/LibKa0s/media/...` lines (the undeclared icons and `media/sounds/callout`, which this addon does not declare), and `diff -rq <scratch>/claimed/testkit tests/_kit` printed nothing: payload-matches.
- Range: `git -C ../LibKa0s log --oneline v1.113.0..v1.124.0` lists 93 commits, 8f6b8be7 (the v1.112.0/v1.113.0 feedback-batch merge) to d77d4858 (the v1.124.0 merge).

## 3b/3c Per-file minors (old = this addon, new = v1.124.0)
Command: the spec's loop over the file list in `git -C ../LibKa0s show v1.124.0:LibKa0s/LibKa0s.xml`. The 3b grep over `libs/LibKa0s/*.lua` agrees with the claimed tag: every old minor is v1.113.0's. Rows where old and new differ:
```
CorePixel.lua              PIXEL_MINOR 1      -> 2
Tooltip.lua                MINOR 1            -> 2
TooltipBlock.lua           (new)              MINOR 1   LibKa0s-TooltipBlock-1.0
ForeverDB.lua              (new)              MINOR 4   LibKa0s-ForeverDB-1.0
Verdict.lua                (new)              MINOR 3   LibKa0s-Verdict-1.0
VerdictConstants.lua       (new)              CONSTANTS_MINOR 1
VerdictClassData.lua       (new)              CLASSDATA_MINOR 1
VerdictTierTokens.lua      (new)              TIERTOKENS_MINOR 1
VerdictEvaluate.lua        (new)              EVALUATE_MINOR 1
VerdictReads.lua           (new)              READS_MINOR 1
VerdictCollect.lua         (new)              COLLECT_MINOR 1
VerdictFacts.lua           (new)              FACTS_MINOR 1
VerdictScore.lua           (new)              SCORE_MINOR 1
VerdictGear.lua            (new)              GEAR_MINOR 2
VerdictSettings.lua        (new)              SETTINGS_MINOR 2
Feed.lua                   (new)              MINOR 3   LibKa0s-Feed-1.0
FeedModel.lua              (new)              MODEL_MINOR 5
FeedRow.lua                (new)              ROW_MINOR 4
FeedRowFit.lua             (new)              FIT_MINOR 1
FeedInput.lua              (new)              INPUT_MINOR 2
FeedPreview.lua            (new)              PREVIEW_MINOR 1
Media.lua                  MINOR 13           -> 14
Widgets.lua                MINOR 30           -> 31
WidgetsDragHandle.lua      DRAG_MINOR 17      -> 18
WidgetsHeader.lua          HEADER_MINOR 2     -> 3
WidgetsDragPlace.lua       (new)              PLACE_MINOR 1
DebugLogDiagnostics.lua    DIAG_MINOR 11      -> 15
Options.lua                MINOR 38           -> 39
OptionsTabs.lua            TABS_MINOR 17      -> 18
OptionsSwitch.lua          SWITCH_MINOR 1     -> 2
OptionsIconChooser.lua     (new)              CHOOSER_MINOR 1
IconBrowser.lua            BROWSER_MINOR 2    -> 3
Sim.lua                    MINOR 5            -> 6
```
No file is behind: no cross-major skew. Every other file is at the same minor on both sides.

## 3d Diffs (before the copy)
- `diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s`: `differ` on exactly the 15 moved files above plus `LibKa0s.xml`; `Only in <scratch>/new/LibKa0s` for the 21 new files; `Only in <scratch>/new/LibKa0s/media/icons` for the undeclared icons (the new `dash` among them) and `Only in <scratch>/new/LibKa0s/media/sounds: callout`. No `Only in libs/LibKa0s` line: nothing removed upstream survives here.
- `diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit`: `differ` on `README.md`, `bindings_xml.lua`, `client_globals_forever.lua`, `framework.lua`, `inventory.lua`, `run-automated-tests.sh`, `vendor_sync.lua`; `Only in <scratch>/new/testkit` for `mock_foreverdb.lua`, `test_toc_paths.lua` and `toc_paths.lua`.
- The content diff is the delta and nothing else. Byte diffs are re-run after the copy (05_SUMMARY.md).

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`, counted per major: Bus 2, Callout 3, Charts 1, Compat 15, Core 52, DebugLog 4, Env 1, IconBrowser 2, Item 2, Launcher 1, Lifecycle 2, Media 16, Options 23, Perf 5, Pool 7, Schema 1, Sim 3, Skin 39, Slash 3, Tooltip 13, WaypointArrow 1, Widgets 25. The new majors ForeverDB, Verdict, Feed and TooltipBlock have no lookup here (Role, Glow and Toast none either, as before).

## 3f Kit revision
`grep -n 'Kit.VERSION *=' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua`: 68 at the tag, 60 here. Both payloads move together in one commit (the pairing rule, satisfied by construction since kit 11).

## 3g Contract delta (moved majors this addon looks up: Core, Tooltip, Media, Widgets, DebugLog, Options, IconBrowser, Sim)
- The library's CHANGELOG at v1.124.0, v1.123.0 *Re-vendor notes (REL-01)*, states every change in the range is additive and no `NEEDS_*` floor rises. `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds no host-supplied member: no call site of a host member moved.
- The Widgets 31 `dock = "hud"` contract is unchanged (`docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.1-docs.md`), so `Anchors.UpdateTestStrip` needs no edit. The `place` spec and `dock = "anchor"` are opt-in (M2 item PS-AM).
- AuraMaster pins no moved minor exactly, and it is not a Feed host (FeedModel 4's nudge change does not reach it).

### Blockers (fixed in the re-vendor commit)
1. **Kit 68 suite inventory.** Kit revision 68 ships `tests/_kit/test_toc_paths.lua`; the kit's inventory aborts until `tests/run.lua` declares it. Fix: add `{ name = "test_toc_paths", dir = "tests/_kit/" }` after `test_client_globals` (`tests/run.lua:240`).
2. **Options 39 instance members.** `OptionsIconChooser.lua` (minor 1, new at v1.123.0; `docs/api/Options/version-39.5.46.3.7.2.9.17.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.1-docs.md`) attaches `O.IconChooserLease`, `O.IconChooserStandDown`, `O.IconChooserStandUp`, `O.IconChooserIsStoodDown` and `O.IconChooser` to every Options instance. `tests/test_surface_parity.lua:46` holds the degraded Helpers stub (`settings/OptionsSetup.lua:319-335`, the no-op name list) to the live instance's function members, so it would fail. Fix: add the five names to the no-op list.
3. **DEPENDENCIES.md git row citations into the kit.** At kit 68, `tests/_kit/vendor_sync.lua:894` is a comment line, and `tests/test_docs.lua` refuses a citation that lands on one; `:598` and `tests/_kit/run-automated-tests.sh:172` drift too. Fix: re-cite the moved lines (`DEPENDENCIES.md:55`), measured after the copy.
4. **TOC comment paths (kit 68 `test_toc_paths`).** Checked by the gate itself after the copy; AuraMaster's TOCs were not named by the library's sweep.
- No library file list or majors table in `tests/` (the suites load the library through `LibKa0s.xml`), so the three new payload files need no list edit. No exact-minor pin re-pins.

## 3h Unrecorded vendored tags
The spec's listing (the audit's walk over `libs/LibKa0s` and `tests/_kit` since the horizon 2026-09-12, plus the `CLAUDE.md` commits that roll the line, minus the tags the store records) printed:
```
v1.109.0
v1.111.0
v1.112.0
v1.113.0
```
Written as one span bundle, `../2026-12-01-v1.109.0-v1.113.0/`.

## 3i Icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md` gave `37:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, settings, volume-high.`, the next non-blank line after the provenance line. Decided by the run (discovery): it stays as it is. No new runtime icon is drawn by the re-vendor, and Media 14's new `dash` is pruned. No `LibKa0s sounds:` line: none is shipped (no line means none). The sets that ship do not change (Open Iconic and Phosphor), so the README credits stay as they are. As always, the owner's in-client smoke is the backstop for a name the host forgot to declare (hand lists have drifted before: KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`).

## 3j Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:483-484` opens `info.tga`, which is declared, so it holds after the prune; `tests/test_vendor_sync.lua:10` is a comment. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: nothing.
