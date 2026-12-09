Delta: LibKa0s v1.129.0 -> v1.130.0

Written 2026-12-09 by the AuraMaster re-vendor of the 2026-12-09 addon polish (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, milestone P4), before the copy. Steps 0 to 7 of `/dev-copilot:wow-revendor-libka0s`, non-interactive: no owner is present, so the run lead's rulings stand in for the interview (adopt every candidate the run's `GAPS.md` names for AuraMaster in a consumer list, plus any whose value clearly beats its cost; decline the rest with a reason here). Declines and follow-ups go to the run's `plan-data/side-findings/AuraMaster.md`, never to GitHub issues.

## Step 0: pre-flight
The roster loop over `../WowAddonStandards/standards/ADDONS.md` printed `ok` for all 21 rows. This addon's row: `AuraMaster  2026-12-08-v1.129.0  base v1.124.1  vendored-before v1.124.1@8161703  ok`. No base correction owed.

## Step 2: the library
- `git -C ../LibKa0s tag --sort=-v:refname | head -1`: `v1.130.0`, commit `b59690cd`. `git -C ../LibKa0s ls-remote --tags origin v1.130.0` lists it (tag object `aef8b29e`), so the tag is pushed and this is a re-vendor, not a refresh.
- Payload: `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools | tar -x -C <scratch>/new`. `<scratch>/new/tools/prune-icons.lua` is present.

## 3a. Claimed version
- `grep -n '[Bb]undles' CLAUDE.md`: `36:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `8161703`, whose `CLAUDE.md` names v1.129.0. `git log --format='%h %s' 8161703..HEAD -- CLAUDE.md` lists nothing. The two agree. Base: **v1.129.0**.
- `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0`: 26 commits (LG-01 to LG-13, the review fix, the release and its gate commits), one release.
- `git -C ../LibKa0s diff --stat v1.129.0 v1.130.0`: 85 files changed, 82285 insertions, 1031 deletions (most of it the library's release bundle `docs/automated-tests/20261209-160439/`).

## 3b. Actual version
`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` agrees with v1.129.0 on every file (`Options` 40, `WIDGETS_MINOR` 47, `FLOW_MINOR` 3, `COMPOSE_MINOR` 21, `MASTER_MINOR` 1, and so on). No disagreement between the line and the bytes.

## 3c. Per-file minor delta
The loop over `git -C ../LibKa0s show v1.130.0:LibKa0s/LibKa0s.xml`, printed for the files whose constant moved. Every other file is unchanged, and no file is new or removed:

| File | old | new |
|---|---|---|
| `Callout.lua` | `MINOR` 7 | 8 |
| `WaypointArrow.lua` | `MINOR` 3 | 4 |
| `Options.lua` | `MINOR` 40 | 41 |
| `OptionsWidgets.lua` | `WIDGETS_MINOR` 47 | 48 |
| `OptionsFlow.lua` | `FLOW_MINOR` 3 | 4 |
| `OptionsHeader.lua` | `HEADER_MINOR` 1 | 2 |
| `OptionsCompose.lua` | `COMPOSE_MINOR` 21 | 22 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR` 1 | 2 |
| `Sim.lua` | `MINOR` 7 | 8 |
| `SimPanel.lua` | `SIM_PANEL_MINOR` 12 | 13 |
| `SimPanelRender.lua` | `RENDER_MINOR` 5 | 6 |

No cross-major skew: the addon is behind on exactly these eleven files, and the whole-folder copy brings each one level. `Schema.lua` differs by one doc-comment line (`S.ApplyDefault` no longer cites test mode as a row a reset skips, LG-03), so its minor stays at 4.

