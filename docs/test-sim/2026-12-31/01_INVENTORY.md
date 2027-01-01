# Test and sim mode re-look 2026-12-31: inventory

`/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.1), run by `/dev-copilot:wow-pre-release` at
`9e2d53e`. The last re-look is `docs/test-sim/2026-12-30/` (`c6914dd`). This bundle reads everything since it,
`c6914dd..9e2d53e`, and re-checks the carried rows.

- **Standard:** Ka0s WoW Addon Standard **v2.153.1**, `preview-mode` and its neighbors fetched from GitHub's
  `master` (`2a41941`). That is the version and commit the last bundle checked against, so its verdicts stand
  wherever the code did not change.
- **Library:** LibKa0s **v1.151.1** (root `CLAUDE.md`), up from v1.150.0. No simulator ships here, so the Sim
  document is not read.
- **Clients:** `retail+forever`. TOC `## Interface: 120107, 16001`, unchanged.
- **Deviations read:** `docs/ARCHITECTURE.md`, `## Documented deviations`. The one row on test mode is unchanged.
- **Earlier answers carried in:** TS-6 and TS-7. The owner answered `leave` to both on 2026-12-31.

## What changed since 2026-12-30

The diff of `core/`, `modules/`, `defaults/` and the TOC was read whole; that of `settings/` in its preview,
filter and shared parts, and for the style pages row by row. `modules/Preview.lua`, `modules/Style.lua` and
the bar and icon stylers did not change.

| Commit | Change | Test or sim impact |
|---|---|---|
| `1f50da7` to `dcdead8`, `b8f736b` | Save boxes on the settings pages, LibKa0s v1.151.1 | None. Settings panel only |
| `3a11397` | Seed lists and the cast-to-aura tables re-validated on 12.1.7.71586 and 1.60.1.71619 | None. The placeholder sets do not read them |
| `4199454` | The Presets tab's preview and **Pick a frame** refuse while the addon is stood down | A start route now refuses where the standard asks it to. Pinned by `test_disabled` |
| `5dd2dff` | The preset picker subscribes when it shows and unsubscribes on every hide | None on what it previews |
| `8c169ed`, `a29dfaf` | `settings/Schema.lua` split, an unused constant removed | None |
| `ff8552b`, `baf1dfd` | Tooltips, labels and graying of settings rows | None. No path, range or default moved, so every option test mode draws is still there |
| `0e28227` | **Container visibility** (`container.filter.visibility`): Always, Only in combat, Only out of combat | New row 77 |
| `1faa3ef` | Debug lines, `ContainerClass:ShouldShow` rebuilt on `HiddenBy`, and the preset preview's log lines | None. `HiddenBy` returns "shown" for test mode and unlocked before it asks any rule, as `ShouldShow` did |

## 1.1 What the addon draws

Rows 1 to 76 of the earlier bundles stand. The span adds one: row 77, a container's own combat rule. It decides
whether a container shows, not how it looks. There is one new event-driven behavior, the container
appearing or leaving as combat starts and ends.

## 1.2 Inventory of test and sim data

The name search was run again: the same files as on 2026-12-30.

- **A. Test mode.** `Preview.SetTestMode(on, why, full)` (`modules/Preview.lua:83`) is still the one switch behind
  every route, session-only, refused in combat and ended by it (`core/AuraMaster.lua:188`). Its data is
  `C.PREVIEW_AURAS_BY_CLIENT` in `core/Constants.lua` and the held `full` state. Both are unchanged constant tables.
- **B. Unlock preview.** Unchanged.
- **C. Simulator.** None.
- **D. One-shot previews.** The preset picker's and the Presets tab's preview, the skin picker's eye, and the
  Text section's Preview box. The Presets tab now refuses while the addon is stood down.
- **E. Sample people.** None. The placeholders name spells.
- **F. Suites.** The preview suites are unchanged. `test_container_visibility` is new, and one of its cases turns
  test mode on over a container its rule hides. `test_disabled` gains the refused Presets tab.
- **G. Smoke rows.** FILT-71 (Container visibility, with test mode on) and STATE-6 (the refused previews) are
  new. Their Results are blank and wait for the owner.
- **H. Docs.** `docs/scope.md`, `docs/slash-dispatch.md`, `docs/data-flow.md` and the README. No behavior of
  test mode that they describe changed.

## 1.4 The client split

Nothing in the span exists on one client only. `tests/test_preview_currency.lua` checks every placeholder and
text sample against its client's newest spell research, still `2026-12-30-retail` (12.1.7.71586) and
`2026-12-30-forever` (1.60.1.71619). All pass on both.

## 1.5 Secret values and combat

Test mode refuses in combat and ends when it starts, so it never draws a secret value. Container visibility
reads the combat state, which is not secret, and reaches the engine through `SetEnabled`.
`test_container_visibility` drives combat starting and ending under lockdown.

## 1.7 Baseline

Run through `ka0s-bounded`, output kept out of the repo.

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua --jobs 4` | 2818 passed, 0 failed, 1 skipped | 2817 passed, 0 failed, 2 skipped |
| `luacheck .` | 0 warnings / 0 errors in 258 files | the same run |
| `python3 -m pytest -q tools/spell-research` | 458 passed | the same run |

Green.
