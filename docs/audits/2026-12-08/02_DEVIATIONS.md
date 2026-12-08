# 02 — Deviations: Ka0s Aura Master (2026-12-08)

Audited against **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**. The ID prefix is **`AM-`**, reused
from the three earlier bundles. A recurring gap keeps its ID, and new IDs start at `AM-41`.

**How grades are set.** Each grade follows `AUDIT.md` step 5: it measures impact, not how strongly the
rule is worded. A doc-only, config-only or test-only failure is Low even when it breaks a MUST, and its
entry names the MUST it fails.

**Adoption declines.** No entry here asks for a GitHub issue to record an adoption decline. Where an
adoption is declined, as #20 declined the Bus stand-down record, the decline belongs in the docs. For
#20 it is already in `docs/ARCHITECTURE.md` → `## Message Bus`.

## Tally

The **headline tally counts roots only**. This run has **no `derived from` dependents**, so the two
totals are equal. Both are stated anyway, as the rule requires.

| | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline (roots only)** | 0 | 1 | 9 | 0 | **10** |
| Total including dependents | 0 | 1 | 9 | 0 | **10** |

| MUST failures | High | Medium | Low | Total |
|---|---|---|---|---|
| **Roots only** | 0 | 1 | 5 | **6** |
| Including dependents | 0 | 1 | 5 | **6** |

- **The six MUST failures** are AM-41 (Medium), and AM-25 (the spill half), AM-44, AM-45, AM-46 and AM-47 (all Low).
- **AM-31, AM-43 and AM-48 fail a SHOULD.** AM-31 becomes a MUST when a release is cut, because the release gate refuses it.
- **AM-42 is anti-pattern #53.** `AUDIT.md` calls it "a deviation" without naming a rule strength, so this run does not count it as a MUST.

**Recorded deviations** are gaps that a ratified register row already covers. They are accepted and are
not counted above. All four have resolving evidence and an unfired trigger:

- **AM-03:** `options-ui-§17`, row decided 2026-09-12.
- **AM-49:** `frame-layering-§3`, row decided 2026-10-24.
- **AM-50:** `skinning-§9`, row decided 2026-11-22.
- **AM-51:** `documentation-§6`, row decided 2026-11-06.

**Closed since 2026-10-07:**

- **AM-21:** every re-vendored tag is now recorded.
- **AM-35:** `.claude` is now ignored.
- **AM-36:** #22 now reads `state:done`.
- **AM-37:** the left-click wording is fixed.
- **AM-38:** the stub has no `FormatRow`.
- **AM-39:** the migrations write through `DebugAtEnable`.
- **AM-40:** `media/screenshots` is now ignored.

**Verdict: minor deviations.** The only player-reachable entry is AM-41. Two one-shot `C_Timer.After`
callbacks can wake after a stand-down, and one of them can write `db.global.skinNotice`. Everything else
is record-keeping, docs or test shape.

---

## Roots

### AM-41 — `slash-commands-§7` (*Every timer, ticker and `OnUpdate` is canceled*, v2.127.0) — **Medium** — MUST (new)

**What is wrong.** Two callbacks are armed on `C_Timer.After`. It returns no handle, so the stand-down
cannot cancel them.

- **`core/SkinSetup.lua:473-478`.** This is the skin notice's combat retry, re-asking every
  `NOTICE_RETRY = 5` seconds (`:450`). It is the exact case `slash-commands-§7` names, and v2.127.0's
  changelog lists AuraMaster among the fourteen addons that carry it.
  - If the player disables the addon inside the retry window, the callback runs on a stood-down addon.
  - Its stood-down branch (`:466-470`) calls `O.SkinNotice(nil, noticeStore, true)`.
  - That library call writes `store.set(v)`, which is `db.global.skinNotice`, whenever another addon
    has claimed the notice (`libs/LibKa0s/OptionsSkinPicker.lua:1341-1342`).
  - So a SavedVariables write can come from a timer after the player turned the addon off.
- **`core/AuraMaster.lua:137`.** `C_Timer.After(2, …)` opens the skin picker two seconds after world entry.
  Its body is gated: `pickerDue()` answers false while stood down (`core/SkinSetup.lua:403-407`). But
  the path goes through `NS.MaybeShowSkinNotice`, the same branch as above. v2.127.0 says a
  `C_Timer.After` whose callback can run after a stand-down "is the finding whatever its body checks".

**Checked and not filed.** Two zero-delay next-frame callbacks:

- `settings/OptionsSetup.lua:436` is the panel's coalesced refresh. The panel is setup, and its refresh
  subscription is the one open-evolutions records.
