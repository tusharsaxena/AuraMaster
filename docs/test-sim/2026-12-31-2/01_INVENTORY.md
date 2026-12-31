# Test and sim mode re-look 2026-12-31, second: inventory

`/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), run by `/dev-copilot:wow-pre-release` at
`834ad8c`. The last re-look is `docs/test-sim/2026-12-31/` (`0192ad5`, which read the code up to `9e2d53e`).
This bundle reads everything since it, and re-checks the carried rows.

- **Standard:** Ka0s WoW Addon Standard **v2.154.0** (`e0d5927`). `preview-mode` is the same text as in
  v2.153.1. What changed in v2.154.0 is the save box: options-ui-§36, a part of standalone-windows and
  anti-pattern #151. None of it concerns sample data.
- **Library:** LibKa0s **v1.152.0** (root `CLAUDE.md`), up from v1.151.1. No simulator ships here, so the Sim
  document is not read.
- **Clients:** `retail+forever`. TOC `## Interface: 120107, 16001`, unchanged.
- **Deviations read:** `docs/ARCHITECTURE.md`, `## Documented deviations`. The one row on test mode is unchanged.
- **Earlier answers carried in:** TS-6 and TS-7, both answered `leave` by the owner on 2026-12-31.

## What changed since the last re-look

The diff of `core/`, `modules/`, `settings/` (bar the user categories page), `locales/` and the suites for the
stand-down and the fade was read whole. `defaults/` and the TOC did not change.

| Commit | Change | Test or sim impact |
|---|---|---|
| `bc0b1b1` | LibKa0s v1.152.0; the settings text boxes are AceGUI's own again | None. Settings panel only |
| `bfce4ce` | **A stand-down ends test mode and a Presets tab preview** (AM-57). `Presets.StandDown` runs on `/am disable` and on a performance capture; a restore that combat holds runs when the fight ends | Test mode used to survive a disable. Row 78 is new, row 57 loses its route, and the docs that named it are wrong (TS3-1) |
| `85bdcdb` | Five frame-budget ceilings | None |
| `7534711` | Eight settings rows say which switch they need; the glow's skin color row grays with its switch | None. No path, range or default moved |

## 1.1 What the addon draws

Rows 1 to 77 of the earlier bundles stand. Row 78 is new: the addon stood down while test mode or a preset
preview is up.

## 1.2 Inventory of test and sim data

The name search was run again and finds the same files.

- **A. Test mode.** One switch, `Preview.SetTestMode` (`modules/Preview.lua:83`), session-only, refused in combat.
  Combat ends it (`core/AuraMaster.lua:186`), and now so does a stand-down (`core/LifecycleSetup.lua:142`,
  `modules/Presets.lua:393`). Its data, `C.PREVIEW_AURAS_BY_CLIENT` and the held `full` state, is unchanged
  constant tables.
- **B. Unlock preview.** Unchanged.
- **C. Simulator.** None.
- **D. One-shot previews.** The preset picker's and the Presets tab's preview, the skin picker's eye and the Text
  section's Preview box. The Presets tab's preview now ends with a stand-down.
- **E. Sample people.** None. The placeholders name spells.
- **F. Suites.** `test_disabled` gains three cases for the stand-down, under both holds and with combat holding
  the restore. The TS2-3 case in `test_fade` now starts test mode inside the stand-up's fade.
- **G. Smoke rows.** STATE-7 and STATE-8 are new, with blank Results. FADE-11 was reworded in `bfce4ce`; see TS3-1.
- **H. Docs.** `docs/slash-dispatch.md` still said that test mode survives a stand-down. `docs/scope.md`,
  `docs/settings-panel.md` and `docs/schema.md` named combat as the only thing that ends it. The README's line
  is true as it stands.

## 1.4 The client split

Nothing in the span exists on one client only. `tests/test_preview_currency.lua` passes on both clients against
`2026-12-30-retail` (12.1.7.71586) and `2026-12-30-forever` (1.60.1.71619).

## 1.5 Secret values and combat

Test mode never draws in combat. The one new combat path is the restore of a preset preview held by lockdown when
the addon is disabled in a fight. `test_disabled` drives it with the addon left off and enabled again, and
STATE-8 checks it in game. It reads no aura value, so nothing secret reaches it.

## 1.7 Baseline

Run through `ka0s-bounded`, output kept out of the repo.

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua --jobs 4` | 2788 passed, 0 failed, 1 skipped | 2787 passed, 0 failed, 2 skipped |
| `luacheck .` | 0 warnings / 0 errors in 256 files | the same run |
| `python3 -m pytest -q tools/spell-research` | 458 passed | the same run |

Green.
