# Test and sim mode re-look 2026-12-30: coverage and standards check

Marks as in the earlier bundles: `T` test mode, `U` the unlocked view, `P` a one-shot preview, `K` a headless
case only, `M` a smoke row, `—` not covered. The addon has no simulator, so there is no `S`.

## The matrix

Rows 1 to 75 are carried from `docs/test-sim/2026-12-26/02_COVERAGE.md`. No source, renderer, option or
placeholder field they rest on changed in the span, except as `01_INVENTORY.md` lists. No mark moves.

| # | Row | Retail | Forever | Note |
|---|---|---|---|---|
| 11 | Text: the running-out blink | `K` | `K` | `K:test_render_coverage`; carried, TS-6 |
| 40 | A placeholder's tooltip and its position | `—` | `—` | carried, TS-7 |
| 76 | The library's tool windows at another Tool window scale | `n/a` | `n/a` | Real windows the player can open at any time, with no sample data; `K:test_fade`, `M:FADE-12` |

## Totals, the same on both clients

| | Rows | `T` / `U` / `P` | `K` only (or `K`+`M`) | `—` | `n/a` |
|---|---|---|---|---|---|
| 2026-12-26 | 75 | 48 | 15 | 1 | 11 |
| **2026-12-30** | 76 | 48 | 15 | 1 | 12 |

## Event-driven features with no scenario step

Not applicable: no simulator, and the span adds no event-driven feature.

## Standards check (v2.153.1)

`preview-mode` changed twice since v2.142.0. The re-look now comes before the version bump, and pre-release
runs it without asking. Neither asks anything of the addon's code.

| Rule | Status |
|---|---|
| preview-mode, test mode: session-only, refused in combat and ended by it; the Master controls row, the launcher entry, the skin picker | Compliant, unchanged |
| preview-mode, the marker on every display (anti-patterns #97, #118) | Compliant, unchanged |
| preview-mode, *A display fades in and out* (anti-pattern #134) | Compliant, with the documented deviation for the mode's end |
| preview-mode, no invented game-content id | Compliant, checked by `tests/test_preview_currency.lua` |
| preview-mode, sample characters (anti-pattern #128) | Not applicable: no person is drawn |
| preview-mode, the simulator | Not applicable: none ships, and the rule is a MAY |
| *Kept current*: Coverage | The span adds nothing a container draws |
| *Kept current*: Currency | Compliant, now against 12.1.7.71586 and 1.60.1.71619. This closes TS2-4 |
| *Kept current*: Fidelity | Compliant: the split in `modules/Preview.lua` kept every step, and `test_preview`, `test_preview_stepped` and `test_preview_warm` pass |
| The new rule that an export window over sample rows says so (v2.152.0) | Not applicable: this addon exports no rows |
| options-ui-§24, *Tool window scale* | Compliant; a settings matter, pinned by `tests/test_fade.lua` |

The audit of the same day (`docs/audits/2026-12-30/`) found that a preset preview can turn test mode on while
the addon is disabled (AM-53). It is the audit's finding and is already asked there, so it gets no row here.
