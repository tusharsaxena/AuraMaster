# 02 — Deviations: Ka0s Aura Master (2026-12-31)

Audited against **Ka0s WoW Addon Standard v2.153.1 (2026-12-30)**. Grades follow `AUDIT.md` step 5:
they measure impact, not how strongly the rule is worded, and each entry names the rule it fails.

## Tally

| | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline (roots only)** | 0 | 2 | 3 | 0 | **5** |
| Total including dependents | 0 | 2 | 4 | 0 | **6** |

| MUST failures | High | Medium | Low | Total |
|---|---|---|---|---|
| **Roots only** | 0 | 1 | 3 | **4** |
| Including dependents | 0 | 1 | 4 | **5** |

`AM-57` is a MUST failure at Medium, so it blocks a release under `releasing-§2.B17`. The other Medium,
`AM-53`, fails a SHOULD.

| ID | Rule | Grade | Strength | State | Headline |
|---|---|---|---|---|---|
| AM-57 | `preview-mode` / `slash-commands-§7` | Medium | MUST | new | Test mode and a Presets tab preview outlive a disable, and a fight |
| AM-53 | `slash-commands-§2` / `slash-commands-§7` | Medium | SHOULD | recurs, ruled yes | Two settings controls start a feature while the addon is disabled |
| AM-52 | `slash-commands-§7` | Low | MUST | recurs, ruled yes | The preset picker's two message subscriptions survive a disable |
| AM-55 | `slash-commands-§7` | Low | MUST | derived from AM-52 | The conformance suite never opens the picker |
| AM-42 | `performance-§10` / `automated-tests-§4` | Low | MUST | recurs, ruled yes | Eleven watch-list files Accepted past the three-release limit |
| AM-25 | `documentation-§3` | Low | MUST | recurs, ruled yes | `## Event Subscriptions` is past the spill threshold |

*Ruled yes* means the owner answered on 2026-12-31 and the chain's `fixes` step has not run yet.

## Roots

### AM-57 — `preview-mode` / `slash-commands-§7`, anti-pattern #80 — **Medium** — MUST (new)

**What is wrong.** Test mode must end when combat starts. The addon does that in its combat handler
(`core/AuraMaster.lua:188`), and a disable unregisters that handler. The stand-down itself does not turn
test mode off (`core/LifecycleSetup.lua:122-146`): it ends the preset picker's own preview, the skin
picker and the frame picker, but not these two.

- **Test mode.** Turn it on, untick *Enabled* in the minimap menu, fight, then switch the addon back on.
  Test mode is still on. When the fight ends, sample auras stand where the player's real ones should be,
  under the test marker, until they turn it off or the next fight starts. A performance capture's hold
  does the same.
- **A preview from General → Presets.** While one is up, the profile holds the preset's containers and
  keeps the player's own in a snapshot. Leaving the tab puts them back, but in combat that is refused with a
  chat line, and the retry at the end of combat is one more handler the disable took away. The profile then
  keeps the preset's containers after the fight, and after the addon is switched on again. Any
  change the player makes to them is thrown away when the next fight, or the next login, puts their own back.

**Why Medium.** A player can reach both today. The first is a normal use of the minimap menu. The second
needs a fight at the wrong moment. The player's own containers are never lost: the snapshot is restored at
the next fight, or at login.

**Why it was missed.** Last time the disabled state was probed from a settled addon and with the picker
open. It was not disabled with test mode or a tab preview up, and neither does the suite.

**Fix direction.** End both in the stand-down, before the visibility pass: restore a preview that is up,
then turn test mode off.

### AM-53 — `slash-commands-§2` / `slash-commands-§7` — **Medium** — SHOULD (recurs)

**What is wrong.** While the addon is disabled its feature verbs refuse, and so does the Test mode checkbox
(`settings/General.lua:159-163`). Two other settings controls start the same features with no check:

- **General → Presets, the Preset and Style dropdowns** (`settings/GeneralPresets.lua:74`). The pick swaps
  the profile's containers for the preset and turns test mode on. Nothing is drawn, yet the tab says
  *Previewing … on your screen in test mode* (`:172`).
- **Containers → Layout, *Pick a frame...*** (`settings/Layout.lua:613`). It closes the settings and starts
  the pick overlay with its `OnUpdate`, though `/am pick` is refused.

