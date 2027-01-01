# AuraMaster: owed before the release, 2026-12-31

## The owner, in game

- FADE-14 (docs/smoke-tests.md:4067), blank: Tool window scale's tooltip and the four windows it names. New since 2.2.0-release (B8).
- INSTALL-12 on Retail (docs/smoke-tests.md:150, result at :156): last passed 2026-12-25, before the 2.2.0 tag (B7).
- INSTALL-12 on WoW Forever (the same lines): last passed 2026-12-25 (B7).

Run these on the final build, after the accepted code changes. No capture is owed (B11).

## The owner, a decision

52 questions are open in `docs/pre-release-checklist/attempt.json`; 47 of them change files or block the release.

### Audit (4)

- `AM-53` (settings/GeneralPresets.lua:74): Fix the two settings controls that start a feature while the addon is disabled: General > Presets, which says it is previewing when nothing is drawn, and Layout's Pick a frame... (AM-53, slash-commands-§2/§7, SHOULD, Medium; plan steps 1.1, 1.2, 1.5)? Recommendation: Fix it. One small shared helper, two call sites and a test.
- `AM-52` (settings/PresetPicker.lua:713): Fix the preset picker's two message subscriptions that stay registered after the addon is disabled, once the picker has been opened (AM-52, slash-commands-§7, MUST, Low; plan steps 1.3, 1.4), together with its dependent AM-55, the conformance suite that never opens the picker? Recommendation: Fix it. It is small and closes a MUST.
- `AM-42` (docs/automated-tests/RESULTS.md:222): Rule the twelve overdue watch-list files: split settings/Schema.lua as planned and record the other eleven as tracked under AM-42 (AM-42, performance-§10 and automated-tests-§4, MUST, Low; plan steps 3.1 to 3.3)? Recommendation: Track the eleven now, which only edits the Disposition column. Split Schema.lua in this release if there is room; otherwise track it with them.
- `AM-25` (docs/ARCHITECTURE.md:190): Move the 87-line Event Subscriptions section out of docs/ARCHITECTURE.md into docs/data-flow.md (AM-25, documentation-§3, MUST, Low; plan step 2.2)? Recommendation: Fix it. It is a move with no code change.

### Settings panel (12)

- `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` (docs/settings-panel.md:1086): Adopt the 12-row list of looks and behaviors that are fixed on purpose (D-1)? Recommendation: Adopt all 12. Documentation only.
- `SETTINGS:gap:modules/Container.lua:container visibility` (modules/Container.lua:671): Give each container its own combat rule: Always, Only in combat, Only out of combat (D-2)? Recommendation: Build it. One row and one check in a pass that already runs when combat starts and ends.
- `SETTINGS:move:Containers.Filters/Categories` (settings/Filters.lua:680): Keep the 13 Spell categories lines of a buff container in one section, one over the limit of 12 (D-3)? Recommendation: Keep it. The lines are alike and are read as one block.
- `SETTINGS:words:every page/default sentence` (settings/Schema.lua:350): Make the 162 settings that do not say their default say it in their tooltip (D-4)? Recommendation: Fix. One change in one place and a test.
- `SETTINGS:words:Containers.Styles/Use the skin's color` (settings/Schema.lua:327): Say in the 14 Use the skin's color tooltips that class color wins when both are on (D-5)? Recommendation: Fix. These are the shared library's own words.
- `SETTINGS:words:Containers.Bar and Icon style/text tabs` (settings/Bars.lua:139): Gray the rows under a text's Show while Show is off, on the five Name, Time and Stack text tabs (D-6)? Recommendation: Fix.
- `SETTINGS:words:Containers.Layout/Mouse, Label, Position and growth` (settings/Layout.lua:518): Fix the Layout wording: shorter mouse tooltips, and gray the tooltip rows that do nothing while Show tooltips is off or Click-through is on (D-7)? Recommendation: Fix.
- `SETTINGS:words:Containers.Bar style/Bar` (settings/Bars.lua:131): Rename Show the spark on auras without a duration to Show spark on permanent auras, and gray it while Show spark is off (D-8)? Recommendation: Fix. The saved setting keeps its name.
- `SETTINGS:words:Containers.Bar and Text style/Icon` (settings/Bars.lua:195): Rename Icon gap (px) to Icon spacing (px), add px to the two Icon size labels and explain Icon zoom (D-9)? Recommendation: Fix.
- `SETTINGS:words:Containers.Styles/Pandemic` (settings/Bars.lua:234): Gray Pandemic window (seconds left) while nothing uses it, and say what each row on the three Pandemic tabs needs (D-10)? Recommendation: Fix.
- `SETTINGS:words:Containers.Icon and Text style/swipe and effects` (settings/Icons.lua:74): Rename Swipe darkness to Swipe opacity, Seconds per cycle to Cycle duration (seconds) and Faded to to Faded opacity, and gray the swipe rows while the swipe is off (D-11)? Recommendation: Fix. The saved settings keep their names.
- `SETTINGS:words:LibKa0s/composed rows` (settings/Layout.lua:554): Report to LibKa0s that a group of shared rows cannot gray itself, and that some shared tooltips are thin (D-12)? A yes files one issue there, unless one is already open. Recommendation: Report it, once for all.

