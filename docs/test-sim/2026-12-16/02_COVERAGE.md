# 02 — Coverage matrix and standards check (2026-12-16)

The rows are `01_INVENTORY.md` 1.1's states. The columns are the sources found in 1.2. The marks are
the command's (`T` test mode, `U` the unlocked view, `P` a one-shot preview, `K:<file>:<line>` a
headless case only, `M:<ID>` a smoke row, `—` a gap, `n/a` cannot apply). There is no simulator, so
no column is `S:`.

## The carried matrix (rows 1 to 53)

The earlier bundle's matrix (`docs/test-sim/2026-12-09/02_COVERAGE.md`) stands, with the five rows its
fixes moved (`docs/test-sim/2026-12-09/04_PLAN.md`, *Finish*). Re-checked against the code on
2026-12-16: no row's source moved, no placeholder field stopped being read, and no option a set or
state sets was removed. Its state now:

| # | Row | Retail | WoW Forever | Covered by |
|---|---|---|---|---|
| 6, 7, 8 | The buff, debuff and weapon-enchant sets draw the client's own names and icons | `T` | `T` | `K:test_preview_currency`, `M:CONT-19`, `M:CONT-21`, `M:FOREVER-16` (TS-1) |
| 11 | Text: the running-out **blink** | `K:test_render_coverage` | `K` | engine side only; carried as TS-6 (deferred) |
| 12 | Bars and Icons: the pandemic-window wash | `T` | `T` | `M:STYLE-32` (TS-3) |
| 14, 17 | Two-digit stacks; time text of an hour or more | `T` (`full`) | `T` (`full`) | `M:CONT-38` (TS-5) |
| 25 | A full container | `T` (`full`) | `T` (`full`) | `M:CONT-38` (TS-4) |
| 36 | A load with LibKa0s absent: the TEST badge | `T` | `T` | `M:DEGRADED-2` (TS-2) |
| 40 | Aura tooltips and their anchor on a placeholder | **`—`** | **`—`** | carried as TS-7 (deferred) |
| 47 | The Text section's Preview box | `P` | `P` | `M:TEXT-18` (TS-1 for Forever) |
| others | rows 1 to 5, 9, 10, 13, 15, 16, 18 to 24, 26 to 35, 37 to 39, 41 to 46, 48 to 53 | as 2026-12-09 | as 2026-12-09 | unchanged |