## 3d. Both diffs (before the copy)
- `diff -r --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s` and `diff -rq` (bytes) list the same thirteen changed files, so content and bytes agree. They are the eleven above, `Schema.lua` (one doc-comment line) and `SimTimeline.lua` (two comments reworded, LG-01, no minor) and nothing differs only in line endings. The only `Only in <scratch>/new/LibKa0s` lines are the undeclared icons under `media/icons` and `media/sounds`. There is no `Only in libs/LibKa0s` line.
- `diff -rq <scratch>/new/testkit tests/_kit` and its `--strip-trailing-cr` twin: five files differ (`README.md`, `framework.lua`, `prose_lists.lua`, `prose_selftests.lua`, `secrets.lua`). No file is new, and there is no `Only in tests/_kit` line.

## 3e. Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs --exclude-dir=tests` names Env, Bus, Compat, Core, Launcher, Skin, DebugLog, Lifecycle, Pool, Perf, Media, Widgets, Options, Schema and Slash. Options is reached in `settings/OptionsSetup.lua:116` and `settings/PresetPicker.lua` reaches Widgets and Core. The settings files reach the Options instance through `NS.Helpers`.

Moved majors this addon consumes: **Options** only. Callout, WaypointArrow and Sim moved too, but this addon looks none of them up, so their contracts are not read here.

## 3f. Kit revision
`grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua`: 73 and 72. The pairing rule (LibKa0s v1.9.0+ with kit revision 11+) holds, and the two payloads move together in one commit. No suite pins `KIT_VERSION` or a `MODULES` minor (`grep -rnE 'KIT_VERSION|Kit\.VERSION|MODULES' tests --include='*.lua' | grep -v _kit/` prints nothing). Kit 73 skips `docs/test-sim/` and `docs/settings-rework/` in the prose gate (LG-13). This addon keeps both stores, so its Documentation map's out-of-scope sentence should name them (a candidate, 02_CANDIDATES.md).

## 3g. Contract delta
The Options document at the tag is `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md`. It supersedes `version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md` (header line 15, *Supersedes*), the version this addon carried. Its *What changed at this version* sections (lines 20-94) name six moves. Read for what changed under a surface this addon already uses:

- **OptionsComposeMaster 2, the Test mode row's `default = false`** (lines 87-92; CHANGELOG v1.130.0, LG-03). This is a behavior change under `O.MasterControls{ testModePath }` with no signature change. Reset all settings now reaches the composed row and calls the host's bound `set(false)`. This addon passes `testModePath = "state.testMode"` (`settings/General.lua:98`). Its bound set (`settings/General.lua:170-180`) goes through `NS.Preview.SetTestMode(false)` (`modules/Preview.lua:38-66`), which is value-based: off while off moves nothing, prints nothing and sends no message. The host already set `row.default = false` itself (`settings/General.lua:181`), so the reset behaved this way before the copy. `tests/test_pages_general.lua:106` (*combat starting ends test mode, and Reset all settings ends it too*) already pins it. **Not a blocker.** The host's patch is now redundant (a candidate).
- **OptionsCompose 22, the skin tooltips' wording** (lines 75-78; LG-05). Library-owned strings move under `FontGroup` and `BarGroup`. `grep -rn "Skin tab\|this addon's Skin" tests/*.lua docs/smoke-tests.md` finds no quote of the old words. **Not a blocker.**
- **OptionsFlow 4, the stray-row report** (line 20 onward; LG-09). This is a new report under `RenderRows`/`RenderSchema` with no signature change: a drawn row with no `subgroup` that follows a subsection in the same group now raises a `geterrorhandler` report when its page opens. This needs a full page walk after the copy (below). A page that trips it is already wrong against options-ui-§7 and has to be fixed in the copy commit.
- **Options 41 `O.RefuseInCombat`, OptionsWidgets 48 `O.Section{ parent }`, OptionsHeader 2 `O.PageHeader{ layout }`, OptionsCompose 22 `needs`** are additions with `Since` markers, so they belong to Step 5. One of them does touch this addon's suite: `tests/test_surface_parity.lua` holds the degraded Options stub (`settings/OptionsSetup.lua`, `if not lib then`) to the live instance's function members, so `O.RefuseInCombat` is expected to turn that case red after the copy. That is the stub mirroring an addition, settled in the copy commit, and not a contract change.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` prints nothing: this addon hands the library no member that a moved call site could reach. The `Schema.lua` comment change carries no behavior. **Blockers at this read: none confirmed. The stray-row walk and the parity stub are checked at the gate after the copy (below).**

## 3h. Unrecorded vendored tags
The audit's listing (vendored tags since the store's horizon `2026-09-12`, plus the `CLAUDE.md` provenance rolls, against the recorded ones) prints nothing. Every vendored tag has a bundle, the newest being `2026-12-08-v1.129.0`. Nothing to write.

## 3i. The icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md`: `37:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, settings, volume-high.`, the next non-blank line after the provenance line. Decided by the run: the line stays as it is, because no candidate below draws a new icon. The shipped sets (Open Iconic, Phosphor) do not change, so the README credits stay too. The owner's in-client smoke is the backstop for a name the host forgot to declare: a pruned icon still resolves to a path and draws blank, and hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`).

