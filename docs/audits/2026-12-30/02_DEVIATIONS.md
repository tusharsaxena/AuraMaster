# 02 — Deviations: Ka0s Aura Master (2026-12-30)

Audited against **Ka0s WoW Addon Standard v2.153.1 (2026-12-30)**. Grades follow `AUDIT.md` step 5:
they measure impact, not how strongly the rule is worded, and each entry names the rule it fails.

## Tally

| | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline (roots only)** | 0 | 1 | 4 | 0 | **5** |
| Total including dependents | 0 | 1 | 5 | 0 | **6** |

| MUST failures | High | Medium | Low | Total |
|---|---|---|---|---|
| **Roots only** | 0 | 0 | 4 | **4** |
| Including dependents | 0 | 0 | 5 | **5** |

The one Medium, `AM-53`, fails a SHOULD. No MUST failure is Medium or higher, so nothing here blocks a
release under `releasing-§2.B17`.

| ID | Rule | Grade | Strength | State | Headline |
|---|---|---|---|---|---|
| AM-53 | `slash-commands-§2` / `slash-commands-§7` | Medium | SHOULD | new | Two settings controls start a feature while the addon is disabled |
| AM-52 | `slash-commands-§7` | Low | MUST | new | The preset picker's two message subscriptions survive a disable |
| AM-55 | `slash-commands-§7` | Low | MUST | derived from AM-52 | The conformance suite never opens the picker |
| AM-42 | `performance-§10` / `automated-tests-§4` | Low | MUST | recurs, wider | Eleven watch-list files Accepted past the three-release limit |
| AM-25 | `documentation-§3` | Low | MUST | recurs, narrower | `## Event Subscriptions` is past the spill threshold |
| AM-54 | `documentation-§7` / `documentation-§5` | Low | MUST | new | Two stale facts in the live docs |

## Roots

### AM-53 — `slash-commands-§2` / `slash-commands-§7` — **Medium** — SHOULD (new)

**What is wrong.** While the addon is disabled, its feature verbs answer with the refusal line and do
nothing. So does the Test mode checkbox (`settings/General.lua:159-163`). Two other settings controls
start the same features with no check:

- **General → Presets, the Preset and Style dropdowns** (`settings/GeneralPresets.lua:74`). The pick
  swaps the profile's containers for the preset and turns test mode on. Nothing is drawn, because the
  show ladder refuses at step 0. Yet the tab says *Previewing … on your screen in test mode*
  (`:172`). Leaving the tab restores the containers.
- **Containers → Layout, *Pick a frame...*** (`settings/Layout.lua:613`). It closes the settings and
  starts the pick overlay with its `OnUpdate`, though `/am pick` is refused. The file's own comment says
  a stood-down addon runs none (`modules/FramePicker.lua:93`).

**Why Medium.** A player can reach the first one today and is told something false. No data is lost.

**Why SHOULD.** The refusal rule is written for feature verbs, and `slash-commands-§7` asks other refusal
sites to use the same line. The standard has no MUST that a settings button refuses.

**Fix direction.** Give both controls the refusal the Test mode row already has.

### AM-52 — `slash-commands-§7` (*What MUST stand down*) — **Low** — MUST (new)

**What is wrong.** The preset picker subscribes to `CONFIG_CHANGED` and `VISIBILITY_CHANGED` when its
window is built (`settings/PresetPicker.lua:710-716`). The bus target is a local that nothing keeps, so
nothing can unregister it. `standDown` hides the window (`core/LifecycleSetup.lua:139`) and leaves both
subscriptions live. They stay until `/reload`, once the player has opened the picker in that session or a
new profile has shown it. The rule wants every message registration gone, not gated. This is
anti-pattern #85's shape on one window.

**Not the recorded question.** `slash-commands-§7` leaves a *settings panel's* refresh subscription
unruled. The picker is a standalone window, so that does not cover it.

**Why Low.** No game event reaches either handler. Both messages are the addon's own, and while disabled
only a player's settings change sends one. The handlers read a hidden frame and stop: no write, chat line
or frame. The usual Medium for live registrations is for ones the game dispatches.

**Fix direction.** Subscribe when the window shows, and unregister on every hide.

- **AM-55 — derived from AM-52 — `slash-commands-§7` (conformance steps 1 and 3) — Low — MUST.** The
  baseline in `tests/test_disabled.lua` never opens the picker, so `R_on` misses its two subscriptions
  and the suite stays green. Fix it in the same change, by opening the picker before the baseline.

### AM-42 — `performance-§10` / `automated-tests-§4`, anti-pattern #53 — **Low** — MUST (recurs, wider)

