# 01 — Inventory: Ka0s Aura Master test mode and sim data (2026-12-16)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.31.2), read-only on addon code, run on
the pre-release branch `feat/2026-12-16-pre-release`. No focus area was passed, so the whole addon is in
scope. The owner asked for the test and sim data to be brought up to date before a release, so this
re-look reads the whole addon and weighs closely everything the release adds: the commits on `master`
since the tag `2.0.0-release`.

The earlier deep re-look is `docs/test-sim/2026-12-09/`. Its five fixes (TS-1 to TS-5) landed and were
recorded as *Refreshed* in the 2.0.0 release run (`docs/automated-tests/20261210-233456/ANALYSIS.md`,
`## Preview and simulation data`). There is no `docs/test-sim/2026-12-14/` bundle for this addon: the
2026-12-14 collection test/sim run left Aura Master out, its last bundle being two days old with
nothing new to cover. Its two deferred rows, TS-6 and TS-7, are carried forward in `03_FIX_LIST.md`.

## Inputs

| Input | Value |
|---|---|
| Standard | Ka0s WoW Addon Standard **v2.134.0** (2026-12-16), read from the sibling `../WowAddonStandards` checkout: clean, on `master`, its HEAD `4d318fe` equal to `git ls-remote origin master`. `STANDARDS.md`, then `preview-mode` whole, `standalone-windows` (*Fading in and out*), `options-ui` (§15, §24), `anti-patterns` (#97, #118, #128, #134), each found through the Sections list. The other neighbors the command names were read against the 2026-12-09 bundle's findings and are unchanged in substance for this addon since v2.128.0 apart from the fade (v2.133.0) and the resize grip (v2.134.0, not applicable: no grip of its own, `docs/revendor/2026-12-16-v1.135.0/`). |
| Clients | `retail+forever` (`scripts/roster_clients.py AuraMaster`); TOC `## Interface: 120107, 16001` (`AuraMaster.toc:1`), the same as at `2.0.0-release` |
| LibKa0s | v1.135.0, from the root `CLAUDE.md:36` provenance line. The addon builds no simulator session (group C), so the Sim major's host contract binds nothing; its *Sample characters* rules are graded through the test mode's data, which names no person. |
| Documented deviations | `docs/ARCHITECTURE.md:367`: four rows (`options-ui-§17`, `frame-layering-§3`, `skinning-§9`, `documentation-§6`). None covers the fade, the test mode or sample data. |
| Last release answer | *Refreshed*, 2026-12-10, `docs/automated-tests/20261210-233456/ANALYSIS.md`, citing TS-1 to TS-5 |
| What the release adds | `git log 2.0.0-release..HEAD`: 14 commits, of which the feature commits are `2c236f6` (the frame picker is LibKa0s-Widgets' `FramePick`), `c60f951` (LibKa0s#135 S-3 Filters subsection headings and S-4 "Needs …" tooltip tails, Spark width dimming), `c7d6e63` (the stand-down stops only this addon's pick), `2652c43` and `ec4e984` (the window fade, LibKa0s#98, and the General > Window tab), plus the re-vendors `7bd8bd6` (v1.132.0), `1092f36` (v1.133.0, the debug console's minimize), `51695f1` (v1.134.0) and `570b09c` (v1.135.0), and `1ef0434` (smoke marked passed). Neither `core/Constants.lua`'s placeholder sets nor `modules/Preview.lua` changed. |
| Seed data used for currency | Unchanged since the earlier bundle: `docs/spell-research/2026-11-15-retail/raw/` (build 12.1.5.70783) and `docs/spell-research/2026-11-14-forever/raw/` (build 1.60.1.70938), read by `tests/test_preview_currency.lua` |

## 1.1 What the addon draws

The addon's one positionable display is still the **aura container**, a HUD display of bars, icons or
text lines that Blizzard's `CustomAuraContainerTemplate` engine fills with real auras. The whole-addon
feature and state list is the earlier bundle's (`docs/test-sim/2026-12-09/01_INVENTORY.md` 1.1, rows 1
to 53 of its matrix), re-checked against the code: every row still describes what the code draws, and
TS-1 to TS-5 moved the rows they named. The rows below are what the release adds or changes, in the
player's words.

### Added or changed since `2.0.0-release`

| # | Feature or state | Where | Player-visible on |
|---|---|---|---|
| R1 | **A container fades in on the stand-up** (`/am enable`, a login that stands up) to its resting alpha, its own Layout opacity times Master opacity, and hides at once on the stand-down; refused in combat, waiting for its end | `modules/Container.lua:754-783` (`restAlpha`, `AnchorFader`, `ApplyAnchorShown`) | the container itself |
| R2 | An opacity change during a container's fade-in moves where the fade ends, not where it is | `modules/Container.lua:793-797` (`ApplyAlpha`) | the container |
| R3 | A destroyed container's anchor hides through its fader | `modules/Container.lua:1039-1042` | the container |
| R4 | **The first-run preset picker fades in and out**, a second show during a fade-out reverses it, 0 s and the switch off show and hide at once | `settings/PresetPicker.lua:370-374`, `:734-750`, `:789-798` | a standalone window |
| R5 | The library's own windows (debug console, copy window, perf panel) fade with this profile's settings | `core/CoreSetup.lua:30-82` (`NS.RegisterFade`) | library windows |
| R6 | **General > Window**: *Fade windows and displays*, *Fade-in duration (s)*, *Fade-out duration (s)* (on, 0.2, 0.2), the sliders gray while the fade is off | `settings/OptionsSetup.lua`, `defaults/Profile.lua:48-51` | the settings panel |
| R7 | **The frame picker is the library's** (`W.FramePick`): its outline in the skin's `am.pick`, its name and hint lines, skipping every `AuraMaster*` frame | `modules/FramePicker.lua:1-104` | a cursor-tier overlay during a pick |
| R8 | The stand-down ends only this addon's pick | `modules/FramePicker.lua:93-104` | the overlay |
| R9 | The Filters page's three subsection headings come from the rows; "Needs <label>." tooltip tails on the spark, font and glow rows; Spark width dims while Show spark is off | `settings/Filters.lua`, `settings/Bars.lua`, `settings/Icons.lua`, `settings/Text.lua` | the settings panel |
| R10 | The debug console folds to its title bar | library, `DebugLogWindow` minor 6 | a library window |

### The states each added feature can be in, walked

- **R1, the container fade.** Mode: the stand-up out of combat (fades in), the stand-up in combat (held,
  then fades in at the combat's end), the stand-down (hides at once), the fade switched off or 0 s (at
  once). Values: a container opacity below 1 and a Master opacity below 1 (the resting alpha is their
  product). Content: live auras, or **test-mode placeholders**: test mode is not ended by a stand-down
  (`core/LifecycleSetup.lua:116-138` ends the frame pick, the skin picker and the preset picker, not
  the test mode, and preview-mode lets a test mode end only by its own switch, combat or *Reset all
  settings*), so `/am test`, `/am disable`, `/am enable` draws the placeholders under the fade-in.
  Nothing documents or pins that route.
- **The test mode's own show and hide.** Turning test mode on (`/am test`, the Master-controls row, the
  launcher entry, the skin picker's eye, a preset preview, the preset picker's test button) shows each
  container's placeholders through `Preview.Show` (`modules/Preview.lua:264-285`), pooled `Button`s
  parented straight to the anchor. The anchor is already shown, so its fader is never asked: the
  placeholders appear at once, and on the mode's end `Preview.Hide` (`modules/Preview.lua:350-353`)
  releases them at once while the live engine is re-enabled in the same pass
  (`modules/Container.lua:928-955`). The FF-2 run recorded this as the engine's per-update flip, C8
  (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/99_REPORT.md`); it is not in
  `## Documented deviations`.
- **R4, the preset picker.** Fading in, fading out, a reversal, Escape (at once), 0 s, the switch off.
  The picker's test button turns test mode on, so it draws placeholders on the real screen (the
  earlier row 49).
