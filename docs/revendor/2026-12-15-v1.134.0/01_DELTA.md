Delta: LibKa0s v1.133.0 -> v1.134.0

Written 2026-12-15 by the AuraMaster re-vendor on `feat/2026-12-15-fade-fold-marker` (item FF-1 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, milestone M2), before the copy. Steps of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0), run non-interactively: no owner was present, so the run's plan (calls C1-C8) and its host brief (`plan-data/api-brief.md`) decided the adoption (03_DECISIONS.md). This run makes no GitHub writes.

## Step 0: pre-flight
This addon's row: newest single-tag bundle `2026-12-14-v1.133.0`, base v1.132.0; the provenance line before `1092f36` (*RV133-AM: re-vendor LibKa0s v1.133.0*) named v1.132.0. ok, so no base correction is owed.

## Step 2: the library
- `git -C ../LibKa0s rev-parse v1.134.0 v1.134.0^{commit}`: tag object `e977ef52`, commit `a7d4b3a8` (*LK-REL: v1.134.0's release record*). The tag is local, cut on the run branch and pushed only at the run's finalize. If it moves before it is pushed, the refresh is a `06_REFRESH_<n>.md` in this folder.
- Payload: `git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools | tar -x -C <scratch>/new`. `<scratch>/new/tools/prune-icons.lua` is present.

## 3a. Claimed version
- `CLAUDE.md:36`: `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.133.0 (MIT).`
- `git log -1 -- libs/LibKa0s tests/_kit` is `1092f36` (*RV133-AM*). The two agree.
- Cross-check: `git -C ../LibKa0s archive v1.133.0 LibKa0s testkit | tar -x -C <scratch>/old`; `diff -rq <scratch>/old/testkit tests/_kit` prints nothing, and `diff -rq <scratch>/old/LibKa0s libs/LibKa0s` prints only `Only in <scratch>/old/LibKa0s/media/...` lines (the undeclared icons and the voice files). Base: **v1.133.0**.
- `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`: 7 commits (`dae90103` LK-139 docs, `c0f12ea0` the issue-batch merge, `dad7f028` LK-FOLD, `0605e005` LK-FADE, `c3d7a6a8` LK-REV, `fda63234` / `c80e28ef` / `a7d4b3a8` LK-REL).
- `git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s testkit`: 15 files, 932 insertions, 44 deletions; one file added (`LibKa0s/WidgetsFade.lua`).

## 3b. Actual version
The vendored minors agree with v1.133.0 on every file.

## 3c. Per-file minor delta
| File | Constant | Old | New |
|---|---|---|---|
| `WidgetsFade.lua` | `FADE_MINOR` | (new) | 1 |
| `WidgetsHeader.lua` | `HEADER_MINOR` | 5 | 6 |
| `WidgetsCopyWindow.lua` | `COPY_MINOR` | 8 | 9 |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR` | 8 | 9 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR` | 13 | 14 |
| `DebugLog.lua` | `MINOR` | 24 | 25 |
| `ExportWindow.lua` | `WINDOW_MINOR` | 1 | 2 |
| `PerfPanel.lua` | `PANEL_MINOR` | 14 | 15 |
| `SimPanelRender.lua` | `RENDER_MINOR` | 7 | 8 |
| `IconBrowser.lua` | `BROWSER_MINOR` | 4 | 5 |
| `WaypointArrow.lua` | `MINOR` | 4 | 5 |

No file removed. No cross-major skew. `LibKa0s-Widgets-1.0` key 32.4.7.19.3.8.8.9.6.2.3.1.1, `LibKa0s-Options-1.0` key 41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2.

## 3d. Both diffs (before the copy)
The library payload differs in the 14 files above (and `LibKa0s.xml`, which loads `WidgetsFade.lua`); `tests/_kit` differs in `README.md`, `framework.lua` and `mock_base.lua` (kit revision 76).

## 3e. Consumption map
- `LibKa0s-Widgets-1.0`: `modules/Anchors.lua:465`, `modules/FramePicker.lua:22`, `settings/PresetPicker.lua:95`. The fade reaches the addon only where the host routes a frame (FF-2).
- `LibKa0s-Options-1.0`: `settings/OptionsSetup.lua` (the instance, `NS.Helpers`). `O.FadeRows` is new on it.
- `LibKa0s-DebugLog-1.0` (`core/DebugLogSetup.lua:13`): the console and its copy window now fade; `D:IsShown()` is logical. The one host read, `core/PerfSetup.lua:90` (`showLog`: show the console unless shown), reads it before a Show, so a console fading out is shown again (a reversal), which is what the call wants.
- `LibKa0s-Perf-1.0` (`core/PerfSetup.lua`): the perf panel fades; the host reads no `IsPanelShown`.
- The skin picker (`OptionsSkinPicker`) and the icon chooser's browser (`IconBrowser`) fade in.
- Not consumed: `LibKa0s-Export-1.0`, `LibKa0s-Sim-1.0`, `LibKa0s-WaypointArrow-1.0` (no lookup in `core/`, `modules/`, `settings/`).

## 3f. Kit revision
75 -> 76. The pairing rule holds: both payloads move together in one commit. Revision 76 sets `LIBKA0S_FADE_MODE = "instant"` in `mock_base.lua`, so every fade completes inside its call and no end-state assertion moves. No suite here pins `KIT_VERSION` or any moved `MODULES` minor (`grep -rnE 'KIT_VERSION|MODULES\.' tests --include='*.lua' | grep -v _kit/` prints nothing).

## 3g. Contract delta
- **The Options stub owes `FadeRows`.** `tests/test_surface_parity.lua` compares the degraded Options stub with the live instance and went red on the copy: `FadeRows is missing (live: function)`. Fixed in the re-vendor commit: the stub's composers answer an empty row list (options-ui-§1), and `FadeRows` joins them (`settings/OptionsSetup.lua`). The three lines move three citations of `settings/OptionsSetup.lua` (`docs/ARCHITECTURE.md`, `docs/midnight-quirks.md`'s own section, `settings/GeneralSpells.lua`), re-pointed in the same commit.
- **Logical `IsShown` on the library's windows** (DebugLog, PerfPanel): read once by the host, before a Show (3e). Not a blocker.

**Blockers: none** after the stub line.

## 3h. Unrecorded vendored tags
The listing prints nothing: v1.133.0 has its bundle (`../2026-12-14-v1.133.0/`).

## 3i. The icon declaration
`CLAUDE.md:37` is unchanged: neither the fade nor the fold's marker draws an icon. The prune kept the same 15 icons.

## 3j. Tests that assume the whole icon folder
`tests/test_optionssetup.lua:496` opens `info.tga`, a declared name. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.
