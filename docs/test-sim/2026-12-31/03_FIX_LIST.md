# Test and sim mode re-look 2026-12-31: fix list

Nothing to fix.

The code changed since the last re-look, but nothing a container draws did. 77 rows: 48 drawn, 15 covered by a
headless case only, 1 not covered (TS-7), 13 not applicable, the same on both clients.

## Left by the owner

Both need a change to what the addon draws. The owner answered `leave` to each on 2026-12-31: not in this
release. Neither blocks it, and the evidence has not changed, so they are not asked again.

| ID | Question id | Priority | What | Evidence |
|---|---|---|---|---|
| TS-6 | `SIM:2026-12-09:TS-6` | P3 | The Text style's running-out blink does not show in test mode. The time text takes its running-out color but does not blink | `modules/Style_Text.lua:662`, `modules/Style.lua:863` |
| TS-7 | `SIM:2026-12-09:TS-7` | P3 | A placeholder shows no tooltip, so *Tooltip position* cannot be judged in test mode | `modules/Preview.lua:248` |

## Side findings, left alone

- Carried from 2026-12-30, comments only: the comment of `Preview.SetTestMode` sits over `switchTestMode`
  (`modules/Preview.lua:57`), that of `warmOne` over `warmCount` (`modules/Preview.lua:476`), and that of
  `standDown` over `callIf` (`core/LifecycleSetup.lua:112`).

## Upstream items

None.
