# Aura Master (Retail and Forever)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
![CurseForge Version](https://img.shields.io/curseforge/v/1698345)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-2788%2F2788_passing-green)](docs/automated-tests/RESULTS.md)

![Aura Master: Your buffs and debuffs, your way](https://media.forgecdn.net/attachments/2505/218/auramaster-showcase-webp.webp)

Aura Master lets you build your own buff and debuff displays. Each one is a container. You pick
whose auras it shows (yours, your target's, your focus's or your pet's), whether it shows buffs,
debuffs or your weapon enchants, and whether they draw as timer bars, as icons or as lines of text.
Make as many as you like, put them anywhere on screen or attach them to each other or to any in-game
frame, and trim each one down to the auras you actually care about. Each container picks from the
built-in spell categories (offensive cooldowns, defensive cooldowns, movement abilities, utility
spells and so on) or ones you make yourself, and has its own whitelist and blacklist for anything
the categories don't cover.

Aura Master is built on the Aura Container API that arrived in 12.1. The game hides aura details
from addons during combat, so Aura Master never reads your auras at all. It tells the game's own
aura display what to show and how to style it, and the game does the rest, in combat and out of it.

Supports Retail and WoW Forever.

## Screenshots

**_Build your own aura displays_**

![Build your own aura displays](https://media.forgecdn.net/attachments/2505/219/auramaster-showcase-01-jpg.jpg)

**_One container for every job_**

![One container for every job](https://media.forgecdn.net/attachments/2505/220/auramaster-showcase-02-jpg.jpg)

**_The same set, as icons_**

![The same set, as icons](https://media.forgecdn.net/attachments/2505/221/auramaster-showcase-03-jpg.jpg)

**_A full setup in one click_**

![A full setup in one click](https://media.forgecdn.net/attachments/2505/222/auramaster-showcase-04-jpg.jpg)

**_Any number, each its own way_**

![Any number, each its own way](https://media.forgecdn.net/attachments/2505/223/auramaster-showcase-05-jpg.jpg)

**_Only the auras you care about_**

![Only the auras you care about](https://media.forgecdn.net/attachments/2505/224/auramaster-showcase-06-jpg.jpg)

**_Your spells, your categories_**

![Your spells, your categories](https://media.forgecdn.net/attachments/2505/225/auramaster-showcase-07-jpg.jpg)

**_Drag, drop, attach_**

![Drag, drop, attach](https://media.forgecdn.net/attachments/2505/226/auramaster-showcase-08-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/227/auramaster-showcase-09-jpg.jpg)

_[Watch on YouTube](https://www.youtube.com/watch?v=lJoZiVA_SBE)_

## Usage

### Getting started

A fresh install starts you on the Simple preset: three containers, with your buffs as bars in the
top-right corner, your weapon enchants under them and your debuffs beside them. A small **Choose a
preset** window opens the first time so you can pick a bigger set instead. If you used Aura Master
before presets, it opens once for your account and changes nothing unless you apply a preset.

Containers start locked. `/am unlock` puts a handle on each one so you can drag it, and `/am lock`
puts the handles away; the gear on a handle opens that container's settings. Drop a container next
to another and it attaches there, following that one as it grows. Both handles light up green
before you let go; hold Shift as you drop to place it without attaching. To detach one, drag it
away until the marks turn red; let go sooner and it snaps back. If a container ends up lost,
`/am resetposition` moves every container back to its default spot.

`/am disable` hides every container and `/am enable` brings them back, and `/am profile Raid`
switches to the profile called Raid (`/am profile` on its own lists them). A left-click on the minimap
button opens the settings. Its right-click menu toggles the addon, the lock and test mode, and opens
the skin picker; **Minimap button** on General → Master controls hides it.

### Presets

Presets build a whole set of containers at once: Simple (3), Intermediate (8), Advanced (20,
with cooldown call-outs in the middle of the screen, the full target stack and two special lists you
fill yourself) or Healer (9, with your heals and what you can dispel on your target and focus), each
as bars or icons, placed for your screen size and clear of your action bars and unit frames. Empty
removes every container so you can start over. Picking
one shows it on your screen with sample auras, and nothing is saved until you press Apply; close the
window, press Escape or enter combat and your own containers come back. A preset's icon rows draw no
time text, since the swipe shows the time left (Icon style → **Time text** → **Show** turns it back
on). When an update rearranges a preset, the containers you made from it follow, except for anything
you've changed yourself. General → **Presets** holds the picker and whether a preset replaces your
containers or goes next to them. `/am preset` opens the picker again, and
`/am preset advanced icons` applies one straight away (add `add` to keep yours); either way it asks
before it deletes anything.

### Test mode

Test mode (`/am test`, or the checkbox on General → Master controls) fills every container with
sample auras, under an amber "Test mode" strip so they never pass for your own. `/am test full`
fills each container with as many as it holds, up to 16, including a two-digit stack count and a
two-hour timer, to show where it wraps; `/am test` puts the usual few back. With **Highlight the
pandemic window** on, the sample that's running out shows the highlight so you can judge its color.
Test mode switches itself off when combat starts.

### Containers

You build your own displays on the Containers page. The dropdown at the top picks the container
you're working on, and the list down the left side takes you through the rest. Click New container,
or type `/am new target debuffs icons` in chat. On General, pick whose auras it shows (yours, your
target's, your focus's or your pet's), buffs, debuffs or weapon enchants, and bars, icons or text.
You can rename, duplicate or delete it there too, or copy another container's settings onto it.

In chat, `/am containers` lists them in the debug console with the selected one marked, `/am select`
followed by a name or id picks the one you're working on, and `/am delete` followed by a name or id
removes one (never in combat). A change made mid-fight waits until combat ends (or until the
encounter, key or match is over), and chat tells you which. If a container draws wrong,
`/am redraw` repaints them all.

### Filters

Filters decides which auras make the cut: who cast them, timed or permanent, a maximum duration, how
they're sorted and how many show, and the spell categories. Each category is set to Show or Hide,
and an aura in any category set to Show is drawn. The Overrides tab holds a whitelist and a blacklist
for single spells, and the whitelist always wins. General → Spell categories is where you change a
category's spells or make your own. If a filter can't work where you've put it, an orange line at
the top of the page says why.

Spell categories and Overrides don't work everywhere, because the game only filters by spell for
buffs on units you can help and debuffs on units you can't, so never on your own or your pet's
debuffs. Where they don't,
**Where spell lists don't apply**, at the top of the container's Categories tab, picks what shows
instead: **Every aura, once** (the default) or **Only my Blizzard categories set to Show**. The
Situations tab, last on Filters, narrows a container further: **Show in** picks the places it shows
(open world, dungeons, scenarios and delves, raids, battlegrounds, arenas), and **Which units**
limits a target or focus container to NPCs or players and to friendly, neutral or hostile ones.
**Container visibility** shows it always, only in combat or only out of combat.
Unlocked or in test mode a container always shows, so you can find it.

### Layout and style

Layout puts the container anywhere on screen, after another container, or on a frame such as your
unit frame or an action bar; **Pick a frame…** closes the settings so you can click the one you want
(`/am pick` does the same from chat).
Growth direction, spacing, scale, opacity, strata, tooltips, click-through and the optional name
label are on Layout too. The last entry in the list, Bar style, Icon style or Text style, holds the
textures, fonts, colors and borders. **Master scale** and **Master opacity** on General → Master
controls apply on top of that, to every container at once. A Text container draws each aura as one
line from a template such as `$spellname$[ x$stacks$][ - $remainingduration$]`, and the page lists
every token it understands; **Glow behind the text** on its Text tab adds a ring of color around
each letter, on top of the outline and shadow. The Animation tab can make the whole line pulse,
blink or bounce. General → Dispel colors picks the color for each dispel type.

### Skins and fades

`/am skin` opens the skin picker, which also appears the first time you log in. Picking one of its
nine skins previews it on your containers in test mode (the eye button toggles test mode), and
nothing sticks until you press Apply; close it or press Escape and your old skin and test mode come
back. General → Skin holds the same choice and can follow
EllesmereUI's look when that addon is loaded. The skin repaints the handles, the debug console and,
once you untick **Ignore settings panel** (on by default), the settings pages. On your containers it
sets the fonts and their shadows, bar textures, border styles and font colors (except a Text
container's), each unless you untick its **Use the skin's** box on a style tab; **Ignore fonts**
keeps every font as you picked it. Bar, background and border colors stay yours unless you tick
their **Use the skin's color**. The rest of the Skin tab is covered in the [settings panel
guide](https://github.com/tusharsaxena/AuraMaster/blob/master/docs/settings-panel.md).

General → Window sets the fades: the preset picker, the debug console and your containers fade in
over 0.2 seconds by default, and the windows fade out as they close. A time of 0 skips that half,
and unticking **Fade windows and displays** shows and hides everything at once. Containers fade in
when you turn the addon back on, never in combat. **Tool window scale**, on the same tab, resizes
the debug console and the skin picker.

Everything else is on the addon's page under Settings → AddOns, which `/am` on its own (or
`/am config`) opens, and `/am help` (or `/auramaster help`) lists every command.

## How the containers work

Midnight stopped letting addons read aura details during combat, which is what every buff and
debuff addon used to rely on. Patch 12.1 added the Aura Container API in its place: an addon creates
an aura container, describes the auras it wants as filter rules, and hands over its own bars, icons
and text, which the game fills in with the details the addon itself is not allowed to see.

So Aura Master never looks at an aura itself. That sounds roundabout, but on 12.1 it's the only way
an addon can still show your auras in the middle of a boss fight. The steps go like this:

- You describe a container: whose auras, which kind, what to filter out and how it should look.
- Aura Master turns your filters into rules the game understands (one set for each category you set to Show, or a single set when none is) and hands them to the aura display the game added in 12.1.
- The game watches that unit's auras, in combat too, where addons aren't allowed to look, and keeps the ones that match.
- For each match the game makes a bar, an icon or a line of text, and Aura Master dresses it with your textures, fonts, colors and border. The game fills in the icon, the name, the time left and the stack count, and runs the countdown.
- When you change a setting, Aura Master rebuilds the rules and redresses what's already on screen as soon as the game allows it.

Two limits come out of this. The game has no rule for "auras without a duration", so for that filter
Aura Master learns which of your and your pet's buffs carry a timer while you're out of combat and
leaves those out; a new timed buff can slip through once before it's learned. And the game only
accepts spell-by-spell lists for buffs on units you can help and debuffs on units you can't.
Elsewhere Aura Master switches that container's spell categories and Overrides off and shows what
**Where spell lists don't apply** asks for, so nothing is drawn twice, and it switches back as soon
as the unit changes sides, in combat too. The Filters section warns you when a container is
affected.

## FAQ

| Question | Answer |
|----------|--------|
| Do I need to install anything else? | No. Everything the addon needs comes inside it. |
| Does it work on WoW Forever? | Yes, from the same download. On WoW Forever the spell categories hold WoW Forever's own spells, every rank of each, worked out from the game's data. A category with nothing to offer there doesn't appear at all, and test mode's sample auras are WoW Forever spells too. Profiles don't carry over between the two games, because each keeps its own saved settings. |
| Why doesn't my change show up in the middle of a fight? | The game locks its aura display whenever aura details are hidden from addons: in combat, during boss encounters, in Mythic+ keys and in PvP matches. Aura Master holds the change and says so in chat. If the lock outlasts combat because an encounter, key or match is still going, it says so once more. The change goes in as soon as the lock lifts. |
| Can I track my party or raid? | Not yet. Player, target, focus and pet work today. Party members are planned, and there's a GitHub issue tracking them. |
| Can I put a container on my unit frame? | Yes. On Layout → Position and growth use **Pick a frame…** and click it, or set **Attach to** to *Named frame* and type the frame's name. If the frame belongs to an addon that hasn't loaded yet, the container waits at its screen position and moves over once the frame exists. |
| Why does my spell list do nothing on my debuffs? | Blizzard only allows spell-by-spell filtering for buffs on units you can help and debuffs on units you can't, so spell categories and Overrides never work on your own or your pet's debuffs. The Blizzard categories, dispel types and the other filters work on any unit. Filters → Categories → Where spell lists don't apply → **Your own and your pet's debuffs** picks what shows instead. |
| Why don't my target's buffs show on enemies? | The game won't filter an enemy's (or a neutral mob's) buffs by spell, so on those targets your spell categories and Overrides are switched off. Filters → Categories → Where spell lists don't apply decides what shows instead, with one choice for NPCs and one for players. **Every aura, once** (the default) shows every buff that gets past Cast by, Duration, Maximum duration and the Blizzard rows you set to Hide. **Only my Blizzard categories set to Show** is stricter: a container built only from spell categories then shows nothing on an enemy. A target debuff container on a friendly target works the same way. **Castable/Dispellable by you** also covers enemy buffs you can dispel or remove (a hunter's Tranquilizing Shot on an Enrage, for example), so set it to Show if you want those. |
| Can I have a target container that only shows on enemy NPCs? | Yes. Filters → Situations → **Which units**: set **Unit type** to NPCs and **Reaction** to Hostile. On any other target the container stays empty and hidden, switching as you change targets, in combat too. Containers on yourself or your pet don't have this setting. |
| Can I show one container only in combat? | Yes. Filters → Situations → **Container visibility**: pick *Only in combat* or *Only out of combat*. **General visibility** on the General page applies to every container as well, so leave it at *Always*. |
| Can I hide a container in raids, or only show it in dungeons? | Yes. Filters → Situations → **Show in** has a checkbox for open world, dungeons, scenarios and delves, raids, battlegrounds and arenas; all start ticked. Untick the places you don't want it. |
| A timed buff showed up in my "without a duration" container. Why? | That filter learns which buffs have a timer while you're out of combat. A buff you've never seen out of combat can slip through the first time; after that it's known. `/am forgettimed` clears everything it learned. |
| How do I cancel a buff? | Right-click it in a container that shows your own buffs or weapon enchants. Untick **Right-click to cancel** on Layout → Mouse if you'd rather it didn't. |
| Can I hide Blizzard's buff and debuff frames? | Yes, on General → Master controls (**Hide Blizzard buffs** and **Hide Blizzard debuffs**). Your weapon enchants live in Blizzard's buff frame and go with it. If you still want to see them, make sure a player buff container's **Weapon enchants** row on Filters → Categories is set to Show (the default). |
| Can I make my own category? | Yes. General → Spell categories → **Make a new category**. Name it, pick buffs or debuffs, then add spells. It shows on every container's Filters → Categories grid marked (yours). It starts on Hide in the containers you already have, so turn it on where you want it; containers you make later start on Show. Renaming keeps your spells and each container's choice; deleting asks first. A category can't switch between buffs and debuffs later; make a new one instead. |
| Can different characters have different setups? | Yes, through the Profiles page. A profile holds every container, so switching profiles swaps the whole set. |
| Why won't the settings open in combat? | The game protects its settings window during combat, so `/am config` prints a gray line instead of opening it. Try again once combat ends. |

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| Nothing shows at all | On General → Master controls, check that **Enable Aura Master** is ticked (`/am enable` ticks it) and that **General visibility** isn't set to *Never*, or to a combat state you're not in. Then check the container's own **Enable this container** box on Containers, and its **Container visibility** under Filters → Situations. |
| I only see the sample auras | Test mode is on. Type `/am test off`, or untick **Test mode** under General → Master controls. |
| A container stays empty and its Filters section says "These filters can never match anything." | Two of your choices rule each other out, such as a spell category set to Show with every spell unticked. Loosen one of them, for example by setting the category to Hide. |
| An orange line says spell categories or Overrides are not applied on some units | That's the game's rule, not a fault. Blizzard won't filter by spell there, so on the units the line names your spell categories and Overrides lists do nothing. What draws there instead is your choice under Where spell lists don't apply, at the top of the container's Filters → Categories tab. |
| I can't drag a container | Containers on the screen or attached to another container drag while unlocked (`/am unlock`), but not during combat. One attached to a named frame follows that frame and doesn't drag: move it with the offsets on Layout → Position and growth, or set **Attach to** back to *Screen*. |
| I dropped a container and it attached itself to another one | Dropping a container close to another one attaches it there, on the side it was nearest. Hold Shift while you drop to place it without attaching, or drag it away again to put it back on the screen. |
| A container attached to a frame is sitting somewhere else | The frame wasn't found, so the container fell back to its screen position. Check the name in **Frame name** (`/fstack` shows frame names), or pick the frame again. |
| Blizzard's buff frame is still showing after I hid it | Blizzard's frames can't be moved during combat. The change goes through as soon as combat ends. |
| My weapon enchants don't show | Enchants appear in a player buff container whose **Weapon enchants** row on Filters → Categories is set to Show (the default). `/am new enchants` makes a container that shows nothing else. You choose which weapon slots count under General → Spell categories → Weapon enchants. Enchants that never expire are skipped while **Hide enchants without a duration** is on. |
| A bar lost its name or its text looks wrong | Type `/am redraw`. `/am redraw light` repaints every container straight away, even in combat. `/am redraw full` also reloads the fonts and re-applies each container's styling; in combat or during an encounter, key or match that part waits, and chat says so. A bare `/am redraw` does the full one when it can and the light one when it can't. |
| Chat says the client has no aura container API | Aura Master needs Retail patch 12.1 or later, or WoW Forever. |
| A container vanished after I clicked the X on its handle | The X turns the container off. Tick its **Enable this container** box on the Containers page to bring it back. Its settings were kept. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/am debug on` and reproduce the bug.
- Type `/am diagnostics`.
- If the debug window isn't open, open it with `/am debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs, ideas and planned work all go in the GitHub issue tracker:
[https://github.com/tusharsaxena/AuraMaster/issues](https://github.com/tusharsaxena/AuraMaster/issues).
Please file reports there rather than in comments, so nothing gets lost.

## Version History

| Version | Date | Highlights |
|---------|------|------------|
| 2.3.0 | 2027-01-02 | - Added Container visibility under Filters → Situations: show a container always, only in combat or only out of combat. General visibility still applies to every container as well<br>- Added Tool window scale on General → Window, which resizes the debug console, the copy and performance windows and the skin picker. Your containers keep their size<br>- Settings tooltips now give the default value, and settings that do nothing until another one is on are grayed out and name the one they need. A few have clearer names: Swipe darkness is now Swipe opacity<br>- Fixed test mode and preset previews staying active after you disabled the addon. Disabling it now ends both and puts your own containers back, after the fight if you're in combat<br>- Updated the list that turns a spell you type into the aura it applies, for patch 12.1.7 and the current WoW Forever build |
| 2.2.0 | 2026-12-26 | - Test mode, the preset picker, applying a preset and changing the skin now spread their work over several frames, so a big layout such as the Advanced preset's 20 containers no longer stalls the game<br>- The Spell categories page lists a category's spells a page at a time, with a button to show more<br>- Going back to a tab on the Filters page shows it straight away instead of building it again<br>- Aura icon art is cropped the same way as in the other Ka0s addons: an icon zoom below 0.08 now draws at 0.08 |
| 2.1.0 | 2026-12-17 | - Added a Window tab under General that sets how long windows and displays take to fade in and out, or turns fading off. Containers and test mode's sample auras fade in as they appear, and the preset picker and the debug console fade in and out<br>- Added headings to the three subsections of the Filters page. The tooltips on the spark, font and glow settings now name the setting they need, and Spark width dims while Show spark is off<br>- Added a minimize button to the debug console that folds it down to its title bar<br>- Fixed Aura Master ending another Ka0s addon's frame pick when its own containers stood down |
| 2.0.0 | 2026-12-13 | - Added WoW Forever support: Aura Master runs on Forever as well as Retail from the same download, and on Forever the spell categories and test mode's sample auras use Forever's own spells, every rank of each<br>- Added presets (Simple, Intermediate, Advanced and Healer, as bars or as icons, placed for your screen size). A picker opens once, shows each preset on your screen before you apply it, and comes back with `/am preset`. A fresh install starts from the Simple preset<br>- Added nine Ka0s skins for your containers, their handles, the debug console and, if you want, the settings pages. You pick one at first login and can change it with `/am skin`, the minimap button's menu or General → Skin<br>- Added a glow behind the text of Text containers, a gear on an unlocked container's handle that opens its settings, and `/am test full`, which fills every container with up to 16 sample auras to show where it wraps<br>- Moved and renamed many settings: Hide Blizzard buffs and debuffs are on General → Master controls, and the style pages are now Bar style, Icon style and Text style. Updated for game patch 12.1.7 |
| 1.1.0 | 2026-10-09 | - Added drag to attach: drag an unlocked container onto another and two dots joined by a line show where it will sit. Drag it far enough away to detach it, or let go sooner and it snaps back<br>- Added a Situations tab, last on Filters, that limits a container to the kinds of zone you pick and, on target and focus, to NPCs or players and to a reaction such as Hostile<br>- Fixed a target container drawing the same buff many times over on enemies. Where Blizzard won't filter by spell, your spell lists stand aside and the Situations tab decides what shows<br>- Split Soft CC into CC Root and CC Snare, and renamed Hard CC to CC Loss of Control. Existing containers show what they showed before<br>- Added `/am redraw` to repaint every container. Typing `/am profile` and a profile's name now switches to that profile from chat |
| 1.0.1 | 2026-09-27 | - Fixed bar names and timers that stayed blank until a `/reload` when a container used an addon font such as Ka0s Prototype. Aura Master now loads every font your containers use at login and again after each loading screen |
| 1.0.0 | 2026-09-27 | - First release: build your own buff and debuff displays for yourself, your target, your focus and your pet, drawn as bars, icons or lines of text<br>- Choose what each one shows with spell categories (the built-in ones or your own), who cast it, how long it lasts, and a whitelist and blacklist<br>- Put a container anywhere on screen, or attach it to another container or to any frame; unlocked, each one shows a handle and an optional name label<br>- Test mode fills every container with sample auras, so you can style it before a real buff turns up<br>- Weapon enchants, dispel-type colors, and `/am diagnostics` for bug reports |

## Credits

The trick that lets a permanent buff draw as a full bar, and the idea of learning which buffs carry
a timer so the rest can be shown on their own, both come from [TinyBuffBars](https://github.com/mixMugz/WoW-TinyBuffBars) by mixMugz, released
under the MIT license.

The **?** on each container's handle is drawn from [Phosphor](https://phosphoricons.com) by Phosphor Icons (MIT, the Fill weight). The **X** on each container's handle, the debug console's close, copy, clear and minimize buttons,
the help marks in the settings, and the skin picker's preview and settings buttons are drawn from
[Open Iconic](https://github.com/iconic/open-iconic) by Waybury (MIT). Only the icons the addon
draws are shipped, each set with its license text beside it.
