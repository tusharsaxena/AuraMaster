# AuraMaster: version proposal, 2026-12-26

- Base: 2.1.0 (TOC `## Version:` at 2.1.0-release)
- Proposed: **2.2.0** (minor), the version the bump 866ec0d "Release 2.2.0" wrote, on the owner's ruling below. The owner confirmed it.
- Helper's proposal: minor 2.2.0, set by a486815 "README: Usage in feature sub-sections (documentation-§1 item 5)"
- Flags (default keys removed): none

## The owner's ruling

The owner ruled 2.2.0 for every addon on 2026-12-26, after the first bumps were pushed and synced: "for all of the addons, make them a minor version increase - so they should all be on 2.2.0 now" (Ka0sAddonsCommonTasks/docs/2026-12-26-RELEASE/00_PLAN.md, *Later rulings*). AuraMaster had been bumped to 2.1.1 (1b5dce0) and was re-versioned to 2.2.0 (866ec0d: the TOC, `NS.version`, docs/module-map.md, docs/debug.md, tests/test_setups.lua, and the same Version History row retitled). No `2.1.1-release` tag was ever created.

## releasing-§3 read from the diffs

Read from the diffs alone, the level is patch (2.1.1):

- 44c0c7d "IR-R-AuraMaster: icon art cropped 0.08 through the library": patch (look tweak, no new control)
- 0294086 "IR-R-AuraMaster: #160: the Filters section keeps its tabs": patch (fix/perf)
- 8853b0d "PL-R-AuraMaster: STEP + PARTIAL + DEBOUNCE preset write: one registry change, picker loading state": patch (perf)
- fe50577 "PRR2-LK: re-vendor LibKa0s v1.142.0": patch (re-vendor)
- ecdd430 (README wording, patch); 74f3758, 2dbe3c2, 1828e2a, 318d26b (docs only, none); 14532d7 (CCN refactor, behavior unchanged: none); 1b5dce0 and 866ec0d (the bumps: version strings, the row, the release bundles: none)
- The helper's minor comes from a486815 "README: Usage in feature sub-sections", which adds no player surface. No settings row or slash verb added (Slash.lua unchanged; new strings are "Filling the preview...", the Spell categories "Show %d more" page button and its tooltip, perf pagination); defaults/ changes only drop the other client's seed tables.

The release takes the owner's 2.2.0, the level the helper's own heuristic also proposes.

## Every commit since 2.1.0-release, as the helper ranked it

