# 05 Summary: LibKa0s v1.129.0 -> v1.130.0

Written 2026-12-09 by the AuraMaster re-vendor of the 2026-12-09 addon polish (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, milestone P4). Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive under the run lead's rulings (03_DECISIONS.md).

## The copy (`c14d5a1`)
- Base v1.129.0, from the `CLAUDE.md` provenance line, cross-checked against the last payload commit `8161703` (01_DELTA.md, 3a). Step 0 printed `ok` for every roster row, so no base correction is owed. No span bundle is owed either (3h: every vendored tag has a bundle).
- Both payloads were copied whole from `git -C ../LibKa0s archive v1.130.0` (`b59690cd`, pushed). Before the prune, `diff -r --strip-trailing-cr` and `diff -r` (bytes) against the extract printed nothing for `libs/LibKa0s` and `tests/_kit`. Nothing removed upstream survived.
- Per-file minors: `Options.lua` 40 -> 41, `OptionsWidgets.lua` 47 -> 48, `OptionsFlow.lua` 3 -> 4, `OptionsHeader.lua` 1 -> 2, `OptionsCompose.lua` 21 -> 22, `OptionsComposeMaster.lua` 1 -> 2, `Callout.lua` 7 -> 8, `WaypointArrow.lua` 3 -> 4, `Sim.lua` 7 -> 8, `SimPanel.lua` 12 -> 13, `SimPanelRender.lua` 5 -> 6. `Schema.lua` and `SimTimeline.lua` changed comments only. Kit revision 72 -> 73. No file is new or removed, and no suite pinned a moved minor or the kit revision.
- `lua <scratch>/tools/prune-icons.lua .` kept the 13 declared icons; `sounds none (no LibKa0s sounds: line)`, 362 voice files removed from the fresh copy. The `LibKa0s icons:` line under the provenance line is unchanged, and so are the README credits (Open Iconic, Phosphor). No provenance split, no README provenance line, no dead stub mirror (`__releaseChrome`: none).
- `CLAUDE.md:36` rolled to v1.130.0, and `DEPENDENCIES.md`'s clone-and-verify line names v1.130.0.

## Blockers (resolved in `c14d5a1`)
- **OptionsFlow 4's stray-row report** (LG-09; Options document v41, line 20) fired on two pages. `settings/Layout.lua` drew the *Growth* heading itself and handed the flow engine growth rows stripped of their subgroup, and `settings/Text.lua` passed Time format the same way. In-game each open of those tabs would have raised a Lua error report. Layout now draws the heading through a heading-only copy (as Text already did), and both keep the subgroup. The rendering is unchanged. A new walk suite, `tests/test_pages_stray_rows.lua`, records the report over every General tab and every Containers section for a bars, an icons and a text container, and it was red on both rows before the fix.
- **The surface-parity case** read `RefuseInCombat is missing` on the degraded Options stub. That is the stub mirroring an addition, settled with an inert member that answers `false`.

## Delivered for free (class A)
Reset all settings ends test mode through the composer's own `default = false` (the host's equal patch then retired in `b1c0ae1`). The *From skin*, *Use the skin's font* and *Use the skin's texture* tooltips now name *the General page > Skin*. The prose gate skips `docs/test-sim/` and `docs/settings-rework/`. Kit 73's secret installers are opt-in.

## Adopted
- **C1, `O.RefuseInCombat`** (G-37): `5e0ce08`. Six settings-page confirmations now refuse on their press and their accept through the library: Delete container, the attach question, Delete this category, Forget unreadable categories, Reset all settings, and the Presets tab's Apply preset. Two of them had printed their own sentence, and four had no refusal at all. The slash verbs keep their own rules. Smoke COMBAT-8.
- **C3, the Master controls extras leave with the hollow composer** (G-35, options-ui-§1 v2.129.0): `bf35379`.
- **C2, the Test mode row's default from the composer** (G-11): `b1c0ae1`.
- **C4, the Documentation map names `docs/settings-rework/`** (G-23): `ee22d3a`.

## Declined
- C5, OptionsCompose `needs`: not now. It would leave the hand-written rows in the same subsections without a tail, so it belongs in one wording pass. Side-findings row S-4 in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/AuraMaster.md`.
- C6, `O.Section{ parent }`, and C7, `O.PageHeader{ layout }`: no site here.
- Sim, Callout and WaypointArrow (whole-module): settled, none consumed.
- G-08, G-28 and G-32 carry no code change. Their doc follow-ups belong to the standards re-vendor of v2.129.0.

No GitHub issue was filed: this run makes no GitHub writes (the run's `00_PLAN.md`).

## Skipped or unreached
None.

## Gate (at `ee22d3a`, and before each commit)
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 243 files (242 at `c14d5a1`). `.luacheckrc` leaves `settings/` inside the checked set, so the seam files are linted.
- `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2661 passed, 0 failed, 1 skipped, 2662 total.
- `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2660 passed, 0 failed, 2 skipped, 2662 total.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
- The 1500-line cap holds (`layoutcap` cases). `docs/test-cases.md` and the README badge were regenerated in each commit that moved the count (2651 -> 2654 -> 2660 -> 2661).

## Smoke owed
COMBAT-8 (the settings confirmations refused in combat), on Retail and WoW Forever; its `Result:` line is blank for the owner. Worth a look in the same pass, with no row of its own: the Layout *Position and growth* and Text *General* tabs after the stray-row fix, where the *Growth* and *Text template* headings should sit where they did and opening either tab should raise no error report.
