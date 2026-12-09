# 02 — Coverage matrix and standards check (2026-12-09)

The rows are `01_INVENTORY.md` 1.1's states. The columns are the sources found in 1.2. The addon has one
display kind, the aura container, so one table covers it. The rows after the container's own are the
surfaces around it.

## Marks

| Mark | Meaning |
|---|---|
| `T` | Test mode draws it (the set is named where it matters) |
| `U` | The unlocked view draws it (only the empty-container outline; unlocking is not this addon's preview) |
| `P` | A one-shot preview draws it (the Text Preview box, the preset preview or picker, the skin picker) |
| `K:<file>:<line>` | Only a headless case covers it; **the player cannot see it before meeting it live** |
| `M:<ID>` | A smoke row checks it in game |
| `—` | Not covered: a gap |
| `n/a` | Cannot apply; the reason is in the note |

There is no simulator (`01_INVENTORY.md` C), so no column is `S:<scenario>#<step>`.

## The matrix

The client split (1.4) is a column pair: the same row on Retail and on WoW Forever. Only rows 6, 7 and
8 differ between them.

| # | Row | Retail | WoW Forever | Suite | Smoke | Note |
|---|---|---|---|---|---|---|
| 1 | Bars: fill, background, border, icon, spark, name, time and stack text | `T` | `T` | `K:test_render_coverage:449` | `M:STYLE-13` | |
| 2 | Icons: border, dispel border, cooldown swipe, time and stack text | `T` | `T` | `K:test_render_coverage:457` | `M:CONT-19` | |
| 3 | Text: the template's pieces, brackets hidden with an empty value | `T` | `T` | `K:test_preview:395` | `M:TEXT-18` | |
| 4 | Text: the glyph glow | `T` | `T` | `K:test_preview:418` | TEXT rows | |
| 5 | Text: the loop (pulse, blink, bounce) | `T` | `T` | `K:test_render_coverage:465` | TEXT rows | it plays on the dress, as a live one does |
| 6 | The buff set draws the client's own names and icons | `T` (HELPFUL) | **`—`** | `K:test_preview:511` | `M:CONT-19` (Retail) | Forever: 2825 and 190456 missing, 21562 is another spell; 1377132 is no Forever spell's icon (TS-1) |
| 7 | The debuff set: every dispel type plus untyped, with the client's names and icons | `T` (HARMFUL) | **`—`** | `K:test_preview:546` | `M:CONT-19` (Retail) | Forever: 51514, 55095 and 115804 missing (TS-1) |
| 8 | The weapon-enchant set, one per slot | `T` (ENCHANT) | **`—`** | `K:test_preview:573` | `M:CONT-21` (Retail) | Forever: all three missing; 462329 is no Forever spell's icon (TS-1) |
| 9 | Dispel colors: bar fill and background by type, the icon edge, the Text word, backdrop and edge | `T` | `T` | `K:test_preview:183`, `:213` | STYLE and TEXT rows | Forever's `DebuffTypeColor` for Bleed is unmeasured (TS-1 smoke) |
| 10 | Running-out color on the time text | `T` | `T` | `K:test_render_coverage:449` | `M:STYLE-13` | Shield Wall, Rupture and Flametongue sit at 4 s |
| 11 | Text: the running-out **blink** | `K:test_render_coverage:465` | `K` | engine side only | — | the preview shows the color and never the blink (`settings/Text.lua:504-507`) (TS-6) |
| 12 | Bars and Icons: the **pandemic-window wash** | `K:test_render_coverage:449`, `:457` | `K` | engine side only | — | engine-only by exemption (`settings/Bars.lua:220-223`, `settings/Icons.lua:132-135`): the player cannot see the wash or judge its color before a fight (TS-3) |
| 13 | Stacks 2 to 9 | `T` | `T` | `K:test_preview:546` | `M:CONT-19` | Ignore Pain and Deadly Poison at 3 |
| 14 | Stacks of 10 or more: two digits in the icon corner or the bar | **`—`** | **`—`** | — | — | Size to fit measures 99 stacks (`modules/Style_Text.lua:819-830`); nothing draws them (TS-5) |
| 15 | Timeless: a full bar, `sparkTimeless`, no time text | `T` | `T` | `K:test_preview:546` | `M:CONT-19` | Well Fed, Mortal Wounds and Instant Poison |
| 16 | Time text under an hour in each format (Blizzard, short, detailed) | `T` | `T` | `K:test_style:745` | `M:STYLE-13` | the longest is 3540 s |
| 17 | Time text of an hour or more | `K:test_style:745` | `K` | `Style.TIME_SAMPLES` measured only | — | no placeholder lasts an hour (TS-5) |
| 18 | Smooth fill | `n/a` | `n/a` | exemption `settings/Bars.lua:58` | — | it eases the engine's timer; a placeholder is drawn once |
| 19 | The live countdown and the fill moving | `n/a` | `n/a` | — | — | placeholders have no engine timer, by design (`modules/Preview.lua:6-11`) |
| 20 | A long name, and names in the client's language | `T` | `T` | `K:test_preview:590` | `M:LOC-1` | Power Word: Fortitude, 21 characters |
| 21 | A spell id the client cannot resolve falls back to the literal name and icon | `K:test_preview:511` | `K` | | — | today Forever's players see this fallback on eight rows (TS-1) |
| 22 | The per-group cap (`maxAuras`) | `T` | `T` | `K:test_preview:54`, `:103` | `M:CONT-20` | |
| 23 | One line: axis, horizontal and vertical growth | `T` | `T` | `K:test_style:143`, `:152` | LAYOUT rows | |
| 24 | Wrapping at a `perLine` below the set's size | `T` | `T` | `K:test_preview:160` | LAYOUT rows | only while `perLine` is under 5 for buffs, 6 for debuffs or 3 for enchants |
| 25 | **A full container**: a raid's buffs, wrapping at a larger `perLine`, several lines, the block's full extent | **`—`** | **`—`** | — | — | at most 6 placeholders ever draw (TS-4) |
| 26 | Spacing and line spacing | `T` | `T` | `K:test_preview:160` | LAYOUT rows | line spacing shows only where row 24 applies |
| 27 | Scale, opacity, strata, level | `T` | `T` | `K:test_render_coverage` | LAYER rows | |
| 28 | The class color of the container's unit | `T` | `T` | `K:test_preview:142` | — | |
| 29 | Fonts, textures and every skin | `T` | `T` | `K:test_skin_picker:239` | `M:SKIN-19`, `M:SKIN-53` | |
| 30 | An empty container | `U` | `U` | `K:test_emptywatch` | CONT rows (empty placeholders) | test mode always fills, so `T` cannot show it |
| 31 | The locked test-mode strip | `T` | `T` | `K:test_anchors_teststrip:53` | `M:CONT-28`, `M:CONT-34` | |
| 32 | Unlocked: the drag strip's TEST tag, the strip stacked beyond it | `T`+`U` | `T`+`U` | `K:test_preview:649`, `K:test_anchors_teststrip:134` | `M:CONT-17`, `M:CONT-34` | |
| 33 | A chain: one strip, on the chain's top | `T` | `T` | `K:test_anchors_teststrip:96`, `:109` | `M:CONT-28`, `M:LAYOUT-20` | |
| 34 | The strip beyond a shown name label | `T` | `T` | `K:test_anchors_teststrip:134` | `M:CONT-28` | |
| 35 | The strip on secret geometry | `K:test_anchors_teststrip:200` | `K` | secret sentinel | `M:CONT-34` | |
| 36 | **A load with LibKa0s absent**: placeholders with no marker | **`—`** | **`—`** | — | — | no strip and no drag strip without Widgets (`modules/Anchors.lua:700-702`, `:1219-1221`) (TS-2) |
| 37 | A follower hangs from the preview extent | `T` | `T` | `K:test_preview:335`-`:372` | `M:LAYOUT-20` | |
| 38 | Visibility, zone and unit gates while previewing | `n/a` | `n/a` | `K:test_container_zones`, `K:test_container_unitfilter` | — | test mode shows a container whatever its gates, so it can be found (`modules/Container.lua:722-741`) |
| 39 | Stood down: test mode refuses and nothing draws | `K:test_disabled:580` | `K` | | STATE rows | |
| 40 | Aura tooltips and their anchor (`behavior.tooltips`, `tooltipAnchor`) | **`—`** | **`—`** | — | — | a placeholder has no aura, so it shows no tooltip (`modules/Preview.lua:125-132`) (TS-7) |
| 41 | Click-through and right-click cancel | `n/a` | `n/a` | — | — | the engine's secure behavior; placeholders take no clicks, by design |
| 42 | Test mode ends at combat start | `K:test_pages_general:106` | `K` | | `M:CONT-18` | |
| 43 | Test mode refused in combat | `K:test_pages_general:96` | `K` | | `M:CONT-18` | |
| 44 | Live buttons while aura values are secret | `K:test_emptywatch`, `K:test_timedspells` | `K` | secret sentinel | COMBAT rows | not a test-mode state; the engine owns the buttons |
| 45 | Restyles held until combat ends | `K:test_containermanager` | `K` | | `M:COMBAT-1` | |
| 46 | A preset preview ended by combat | `K:test_presets_preview:314`, `:351` | `K` | | `M:PRESETS-15` | |
| 47 | The Text section's Preview box | `P` | `P` | `K:test_pages_text:570` | `M:TEXT-18` | Forever: the buff sample is the Retail-only Ignore Pain (TS-1) |
| 48 | A preset previewed on the real screen | `T` | `T` | `K:test_presets_preview:70` | `M:PRESETS-10` | |
| 49 | The preset picker's test button | `P` | `P` | `K:test_presetpicker` | `M:PRESETS-24` | |
| 50 | The skin picker enters test mode, and puts it back | `T` | `T` | `K:test_skin_picker:239`, `:288` | `M:SKIN-53` | |
| 51 | The launcher's *Test mode* entry and tooltip line | `K:test_launcher:285`, `:365` | `K` | | PANEL rows | a control, not a drawn state |
| 52 | The Master controls *Test mode* row | `K:test_pages_general:80` | `K` | | `M:CONT-18` | a control |
| 53 | `/am test [on\|off]` and its lines | `K:test_slash:136` | `K` | | `M:CONT-18` | a control |

### Totals

| | Rows | `T` / `U` / `P` | `K` only (or `K`+`M`) | `—` | `n/a` |
|---|---|---|---|---|---|
| Retail | 53 | 31 | 14 | 4 | 4 |
| WoW Forever | 53 | 28 | 14 | 7 | 4 |

- **Retail's four gaps:** row 14 (two-digit stacks), row 25 (a full container), row 36 (no marker
  without LibKa0s) and row 40 (placeholder tooltips).
