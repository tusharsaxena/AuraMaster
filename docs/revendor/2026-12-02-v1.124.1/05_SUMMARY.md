# 05 Summary: LibKa0s v1.124.0 -> v1.124.1

Written 2026-12-02 by RV1241-AM (Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`). Steps 0 to 4 and 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive.

## The copy
- Both payloads copied whole from `git -C ../LibKa0s archive v1.124.1` (2189d2e0). Before the prune, `diff -r --strip-trailing-cr` and `diff -rq` (bytes) against the extract printed nothing for `libs/LibKa0s` and `tests/_kit`.
- `lua <scratch>/tools/prune-icons.lua .` kept the 13 declared icons and removed every voice pack (`sounds none (no LibKa0s sounds: line)`). After the prune the only difference from the extract is `Only in <scratch>/new/LibKa0s/media/...`. Nothing removed upstream survived.
- Eight files moved, nothing else: WidgetsDragPlace 1 -> 2, Feed 3 -> 4, FeedModel 5 -> 6, FeedRow 4 -> 5, FeedRowFit 1 -> 2, FeedInput 2 -> 3, FeedPreview 1 -> 2, Callout 6 -> 7. Kit revision stays 68.
- `CLAUDE.md:36` rolled to v1.124.1; the `LibKa0s icons:` line under it is unchanged, and so are the README credits.
- `DEPENDENCIES.md:102`, the clone-and-verify line, rolled to v1.124.1.

## Blockers
None (01_DELTA.md, 3g): no member, field or default changed, and this addon's `WidgetsDragPlace >= 1` floor (`modules/Anchors.lua:700`) holds.

## Candidates
None. The release adds no surface, so there is nothing to adopt; `02_CANDIDATES.md`, `03_DECISIONS.md` and `04_EXECUTION_PLAN.md` are not written.

## Gate
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 239 files.
- `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2618 passed, 0 failed, 1 skipped, 2619 total.
- `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2617 passed, 0 failed, 2 skipped, 2619 total.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
- The 1500-line cap holds (the kit's `test_layout_cap` passes). Totals are unchanged, so `docs/test-cases.md` and the README badge stay.

## Smoke owed
The fix is for this addon's case: a new profile with a preset picked, then `/am unlock`, on a container anchored to a secret frame, must raise nothing. The owner runs it in the client.
