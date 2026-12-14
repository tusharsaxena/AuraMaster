# 02 Candidates: LibKa0s v1.131.1 -> v1.132.0

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` (10 commits), the `## v1.132.0 — 2026-12-13` block of LibKa0s `CHANGELOG.md`, and the `Since` markers in `docs/api/` for the majors whose minors moved: `Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2-docs.md`, `Widgets/version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md`, `Skin/version-19.1.28.11.20.19.2.1.21.1.5.10-docs.md`, `Sim/version-9.3.13.7-docs.md`, `Perf/version-19.1.1.14-docs.md`, and `testkit/version-75-docs.md`.

## Class A: reached the addon on the re-vendor alone (delivered, not offered)
- **Perf 19's `client:` line** (LK-136; CHANGELOG v1.132.0, *A perf capture names its client*). Every `/am perf` capture records `context.client` and the report leads its context with `client:    Retail (…)` or `client:    WoW Forever (…)`; on Forever the `who:` line reads the full regional name. No host change.
- **Kit revision 75** (`Kit.guardRealName`, `Kit.assertNoRealName`, `Kit.REAL_NAME`): available to the suites. Used by the LibKa0s#138 case below.

## Class B: host change required
- **B1. `W.FramePick` and its readers** (LK-FP; WidgetsFramePick minor 1; CHANGELOG v1.132.0, *A frame picker for every host*; Widgets docs, `FramePick`, `FramePickTarget`, `FramePickStop`, `FramePickActive`, `MouseFocus`). The library's picker is this addon's own `modules/FramePicker.lua`, peeled. Files: `modules/FramePicker.lua` (the overlay, walk, paint and skin hook go; Start/Stop/IsActive/NamedAncestor become adapters; PickFor stays), `core/Compat.lua` (`GetMouseFocus` loses its only caller), the comments in `core/SkinSetup.lua`, `core/Constants.lua` and `modules/Style_Border.lua`, and the suites that drove `AuraMasterFramePicker`. Blast radius: **replaces** code the addon owns (about 150 lines). Recommendation: adopt (the run's brief, LK-FP).
- **B2. `Sim.SampleYou` / `SampleYouAs`** (LK-138; Sim minor 9). For a host whose test or sim draws the player's name. This addon has no simulator and its test mode names no player (03_DECISIONS.md, B2), so there is nothing to swap. Recommendation: not applicable; a kit-75 guard case pins it.
- **B3. `HeaderButtons` `spec.minimize` and `W.Fold`** (LK-137; WidgetsHeader minor 5). For a standalone window with a header. This addon draws no standalone window header with a minimize control (its containers are HUD frames, its settings live in the Settings panel). Recommendation: not applicable now; the collection-wide minimize rollout is a separate follow-up issue of the run.
- **B4. A muted tab** (LK-TABS; OptionsTabs minor 19). For a tab whose section is switched off. Recommendation: decline for now; no tab here stands for a section with its own enable switch.

## Class C: whole-module adoption
None new. No major is new in this range. Sim (B2) stays unconsumed: this addon has no simulator, settled per `docs/revendor/2026-12-09-v1.130.0/03_DECISIONS.md`.

## Blockers (3g)
None.
