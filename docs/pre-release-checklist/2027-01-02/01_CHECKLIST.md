# AuraMaster: release checklist, 2027-01-02

HEAD 98c1d4ec on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show 916af6d1^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both 98c1d4ec after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: CLAUDE.md:36 v1.152.0; newest tag at the remote v1.152.0. The gate (B4) covers byte identity |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: All three places present; both quirks stamps 2.154.0, the current version |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (916af6d1, the same tree as HEAD): Total: 0 warnings / 0 errors in 256 files; 2788 passed, 0 failed, 1 skipped, 2789 total (4 shards); 2787 passed, 0 failed, 2 skipped, 2789 total (4 shards). The battery docs/automated-tests/20270101-035054 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface numbers current | pass | carried from the ready record of 2027-01-02: AuraMaster.toc `120107, 16001`, the shape for retail+forever. Retail equals `retail=120107` and Forever `forever=16001`, both passed by the chain and not confirmed by the owner; 16001 is also in the table of clients-§1. README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: docs/midnight-quirks.md and docs/forever-quirks.md present, both stamped 2.154.0 |
| releasing-§2.B7 | Loaded on every client | pass | carried from the ready record of 2027-01-02: INSTALL-12 (docs/smoke-tests.md:150, result at :156): Retail and Forever each `owner reported pass (2027-01-01)`, after the tag of 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | pass | carried from the ready record of 2027-01-02: 23 checks new since the tag, all cleared (below); `smoke.blocking` is empty |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/AuraMaster --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | carried from the ready record of 2027-01-02: `schema.changed` is null, so the diff was read: 25 steps at the tag and at HEAD in core/Database.lua and core/Database_Migrations.lua, and the changes there are logging. The new keys `general.toolScale` and `filter.visibility` are additive and backfilled |
| releasing-§2.B11 | Changed hot paths have a capture | n/a | carried from the ready record of 2027-01-02: Judged from the diffs: no hot path changed (below) |
| releasing-§2.B12 | Version named everywhere | pass | `AuraMaster.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/Namespace.lua:11` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 6 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches the repo | pass | The live project, read on authors.curseforge.com after the last save, against master at 98c1d4ec: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | carried from the ready record of 2027-01-02: docs/automated-tests/20270101-035054/ANALYSIS.md, *Preview and simulation data*: Current. docs/test-sim/2026-12-31-2 has no open P1 or P2 row |
| releasing-§2.B16 | README passes the README check | pass | carried from the ready record of 2027-01-02: No finding. README.md has not changed since the last record. 283 lines, Usage 1373 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | carried from the ready record of 2027-01-02: docs/audits/2026-12-31-3 (standard v2.154.0): no MUST row. Its one row, AM-59, is Info and closed by bf0df85 |
| releasing-§2.B18 | The log can explain a bug | pass | carried from the ready record of 2027-01-02: docs/debug-coverage/2026-12-31-2: nothing to fix, no open row. `holds --step debug`: holds, exit 0 |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 89 older checks not cleared (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | carried from the ready record of 2027-01-02: No medium or low bug; 9 enhancements: #1 #9 #12 #13 #14 #26 #28 #31 #32. #7 (medium) is open with neither label |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: Newest screenshot commit 2026-12-27; settings pages changed after it in 347de52, 0e28227, baf1dfd and 7534711. Nothing a container draws changed. Showcase: captured at 7210eae (2026-12-12), 41 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: `pkgmeta.nothing_for_players` false: 72 packaged files changed |
| releasing-§2.W5 | Seed lists checked against the current build | pass | carried from the ready record of 2027-01-02: `retail.py status`: CURRENT 12.1.7.71586 (2026-12-30-retail). `forever.py status`: CURRENT 1.60.1.71619 (2026-12-30-forever). Rulings applied in 3a11397 |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | carried from the ready record of 2027-01-02: None in docs/audits/2026-12-31-3 |
| releasing-§2.W7 | Noise and small gaps in the debug output | pass | carried from the ready record of 2027-01-02: No open row. The four library findings (L-1 to L-4) are with LibKa0s. Measured: 263 lines in a normal session, 0 in a steady state, 115 in the report |

## B13: the files changed since the ready record

- `AuraMaster.toc`
- `README.md`
- `core/Namespace.lua`
- `docs/debug.md`
- `docs/module-map.md`
- `tests/test_setups.lua`