- **WoW Forever** has those four, plus rows 6, 7 and 8: the placeholder sets draw Retail spells.
- **Rows that are `K` and that a player meets in their own right:** row 11 (the blink), row 12 (the
  pandemic wash) and row 17 (times of an hour or more). The other `K` rows are combat transitions,
  controls or a fallback, which test mode cannot show by rule.

## Event-driven features with no scenario step

The addon ships no simulator. preview-mode makes one a **MAY**. Each feature below either explains why a
scenario cannot exercise it, or names the step one would play if a simulator were ever built:

| Feature | Why no scenario |
|---|---|
| A buff or debuff lands, refreshes or falls off, and the container redraws | Cannot be simulated. The aura engine shows only real auras (`docs/scope.md`, "Fake auras inside the engine"), and a simulator feeds the engine. |
| The target, focus or pet changes: new auras, a new class color, the Unit type gate | The auras are the engine's (above). A step answering `UnitClass` and `UnitExists` through the Compat seam could swap the class color and the gate. But test mode overrides the gate (row 38), and the class color is `K` (`tests/test_preview.lua:142`). Not worth a simulator on its own. |
| Entering an instance opens or closes the zone gate | Same as above: config-driven visibility, `K` (`tests/test_container_zones.lua`), and refused by rule in an instance. |
| Combat starts: test mode and a preset preview end. Combat ends: held restyles apply, Blizzard frames are re-hidden | A simulation refuses in combat (preview-mode), so no step can play it. `K` and `M`: rows 42 to 46. |
| The aura restriction lifts and a stale class color catches up | Combat or encounter-only, `K` (the `options-ui-§17` deviation row). |
| A timed buff is learned | Only a real aura teaches it. `K` (`tests/test_timedspells.lua`). |
| An empty prediction flips the unlocked outline | Shown live, unlocked (`U`, row 30). |
| A weapon enchant's name redraws after login | Only a real enchant has one. `K` (`tests/test_enchantreset.lua`), `M:FOREVER-13`. |

