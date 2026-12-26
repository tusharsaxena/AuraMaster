# Test and sim mode re-look 2026-12-26: coverage and standards check

Rows are `01_INVENTORY.md` 1.1; marks as the playbook defines them. The addon has no simulator, so
there is no `S` column.

## The carried matrix (rows 1 to 67)

`docs/test-sim/2026-12-16/02_COVERAGE.md` is re-checked against `ecdd430`. The placeholder sets,
the styler and the strips' render paths are unchanged; every cell stands, with TS2 applied: rows 54
and 56 (the test-mode fade-in) move from `—` to `T` (`K:test_fade`, `M:FADE-10`), and row 57 (the
stand-up fade) gains `M:FADE-11` and its case (TS2-3). Row 40 (placeholder tooltips) stays `—`,
deferred as TS-7; row 11 (the Text running-out blink) stays `K`, deferred as TS-6.

## The span's rows (68 to 75)

| # | Row | Retail | Forever | Note |
|---|---|---|---|---|
| 68 | Test mode on a profile past the slice fills over a few frames, every container dressed once | `T` (Advanced preset) | `T` | `K:test_preview_stepped` (*one slice in its frame and the rest a step a frame*, *at most SYNC_CONTAINERS*), `M:PLR-1` |
| 69 | A queued container's strips and followers placed at once | `T`/`U` | `T`/`U` | `K:test_preview_stepped` (*a queued container already has its extent*, *strips span its placeholder block*) |
| 70 | FULL set dressed over two steps, shown only when complete | `T` (`/am test full`) | `T` | `K:test_preview_stepped` (FULL cases), `M:PLR-1` |
| 71 | Test mode off, combat start or a stand-down mid-fill leaves nothing half-dressed | `T` (switch off) | `T` | `K:test_preview_stepped` (*test mode off cancels*, *a stand-down cancels the stepper*); combat calls the same `SetTestMode(false)`; `M:PLR-2` |
| 72 | Idle warm: test mode after the warm builds no frame | `n/a` | `n/a` | nothing drawn; `K:test_preview_warm`, `M:PLR-3` |
| 73 | Preset picker preview landing: *Filling the preview...* line, quick picks folded | `P` (picker preview) | `P` | `K:test_presetpicker_loading`, `K:test_presets_preview`, `M:PLR-4`, `M:PLR-5` |
| 74 | Icon art cropped at the 0.08 floor, a stored zoom below it read as 0.08 | `T` | `T` | placeholders through `Style.Element`; `M:IRR-1`, `M:IRR-2`, `M:IRR-3` |
| 75 | Non-square icon element cropped to its aspect | `T` (Width ≠ Height) | `T` | `M:IRR-4`; the placeholder draws whatever size the container sets |

## Totals (same on both clients)

| | Rows | `T` / `U` / `P` | `K` only (or `K`+`M`) | `—` | `n/a` |
|---|---|---|---|---|---|
| Rows 1 to 67 (after TS2) | 67 | 41 | 15 | 1 (row 40, deferred) | 10 |
| Rows 68 to 75 | 8 | 7 | 0 | 0 | 1 |
| **All** | 75 | 48 | 15 | 1 | 11 |

## Event-driven features with no scenario step

n/a: no simulator. The span adds no event-driven feature (the stepped fill and the warm are frame
scheduling, the crop is static).

## Standards check (v2.142.0)

| Rule | Status |
|---|---|
| preview-mode, test mode (session-only, ends on combat, refused in it, not cleared by re-lock; Master controls row; launcher entry; skin picker) | Compliant, unchanged |
| preview-mode, same render path | Compliant: the stepped fill splits the loop over frames, it does not change what dresses a placeholder (`dress` → `Style.Element` → `FillPreview`) |
| preview-mode, the fade (anti-pattern #134) | Compliant: a queued container fades in on its own step (`showHolder` from hidden only) |
| preview-mode, marker and *Where the strip sits* (anti-patterns #97, #118) | Compliant: a queued container's strips are placed in the pass over its extent, so no frame shows a container's placeholders unmarked |
| preview-mode, a preview that is not the test mode wears the test strip | Compliant: the preset preview runs in test mode itself, so its containers carry the test strip |
| preview-mode, invented-id MUST NOT | Compliant: real ids per client |
| preview-mode, sample characters (anti-pattern #128) | n/a: no named person |
| preview-mode, the simulator | n/a: none |
| *Kept current*: Coverage | Every display state the span adds (mid-fill, FULL in steps, picker landing, crop) is drawn by test mode or the picker preview |
| *Kept current*: Currency | Ids unchanged and live-checked (CONT-19); the suite's Retail freeze is 12.1.5 against TOC 120107 (TS2-4, deferred) |
| *Kept current*: Fidelity | Holds: every field the placeholder sets carry is still read; no removed option; the FULL and default sets dress fully under the stepper |
| performance-§13 (test mode a transition, 16 ms) | Measured by `tests/perf_budgets.lua`; not this command's check |
| options-ui-§15, launcher-§2, slash-commands, localization, savedvariables | Compliant, unchanged |
| testing (a case that cannot fail) | The stepped-fill cases each carry a `red under:` and assert counts that move without the fix |