**What is wrong.** A watch-list entry accepted at three release runs in a row must be fixed or turned into
a tracked deviation with an ID and an owner. Eleven entries are past that, and each cell says so itself
(*a fix or a tracked deviation ID is now owed*):

- three releases (2.0.0, 2.1.0, and 2.1.1 with 2.2.0 as one): `core/Database_Migrations.lua`,
  `defaults/Presets.lua`, `modules/Anchors.lua`, `modules/Container.lua`, `modules/ContainerManager.lua`,
  `settings/Filters.lua`, `tests/test_pages_layout.lua`, `tests/test_presetpicker.lua`,
  `tests/test_presets_data.lua`, `tests/test_slash_verbs.lua`;
- four (from 1.1.0): `modules/Anchors_Snap.lua`.

A twelfth, `settings/Schema.lua`, was re-ruled on 2026-12-08 as *split planned* (AMS-14). It has since
shipped in 2.0.0, 2.1.0 and 2.2.0 with the split still owed.

`modules/FilterCompiler.lua` and `settings/GeneralSpells.lua` are at their first release run and owe
nothing yet. No function is over CCN 15 and no file is over the cap.

**Fix direction.** Rule each entry once: split it, or record it under this ID with an owner and a trigger.

### AM-25 — `documentation-§3` (the hub's spill rule) — **Low** — MUST (recurs, narrower)

**What is wrong.** `## Event Subscriptions` runs 87 lines (`docs/ARCHITECTURE.md:190-276`). The rule
spills a section past about 60 lines into its topic doc, here `docs/data-flow.md`, and leaves a summary and
one link. It was 62 lines on 2026-12-08; the frame-paced work added the rest. The hub is 414 lines against
a SHOULD of about 400. The spill closes that too. The two sections this ID named last time are fixed.

**Fix direction.** Move the table and its prose to `docs/data-flow.md`.

### AM-54 — `documentation-§7` / `documentation-§5` — **Low** — MUST (new)

**What is wrong.** Two facts did not move with the re-vendors of 2026-12-28 to 2026-12-30:

- `DEPENDENCIES.md:115` verifies the LibKa0s checkout with `v1.145.0` and calls it *the tag on CLAUDE.md's
  Bundles line*. That line says v1.150.0 (`CLAUDE.md:36`).
- `docs/settings-panel.md:152` heads General with **31 rows**, a figure its line 4 dates to 2026-12-28. The
  schema holds **32**, as `docs/schema.md:273` says.

**Fix direction.** Correct both. Word the first so it does not name a tag.

## Recorded deviations, accepted and not counted

| ID | Rule | Row |
|---|---|---|
| AM-03 | `options-ui-§17` | `docs/ARCHITECTURE.md:406`, 2026-09-12 |
| AM-49 | `frame-layering-§3` | `:407`, 2026-10-24 |
| AM-50 | `skinning-§9` | `:408`, 2026-11-22 |
| AM-56 | `standalone-windows`, *Fading in and out* | `:409`, 2026-12-16 (first audit to see it) |
| AM-51 | `documentation-§6` | `:410`, 2026-11-06 |

No trigger has fired, and no cited rule has changed in a way that makes a row unnecessary.

## Closed since 2026-12-08

- **AM-31:** two sighted release runs were recorded since; staleness now is only mid-cycle.
- **AM-41:** the skin offers run on cancelable timers and are canceled at stand-down (`core/SkinSetup.lua:489`).
- **AM-43:** the counts it named are dated or gone. The one wrong count left is in AM-54.
- **AM-44, AM-45:** `forever-probes.md`, `known-limitations.md` and `taint.md` are in the documentation map.
- **AM-46:** `pytest` is in `DEPENDENCIES.md` and `docs/testing.md`.
- **AM-47:** step 6 of the conformance suite now proves each event reached a handler.
- **AM-48:** no new file under `docs/superpowers/` breaks the naming shape.

## Checked and not filed

- **`SettingsPanel.Close` in `settings/Layout.lua`** runs only after `PickFor`, which refuses in combat.
- **The bare `C_Timer.After(0)` at `settings/OptionsSetup.lua:461`** is the panel's own next-frame redraw,
  which `slash-commands-§7` lists among what survives.
- **Issues #5, #8 and #20, closed `state:will-not-do`,** are declined features and one declined MAY. None
  departs from a MUST or a SHOULD, so none owes a register row.
- **The time figures in the frame budgets** went over in two of four runs, on different checks, with a load
  average of 10 to 17 from other work. The byte, call and frame counts passed every time.
  `testModeFill20` is worth watching: 8.8 to 10.3 ms against 10.
