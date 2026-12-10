Delta: LibKa0s v1.130.1 -> v1.131.0

Written 2026-12-10 by the AuraMaster re-vendor on `feat/2026-12-10-perf-findings` (item PF-RV-AM of Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`), before the copy. Steps 0 to 7 of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.14.0), run non-interactively: no owner was present, so the run's brief decided (03_DECISIONS.md). This run makes no GitHub writes, so anything the command would file as an issue is recorded in this bundle instead.

## Step 0: pre-flight
This addon's row: `AuraMaster  2026-12-10-v1.130.1  base v1.130.0  vendored-before v1.130.0@392eea5  ok`. The newest single-tag bundle states the right base, so no base correction is owed.

## Step 2: the library
- `git -C ../LibKa0s rev-parse v1.131.0`: tag object `503b26c7`, commit `1eb4f011` (*PF-LK-03: v1.131.0's release record*). `git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints nothing: the tag is local, cut on the run branch and pushed only at the run's finalize. The provenance line names v1.130.1, not v1.131.0, so this is a re-vendor, not a refresh. If the tag moves before it is pushed, the refresh is a `06_REFRESH_<n>.md` in this folder.
- Payload: `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools | tar -x -C <scratch>/new`. `<scratch>/new/tools/prune-icons.lua` is present.

## 3a. Claimed version
- `grep -n '[Bb]undles' CLAUDE.md`: `36:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `392eea5` (*SF-RV: Re-vendor LibKa0s v1.130.1*), whose `CLAUDE.md` names v1.130.1. The two agree.
- Cross-check: `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit | tar -x -C <scratch>/claimed`; `diff -rq <scratch>/claimed/testkit tests/_kit` prints nothing, and `diff -rq <scratch>/claimed/LibKa0s libs/LibKa0s` prints only `Only in <scratch>/claimed/LibKa0s/media/icons` lines (the undeclared icons) and `Only in <scratch>/claimed/LibKa0s/media/sounds: callout` (no `LibKa0s sounds:` line). Base: **v1.130.1**.
- `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0`: 8 commits (`86dfe54f` the v1.130.1 merge, `247cee3e` PF-LK-01, `075790de` PF-LK-02, `75db4188` PF-LK-04, `889da520` and `7b1687f1` review fixes, `034cfdcb` the release, `1eb4f011` its record).
- `git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s testkit`: 4 files, 113 insertions, 38 deletions: `OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua`, `TooltipBlock.lua`. Nothing under `testkit/`.

## 3b. Actual version
The vendored minors agree with v1.130.1 on every file. The line and the bytes agree.

## 3c. Per-file minor delta
The loop over `git -C ../LibKa0s show v1.131.0:LibKa0s/LibKa0s.xml` prints a change for four files and `same` for the rest:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | `MINOR` 2 | 3 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR` 12 | 13 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR` 2 | 3 |
| `Perf.lua` | `MINOR` 17 | 18 |

No file is new and none was removed. No cross-major skew.

## 3d. Both diffs (before the copy)
The library payload differs in exactly the four files above (content and bytes agree, so nothing is a line-ending disagreement). `tests/_kit` is identical to the tag. There is no `Only in libs/LibKa0s` or `Only in tests/_kit` line.

## 3e. Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs --exclude-dir=tests` names the same 15 majors as at v1.130.1: Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Skin, Slash and Widgets. Intersection with 3c: **Options** (OptionsSkinPicker, OptionsSkinPickerQueue) and **Perf**. TooltipBlock moved but this addon does not look it up.

## 3f. Kit revision
`grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua`: 74 and 74. The pairing rule holds and both payloads still move together in one commit. `grep -rnE 'KIT_VERSION|MODULES\.(Perf|TooltipBlock|OptionsSkin)' tests --include='*.lua' | grep -v _kit/` prints nothing, so nothing re-pins.

## 3g. Contract delta
- **Perf 17 -> 18** (`docs/api/Perf/version-18.1.1.14-docs.md`; CHANGELOG v1.131.0, *An empty bucket table says so*): `P.FormatReport` adds one line, `(no bucket fired)`, under the bucket header when a record has no buckets. No member, argument or record field moves. This addon supplies no member to Perf that the library calls back.
- **OptionsSkinPicker 12 -> 13, OptionsSkinPickerQueue 2 -> 3** (`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`; CHANGELOG v1.131.0, *A skin picker closed with no choice leaves the client's default skin*): every player close now calls `spec.get` once more and, when it answers no skin, applies `Skin:DefaultSkin()` and writes it through `spec.set` before `onClose`. This addon's host-supplied members are `get = NS.SkinChoice` and `set = NS.WriteSkinChoice` (`core/SkinSetup.lua`, `NS.SkinPickerSpec`). `NS.SkinChoice` always answers a skin: the stored `skin.skin`, else `NS.DEFAULT_SKIN`, which is `Skin:DefaultSkin()` read at load (`core/SkinSetup.lua:114`, `:265-268`), and the profile default stores the same (pinned by `tests/test_clients.lua`, *a fresh profile wears the default skin*). The new settle therefore finds a skin and writes nothing: the call site moved, but the member's answer already meets the new contract.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` prints nothing.

**Blockers: none.**

## 3h. Unrecorded vendored tags
The last run (`2026-12-10-v1.130.1`) found every vendored tag from the horizon `2026-09-12` recorded. The only re-vendor since is `392eea5` (v1.130.1), and it has its bundle. Nothing to write.

## 3i. The icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md`: `37:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, settings, volume-high.`, the next non-blank line after the provenance line. Decided: unchanged, because nothing in this range draws a new icon. The README credits (Open Iconic, Phosphor) stay. The owner's in-client smoke stays the backstop for a name the host forgot to declare (hand lists have drifted before: KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`).

## 3j. Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: as at v1.130.1, only declared names. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.

## After the copy
The copy ran as Step 4 says (`cp -r <scratch>/new/LibKa0s/. libs/LibKa0s/`, `cp -r <scratch>/new/testkit/. tests/_kit/`). Before the prune, the content diffs of both payloads printed nothing, and `diff -rq` printed nothing either. `lua <scratch>/new/tools/prune-icons.lua .` then cut `media/icons/` back to the declared icons and removed the voice files again (no `LibKa0s sounds:` line). After the prune, the only differences from the extract are the `Only in <scratch>/new/LibKa0s/media/icons…` and `media/sounds…` lines.

`CLAUDE.md:36` rolled from v1.130.1 to v1.131.0; `CLAUDE.md:37` is unchanged. `DEPENDENCIES.md:107`, the clone-and-verify line, now names v1.131.0. The README carries no provenance line.

### Blockers
None.
