# 02 Candidates: LibKa0s v1.130.0 -> v1.130.1

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` (4 commits), the `## v1.130.1 — 2026-12-10` block of LibKa0s `CHANGELOG.md`, and the `Since` markers in `docs/api/` for every major whose minor moved. No major moved (01_DELTA.md, 3c), so the only API document that changed is the kit's, `docs/api/testkit/version-74-docs.md`. It adds no member: "no public member moves", per the paragraph under its header table.

## Class A: reached the addon on the re-vendor alone (delivered, not offered)
- **Kit 74's perf-row reader** (CHANGELOG v1.130.1, *The runner reads perf rows wider than five columns*; `version-74-docs.md`, *What changed*). `tests/_kit/run-automated-tests.sh` now counts and tables a scenario row with more than five numeric columns. This addon's `tests/perf.lua:357` prints five columns, so its `RESULTS.md` `## Perf` table and its `suites.perf.scenarios` count come out byte for byte as before. If a sixth column is ever added, it will be recorded without any change to the runner.

## Class B: host change required
None. The release adds no descriptor field, public surface, row type or seam.

## Class C: whole-module adoption
None is new in this range. Everything the payload carries that this addon does not look up (Callout, Charts, Export, Feed, ForeverDB, Glow, IconBrowser, Item, Recipes, Role, Sim, Toast, Tooltip, TooltipBlock, Verdict, WaypointArrow) was already present at v1.130.0. Sim, Callout and WaypointArrow were recorded as settled in `docs/revendor/2026-12-09-v1.130.0/03_DECISIONS.md`. v1.130.1 moves no minor in any of them and adds no surface to any, so nothing new is offered and no earlier decision's premise has changed.

## Blockers (3g)
None.

**Candidates to interview: none.**