**Why it is not part of AM-57.** That one is about what is already on at a disable. This one starts after
it, so ending things in the stand-down does not fix it. Starting the preview here also leads into AM-57's
second case.

**Fix direction.** Give both controls the refusal the Test mode row already has.

### AM-52 — `slash-commands-§7` (*What MUST stand down*) — **Low** — MUST (recurs)

**What is wrong.** The preset picker subscribes to `CONFIG_CHANGED` and `VISIBILITY_CHANGED` when its window
is built (`settings/PresetPicker.lua:710-716`), and nothing keeps the bus target. `standDown` hides the
window (`core/LifecycleSetup.lua:139`) and leaves both subscriptions live until `/reload`. This is
anti-pattern #85's shape on one window.

**Why Low.** No game event reaches either handler. Both messages are the addon's own, and the handlers read
a hidden frame and stop: no write, chat line or frame.

**Fix direction.** Subscribe when the window shows, and unregister on every hide.

- **AM-55 — derived from AM-52 — `slash-commands-§7` (conformance steps 1 and 3) — Low — MUST.** The
  baseline in `tests/test_disabled.lua` never opens the picker, so the suite stays green. Fix it in the same
  change.

### AM-42 — `performance-§10` / `automated-tests-§4`, anti-pattern #53 — **Low** — MUST (recurs)

**What is wrong.** A watch-list entry accepted at three release runs in a row must be fixed or tracked under
an ID with an owner. Eleven entries are past that, and each cell says so itself:

- three releases: `core/Database_Migrations.lua`, `defaults/Presets.lua`, `modules/Anchors.lua`,
  `modules/Container.lua`, `modules/ContainerManager.lua`, `settings/Filters.lua`,
  `tests/test_pages_layout.lua`, `tests/test_presetpicker.lua`, `tests/test_presets_data.lua`,
  `tests/test_slash_verbs.lua`;
- four: `modules/Anchors_Snap.lua`.

`settings/Schema.lua` was re-ruled on 2026-12-08 as *split planned* (AMS-14), and the split is still owed.
No file entered the band since, no function is over CCN 15 and no file is over the cap.

**Fix direction.** As ruled: track the eleven, and split `settings/Schema.lua` if there is room.

### AM-25 — `documentation-§3` (the hub's spill rule) — **Low** — MUST (recurs)

**What is wrong.** `## Event Subscriptions` runs 87 lines (`docs/ARCHITECTURE.md:190-276`). The rule spills a
section past about 60 lines into its topic doc, here `docs/data-flow.md`. The hub is 414 lines against a
guide of about 400, and the spill closes that too.

**Fix direction.** Move the table and its prose to `docs/data-flow.md`.

## Recorded deviations, accepted and not counted

| ID | Rule | Row |
|---|---|---|
| AM-03 | `options-ui-§17` | `docs/ARCHITECTURE.md:406`, 2026-09-12 |
| AM-49 | `frame-layering-§3` | `:407`, 2026-10-24 |
| AM-50 | `skinning-§9` | `:408`, 2026-11-22 |
| AM-56 | `standalone-windows`, *Fading in and out* | `:409`, 2026-12-16 |
| AM-51 | `documentation-§6` | `:410`, 2026-11-06 |

No trigger has fired, and no cited rule has changed.

## Closed since 2026-12-30

- **AM-54:** `DEPENDENCIES.md:116` now reads the tag from `CLAUDE.md`, and `docs/settings-panel.md:168` says 32 rows.

## Checked and not filed

- **Citations of `options-ui-§36` and anti-pattern #151**, the save-box rule. Neither exists in the published
  v2.153.1. Both are in v2.154.0, which sits on a local, unpushed branch of the standards repo. They resolve
  once that is merged, which has to happen before this addon is released.
- **The Name box's own answers.** `set` and `applyDefault` report what happened (`settings/OptionsSetup.lua:196`),
  and `tests/test_save_boxes.lua` proves both, with a *red under* note on each.
- **`C_Timer.After(0, NS.FlushPanelRefresh)`** (`settings/OptionsSetup.lua:488`) is the settings page's own
  next-frame redraw, which `slash-commands-§7` lists among what survives.
- **`SettingsPanel.Close` in `settings/Layout.lua`** runs only after `PickFor`, which refuses in combat.
- **Issues #5, #8 and #20, closed `state:will-not-do`,** depart from no MUST or SHOULD, so none owes a
  register row.
