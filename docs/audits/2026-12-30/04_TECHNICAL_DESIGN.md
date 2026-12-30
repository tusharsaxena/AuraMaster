# 04 — Technical design: Ka0s Aura Master (2026-12-30)

Keyed to `02_DEVIATIONS.md`. Nothing here moves a stored path or needs a migration.

## AM-53 — refuse the two controls while disabled

- **Before:** the Presets tab starts a preview and *Pick a frame...* starts the overlay, whatever the switch says.
- **After:** both print the one disabled line, `NS.Slash.DisabledLine()`, and do nothing else.
- **Shape:** move the Test mode row's check into one helper the three share, for example
  `NS.RefuseWhileDisabled(what)`: true when `NS.IsDisabled()`, after its debug line, the chat line and a
  panel refresh so the dropdown shows its old value.
  - `settings/GeneralPresets.lua`: call it in `pickPreset` and `pickLook` **before** `state` changes, so the
    dropdown reads right after the refresh, and in `apply`. *Stop preview* stays allowed.
  - `settings/Layout.lua`: call it first in `pickFrame`, before the settings window closes.
- **Leave `Presets.BeginPreview` alone.** The picker window and the verbs use it, and they are gated already.
- **The `perf` hold.** The check reads the disabled hold only, as the Test mode row does. During a capture
  the other line applies (`slash-commands-§7`, *Which refusal, by hold*), so read both holds in the helper.
- **Tests:** extend the Test mode row's case in `tests/test_disabled.lua` to both controls: one line, no
  container written, no test mode, `FramePicker.IsActive()` false. Red with the call removed.

## AM-52, AM-55 — the picker's subscriptions follow its window

- **Before:** `build()` subscribes once and drops the only reference.
- **After:** the subscriptions exist only while the window is up.
- **Shape:** keep the bus target in a file-level local, like `holdTarget`. Subscribe in `show()`, and call
  `UnregisterAllMessages` in both hide paths, `finish` and `NS.HidePresetPicker`. Run it before the
  *not shown* early return in `HidePresetPicker`, so a stand-down during a fade-out drops them too. The
  stand-down already calls that function.
- **Risk:** a second `show()` on an open window must not subscribe twice. AceEvent keys by target, so one
  target per window makes that safe.
- **Tests:** a case in `tests/test_disabled.lua` that opens the picker, disables, and compares the
  registration set by name with the never-opened one. Red under the current code (E-1). Add a case that the
  buttons still repaint on a lock change after a close and a reopen.

## AM-42 — one ruling per entry

- **Before:** eleven cells read *Accepted* and carry their own overdue notice; `Schema.lua` carries an
  overdue split.
- **After:** each cell is either gone, because the file was split, or reads *Tracked: AM-42*, with an owner,
  the seam to cut at and the line count or change that triggers the cut.
- **Recommended:** split `settings/Schema.lua` as AMS-14 planned. Track the other eleven. All sit under the
  cap with no function over CCN 15, and most seams are already named in their cells.
- **Where:** the `Disposition` column of `docs/automated-tests/RESULTS.md`, the one authored column. The
  runner carries it forward, so this change can land before the release run. Do not touch other columns.
- **Risk:** the Schema split moves file-load order. Put the new file beside it in the TOC with its
  `LOAD-BEARING:` note, and keep `tests/settings_pin.lua` unchanged as the proof that no row moved.

## AM-25 — spill the event table

- **Before:** `docs/ARCHITECTURE.md:190-276` holds the whole table and the frame-pacing prose.
- **After:** `docs/data-flow.md` holds them under one heading. The hub keeps a short summary and one link.
- **Risk:** `tests/test_docs.lua` checks every `path:N` citation and the name beside it, and code comments
  may point at the hub's heading. Grep for *Event Subscriptions* before moving it.

## AM-54 — two stale facts

- `DEPENDENCIES.md:115`: read the tag instead of typing it, for example
  `git -C ../LibKa0s rev-parse --short "$(sed -n 's/^Bundles.*) \(v[0-9.]*\) (MIT)\./\1/p' CLAUDE.md | tr -d '\r')"`,
  or say *the tag on `CLAUDE.md`'s Bundles line* and name none.
- `docs/settings-panel.md:152`: 31 becomes 32. Re-derive the other headings while there; they were right today
  (E-5).
