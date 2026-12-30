# 05 — Execution plan: Ka0s Aura Master (2026-12-30)

Each step names the deviation it closes. The green gate in `CLAUDE.md` runs after every step. A commit that
closes a deviation starts its subject with the ID, because `releasing-§2.B17` reads that.

## Sprint 1 — the disabled state

- [ ] **1.1 (AM-53).** Write the failing cases: with the addon disabled, a Presets pick and *Pick a frame...*
  each print one refusal line, write nothing and start nothing.
- [ ] **1.2 (AM-53).** Add the shared refusal helper. Use it in the Test mode row,
  `settings/GeneralPresets.lua` and `settings/Layout.lua`. The cases go green.
- [ ] **1.3 (AM-55).** Add the failing case to `tests/test_disabled.lua`: open the preset picker, disable, and
  compare the registration set by name.
- [ ] **1.4 (AM-52).** Subscribe the picker on show and unregister it on both hide paths. The case goes green.
- [ ] **1.5 (AM-53).** Add a smoke row for each control, on Retail and on WoW Forever, with a blank `Result:`.

## Sprint 2 — documents

- [ ] **2.1 (AM-54).** Correct `DEPENDENCIES.md:115` and `docs/settings-panel.md:152`.
- [ ] **2.2 (AM-25).** Move `## Event Subscriptions` to `docs/data-flow.md`. Leave a summary and one link.

## Sprint 3 — the watch list

- [ ] **3.1 (AM-42).** The owner rules: split or track, for the eleven *Accepted* files.
- [ ] **3.2 (AM-42).** Split `settings/Schema.lua` (AMS-14), with `tests/settings_pin.lua` unchanged.
- [ ] **3.3 (AM-42).** Rewrite the ruled `Disposition` cells to point at AM-42, with an owner and a trigger, before
  the next release run.

## Not in this plan

- The five Forever probes in `docs/forever-probes.md` and the unmarked smoke rows are the owner's to run.
- The first settings run (`/dev-copilot:wow-settings`) takes the two review items in `01_CURRENT_STATE.md`.