## The standards check

Every citation exists in the fetched v2.128.0. `preview-mode`, `anti-patterns` and `compat` have no
numbered subsections, so they are cited by heading.

| Rule | Verdict | Evidence |
|---|---|---|
| preview-mode, the test mode MUST, and options-ui-§15's *Test mode* row: composed, session-only, `default = false` | compliant | `settings/General.lua:58`, `:98`, `:169-179`; `core/State.lua:21`; `tests/test_state.lua:33` |
| preview-mode and options-ui-§15: ended by combat start, refused in combat with one line, ended by *Reset all settings*, not cleared by re-locking | compliant | `core/AuraMaster.lua:186`; `modules/Preview.lua:36-40`; `tests/test_pages_general.lua:96`, `:106`; `modules/Container.lua:739-741` |
| preview-mode, *A test mode MUST say so on the display*: localized text, readable without hovering, in every layout | compliant with the library loaded | `modules/Anchors.lua:1231` (`L["Test mode - /am test ends it."]`); `tests/test_anchors_teststrip.lua:53` |
| preview-mode, *Where the strip sits*: on a HUD display whose strip docks to its unlock anchor, the anchor's side (v2.125.0); the library places it, never by hand | compliant | `KW.DockTestStrip(strip, { dock = "anchor", handle = container.handle })` (`modules/Anchors.lua:1276-1278`); `tests/test_anchors_teststrip.lua:134`, `:154` |
| preview-mode, *Where the strip sits*: each HUD display the player positions on its own carries its own strip | compliant, by the addon's reading | An after follower is attached, not positioned on its own, so the chain's top carries the one strip (`modules/Anchors.lua:1194-1200`, citing KickCD's precedent; `tests/test_anchors_teststrip.lua:96`, `:109`). Recorded here so a later audit sees the reading. |
| preview-mode, *One marker per mode on screen*, and the v2.114.0 tagged drag handle | compliant | An unlocked display keeps both: the drag strip's TEST tag (`modules/Anchors.lua:672-674`, `modules/Preview.lua:259-261`) and the strip stacked beyond it. The v2.114.0 bullet says an addon that keeps both stays compliant. |
| preview-mode, *What is not a marker*, and the no-Widgets load: the header word or a badge remains the marker | **not compliant** (P1, TS-2; anti-pattern #97) | Without LibKa0s-Widgets there is no strip (`modules/Anchors.lua:1219-1226`) and no drag strip (`:700-702`, `:732-733`). Yet `/am test` still runs (the library-absent slash stub, `settings/Slash.lua:488-520`) and the placeholders draw. A locked or unlocked test mode then shows sample auras with no marker. |
| preview-mode, the launcher bullet and launcher-§2: the menu's *Test mode* entry drives the same handler and is grayed while disabled | compliant | `core/LauncherSetup.lua:133-134`; `tests/test_launcher.lua:285`, `:309` |
| preview-mode, the skin-picker bullet, and skinning-§10 | compliant | `core/SkinSetup.lua:357-384`; `tests/test_skin_picker.lua:239`, `:250`, `:288` |
| preview-mode: feed the preview through the same render path (SHOULD) | compliant | `NS.Style.Element(f, cfg, false, …)` then `styler.FillPreview` (`modules/Preview.lua:192-196`); `tests/test_render_coverage.lua` holds both sides to every row |
| preview-mode, *The in-game simulator* (MAY), with anti-patterns #47, #112 and #126, and options-ui-§15's *Sim mode* row | not applicable | No simulator ships (`01_INVENTORY.md` C) |
| preview-mode, *Sample characters*, rules 1 to 6, and anti-pattern #128 | compliant | Rule 6 binds from the re-vendor of `LibKa0s v1.113.0`; this addon vendors v1.129.0. No named person is drawn, and `tests/test_sample_names.lua` keeps it that way. Rules 1 to 5 have no identity to grade. |
| preview-mode, *Kept current*: **Coverage** | four gaps on Retail, seven on Forever | the matrix above |
| preview-mode, *Kept current*: **Currency**, matching the patch the TOC names (toc-file-§3), checked against the client's own DB2 (clients-§10) | Retail compliant; **WoW Forever not** (P1, TS-1) | `01_INVENTORY.md` 1.4: 14 of 14 resolve on 12.1.5.70783; 6 of 14 on 1.60.1.70938 |
| preview-mode, *Kept current*: **Fidelity** | compliant | Every field the sets carry is read: `spellId` by `resolve` (`modules/Preview.lua:109`), then `name`, `icon`, `remaining`, `duration`, `stacks` and `dispel` by each style's `FillPreview` (`modules/Style_Bars.lua:405-424`, `modules/Style_Icons.lua:195-206`, `modules/Style_Text.lua:691-711`). No option a set sets has been removed. |
| preview-mode, *Kept current*: the release record (automated-tests-§5) | not yet owed | the last release, 1.1.0, predates v2.87.0; the next `/dev-copilot:bump-version` writes the first `## Preview and simulation data` |
| clients-§6: a dual-client addon's smoke covers both clients | gap | No row checks the placeholders' names and icons on Forever. CONT-19 and CONT-21 are Retail rows. TS-1 owes one. |
| clients-§5: per-client seed data | gap | The placeholder ids name game content per client but sit in one shared table (`core/Constants.lua:436-459`). The spell categories split it (`defaults/Categories_Forever.lua`, `defaults/Categories_Retail.lua`). TS-1. |
| slash-commands-§3 and slash-commands-§7: the `test` row, and its refusal while stood down | compliant | `settings/Slash.lua:83`; `tests/test_disabled.lua:580` |
| events-frames-taint-§11: sends under test mode | not applicable | The addon sends no chat. A preset preview writes the player's own containers to a snapshot, by the presets spec (`modules/Presets.lua:168-176`); that is not simulated data. |
| localization: new labels through the locale table; names never | compliant | the strip text and the TEST tag go through `L` (`modules/Anchors.lua:1231`, `modules/Preview.lua:260`); spell names are client data or literal fallbacks, never `L` |
| savedvariables: session-only stores | compliant | `NS.State.testMode` is never saved (`core/State.lua:11-21`); placeholder copies live in a module-local cache (`modules/Preview.lua:103`) |
| testing-§12, a test that cannot fail | compliant | `tests/test_render_coverage.lua` checks each exemption is still needed; `tests/test_sample_names.lua:60` plants a name to prove the scan is falsifiable |
| frame-layering-§2: the strip in the display's chrome band, ignoring the parent's alpha | compliant | `modules/Anchors.lua:1234`; the level is the library's dock |
