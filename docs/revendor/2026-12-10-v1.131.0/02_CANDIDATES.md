# 02 Candidates: LibKa0s v1.130.1 -> v1.131.0

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` (8 commits), the `## v1.131.0 — 2026-12-10` block of LibKa0s `CHANGELOG.md`, and the `Since` markers in `docs/api/` for the three majors whose minors moved: `Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`, `Perf/version-18.1.1.14-docs.md` and `TooltipBlock/version-3-docs.md`.

## Class A: reached the addon on the re-vendor alone (delivered, not offered)
- **Perf 18's `(no bucket fired)` line** (PF-LK-01; CHANGELOG v1.131.0, *An empty bucket table says so*). An in-game `/am perf` capture whose record has no buckets now prints the line under the bucket header instead of a bare header. No host change; no suite here pins an empty report's line count.
- **The skin picker's close default** (PF-LK-04; OptionsSkinPicker 13, OptionsSkinPickerQueue 3; CHANGELOG v1.131.0, *A skin picker closed with no choice leaves the client's default skin*). A player close on a store whose `get` answers no skin now applies and stores `Skin:DefaultSkin()`. This addon's `get` (`NS.SkinChoice`) already answers the stored skin or `NS.DEFAULT_SKIN` (= `Skin:DefaultSkin()`), and a new profile stores that default, so a close already left WoW Forever on Forever and Ka0s Default on Retail worn and stored. The library's settle is a no-op here, and the behavior is now pinned host-side by two cases in `tests/test_skin_picker.lua` (the close control and Escape, on a fresh profile under each kit profile).

## Class B: host change required
None. Perf 18 and OptionsSkinPicker 13 add no descriptor field, surface or seam this addon would call. TooltipBlock 3's new optional `perfParent` field belongs to a module this addon does not consume.

## Class C: whole-module adoption
None new. Everything the payload carries that this addon does not look up (Callout, Charts, Export, Feed, ForeverDB, Glow, IconBrowser, Item, Recipes, Role, Sim, Toast, Tooltip, TooltipBlock, Verdict, WaypointArrow) was already present at v1.130.1, and v1.131.0 adds no surface to any of them except TooltipBlock's optional `perfParent`, which does not change the premise of not consuming TooltipBlock (this addon writes no block into another frame's tooltip). Sim, Callout and WaypointArrow stay settled per `docs/revendor/2026-12-09-v1.130.0/03_DECISIONS.md`.

## Blockers (3g)
None.

**Candidates to interview: none.**