- 866ec0d288 Release 2.2.0 — helper: patch (player files changed, nothing new named)
- 318d26bcb2 REL: pre-release record after the bump and the CurseForge sync — helper: none (touches only paths .pkgmeta ignores)
- 1b5dce06fd Release 2.1.1 — helper: patch (player files changed, nothing new named)
- 14532d786f REL: complexity: four functions back under CCN 15 for the 2.1.1 release gate — helper: patch (player files changed, nothing new named)
- 1828e2a378 REL: doc drift (B13): Documentation map names the pre-release record — helper: none (touches only paths .pkgmeta ignores)
- 2dbe3c2398 TS3: test/sim re-look 2026-12-26 (bundle and rulings) — helper: none (touches only paths .pkgmeta ignores)
- 74f3758a90 REL: quirks catalogs restamped to standard v2.142.0 (releasing-§2.B3, B6) — helper: none (touches only paths .pkgmeta ignores)
- ecdd430b3c REL: release blocker fixes (README names /am config) — helper: patch (reads as a fix, re-vendor or wording change)
- 012c5288bc README: review fixes on the Usage restructure — helper: patch (reads as a fix, re-vendor or wording change)
- a4868154c9 README: Usage in feature sub-sections (documentation-§1 item 5) — helper: minor (reads as something new a player can use)
- 0a81955266 SD-FIN-10: verify fixes (both handles light up on attach, container fade-in on re-enable) — helper: patch (reads as a fix, re-vendor or wording change)
- 3575af4f70 SD-FIN-10: README review (minimap button, Empty preset, Hide Blizzard debuffs, Layout rows) — helper: patch (player files changed, nothing new named)
- 67990fd15b SD-FIN-10: sync docs with the code (Stepper in the library table, smoke sign-off record) — helper: none (touches only paths .pkgmeta ignores)
- 4f21dab595 SMR-06: quirks catalog stamp spelled v2.140.1 (one v) — helper: none (touches only paths .pkgmeta ignores)
- 0359625cb9 SMR-06: standard reference v2.140.1 (quirks catalogs refreshed) — helper: none (touches only paths .pkgmeta ignores)
- 23135a1193 PRR3-SMOKE: owner reported pass on the checks new since 2.1.0; the release load check (releasing-§2.B7) passed on Retail and WoW Forever — helper: none (touches only paths .pkgmeta ignores)
- 8fff3ce414 PRR3-STD: standard reference v2.139.0 (quirks catalog stamps) — helper: none (touches only paths .pkgmeta ignores)
- 71bd3d63f4 PRR2-DOC: vendored-tag citations to v1.142.0 (verify follow-up) — helper: none (touches only paths .pkgmeta ignores)
- 76fdb22360 PRR2-DOC: module map rows for seven suites, perf comment names real Preview constants — helper: none (touches only paths .pkgmeta ignores)
- fe50577f92 PRR2-LK: re-vendor LibKa0s v1.142.0 — helper: patch (reads as a fix, re-vendor or wording change)
- 804b0d076f PRR-SMOKE: dual-client load check row (blank Results) — helper: none (touches only paths .pkgmeta ignores)
- ebd4a8e0ff PRR-DOC: sync docs after the re-vendors — helper: none (touches only paths .pkgmeta ignores)
- e0314b3266 PRR-STD: standard reference v2.138.0 — helper: none (touches only paths .pkgmeta ignores)
- 80065084c1 PRR-LK: re-vendor LibKa0s v1.141.0 — helper: none (touches only paths .pkgmeta ignores)
- ec45e141e0 LN-RV2-AuraMaster: re-vendor LibKa0s v1.140.1 — helper: patch (reads as a fix, re-vendor or wording change)
- e1af448e13 LN-RV-AuraMaster: re-vendor LibKa0s v1.140.0 — helper: patch (reads as a fix, re-vendor or wording change)
- 6600484f26 FU-RV2-AuraMaster: re-vendor LibKa0s v1.139.1 — helper: patch (reads as a fix, re-vendor or wording change)
- 262bfa3a24 FU-RV-AuraMaster: re-vendor LibKa0s v1.139.0 — helper: patch (reads as a fix, re-vendor or wording change)
- b190d82f2f IR-FIN: sync docs line citations — helper: none (touches only paths .pkgmeta ignores)
- 5d5a0254e1 IR-R-AuraMaster: review fixes (6 confirmed of 6) — helper: patch (reads as a fix, re-vendor or wording change)
- eb02b34a5b IR-R-AuraMaster: docs and smoke rows — helper: patch (player files changed, nothing new named)
- 0294086ff7 IR-R-AuraMaster: #160: the Filters section keeps its tabs — helper: patch (player files changed, nothing new named)
- 44c0c7d4b8 IR-R-AuraMaster: icon art cropped 0.08 through the library — helper: patch (player files changed, nothing new named)
- 1e064679d6 IR-RV-AuraMaster: standards reference v2.137.0 — helper: none (touches only paths .pkgmeta ignores)
- 4b74cebf9e IR-RV-AuraMaster: re-vendor LibKa0s v1.138.0 — helper: patch (reads as a fix, re-vendor or wording change)
- ff8921d525 PL-R-AuraMaster: review fixes (7 confirmed of 7) — helper: patch (reads as a fix, re-vendor or wording change)
- dab729ce23 PL-R-AuraMaster: docs and smoke rows — helper: patch (player files changed, nothing new named)
- 4c86e9d0bf PL-R-AuraMaster: MEASURE Filters -> Categories and the rail to Bars, pinned at today's figures — helper: none (touches only paths .pkgmeta ignores)
- 3b63320c45 PL-R-AuraMaster: dead client data: only the running client's seed tables stay reachable — helper: patch (player files changed, nothing new named)
- aa20bd69a2 PL-R-AuraMaster: CACHE + VIRT Spell categories: one claim index a draw, the list a page at a time — helper: patch (player files changed, nothing new named)
- 8df5b6d68b PL-R-AuraMaster: STEP + GC apply pass: an all-container apply four containers a frame — helper: patch (player files changed, nothing new named)
- 8853b0db74 PL-R-AuraMaster: STEP + PARTIAL + DEBOUNCE preset write: one registry change, picker loading state — helper: patch (player files changed, nothing new named)
- 8b50a7a96d PL-R-AuraMaster: IDLE placeholder warm: pools built in steps after the world entry — helper: patch (player files changed, nothing new named)
- 1d613d40d0 PL-R-AuraMaster: STEP test-mode fill: placeholders dressed in slices through LibKa0s-Stepper — helper: patch (player files changed, nothing new named)
- 283cd273c4 PL-R-AuraMaster: frame-budget scenarios — helper: none (touches only paths .pkgmeta ignores)
- d3779b40d8 PL-RV-AuraMaster: standards reference v2.136.0 — helper: none (touches only paths .pkgmeta ignores)
- 4dd10aa7c4 PL-RV-AuraMaster: re-vendor LibKa0s v1.137.0 — helper: patch (reads as a fix, re-vendor or wording change)
