# 05 Summary: LibKa0s v1.130.1 -> v1.131.0

Written 2026-12-10 by the AuraMaster re-vendor on `feat/2026-12-10-perf-findings` (PF-RV-AM). Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s`, run non-interactively; the run's brief decided (03_DECISIONS.md).

## The copy (the `PF-RV-AM:` commit)
- Base v1.130.1, from the `CLAUDE.md` provenance line, cross-checked against the last payload commit `392eea5` (01_DELTA.md, 3a). Step 0 printed `ok`, so no base correction is owed. 3h found every vendored tag recorded, so no span bundle is owed.
- Both payloads copied whole from `git -C ../LibKa0s archive v1.131.0` (commit `1eb4f011`, a local tag not yet pushed). Before the prune, every content and byte diff printed nothing. Nothing removed upstream survived.
- Per-file minors: TooltipBlock 2 -> 3, OptionsSkinPicker 12 -> 13, OptionsSkinPickerQueue 2 -> 3, Perf 17 -> 18; every other file unchanged. Kit revision 74 on both sides.
- `prune-icons.lua` kept the 13 declared icons and removed the 362 voice files again (no `LibKa0s sounds:` line). The `LibKa0s icons:` line and the README credits are unchanged. No provenance split, no README provenance line, no dead stub mirror.
- `CLAUDE.md:36` and `DEPENDENCIES.md:107` now name v1.131.0.

## Blockers
None. OptionsSkinPicker 13 calls the host's `get` once more on every player close; `NS.SkinChoice` always answers a skin (the stored one, else `Skin:DefaultSkin()`), so the new settle writes nothing here.

## Delivered for free (class A)
- Perf 18: an empty capture's report says `(no bucket fired)` under the bucket header.
- Skin picker close default: a new profile whose picker is closed with no choice wears and stores WoW Forever on Forever and Ka0s Default on Retail. This addon already did that through its profile default; two new cases in `tests/test_skin_picker.lua` (close control, Escape) now pin it under both kit profiles.

## Adopted
Nothing as a candidate.

## Declined
TooltipBlock (including v1.131.0's `perfParent`): not consumed, premise unchanged. No GitHub issue filed (this run makes no GitHub writes); none would be owed.

## Skipped or unreached
None.

## Gate (before the commit)
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 243 files.
- `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2664 passed, 0 failed, 1 skipped, 2665 total. `tests/test_vendor_sync.lua` compares both payloads against v1.131.0 and passes.
- `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2663 passed, 0 failed, 2 skipped, 2665 total.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
- The 1500-line cap holds (largest non-vendored file 1404 lines). `docs/test-cases.md` (2664) and the README badge (2664/2664) gain the two new cases.

## Smoke owed
- On a new AuraMaster profile, close the first-run skin picker with its close control (or Escape) without picking: the HUD wears Ka0s Default on Retail and WoW Forever on Forever, and `/am skin` shows that skin as the current one.
- An in-game `/am perf` capture with no bucket fired prints `(no bucket fired)` under the bucket header.
