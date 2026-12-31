# Test and sim mode re-look 2026-12-31, second: fix list

One row, in the docs. No sample data or addon code needs a change. 78 rows: 48 drawn, 15 covered by a headless
case only, 1 not covered (TS-7), 14 not applicable, the same on both clients.

| ID | Priority | What | Kind | Clients |
|---|---|---|---|---|
| TS3-1 | P3 | The docs still describe test mode surviving a stand-down, and FADE-11 cannot be checked as reworded | doc, smoke | both |

## TS3-1

- **Evidence:** `docs/slash-dispatch.md:102` said "Test mode survives a stand-down", which `bfce4ce` made false.
  `docs/scope.md:45`, `docs/settings-panel.md:179` and `docs/schema.md:258` named combat as the only end. FADE-11
  promises a check that needs no live auras, but its new wording left nothing drawn to watch, and it kept the
  owner's pass of 2026-12-17, which was given for other steps.
- **Fix:** correct the four docs. Give FADE-11 a route that works, `/am enable` and `/am test` in one macro, with a
  one-second fade so it can be seen, and clear its Result.
- **Pinned by:** the TS2-3 case of `tests/test_fade.lua`, already there. The macro's route, both commands in one
  frame, was tried headless: one fade, on the container, to its own opacity. No new case, because the code does
  not change.
- **Smoke owed:** FADE-11.

## Left by the owner

Both need a change to what the addon draws. The owner answered `leave` to each on 2026-12-31. The evidence has
not changed, so they are not asked again.

| ID | Question id | Priority | What | Evidence |
|---|---|---|---|---|
| TS-6 | `SIM:2026-12-09:TS-6` | P3 | The Text style's running-out blink does not show in test mode | `modules/Style_Text.lua:662`, `modules/Style.lua:863` |
| TS-7 | `SIM:2026-12-09:TS-7` | P3 | A placeholder shows no tooltip, so *Tooltip position* cannot be judged in test mode | `modules/Preview.lua:248` |

## Side findings, left alone

- Comments only, carried: the comment of `Preview.SetTestMode` sits over `switchTestMode`
  (`modules/Preview.lua:57`), that of `warmOne` over `warmCount` (`modules/Preview.lua:476`), and that of
  `standDown` over `callIf` (`core/LifecycleSetup.lua:112`).
- Comment only, new: `settings/General.lua:42` lists what ends test mode and leaves out the stand-down.

## Upstream items

None.
