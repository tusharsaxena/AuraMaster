# 02 Candidates

From `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0`, the five CHANGELOG blocks v1.125.0 to v1.129.0 and the `What changed` sections of each moved major's API document at v1.129.0 (01_DELTA.md, 3g). Line numbers below are this addon's at the re-vendor commit `8161703`.

## Class A: reached the addon on the re-vendor alone (delivered, not offered)

- **Core 21 / CorePixel 3, `LKA-25`**: the size readers ask `issecretvalue` before comparing (no member change).
- **WidgetsDragHandle 19 / WidgetsDragPlace 3**: on a secret anchor the docked test strip takes the width the library gave the drag strip (`handle.__appliedWidth`), so a one-icon container's test strip matches an overhanging drag strip. This closed the "one limit" `docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md` named, before `place.width` was adopted (the case pinning it was green on the copy alone).
- **The library's own flush notes** (VerdictSettings 3, CalloutSettings 7, OptionsAppearance 8): the Skin tab's skin note now has a row gap under it. This addon reaches the Skin tab through the library.
- **Lint-only moves** (Lifecycle 4, Bus 3, Schema 4, Perf 17, Launcher 12, Charts 4, Skin 19, DebugLog 24, Slash 24, Options 40): no contract change.
- **Feed, Toast, TooltipBlock, ForeverDB, Recipes minors**: majors this addon does not consume.

## Class B: host change required (candidates)

| # | Surface | Evidence (LibKa0s v1.129.0) | Files here | Blast radius | Recommendation |
|---|---|---|---|---|---|
| C1 | `place.width` (ISS-LK131) | `docs/api/Widgets/version-32.4.7.19.3.8.8.8.4.2.3-docs.md`, *What changed at this version: `place.width`* | `modules/Anchors.lua` (`canPlaceStrip`, the place spec, `extentWidth`, `placeExtent`) | Replaces host code (the `GetWidth` override) | **Mandated** (`01_SPEC.md` §6) |
| C2 | `O.SkinNoticeArm` (LIB-PCS-25) | `docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md`; CHANGELOG *The skin notice's combat retry, owned by the library* | `core/SkinSetup.lua` (`NOTICE_RETRY` block), `settings/OptionsSetup.lua` (stub) | Replaces host code | **Mandated** (this addon carries `NOTICE_RETRY`) |
| C3 | `O.TextRow{gapBelow}`, `O.Section{gapAbove}` (ISS-LK127) | Options document, *What changed at this version: a note's gap below it*; site list in Ka0sAddonsCommonTasks `inputs/issue-LK-127.md` (8 A, 7 B, 2 C) | `settings/Filters.lua`, `GeneralSpells.lua`, `GeneralUserCategories.lua`, `GeneralPresets.lua`, `GeneralDispel.lua`, `Layout.lua`, `Text.lua`, `OptionsSetup.lua` | Additive gaps; two copied constants retired | **Mandated** |
| C4 | `Footer{ pixelStopAt }` with `Core.PixelStop` (ISS-LK132) | Widgets document, *the Footer's pixel watch stops at the host's window*; Core document 21.3 | `settings/PresetPicker.lua:550` | Additive hardening | Decline: retires nothing |
| C5 | `Skin.Escape(token, text, owner)` (LIB-TC-35) | Skin document 19.1.28.11.20.19.2.1.21.1.4.10, *a color token's inline escape* | `core/SkinSetup.lua:212`, `:224`, 22 call sites | Replaces host code at 22 sites | Decline: different shape (prefix-or-nil; `PanelEscape`'s ignored-panel rule) |
| C6 | Slash `isPerfHeld` (LIB-ABT-6, LIB-PCS-10) | Slash document 24.2 | `settings/Slash.lua:593` | Additive | Decline: no perf hold taken |
| C7 | DebugLog `unchangedSuffix` (LIB-CM-17) | DebugLog document 24.17.2.5 | `core/DebugLogSetup.lua:147` | Additive | Decline: nothing counted by hand |
| C8 | Function tooltips (ISS-LK133) | Options document, *function tooltips* | none found | Additive | Decline: no stale tooltip |
| C9 | WidgetsHeader rest tint (v1.126.0) | CHANGELOG v1.126.0, *A header mark's rest tint* | `settings/PresetPicker.lua:509` | Additive | Decline: no ask |
| C10 | Kit rev 71 `afterSuite`, rev 72 `M.__hooks` / `M.__fireHooks` | `docs/api/testkit/version-71-docs.md`, `version-72-docs.md` | tests only | Test-only | Decline: no need |

`lib.CreateMediaPicker` (LIB-LKST-17), the icon browser's `fileIdOnly` and `onPickerOpen` (LIB-ORB-17, LIB-QCS-15) and Sim's `onShown` / `close` (LIB-ABT-13, LIB-RNG-3) are not candidates: this addon calls no `__createLazyMedia`, opens no icon browser and has no simulator.

## Class C: whole-module

- **`LibKa0s-Export-1.0`** (new, ISS-LK122): no table view to export. Decline.
- **`LibKa0s-Recipes-1.0`** (new, v1.127.0): no recipe data. Decline.
- Feed, Toast, Callout, Verdict, Sim, IconBrowser, ForeverDB, TooltipBlock, WaypointArrow, Charts: unconsumed before this range; this range does not change the premise.
