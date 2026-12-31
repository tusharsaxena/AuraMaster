# 02 — Deviations: Ka0s Aura Master (2026-12-31, second run)

Audited against **Ka0s WoW Addon Standard v2.153.1 (2026-12-30)**. Grades follow `AUDIT.md` step 5:
they measure impact, not how strongly the rule is worded, and each entry names the rule it fails.

## Tally

| | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline (roots only)** | 0 | 1 | 1 | 1 | **3** |
| Total including dependents | 0 | 1 | 1 | 1 | **3** |

| MUST failures | High | Medium | Low | Total |
|---|---|---|---|---|
| **Roots only** (there are no dependents) | 0 | 1 | 1 | **2** |

`AM-57` is a MUST failure at Medium, so it blocks a release under `releasing-§2.B17` until it is fixed.

| ID | Rule | Grade | Strength | State | Headline |
|---|---|---|---|---|---|
| AM-57 | `preview-mode` / `slash-commands-§7` | Medium | MUST | recurs, ruled yes | Test mode and a Presets tab preview outlive a disable, and a fight |
| AM-58 | `performance-§13` | Low | MUST | new | Five frame-budget ceilings are over |
| AM-59 | `automated-tests-§4` | Info | none failed | new | One tracked watch-list file has passed its own re-check trigger |

*Ruled yes* means the owner answered on 2026-12-31 and the chain's `fixes` step has not carried it out yet.

## Roots

### AM-57 — `preview-mode` / `slash-commands-§7`, anti-pattern #80 — **Medium** — MUST (recurs)

**What is wrong.** Test mode must end when combat starts. The addon does that in its combat handler
(`core/AuraMaster.lua:188`), and a disable unregisters that handler. The stand-down itself does not turn test mode
off (`core/LifecycleSetup.lua:122-146`). That file has not changed since the last audit, and the probe gives the same answer.

- **Test mode.** Turn it on, disable the addon, enable it again: it is still on. If a fight came between, sample auras
  stand where the player's real ones should be when the fight ends.
- **A preview from General → Presets.** It stays up through a disable and an enable, with the preset's containers in the
  profile. The player's own come back at the next fight or login, and any change made meanwhile is lost.

**What changed.** A preview can no longer be **started** while the addon is disabled or under a capture (`AM-53`,
closed). One that is already up still gets through.

**Fix direction.** End both in the stand-down, before the visibility pass: restore a preview that is up, then turn
test mode off.

### AM-58 — `performance-§13` (*A release check*), anti-pattern #137 — **Low** — MUST (new)

**What is wrong.** `tests/perf.lua` exits 1: five of its 76 checks are over a ceiling. Two runs gave the same five
figures. All 76 passed at the last audit's commit.

| Check | Figure | Ceiling | Moved by |
|---|---|---|---|
| `pickerHide` | 232 bytes | 200 | `5dd2dff` (AM-52): hiding the picker now drops its subscriptions; 168 before |
| `filtersTabSituations` | 25 widgets | 20 | `0e28227` (D-2): the *Combat* heading and *Container visibility*; 19 before |
| `railLayout` | 137745 bytes | 137500 | `ff8552b` (D-4): every row's tooltip says its default; 136785 before |
| `layoutTabPositionandgrowth` | 311126 bytes | 310700 | the same; 308486 before |
| `layoutTabScaleandstrata` | 105211 bytes | 105200 | the same; 104251 before |

Each commit did work the owner had asked for, and none moved its ceiling, which `tests/perf_budgets.lua:42-43` says it must.

**Why Low.** No player can feel it. Every check is far inside its time budget. It still matters at release: a run
over a ceiling is `perf` not passing, and that holds the tag back on its own checklist row.

**Fix direction.** Look at the first two before touching a number. Then re-pin what is explained, under the owner's
standing ruling for such ceilings.

### AM-59 — `automated-tests-§4` (*the watch list's disposition*) — **Info** — no rule failed (new)

**What is seen.** AM-42 was closed by tracking eleven long files, each with its own re-check trigger. For
`modules/ContainerManager.lua` that is 1200 lines (`docs/automated-tests/RESULTS.md:227`). The debug commit `1faa3ef` took
the file from 1119 lines to 1215 later the same morning, so the trigger has fired and the row still says 1119.

**Why Info.** The file is under the cap, and its row has an ID and an owner, which is what the rule asks for. What is
owed is the second look the row promised. The other ten are under their triggers; `modules/Anchors.lua` is closest, at
1414 of 1425.

**Fix direction.** Set a new trigger and say why, or cut at the seam the row names, the preview snapshot and its restore. That
cut would leave the registry with two writing files where its documents name one.

## Recorded deviations, accepted and not counted

| ID | Rule | Row |
|---|---|---|
| AM-03 | `options-ui-§17` | `docs/ARCHITECTURE.md:333`, 2026-09-12 |
| AM-49 | `frame-layering-§3` | `:334`, 2026-10-24 |
| AM-50 | `skinning-§9` | `:335`, 2026-11-22 |
| AM-56 | `standalone-windows`, *Fading in and out* | `:336`, 2026-12-16 |
| AM-51 | `documentation-§6` | `:337`, 2026-11-06 |

No trigger has fired, and no cited rule has changed.

## Closed since the first run of 2026-12-31

- **AM-52 and AM-55:** the picker subscribes when it shows and drops both on every hide (`settings/PresetPicker.lua:845`, `:896`). Two cases in `tests/test_disabled.lua` prove it, one of them mid-fade.
- **AM-53:** both controls refuse on one line, the right one for each hold (`settings/GeneralPresets.lua:98`, `settings/Layout.lua:615`).
- **AM-25:** `## Event Subscriptions` is 13 lines, and the table is in `docs/data-flow.md`.
- **AM-42:** ten of the eleven files are tracked and within their triggers; the eleventh is `AM-59`. `settings/Schema.lua` is split.

## Checked and not filed

- **`C_Timer.After(0, …)`** (`settings/OptionsSetup.lua:461`) is the settings page's own next-frame redraw, which `slash-commands-§7` lists among what survives. That and the library's stepped draw of an open settings page are the only timers seen armed after a disable.
- **Frames that still read as shown after a disable** on the test mocks: the library's own text measurer and font preload, and two bare event frames from `modules/EmptyWatch.lua` with nothing registered. None draws anything.
- **The save-box references** the last audit noted are gone with the save boxes, so nothing here waits for standard v2.154.0.
- **`SettingsPanel.Close`** (`settings/Layout.lua:619`) runs only after `PickFor`, which refuses in combat.
- **Issues #5, #8 and #20, closed `state:will-not-do`,** depart from no MUST or SHOULD, so none owes a register row.
