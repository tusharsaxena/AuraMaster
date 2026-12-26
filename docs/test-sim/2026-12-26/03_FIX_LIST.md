# Test and sim mode re-look 2026-12-26: fix list

Phase 2a (propose). Nothing here has been executed.

## Coverage now

**This addon needs nothing new.** The span's test-mode change, the stepped fill, re-schedules the
same dress path over frames and came with ten cases, five warm cases and eight smoke rows, all
signed off on both clients (PRR3-SMOKE, 2026-12-25). The icon crop reaches the placeholders through
the shared styler and is checked in test mode by IRR-1 to IRR-4. The placeholder sets did not change
and name long-lived class spells that exist on each client. 75 rows: 48 drawn by `T`/`U`/`P`, 15
`K`-only, 1 `—` (row 40, deferred), 11 `n/a`, the same on both clients. The gate is green (2733 /
2732 passed, luacheck 0/0).

## The fix list

No new row. The span opened no gap.

## Deferred carry-overs (for the owner)

| ID | Priority | What | File | Effort | Reason it stays deferred |
|---|---|---|---|---|---|
| TS2-4 | P3, currency evidence | Refresh the Retail spell-research freeze the currency suite reads (`tests/test_preview_currency.lua` reads `docs/spell-research/2026-11-15-retail/raw/`, build 12.1.5.70783) to a 12.1.7 build, through `/dev-copilot:validate-seeds`' seed contract, not this command | new `docs/spell-research/<date>-retail/raw/` bundle | M | The placeholder ids are long-lived class spells (Power Word: Fortitude, Bloodlust, Shield Wall, Ignore Pain, Well Fed, Shadow Word: Pain, Hex, Frost Fever, …), CONT-19 passed on the live client, and neither the ids nor the TOC changed since the 2026-12-16 deferral. **Take it now** only if the owner wants this release's *Currency* count backed by a 12.1.7 DB2 read rather than the in-game smoke |
| TS-6 | P3 | The Text running-out blink in test mode (row 11) | `modules/Preview.lua` | M | A preview-only alpha loop is not the engine's curve; the color the player picks already shows |
| TS-7 | P3 | Placeholder tooltips (row 40) | `modules/Preview.lua`, `modules/Style*.lua` | M | Adds hover handling to frames that take only passthrough (L-3); `tooltipInCombat` cannot show in a mode that ends in combat |

## Claude's calls

- **No combat-mid-fill case.** Combat ends test mode through `Preview.SetTestMode(false)`
  (`core/AuraMaster.lua`), the very call `test_preview_stepped`'s *test mode off cancels* case drives;
  a second case would pin the same line. PLR-2 is the in-game side, signed off.
- **No state word for a mid-fill frame.** It lasts a frame or two on a 20-container profile; a held
  half-dressed state would show nothing a player places or judges.
- **The crop needs no new data.** The default placeholder sizes are square; IRR-4 sets a non-square
  size by hand, which is the setting a player would use.

## Trade-offs

- **Determinism:** the slice is by count, not clock, so perf figures and smoke rows stay stable.
- **Test churn:** none proposed.

## Side findings (reported, left alone)

- None new. The 2026-12-16 note that `docs/smoke-tests.md`'s *Pending sign-off* section was stale was
  handled by SD-FIN-10 (`67990fd`, "smoke sign-off record").

## Upstream items

None.

## Rulings (2026-12-26)

Lead's judgement under the owner's go-ahead (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md): Nothing proposed; Step 1b Current, citing this bundle.
