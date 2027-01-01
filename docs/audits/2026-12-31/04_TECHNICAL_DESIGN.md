# 04 — Technical design: Ka0s Aura Master (2026-12-31)

Keyed to `02_DEVIATIONS.md`. Nothing here moves a stored path or needs a migration.

## AM-57 — end test mode and a tab preview in the stand-down

- **Before:** `standDown` ends the picker's preview, the skin picker and the frame picker. Test mode and a
  preview started on General → Presets stay on, and combat can no longer end them.
- **After:** a disable or a capture's hold puts the player's containers back and turns test mode off. The
  addon comes back showing live auras.
- **Shape:** one function in `modules/Presets.lua`, for example `Presets.StandDown`, called from `standDown`
  through `callIf`, after `HidePresetPicker` and before `CancelFill` and `applySecure`:
  - with a preview up, `EndPreview(false)`, which also turns test mode off;
  - otherwise turn test mode off through `NS.Preview.SetTestMode(false, "stood down")`.
- **A preview up in combat.** `EndPreview` refuses there. `OnCombatStart` leaves one only when the restore had
  to wait, with test mode already off, so the disable must not lose the wait. Restore it from the pending path
  that already finishes a stand-down after combat (`core/LifecycleSetup.lua`, `holdPending`), and make that
  path run whenever a restore is owed, not only when hiding was refused.
- **Risks:**
  - The restore must not build containers for a stood-down addon. `CM.Sync` already waits while down; assert it
    with the anchor count the disabled-login case uses.
  - `SetTestMode` sends `VISIBILITY_CHANGED`. The listeners are gone by then, so it is harmless.
  - A performance capture started in test mode now ends it. That is right: placeholders would skew the capture.
- **Tests**, in `tests/test_disabled.lua`, each red with the call removed:
  - test mode on, disable: `NS.State.testMode` is false; and again under the `perf` hold;
  - a tab preview up, disable: the stored container names equal the ones before the preview, and
    `IsPreviewing()` is false;
  - a preview held by combat, disable during the fight, combat ends: restored, and the pending registration gone.
- **Smoke:** one row each for test mode and the preview, on Retail and on WoW Forever, with a blank `Result:`.

## AM-53 — refuse the two controls while disabled

- **Before:** the Presets tab starts a preview and *Pick a frame...* starts the overlay, whatever the switch says.
- **After:** both print the one disabled line, `NS.Slash.DisabledLine()`, and do nothing else.
- **Shape:** move the Test mode row's check into one helper the three share, true when the addon is stood down,
  after its debug line, its chat line and a panel refresh.
  - `settings/GeneralPresets.lua`: call it in `pickPreset` and `pickLook` **before** `state` changes, and in
    `apply`. *Stop preview* stays allowed.
  - `settings/Layout.lua`: call it first in `pickFrame`, before the settings window closes.
- **The `perf` hold** has its own line (`slash-commands-§7`, *Which refusal, by hold*), so the helper reads both.
- **Tests:** both controls while disabled: one line, no container written, no test mode, `FramePicker.IsActive()`
  false.

## AM-52, AM-55 — the picker's subscriptions follow its window

- **Before:** `build()` subscribes once and drops the only reference.
- **After:** the subscriptions exist only while the window is up.
- **Shape:** keep the bus target in a file-level local, like `holdTarget`. Subscribe in `show()`, and call
  `UnregisterAllMessages` in both hide paths, `finish` and `NS.HidePresetPicker`. Run it before the *not shown*
  early return in `HidePresetPicker`, so a stand-down during a fade-out drops them too.
- **Tests:** a case in `tests/test_disabled.lua` that opens the picker, disables, and compares the registration
  set by name with the never-opened one. Another, that the buttons still repaint after a close and a reopen.

## AM-42 — one ruling per entry

- **Before:** eleven cells read *Accepted* and carry their own overdue notice; `settings/Schema.lua` carries an
  overdue split.
- **After:** the eleven read *Tracked: AM-42*, with an owner, the seam to cut at and the trigger. `Schema.lua` is
  split, or tracked with them if there is no room in this release.
- **Where:** the `Disposition` column of `docs/automated-tests/RESULTS.md`, the one authored column.
- **Risk:** the split moves file-load order. Put the new file beside it in the TOC with its `LOAD-BEARING:` note,
  and keep `tests/settings_pin.lua` unchanged as the proof that no row moved.

## AM-25 — spill the event table

- **Before:** `docs/ARCHITECTURE.md:190-276` holds the whole table and the frame-pacing prose.
- **After:** `docs/data-flow.md` holds them under one heading. The hub keeps a short summary and one link.
- **Risk:** `tests/test_docs.lua` checks every `path:N` citation and the name beside it. The later hub citations
  move by about 80 lines.
