# 02 — Deviations: Ka0s Aura Master (2026-12-31, third run)

Audited against **Ka0s WoW Addon Standard v2.154.0 (2026-12-31)**. Grades follow `AUDIT.md` step 5:
they measure impact, not how strongly the rule is worded.

## Tally

| | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline (roots only)** | 0 | 0 | 0 | 1 | **1** |
| Total including dependents | 0 | 0 | 0 | 1 | **1** |

**MUST failures: 0**, counted as roots and with dependents (there are none). Nothing here blocks a release under
`releasing-§2.B17`.

| ID | Rule | Grade | Strength | State | Headline |
|---|---|---|---|---|---|
| AM-59 | `automated-tests-§4` | Info | none failed | recurs, ruled yes | One tracked watch-list file has passed its own re-check trigger |

## Roots

### AM-59 — `automated-tests-§4` (*the watch list's disposition*) — **Info** — no rule failed (recurs)

**What is seen.** The row for `modules/ContainerManager.lua` (`docs/automated-tests/RESULTS.md:227`) says 1119 lines and a
re-check trigger of 1200. The file has 1215.

**State.** The owner ruled on 2026-12-31: *yes, set the new trigger*. The chain's `fixes` step carries it out; until then the row
is as it was. It is not asked again.

**Why Info.** The file is under the 1500-line cap, and its row has an ID and an owner, which is what the rule asks for.

**Fix direction.** Set the new trigger, with the reason and the present figure, in the Disposition cell only.

## Recorded deviations, accepted and not counted

| ID | Rule | Row |
|---|---|---|
| AM-03 | `options-ui-§17` | `docs/ARCHITECTURE.md:333`, 2026-09-12 |
| AM-49 | `frame-layering-§3` | `:334`, 2026-10-24 |
| AM-50 | `skinning-§9` | `:335`, 2026-11-22 |
| AM-56 | standalone-windows, *Fading in and out* | `:336`, 2026-12-16 |
| AM-51 | `documentation-§6` | `:337`, 2026-11-06 |

## Closed since the second run of 2026-12-31

- **AM-57** (Medium, MUST): the stand-down calls `Presets.StandDown` (`core/LifecycleSetup.lua:144`, `modules/Presets.lua:393`), which puts a preview back and turns test mode off. A restore held by combat runs from the pending handler (`core/LifecycleSetup.lua:101`). Three cases in `tests/test_disabled.lua` (`:769`, `:776`, `:787`), two of them under both holds, and this run's own probe, agree.
- **AM-58** (Low, MUST): all 76 checks pass on both client profiles. The header of `tests/perf_budgets.lua` gives each row's old figure, new figure and cause. No time budget moved.

## Checked and not filed

- **The combat-held restore writes stored data on `PLAYER_REGEN_ENABLED` while the addon is disabled.** `slash-commands-§7` bars a write a game event causes. This one finishes the player's own disable: it puts back the containers the player had, on the one registration the section allows for that, and only when the disable came during a fight that already held a preview. The owner ruled this design in with AM-57. Leaving it out would keep the preset's containers in the profile.
- **An `OnUpdate` while debug logging is on.** With `/am debug on`, the library's long-frame watch (`libs/LibKa0s/DebugLogTiming.lua:205`) keeps running after a disable. The player turned that tool on, it ends with the session, it belongs to a verb that has to stay live, and it stores nothing. It is off by default.
- **`C_Timer.After(0, …)`** (`settings/OptionsSetup.lua:461`) is the settings page's own next-frame redraw, which `slash-commands-§7` lists among what survives.
- **The preset picker's second line, *Ka0s Aura Master*** (`settings/PresetPicker.lua:647`) names the owner inside the window. standalone-windows, *Title text*, says such a line keeps the brand.
- **The new-category box beside a *Create* button** is on a settings page, outside the save-box rule.
- **Issues #5, #8 and #20, closed `state:will-not-do`,** depart from no MUST or SHOULD, so none owes a register row. Issue #29 is closed and still labeled `state:untriaged`, an ordinary stray for the next issue pass.