## 3j. Tests assuming the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:504-505` opens `info.tga`, which is declared; `tests/test_vendor_sync.lua:10` is a comment. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: nothing.

## After the copy: the gate, and the blockers it found
The copy ran as Step 4 says (`cp -r <scratch>/new/LibKa0s/. libs/LibKa0s/`, `cp -r <scratch>/new/testkit/. tests/_kit/`). Before the prune, all four diffs (content and bytes, both payloads) printed nothing. `lua <scratch>/new/tools/prune-icons.lua .` kept the 13 declared icons (Open Iconic and Phosphor's `ph:question`). It also printed `sounds none (no LibKa0s sounds: line)` and removed 362 voice files, the same as at v1.129.0.

The first `lua tests/run.lua` after the copy, with a new walk suite `tests/test_pages_stray_rows.lua` (every General tab, and every Containers section for the starters drawn as bars, icons and text, with the flow engine's report recorded), went red in two places:

### Blockers
1. **OptionsFlow 4's stray-row report fires on two pages** (LG-09; Options document v41 line 20, *a row with no subgroup after a subsection is reported*; through v40, `version-40...-docs.md` describes `subgroup` with no report). The report read:
   - `row 'container.layout.axis' in group 'Position and growth' has no subgroup but follows subsection 'Screen'`. `settings/Layout.lua`'s `renderPosition` drew the *Growth* heading itself with `H.Section` and then handed the flow engine copies of the growth rows with `subgroup` stripped (`withoutSubgroup`). On screen the rows sat under the right heading, but the engine's tracker still held the last subsection it drew, so in-game every open of the tab raised a Lua error report.
   - `row 'container.text.timeFormat' in group 'General' has no subgroup but follows subsection 'Text template'`. `settings/Text.lua`'s `renderTemplate` passed Time format the same way, stripped of its subgroup, after a heading-only copy of the Template row had opened *Text template*.
   
   Resolved in the copy commit with no visual change. Layout draws the *Growth* heading through a heading-only copy of the first growth row (`skipRender`; the flow emits a subgroup's heading before it reads `skipRender`), as Text already did for its own heading. Both files now pass their rows with the subgroup kept, and the two `withoutSubgroup` helpers are gone. The heading is the same `O.Section` call either way. The walk suite is the gate, and it was seen red on both rows before the fix.
2. **The surface-parity case** `parity: the Options stub carries every helper the host calls` read `RefuseInCombat is missing (live: function)`. This is the stub mirroring Options 41's addition, not a contract change. The degraded stub (`settings/OptionsSetup.lua`) now answers `Helpers.RefuseInCombat = function() return false end`: without the library no settings page is drawn and there is no lock to refuse under.

Shifted citations: the four stub lines moved `settings/OptionsSetup.lua` by four lines, so `docs/ARCHITECTURE.md:157` now cites `:456` (was `:452`) and `docs/midnight-quirks.md:1123`, outside the vendored block, now cites `:421` (was `:417`). The kit's citation gate caught both.
