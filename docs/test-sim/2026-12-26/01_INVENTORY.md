# Test and sim mode re-look 2026-12-26: inventory

`/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0), Phase 1 (research), run on branch
`feat/2026-12-26-release` at `ecdd430`, read-only on addon code.

**Why now.** The owner asked on 2026-12-26 to "regenerate test/sim mode data for all addons in the
roster", ahead of a release of every addon. The last deep re-look is `docs/test-sim/2026-12-16/`
(TS2, merged with release 2.1.0 on 2026-12-17). This bundle reads everything since the
`2.1.0-release` tag and re-checks the earlier matrix against today's code.

- **Standard:** Ka0s WoW Addon Standard **v2.142.0 (2026-12-26)**, read from the sibling
  `../WowAddonStandards` checkout, clean, HEAD `10ff37b` equal to `git ls-remote origin master`:
  `standards/STANDARDS.md`, then by its Sections list preview-mode and its neighbors (options-ui,
  launcher, slash-commands, skinning, standalone-windows, frame-layering, compat, clients,
  client-quirks, forever-quirks, events-frames-taint, localization, savedvariables, library-stack,
  testing, automated-tests, documentation, anti-patterns). preview-mode is unchanged in substance
  since v2.133.0.
- **Library:** LibKa0s **v1.142.0** (root `CLAUDE.md` provenance line). This addon ships **no
  simulator** (no `LibKa0s-Sim-1.0` consumer under `core/`, `modules/` or `settings/`), so the Sim
  document is not read; preview-mode's *The in-game simulator* is n/a.
- **Clients:** `retail+forever` (`scripts/roster_clients.py AuraMaster`). TOC `## Interface: 120107,
  16001` (unchanged since `69a4614`, 2026-12-10).
- **Deviations read:** `docs/ARCHITECTURE.md` → `## Documented deviations`; none touches test mode.
- **Previous answers:**
  - `docs/test-sim/2026-12-16/`: TS2-1 (`992ec4b`), TS2-2 (`0188acd`), TS2-3 landed. **Deferred:**
    TS2-4 (currency suite frozen at Retail build 12.1.5), TS-6 (Text running-out blink in test mode),
    TS-7 (placeholder tooltips).
  - `docs/automated-tests/20261217-221938/ANALYSIS.md` → `## Preview and simulation data`: the 2.1.0
    answer, **Refreshed**.

## What changed since 2.1.0-release (`2.1.0-release..ecdd430`)

The diff of `core/`, `modules/`, `settings/`, `locales/` and `defaults/` was read whole (22 files,
+756/−46).

