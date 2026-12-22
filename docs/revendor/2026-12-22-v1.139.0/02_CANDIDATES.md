# 02 Candidates: LibKa0s v1.138.0 -> v1.139.0

Sources: the v1.139.0 CHANGELOG block (its "What a consumer owes" lines) and the `docs/api/` documents of every major whose minor moved (Widgets, Options, Export, TooltipBlock). The run's spec (Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/03_SPEC.md` section 2) decides them.

## A. Delivered on the re-vendor alone
- FU-LK-VB: WidgetsVirtualBand 2 never redraws inside its own pass (the owner's `WidgetsVirtualBand.lua:272` error). Aura Master draws no band of its own; it carries the fix.
- FU-LK-REV review fixes in the same minors.
- A degraded Options stub's parity with OptionsTabbed 6 (`KeepOwn`, `KeepDefer`) is a blocker fixed in the copy commit (01_DELTA.md 3g), not a candidate.

## B. Host change required
- B1 WidgetsReorder 9 / WidgetsReorderPool 2 extensions (kinds, mixed heights, headings, host widgets, stepped first build; `W.RowBox`). The spec names ConsumableMaster, QuickComms and CharacterLedger, not Aura Master.
- B2 OptionsTabbed 6 `O.KeepOwn` / `O.KeepDefer` for kept bodies holding host objects. The spec names QuickComms.

## C. Whole-module or not this addon's
- C1 ExportChat 1 / ExportWindow 4 (chat, host rows, memory): Aura Master does not look up `LibKa0s-Export-1.0`. The spec names MultiMeters.
- C2 TooltipBlock 5 / TooltipBlockRoles 2 role-font reassert: Aura Master does not look up `LibKa0s-TooltipBlock-1.0`.
