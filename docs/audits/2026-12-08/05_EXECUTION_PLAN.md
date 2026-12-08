# 05 — Execution plan: Ka0s Aura Master (2026-12-08)

The ordered hand-off to the remediation engagement. Each step names the deviation IDs it closes. The
green gate runs after every step:

- `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`;
- the same run under `KA0S_KIT_CLIENT=forever`;
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`.

Adoption declines are recorded in the docs, never as new issues.

## Sprint 1 — the player-reachable fix (AM-41, AM-47)

- [ ] **1.1 (AM-47).** Extend step 6 of `tests/test_disabled.lua`. Fire each `R_on` entry through
  `mocks.__fireUnconditional`, assert at least 1 handler reached per event, then assert zero writes,
  prints and shows. Add the `-- red under:` comment. Expect green; if it goes red, a stood-down handler
  body writes, and that is a new finding to fix before 1.2.
- [ ] **1.2 (AM-41).** Add a failing step-4 case: arm the skin-notice combat retry, `disable`, and assert
  no armed timer and no `db.global.skinNotice` write after `__fireTimers()`.
- [ ] **1.3 (AM-41).** In `core/SkinSetup.lua`, move the notice retry onto `C_Timer.NewTimer` with a kept
  handle. In `core/AuraMaster.lua:137`, do the same for the two-second picker offer. Publish
  `NS.CancelSkinOffers()` and call it from the Lifecycle `standDown`. Case 1.2 goes green.
- [ ] **1.4 (AM-41).** Grep the load list for `C_Timer.After`. Expect only the two zero-delay next-frame
  sites (`settings/OptionsSetup.lua`, `modules/FramePicker.lua`).

## Sprint 2 — the docs sweep (AM-25, AM-44, AM-45, AM-46, AM-43)

- [ ] **2.1 (AM-25).** Move `### Presets` and `### Per-client features` whole into `docs/module-map.md`,
  leaving the summary and one link.
- [ ] **2.2 (AM-25).** Move the slash table and the disabled-surface paragraph into
  `docs/slash-dispatch.md`, leaving the summary and one link. Re-measure every mandated section (none
  over ~60) and the file (near 400).
- [ ] **2.3 (AM-44).** Write `docs/forever-probes.md`, with entries FOREVER-6 to -10 and `Result:` lines
  left empty for the owner. Cite it from `docs/forever-quirks.md`'s own section.
- [ ] **2.4 (AM-45, AM-44).** Fix the map:
  - move `known-limitations.md` to `### Conditional` (Present);
  - add `taint.md` (Not applicable);
  - add `forever-probes.md` (Present).
- [ ] **2.5 (AM-46).** Name `pytest` in `DEPENDENCIES.md` and `docs/testing.md`, or drop it from
  `CLAUDE.md`'s commit gate (the owner chooses).
- [ ] **2.6 (AM-43).** Date, enumerate or rule-ify each undated tree count (E-10 and E-16).
- [ ] **2.7.** Run `tests/test_docs.lua` through the full suite. Fix any citation the moves broke.

## Sprint 3 — the release record (AM-31, AM-42)

- [ ] **3.1 (AM-31).** Refactor the two warned test bodies with named helpers, never a body dump (#52).
  Re-run `--suite complexity --no-bundle` and confirm 0 warnings.
- [ ] **3.2 (AM-31, AM-42).** Cut a sighted four-suite run. Rule each band entry: `settings/Schema.lua`
  gets a fix or a register row, and `defaults/Presets.lua` needs a first disposition. Leave no
  disposition citing a missing register row.

## No action

- [ ] **AM-48.** History from today. The next spec/plan pair follows `specs/<date>-<topic>-design.md`
  and `plans/<date>-<topic>.md`. Rename nothing.

## Order constraints

- **1.1 runs before 1.3**, so the strengthened step 6 is already in place when the timers change.
- **Sprint 2 runs before 3.2**, so the release bundle snapshots the corrected docs.
- **2.3 runs before 2.4**, because the map row must point at a file that exists.
