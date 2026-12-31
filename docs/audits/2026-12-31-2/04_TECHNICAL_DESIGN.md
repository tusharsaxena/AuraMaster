# 04 — Technical design: Ka0s Aura Master (2026-12-31, second run)

Keyed to `02_DEVIATIONS.md`. Nothing here moves a stored path or needs a migration.

## AM-57 — end test mode and a tab preview in the stand-down

- **Before:** test mode, and a preview started on General → Presets, stay on through a disable, and combat can no longer
  end them.
- **After:** a disable or a capture's hold puts the player's containers back and turns test mode off. The addon always comes
  back showing live auras.
- **Shape:** one function in `modules/Presets.lua`, for example `Presets.StandDown`, called from `standDown` through
  `callIf`, after `HidePresetPicker` and before `CancelFill` and `applySecure`:
  - with a preview up, `EndPreview(false)`, which also turns test mode off;
  - otherwise `NS.Preview.SetTestMode(false, "stood down")`.
- **A preview up in combat.** `EndPreview` refuses there. `OnCombatStart` leaves one only when the restore had to wait,
  with test mode already off, so the disable must not lose the wait. Restore it from the pending path that already
  finishes a stand-down after combat (`holdPending`), and make that path run whenever a restore is owed, not only when
  hiding was refused.
- **Risks:**
  - The restore must not build containers for a stood-down addon. `CM.Sync` already waits while down; assert it.
  - A performance capture started in test mode now ends it. That is right: placeholders would skew the capture.
- **Tests**, in `tests/test_disabled.lua`, each red with the call removed:
  - test mode on, disable: `NS.State.testMode` is false; and again under the `perf` hold;
  - a tab preview up, disable: the stored container names equal the ones before it, and `IsPreviewing()` is false;
  - a preview held by combat, disable during the fight, combat ends: restored, and the pending registration gone.
- **Smoke:** one row each for test mode and the preview, on Retail and on WoW Forever, with a blank `Result:`.

## AM-58 — five ceilings

- **Before:** the offline performance run fails on five ceilings.
- **After:** it passes, and each number that moved has its reason beside it.
- **Order:** do this after AM-57, which changes the picker's neighbors and may move a figure again.
- **`pickerHide`** (+64 bytes): find what allocates. Dropping two subscriptions should cost nothing the addon owns, so it may be
  the kit's own registry. If the addon's code allocates, fix it. If not, re-pin and say so.
- **`filtersTabSituations`** (+6 widgets): one heading and one dropdown should not need six. Count them by type. If one
  render call for the new row avoids an extra group or spacer, use it; if they are the grid's normal cost, re-pin.
- **The three Layout rows** (+960, +2640 and +960 bytes): the default sentence on every row. Re-pin at the measured figure plus
  about 2%.
- Measure on both kit profiles and take the larger. Add one dated `RE-PINNED` note to `tests/perf_budgets.lua`, as the file
  does already. No time budget changes.

## AM-59 — the second look ContainerManager is owed

- **Before:** the row says 1119 lines and a trigger of 1200. The file has 1215.
- **After:** the file is under its trigger, or the row carries a new one with a reason.
- **Shape of the cut:** `CM.Snapshot`, `CM.RestoreSnapshot` and `SNAPSHOT_FIELDS` (`modules/ContainerManager.lua:870-905`) into a
  sibling that loads after it. They read the profile and call public functions only. That alone gives about 1175 lines. The new log
  helpers (`hiddenList`, `traceVisible`, `traceApplied`) are the next cut, worth about 65 more, and share the pass's locals.
- **Risk:** `docs/ARCHITECTURE.md` and `docs/schema.md` name `modules/ContainerManager.lua` as the registry's one writer.
  A restore in a sibling makes that two files, so the naming has to say so in the same commit.
- **The other way:** set the trigger to 1300 and say that the growth was the owner's debug lines, not new behavior.