- `modules/FramePicker.lua:126` restores keyboard propagation on the picker's own hidden overlay. It
  writes nothing and shows nothing.

**Grade.** Medium. The path is reachable but needs an uncommon sequence: being in combat when the notice
comes due, then disabling within five seconds. Its write records "notice seen", which another addon
already claimed. This is no crash, but it is a stored change after the player turned the addon off.

**Fix direction.**

- Arm both callbacks on `C_Timer.NewTimer` and keep the handle.
- Cancel both handles in the Lifecycle `standDown` callback.
- Clear `noticeWaiting` on cancel.
- Pin it in `tests/test_disabled.lua` step 4: no timer armed after `disable`, with the notice retry armed
  first.

### AM-25 — `documentation-§3` (the hub's spill rule) — **Low** — MUST (spill) / SHOULD (≈400 lines) (recurs, wider)

**What is wrong.** `docs/ARCHITECTURE.md` is **792 lines**, against a SHOULD of about 400. Two mandated
sections run past the ~60-line MUST that would spill them:

- **`## Module Map` is 232 lines** (`:49-280`). It already links `module-map.md` (`:87`), yet it still
  holds two large bodies:
  - the `### Presets` subsection (`:89-248`);
  - the `### Per-client features` table (`:249-280`). Since v2.124.0, `clients-§4`'s table "spills
    whole to `module-map.md` with the rest of the section".
- **`## Slash Commands` is 71 lines** (`:353-423`). It carries the whole 27-row command table, though
  `slash-dispatch.md` exists and is linked (`:416`).

`## Event Subscriptions` is 62 lines (`:439-500`), at the threshold. Reported as a shape, not argued.

Non-mandated sections add bulk too: `## Skins` is 110 lines (`:510-619`) and `## Tooltip placement` 45
(`:645-689`). The previous run's hub was 426 lines.

**Fix direction.**

- Move `### Presets` and `### Per-client features` whole into `docs/module-map.md`.
- Move the command table and the disabled-surface paragraph into `docs/slash-dispatch.md`.
- Leave a summary and one link per section.
- Consider moving `## Skins` and `## Tooltip placement` into a Tier 3 doc, or into `settings-panel.md` /
  `data-flow.md`, so the hub returns toward 400 lines.
- `/dev-copilot:sync-docs` can carry this.

### AM-31 — `automated-tests-§3` / `automated-tests-§4` / `performance-§10` — **Low** — SHOULD mid-cycle (the release gate is a MUST when a release is cut) (recurs)

**What is wrong.** The complexity record is stale.

**The record.** The newest bundle, `20261115-144535`, measured `acb5545`, which is **113 commits behind
HEAD**. The runner says so on its own `record:` line (E-11).

**Measured now** with the vendored runner (`--suite complexity --no-bundle`):

| | Recorded (`20261115-144535`) | Now |
|---|---|---|
| NLOC | 63,807 | 66,877 |
| Functions | 6,723 | 7,063 |
| Functions over CCN 15 | 0 | **2** |
| Max CCN | 15 | **17** |
| Blind / crashed files | 0 / — | 0 / 0 |

**The two warned functions.** Both are test case bodies, named from a bundle written in a scratch clone:

- `tests/test_presets_look.lua:28-69`, CCN 17;
- `tests/test_presets_data.lua:527-564`, CCN 16.

Each is a loop over presets × looks with guarded assertions. The score is dense guarding and assertion
branching, not tangled control flow.

**Band drift.** Against the recorded watch list:

- `defaults/Presets.lua` (1009 lines) has entered the band.
- `defaults/Categories.lua` has left it; it was 1399 lines, and the Retail seeds were split out.
- `modules/Anchors.lua` (1332) and `core/Database_Migrations.lua` (1298) have grown inside it.

**Release gate.** The next release run would be refused, because it requires zero functions above CCN 15.

**Fix direction.**

