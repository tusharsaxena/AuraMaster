# 05 Summary: LibKa0s v1.131.1 -> v1.132.0

Written 2026-12-14 by the branch's independent review (AM-REV) on `feat/2026-12-13-issue-batch`. Steps 1 and 2 of `04_EXECUTION_PLAN.md` landed as `RV-AM` and `RV-AM + LK-FP`. Step 3 was interrupted by a reboot before it was committed; the review finished it (see below). The run's brief decided everything (03_DECISIONS.md).

## The copy (the `RV-AM:` commit)
- Both payloads match `git -C ../LibKa0s archive v1.132.0` (commit `0c70eaf4`, a local tag not yet pushed), apart from the declared icon prune (13 icons, the same set as on `master`) and the voice files, which are pruned as before.
- `CLAUDE.md:36` and `DEPENDENCIES.md:107` name v1.132.0. The `LibKa0s icons:` line is unchanged.

## Delivered for free (class A)
- Perf 19's `client:` line, and kit revision 75's real-name guard.

## Adopted
- B1, `W.FramePick` (LK-FP): `modules/FramePicker.lua` is an adapter over the library's picker, with owner `AuraMaster`, edge token `am.pick` and the two hint lines in this addon's words. `Compat.GetMouseFocus` is retired. The review scoped `FP.Stop` and `FP.IsActive` to this addon's own pick, because the overlay is shared by every Ka0s addon on the newest minor.
- B2, LibKa0s#138: not applicable, because test mode draws no unit name. A kit-75 case pins that.

## LibKa0s#135 rows (step 3)
- S-3: the Filters page's three subsection headings come from `subgroup` on the situation, unit-filter and zone rows (and on Hide enchants, under Spell categories).
- S-4: the "Needs <label>." tooltip tails go on the spark rows, on the text tabs' Font blocks (Bars and Icons) and on the glow rows. Spark width dims while Show spark is off.
- Smoke: FILT-68, STYLE-33, TEXT-39.

## Declined
- B3 (Fold) and B4 (muted tab). See 03_DECISIONS.md.

## Gate (after the review)
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 243 files.
- `lua tests/run.lua`: 2665 passed, 0 failed, 1 skipped, 2666 total.
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`: 2664 passed, 0 failed, 2 skipped, 2666 total.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
