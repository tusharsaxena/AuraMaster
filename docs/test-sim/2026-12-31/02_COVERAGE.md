# Test and sim mode re-look 2026-12-31: coverage and standards check

Marks as in the earlier bundles: `T` test mode, `U` the unlocked view, `P` a one-shot preview, `K` a headless
case only, `M` a smoke row, `—` not covered. The addon has no simulator, so there is no `S`.

## The matrix

Rows 1 to 76 are carried from `docs/test-sim/2026-12-30/02_COVERAGE.md` and the bundles it names. No renderer,
option or placeholder field they rest on changed, so no mark moves.

| # | Row | Retail | Forever | Note |
|---|---|---|---|---|
| 11 | Text: the running-out blink | `K` | `K` | `K:test_render_coverage`; carried, TS-6, left by the owner |
| 40 | A placeholder's tooltip and its position | `—` | `—` | carried, TS-7, left by the owner |
| 77 | Container visibility: a container hidden in or out of combat | `n/a` | `n/a` | The same reason as row 38: test mode and an unlocked frame show a container whatever hides it, so it can be found. The rule changes no look. `K:test_container_visibility`, `M:FILT-71` |

## Totals, the same on both clients

| | Rows | `T` / `U` / `P` | `K` only (or `K`+`M`) | `—` | `n/a` |
|---|---|---|---|---|---|
| 2026-12-30 | 76 | 48 | 15 | 1 | 12 |
| **2026-12-31** | 77 | 48 | 15 | 1 | 13 |

## Event-driven features with no scenario step

No simulator ships. The one new behavior, a container appearing or leaving as combat starts and ends, could not
be a step in one either: test mode ends in combat, and a simulation refuses in it.

## Standards check (v2.153.1)

The standard has not changed since the last bundle.

| Rule | Status |
|---|---|
| preview-mode, test mode: session-only, refused in combat and ended by it; the Master controls row, the launcher entry, the skin picker | Compliant, unchanged |
| preview-mode, the marker on every display (anti-patterns #97, #118) | Compliant, unchanged |
| preview-mode, *A display fades in and out* (anti-pattern #134) | Compliant, with the documented deviation for the mode's end |
| preview-mode, no invented game-content id | Compliant, checked by `tests/test_preview_currency.lua` |
| preview-mode, sample characters (anti-pattern #128) | Not applicable: no person is drawn |
| preview-mode, the simulator | Not applicable: none ships, and the rule is a MAY |
| slash-commands-§7, a preview refused while stood down | The start routes are compliant: the Presets tab joined them in `4199454` (AM-53, closed) |
| *Kept current*: Coverage | The span adds nothing a container draws |
| *Kept current*: Currency | Compliant against 12.1.7.71586 and 1.60.1.71619 |
| *Kept current*: Fidelity | Compliant: no option a placeholder reads was removed or renamed in storage, and the preview suites pass |

The audit of the same day (`docs/audits/2026-12-31/`) found that test mode, or a preset preview already up,
survives a disable (AM-57, a MUST that blocks the release). It is the audit's finding and is already asked
there, so it gets no row here.
