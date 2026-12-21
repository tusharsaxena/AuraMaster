# 02 Candidates: LibKa0s v1.137.0 -> v1.138.0

Sources: the v1.138.0 CHANGELOG block (its "To adopt" lines) and the `docs/api/` documents of every major whose minor moved. The run's plan (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/04_EXECUTION_PLAN.md`, M3 adoption matrix) decides them.

## A. Delivered on the re-vendor alone
- #140 header title bound against the far-side controls (SkinPaintTitle 1, WidgetsHeader 8).
- #160 kept tab bodies survive every view switch, and a first visit draws above the fold (Options 43, OptionsFlow 5, OptionsTabbed 5, OptionsScroll 15, OptionsNav 8).
- #154 stepped RunDiagnostics fill where a host has opted in (DebugLog 27, DebugLogDiagnostics 19).
- S.Font role and the fold mode word in the title's font (SkinPaintExtras 20); SkinEUI 6, SkinPaintControls 22.

## B. Host change required
- B1 Icon crop at 0.08 through `Core.CropIcon` / `Core.SetIcon` (CoreIcon 1), and the zoom floor (owner R10, R11, R18). Touches the addon's hand-written icon crop sites.
- B2 #160: drop the documented deviations the kept bodies now satisfy (matrix row "AuraMaster, PartyFrameEnhanced").
- B3 #161 pooled reorder list (WidgetsReorderPool 1, `IsDragging`): every `ReorderList` site moves or records its reason (R17).
- B4 TooltipBlock roles (TooltipBlockRoles 1, standard SHOULD).
- B5 Stepped export job (Export 2, ExportWindow 3), if the addon's export path benefits.

## C. Whole-module or not this addon's
- C1 WaypointArrow provider (#141), W.VirtualBand (#162), ForeverDB WithdrawLoad / ItemSourceCounts / IndexReady (#155-#157), Recipes StartIndexing (#158): the matrix names other addons; Aura Master ships no Forever data (`forever: no`).
