# 04 — Plan (2026-12-09)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data` over this bundle's `03_FIX_LIST.md`. Files 01 to 03
are frozen from approval on; only the ledger below moves.

## Approval

The fix list was approved on 2026-12-09 by the run lead of the 2026-12-09 addon-polish run, acting on
the owner's behalf. The work lands on the run's branch, `feat/2026-12-09-addon-polish`, not on a
`feat/<date>-test-sim` branch of its own (the command lets an existing branch the run was started on
take precedence).

## The open decisions, answered

The lead answered none of them, and left each to Claude's judgment:

1. **Which rows to take now:** TS-1 to TS-5, as recommended. TS-6 and TS-7 are left for later, for the
   reasons below.
2. **The state word's spelling:** `full` (`/am test full`), as recommended. It says what the player
   sees; `many` does not say how many.
3. **The full state's count:** 16, as recommended. 20 runs off a 1080p screen at the default bar
   height.
4. **TS-1's Forever stacking buff:** Lightning Shield, spell 324, checked in the frozen Forever
   `SpellName` (`docs/spell-research/2026-11-14-forever/raw/`), icon 136051 from the same build's
   `SpellMisc`. Its charges read as an aura's stack count on that client, so a stack on it is what the
   player sees live.

## Claude's calls

- **Both clients' sets stay readable.** `core/Constants.lua` keeps each client's sets under
  `C.PREVIEW_AURAS_BY_CLIENT` and `C.TEXT_SAMPLE_AURAS_BY_CLIENT`, and publishes the running client's
  as `C.PREVIEW_AURAS` and `C.TEXT_SAMPLE_AURAS`, picked once at file load through
  `NS.Compat.ForClient`. Every reader keeps reading the two published names. The currency suite checks
  both clients' sets on either kit profile, so a Forever id is checked on a Retail run as well.
- **The Forever set mirrors Retail's timings.** Every remaining, duration and stack value of a Forever
  row equals its Retail counterpart's, so a case that pins a placeholder's time text or an
  auto-sized width moves only with the names.
- **The Forever buff set's Magic one is Power Infusion (10060).** It takes Bloodlust's place, which
  Forever lacks.
- **One Retail fallback icon corrected.** The currency suite also checks each row's fallback `name` and
  `icon` against the client's `SpellName` and `SpellMisc`. Retail's Mortal Wounds (115804) carried
  132355, Mortal Strike's icon; the build's `SpellMisc` gives 132109. The fallback draws only when the
  client cannot answer for the id, so the in-game Retail view is unchanged and CONT-19 keeps its
  sign-off.
- **TS-2's badge sits on the extent's top edge and is a plain font string.** It is built on the
  container's anchor at the chrome band's level, and its text is the existing `L["TEST"]`.
- **TS-4's held count lives in `NS.State.testFull`**, a boolean beside `NS.State.testMode`, and
  `Preview.SetTestMode` clears it whenever the mode ends or starts any other way.
- **A bare `/am test` while full puts the default set back and keeps test mode on**, as the fix row
  asks (`/am test` afterward draws the default five), rather than toggling the mode off. While the
  default set is up, a bare `/am test` toggles as before.
- **The full message is "Test mode on — every container shows as many placeholder auras as it can
  hold"**, in the shape of the existing "Test mode on" line, rather than the row's draft "Test mode
  on, full containers". The usage line and the help row read `[on|off|full]`, replacing their keys.
- **The full set keeps each repeated placeholder's flags**, the `pandemic` flag of TS-3 included, so a
  full container washes every repeated running-out placeholder while the option is on.
- **TS-5's edge rows are built from the client's own set**, so on Forever they are Forever spells. The
  first repeated row of each pair takes 12 stacks, the next 7200 s of 7200. A two-hour row drops the
  `pandemic` flag, since two hours left is nowhere near a pandemic window.

## Left for later

- **TS-6, the Text running-out blink.** A preview-only alpha loop is not the engine's curve and could
  differ from the live blink; the color the preview shows is the part a player picks.
- **TS-7, placeholder tooltips.** It adds hover handling to frames that take only hover passthrough
  (L-3), and `tooltipInCombat` cannot be shown in a mode that ends in combat.

## Ledger

| Fix | What | Status | Commit |
|---|---|---|---|
| TS-1 | Forever placeholder and text-sample sets, the currency suite, FOREVER-16 | Done | 1626dbb |
| TS-2 | The library-absent TEST badge, DEGRADED-2 | Done | 07eb0c7 |
| TS-3 | The pandemic wash on the running-out placeholder, STYLE-32 | Done | 91c48d3 |
| TS-4 | `/am test full`, CONT-38 | Done | b6b65a7 |
| TS-5 | Two-digit stacks and two-hour timers in the full state, CONT-38's step | Done | 97eda79 |

## Finish

- **Gate at the last fix:** `luacheck` 0 warnings / 0 errors; `lua tests/run.lua` 2651 passed, 0 failed,
  1 skipped; under `KA0S_KIT_CLIENT=forever` 2650 passed, 0 failed, 2 skipped;
  `python3 -m pytest -q tools/spell-research` 458 passed. The baseline before the run was 2639 and
  2638 passed.
- **Matrix totals, before and after** (`02_COVERAGE.md`'s 53 rows per client):

  | | `T` / `U` / `P` | `K` only (or `K`+`M`) | `—` | `n/a` |
  |---|---|---|---|---|
  | Retail, before | 31 | 14 | 4 | 4 |
  | Retail, after | 36 | 12 | 1 | 4 |
  | WoW Forever, before | 28 | 14 | 7 | 4 |
  | WoW Forever, after | 36 | 12 | 1 | 4 |

  The rows now drawn: 6, 7 and 8 on WoW Forever (TS-1), the Forever half of 47 (TS-1), 36 (TS-2), 12
  (TS-3), 25 and 26's line spacing (TS-4), 14 and 17 (TS-5). Left: row 40, `—` (TS-7), and row 11,
  `K` (TS-6).
- **Rows left for later:** TS-6 and TS-7, for the reasons above.
- **Side findings:** none.
- **Upstream items:** none.
- **Smoke rows owed, each with a blank `Result:`:** FOREVER-16 (WoW Forever), DEGRADED-2, STYLE-32
  and CONT-38 (each Retail, then WoW Forever).
- **The release question:** the next `/dev-copilot:bump-version` asks Step 1b's preview and simulation
  question. This bundle and its five commits are the evidence for a *Refreshed* answer.

