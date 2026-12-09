# 05 Summary: LibKa0s v1.130.0 -> v1.130.1

Written 2026-12-10 by the AuraMaster re-vendor on `feat/2026-12-10-side-findings`. Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s`, run non-interactively; the run lead decided on the owner's behalf (03_DECISIONS.md).

## The copy (the `SF-RV:` re-vendor commit)
- The base was v1.130.0, taken from the `CLAUDE.md` provenance line and cross-checked against the last payload commit `c14d5a1` (01_DELTA.md, 3a). Step 0 printed `ok` for this addon, so no base correction is owed. 3h found every vendored tag recorded, so no span bundle is owed.
- Both payloads were copied whole from `git -C ../LibKa0s archive v1.130.1` (`0fb3ee3e`, pushed). Before the prune, every content and byte diff printed nothing in both directions. Nothing removed upstream survived.
- Per-file minors: none moved, in all 113 files of `LibKa0s.xml`. Kit revision went 73 -> 74, and only `README.md`, `framework.lua` and `run-automated-tests.sh` changed under `tests/_kit/`. No suite pins the kit revision or a minor.
- `prune-icons.lua` kept the 13 declared icons (16 files with the credit and license files). It removed every other catalog icon from the fresh copy: the rest of Open Iconic, every Phosphor icon but `ph:question`, and all of Game-icons. It also removed the 362 voice files (no `LibKa0s sounds:` line). The `LibKa0s icons:` line is unchanged and so are the README credits (Open Iconic, Phosphor). There was no provenance split, no README provenance line and no dead stub mirror.
- `CLAUDE.md:36` now names v1.130.1, and so does `DEPENDENCIES.md:107` (the clone-and-verify line).

## Blockers
None (3g: no consumed major moved; the kit adds no member).

## Delivered for free (class A)
Kit 74's automated-test runner now counts and tables perf rows wider than five columns. This addon prints five (`tests/perf.lua:357`), so its record is unchanged byte for byte.

## Adopted
Nothing. There is no new library surface.

## Declined
Nothing. No GitHub issue was filed and none is owed; this run makes no GitHub writes in any case.

## Skipped or unreached
None.

## Gate (before the commit)
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 243 files.
- `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2662 passed, 0 failed, 1 skipped, 2663 total. `tests/test_vendor_sync.lua` compares both payloads against v1.130.1 and passes.
- `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2661 passed, 0 failed, 2 skipped, 2663 total.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
- The 1500-line cap holds (the `layoutcap` cases). The case count did not move, so `docs/test-cases.md` and the README badge (2662/2662) stay as they are.

## Smoke owed
None. No payload file changed, so nothing differs in the client.