- **R7 and R8, the frame picker.** It cannot pick an Aura Master frame, so a container's placeholders
  are never its target; test mode does not change what it draws. Combat cancels it.
- **R9 and R10.** Settings rows and a library window. Neither is a display that test mode draws.

## 1.2 The inventory of test and sim data

Discovery by name and by switch (the two `git ls-files` and `git grep` commands of the command spec,
run 2026-12-16). Name matches outside the earlier bundle's list: none new. The `media/screenshots/
showcase*` files are the CurseForge gallery (`/dev-copilot:wow-screenshot-showcase`), captured in game
from this test mode, not data the addon draws.

### A. Test mode

Unchanged since the earlier bundle apart from line moves:

- **The switch and its one handler:** `Preview.SetTestMode(on, why, full)` (`modules/Preview.lua:64-79`),
  the one writer of `NS.State.testMode` and `NS.State.testFull` (`core/State.lua:11-25`). Its doors:
  `/am test [on|off|full]` (`settings/Slash.lua:394-404`, `TEST_WORDS`), the Master-controls *Test mode*
  row (`settings/General.lua:60`, `:157-167`), the launcher entry (`core/LauncherSetup.lua:131-134`), the
  skin picker's eye (`core/SkinSetup.lua:357-367`), the preset preview (`modules/Presets.lua:204`,
  `:252`) and the preset picker's test button (`settings/PresetPicker.lua:304-342`).
- **What ends it:** combat start (`core/AuraMaster.lua:188`), its own switch, *Reset all settings*, a
  preset preview's end. **Not** the stand-down (above), and not re-locking.
- **The data sets:** `C.PREVIEW_AURAS_BY_CLIENT` (`core/Constants.lua:457-503`; HELPFUL 5, HARMFUL 6,
  ENCHANT 3 per client, picked once at load through `NS.Compat.ForClient`) and
  `C.TEXT_SAMPLE_AURAS_BY_CLIENT` (`core/Constants.lua:435-445`). Static tables, deterministic.
- **The held state:** `full` (`/am test full`): `Preview.FullSet` repeats the set to
  `Preview.FULL_COUNT` 16 with the edge rows (12 stacks, 7200 s) (`modules/Preview.lua:131-181`).
- **The read path:** `ContainerClass:ApplyVisibility` → `Preview.Show` → `NS.Style.Element` and the
  style's `FillPreview`, the live render path (`modules/Container.lua:939-945`,
  `modules/Preview.lua:264-285`). Session-only: `resolved` is a module-local cache
  (`modules/Preview.lua:185`).
- **The fade:** none on the test mode's own show (above).

### B. The unlock preview

Not the preview (B1): unlocking leaves live auras drawing and shows only the drag strip, the name label
and the empty-container outline. Unchanged.

### C. The simulator

None. No file loads `LibKa0s-Sim-1.0` for a session, and no `sim` verb, launcher entry or *Sim mode* row
exists. preview-mode makes the simulator a MAY; the earlier bundle's table of event-driven features and
why no scenario can drive them still holds (`docs/test-sim/2026-12-09/02_COVERAGE.md`).

### D. One-shot previews and showcases

- The Text section's Preview box (`settings/Text.lua`, through `C.TEXT_SAMPLE_AURAS`).
- The preset preview on the real screen and the preset picker's test button (test-mode flavors).
- The skin picker's preview, which enters test mode.
- **New:** the preset picker now fades in and out (R4), which is how a player judges the Window tab's
  durations on a window of this addon without a stand-down.

### E. Sample people

None. No placeholder names a person. `tests/test_sample_names.lua` keeps shipped code free of
`Sample…`/`Mock…` person literals, and the new case `tests/test_preview.lua:792` (LibKa0s#138's
real-name guard, `2c236f6`) holds that test mode and the unlocked strips never draw the player's own
name or realm.

### F. Suites

The earlier bundle's list (`tests/test_preview.lua`, `tests/test_preview_currency.lua`,
`tests/test_presets_preview.lua`, `tests/test_anchors_teststrip.lua`, `tests/test_render_coverage.lua`,
`tests/test_sample_names.lua`, the test-mode cases of `tests/test_slash_verbs.lua`,
`tests/test_pages_general.lua`, `tests/test_launcher.lua`, `tests/test_skin_picker.lua`,
`tests/test_disabled.lua`), plus what the release adds:

- `tests/test_fade.lua` (11 cases): the Window tab (`:72`, `:82`, `:104`, `:121`), the preset picker's
  fades (`:138`, `:154`, `:176`, `:202`), and the container's anchor (`:236` stand-down at once and
  stand-up to its opacity, `:261` an opacity change mid-fade, `:281` none under lockdown). Each ramp
  case runs the library's live mode stepped by `W.FadeStep`, so each would go red if the routing went.
  **None turns test mode on**: no case asserts how the placeholders appear or go.
- `tests/test_preview.lua:792`: the real-name guard over test mode and the unlock.
- `tests/test_framepicker.lua`: the adapter over `W.FramePick`, and the own-pick stop.

### G. Smoke rows

All signed off (`pass (owner-marked 2026-12-16)`, `1ef0434`): CONT-17 to CONT-21, CONT-28, CONT-34,
CONT-38, STYLE-32, FOREVER-16, DEGRADED-2, PRESETS-10, PRESETS-24, SKIN-53 (test mode), and the
release's FADE-1 to FADE-9, LAYOUT-40, FILT-68, STYLE-33, TEXT-39, DIAG-23. No row runs test mode
together with the fade: FADE-7 uses "a container that shows auras", that is live auras, and FADE-8
says visibility rules and target swaps "still show and hide auras at once".

### H. Docs

`docs/scope.md:44-48` (the test mode, `full`), `docs/slash-dispatch.md:62`, `:78-90` (the verb and the
strip), `docs/settings-panel.md` (the Window tab), `docs/testing.md` (`tests/test_fade.lua`), the
README's usage. None says how the fade treats the test mode.

## 1.4 The client split

Unchanged since the earlier bundle: each client draws its own placeholder set (TS-1), and both sets are
checked by `tests/test_preview_currency.lua` on either kit profile. The fade, the Window tab and the
frame picker exist on both clients with no client branch; `tests/test_fade.lua` passes under both
profiles (the baseline below), and FADE-1, FADE-2, FADE-3, FADE-6, FADE-7 and LAYOUT-40 name both
clients.

**Currency.** The TOC's `## Interface:` is unchanged since `2.0.0-release` (120107, 16001) and so are the
sets, so the release adds no currency question. One standing note: the frozen Retail table the suite
reads is build 12.1.5.70783, while the TOC names 12.1.7. The ids are long-lived class spells and
CONT-19 passed on the live client; a re-freeze is the seed contract's, not this release's (TS2-4,
deferred).

## 1.5 Secret values and combat

Unchanged for the test mode: it refuses in combat and ends at combat start, so no placeholder ever
meets a secret value. The release adds one combat path, the container fader, which is secure (C4):
`tests/test_fade.lua:281` holds that a stand-up under lockdown neither shows nor fades and waits for the
end, and FADE-8 checks it in game. The fade never reads an aura value, so no secret reaches it.

## 1.7 The baseline

Run 2026-12-16 on `feat/2026-12-16-pre-release` at `677adc2`, through
`~/.claude/dev-copilot/bin/ka0s-bounded`, output in the session scratchpad:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 244 files |
| `lua tests/run.lua` (Retail) | 2676 passed, 0 failed, 1 skipped (2677) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2675 passed, 0 failed, 2 skipped (2677) |

Green on both clients, so Phase 2 can show what it changes.
