# Notes: gap-triage consumer items and the standards refresh (2026-12-09)

Written 2026-12-09 by the LG consumer pass of the 2026-12-09 addon polish (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/GAPS.md`), on `feat/2026-12-09-addon-polish`, after standard v2.129.0
and LibKa0s v1.130.0. Nothing pushed, no GitHub write. This run's own `docs/test-sim/2026-12-09/`
(every row of the ledger settled, *Finish* written) and `docs/settings-rework/2026-12-09/` (every
ledger step `done`, the proposal frozen from approval) bundles have ended, so they are frozen
(documentation-§3), and this pass records its outcomes here instead.

## Per-item outcome

Every GAPS cluster whose consumer list, member rows or evidence names AuraMaster, plus the *Late
rows* table.

| Gap | Consumer note for this addon | Outcome |
|---|---|---|
| G-03 | Other simulator hosts: no action unless one wants the instance/group waiver | Nothing owed. AuraMaster has no simulator: test mode only, and no `LibKa0s-Sim-1.0` consumer under `core/`, `modules/` or `settings/`. The cluster's host list named it in error. |
| G-08 | No code change. Cite U-05b (b) for the unheaded *Attach to* and *Effect* in `docs/settings-panel.md`; close the D-6 side finding in `02_PROPOSAL.md` | Done. v2.129.0's options-ui-§7 makes *Attach to* a governing row of kind (b), a selector over the *Screen*, *Another container* and *Named frame* subsections. `docs/settings-panel.md`'s Attach to row now says so, and the Enable this container row names kind (a). The `settings/Layout.lua` mode row's comment cites U-05b (b). The two comments that still said only the master switch may lead a tab unheaded (`settings/Containers.lua` and `settings/Layout.lua`'s Placement block) now say the governing row. *Effect* needs no citation: it leads the *Loop* subsection of the Animation tab under that heading (`settings/Text.lua`, `subgroup = L["Loop"]`), so it was never an unheaded row. The proposal is frozen, so its side finding G-1 (01_INVENTORY D-6) stays as written, and this row closes it: resolved upstream in v2.129.0. |
| G-11 | Pick up the fix on re-vendor; check the test-mode set is value-based; add a *Reset all settings ends test mode* case | Done by the re-vendor: C2, `b1c0ae1`. The composer now owns `default = false`, and `tests/test_pages_general.lua` (*combat starting ends test mode, and Reset all settings ends it too*) covers the reset. |
| G-19 | Evidence only: AuraMaster's *TEST* is one of the collection's mode words | Nothing owed. v2.129.0 widens the allowed tag words. The drag-strip TestStrip and the library-absent TEST badge (TS-2) stay as they are. |
| G-23 | Pick up kit 73; name both stores in the Documentation map's out-of-scope sentence | Done by the re-vendor: kit 73 in `c14d5a1`, and C4, `ee22d3a`, added `docs/settings-rework/` beside `docs/test-sim/`. |
| G-28 | Already conforms; the member row closes with the release | Done. v2.129.0's options-ui-§13 lets sentences follow the fixed opening. The Containers tooltip (`settings/Containers.lua:277`) keeps the opening word for word and adds one sentence naming what the General entry resets and that the name is kept, so no code changes. `docs/settings-panel.md` now cites the rule beside the quoted tooltip. The rework's frozen side finding S-4 (gap G-3) closes here. |
| G-32 | Q3 (a) *Bar* already ruled; close gap G-2 as resolved upstream at the standards re-vendor | Done. v2.129.0's options-ui-§13 names a first tab for what it holds, and a rail entry that is itself a status-bar surface opens on **Bar**. options-ui-§16 says the same. The Bars rail entry already opens on Bar. `docs/settings-panel.md` and the `settings/Bars.lua` header now cite the rule. No deviation row is needed. The rework's gap G-2 (frozen `02_PROPOSAL.md`, `APPROVAL.md`) closes here. |
| G-35 | Remove the library-absent fallback of the Master controls extras; re-pin the counts; update the docs | Done by the re-vendor: C3, `bf35379`. `docs/settings-panel.md` and `docs/module-map.md` describe the extras as leaving with the hollow composer (options-ui-§1). The rework's frozen gap G-4 closes here. |
| G-37 | Refuse the delete-container popup in combat through `O.RefuseInCombat`; sweep General, GeneralUserCategories, Layout and PresetPicker | Done by the re-vendor: C1, `5e0ce08`, six confirmations. Smoke COMBAT-8 is owed. |
| G-43 | Evidence only: Spell categories' group-keyed tab with `before` (declined) | Nothing owed. The strip order stays declaration-driven, as the ruling keeps it. |
| G-48 (late row) | Standard: the simulator refusal under the unlock-is-preview Exception | Nothing owed. AuraMaster has no simulator (G-03 above). |

## Standards refresh (`/dev-copilot:wow-revendor-standards`, this repo only)

- Standard resolved: **v2.129.0, 2026-12-09**, from the run branch
  (`https://raw.githubusercontent.com/tusharsaxena/WowAddonStandards/feat/2026-12-09-addon-polish`;
  v2.129.0 is not on `master` yet). `STANDARDS.md` plus the 32 section files its Sections list links
  were fetched with `curl -fsSL`.
