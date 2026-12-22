Delta: LibKa0s v1.138.0 -> v1.139.0

Written 2026-12-22 by the FU-RV-AuraMaster re-vendor on `feat/2026-12-22-ir-followups` (Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`), non-interactive: the run's spec decides the adoptions. The tag is `v1.139.0` at `d4f23162`, a local tag not yet pushed.

## 3a. Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` -> `CLAUDE.md:36` named v1.138.0.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `4b74ceb` (IR-RV-AuraMaster), whose `CLAUDE.md` names v1.138.0. They agree.
- `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit` diffed against the payload (`diff -rq`): `tests/_kit` matches; `libs/LibKa0s` differs only by the undeclared icons, the pruned voice packs (`media/sounds/callout`) and the seven Forever files (`forever: no`). Base v1.138.0.
- `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0`: 9 commits (FU-LK-VB, FU-LK-POOL, FU-LK-KEEP, FU-LK-163, FU-LK-TIPFONT, FU-LK-REV, FU-LK-REL x3) plus the v1.138.0 merge.
- Step 0 (this addon): newest single-tag bundle `2026-12-22-v1.138.0` states base v1.137.0; the provenance at `4b74ceb^` was v1.137.0: ok. No base correction.

## 3b. Actual version

The minors before the copy matched v1.138.0 (3a's payload diff). No skew.

## 3c. Per-file minor delta (files the tag's `LibKa0s.xml` and `LibKa0sForever.xml` list; only the ones that moved)

| File | v1.138.0 | v1.139.0 |
|---|---|---|
| TooltipBlock.lua | local MAJOR, MINOR = "LibKa0s-TooltipBlock-1.0", 4 | local MAJOR, MINOR = "LibKa0s-TooltipBlock-1.0", 5 |
| TooltipBlockRoles.lua | local ROLES_MINOR = 1 | local ROLES_MINOR = 2 |
| WidgetsReorder.lua | local REORDER_MINOR = 8 | local REORDER_MINOR = 9 |
| WidgetsReorderPool.lua | local POOL_MINOR = 1 | local POOL_MINOR = 2 |
| WidgetsVirtualBand.lua | local BAND_MINOR = 1 | local BAND_MINOR = 2 |
| ExportWindow.lua | local WINDOW_MINOR = 3 | local WINDOW_MINOR = 4 |
| ExportChat.lua | (new) | local CHAT_MINOR = 1 |
| OptionsTabbed.lua | local TABBED_MINOR = 5 | local TABBED_MINOR = 6 |

One file is new: `ExportChat.lua`. No file removed upstream. `git -C ../LibKa0s diff --stat v1.138.0 v1.139.0 -- LibKa0s/media` is empty.

## 3d. Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` and `diff -r` are empty for both payloads, both directions. After the prune the library differs only by the undeclared icons, the voice packs and the seven Forever files.

## 3e. Consumption map

`grep -rhoE 'LibKa0s-[A-Za-z]+-1\.0", true' --include='*.lua' --exclude-dir=libs --exclude-dir=tests`: Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Skin, Slash, Stepper, Widgets. Unchanged. Of the moved majors the addon consumes Options and Widgets; it looks up neither Export nor TooltipBlock.

## 3f. Kit revision

`Kit.VERSION` 81 -> 81 (`tests/_kit/framework.lua:20`): the kit did not move. Both payloads still travel together (the pairing rule).

## 3g. Contract delta and blockers

The v1.139.0 CHANGELOG's "What a consumer owes" lines (re-pins of minors and `MODULES` sets, surface-parity stubs). Against this addon: no suite pins OptionsTabbed, WidgetsReorder, WidgetsReorderPool, WidgetsVirtualBand, ExportWindow or TooltipBlock minors (`grep -rn "TABBED\|REORDER\|ExportWindow\|TooltipBlock\|VirtualBand\|MODULES" --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .` finds only `modules/Anchors.lua:701-702`, a WidgetsDragPlace floor, unmoved).

### Blockers (fixed in the re-vendor commit)

- `tests/test_surface_parity.lua` (parity: the Options stub): the live Options instance gains `KeepOwn` and `KeepDefer` (LibKa0s `OptionsTabbed.lua`, minor 6, `docs/api/Options/version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md`). `settings/OptionsSetup.lua`'s no-op list gains both.

No host-supplied `__Attach*` member: the addon calls none (`grep -rn '__Attach' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .` is empty).

## 3h. Unrecorded vendored tags

As in the v1.138.0 bundle, the listing prints `v1.30.0` only, recorded by the undated `docs/revendor/2026-09-12/` bundle. No span bundle.

## 3i. Declarations

- `LibKa0s icons:` (`CLAUDE.md:37`) kept unchanged: v1.139.0 adds no library-drawn icon and no media change.
- No `LibKa0s sounds:` line (none).
- `LibKa0s forever: no.` (`CLAUDE.md:38`) kept: the prune removes `LibKa0sForever.xml` and its files; the TOC lists `libs\LibKa0s\LibKa0s.xml` only.

## 3j. Tests assuming the whole icon folder

`tests/test_optionssetup.lua:501` opens `info.tga`, a declared icon. No blocker.
