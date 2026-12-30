# AuraMaster: release checklist, 2026-12-31 (check, standard v2.153.1)

Last release: 2.2.0-release (2026-12-26), 17 commits since. HEAD c6914dd on feat/2026-12-30-pre-release.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | block | `git status --porcelain` lists 8 modified docs, left uncommitted by the docs step (list below); the attempt file is modified too and is not dirt. After `git fetch`, `git rev-list --count HEAD..origin/master` printed 0 |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:36 v1.150.0; newest tag at the remote v1.150.0. The byte-identity half rests on the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | All three places present; both quirks stamps 2.153.1, the current version |
| releasing-§2.B4 | Four-suite battery | block | No `docs/automated-tests/` bundle names 2.3.0; the newest, 20261226-134232, is for 2.2.0. Quick gate `not evaluated`: the tree is dirty, so a run says nothing about HEAD. Earlier steps today reported one red Python test (below) |
| releasing-§2.B5 | Interface numbers current | pass | AuraMaster.toc `120107, 16001`, the shape for retail+forever. Retail 120107 equals `retail=120107`, passed by the chain and not confirmed by the owner; Forever 16001 is in the table of clients-§1. README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, both stamped 2.153.1 |
| releasing-§2.B7 | Clean load on each client | block | INSTALL-12 (docs/smoke-tests.md:150), result at :156: Retail and Forever both passed on 2026-12-25, before the last tag of 2026-12-26, so this build has not been loaded on either |
| releasing-§2.B8 | No smoke debt since the tag | block | 3 checks new since the tag; FADE-14 (docs/smoke-tests.md:4067) has a blank Result |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/AuraMaster --state open --label bug` with `severity:critical`, then `severity:high`: both empty, exit 0 |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | `schema.changed` false: 25 steps at the tag and at HEAD (core/Database.lua:611); no migration file changed. The new key `general.toolScale` is additive |
| releasing-§2.B11 | Changed hot paths have a capture | n/a | No hot path changed; diffs read from 2.2.0-release (below) |
| releasing-§2.B12 | Version named everywhere | owed | After the bump |
| releasing-§2.B13 | No doc drift outside the README | block | 12 findings at HEAD, fixed in the working tree but not committed, and 2 that wait for the owner (below) |
| releasing-§2.B14 | CurseForge page matches the repo | owed | After the bump (`/dev-copilot:wow-update-curseforge-project apply`). docs/curseforge.json is at HEAD; the TOC carries project 1698345 |
| releasing-§2.B15 | Test and sim data re-looked at | block | No release bundle for 2.3.0, so no `ANALYSIS.md` holds the re-look. The re-look itself is done: docs/test-sim/2026-12-30/03_FIX_LIST.md, no open P1 row |
| releasing-§2.B16 | README passes the README check | block | One finding: README.md:22-25, a third description paragraph where documentation-§1 item 3 allows one or two. Everything else passes: 279 lines; counter 0 lead, 232, 202, 95, 160, 227, 141, 227, 29 configuration line (README.md:179), 1313 total; Tests badge 2738 equals docs/test-cases.md |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-30/ (standard v2.153.1): every MUST row is graded Low. The one Medium row, AM-53, fails a SHOULD |
| releasing-§2.B18 | The log can explain a bug | block | docs/debug-coverage/2026-12-30/ still covers the tree (`holds`, exit 0). Six blocking rows open, DC-1 to DC-6, none ruled (below) |
| releasing-§2.W1 | Older smoke debt | warn | 89 older checks not cleared: 85 blank, 2 failed, 2 no-result-line (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | No medium or low bug; 9 enhancements: #1 #9 #12 #13 #14 #26 #28 #31 #32. #7 (medium) is open with neither label |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest screenshot commit 2026-12-27; 347de52 (2026-12-28) added a row to General > Window. Nothing a container draws changed. Showcase: captured at 7210eae (2026-12-12), 24 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false: 38 packaged files changed |
| releasing-§2.W5 | Seed lists checked against the current build | warn | `retail.py status`: CURRENT 12.1.7.71586; `forever.py status`: CURRENT 1.60.1.71619. Both are only frozen: 12 candidates are unruled, so the shipped lists still rest on 12.1.5.70783 and 1.60.1.70938 |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 5: AM-52 (picker subscriptions survive a disable), AM-55 (its test gap), AM-42 (watch-list files), AM-25 (Event Subscriptions section too long), AM-54 (two stale facts; the fix is not committed) |
| releasing-§2.W7 | Noise and small gaps in the debug output | warn | 10 open rows: 7 missing, 3 noise (below). Measured: 347 lines in a normal session, 0 in a steady state, 113 in the report |

## Uncommitted files (B1)

- DEPENDENCIES.md
- docs/ARCHITECTURE.md
- docs/automated-tests/README.md
- docs/common-tasks.md
- docs/data-flow.md
- docs/module-map.md
- docs/performance.md
- docs/settings-panel.md

The attempt file holds two questions the docs step added, and AM-54 is gone from it, because that step fixed both of its
facts. It is left as found, for the commit that carries those fixes.

## The commit gate (B4)

Not run here. The docs step of this chain ran it today with its edits in the tree: Retail 2738 and WoW Forever 2737 passed, 0 failed;
luacheck 0 warnings, 0 errors; `tools/spell-research` 457 passed, 1 failed, `test_retail.py`
`test_the_newest_bundle_is_fully_ruled`. That test stays red until the eight `SEED:retail` questions are answered and recorded.
The battery also waits for the six blocking `DEBUG` questions.

## Smoke checks new since the tag (B8)

- FADE-12 (docs/smoke-tests.md:4051, new since tag): cleared 2026-12-29
- FADE-13 (docs/smoke-tests.md:4061, new since tag): cleared 2026-12-29
- FADE-14 (docs/smoke-tests.md:4067, new since tag): blank

## Changed files read for hot paths (B11)

- The addon's own: `core/CoreSetup.lua` and `defaults/Profile.lua` (a comment and one default), `settings/Bars.lua`,
  `settings/General.lua` and `settings/Text.lua` (rows and their words). No handler.
- Vendored `libs/LibKa0s/`: the diff adds no `OnUpdate`, timer or event registration. `OptionsSkinPicker.lua` has an `OnUpdate`,
  and its change is only where the window is placed. The four `SetScript` lines added are chart hovers.
  `TooltipBlockRoles.lua` adds tooltip helpers, and nothing in `core/`, `modules/`, `settings/` or `defaults/` uses that major, or
  the charts, verdict or stepper index files.

## Doc drift at HEAD (B13)

Found by the docs step's sync at this same HEAD; each cited line was read again here.

- `DEPENDENCIES.md:115`: the check command names LibKa0s v1.145.0; CLAUDE.md:36 vendors v1.150.0 (also audit row AM-54)
- `docs/settings-panel.md:152`: General is said to have 31 rows; it has 32 (also AM-54)
- `docs/settings-panel.md:15`: the General row leaves out the tool window size
- `docs/module-map.md:97`: `defaults/CastToAura.lua` is said to come from build 12.1.0.69875; it is 12.1.5.70783
- `docs/module-map.md:86`: the migration row stops short of steps v16 to v22
- `docs/module-map.md:87`: the preset restack row leaves out step v25
- `docs/common-tasks.md:224`: sends the reader to a Slash Commands table that is in `docs/slash-dispatch.md`, not `docs/ARCHITECTURE.md`
- `docs/common-tasks.md:273`: says the next schema step is 13; the last one is 25
- `docs/data-flow.md:306`: the stand-down table leaves out the skin picker, the preset picker and the test mode fill
- `docs/performance.md:169`: the stand-down list leaves out the same three
- `docs/automated-tests/README.md:53`: lint is given as a bare `luacheck .`, and the tests row (:54) names one client profile
- `docs/ARCHITECTURE.md:351`: names the retired command `/dev-copilot:wow-settings-rework`

Waiting for the owner:

- `core/Constants.lua:23`: `C.FONT_MONO_NAME` is defined and never read (`DEAD:core/Constants.lua:C.FONT_MONO_NAME`)
- `docs/test-cases.md:3060`: the prose exclusion count is stale (19 of 305 files) (`DOCS:generated:docs/test-cases.md`)

Noted, and not counted: three comments sit over the wrong function (`modules/Preview.lua:57`, `modules/Preview.lua:476`,
`core/LifecycleSetup.lua:112`), as the test and sim re-look reported.

## The README finding (B16)

README.md:13-25 is three paragraphs before the supported-clients sentence. The text is the one released with 2.2.0, and the
2026-12-26 record passed it; this run reads the rule as written. The fix is to fold the third paragraph into the first two, or
to move what it says to *How the containers work*.

## Debug rows that block (B18)

- DC-1 `modules/Anchors.lua:42`: unsafe: a debug key is built with logging off
- DC-2 `core/AuraMaster.lua:350`: unsafe: values turned to text before the debug check
- DC-3 `modules/ContainerManager.lua:487`: missing: why a container is hidden
- DC-4 `core/Database.lua:674`: missing: a failed settings migration
- DC-5 `modules/Container.lua:435`: missing: a refused weapon enchant slot
- DC-6 `modules/Presets.lua:54`: missing: a refused or half-failed preset

## Debug rows that do not block (W7)

- DC-7 `settings/Schema.lua:633`: missing
- DC-8 `modules/Anchors.lua:327`: missing
- DC-9 `modules/Diagnostics.lua:374`: missing
- DC-10 `settings/PresetPicker.lua:853`: missing
- DC-11 `settings/Slash.lua:213`: missing
- DC-12 `modules/Presets.lua:302`: missing
- DC-13 `modules/ContainerManager.lua:751`: noise
- DC-14 `core/Database.lua:368`: noise
- DC-15 `modules/ContainerManager.lua:434`: noise
- DC-16 `docs/debug.md:365`: missing

Four more rows are LibKa0s's to fix and are questions in the attempt file.

## Older smoke checks not cleared (W1)

Lines are in docs/smoke-tests.md; the state is blank unless said.

- **Install, load and upgrade** (2): INSTALL-2 :73, INSTALL-11 :144
- **Slash commands** (1): SLASH-5a :179
- **Settings panel and launcher** (1): PANEL-28 :369
- **Containers** (3): CONT-28 :864, CONT-29 :879, CONT-30 :892
- **Layout** (1): LAYOUT-39 :1768
- **Drag to attach** (1): DRAG-19 :2009
- **Bars and icons style** (1): STYLE-31 :2231
- **Text style** (3): TEXT-6 :2277, TEXT-37 :2283, TEXT-38 :2288
- **Skins** (15): SKIN-35 :2963 (failed), SKIN-36 :2967 (failed), SKIN-46 :3043, SKIN-47 :3050, SKIN-48 :3058, SKIN-49 :3067, SKIN-50 :3077, SKIN-51 :3084, SKIN-52 :3093, SKIN-53 :3100, SKIN-55 :3124 (no-result-line), SKIN-56 :3126 (no-result-line), SKIN-57 :3128, SKIN-58 :3135, SKIN-59 :3142
- **Presets** (45): PRESETS-1 :3186, PRESETS-2 :3202, PRESETS-3 :3221, PRESETS-4 :3229, PRESETS-5 :3235, PRESETS-6 :3244, PRESETS-9 :3278, PRESETS-10 :3290, PRESETS-11 :3296, PRESETS-12 :3301, PRESETS-13 :3305, PRESETS-14 :3313, PRESETS-15 :3318, PRESETS-17 :3338, PRESETS-18 :3344, PRESETS-19 :3351, PRESETS-20 :3365, PRESETS-21 :3381, PRESETS-22 :3389, PRESETS-24 :3409, PRESETS-26 :3426, PRESETS-27 :3435, PRESETS-28 :3448, PRESETS-29 :3468, PRESETS-31 :3495, PRESETS-32 :3517, PRESETS-33 :3529, PRESETS-34 :3538, PRESETS-36 :3569, PRESETS-37 :3583, PRESETS-38 :3594, PRESETS-39 :3611, PRESETS-40 :3621, PRESETS-41 :3637, PRESETS-42 :3645, PRESETS-43 :3665, PRESETS-45 :3688, PRESETS-46 :3704, PRESETS-47 :3721, PRESETS-48 :3736, PRESETS-49 :3751, PRESETS-50 :3768, PRESETS-51 :3774, PRESETS-53 :3795, PRESETS-54 :3804
- **WoW Forever** (15): FOREVER-1 :3837, FOREVER-2 :3841, FOREVER-3 :3849, FOREVER-4 :3855, FOREVER-5 :3862, FOREVER-6 :3872, FOREVER-7 :3878, FOREVER-8 :3882, FOREVER-9 :3887, FOREVER-10 :3892, FOREVER-11 :3902, FOREVER-12 :3912, FOREVER-13 :3918, FOREVER-14 :3923, FOREVER-15 :3930
- **Icons** (1): GLYPH-1 :4355
