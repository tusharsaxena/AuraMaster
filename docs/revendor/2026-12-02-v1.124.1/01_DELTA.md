Delta: LibKa0s v1.124.0 -> v1.124.1

Written 2026-12-02 by RV1241-AM (Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`), before the copy. Steps 0 to 4 and 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive. The hotfix makes every payload number reader ask `issecretvalue` before it compares; it was raised by this addon's secret-anchored container on its first placement (WidgetsDragPlace minor 1).

## Step 0: pre-flight (this addon)
- Newest single-tag bundle `docs/revendor/2026-12-01-v1.124.0/`, line 1 `Delta: LibKa0s v1.113.0 -> v1.124.0`.
- The re-vendor commit `79c3791` names v1.124.0; its parent's provenance line names v1.113.0: ok, no correction owed.

## Step 2: the library
- `git -C ../LibKa0s tag --sort=-v:refname | head -1`: `v1.124.1`, commit `2189d2e0`; `git -C ../LibKa0s ls-remote --tags origin v1.124.1` lists it (pushed).
- Payload: `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools | tar -x -C <scratch>/new`. `<scratch>/new/tools/prune-icons.lua` is present.

## 3a. Claimed version
- `grep -n '[Bb]undles' CLAUDE.md`: `36:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `79c3791`, whose `CLAUDE.md` names v1.124.0. The two agree.
- `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit | tar -x -C <scratch>/claimed`, then `diff -rq <scratch>/claimed/LibKa0s libs/LibKa0s` printed only `Only in <scratch>/claimed/LibKa0s/media/...` lines (the undeclared icons and `media/sounds`), and `diff -rq <scratch>/claimed/testkit tests/_kit` printed nothing: payload-matches. Base: **v1.124.0**.
- `git -C ../LibKa0s log --oneline v1.124.0..v1.124.1`: `2189d2e0` (merge), `b295f4e9` v1.124.1: Address review findings, `e9592d61` v1.124.1: Every payload number reader asks issecretvalue first, `19b18d98` WidgetsDragPlace 2: Ask issecretvalue before comparing a placed number, plus `80dcfc93`/`a6e79c76` (SD124-LK, docs only).
- `git -C ../LibKa0s diff --stat v1.124.0 v1.124.1`: 29 files, 4699 insertions, 101 deletions; the payload part is the eight `.lua` files below, the rest is the library's docs, API documents and tests.

## 3b. Actual version
`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` agrees with v1.124.0 on every file (the 3a payload-matches check is the byte-level proof). No disagreement.

## 3c. Per-file minor delta
The loop over `git -C ../LibKa0s show v1.124.1:LibKa0s/LibKa0s.xml`, printed for the files whose constant moved (every other file is unchanged; no file is new or removed):

| File | old | new |
|---|---|---|
| `Feed.lua` | `MINOR` 3 | 4 |
| `FeedModel.lua` | `MODEL_MINOR` 5 | 6 |
| `FeedRow.lua` | `ROW_MINOR` 4 | 5 |
| `FeedRowFit.lua` | `FIT_MINOR` 1 | 2 |
| `FeedInput.lua` | `INPUT_MINOR` 2 | 3 |
| `FeedPreview.lua` | `PREVIEW_MINOR` 1 | 2 |
| `Callout.lua` | `MINOR` 6 | 7 |
| `WidgetsDragPlace.lua` | `PLACE_MINOR` 1 | 2 |

Version keys: Widgets 31.4.7.18.3.8.8.7.3.2.1 -> 31.4.7.18.3.8.8.7.3.2.2, Feed 3.5.4.1.2.1 -> 4.6.5.2.3.2, Callout 6.1.1.6 -> 7.1.1.6. No cross-major skew: the addon is behind on nothing but these eight, which the copy brings level.

## 3d. Both diffs (before the copy)
- `diff -r --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s`: content differs on exactly the eight files above; `Only in <scratch>/new/LibKa0s/media/icons` for the undeclared icons and `Only in <scratch>/new/LibKa0s/media: sounds` (no `LibKa0s sounds:` line, so none ships). No `Only in libs/LibKa0s` line.
- `diff -rq <scratch>/new/testkit tests/_kit`: nothing. The kit is unchanged.

## 3e. Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'` finds lookups of every moved major: Widgets (27 sites, the drag strip's place spec among them, `modules/Anchors.lua:700` feature-detects `WidgetsDragPlace >= 1`), Feed (5) and Callout (3). Unchanged from v1.124.0.

## 3f. Kit revision
`grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua`: 68 and 68. The pairing rule (LibKa0s v1.9.0+ with kit revision 11+) holds, and the two payloads still move together in one commit.

## 3g. Contract delta
Read for the three moved majors this addon consumes, by `diff` of each old and new API document at the two tags (`docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.{1,2}-docs.md`, `docs/api/Feed/version-{3.5.4.1.2.1,4.6.5.2.3.2}-docs.md`, `docs/api/Callout/version-{6.1.1.6,7.1.1.6}-docs.md`). Each new document says "No member, field or default changes" and "What a consumer owes at its re-vendor: nothing" (Widgets adds: the six place-spec hosts, this addon among them, re-run their unlock smoke checks). No sentence under an existing surface changed and no MUST appeared. This addon's `WidgetsDragPlace >= 1` floor still holds at 2. **Blockers: none.**

## 3h. Unrecorded vendored tags
Every tag vendored since the store's horizon has a bundle (the 2026-12-01 span bundle covered v1.109.0 to v1.113.0). Nothing to write.

## 3i. The icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md`: `37:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, settings, volume-high.`, the next non-blank line after the provenance line. Decided by the run: it stays as it is, since the release draws no new icon. The shipped sets (Open Iconic, Phosphor) do not change, so the README credits stay. The owner's in-client smoke is the backstop for a name the host forgot to declare (hand lists have drifted before: KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`).

## 3j. Tests assuming the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:483-484` opens `info.tga`, a declared icon; `tests/test_vendor_sync.lua:10` is a comment. No blocker.

## Re-pins owed
- No test pins an exact minor or version key of Widgets, WidgetsDragPlace, Feed or Callout. `tests/test_anchors_place.lua:3` and `tests/test_anchors_teststrip.lua:191` name WidgetsDragPlace minor 1 as where the place spec arrived (PS-AM), which stays true.
- `DEPENDENCIES.md:102`, the clone-and-verify line, names the tag on the Bundles line: rolled to v1.124.1.
- Dated records left alone: `docs/module-map.md:407` (cites the v1.124.0 bundle's decisions) and the `docs/smoke-tests.md` v1.124.0 section header.