### Seed lists (12)

- `SEED:retail:movement:1217201` (docs/spell-research/2026-12-30-retail/candidates.json:1172): Retail: should Evade (1217201) be left out of Movement? A dash with a moment of immunity, 1 s recast on charges. It belongs to the Traveler, a separate class id with its own ability set that this build adds, not to one of the 13 playable classes the lists cover. Recommendation: Yes, reject: a Traveler ability outside the covered classes, filed under ALL. There are no Traveler rows in the 2026-09-24 combat logs, so this rests on the build data.
- `SEED:retail:movement:1224039` (docs/spell-research/2026-12-30-retail/candidates.json:1224): Retail: should Sprint (1224039) be left out of Movement? +60% movement speed, 4 s recast. It belongs to the Traveler, a separate class id with its own ability set that this build adds, not to one of the 13 playable classes the lists cover. Recommendation: Yes, reject: a Traveler ability outside the covered classes. The rogue Sprint already ships. There are no Traveler rows in the 2026-09-24 combat logs, so this rests on the build data.
- `SEED:retail:movement:1246688` (docs/spell-research/2026-12-30-retail/candidates.json:1146): Retail: should Effervescent Brew (1246688) be left out of Movement? A +20% speed aura with no description, reached only through a talent entry and new beside the Traveler potions. Recommendation: Yes, reject: a talent effect filed under ALL, not a class ability a player would track; its link to the Traveler is inferred from the ids around it. There are no Traveler rows in the 2026-09-24 combat logs, so this rests on the build data.
- `SEED:retail:movement:1249435` (docs/spell-research/2026-12-30-retail/candidates.json:1236): Retail: should Unburdened Step (1249435) be left out of Movement? +15% speed while below a health threshold; it also shortens the Traveler's Evade. Recommendation: Yes, reject: a passive proc of the Traveler. The owner has rejected procs of this kind (Felfire Haste). There are no Traveler rows in the 2026-09-24 combat logs, so this rests on the build data.
- `SEED:retail:stances:1282885` (docs/spell-research/2026-12-30-retail/candidates.json:1678): Retail: should Feline Communion (1282885) be left out of Stances? A 6 s recast Focus ability that turns the caster into a cat for a short time, in the Traveler's talent tree (1167). Recommendation: Yes, reject: a short attack ability of the Traveler, not a stance. There are no Traveler rows in the 2026-09-24 combat logs, so this rests on the build data.
- `SEED:retail:racials:1253989` (docs/spell-research/2026-12-30-retail/candidates.json:2016): Retail: should Chosen Identity (1253989) be left out of Racials? The Dracthyr toggle, but the row is for class mask 16384, the Traveler alone. Recommendation: Yes, reject: a copy of 360022, which already ships and covers the normal classes. Accept it only if you want Dracthyr Travelers covered too.
- `SEED:retail:racials:1254008` (docs/spell-research/2026-12-30-retail/candidates.json:3180): Retail: should Visage (1254008) be left out of Racials? Named Racial Passive: it lets a Dracthyr switch forms. The row is for the Traveler alone. Recommendation: Yes, reject: an always-on passive, which the Racials list leaves out, as in the earlier racial passive rulings.
- `SEED:retail:hardCC:1256851` (docs/spell-research/2026-12-30-retail/candidates.json:5336): Retail: should Rapture (1256851) be left out of CC Loss of Control? It stuns and burns enemies in a circle every 0.25 s while the caster channels Rapture (1257128), which spends the Traveler's Focus. Recommendation: Yes, reject: an ability of the Traveler's kit, not one of the covered classes. It is a real stun, so accept it if you want Traveler CC shown. There are no Traveler rows in the 2026-09-24 combat logs, so this rests on the build data.
- `SEED:forever:defensives:428708` (docs/spell-research/2026-12-30-forever/candidates.json:467): WoW Forever: should Frenzied Regeneration (428708) be left out of Defensive cooldowns? The version that works outside bear form. A druid gets it only from the bracer rune Improved Frenzied Regeneration (431458, then 431389). It is proposed now because Retail's list gained 22842. Recommendation: Yes, reject: your ruling of 2026-11-14 excludes runes, and Improved Barkskin was rejected on the same ground. The normal 22842 already ships. No Forever combat logs exist.
- `SEED:forever:raidCDs:1250468` (docs/spell-research/2026-12-30-forever/candidates.json:857): WoW Forever: should Tranquility (1250468) be left out of Raid cooldowns? No skill line, talent, trigger or override gives it to a druid, it has no rank, and it heals 5 per tick against 87 for rank 1. It is new in this build. Recommendation: Yes, reject: it looks like an NPC or unused copy, like 21791 and 25817, which were rejected. The four real ranks already ship in Raid cooldowns. No Forever combat logs exist.
- `SEED:forever:healing:1250468` (docs/spell-research/2026-12-30-forever/candidates.json:2763): WoW Forever: should Tranquility (1250468) be left out of Healing? No skill line, talent, trigger or override gives it to a druid, it has no rank, and it heals 5 per tick against 87 for rank 1. It is new in this build. Recommendation: Yes, reject: it looks like an NPC or unused copy, like 21791 and 25817, which were rejected. The four real ranks already ship in Raid cooldowns. No Forever combat logs exist.
- `SEED:forever:stances:1250468` (docs/spell-research/2026-12-30-forever/candidates.json:5718): WoW Forever: should Tranquility (1250468) be left out of Stances? No skill line, talent, trigger or override gives it to a druid, it has no rank, and it heals 5 per tick against 87 for rank 1. It is new in this build. Recommendation: Yes, reject: a heal channel is not a stance, and it looks like an NPC or unused copy, like 21791 and 25817, which were rejected. The four real ranks already ship in Raid cooldowns. No Forever combat logs exist.

