# Test and sim mode re-look 2026-12-30: fix list

Nothing to fix.

The code changed since the last re-look, but nothing a container draws did. The placeholder sets pass the
currency check against both clients' newest builds. 76 rows: 48 drawn, 15 covered by a headless case only,
1 not covered (TS-7), 12 not applicable, the same on both clients.

## Closed since the last bundle

| ID | What | How |
|---|---|---|
| TS2-4 | The currency suite read a Retail 12.1.5 freeze while the TOC names 12.1.7 | `docs/spell-research/2026-12-30-retail/` (12.1.7.71586, `0efcafc`). The suite picks the newest freeze by itself, and passes |

## Left for later

Both need a change to what the addon draws, so the owner rules them. Neither blocks the release. They were
first listed in `docs/test-sim/2026-12-09/03_FIX_LIST.md` and keep that date in their question id.

| ID | Question id | Priority | What | Evidence | Reason it is left |
|---|---|---|---|---|---|
| TS-6 | `SIM:2026-12-09:TS-6` | P3 | The Text style's running-out blink does not show in test mode. The time text takes its running-out color but does not blink | `modules/Style_Text.lua:661`, `modules/Style.lua:863` | The live blink is the game's own curve. A loop of ours for test mode could look different from the real one, and the color, the part a player picks, already shows |
| TS-7 | `SIM:2026-12-09:TS-7` | P3 | A placeholder shows no tooltip, so *Tooltip position* cannot be judged in test mode | `modules/Preview.lua:248` | It adds hover handling to frames that today only stop the hover from reaching the world, and *Tooltips in combat* could still not be shown, because test mode ends in combat |

## Side findings, left alone

- `14532d7` put three new helper functions between an older function and its comment. The comment of
  `Preview.SetTestMode` now sits over `switchTestMode` (`modules/Preview.lua:57`), that of `warmOne` over
  `warmCount` (`modules/Preview.lua:476`), and that of `standDown` over `callIf`
  (`core/LifecycleSetup.lua:112`). Comments only; nothing a player sees.

## Upstream items

None.
