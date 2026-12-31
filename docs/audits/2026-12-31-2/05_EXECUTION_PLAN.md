# 05 — Execution plan: Ka0s Aura Master (2026-12-31, second run)

Each step names the deviation it closes. The green gate in `CLAUDE.md` runs after every step. A commit that closes a
deviation starts its subject with the ID, because `releasing-§2.B17` reads that. This plan replaces the first one of
2026-12-31. AM-57 is already ruled and keeps its ID.

## Sprint 1 — the disabled state

- [ ] **1.1 (AM-57, MUST, Medium).** Write the failing cases in `tests/test_disabled.lua`: a disable, and a `perf` hold, with test
  mode on; a disable with a tab preview up; a disable while combat holds a restore.
- [ ] **1.2 (AM-57).** End the preview, then test mode, in `core/LifecycleSetup.lua`'s stand-down. The cases go green.
- [ ] **1.3 (AM-57).** Add the smoke rows, on Retail and on WoW Forever, with a blank `Result:`, and the new act in
  `docs/data-flow.md`'s stand-down table.

## Sprint 2 — the frame budgets

- [ ] **2.1 (AM-58, MUST, Low).** Find what `pickerHide` allocates and which six widgets `filtersTabSituations` gained. Fix what
  is the addon's own.
- [ ] **2.2 (AM-58).** Re-pin what is left, measured on both kit profiles plus about 2%, with the reason. `tests/perf.lua`
  exits 0.

## Sprint 3 — the watch list

- [ ] **3.1 (AM-59, no rule failed, Info).** Move the preview snapshot out of `modules/ContainerManager.lua`, or set a new trigger
  with its reason. Update the row's figure either way.

## Not in this plan

- The two rulings the chain's `settings` and `fixes` steps still hold from other steps.
- The five Forever probes in `docs/forever-probes.md` and the unmarked smoke rows are the owner's to run.
- Pushing the LibKa0s v1.152.0 tag, before this addon's release.
