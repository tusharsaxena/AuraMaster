# 03 Decisions

No owner is present for this run. The run lead's rulings stand in for the interview: adopt every candidate the run's `GAPS.md` names for AuraMaster in a consumer list, plus any other whose value clearly beats its cost, and decline the rest with a reason here. A decline worth tracking is a row in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/AuraMaster.md`. This run files no GitHub issue (the run's `00_PLAN.md`: "Declines and gaps go to the run record, never to GitHub issues"). Each decision is written as it lands. The interview order is fixes a live defect, then closes a recorded gap, then new capability.

| # | Candidate | Decision | Ruling | Commit |
|---|---|---|---|---|
| C1 | `O.RefuseInCombat` for every settings-page confirmation | **adopted** | GAPS G-37 names AuraMaster twice (the delete popup, and the sweep of General, GeneralUserCategories, Layout and PresetPicker). It is also a live defect: four of the six confirmations accepted mid-pull with no refusal at all | `5e0ce08` |
| C3 | Remove the library-absent re-registration of the Master controls extras | **adopted** | GAPS G-35 names AuraMaster and its exact change; options-ui-§1 MUST NOT from v2.129.0 | `bf35379` |
| C2 | Drop the host's Test mode `row.default = false` | **adopted** | GAPS G-11 names AuraMaster; the library now owns the default | `b1c0ae1` |
| C4 | Name `docs/settings-rework/` in the Documentation map's frozen-store sentence | **adopted** | GAPS G-23 names AuraMaster | `ee22d3a` |
| C5 | OptionsCompose `needs` on composed rows under a switch | declined (not now) | Not named for AuraMaster. Composed rows alone would leave the hand-written rows in the same subsections without a tail, so it belongs to one wording pass over both | side-findings row S-4 |
| C6 | `O.Section{ parent }` | declined (never, as things stand) | No bespoke editor here | none |
| C7 | `O.PageHeader{ layout }` | declined (never, as things stand) | No host-built band container here | none |
| - | Sim `close = "session"`, Callout `tag`, WaypointArrow `sampleStrip` | declined (settled) | Whole-module: no simulator, call-out or arrow | none |
| - | G-08, G-28, G-32 | not this run's | No code change. Their doc follow-ups belong to the standards re-vendor of v2.129.0 | none |

## The Reset all ruling inside C1

`settings/General.lua`'s Reset all popup was deliberately not refused in combat (its comment: "Not refused in combat, like /am resetall: Reset Profile takes the parked teardown there"), and `tests/test_slash.lua` drove it under lockdown. options-ui-§2's new bullet gives a host confirmation no such exception: "A host act confirmed this way (a page-wide Defaults, a delete, a list clear) **MUST** check twice". GAPS G-37 names General in AuraMaster's sweep. The lead's ruling: the popup refuses on its press and its accept through `O.RefuseInCombat("reset", "all")`. `/am resetall` is a slash verb and keeps the addon's own rule (it still resets in combat through the parked teardown), which the same bullet allows. The case that drove the popup under lockdown becomes a refusal case, and the slash case stays.

## The preset confirm inside C1

The preset confirm (`settings/PresetPicker.lua`, `POPUP`) is opened from three surfaces: the General page's Presets tab, `/am preset` and the first-run picker window. Only the first is a settings-page control. The Presets tab refuses on its press, and the confirm it opens is marked as the panel's (`panel = true` on the popup's data), so its `OnAccept` refuses through the library for that one opener. The other two keep `NS.Presets.Apply`'s own combat refusal (a slash verb, and a standalone window, not the options surface).
