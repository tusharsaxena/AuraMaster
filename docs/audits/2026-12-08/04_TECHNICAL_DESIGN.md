# 04 — Technical design: Ka0s Aura Master (2026-12-08)

How to close the ten roots in `02_DEVIATIONS.md`. The work falls into four groups:

- **One code fix:** AM-41.
- **One test fix:** AM-47.
- **The release record:** AM-31 and AM-42.
- **A docs sweep:** AM-25, AM-43, AM-44, AM-45, AM-46 and AM-48.

No entry here asks for an issue to record an adoption decline. Declines are written into the docs (the
owner's standing instruction).

## AM-41 — cancelable timers for the skin offers

**Files:** `core/SkinSetup.lua`, `core/AuraMaster.lua`, `core/LifecycleSetup.lua` (the `standDown` callback).

**The shape.**

- In `core/SkinSetup.lua`, replace `_G.C_Timer.After(NOTICE_RETRY, fn)` with a module-local handle,
  `noticeTimer = _G.C_Timer.NewTimer(NOTICE_RETRY, fn)`. The callback sets `noticeTimer = nil` and
  `noticeWaiting = false` before re-asking.
- Publish `NS.CancelSkinOffers()`. It runs `noticeTimer:Cancel()` when the handle is set, clears it and
  `noticeWaiting`, and also cancels the picker offer below.
- In `core/AuraMaster.lua:137`, arm the two-second offer the same way, as `pickerOfferTimer =
  C_Timer.NewTimer(2, …)`, and let `NS.CancelSkinOffers` cancel it too.
- Call `NS.CancelSkinOffers()` from the Lifecycle `standDown` callback, beside the other module stops.
  Stand-up re-offers through the existing `offerPickers()` path, which already re-reads both latches.
- **Without the library or `C_Timer.NewTimer`** (the degraded path), keep the retry off, as the code
  does when `C_Timer` is absent. No `C_Timer.After` fallback.

**Risk.** Low. The callbacks' bodies are unchanged; only their arming and cancelation move. Watch the
first-login order. The preset picker goes first and holds the skin offers (`NS.PresetPickerHolding`), so
canceling an offer must not mark anything as seen.

**Tests.** In `tests/test_disabled.lua` step 4, arm the notice retry (enter combat while the notice is
due), then `disable(NS)`, and assert the mock's armed-timer set is empty and stays empty after
`mocks.__fireTimers()`. Add `-- red under: C_Timer.After for the notice retry`. A characterization case
in `tests/test_skin*.lua` keeps the retry's behavior for an enabled addon.

## AM-47 — step 6 drives the handlers

**File:** `tests/test_disabled.lua` (`:358-397`).

**The shape.** Keep the registry assertion, which is step 3's evidence twice over. Then add:

```lua
-- red under: a handler body that writes, prints or shows while stood down
for key, reg in pairs(R_on) do
    local reached = mocks.__fireUnconditional(reg.target, reg.event)
    assertTrue(reached >= 1, reg.event .. " reached no handler")
end
assertEqual(#mocks.__svWrites(), 0) ; assertEqual(#plain(lines), 0) ; assertEqual(#onScreen(mocks, client), 0)
```

`R_on`'s entries must carry their target. If the baseline helper stores keys only, extend it to keep
`{ target, event }` per entry. A fire that cannot reach a handler on this kit revision (an AceEvent
method-name handler) calls the registered handler directly, as the step's text allows.

**Risk.** A handler that legitimately does work when fired directly will fail the zeros. That is the
point. Fix the handler, never the assertion.

## AM-31 and AM-42 — the release record

**Two warned test bodies.**

- `tests/test_presets_look.lua:28-69` (CCN 17): lift the per-spec checks into a module-level helper
  named for what it asserts, such as `assertDebuffBarDispelColored(spec, name, look)`.
- `tests/test_presets_data.lua:527-564` (CCN 16): split the loop by side, or lift the base-and-growth
  check into `assertStackGrowsFromBase(stack)`.

Both are tests, so the characterization case is the case itself. Run it before and after.

**Then cut a sighted four-suite run**, `bash tests/_kit/run-automated-tests.sh` through `ka0s-bounded`.
Rule each band entry fresh:

- `settings/Schema.lua` has been Accepted at three releases. It gets a fix or a register row with a
  trigger.
- `defaults/Presets.lua` is new to the band and needs a disposition.
- The `defaults/Categories.lua` row falls off once the file is re-measured below 1000.

No disposition may cite a register row that does not exist.

## Docs sweep — AM-25, AM-43, AM-44, AM-45, AM-46, AM-48

**One `/dev-copilot:sync-docs` pass, in this order, so each step's line numbers are measured after the
previous one:**

1. **AM-25.** Move `docs/ARCHITECTURE.md` `### Presets` (`:89-248`) and `### Per-client features`
   (`:249-280`) whole into `docs/module-map.md`. Move the slash table and the disabled-surface paragraph
   (`:377-422`) into `docs/slash-dispatch.md`. Each hub section keeps a summary and one link. Consider
   moving `## Skins` and `## Tooltip placement` into `docs/settings-panel.md` / `docs/data-flow.md`, or
   a Tier 3 doc, which then needs a map row. Target: no mandated section over ~60 lines, and the file
   near 400.
2. **AM-44.** Write `docs/forever-probes.md` with one entry per unanswered probe, FOREVER-6 to
   FOREVER-10:
   - the steps (from `docs/smoke-tests.md`);
   - what to read;
   - the safe default (the category stays on both clients);
   - an empty `Result:` line that the owner fills, with date and build.

   Cite the sheet from `docs/forever-quirks.md` → `## AuraMaster-specific quirks`. **An agent never
   fills a `Result:` line.**
3. **AM-45.** In `## Documentation map`:
   - move `known-limitations.md` to `### Conditional` (Present, Known Limitations spilled);
   - add `taint.md` (Not applicable, Taint Notes is 13 lines);
   - add `forever-probes.md` (Present).
4. **AM-46.** Name `pytest` in `DEPENDENCIES.md`: apt `python3-pytest`, with what needs it
   (`tools/spell-research`'s contract tests) and a verification line. Add the command to
   `docs/testing.md`. Or drop it from `CLAUDE.md`'s commit gate; the owner chooses.
5. **AM-43.** Date, enumerate or rewrite as a rule each undated tree count (E-10 lists the sites; E-16 is
   the finder).
6. **AM-48.** Nothing to change. The next spec/plan pair follows the store's shape.

**Risk.** `tests/test_docs.lua` checks every `path:N` citation and the map in both directions. Moving
bodies between docs moves citations, so run the suite after each move. The gate will name any citation
that broke.
