# 05 — Execution plan: Ka0s Aura Master (2026-12-31)

Each step names the deviation it closes. The green gate in `CLAUDE.md` runs after every step. A commit that
closes a deviation starts its subject with the ID, because `releasing-§2.B17` reads that. This plan replaces
the one of 2026-12-30; the questions already ruled keep their IDs.

## Sprint 1 — the disabled state

- [ ] **1.1 (AM-57).** Write the failing cases in `tests/test_disabled.lua`: a disable, and a `perf` hold, with
  test mode on; a disable with a tab preview up; a disable while combat holds a restore.
- [ ] **1.2 (AM-57).** End the preview, then test mode, in `core/LifecycleSetup.lua`'s stand-down. The cases go
  green.
- [ ] **1.3 (AM-53).** Write the failing cases: with the addon disabled, a Presets pick and *Pick a frame...* each
  print one refusal line, write nothing and start nothing.
- [ ] **1.4 (AM-53).** Add the shared refusal helper. Use it in the Test mode row, `settings/GeneralPresets.lua`
  and `settings/Layout.lua`. The cases go green.
- [ ] **1.5 (AM-55).** Add the failing case: open the preset picker, disable, and compare the registration set by
  name.
- [ ] **1.6 (AM-52).** Subscribe the picker on show and unregister it on both hide paths. The case goes green.
- [ ] **1.7 (AM-57, AM-53).** Add the smoke rows, on Retail and on WoW Forever, with a blank `Result:`.

## Sprint 2 — documents

- [ ] **2.1 (AM-25).** Move `## Event Subscriptions` to `docs/data-flow.md`. Leave a summary and one link.
- [ ] **2.2 (AM-57).** Add the two new stand-down acts to the table in `docs/data-flow.md`.

## Sprint 3 — the watch list

- [ ] **3.1 (AM-42).** Rewrite the eleven `Disposition` cells to *Tracked: AM-42*, with an owner and a trigger.
- [ ] **3.2 (AM-42).** Split `settings/Schema.lua` (AMS-14), with `tests/settings_pin.lua` unchanged, or track it
  with the eleven.

## Not in this plan

- The settings and debug rulings of 2026-12-31, which the chain's own steps carry out.
- The five Forever probes in `docs/forever-probes.md` and the unmarked smoke rows are the owner's to run.
- Merging standard v2.154.0 and pushing the LibKa0s v1.151.0 and v1.151.1 tags, both before this addon's release.