### Debug output (20)

- `DEBUG:unsafe:modules/Anchors.lua:fallbackKey` (modules/Anchors.lua:42) **blocks the release**: Stop building a debug key on every placement of a container while logging is off? Recommendation: Yes. It repeats on every visibility pass and nobody reads the result.
- `DEBUG:unsafe:core/AuraMaster.lua:OnProfileCopied` (core/AuraMaster.lua:350) **blocks the release**: Stop turning values to text for the log before the debug check, in the seventeen places the row lists? Recommendation: Yes. The cost is small, but the rule has no smaller size, and the console already does this work.
- `DEBUG:missing:modules/ContainerManager.lua:ApplyVisibility` (modules/ContainerManager.lua:487) **blocks the release**: Write one line, on change, that says how many containers are shown and why each of the others is hidden? Recommendation: Yes. "My container vanished" is the likeliest report, and today neither the log nor the report can answer it. The 2026-09-29 ruling stays: the swap events themselves are not traced, only what they changed.
- `DEBUG:missing:core/Database.lua:climbLadder` (core/Database.lua:674) **blocks the release**: Log a failed settings migration, with its error, so that it is in a copied log? Recommendation: Yes. It is written at login, before logging can be on, so it goes through the queue that holds such lines.
- `DEBUG:missing:modules/Container.lua:addEnchants` (modules/Container.lua:435) **blocks the release**: Log a weapon enchant slot that the client refuses? Recommendation: Yes. Every other engine call in this file already logs its error once; this one drops it, and the enchant is simply missing.
- `DEBUG:missing:modules/Presets.lua:Apply` (modules/Presets.lua:54) **blocks the release**: Log every preset that was refused or failed part-way, with its reason? Recommendation: Yes. Replace deletes first, so a failure half-way is the worst thing this flow can do, and it leaves no trace.
- `DEBUG:missing:settings/Schema.lua:announceWrite:container.bars.bgColor` (settings/Schema.lua:633): Make the settings line name the container, and show colors and lists instead of printing them as a secret value? Recommendation: Yes. The word is wrong as well as unhelpful: a plain color is not a secret, and a reader would look for a taint problem that is not there.
- `DEBUG:missing:modules/Anchors.lua:Place` (modules/Anchors.lua:327): Say which frame a container could not attach to, whether it was missing or refused, and when it lands after all? Recommendation: Yes. The two causes need different answers, and today both read as missing.
- `DEBUG:missing:diagnostics:containers` (modules/Diagnostics.lua:374): Add to the report why a container is hidden, where it is in fact, and its place and unit type settings? Recommendation: Yes. Those settings are the first to suspect when a container hides, and the report leaves them out.
- `DEBUG:missing:settings/PresetPicker.lua:MaybeShowPresetPicker` (settings/PresetPicker.lua:853): Log work that waits for combat to end: the pickers, the end of a preview, and containers set aside? Recommendation: Yes. Each is rare, and each looks like nothing happened.
- `DEBUG:missing:settings/Slash.lua:runNew` (settings/Slash.lua:213): Log the refusals and cancels that only chat tells the player about today? Recommendation: Yes. A copied log then shows what the player tried. The library already does this for its own commands.
- `DEBUG:missing:modules/Presets.lua:RestoreStaleSnapshots` (modules/Presets.lua:302): Hold two kinds of login line until logging starts, so that they can be read at all? Recommendation: Yes. The first one explains containers that changed overnight. The line per container inside a migration step stays as it is, by the note in docs/debug.md.
- `DEBUG:noise:modules/Presets.lua:writeBody` (modules/ContainerManager.lua:751): Write one line per preset instead of one per container? Recommendation: Yes. The summary already says it, and trying four presets in the picker pushes a hundred lines through the console.
- `DEBUG:noise:core/Database.lua:climbLadder` (core/Database.lua:368): Sum up the settings migration in one line, and give a step its own line only when it changed something? Recommendation: Yes. The queue holds 32 lines, so the newest steps, the ones worth reading, are lost today.
- `DEBUG:noise:modules/ContainerManager.lua:FlushPending` (modules/ContainerManager.lua:434): Write one line for an apply that runs in steps, instead of one per step? Recommendation: Yes. The steps are how the work is spread over frames, not something a reader asks about.
- `DEBUG:missing:core/AuraMaster.lua:OnUnitSwap` (docs/debug.md:365): Turn the paragraph on what is left out of the log into its own section, with reasons and dates, and two more rows? Recommendation: Yes. The next check looks for that heading.
- `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` (libs/LibKa0s/DebugLogTiming.lua:121): Report on LibKa0s that the open timer builds its text while logging is off? Recommendation: Yes, report it. It is the library's to fix, and it does not hold this release.
- `DEBUG:unsafe:LibKa0s/Stepper.lua:log` (libs/LibKa0s/Stepper.lua:238): Report on LibKa0s that the stepper builds its text while logging is off? Recommendation: Yes, report it. It is the library's to fix, and it does not hold this release.
- `DEBUG:noise:LibKa0s/OptionsWidgets.lua:throttledCommit` (libs/LibKa0s/OptionsWidgets.lua:1008): Report on LibKa0s that dragging in a color picker floods the log? Recommendation: Yes, report it. It is the library's to fix, and it does not hold this release.
- `DEBUG:missing:LibKa0s/Core.lua:SafeToString` (libs/LibKa0s/Core.lua:71): Report on LibKa0s that a plain table prints as a secret value in debug lines? Recommendation: Yes, report it. It is the library's to fix, and it does not hold this release.

