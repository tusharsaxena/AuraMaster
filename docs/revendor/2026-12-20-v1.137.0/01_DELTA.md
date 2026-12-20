Delta: LibKa0s v1.135.0 -> v1.137.0

Written 2026-12-20 by the AuraMaster re-vendor on `feat/2026-12-19-perf-loads-windows` (item PL-RV-AuraMaster of Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, `M4_REVENDOR_STEP.md`), before the copy. Steps of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2), run non-interactively: the run's plan decides the adoptions (03_DECISIONS.md). This run makes no GitHub writes.

## Step 0: pre-flight
This addon's row: newest single-tag bundle `2026-12-16-v1.135.0`, base v1.134.0; the provenance line before `570b09c` (*R8B-RV1: re-vendor LibKa0s v1.135.0, standard v2.134.0*) named v1.134.0. ok, so no base correction is owed.

## Step 2: the library
- `git -C ../LibKa0s tag --sort=-v:refname | head -1`: v1.137.0.
- `git -C ../LibKa0s rev-parse v1.137.0 v1.137.0^{commit}`: tag object `19be9735`, commit `3a37d229` (*PL-LK-R2: v1.137.0's release record re-run*). The tag is local (`git ls-remote --tags origin v1.137.0` prints nothing), cut on the run branch and pushed only at the run's finalize. If it moves before it is pushed, the refresh is a `06_REFRESH_<n>.md` in this folder.
- Payload: `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit tools | tar -x -C <scratch>/new`. `<scratch>/new/tools/prune-icons.lua` is present.

## 3a. Claimed version
- `CLAUDE.md:36`: `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0 (MIT).`
- `git log -1 -- libs/LibKa0s tests/_kit` is `570b09c` (*R8B-RV1*), whose `CLAUDE.md` names v1.135.0. The two agree.
- Cross-check: `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit | tar -x -C <scratch>/claimed`; `diff -rq --strip-trailing-cr <scratch>/claimed/testkit tests/_kit` prints nothing, and the library diff prints only `Only in <scratch>/claimed/LibKa0s/media/...` lines (the undeclared icons and `media/sounds: callout`, the voice packs; no `LibKa0s sounds:` line means none). Base: **v1.135.0**.
- `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0`: 41 commits, v1.136.0 (`NS-*`, the creature lookups) and v1.137.0 (`PL-LK-*`, this run's library round). v1.136.0 was never vendored here; the range covers it.
- `git -C ../LibKa0s diff --stat v1.135.0 v1.137.0 -- LibKa0s testkit`: 33 files changed, 5520 insertions, 417 deletions.

## 3b. Actual version
The vendored minors agree with v1.135.0 on every file (3c's `old` column against the v1.135.0 extract).

## 3c. Per-file minor delta
Loop over `git -C ../LibKa0s show v1.137.0:LibKa0s/LibKa0s.xml`, each file's `[A-Z_]*MINOR` constant, old (this addon) against new (the tag). Only the files that moved:

| File | Constant | Old | New |
|---|---|---|---|
| `Stepper.lua` | `MINOR` (new major `LibKa0s-Stepper-1.0`) | (new) | 1 |
| `ForeverDB.lua` | `MINOR` | 6 | 8 |
| `ForeverDBCreatures.lua` | `CREATURES_MINOR` | (new) | 2 |
| `ForeverDBLoad.lua` | `LOAD_MINOR` | (new) | 1 |
| `VerdictScore.lua` | `SCORE_MINOR` | 1 | 3 |
| `VerdictGear.lua` | `GEAR_MINOR` | 2 | 4 |
| `FeedPreview.lua` | `PREVIEW_MINOR` | 3 | 4 |
| `Skin.lua` | `MINOR` | 19 | 20 |
| `Widgets.lua` | `MINOR` | 33 | 34 |
| `WidgetsSearchBox.lua` | `SEARCH_MINOR` | (new) | 1 |
| `WidgetsLoading.lua` | `LOADING_MINOR` | (new) | 1 |
| `WidgetsVirtualList.lua` | `VLIST_MINOR` | (new) | 1 |
| `DebugLog.lua` | `MINOR` | 25 | 26 |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR` | 17 | 18 |
| `DebugLogTiming.lua` | `TIMING_MINOR` | (new) | 1 |
| `Options.lua` | `MINOR` | 41 | 42 |
| `OptionsTabbed.lua` | `TABBED_MINOR` | 3 | 4 |
| `OptionsScroll.lua` | `SCROLL_MINOR` | 13 | 14 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR` | 14 | 15 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR` | 3 | 4 |
| `OptionsMedia.lua` | `MEDIA_MINOR` | 5 | 6 |
| `IconBrowserSources.lua` | `MINOR` (`LibKa0s-IconBrowser-1.0`) | 1 | 2 |
| `IconBrowser.lua` | `BROWSER_MINOR` | 5 | 6 |

No cross-major skew: every file is at the tag after the whole-folder copy. Seven payload files are new (six in `LibKa0s.xml` order plus the creature file of v1.136.0); no `NEEDS_*` floor rises (the v1.137.0 changelog block says so).

## 3d. Both diffs (before the copy)
- Content and bytes against v1.135.0: clean, apart from the undeclared icons and the voice packs (3a). No fork, no line-ending drift.
- Against v1.137.0 the library payload differs in the 33 files above; `tests/_kit` moves from kit revision 76 to 78.

## 3e. Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'`, host files only. For the majors that moved:
- `LibKa0s-Widgets-1.0`: `core/CoreSetup.lua:37`, `modules/Anchors.lua:465`, `modules/FramePicker.lua:22`, `settings/PresetPicker.lua:95`. No `W.SearchBox`, `VirtualList` or `LoadingState` call in `core/`, `modules/`, `settings/`.
- `LibKa0s-Options-1.0`: `settings/OptionsSetup.lua:116`. No `keep`, `fontPreload` or `skinPickerWarm` in the descriptor.
- `LibKa0s-Skin-1.0`: `core/Database.lua:469`, `core/Database.lua:490`, `core/Database_Migrations.lua:1285`, `core/SkinSetup.lua:104`, `settings/OptionsSetup.lua:97`.
- `LibKa0s-DebugLog-1.0`: `core/DebugLogSetup.lua:13`. No `stepReports`, `OpenTimer` or `WatchLongFrames`.
- `LibKa0s-ForeverDB-1.0`, `LibKa0s-Verdict-1.0`, `LibKa0s-Feed-1.0`, `LibKa0s-IconBrowser-1.0`, `LibKa0s-Stepper-1.0`: no host lookup. The icon browser is reached through the library's `O.IconChooser` row (`settings/OptionsSetup.lua`'s stub list names `IconChooser`).

## 3f. Kit revision
`grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua`: 76 -> 78. The pairing rule holds by construction: both payloads are copied whole in one commit.

## 3g. Contract delta
Read from the `## v1.137.0` and `## v1.136.0` blocks of the tag's `CHANGELOG.md` (each *What a consumer owes* line) and checked against this host:
- **Search box debounce (Widgets 34 / WidgetsSearchBox 1, PL-LK-X2).** `onChange` waits 0.15 s after a typed key. This host builds no `W.SearchBox` (grep above), and no suite types into one. The icon browser's own search moved onto it; no suite here drives the browser's AceGUI box. Nothing owed.
- **A skin change paints shown frames only (Skin 20, PL-LK-X3).** A hidden recorded frame is painted on its next `OnShow`. The host's `OnLooksChanged` listeners (`modules/Anchors.lua:1373`, `modules/Anchors_Snap.lua:492`, `modules/Container.lua:1047`, `modules/ContainerManager.lua:996`) repaint host-drawn edges and re-apply containers; none measures a hidden recorded frame's painted text. `Anchors.Reskin` sets the handle label through the library's `DragHandle`, which owns its sizing. Nothing owed; the in-client smoke is the backstop.
- **Degraded stubs owe the new members (`Kit.assertSurfaceParity`).** `tests/test_surface_parity.lua` holds the DebugLog stub (`core/DebugLogSetup.lua`) and the Options stub (`settings/OptionsSetup.lua`) to the live surface. DebugLog 26 / DebugLogDiagnostics 18 / DebugLogTiming 1 add `CancelReport`, `OpenTimer`, `TimingNote`, `TimingSection`, `Timings`, `WatchLongFrames`; Options 42 / OptionsTabbed 4 add `ViewSwitch`, `ForgetTabs`. **Blocker**, fixed in the copy commit (inert stubs).
- **The kit's new suite (kit 78, PL-LK-KIT).** `tests/_kit/test_foreverdb_loads.lua` arrives and the suite inventory refuses an undeclared kit suite. **Blocker**, fixed in the copy commit: `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }` in `tests/run.lua`.
- **The ForeverDB load scheduler's frame (ForeverDBLoad 1, PL-LK-150).** One frame made at file load, registered for `PLAYER_ENTERING_WORLD`, unregistered on that event. `tests/test_disabled.lua` counts it as a registration and a shown frame the stand-down did not remove (five cases red). **Blocker** in the suite only: the frame is the library's, and the client fires the event at login, so the baseline settles it the way it already settles the Skin library's login retry frame. Fixed in the copy commit.
- **`vendorInfo`'s `limited` (ForeverDB 8), the verdict scorer TTL (VerdictGear 4), the idle font preload (OptionsScroll 14 / OptionsMedia 6), the skin picker's first open (OptionsSkinPicker 15):** not reached by this host's code or suites. No suite pins a moved minor or `KIT_VERSION` (`grep -rnE 'KIT_VERSION|MINOR *==' tests --include='*.lua' | grep -v _kit/` prints nothing).
- No `__Attach*` call in host code (`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing).

**Blockers: three, all fixed in the copy commit** (the stub members, the runner entry, the disabled-suite baseline). A trial copy in a scratch clone ran the gate green with exactly these fixes before the copy here.

## 3h. Unrecorded vendored tags
The listing (horizon 2026-09-12) prints nothing: every vendored tag has its bundle. No span bundle.

## 3i. The icon declaration
`CLAUDE.md:37` is kept unchanged: the copy itself draws no new icon. The prune keeps the same declared icons and removes the voice packs (no `LibKa0s sounds:` line).

## 3j. Tests that assume the whole icon folder
`tests/test_optionssetup.lua:501` opens `info.tga`, a declared name. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.
