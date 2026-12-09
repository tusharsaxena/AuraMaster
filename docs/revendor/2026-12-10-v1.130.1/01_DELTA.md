Delta: LibKa0s v1.130.0 -> v1.130.1

Written 2026-12-10 by the AuraMaster re-vendor on `feat/2026-12-10-side-findings`, before the copy. Steps 0 to 7 of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.13.1), run non-interactively: the run lead made the decisions on the owner's behalf (03_DECISIONS.md). This run makes no GitHub writes, so anything the command would file as an issue is recorded in this bundle instead.

## Step 0: pre-flight
This addon's row of the roster loop: `AuraMaster  2026-12-09-v1.130.0  base v1.129.0  vendored-before v1.129.0@c14d5a1  ok`. The newest single-tag bundle states the right base, so no base correction is owed.

## Step 2: the library
- `git -C ../LibKa0s tag --sort=-v:refname | head -1`: `v1.130.1`, commit `0fb3ee3e`. `git -C ../LibKa0s ls-remote --tags origin v1.130.1` lists it (tag object `871239e8`), so the tag is pushed and this is a re-vendor, not a refresh.
- Payload: `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools | tar -x -C <scratch>/new`. `<scratch>/new/tools/prune-icons.lua` is present.

## 3a. Claimed version
- `grep -n '[Bb]undles' CLAUDE.md`: `36:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `c14d5a1` (*LG: Re-vendor LibKa0s v1.130.0*), whose `CLAUDE.md` names v1.130.0. `git log --format='%h %s' c14d5a1..HEAD -- CLAUDE.md` lists nothing. The two agree.
- Cross-check against the claimed tag: `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit | tar -x -C <scratch>/claimed`, then `diff -rq <scratch>/claimed/testkit tests/_kit` prints nothing, and `diff -rq <scratch>/claimed/LibKa0s libs/LibKa0s` prints only `Only in <scratch>/claimed/LibKa0s/media/icons` lines (the undeclared icons) and `Only in <scratch>/claimed/LibKa0s/media/sounds: callout` (no `LibKa0s sounds:` line, so no voice pack ships). Base: **v1.130.0**.
- `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1`: 4 commits (`97540632` the v1.130.0 merge, `67f4cb8f` kit revision 74, `8fbfb952` the release, `0fb3ee3e` its release record).
- `git -C ../LibKa0s diff --stat v1.130.0 v1.130.1`: 22 files changed, 35436 insertions, 46 deletions. Nothing under `LibKa0s/` changed. The payload-side files are `testkit/README.md`, `testkit/framework.lua` and `testkit/run-automated-tests.sh`; the rest is the library's own docs, tests and release bundle `docs/automated-tests/20261210-011810/`.

## 3b. Actual version
`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` agrees with v1.130.0 on every file (`Options` 41, `WIDGETS_MINOR` 48, `FLOW_MINOR` 4, `COMPOSE_MINOR` 22, `MASTER_MINOR` 2, and so on). The line and the bytes agree.

## 3c. Per-file minor delta
The loop over `git -C ../LibKa0s show v1.130.1:LibKa0s/LibKa0s.xml` printed `same` for all 113 files. No minor moved, no file is new and no file was removed. No cross-major skew. The CHANGELOG block agrees: "every file at its v1.130.0 minor, and the test kit at revision **74**. No payload file changes, no major is new, and no `NEEDS_*` floor rises" (LibKa0s `CHANGELOG.md` at v1.130.1, `## v1.130.1 — 2026-12-10`).

## 3d. Both diffs (before the copy)
- `diff -rq <scratch>/new/LibKa0s libs/LibKa0s`, with the `Only in <scratch>/new/LibKa0s/media/icons` and `media/sounds` lines set aside, prints nothing. The library payload is unchanged.
- `diff -rq <scratch>/new/testkit tests/_kit` and `diff -r --strip-trailing-cr` list the same three files: `README.md`, `framework.lua` and `run-automated-tests.sh`. Content and bytes agree, so nothing differs only in line endings. There is no `Only in tests/_kit` line.

## 3e. Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs --exclude-dir=tests` names 15 majors: Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Skin, Slash and Widgets. That is the same set as at v1.130.0. No major moved in this range, so the intersection with 3c is empty.

## 3f. Kit revision
`grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua`: 74 and 73. The pairing rule (LibKa0s v1.9.0+ with kit revision 11+) holds, and the two payloads move together in one commit. No suite here pins `KIT_VERSION` or a `MODULES` minor (`grep -rnE 'KIT_VERSION|Kit\.VERSION|MODULES' tests --include='*.lua' | grep -v _kit/` prints nothing), so nothing re-pins.

Kit 74 changes the automated-test runner only: `run-automated-tests.sh`'s perf suite used to count and table a scenario row only when it had exactly five fields (`NF==5`). It now also takes rows with more than five fields when every field from the third on is a number (LibKa0s `docs/api/testkit/version-74-docs.md`, *What changed*; `version-73-docs.md` at v1.130.1, *Moving to revision 74*). This addon's `tests/perf.lua:357` prints five columns (`scenario iters ms/iter api/iter bytes/iter`), so its perf record renders byte for byte as before.

## 3g. Contract delta
No major moved a minor (3c), so no consumed module's API document has a new version to read. The kit's document moved 73 -> 74. Diffing the two, nothing changed under any surface the addon calls: no public member moved and no suite was added, removed or renamed (version 74, the paragraph under the header table). `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` prints nothing. **Blockers: none.**

## 3h. Unrecorded vendored tags
The audit's listing, run from the store's horizon `2026-09-12` and including the `CLAUDE.md` provenance rolls, finds 74 vendored tags, and every one has a bundle. Nothing to write.

## 3i. The icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md`: `37:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, settings, volume-high.`, the next non-blank line after the provenance line. Decided: the line stays as it is, because nothing in this range draws or asks for a new icon. The shipped sets (Open Iconic, Phosphor) do not change, so the README credits stay too. The owner's in-client smoke is still the backstop for a name the host forgot to declare: a pruned icon resolves to a path and draws blank, and hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`).

## 3j. Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_optionssetup.lua:496-497` opens `info.tga`, which is declared. `tests/test_vendor_sync.lua:10` is a comment. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.

## After the copy
The copy ran as Step 4 says (`cp -r <scratch>/new/LibKa0s/. libs/LibKa0s/`, `cp -r <scratch>/new/testkit/. tests/_kit/`). Before the prune, all four diffs (content and bytes, both payloads) printed nothing in either direction. The reverse `diff -rq libs/LibKa0s <scratch>/new/LibKa0s` printed nothing too, so no file removed upstream survives here. `lua <scratch>/new/tools/prune-icons.lua .` then cut `media/icons/` back to the 13 declared icons and removed the 362 voice files (`sounds none (no LibKa0s sounds: line)`). A second run printed `13 icon(s) declared; kept 16 file(s), removed 0`. The 16 files are the 13 icons plus the sets' credit and license files. After the prune, the only differences from the extract are the `Only in <scratch>/new/LibKa0s/media/icons…` and `media/sounds…` lines.

`CLAUDE.md:36` rolled from v1.130.0 to v1.130.1. `CLAUDE.md:37` (the icon declaration) is unchanged. `DEPENDENCIES.md:107`, the clone-and-verify line, now names v1.130.1. The README carries no provenance line, so none was removed.

### Blockers
None. The gate ran green on the first try (05_SUMMARY.md).
