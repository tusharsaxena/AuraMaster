Delta: LibKa0s v1.134.0 -> v1.135.0

Written 2026-12-16 by the AuraMaster re-vendor on `feat/2026-12-16-owner-feedback-r8b` (item R8B-RV1 of Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`, round 8b), before the copy. Steps of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2), run non-interactively: the run's grip brief (`plan-data/grip-brief.md`) decided the adoption (03_DECISIONS.md). This run makes no GitHub writes.

## Step 0: pre-flight
This addon's row: newest single-tag bundle `2026-12-15-v1.134.0`, base v1.133.0; the provenance line before `51695f1` (*FF-1: re-vendor LibKa0s v1.134.0, standard v2.133.0*) named v1.133.0. ok, so no base correction is owed.

## Step 2: the library
- `git -C ../LibKa0s rev-parse v1.135.0 v1.135.0^{commit}`: tag object `9a7e646f`, commit `ec4c6d03` (*R8B-LK2: v1.135.0's release record*). The tag is local (`git ls-remote --tags origin v1.135.0` prints nothing), cut on the run branch and pushed only at the run's finalize. If it moves before it is pushed, the refresh is a `06_REFRESH_<n>.md` in this folder.
- Payload: `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools | tar -x -C <scratch>/new`. `<scratch>/new/tools/prune-icons.lua` is present.

## 3a. Claimed version
- `CLAUDE.md:36`: `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.134.0 (MIT).`
- `git log -1 -- libs/LibKa0s tests/_kit` is `51695f1` (*FF-1*). The two agree.
- Cross-check: `git -C ../LibKa0s archive v1.134.0 LibKa0s testkit | tar -x -C <scratch>/old`; `diff -rq <scratch>/old/testkit tests/_kit` prints nothing, and `diff -rq <scratch>/old/LibKa0s libs/LibKa0s` prints only `Only in <scratch>/old/LibKa0s/media/...` lines (the undeclared icons and the voice files). Base: **v1.134.0**.
- `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`: `c6f27cd2` R8B-LK1, `07386942` / `ec4c6d03` R8B-LK2 (and the merge `a4124ae9` below them).
- `git -C ../LibKa0s diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit`: 4 files, 103 insertions, 41 deletions. No file added or removed.

## 3b. Actual version
The vendored minors agree with v1.134.0 on every file.

## 3c. Per-file minor delta
| File | Constant | Old | New |
|---|---|---|---|
| `Core.lua` | `MINOR` | 21 | 22 |
| `Widgets.lua` | `MINOR` | 32 | 33 |
| `WidgetsHeader.lua` | `HEADER_MINOR` | 6 | 7 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR` | 3 | 4 |

No cross-major skew. `LibKa0s-Core-1.0` key 22.3, `LibKa0s-Widgets-1.0` key 33.4.7.19.3.8.8.9.7.2.3.1.1, `LibKa0s-Options-1.0` key 41.5.48.4.7.2.9.19.3.2.4.22.4.13.7.5.8.9.14.3.1.2.5.2.

## 3d. Both diffs (before the copy)
The library payload differs in the four files above; `tests/_kit` does not differ (kit revision 76 at both tags).

## 3e. Consumption map
- `LibKa0s-Core-1.0`: `core/CoreSetup.lua:16`, `settings/PresetPicker.lua:96`. No `MakeResizable` call anywhere in `core/`, `modules/`, `settings/`.
- `LibKa0s-Widgets-1.0`: `core/CoreSetup.lua:37`, `modules/Anchors.lua:465`, `modules/FramePicker.lua:22`, `settings/PresetPicker.lua:95`. The one `W.Footer` (`settings/PresetPicker.lua:567`) passes no `resize`, so its inset never had a grip to follow. No `W.Fold`.
- `LibKa0s-Options-1.0`: `settings/OptionsSetup.lua:116`. The addon composes no master rows (`O.MasterRows`/`lockTooltip` absent), so the *Lock frame* tooltip sentence of OptionsComposeMaster 4 does not reach a row here; the addon's own Lock frame row is unchanged.

## 3f. Kit revision
76 -> 76. The pairing rule holds trivially: both payloads copied whole in one commit.

## 3g. Contract delta
- Core 22's `MakeResizable` `opts.isLocked`, `grip:Sync()`, `Core.SyncResizeGrips`: additive; nothing changes for a host that passes no `isLocked`, and this host builds no grip.
- Widgets 33's `Footer` right inset follows its grip: this host's footer has no grip.
- A host stub of the Core library table owes `SyncResizeGrips`: this host's degraded Core half publishes `NS.*` names (`tests/test_surface_parity.lua:13`), not a Core table, and no `MakeResizable` stub exists. Nothing owed.
- Re-pins: `grep -rnE 'Stop the frame being dragged|KIT_VERSION|MODULES\.' tests --include='*.lua' | grep -v _kit/` prints nothing; no suite pins Core 21, Widgets 32, WidgetsHeader 6 or OptionsComposeMaster 3.

**Blockers: none.**

## 3h. Unrecorded vendored tags
The listing prints nothing: v1.134.0 has its bundle (`../2026-12-15-v1.134.0/`).

## 3i. The icon declaration
`CLAUDE.md:37` is unchanged: the release draws no new icon. The prune kept the same declared icons.

## 3j. Tests that assume the whole icon folder
`tests/test_optionssetup.lua` opens `info.tga`, a declared name. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.
