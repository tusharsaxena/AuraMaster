Delta: LibKa0s v1.132.0 -> v1.133.0

Written 2026-12-14 by the AuraMaster re-vendor on `feat/2026-12-13-issue-batch` (item RV133-AM of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, the M6 addendum `M6_MINIMIZE_ROLLOUT.md`), before the copy. Steps of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0), run non-interactively: no owner was present, so the run's brief decided (03_DECISIONS.md). This run makes no GitHub writes.

## Step 0: pre-flight
This addon's row: newest single-tag bundle `2026-12-13-v1.132.0`, base v1.131.1; the provenance line before `7bd8bd6` (*RV-AM: re-vendor LibKa0s v1.132.0*) named v1.131.1. ok, so no base correction is owed.

## Step 2: the library
- `git -C ../LibKa0s rev-parse v1.133.0`: tag object `3607ab4c`, commit `07813e50` (*LK-139: v1.133.0's release record*). The tag is local, cut on the run branch and pushed only at the run's finalize. If it moves before it is pushed, the refresh is a `06_REFRESH_<n>.md` in this folder.
- Payload: `git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools | tar -x -C <scratch>/new`. `<scratch>/new/tools/prune-icons.lua` is present.

## 3a. Claimed version
- `CLAUDE.md:36`: `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.132.0 (MIT).`
- `git log -1 -- libs/LibKa0s tests/_kit` is `7bd8bd6` (*RV-AM: re-vendor LibKa0s v1.132.0*). The two agree.
- Cross-check: `git -C ../LibKa0s archive v1.132.0 LibKa0s testkit | tar -x -C <scratch>/old`; `diff -rq <scratch>/old/testkit tests/_kit` prints nothing, and `diff -rq <scratch>/old/LibKa0s libs/LibKa0s` prints only `Only in <scratch>/old/LibKa0s/media/...` lines (the undeclared icons and the voice files). Base: **v1.132.0**.
- `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0`: 4 commits, all LK-139 (`183b1cdf` characterization, `cd765532` the fold, `39231f1e` the release, `07813e50` its record).
- `git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit`: 1 file, `LibKa0s/DebugLogWindow.lua`, 93 insertions, 10 deletions.

## 3b. Actual version
The vendored minors agree with v1.132.0 on every file.

## 3c. Per-file minor delta
| File | Old | New |
|---|---|---|
| `DebugLogWindow.lua` | `WINDOW_MINOR` 5 | 6 |

No file added or removed. No cross-major skew. `LibKa0s-DebugLog-1.0` key 24.17.2.6.

## 3d. Both diffs (before the copy)
The library payload differs in `DebugLogWindow.lua` only; `tests/_kit` does not differ.

## 3e. Consumption map
`core/DebugLogSetup.lua:13` looks up `LibKa0s-DebugLog-1.0`, so the moved file reaches this addon: `/am debug`'s console.

## 3f. Kit revision
Revision 75 on both sides. The pairing rule holds: both payloads move together in one commit. No suite here pins `titleBarOffsets`, the console's title-bar order or minimum width, or `MODULES.DebugLogWindow` (`grep -rnE 'titleBarOffsets|DebugLogWindow|minimizeButton' tests --include='*.lua' | grep -v _kit/` prints nothing), so nothing re-pins. The `f.headerButtons` reads in `tests/test_presetpicker_titlebar.lua` are the preset picker's, not the console's.

## 3g. Contract delta
- **DebugLogWindow 5 -> 6 (LK-139, LibKa0s#139, ruling D9)**: the console's title bar passes `HeaderButtons` the stock `spec.minimize`, so it reads Copy | Clear | minimize | settings | close, and one `W.Fold` folds it to its title bar for the session (no saved state, no secure children, folds in combat). Nothing to adopt; the host passes nothing new.
- The mark draws the `minimise` and `expand` art out of the host's icon copy (WidgetsHeader `SetMinimized`). This addon's declaration lacks both, so the prune would leave them out and the mark would draw blank: the declaration gains `expand` and `minimise` (3i). Not a blocker, fixed in the re-vendor commit.

**Blockers: none.**

## 3h. Unrecorded vendored tags
The listing prints nothing: v1.132.0 has its bundle (`../2026-12-13-v1.132.0/`).

## 3i. The icon declaration
`CLAUDE.md:37`: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, settings, volume-high.` Decided: add `expand` and `minimise`, which the debug console's mark now draws (LibKa0s `WidgetsHeader.lua:351-362`, `setArt(self, down and "expand" or "minimise")`; `DebugLogWindow.lua` minor 6, `minimize = spec.fold and {...}`). Both are Open Iconic (unprefixed), so the README credits name the set already; the sentence listing what Open Iconic draws gains the console's minimize mark. The owner's in-client smoke stays the backstop for a name the host forgot to declare (hand lists have drifted before: KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`).

## 3j. Tests that assume the whole icon folder
`tests/test_optionssetup.lua:496` opens `info.tga`, a declared name. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.