- Split the two case bodies by look or preset, or lift the per-entry checks into a named helper such as
  `assertDebuffBarColors(spec)`. Avoid a body-dump helper (#52).
- Then cut a sighted four-suite run and record dispositions for the moved band entries.

### AM-42 — anti-pattern #53 / `automated-tests-§4` (the watch list is a decision record) — **Low** — anti-pattern (new)

**What is wrong.** Two problems with the watch list.

**Every entry reads Accepted.** All **11** entries in `docs/automated-tests/RESULTS.md` (`:131-141`) read
*Accepted*. `AUDIT.md` files a list where every entry reads Accepted, whatever each entry's merit.

**Eight entries carried Accepted across three consecutive release runs.** The runs were 1.0.0
(`20260927-015127`), 1.0.1 (`20260927-214918`) and 1.1.0 (`20261009-191725`), read from `git show` of
`RESULTS.md` at each run (E-11). The eight:

- `defaults/Categories.lua`;
- `modules/Style.lua`;
- `settings/Schema.lua`;
- `tests/test_containermanager.lua`;
- `tests/test_database.lua`;
- `tests/test_filtercompiler.lua`;
- `tests/test_pages_filters.lua`;
- `tests/test_style.lua`.

Three or more consecutive release runs is #53's line. **`settings/Schema.lua` is still in the band and
still Accepted.**

**One disposition points at nothing.** `defaults/Categories.lua`'s entry (`:132`) reads "Accepted as a
tracked deviation: `docs/ARCHITECTURE.md` → `## Documented deviations`, the `layout-§1` row for this
file (FX-AM-SIZE)". The register carries no such row (`docs/ARCHITECTURE.md:781-788`).

**Fix direction.**

- At the next sighted run, give `settings/Schema.lua` a fix (peel the seam's row machinery) or a register
  row with a trigger.
- Re-rule each surviving band entry rather than carrying *Accepted* forward.
- The Categories entry drops off by itself once the next run re-measures the file below 1000 lines.

### AM-43 — `documentation-§6` (*Counting its own tree*, SHOULD, v2.102.0) — **Low** — SHOULD (new)

**What is wrong.** The live docs carry present-tense counts of the repo's own tree that are not dated
and not written as rules. Examples:

- "LibKa0s with fifteen modules" (`docs/ARCHITECTURE.md:45`);
- "Four messages" (`:351`);
- "Twenty-seven verbs" (`:356`);
- "the eleven verbs" (`:407`);
- "27 commands" and "30 shims" (`:754`, `:757`);
- "27 verbs" (`docs/debug.md:38`, `docs/module-map.md:134`);
- "Fifteen modules" (`docs/module-map.md:382`);
- "320 rows" (`docs/settings-panel.md:4`).

Each count is correct today (E-10), which is exactly when this shape is invisible. A heuristic sweep of
the 24 live docs finds 49 candidate lines with no date (E-16). Reading them, most are counts of the
repo's own tree; the rest are rules ("all four suites"). The register's `documentation-§6` row
ratifies `path:N` citations only, not counts.

**Fix direction.** In one `/dev-copilot:sync-docs` pass, date each count ("as measured on 2026-12-08"),
name its members, or rewrite it as a rule.

### AM-44 — `documentation-§3` (Tier 2 `docs/forever-probes.md`, v2.127.0) / `forever-quirks-§1` — **Low** — MUST (new)

**What is wrong.** The trigger has fired: Clients includes Forever, and the addon carries unanswered
WoW Forever probes.

- **The probes.** Smoke checks FOREVER-6 to FOREVER-10 are, in the doc's own words, "measurements":
  whether a Blizzard filter token ever matches on Forever "cannot be seen offline"
  (`docs/smoke-tests.md:3672-3674`). Their `Result:` lines are blank.
- **The safe default.** The code ships one until the probes answer: every category stays on both
  clients (`docs/known-limitations.md:473-479`).
- **The gap.** That is the sheet v2.127.0 codifies, but `docs/forever-probes.md` does not exist.
  `docs/forever-quirks.md`'s own section ("None yet") does not cite a sheet.
- **The map.** `## Documentation map` has no `forever-probes.md` row in either state (`:749-760`).

**Grade.** Doc-only, so Low. The entry names the `documentation-§3` MUST.

**Fix direction.**

- Write `docs/forever-probes.md` with one entry per unanswered probe: the verb or steps (the smoke
  steps), what to read, the safe default (the category stays on both clients) and an empty `Result:`
  line that **only the owner fills**.
- Cite the sheet from `docs/forever-quirks.md`'s own section.
- Add a `### Conditional` row, `Present`.
- The smoke checks may then point at the sheet.

### AM-45 — `documentation-§3` (`## Documentation map`: the trigger decides the table) — **Low** — MUST (new)

**What is wrong.** Two Tier 2 docs are not registered as Tier 2:

- **`known-limitations.md` sits in `### Addon-specific (Tier 3)`** (`docs/ARCHITECTURE.md:778`). It is a
  canonical Tier 2 doc. It exists because `## Known Limitations` spilled, and it registers in
  `### Conditional` as `Present`, carrying its trigger.
- **`taint.md` has no row at all.** The conditional table (`:751-760`) lists eight Tier 2 docs. The
  `## Taint Notes` section is 13 lines (`:690-702`), so the trigger has not fired, and the doc owes a
  `Not applicable` row carrying that trigger.

`forever-probes.md`'s missing row is part of AM-44's fix.

**Fix direction.** Move the `known-limitations.md` row to `### Conditional` (Present; Known Limitations
spilled past ~60 lines). Add `taint.md` as Not applicable (Taint Notes is 13 lines; the taint detail
lives in `midnight-quirks.md` → *Taint notes*).

### AM-46 — `documentation-§7` (the toolchain contract) / `documentation-§5` — **Low** — MUST (new)

**What is wrong.** The documented gates disagree about `pytest`.

- **`CLAUDE.md`'s green gate** (`:34`) includes `python3 -m pytest -q tools/spell-research`, and
  `docs/validate-seeds.md:215` runs the same command.
- **`DEPENDENCIES.md` never names `pytest`.** Its *Release / assets* row (`:14`) says Python is "Not
  needed to build, run or test".
- **`docs/testing.md` does not mention the command.**

So the documented commit gate needs a tool the toolchain contract says nobody needs.

**Fix direction.** Pick one. Either add `pytest` (apt `python3-pytest`, PEP 668-safe) to
`DEPENDENCIES.md`, with what needs it, and name the command in `docs/testing.md`. Or take it out of
`CLAUDE.md`'s commit gate and keep it as the seed contract's own gate. `testing-§4` makes the commit gate
`lua tests/run.lua` and `luacheck .`.

### AM-47 — `slash-commands-§7` (conformance step 6) / `testing-§12` — **Low** — MUST (new)

**What is wrong.** Step 6 of `tests/test_disabled.lua` (`:358-397`) checks the wrong thing.

- **What it does.** It fires every `R_on` event through `mocks.__fire`, which routes through the
  registry, and asserts each one reached **0** handlers (`:380-385`). One spy proves the mock can still
  dispatch (`:369-375`).
- **What step 6 requires.** Firing each event at the handlers anyway, through the kit's
  `__fireUnconditional` (`tests/_kit/mock_record.lua:622`), and asserting it reached **at least 1**
  handler per event, with zero writes, prints and shows.
- **Why it matters.** As written, the case proves the events are unregistered (step 3's job). It never
  runs a stood-down handler body, so a survivor that writes or prints when fired would pass.

**Grade.** Test-only, so Low. The entry names the `slash-commands-§7` MUST and `testing-§12`.

**Fix direction.**

- Keep the registry assertion.
- Add a loop over `R_on` calling `mocks.__fireUnconditional(target, event, …)` that asserts each return
  is at least 1, and then the three zeros.
- Add the `-- red under:` comment: "a handler body that writes while stood down".

### AM-48 — `documentation-§3` (*The shape of `docs/superpowers/`*, SHOULD, reported once) — **Low** — SHOULD (new)

**What is wrong.** Some store files added since the previous audit (2026-10-07) break the shape (E-17):

- `specs/2026-10-16-text-glow-addendum-glyph-glow.md` is a spec not named `…-design.md`.
- `specs/2026-11-14-presets/advanced-source.md` is a spec-side subfolder; research **MAY** sit in
  `research/`.
- `plans/2026-11-15-retail-seed-revalidation.md` is a plan whose topic matches no spec.
- `plans/2026-10-15-text-glow.checkpoints.tsv` and the `plans/2026-11-14-auramaster-{forever-port,presets}/`
  folders hold sidecar files (`RESUME.md`, `*.tsv`, `resume-state.sh`) beside their `.md` plans.

**Fix direction.** None for these files. The store is never renamed, and from today they are history.
The next spec/plan pair follows `specs/<date>-<topic>-design.md` and `plans/<date>-<topic>.md`, with
research under `research/`.

---

## Recorded deviations (accepted, excluded from the tally)

### AM-03 — `options-ui-§17` (*One resolver*) — **Info** — recorded

**The decision.** The row is at `docs/ARCHITECTURE.md:785`, decided 2026-09-12. A unit-scoped container
snapshots its unit's class on each apply.

**Why it still holds.**

- The clause still exists (`options-ui.md:502`).
- Its evidence, `docs/audits/2026-09-11` AM-03, resolves.
- Neither trigger has fired: `ContainerManager.MustDefer` still holds the apply (`modules/ContainerManager.lua:56`).

### AM-49 — `frame-layering-§3` — **Info** — recorded

**The decision.** The row is at `:786`, decided 2026-10-24. The blocker and the glow twins take their
level from a sibling.

**Why it still holds.**

- Its evidence, AUR-Z10, resolves in `Ka0sAddonsCommonTasks/docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/inputs/strata/AuraMaster.md`.
- The trigger has not fired: the glow still uses twin engines (`modules/Container_Twins.lua`).

### AM-50 — `skinning-§9` (*Every option default follows the skin*) — **Info** — recorded

**The decision.** The row is at `:787`, decided 2026-11-22. Some container colors stay off the skin.

**Why it still holds.**

- Its evidence, SF-AM-1..3, resolves in `Ka0sAddonsCommonTasks/docs/2026-11-01-SMOKE_FEEDBACK/`.
- The trigger is the owner naming the colors, which has not happened.

### AM-51 — `documentation-§6` (*Citing the repo's own code*) — **Info** — recorded

**The decision.** The row is at `:788`, decided 2026-11-06. The docs cite their own code as `path:N`.

**Why it still holds.** The trigger has not fired. `tests/test_docs.lua` still enforces existence and
proximity (`:14-19`), and the suite is green.

---

## Checked and not filed

The evidence is in `03_EVIDENCE.md`.

- **Vendoring.** Both diffs against tag v1.124.1 are clean. The only line is the pruned `callout` sound
  pack, against a `none` declaration. The icon subset equals the declaration, and every library-drawn
  name (`close`, `copy`, `clear`, `info`) is declared.
- **Provenance and README.** The provenance line is in `CLAUDE.md` only, with the icons line directly
  under it. The badge is bare. There is no logo, no inventory, no numbered list and no font text, and
  the Credits section is correct.
- **Line endings.** The body is identical to canonical, there is no appendix, (e) is 0, and the gate is
  wired.
- **Packaging.** (a), (b) and (c) are all empty.
- **Clients.** The dual TOC has no gate. No `WOW_PROJECT_*` or `GetBuildInfo` read appears outside a
  comment. Seeds are picked once through `ClientKey()`. The suite is green under both profiles. There
  are no `ForeverDB` reads.
- **Events and stand-down.**
  - One latch with two holds.
  - The AceDB profile callbacks are sanctioned survivors.
  - No `EventRegistry`, `AddTooltipPostCall` or `hooksecurefunc` registration.
  - The two `HookScript("OnHide")` calls are on the library's own page canvas.
  - Steps 1–5 and 7–10 of `tests/test_disabled.lua` are covered; see E-9 for the walk.
- **Chat as the player (`events-frames-taint-§11`).** No sender. **Probe:** no verb, and none owed.
- **Bus.** The four constants are declared once (`core/Bus.lua:50-62`), with PascalCase tails and no
  call-site literals.
- **Frame layering.**
  - No literal strata.
  - No absolute or sibling-base level outside the ratified row.
  - The preset picker is toplevel and clamped.
- **Close-button grep.** One wrapper (`core/CoreSetup.lua:173`) and calls to it (`settings/PresetPicker.lua:511`, `:518`).
- **Options.**
  - No arrow reorder, no `LSM30_` and no keybinding writes.
  - No `MasterControls` relabel.
  - Settings opens are combat-gated (`settings/OptionsSetup.lua:408-413`, `modules/FramePicker.lua:170-174`).
  - The page jump uses `cat:GetID()`.
- **Skinning.** Adopted. The preview spec has `mode = "test"` (`core/SkinSetup.lua:356-361`), matching
  `ADDONS.md`. `test_skin_values` and `test_skin_switch` are declared and green.
- **Tooltip placement.** The addon places no tooltip itself. The one `ANCHOR_CURSOR` hit is the v20
  migration that retires it.
- **Unlock anchor.** The drag strip passes `place = { extent, grow }` (`modules/Anchors.lua:763-766`) with
  no `onDrop`. Its drop is the host-chosen snap engine (#22), which is the host's choice.
- **Display characters (`localization-§7`).** Only `—` and `…` appear in strings, both in the safe set.
- **Re-vendor store.** 0 tags unrecorded.
- **Quirks blocks.** Both are whole and stamped v2.127.0.
- **Issue store.** All labels are present, and there is no prefix or ledger. #20's adoption decline is not
  a rule deviation (`library-stack-§7` requires no Bus record), so it owes no register row.
- **Lint.** 0/0 over 239 files. `tests/` is in scope, and there is no top-level `ignore`.
- **Test inventory.** Current, and the badge `2618/2618` matches it.
