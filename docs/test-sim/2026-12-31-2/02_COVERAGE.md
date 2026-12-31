# Test and sim mode re-look 2026-12-31, second: coverage and standards check

Marks as in the earlier bundles: `T` test mode, `U` the unlocked view, `P` a one-shot preview, `K` a headless
case only, `M` a smoke row, `—` not covered. The addon has no simulator, so there is no `S`.

## The matrix

Rows 1 to 77 are carried from `docs/test-sim/2026-12-31/02_COVERAGE.md` and the bundles it names. No renderer,
option or placeholder field they rest on changed. The rows below are carried gaps or were touched by the span.

| # | Row | Retail | Forever | Note |
|---|---|---|---|---|
| 11 | Text: the running-out blink | `K` | `K` | carried, TS-6, left by the owner |
| 40 | A placeholder's tooltip and its position | `—` | `—` | carried, TS-7, left by the owner |
| 57 | A container fades in on the stand-up | `K` | `K` | Same mark. Test mode no longer comes back by itself with `/am enable`. Turned on in the same macro, it still draws the fade on placeholders. `K:test_fade`, `M:FADE-7`, `M:FADE-11` (TS3-1) |
| 71 | Test mode off, combat start or a stand-down mid-fill leaves nothing half-dressed | `T` | `T` | Same mark. The stand-down now ends the mode as well as the fill |
| 78 | The addon stood down while test mode or a preset preview is up | `n/a` | `n/a` | A stood-down addon draws nothing, so there is no sample to add. `K:test_disabled`, `M:STATE-7`, `M:STATE-8` |

## Totals, the same on both clients

| | Rows | `T` / `U` / `P` | `K` only (or `K`+`M`) | `—` | `n/a` |
|---|---|---|---|---|---|
| 2026-12-31 | 77 | 48 | 15 | 1 | 13 |
| **2026-12-31-2** | 78 | 48 | 15 | 1 | 14 |

## Event-driven features with no scenario step

No simulator ships, and the span adds no event-driven feature.

## Standards check (v2.154.0)

`preview-mode` has not changed since the last bundle.

| Rule | Status |
|---|---|
| preview-mode, test mode: session-only, refused in combat and ended by it; the Master controls row, the launcher entry, the skin picker | Compliant, unchanged |
| preview-mode, the marker on every display (anti-patterns #97, #118) | Compliant, unchanged |
| preview-mode, *A display fades in and out* (anti-pattern #134) | Compliant, with the documented deviation for the mode's end |
| preview-mode, no invented game-content id | Compliant, checked by `tests/test_preview_currency.lua` |
| preview-mode, sample characters (anti-pattern #128) | Not applicable: no person is drawn |
| preview-mode, the simulator | Not applicable: none ships, and the rule is a MAY |
| slash-commands-§7, a preview refused while stood down | Compliant. A preview already up when the addon stands down now ends too (AM-57, `bfce4ce`) |
| *Kept current*: Coverage | The span adds nothing a container draws |
| *Kept current*: Currency | Compliant against 12.1.7.71586 and 1.60.1.71619 |
| *Kept current*: Fidelity | Compliant: no option a placeholder reads was removed or renamed, and the preview suites pass |
