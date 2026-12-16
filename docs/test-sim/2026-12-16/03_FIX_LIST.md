# 03 — Fix list (2026-12-16)

The gaps from `02_COVERAGE.md`, ranked by priority, each with a stable ID (`TS2-<n>`, so they never
collide with the 2026-12-09 bundle's `TS-<n>`). Phase 2b executes only the rows marked **APPROVED**,
records them in `04_PLAN.md`, and leaves this file frozen.

## Owner approval

The owner, 2026-12-16, in the session that runs the pre-release pass:

> "update test/sim mode data (we'll be releasing changes soon) for all addons that support it"

That request is the approval for this bundle. By the run's rule, every P1 row is **APPROVED**, and so is
every P2 or P3 row that closes a gap on a feature the release changes (everything on `master` since
`2.0.0-release`). A row only about an older feature the release leaves unchanged is **DEFERRED** for the
owner to take up later.

| ID | Priority | Title | Status |
|---|---|---|---|
| TS2-1 | P1 | Test mode's placeholders fade in through the library's fader | **APPROVED** |
| TS2-2 | P3 | The stand-up fade seen in test mode: smoke rows and doc lines | **APPROVED** |
| TS2-3 | P3 | A case for test mode held across a stand-down and stand-up | **APPROVED** |
| TS2-4 | P3 | The currency suite's frozen Retail table is build 12.1.5; the TOC names 12.1.7 | DEFERRED |
| TS-6 | P3 | (carried) The Text running-out blink in test mode | DEFERRED |
| TS-7 | P3 | (carried) Placeholder tooltips | DEFERRED |

## P1 — wrong or unsafe

### TS2-1. Turning test mode on shows the placeholders with no fade (anti-pattern #134) — APPROVED

- **Closes:** matrix rows 54 and 56, and the standards-check row for preview-mode's *A display fades in
  and out* and standalone-windows' *What fades*.
- **Evidence:**
  - The rule names the test mode: "on every show and every hide the addon makes: a verb, a launcher
    click, a close mark, a visibility rule, a test or sim mode, an enable or disable" (standalone-windows,
    *Fading in and out*), and preview-mode's fade bullet says the same of a positionable display. It
    binds from the re-vendor of `LibKa0s v1.134.0`; this addon vendors v1.135.0 (`CLAUDE.md:36`).
  - `Preview.Show` acquires pooled `Button`s parented to `container.anchor` and shows them as they are
    dressed (`modules/Preview.lua:264-285`). The anchor is already shown, and `FADER:Show` on a shown
    frame does nothing (`libs/LibKa0s/WidgetsFade.lua:286-319`), so no fade runs.
  - The FF-2 run listed the test mode among C8's per-update flips
    (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/99_REPORT.md`). A test mode's start is a
    player's switch, not an update tick, it is out of combat by rule, and the reading is not in
    `## Documented deviations`, so it is a finding.
  - Player-visible as well: the test mode is the way to see a container while placing or styling it,
    and the Window tab's durations cannot otherwise be judged on a container without a stand-down.
- **Fix kind:** standard finding, fixed with a holder.
  - Each container gets one preview holder, a plain non-secure `Frame` under its anchor, covering it,
    built with the extent (`modules/Preview.lua:300-319`). The placeholders' factory parents them to the
    holder, and they keep anchoring to `container.anchor` as now, so `Preview.Offset`, the extent and
    the followers do not move.
  - `Preview.Show`, when the preview goes from hidden to shown (`previewShown` false), shows the holder
    through `NS.FadeShow` (`core/CoreSetup.lua`). A re-dress while shown (`previewDirty`, the `full`
    switch, a setting change) does not fade again.
  - `Preview.Hide` hides the holder **at once**: `fader:Finish()` and a plain hide, through
    `NS.FaderOf(holder)`. See the call below.
  - The pooled placeholders themselves are never routed (C8). The test strip, the drag strip, the name
    label and the outline stay on the anchor, outside the holder, so the marker is readable from the
    first frame.
  - Without LibKa0s-Widgets, `NS.FadeShow` is a plain `Show`, as today.
- **Files:** `modules/Preview.lua` (the holder, the factory's parent, `Show`, `Hide`); `docs/ARCHITECTURE.md`
  (`## Documented deviations`, one row for the at-once hide); `docs/module-map.md` and the file's header
  comment.
- **Characterization test:** two cases in `tests/test_fade.lua`, under `W.FadeMode("live")` stepped by
  `W.FadeStep`, restoring with `W.FadeMode(nil)`:
  - `/am test` on a bar container: right after the switch the holder's alpha is 0 and it is shown;
    after `W.FadeStep(0.1)` it is between 0 and 1; after `W.FadeStep(0.2)` it is 1, and the placeholders
    are children of the holder. `-- red under:` placeholders parented to the anchor with no fader (the
    holder's alpha reads 1 at once, or the holder does not exist).
  - `/am test off` mid-fade: the holder is hidden at once, its fader no longer fading, and no
    placeholder is shown; `/am test` again fades in from 0. `-- red under:` a hide routed through
    `NS.FadeHide`, which leaves the holder shown during a fade-out.
  - A third assertion on the full-state switch while on (`/am test full`): no new fade starts.
- **Smoke owed:** a new **FADE-10. Test mode fades the placeholders in. Client: Retail, then WoW
  Forever.** Result blank.
  - With the Window tab at its defaults, `/am test` → each container's placeholders appear over about
    a fifth of a second, while the amber strip is there at once.
  - Set Fade-in duration to 1 and repeat → the fade takes about a second. Untick *Fade windows and
    displays* → they appear at once.
  - `/am test off` → the placeholders go at once and the live auras are back, never both drawn.
  - `/am test full` while on → no second fade.
  - The Master-controls *Test mode* row and the launcher entry do the same.
- **Clients:** both.
- **Test churn:** `tests/test_container.lua`, `tests/test_preview.lua`, `tests/test_render_coverage.lua`
  and `tests/test_slash_verbs.lua` read `previewPools` and `previewFactory`; a case that asserts a
  placeholder's parent is the anchor moves to the holder. Kit revision 76 runs fades instantly
  headless, so end-state cases need no change.
- **Call made (open decision, decided here):** the hide is at once, not a fade-out. On the mode's end
  the same visibility pass re-enables the live engine (`modules/Container.lua:939-945`), so a 0.2 s
  fade-out would draw the placeholders over the real auras that replace them, and the display itself is
  not hiding: its content changes back to live. This is the shape C4 gives a secure frame (in only,
  hide at once), and it is recorded as a `## Documented deviations` row (rule: standalone-windows,
  *Fading in and out*; re-check trigger: a fader API that can hold the engine's re-enable until a
  fade-out ends).

## P2 — a player-visible gap

None. The release's player-visible additions are either drawn by test mode or a one-shot preview, or are
settings rows and library windows (`02_COVERAGE.md`, rows 61 to 66).

## P3 — depth

### TS2-2. The stand-up fade seen in test mode: smoke rows and doc lines — APPROVED

- **Closes:** matrix row 57's `K`-plus-live coverage, by naming the test-mode route (`T`), and row 58.
- **Evidence:** a stand-down leaves `NS.State.testMode` set (`core/LifecycleSetup.lua:116-138`), and the
  stand-up's visibility pass shows the placeholders as each anchor fades in
  (`modules/Container.lua:771-783`, `:939-945`). FADE-7 asks for "a container that shows auras", which
  a player without the right buffs cannot set up, and no row or doc names the test-mode route.
- **Fix kind:** smoke and doc.
- **Files:** `docs/smoke-tests.md` (a new row in the fade group, and the group's summary row);
  `docs/slash-dispatch.md` (`/am test` and the test-mode strip: one line that test mode survives a
  stand-down and comes back faded in with the containers).
- **Characterization test:** TS2-3.
- **Smoke owed:** a new **FADE-11. The stand-up fade on placeholders. Client: Retail, then WoW
  Forever.** Result blank. Give a container a Layout opacity of 50% and set Master opacity to 80%.
  `/am test`, then `/am disable` → every container and its placeholders go at once. `/am enable` → the
  containers come back with their placeholders, fading in over about a fifth of a second, the chosen
  one ending at 40%. `/am test off` ends it. FADE-7 stays as it is and keeps its sign-off.
- **Clients:** both.

### TS2-3. A case for test mode held across a stand-down and stand-up — APPROVED

- **Closes:** matrix row 57's suite side for the test-mode route.
- **Evidence:** `tests/test_fade.lua:236` drives the stand-down and stand-up with no test mode, and
  `tests/test_disabled.lua` checks the switch's refusals while stood down, but nothing holds that the
  placeholders come back with the stand-up's fade.
- **Fix kind:** suite-only.
- **Files:** `tests/test_fade.lua`.
- **Characterization test:** under the live fade mode, with test mode on, `/am disable` then
  `/am enable`: test mode still reads on, each container's placeholders are shown, and its anchor's alpha
  ramps from 0 to its resting alpha (container opacity times Master opacity) over the fade-in.
  `-- red under:` a stand-down that ends test mode, or a stand-up that shows the anchor with a bare
  `Show`. This pins today's behavior, so it is expected to pass on first run; its falsifiability is
  shown by planting the bare `Show` in a scratch copy, never in the repo.
- **Smoke owed:** FADE-11 (TS2-2).
- **Clients:** both.

### TS2-4. The currency suite's frozen Retail table is build 12.1.5 — DEFERRED

- **Closes:** nothing in the matrix; it keeps preview-mode's *Currency* count sharp.
- **Evidence:** `tests/test_preview_currency.lua` reads `docs/spell-research/2026-11-15-retail/raw/`
  (12.1.5.70783); the TOC names 120107 (`AuraMaster.toc:1`). The placeholder ids are long-lived class
  spells, CONT-19 passed on the live client, and neither the ids nor the TOC changed since
  `2.0.0-release`.
- **Fix kind:** data, through the seed contract (`/dev-copilot:validate-seeds`), not this command.
- **Why deferred:** it concerns the spell-research freeze, which the release does not change.

## Deferred carry-overs

From `docs/test-sim/2026-12-09/04_PLAN.md`, *Left for later*. Neither feature changed since
`2.0.0-release`, so both stay deferred for the owner.

- **TS-6, the Text running-out blink in test mode** (matrix row 11). A preview-only alpha loop is not the
  engine's curve and could differ from the live blink; the color the preview shows is the part a player
  picks.
- **TS-7, placeholder tooltips** (matrix row 40). It adds hover handling to frames that take only hover
  passthrough (L-3), and `tooltipInCombat` cannot be shown in a mode that ends in combat.

## Side findings

- **`docs/smoke-tests.md`'s *Pending sign-off* section is stale.** Its three paragraphs for the v1.132.0
  and v1.133.0 re-vendors and the fade (LAYOUT-40, FILT-68, STYLE-33, TEXT-39, DIAG-23, FADE-1 to
  FADE-9) still say their `Result:` lines are empty, while each row reads `pass (owner-marked
  2026-12-16)` since `1ef0434`. A doc fix for the next sync-docs pass; left alone here.
- **Test mode survives a stand-down.** `core/LifecycleSetup.lua:116-138` ends the frame pick and both
  pickers but leaves the test mode set, so `/am enable` brings it back. preview-mode lets a test mode end
  only by its own switch, combat or *Reset all settings*, so this is compliant; TS2-2 documents it
  rather than changing it.

## Upstream items

None. The fader does what its document says: `FADER:Show` on a frame already shown is a no-op by
design, which is why TS2-1 adds a holder of this addon's rather than asking the library for a
"fade in again" call.

## Trade-offs

- **A holder against the anchor's own fader.** The anchor is the aura engine's ancestry and secure
  (C4); re-running its fade-in at the test mode's start would mean hiding and showing it, which is
  layout work on a secure ancestry. A plain holder for the placeholders alone fades the content the test
  mode adds and nothing else.
- **Fade-in only.** Explained under TS2-1's call: the mode's end swaps content back to live auras in one
  pass.
- **A smoke route against a new state word.** The stand-up fade needs no `/am test` state: the existing
  mode held across a stand-down already draws it. A smoke row and a doc line (TS2-2) and one case
  (TS2-3) cost less than a word.
- **Determinism.** Unchanged: static sets, no PRNG; the fade adds timing only.
- **Test churn.** Named under TS2-1. TS2-2 and TS2-3 are additive.

## Open decisions, decided

The run lets this re-look make its own calls; each is recorded here and carried into `04_PLAN.md`.

1. **Which rows to take now:** TS2-1, TS2-2 and TS2-3 (the fade is the release's feature). TS2-4, TS-6
   and TS-7 are deferred: none touches what the release changes.
2. **TS2-1's hide:** at once, with a documented deviation, as reasoned above.
3. **The smoke IDs:** FADE-10 and FADE-11, continuing the fade group rather than the CONT group, since
   both check the fade.
4. **No new state word:** the stand-up fade is reached by the existing test mode held across a
   stand-down.
