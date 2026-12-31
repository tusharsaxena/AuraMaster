# AuraMaster: release checklist, 2027-01-01 (check, standard v2.154.0)

Last release: 2.2.0-release (2026-12-26), 59 commits since. HEAD 6ee950a on feat/2026-12-30-pre-release.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `branch.dirty` empty; after `git fetch` (exit 0), `git rev-list --count HEAD..origin/master` printed 0. The branch has no upstream |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:36 v1.152.0; newest tag at the remote v1.152.0. The gate (B4) covers byte identity |
| releasing-§2.B3 | Standard reference current | pass | All three places present; both quirks stamps 2.154.0, the current version |
| releasing-§2.B4 | Four-suite battery | pass | docs/automated-tests/20270101-035054, release 2.3.0, sha bf0df85, clean tree: lint 0/0 in 256 files, tests 2788 passed and 1 skipped, perf 14 scenarios with 76/76 budgets, complexity 0 warnings (highest CCN 15). `holds --step tests --version 2.3.0`: holds, exit 0. Quick gate at 6ee950a green (below) |
| releasing-§2.B5 | Interface numbers current | pass | AuraMaster.toc `120107, 16001`, the shape for retail+forever. Retail equals `retail=120107` and Forever `forever=16001`, both passed by the chain and not confirmed by the owner; 16001 is also in the table of clients-§1. README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, both stamped 2.154.0 |
| releasing-§2.B7 | Loaded on every client | block | INSTALL-12 (docs/smoke-tests.md:150, result at :156): Retail and Forever both passed on 2026-12-25, before the tag of 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | block | 23 checks new since the tag, 3 cleared, 20 with a blank Result (below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --state open --label bug` with `severity:critical`, then `severity:high`: both empty, exit 0 |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | `schema.changed` is null, so the diff was read: 25 steps at the tag and at HEAD in core/Database.lua and core/Database_Migrations.lua, and the changes there are logging. The new keys `general.toolScale` and `filter.visibility` are additive and backfilled |
| releasing-§2.B11 | Changed hot paths have a capture | n/a | Judged from the diffs: no hot path changed (below) |
| releasing-§2.B12 | Version named everywhere | owed | After the bump. TOC and the top README Version History row still say 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | block | One finding: docs/module-map.md:70 says "The 26 client-API shims"; core/Compat.lua has 29 (below) |
| releasing-§2.B14 | CurseForge page matches the repo | owed | After the bump (`/dev-copilot:wow-update-curseforge-project apply`). docs/curseforge.json is at HEAD; the TOC carries project 1698345 |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20270101-035054/ANALYSIS.md, *Preview and simulation data*: Current. docs/test-sim/2026-12-31-2 has no open P1 or P2 row |
| releasing-§2.B16 | README passes the README check | pass | 283 lines; Usage 1373 words over seven sub-sections (232, 202, 95, 160, 240, 173, 242) and the 29-word configuration line at README.md:182, inside the caps of 300 lines and 1500 words. Sections, badges, tables, links, placeholders and slash parity have no finding |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31-3 (standard v2.154.0): no MUST row. Its one row, AM-59, is Info and closed by bf0df85 |
| releasing-§2.B18 | The log can explain a bug | pass | docs/debug-coverage/2026-12-31-2: nothing to fix, no open row. `holds --step debug`: holds, exit 0 |
| releasing-§2.W1 | Older smoke debt | warn | 89 older checks not cleared (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | No medium or low bug; 9 enhancements: #1 #9 #12 #13 #14 #26 #28 #31 #32. #7 (medium) is open with neither label |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest screenshot commit 2026-12-27; settings pages changed after it in 347de52, 0e28227, baf1dfd and 7534711. Nothing a container draws changed. Showcase: captured at 7210eae (2026-12-12), 41 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false: 72 packaged files changed |
| releasing-§2.W5 | Seed lists checked against the current build | pass | `retail.py status`: CURRENT 12.1.7.71586 (2026-12-30-retail). `forever.py status`: CURRENT 1.60.1.71619 (2026-12-30-forever). Rulings applied in 3a11397 |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | None in docs/audits/2026-12-31-3 |
| releasing-§2.W7 | Noise and small gaps in the debug output | pass | No open row. The four library findings (L-1 to L-4) are with LibKa0s. Measured: 263 lines in a normal session, 0 in a steady state, 115 in the report |

## The quick gate (B4)

Run at 6ee950a on 2027-01-01, every command exit 0. The parallel runs used four jobs, not `auto`.

| Command | Result |
|---|---|
| `lua tests/run.lua` | 2788 passed, 0 failed, 1 skipped |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2787 passed, 0 failed, 2 skipped |
| `lua tests/run.lua --jobs 4` | 2788 passed, 0 failed, 1 skipped |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 4` | 2787 passed, 0 failed, 2 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 256 files |
| `python3 -m pytest -q tools/spell-research` | 458 passed |

## Smoke checks since the tag (B8)

- INSTALL-13 (docs/smoke-tests.md:158), blank: the schema file split loads. New since the tag.
- STATE-6 (docs/smoke-tests.md:495), blank: settings that start something, while disabled. New since the tag.
- STATE-7 (docs/smoke-tests.md:504), blank: disabling ends test mode. New since the tag.
- STATE-8 (docs/smoke-tests.md:511), blank: disabling ends a Presets tab preview. New since the tag.
- DIAG-24 (docs/smoke-tests.md:735), blank: a container that cannot attach says what it waits for. New since the tag.
- DIAG-25 (docs/smoke-tests.md:742), blank: what shows, and why not. New since the tag.
- DIAG-26 (docs/smoke-tests.md:752), blank: a preset is one log line, and combat says what waits. New since the tag.
- DIAG-27 (docs/smoke-tests.md:760), blank: a setting and a refused word name what they mean. New since the tag.
- DIAG-28 (docs/smoke-tests.md:767), blank: the settings upgrade is in the login's log. New since the tag.
- FILT-71 (docs/smoke-tests.md:1555), blank: Container visibility. New since the tag.
- SETLAYOUT-11 (docs/smoke-tests.md:2737), blank: every row says its default. New since the tag.
- SETLAYOUT-12 (docs/smoke-tests.md:2745), blank: Use the skin's color says what wins. New since the tag.
- SETLAYOUT-13 (docs/smoke-tests.md:2751), blank: a text's rows gray with its Show. New since the tag.
- SETLAYOUT-14 (docs/smoke-tests.md:2756), blank: Layout's Mouse and Label rows. New since the tag.
- SETLAYOUT-15 (docs/smoke-tests.md:2762), blank: bar and icon names. New since the tag.
- SETLAYOUT-16 (docs/smoke-tests.md:2768), blank: the Pandemic tabs. New since the tag.
- SETLAYOUT-17 (docs/smoke-tests.md:2773), blank: swipe and effect names. New since the tag.
- SETLAYOUT-18 (docs/smoke-tests.md:2779), blank: the name label's font rows and the glow's skin color. New since the tag.
- FOREVER-11 (docs/smoke-tests.md:4028), blank: a gated category is absent (WoW Forever only). Its opening line changed since the tag.
- FADE-14 (docs/smoke-tests.md:4195), blank: Tool window scale names its four windows. New since the tag.

Cleared: STYLE-3 (:2132), FADE-12 (:4179), FADE-13 (:4189).

## Hot paths (B11)

The newest capture, docs/perf-analysis/20261210-115611, is older than the tag, so any changed hot path would need a new one.
The diffs from 2.2.0-release show none:

- `modules/EmptyWatch.lua` and `modules/TimedSpells.lua`, which hold the `UNIT_AURA` handlers, did not change.
- The visibility check in `modules/Container.lua` compares one more string (`filter.visibility`). It runs when combat starts or
  ends and on a unit swap, not per aura.
- `traceVisible` in `modules/ContainerManager.lua` returns at once while logging is off.
- The `OnUpdate` in `modules/Anchors_Snap.lua` runs only during a drag and did not change.
- The LibKa0s re-vendors added no `OnUpdate`, event registration or ticker.

This is a reading of the code, not a measurement.

## Doc drift (B13)

- docs/module-map.md:70: the `core/Compat.lua` row says 26 shims. The command in docs/compat-layer.md counts 29, and
  docs/compat-layer.md:3 and docs/ARCHITECTURE.md:302 say 29. The fix is that one number, through `/dev-copilot:sync-docs`.

`holds --step docs` also names docs/forever-quirks.md and docs/midnight-quirks.md as changed since the last sync (307fd1f). Only
their version stamps changed (450e078). docs/test-cases.md matches `lua tests/run.lua --list`. The 27 verbs of
docs/slash-dispatch.md match `NS.COMMANDS`.

## Older smoke debt (W1)

89 checks, lines in docs/smoke-tests.md. SKIN-35 and SKIN-36 are failed and SKIN-55 and SKIN-56 have no Result line; the
rest are blank. FADE-11 passed on 2026-12-17, but its steps were rewritten on 2026-12-31 and its Result cleared. Its opening line
did not change, so releasing-§2 counts it here and not under B8.

- Install, slash and panel (4): INSTALL-2 :73, INSTALL-11 :144, SLASH-5a :186, PANEL-28 :376
- Containers, layout, drag and style (9): CONT-28 :933, CONT-29 :948, CONT-30 :961, LAYOUT-39 :1845, DRAG-19 :2086, STYLE-31 :2308, TEXT-6 :2354, TEXT-37 :2360, TEXT-38 :2365
- Skins (15): SKIN-35 :3089, SKIN-36 :3093, SKIN-46 :3169, SKIN-47 :3176, SKIN-48 :3184, SKIN-49 :3193, SKIN-50 :3203, SKIN-51 :3210, SKIN-52 :3219, SKIN-53 :3226, SKIN-55 :3250, SKIN-56 :3252, SKIN-57 :3254, SKIN-58 :3261, SKIN-59 :3268
- Presets (45): PRESETS-1 :3312, PRESETS-2 :3328, PRESETS-3 :3347, PRESETS-4 :3355, PRESETS-5 :3361, PRESETS-6 :3370, PRESETS-9 :3404, PRESETS-10 :3416, PRESETS-11 :3422, PRESETS-12 :3427, PRESETS-13 :3431, PRESETS-14 :3439, PRESETS-15 :3444, PRESETS-17 :3464, PRESETS-18 :3470, PRESETS-19 :3477, PRESETS-20 :3491, PRESETS-21 :3507, PRESETS-22 :3515, PRESETS-24 :3535, PRESETS-26 :3552, PRESETS-27 :3561, PRESETS-28 :3574, PRESETS-29 :3594, PRESETS-31 :3621, PRESETS-32 :3643, PRESETS-33 :3655, PRESETS-34 :3664, PRESETS-36 :3695, PRESETS-37 :3709, PRESETS-38 :3720, PRESETS-39 :3737, PRESETS-40 :3747, PRESETS-41 :3763, PRESETS-42 :3771, PRESETS-43 :3791, PRESETS-45 :3814, PRESETS-46 :3830, PRESETS-47 :3847, PRESETS-48 :3862, PRESETS-49 :3877, PRESETS-50 :3894, PRESETS-51 :3900, PRESETS-53 :3921, PRESETS-54 :3930
- WoW Forever (14): FOREVER-1 :3963, FOREVER-2 :3967, FOREVER-3 :3975, FOREVER-4 :3981, FOREVER-5 :3988, FOREVER-6 :3998, FOREVER-7 :4004, FOREVER-8 :4008, FOREVER-9 :4013, FOREVER-10 :4018, FOREVER-12 :4038, FOREVER-13 :4044, FOREVER-14 :4049, FOREVER-15 :4056
- Fades and the help glyph (2): FADE-11 :4170, GLYPH-1 :4505