### Test mode (2)

- `SIM:2026-12-09:TS-6` (docs/test-sim/2026-12-30/03_FIX_LIST.md:22): Make the Text style's running-out blink show in test mode too (TS-6)? Recommendation: Leave it. Our blink could look different from the real one, and the color, the part a player picks, already shows.
- `SIM:2026-12-09:TS-7` (docs/test-sim/2026-12-30/03_FIX_LIST.md:23): Give the test mode placeholders a tooltip, so that Tooltip position can be judged there (TS-7)? Recommendation: Leave it. It adds hover handling to frames that today only stop the hover from reaching the world, and Tooltips in combat could still not be shown, because test mode ends in combat.

### Docs (2)

- `DEAD:core/Constants.lua:C.FONT_MONO_NAME` (core/Constants.lua:23): Remove the constant C.FONT_MONO_NAME, which nothing in the addon or its tests reads? Recommendation: Remove it.
- `DOCS:generated:docs/test-cases.md` (docs/test-cases.md:3060): Regenerate docs/test-cases.md, whose one stale line counts the files the prose check skips? Recommendation: Regenerate it with lua tests/run.lua --list, after the seed answers are carried out.

### The version

- Confirm 2.3.0 (03_VERSION.md), or name another number.

### Warnings to read

- W1: Older smoke debt.
- W2: Open lesser bugs and enhancements.
- W3: Screenshots older than the look.
- W5: Seed lists checked against the current build.
- W6: Open MUST deviations graded Low.
- W7: Noise and small gaps in the debug output.

