# 02 Candidates: LibKa0s v1.135.0 -> v1.137.0

Sources: `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0`, the `## v1.137.0 — 2026-12-19` and `## v1.136.0 — 2026-12-18` blocks of LibKa0s `CHANGELOG.md` (each *What a consumer owes* and *To adopt* line), and the run's plan: Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md` (this addon's fix list and the cross-cutting X-n/S-n rows) and `04_EXECUTION_PLAN.md` M4.

## Class A: reached the addon on the re-vendor alone (delivered, not offered)
- The icon browser behind the Icon chooser row searches through `W.SearchBox` with the clear mark and the debounce, and warms its text a step at a time (IconBrowser 6, IconBrowserSources 2, PL-LK-X2).
- A skin change paints only the frames on screen; a hidden recorded frame is painted on its next show (Skin 20, PL-LK-X3).
- The skin picker's list rows build on its first open, the faces cached and warmed a step at a time (OptionsSkinPicker 15, OptionsSkinPickerQueue 4, PL-LK-X8).
- A settings show steps its font preload instead of loading every face in that frame (OptionsScroll 14, OptionsMedia 6, PL-LK-X7); the idle-after-login half is opt-in (B4).
- A refresh of a hidden settings page flags it dirty and renders it once on its next show (Options 42, PL-LK-X13: stated, no code change).

## Class B: host change required
- **B1. Kept tabs** (`keep = true`, `O.ViewSwitch`, `O.ForgetTabs`; OptionsTabbed 4, PL-LK-X1). Settings pages with tabs that redraw faithfully. Additive.
- **B2. Frame budget scenarios** (`tests/_kit/perf_budget.lua`, kit 78, PL-LK-KIT): a scenario per window and settings page in `tests/perf.lua`. Additive (tests).
- **B3. Open timer and long-frame watcher** (`D:OpenTimer`, `D:WatchLongFrames`, `D.TimingSection`; DebugLogTiming 1, PL-LK-149). Additive.
- **B4. Idle work after login** (`fontPreload = "idle"`, `skinPickerWarm = "idle"`, `Stepper.WhenIdle`; PL-LK-X7, X8). Additive descriptor fields.
- **B5. Stepped long reports** (`stepReports = true`, `D:CancelReport()` in the stand-down; PL-LK-X9). Additive.
- **B6. Stepper for builds over 5 ms a frame, LoadingState for a view that waits, VirtualList for a list that builds a frame per row** (Stepper 1, WidgetsLoading 1, WidgetsVirtualList 1). Replaces host code only where the audit names it.
- **B7. Search box clear mark and debounce** (WidgetsSearchBox 1): the host builds no `W.SearchBox` of its own today; only if the audit names a host search field.

All of B1-B7 are scoped by the run's audit rows for AuraMaster and adopted in steps 2-3 of this run: **adopt: PL-R-AuraMaster**.

## Class C: whole-module adoption
- `LibKa0s-Stepper-1.0` (new major): covered by B4 and B6, adopt: PL-R-AuraMaster where the audit names it.
- `LibKa0s-ForeverDB-1.0`, `LibKa0s-Verdict-1.0`, `LibKa0s-Feed-1.0` (the creature lookups, `ItemVendors`, `QuestsSourcingItem`, the load scheduler, the scorer TTL): AuraMaster reads no item or creature data and judges no gear. Deferred, out of scope for this run.

## Blockers (3g)
Three, fixed in the copy commit (01_DELTA.md 3g): the degraded stubs' new members, the kit's `test_foreverdb_loads` suite in the runner, and the ForeverDB load frame in `tests/test_disabled.lua`'s baseline.