Totals for rows 1 to 53 (the earlier bundle's *after* line): Retail and WoW Forever each 36 `T`/`U`/`P`,
12 `K` only (or `K`+`M`), 1 `—`, 4 `n/a`.

## The release's rows (54 to 67)

What `2.0.0-release..HEAD` adds or changes (`01_INVENTORY.md`, R1 to R10). The fade and the frame picker
have no client branch, so one column pair holds the same mark.

| # | Row | Retail | WoW Forever | Suite | Smoke | Note |
|---|---|---|---|---|---|---|
| 54 | **Test mode turned on: the placeholders appear** | **`—`** (at once, no fade) | **`—`** | none | none | preview-mode's fade bullet names a test mode as a show that fades; `Preview.Show` pools `Button`s onto an already-shown anchor, so no fader is asked (`modules/Preview.lua:264-285`) (TS2-1) |
| 55 | Test mode turned off: the placeholders go as the live auras take over | `T` (at once) | `T` | none | none | at once by design: the live engine is re-enabled in the same pass (`modules/Container.lua:939-945`); not recorded anywhere as a decision (TS2-1's doc line) |
| 56 | The same fade on every door onto the test mode: the row, the launcher, the skin picker's eye, a preset preview, the preset picker's test button | **`—`** | **`—`** | none | none | all through `Preview.SetTestMode`, so TS2-1's one fix covers them |
| 57 | **A container fades in on the stand-up**, at its own opacity times Master opacity | `K:test_fade:236` | `K` | live ramp | `M:FADE-7` (live auras) | test mode survives a stand-down, so `/am test`, `/am disable`, `/am enable` draws it on placeholders; no case or row uses or documents that route (TS2-2, TS2-3) |
| 58 | A container hides at once on the stand-down | `K:test_fade:236` | `K` | | `M:FADE-7` | test mode reaches it by the same route |
| 59 | An opacity change during the fade-in moves where it ends | `K:test_fade:261` | `K` | live ramp | none | a sub-second race a player cannot set up by hand; `K` is the right home |
| 60 | No container shown or faded under lockdown; the stand-up waits for combat's end | `n/a` | `n/a` | `K:test_fade:281` | `M:FADE-8` | test mode refuses combat (preview-mode), so `T` cannot apply |
| 61 | The preset picker fades in and out, reverses, and shows and hides at once at 0 s or with the fade off | `P` (`/am preset`) | `P` | `K:test_fade:138`, `:154`, `:176`, `:202` | `M:FADE-2` to `M:FADE-6` | the picker is its own one-shot; it is not placeholder data |
| 62 | The library's windows follow this profile's fade | `n/a` | `n/a` | library suites | `M:FADE-9` | library windows, not this addon's display |
| 63 | General > Window: its three rows, graying, Defaults | `n/a` | `n/a` | `K:test_fade:72`, `:82`, `:104`, `:121`; `tests/settings_pin.lua` | `M:FADE-1` | a settings page, not a display |
| 64 | The frame picker is the library's: its outline in `am.pick`, its name and hints | `n/a` | `n/a` | `K:test_framepicker`, `K:test_skin_surfaces` | `M:LAYOUT-40` | a cursor-tier overlay during a pick; it skips every Aura Master frame, so test mode changes nothing it draws |
| 65 | The stand-down ends only this addon's pick | `n/a` | `n/a` | `K:test_framepicker` | `M:LAYOUT-40` | not a preview state |
| 66 | Filters subsection headings, "Needs …" tooltip tails, Spark width dimming | `n/a` | `n/a` | `K:test_pages_situations`, `K:test_pages_bars`, `K:test_style_text_glow` | `M:FILT-68`, `M:STYLE-33`, `M:TEXT-39` | settings rows; preview-mode leaves a preview inside the panel's own canvas out of the rule |
| 67 | Test mode and the unlocked strips never draw the player's real name or realm | `T` | `T` | `K:test_preview:792` | `M:CONT-19` | new in `2c236f6` (LibKa0s#138's guard); the placeholder sets name no person |

The debug console's fold (DIAG-23) is the library's window and draws no test data, so it has no row
here.

### Totals

| | Rows | `T` / `U` / `P` | `K` only (or `K`+`M`) | `—` | `n/a` |
|---|---|---|---|---|---|
| Retail, rows 1 to 53 | 53 | 36 | 12 | 1 | 4 |
| Retail, rows 54 to 67 | 14 | 3 | 3 | 2 | 6 |
| **Retail, all** | 67 | 39 | 15 | 3 | 10 |
| WoW Forever, all | 67 | 39 | 15 | 3 | 10 |

- **The gaps:** row 40 (placeholder tooltips, deferred since 2026-12-09), and rows 54 and 56, one gap
  in two places: turning test mode on shows the placeholders with no fade, by whichever door.
- **`K` rows a player meets on a changed feature:** row 57 (the stand-up fade). A player can see it
  live with real auras, and in test mode by a route nothing names.

## Event-driven features with no scenario step

No simulator ships, and the release adds none. The earlier bundle's table stands. The release adds one
event-driven feature:

| Feature | Why no scenario |
|---|---|
| The addon stands up (`/am enable`, a login) and each container fades in | Not an event a simulator feeds: it is the addon's own lifecycle, and a stand-down ends any simulation by rule. Test mode, held across the stand-down, already draws it (row 57). |

## The standards check

Every citation exists in v2.134.0. `preview-mode`, `standalone-windows` and `anti-patterns` are cited
by heading or item number. Rows the earlier bundle graded compliant were re-checked against the code
and the v2.129.0 to v2.134.0 changes; only the rows the release touches are restated.

| Rule | Verdict | Evidence |
|---|---|---|
| preview-mode, *A display fades in and out* (MUST from the re-vendor of `LibKa0s v1.134.0`); standalone-windows, *Fading in and out*, *What fades*: "on every show and every hide the addon makes: … a visibility rule, a test or sim mode, an enable or disable"; anti-pattern #134 | **the stand-up and stand-down: compliant. The test mode's show: not compliant** (TS2-1, P1) | The anchor goes through a secure fader on the stand-up and stand-down (`modules/Container.lua:764-783`). The test mode's placeholders go on screen through `Preview.Show` with no fader (`modules/Preview.lua:264-285`). The FF-2 run read them as C8's per-update frames (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/99_REPORT.md`), but a test mode's start is no update tick, the rule names it, and no `## Documented deviations` row records the reading. The vendored tag, v1.135.0, is past the binding tag. |
| standalone-windows, *Fading in and out*, *What does not fade* (C8) | compliant | The pooled placeholders themselves are not routed; TS2-1 routes a holder, never a pooled frame. Visibility rules and gates flip the engine with `SetEnabled` on a shown anchor, and the owner signed off FADE-8, which says they show and hide at once. |
| standalone-windows, *A secure or protected frame fades in only* (C4) | compliant | `AnchorFader` passes `secure = true` (`modules/Container.lua:764-767`); `tests/test_fade.lua:236`, `:281` |
| standalone-windows, *A display with an opacity setting states its resting alpha* | compliant | `alpha = function(inst) return restAlpha(…) end`, and `ApplyAlpha` leaves a running fade-in alone (`modules/Container.lua:793-797`); `tests/test_fade.lua:261` |
| standalone-windows, *A toggle reads the logical state* (C5) | compliant | the preset picker reads `NS.FadeShown` at every open-state read (`settings/PresetPicker.lua:243`, `:738`, `:764`, `:793`, `:802`); `tests/test_fade.lua:176` |
| standalone-windows, *Testing*: one live-mode case per routed toggle | compliant for the picker and the anchor; owed for TS2-1's holder | `tests/test_fade.lua:138`-`:281` |
| options-ui-§24, the Window tab | compliant | `tests/test_fade.lua:72`, `:82`, `:121`; `M:FADE-1` |
| preview-mode, the test mode MUST and its lifetime: "ends only by its own switch, by combat start, or by *Reset all settings*" | compliant | Unchanged (earlier bundle). A stand-down hides the containers and leaves the mode set, which the rule allows; the launcher entry and the Master-controls row are grayed while stood down (`tests/test_disabled.lua:570`-`:600`). |
| preview-mode, *A test mode MUST say so on the display*, *Where the strip sits*, *One marker per mode on screen* | compliant | Unchanged: `modules/Anchors.lua:1224`-`:1360` (the docked strip and the library-absent badge), `tests/test_anchors_teststrip.lua`. TS2-1 leaves the strip outside the faded holder, so the marker is readable from the first frame. |
| preview-mode, *A minimized window keeps a marker* (the fold's marker, v2.133.0) | not applicable | No window here folds: the containers are HUD displays with no title band (D8) and the preset picker is a popup (D7) (`docs/module-map.md`, `1092f36`; `docs/revendor/2026-12-15-v1.134.0/03_DECISIONS.md`) |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | compliant | Every placeholder id is a real spell on its client (`tests/test_preview_currency.lua`), and a placeholder shows no tooltip (`modules/Preview.lua:208-215`) |
| preview-mode, *Sample characters*, rules 1 to 6, anti-pattern #128 | compliant | No person is drawn; `tests/test_sample_names.lua`, and `tests/test_preview.lua:792` for the player's own name (LibKa0s#138) |
| preview-mode, *The in-game simulator* (MAY) | not applicable | none ships |
| preview-mode, *Kept current*: **Coverage** | one new gap on a changed feature (rows 54 and 56), one carried (row 40) | the matrix |
| preview-mode, *Kept current*: **Currency** | compliant | sets and TOC unchanged since the release that last checked them; TS2-4 notes the frozen Retail table's build (deferred) |
| preview-mode, *Kept current*: **Fidelity** | compliant | every field still read by its renderer; the frame picker's move to the library removed no control a test-mode path drives (`Compat.GetMouseFocus` lost only the picker as caller, `2c236f6`) |
| skinning-§10, the skin picker enters test mode | compliant | unchanged; the library's skin picker now fades in only (standalone-windows, *The library's own windows*), owing the host nothing |
| savedvariables: session-only stores | compliant | `NS.State.testMode`, `testFull` never saved; the fade settings are profile rows at additive paths, not test data |
| localization | compliant | no new test-mode string since the release |
| testing-§12, a test that cannot fail | compliant | each `tests/test_fade.lua` ramp case runs the live mode and fails if the routing goes |
