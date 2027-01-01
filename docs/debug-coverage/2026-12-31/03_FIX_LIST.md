# Aura Master: debug coverage, fix list, 2026-12-31

Nothing to fix.

The sixteen findings of 2026-12-30 are gone. The code that changed since then brought no new one: a container's own
visibility rule is a reason in `[Visible]` and in the report, a save box writes through the settings seam or the category
registry, and a control refused while the addon is stood down names the control and the hold.

## For LibKa0s

The four findings of 2026-12-30 still read the same in the vendored v1.151.1. The owner said yes to all four, and they are
with the library, so they are not asked again: L-1 (`libs/LibKa0s/DebugLogTiming.lua:122`), L-2
(`libs/LibKa0s/Stepper.lua:238`), L-3 (`libs/LibKa0s/OptionsWidgets.lua:1006`) and L-4 (`libs/LibKa0s/Core.lua:74`). None
blocks this addon. DC-7 took away this addon's one caller that met L-4.

## Side findings

- Five of the 76 frame budgets in `tests/perf_budgets.lua` are over at 44e630d and here, with the same figures:
  `pickerHide` (232 bytes of 200), `filtersTabSituations` (25 widgets of 20), `railLayout` (137745 bytes of 137500),
  `layoutTabPositionandgrowth` (311126 of 310700) and `layoutTabScaleandstrata` (105211 of 105200). They do not hold a commit,
  but the release check needs them inside. No debug line is part of them.