| Commit(s) | Change | Player-visible? | Test/sim impact |
|---|---|---|---|
| `1d613d4`, `ff8921d` (PL-R STEP) | **Test mode's stepped fill**: inside an all-container pass, containers are dressed in the switch's frame up to `SYNC_SLICE` 24 placeholders / `SYNC_CONTAINERS` 4 containers, the rest queued and dressed `STEP_SLICE` 12 a frame through `LibKa0s-Stepper-1.0` (`modules/Preview.lua:293-577`); a queued container's extent is placed at once (`Preview.Extent`) and its strips measure it (`modules/Anchors.lua:1024-1030`); `Preview.Hide` dequeues; `Preview.CancelFill` at the stand-down (`core/LifecycleSetup.lua`) | Yes: test mode on / FULL fills over a few frames on large profiles | **The subject of this re-look** (fidelity: every placeholder still reaches the same `dress` → `Style.Element` → `FillPreview` path) |
| `8b50a7a` (PL-R IDLE) | **Idle warm**: each container's placeholder pool built and parked out of combat a few seconds after the world entry (`Preview.StartWarm`, `Preview.QueueWarm`) | No (prebuilt frames) | Same frames, same styler; nothing drawn |
| `8853b0d` (PL-R) | Preset write as one registry change (`ContainerManager.Batch`); the preset picker's **Filling the preview...** loading line and folded quick picks (`settings/PresetPicker.lua`) | Yes: the picker's status line | The picker's preview is a test-mode flavor; its containers land through the stepped fill |
| `8df5b6d` (PL-R) | The apply pass in slices (`CM.APPLY_SLICE` 4, `CM.APPLY_WHOLE` 8), which queues every preview dress (`Preview.QueueAll`) | Redraws over a few frames | Same dress path |
| `44c0c7d` (IR-R) | **Icon art cropped 0.08 through the library** (`modules/Style.lua:265`, `modules/Style_Icons.lua:85-94`: `NS.IconFloor`, `NS.CropIcon`, a non-square element's sub-rect) | Yes: every aura icon, placeholders included | Placeholders go through `Style.Element` like live auras, so test mode draws the crop |
| `0294086` (#160), `aa20bd6`, `4c86e9d` | Filters keeps its tabs; Spell categories paged; measures | Settings panel | None (no test-mode row there) |
| `3b63320` | Only the running client's seed tables stay reachable (`defaults/Categories.lua`, `defaults/CastToAura_Forever.lua`) | No | `C.PREVIEW_AURAS_BY_CLIENT` untouched (`core/Constants.lua:457-503`) |
| timing (`OpenTimer` on `Preview.SetTestMode`, `Presets.Apply`) | [TIMING] lines | Debug console | None |
| re-vendors v1.137.0 … v1.142.0, docs | | | None |

## 1.1 What the addon draws

Unchanged since `docs/test-sim/2026-12-16/01_INVENTORY.md` (rows 1 to 67) apart from the states the
span adds:

- **Test mode, mid-fill:** on a profile past the slice (Advanced, 20 containers) some containers show
  their placeholders and the rest show their strips over an empty extent for a frame or two; FULL
  sets (16) dress over two steps and show only once complete.
- **Preset picker preview landing:** the status line reads *Filling the preview...* while
  `CM.Busy()` or `Preview.Filling()`.
- **Icon crop:** placeholder and live icons cropped at least 0.08; non-square elements cropped to the
  element's aspect.

Event-driven features: unchanged. Test mode ends on combat (`core/AuraMaster.lua`'s
`PLAYER_REGEN_DISABLED` → `Preview.SetTestMode(false)`), which is the same call that cancels the
queue.

## 1.2 Inventory of test and sim data

Discovery re-run at `ecdd430` (playbook name pattern and switch/builder grep outside `libs/`,
`tests/_kit/`, `docs/`).

- **A. Test mode.** `Preview.SetTestMode(on, why, full)` (`modules/Preview.lua:63-90`), driven by
  `/am test on|full|off`, Master controls *Test mode*, the launcher entry and the skin picker's eye;
  ended by its switch, combat start and *Reset all settings*; session-only (`NS.State.testMode`).
  Data sets: `C.PREVIEW_AURAS_BY_CLIENT.retail` / `.forever` (`core/Constants.lua:457-503`), real
  class spell ids per client, read through `Preview.AurasFor` / `Preview.Placeholders`; the FULL set
  (16). Deterministic (constant tables). Unchanged by the span.
- **B. Unlock preview.** The unlocked strips and drag handles over each container's placeholder
  extent (`modules/Anchors.lua` `previewBlock`, now counting a queued container).
- **C. Simulator.** None.
- **D. One-shot previews.** The preset picker's preview (`Presets.BeginPreview`, drawn in test mode,
  so every container carries the test strip); the skin picker's eye.
- **E. Sample people.** None: the placeholders name spells, not people (`K:test_preview` real-name
  guard, row 67).
- **F. Suites.** New since 2.1.0: `tests/test_preview_stepped.lua` (10 cases: one slice then a step
  a frame; queued extent; test mode off cancels; FULL over two steps; part-dressed FULL hidden until
  complete; starters in one frame; stand-down cancels; queued strips span the block; a raising
  container still closes the pass; at most `SYNC_CONTAINERS`), `tests/test_preview_warm.lua` (5
  cases), `tests/perf_budgets.lua`. The 2026-12-16 suites (`test_preview.lua`,
  `test_preview_currency.lua`, `test_presets_preview.lua`, `test_fade.lua`,
  `test_sample_names.lua`) are unchanged and green.
- **G. Smoke rows.** New: PLR-1 (test mode at 20, both clients), PLR-2 (combat during the fill),
  PLR-3 (idle warm), PLR-4 (picker loading line), PLR-5, PLR-6, PLR-7, PLR-11; IRR-1 to IRR-4 (icon
  crop in test mode, non-square). All `owner reported pass (2026-12-25)` (PRR3-SMOKE, `23135a1`).
- **H. Docs.** `docs/scope.md`, `docs/slash-dispatch.md`, README Usage (sub-sections, `a486815`).

## 1.4 The client split

No feature in the span is one-client. The placeholder sets are per client and unchanged; the stepped
fill and the crop run the same on both (PLR-1, PLR-3, PLR-6, IRR-1, IRR-4 run on both). Currency:
the ids are long-lived class spells checked by `tests/test_preview_currency.lua` against
`docs/spell-research/2026-11-15-retail/raw/` (build 12.1.5.70783) and
`docs/spell-research/2026-11-14-forever/raw/`; the TOC targets 120107 / 16001. The Retail freeze
predating 12.1.7 is TS2-4, still deferred.

## 1.5 Secret values and combat

Unchanged: aura durations, stacks and amounts arrive secret on Retail in combat and the kit's secret
simulator drives the live paths; test mode refuses in combat and ends on combat start, so a queued
fill is dropped by the same `Preview.Hide` the switch-off case pins
(`K:test_preview_stepped` *test mode off cancels what is still queued*; `M:PLR-2`). The warm is held
in combat (`K:test_preview_warm` *combat holds the warm*).

## 1.7 Baseline

Through `~/.claude/dev-copilot/bin/ka0s-bounded`, output in the session scratchpad:

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua --jobs auto` | 2733 passed, 0 failed, 1 skipped (2734) | 2732 passed, 0 failed, 2 skipped (2734) |
| `luacheck .` | 0 warnings / 0 errors in 252 files | (one run) |

Green.