## A command

- `/dev-copilot:wow-pre-release AuraMaster`, after the answers. It carries out the accepted ones and then clears the rest of this group.
- The docs step's finished edits (B1, B13): commit them once the gate is green. They are the 8 files listed in 01_CHECKLIST.md.
  - `DEPENDENCIES.md:115`
  - `docs/settings-panel.md:152`
  - `docs/settings-panel.md:15`
  - `docs/module-map.md:97`
  - `docs/module-map.md:86`
  - `docs/module-map.md:87`
  - `docs/common-tasks.md:224`
  - `docs/common-tasks.md:273`
  - `docs/data-flow.md:306`
  - `docs/performance.md:169`
  - `docs/automated-tests/README.md:53`
  - `docs/ARCHITECTURE.md:351`
- `/dev-copilot:wow-readme apply` (B16): README.md:22-25, the third description paragraph.
- `/dev-copilot:wow-debug-coverage fix` (B18): DC-1 to DC-6, as approved.
- `/dev-copilot:wow-validate-seeds` (W5): record the 12 rulings and regenerate the lists.
- `/dev-copilot:wow-apply-fixes` (W6): the audit rows the owner accepts.
- `/dev-copilot:wow-automated-tests release=2.3.0 commit` (B4, B15), last, on the final code.
- `/dev-copilot:wow-screenshot-showcase` (W3), if the owner wants new screenshots.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once the checklist reads ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist again with `after-bump`.
