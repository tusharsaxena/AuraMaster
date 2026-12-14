Delta: LibKa0s v1.131.1 -> v1.132.0

Written 2026-12-13 by the AuraMaster re-vendor on `feat/2026-12-13-issue-batch` (item RV-AM of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`), before the copy. Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0), run non-interactively: no owner was present, so the run's brief decided (03_DECISIONS.md). This run makes no GitHub writes, so anything the command would file as an issue is recorded in this bundle instead.

## Step 0: pre-flight
This addon's row: `AuraMaster  2026-12-10-v1.131.0  base v1.130.1  vendored-before v1.130.1@32b3e56  ok`. The newest single-tag bundle states the right base, so no base correction is owed.

## Step 2: the library
- `git -C ../LibKa0s rev-parse v1.132.0`: tag object `438b3a2b`, commit `0c70eaf4` (*LK-TAG: v1.132.0's release record*). `git -C ../LibKa0s ls-remote --tags origin v1.132.0` prints nothing: the tag is local, cut on the run branch and pushed only at the run's finalize. The provenance line names v1.131.1, so this is a re-vendor, not a refresh. If the tag moves before it is pushed, the refresh is a `06_REFRESH_<n>.md` in this folder.
- Payload: `git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools | tar -x -C <scratch>/new`. `<scratch>/new/tools/prune-icons.lua` is present.

## 3a. Claimed version
- `grep -n '[Bb]undles' CLAUDE.md`: `36:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `2e003b8` (*RV-1311: re-vendor LibKa0s v1.131.1*), whose `CLAUDE.md` names v1.131.1. The two agree.
- Cross-check: `git -C ../LibKa0s archive v1.131.1 LibKa0s testkit | tar -x -C <scratch>/claimed`; `diff -rq <scratch>/claimed/testkit tests/_kit` prints nothing, and `diff -rq <scratch>/claimed/LibKa0s libs/LibKa0s` prints only `Only in <scratch>/claimed/LibKa0s/media/icons` and `media/sounds` lines (the undeclared icons and the voice files). Base: **v1.131.1**.
- `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0`: 10 commits (`173ca1e1` LK-138, `a5e713a3` LK-137, `b517dfd6` LK-136, `3f6c5604` LK-135, `8a432870` LK-FP, `534096c5` LK-TABS, `05ef2fc2` LK-EUI, `af5e44a2` LK-REV, `9371f3da` the release, `0c70eaf4` its record).
- `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit`: 11 files, 1047 insertions, 29 deletions: `LibKa0s.xml`, `OptionsComposeMaster.lua`, `OptionsTabs.lua`, `Perf.lua`, `Sim.lua`, `SkinEUI.lua`, `WidgetsFramePick.lua` (new), `WidgetsHeader.lua`; `testkit/README.md`, `testkit/framework.lua`, `testkit/real_name.lua` (new).

## 3b. Actual version
The vendored minors agree with v1.131.1 on every file. The line and the bytes agree.

## 3c. Per-file minor delta
The loop over `git -C ../LibKa0s show v1.132.0:LibKa0s/LibKa0s.xml` prints a change for seven files and `same` for the rest:

| File | Old | New |
|---|---|---|
| `SkinEUI.lua` | `EUI_MINOR` 4 | 5 |
| `WidgetsHeader.lua` | `HEADER_MINOR` 4 | 5 |
| `WidgetsFramePick.lua` | (new) | `FRAMEPICK_MINOR` 1 |
| `OptionsTabs.lua` | `TABS_MINOR` 18 | 19 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR` 2 | 3 |
| `Perf.lua` | `MINOR` 18 | 19 |
| `Sim.lua` | `MINOR` 8 | 9 |

One file is new (`WidgetsFramePick.lua`, loaded by `LibKa0s.xml` after `WidgetsDragPlace.lua`) and none was removed. No cross-major skew.

## 3d. Both diffs (before the copy)
The library payload differs in exactly the eight files above (content and bytes agree). `tests/_kit` differs in `README.md`, `framework.lua` and the new `real_name.lua`. There is no `Only in libs/LibKa0s` or `Only in tests/_kit` line.

## 3e. Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings defaults locales` names the same majors as at v1.131.0 (Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Skin, Slash, Widgets). Intersection with 3c: **Options** (OptionsTabs, OptionsComposeMaster), **Widgets** (WidgetsHeader, WidgetsFramePick), **Skin** (SkinEUI) and **Perf**. Sim moved but this addon does not look it up.

## 3f. Kit revision
`grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua`: 75 and 74. The pairing rule holds: both payloads move together in one commit. `grep -rnE 'KIT_VERSION|MODULES\.(OptionsTabs|OptionsComposeMaster|WidgetsHeader|SkinEUI|Sim|Perf)' tests --include='*.lua' | grep -v _kit/` prints nothing, so nothing re-pins. The suites load the library through `LibKa0s.xml`, not by file name, so `WidgetsFramePick.lua` needs no host list entry. No suite counts a Perf report's context lines or matches a Forever `who:` line, and no suite stubs the Widgets or Sim table by name.

## 3g. Contract delta
- **OptionsComposeMaster 2 -> 3**: only the `lockIsPreview` tooltip sentence moves. This addon does not pass `lockIsPreview` (`grep -rn lockIsPreview core modules settings` prints nothing).
- **OptionsTabs 18 -> 19**: an opt-in `muted` field on a tab spec; nothing moves for a tab without it.
- **WidgetsHeader 4 -> 5**: an opt-in `spec.minimize` and a new `W.Fold`; no header without them changes.
- **SkinEUI 4 -> 5**: under the `eui` source `S.Checkbox` now hands EllesmereUI `borderInset` and `hover`. `grep -rn 'Checkbox(' core modules settings | grep -i 'inset\|hover'` prints nothing, so no checkbox here passes either.
- **Perf 18 -> 19**: the record's `context` gains `client`, and the report a `client:` line. No suite here counts those lines.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` prints nothing.

**Blockers: none.**

## 3h. Unrecorded vendored tags
The listing prints `v1.131.1` (vendored by `2e003b8`, 2026-12-12, with no bundle). Written beside this one: `../2026-12-13-v1.131.1-v1.131.1/` (`01_DELTA.md`, `05_SUMMARY.md`).

## 3i. The icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md`: `37:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, settings, volume-high.`, the next non-blank line after the provenance line. Decided: unchanged. The adopted frame picker (`W.FramePick`) draws no catalog icon (its outline is four color strips and its label a font string), and the minimize mark, which would draw `minimise` and `expand`, is not adopted. The README credits (Open Iconic, Phosphor) stay. The owner's in-client smoke stays the backstop for a name the host forgot to declare (hand lists have drifted before: KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`).

## 3j. Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:496` opens `info.tga`, a declared name. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.