- 3a, the three-place reference: the TOC `## X-Standard:` URL (`AuraMaster.toc:12`), the bare README
  badge (`README.md:6`) and the `CLAUDE.md` *Standards compliance (read first)* block (with
  stop-and-flag and the two-way classification) all match documentation-§6. No edit. None of them
  carries a version.
- 3b sweep: `grep -rEn '§[0-9]+\.[0-9]' . --exclude-dir=.git --exclude-dir=libs --exclude-dir=_kit
  --exclude-dir=audits --exclude-dir=reviews --exclude-dir=automated-tests` gives 55 hits. 50 are in
  `docs/superpowers/` plans and specs, 2 cite the Forever port's design (`docs/known-limitations.md:479`,
  `docs/forever-probes.md:4`), 1 cites a spec (`docs/spell-research/2026-11-14-forever/ANALYSIS.md:136`),
  and 2 are library document file names (`docs/revendor/2026-11-14-v1.98.0/02_CANDIDATES.md:15`, `:17`).
  None cites the standard, so none is rewritten. A range check of every `filename-§N` in the tracked
  tree outside `libs/`, `tests/_kit/` and the three frozen stores, against the fetched heading counts,
  found no out-of-range citation and one malformed one:
  `docs/superpowers/specs/2026-11-14-auramaster-presets-design.md:174`, *slash-commands-§ parity for a
  panel act*, has no section number. slash-commands carries §1 to §8. The target is not mechanically
  derivable, so it is left flagged, not guessed (side-findings row S-5). The only unknown name was
  the `filename-§N` placeholder (`CLAUDE.md:19`, line 6 of both quirks blocks,
  `docs/revendor/2026-10-24-v1.77.0/05_SUMMARY.md:45`, `docs/superpowers/plans/2026-09-27-blank-bar-names.md:26`),
  which is notation, not a citation. No code or config hit; the comment edits above are the G-08 and
  G-32 consumer items, not sweep corrections.
- 3c: the root set is `README.md`, `CLAUDE.md`, `DEPENDENCIES.md` and `LICENSE`. The `docs/` canonical
  trio (`ARCHITECTURE.md`, `testing.md`, `smoke-tests.md`), the five verification-and-record docs
  (`test-cases.md`, `performance.md`, `perf-analysis/README.md`, `automated-tests/README.md`,
  `automated-tests/RESULTS.md`) and the six Tier 1 docs (`scope.md`, `module-map.md`, `schema.md`,
  `settings-panel.md`, `data-flow.md`, `common-tasks.md`) are all present. There is no
  `complexity.md`, `file-index.md`, `conventions.md` or `agent-context.md`.
- 3d: Clients is `retail+forever` (from `roster_clients.py`), so the addon carries both
  `docs/midnight-quirks.md` and `docs/forever-quirks.md`. Each vendored block was already identical
  (CR stripped) to v2.129.0's `client-quirks` and `forever-quirks`, so the refresh moves only the
  stamps, v2.127.0 -> v2.129.0. Nothing new was promoted, so nothing was pruned. No own-section
  entry is misfiled: `docs/midnight-quirks.md`'s entries are Retail measurements, and
  `docs/forever-quirks.md`'s own section reads *None yet*.
- 3e: there is no `docs/agent-context.md`.
- 3f: the gate statements in `docs/testing.md` (the checkpoint table and the paragraph under it) and
  `docs/automated-tests/README.md` (*What gates, and what only records*) already name the commit and
  release checkpoints. No edit. The `docs/automated-tests/RESULTS.md` lead-in is written by the
  runner, so this sweep does not touch it.
- 3g: `.gitattributes` is byte-identical (CR stripped) to line-endings-§5's client body. Worktree
  stragglers: 0, from the line-endings-§7 check command. No renormalization was run.

## Gate (before the commit)

- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 243 files.
- `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2661 passed, 0 failed, 1 skipped.
- `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 2660 passed,
  0 failed, 2 skipped.
- `python3 -m pytest -q tools/spell-research`: 458 passed.
- The case count did not move, so `docs/test-cases.md` and the README badge are unchanged.
