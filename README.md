# Aura Master

![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.5_and_Forever_1.60.1-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1698345)
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-2661%2F2661_passing-green)

Supports Retail and WoW Forever. Aura Master lets you build your own buff and debuff displays. Each one is a container. You pick
whose auras it shows (yours, your target's, your focus's or your pet's), whether it shows buffs,
debuffs or your weapon enchants, and whether they draw as timer bars, as icons or as lines of text.

Make as many as you like, and trim each one down to the auras you actually care about. Each
container picks from the built-in spell categories (offensive cooldowns, defensive cooldowns,
movement abilities, utility spells and so on) or ones you make yourself, and has its own whitelist
and blacklist for anything the categories don't cover.

Aura Master is built on the Aura Container API that arrived in 12.1. The game hides aura details
from addons during combat, so Aura Master never reads your auras at all. It tells the game's own
aura display what to show and how to style it, and the game does the rest, in combat and out of it.
A container can sit anywhere on screen, or attach to another container or to any in-game frame.

## Screenshots

**_AuraMaster live in combat_**

![AuraMaster live in combat](https://media.forgecdn.net/attachments/1980/662/auramaster-screenshot-01-jpg.jpg)
_[Watch on YouTube](https://www.youtube.com/watch?v=lJoZiVA_SBE)_

**_Unlocked mode_**

![Unlocked mode](https://media.forgecdn.net/attachments/1979/411/auramaster-screenshot-02-jpg.jpg)

**_Unlocked mode with test spells_**

![Unlocked mode with test spells](https://media.forgecdn.net/attachments/1979/412/auramaster-screenshot-03-jpg.jpg)

**_Spell categories_**

![Spell categories](https://media.forgecdn.net/attachments/1979/413/auramaster-screenshot-04-png.png)

## Usage

A fresh install gives you three containers to start from, the Simple preset: your buffs as bars in
the top-right corner with your weapon enchants under them, and your debuffs as bars beside them. A
small window, **Choose a preset**, opens the first time so you can pick a bigger set instead (more on
presets below). Already had Aura Master before presets? The window opens once at your next login,
once for your whole account, and your containers stay as they are unless you apply a preset and
confirm. The containers start locked. `/am unlock` puts a handle on each one so you can drag it where you want it, and
`/am lock` puts the handles away again. The gear on a handle opens that container's settings. Drop a container next to another one and it attaches there,
following that one as it grows: the other container's handle lights up with a green edge before you
let go, and holding Shift as you drop places it without attaching. To detach one, drag it away until
the marks turn red and let go; let go sooner and it snaps back. Test mode (`/am test`, or the
checkbox on General → Master controls) fills every container with sample auras, so you can see what
you're building without waiting for a real buff. While it is on, an amber "Test mode" strip sits just
outside each container (or each chain of attached ones), above it, or below it when its auras grow
up, so the samples never pass for your own auras. `/am test full` fills each container with as many
sample auras as it can hold, up to 16, to show how far it reaches and where it wraps, with a
two-digit stack count and a two-hour timer among them; `/am test` puts the usual few back. If a bar
or icon container has **Highlight the pandemic window** turned on, the sample that's running out
shows the highlight, so you can judge its color. Test mode switches itself off when combat starts.

**Presets** give you a whole set of containers in one go: Simple (3), Intermediate (8), Advanced (20,
with cooldown call-outs in the middle of the screen, the full target stack and two special lists you
fill yourself) or Healer (9, with your heals and what you can dispel on your target and focus), each as
bars or as icons, placed for your screen size and clear of your action bars and unit frames. Picking
one shows it on your real screen, filled with sample auras, and nothing is saved until you press
Apply: close the window, press Escape, leave the tab or get pulled into combat and your own
containers come back. Every bar is 240 wide whatever your screen size; only where the stacks sit
follows it. A preset's icon rows draw no time text, since the icons are too small to hold it and the
swipe shows the time left; turn it back on under Icon style → **Time text** → **Show**. When an update rearranges a preset, the containers you made from it follow, except for
anything you've changed yourself. Each container's name starts with a number, `[01]`, `[02]` and so on, so
they're easy to tell apart and sort, and closing the picker reminds you in chat that `/am unlock`
lets you move them. They live on General → **Presets**, where you also choose whether a
preset replaces your containers or goes next to them. `/am preset` opens the picker again, and
`/am preset advanced icons` applies one straight away (add `add` to keep yours); either way it asks
before it deletes anything.

Building your own display takes four steps, all on the Containers page. The Container dropdown at
the top picks which container you're working on, and the list down the left side takes you through
the rest.

- **Create a container**. Click New container, or type `/am new target debuffs icons` in chat. On General, pick whose auras it shows (yours, your target's, your focus's or your pet's), whether it shows buffs or debuffs, and whether it draws them as bars, icons or text. You can rename, duplicate or delete it there too, or copy another container's settings onto it.
- **Choose what it shows**. Filters decides which auras make the cut: who cast them, timed or permanent, a maximum duration, how they're sorted and how many show, and the spell categories. Each category is set to Show or Hide, and an aura in any category set to Show gets drawn. The Overrides tab holds a whitelist and a blacklist for single spells, and the whitelist always wins. General → Spell categories is where you change which spells a category holds, or make your own. If a filter can't work where you've put it, an orange line at the top of the page says why.
- **Place it**. Layout decides where the container lives: anywhere on screen, following another container as that one grows, or attached to a frame such as your unit frame or an action bar. **Pick a frame…** closes the settings so you can just click the one you want. Growth direction and spacing sit on the same Position and growth tab, and scale, strata and the optional name label are on Layout too.
- **Make it look right**. The last entry in the list is the container's style, Bar style, Icon style or Text style, with its textures, fonts, colors and borders. A Text container draws each aura as one line from a template such as `$spellname$[ x$stacks$][ - $remainingduration$]`, and the page lists every token it understands. Its text can also glow (**Glow behind the text**, on the Text tab): a ring of color around each letter, in the color, strength, thickness and offset you pick, in addition to the font's outline and shadow. General → Dispel colors picks the color for each dispel type.

Spell categories and the Overrides lists don't work everywhere, because the game only filters by
spell in some places. On your target or focus they work for buffs while you can help that unit (a
friend, a party member) and for debuffs while you can't (an enemy, or a neutral mob); on your own
and your pet's buffs they always work, and on your own and your pet's debuffs they never do. Where
they don't, **Where spell lists don't apply**, at the top of the container's Categories tab, picks
what shows instead: **Every aura, once** (the default) or **Only my Blizzard categories set to
Show**. The Situations tab, last on Filters, narrows a container further. **Show in** has six
checkboxes, all ticked to start with, for open world, dungeons, scenarios and delves, raids,
battlegrounds and arenas, and **Which units** lets a target or focus container show only for NPCs or
players, and only for friendly, neutral or hostile ones, following the target as you change it, in
combat too. Unlocked or in test mode a container always shows, so you can find it. The FAQ below
goes into each of these.

`/am skin` opens the skin picker, the small window that also offers the skins the first time you log
in. Picking one of the nine skins in its list previews it on your containers: the picker turns test
mode on while it is up, its eye button turns test mode off and on again, and closing it puts test
mode back as it was. Nothing sticks until you press Apply; the close button or Escape puts back the
skin you had. The same choices live on General → Skin, which can also follow EllesmereUI's look when
that addon is loaded. The skin repaints the handles, the debug console and, once you turn off
**Ignore settings panel** (it starts on), the settings pages. On your containers it sets the fonts
and their shadows, the bar textures, the border styles and the font colors (a Text container's
excepted), each unless you untick its **Use the skin's** box on a style tab to keep your own;
**Ignore fonts** keeps every font as you picked it. Bar, background and border colors stay yours
unless you tick their **Use the skin's color**. Some skins draw their font a little larger or
smaller so text is as wide as in Ka0s Default; the size you set is kept, and text in your own font
draws at it. The rest of the Skin tab is covered in the
[settings panel guide](https://github.com/tusharsaxena/AuraMaster/blob/master/docs/settings-panel.md).

If you change something mid-fight, it waits until combat ends (or until the encounter, key or match
is over), and chat tells you which. `/am disable` hides every container at once and `/am enable`
brings them back, `/am redraw` repaints them if one drew wrong, and `/am profile Raid` switches to
the profile called Raid (`/am profile` on its own lists them). Everything else is on the addon's page
under Settings → AddOns, which `/am` on its own opens, and `/am help` (or `/auramaster help`) lists
every command.

## How the containers work

Midnight stopped letting addons read aura details during combat, which is what every buff and
debuff addon used to rely on. Patch 12.1 added the Aura Container API in its place: an addon creates
an aura container, describes the auras it wants as filter rules, and hands over its own bars, icons
and text, which the game fills in with the details the addon itself is not allowed to see.

So Aura Master never looks at an aura itself. That sounds roundabout, but on 12.1 it's the only way
an addon can still show your auras in the middle of a boss fight. The steps go like this:

- You describe a container: whose auras, which kind, what to filter out and how it should look.
- Aura Master turns your filters into rules the game understands (one set for each category you set to Show, or a single set when none is) and hands them to the aura display the game added in 12.1.
- The game watches that unit's auras, in combat too, where addons aren't allowed to look, and keeps
   the ones that match.
- For each match the game makes a bar, an icon or a line of text, and Aura Master dresses it with your textures, fonts, colors and border. The game fills in the icon, the name, the time left and the stack count, and runs the countdown.
- When you change a setting, Aura Master rebuilds the rules and redresses what's already on screen as soon as the game allows it.

Two limits come out of this. The game has no rule for "auras without a duration", so for that filter
Aura Master learns which of your and your pet's buffs carry a timer while you're out of combat, and
leaves those out. A new timed buff can slip through once before it's learned. The game also only
accepts spell-by-spell lists for buffs on units you can help and debuffs on units you can't. Where
it won't, Aura Master switches that container's spell categories and Overrides off and shows what
its Where spell lists don't apply setting asks for, every aura once or only the Blizzard categories you set to Show, so
nothing is ever drawn twice. It switches back as soon as the unit changes sides, in combat too. The Filters section warns you when a container is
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
| Why don't my target's buffs show on enemies? | The game won't filter an enemy's buffs (or a neutral mob's) by spell, so on those targets your spell categories and Overrides are switched off. Filters → Categories → Where spell lists don't apply decides what shows there instead, with one choice for NPCs and one for players. **Every aura, once** (the default) brings back every buff that gets past Cast by, Duration, Maximum duration and the Blizzard rows you set to Hide, each drawn once. **Only my Blizzard categories set to Show** is stricter: a container built only from spell categories then shows nothing on an enemy. On a friendly target everything works as you set it. The same goes the other way for a target debuff container on a friendly target. A Blizzard row set to Hide still hides on enemies, and **Castable/Dispellable by you** also covers enemy buffs you can dispel or remove (a hunter's Tranquilizing Shot on an Enrage, for example), so set it to Show if you want those. |
| Can I have a target container that only shows on enemy NPCs? | Yes. Filters → Situations → **Which units** has two dropdowns: set **Unit type** to NPCs and **Reaction** to Hostile. On any other target the container stays empty and hidden. It switches as you change targets, in combat too, and it still shows while unlocked or in test mode so you can find it. Containers on yourself or your pet don't have this setting. |
| Can I hide a container in raids, or only show it in dungeons? | Yes. Filters → Situations → **Show in** has a checkbox for open world, dungeons, scenarios and delves, raids, battlegrounds and arenas. Untick the places you don't want it. It still shows while unlocked or in test mode, so you can always find it to move it. |
| A timed buff showed up in my "without a duration" container. Why? | That filter learns which buffs have a timer while you're out of combat. A buff you've never seen out of combat can slip through the first time; after that it's known. `/am forgettimed` clears everything it learned. |
| How do I cancel a buff? | Right-click it in a container that shows your own buffs or weapon enchants. Untick **Right-click to cancel** on Layout → Mouse if you'd rather it didn't. |
| Can I hide Blizzard's buff frame? | Yes, on General → Master controls (**Hide Blizzard buffs**). Your weapon enchants live in that same Blizzard frame and go with it. If you still want to see them, make sure a player buff container's **Weapon enchants** row on Filters → Categories is set to Show (the default). |
| Can I make my own category? | Yes. General → Spell categories → **Make a new category**. Name it, pick buffs or debuffs, then add spells to it. It shows up on every container's Filters → Categories grid marked (yours), where you set it to Show or Hide like any other. It starts on Hide in the containers you already have, so turn it on where you want it; containers you make later start on Show. Renaming it keeps your spells and each container's choice. Deleting it throws the spell list away, so it asks first. You can't switch a category between buffs and debuffs after you make it; make another one and delete the old one instead. |
| Can different characters have different setups? | Yes, through the Profiles page. A profile holds every container, so switching profiles swaps the whole set. `/am profile Raid` in chat switches to a profile called Raid. |
| Why won't the settings open in combat? | The game protects its settings window during combat, so `/am config` prints a gray line instead of opening it. Try again once combat ends. |

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| Nothing shows at all | On General → Master controls, check that **Enable Aura Master** is ticked (`/am enable` ticks it) and that **General visibility** isn't set to *Never*, or to a combat state you're not in. Then check the container's own **Enable this container** box on Containers. |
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
| Unreleased | Unreleased | - Runs on WoW Forever as well as Retail, from the same download. There the spell categories hold WoW Forever's own spells, every rank of each, and test mode's sample auras are Forever spells too<br>- Added presets: Simple, Intermediate, Advanced and Healer, as bars or as icons, placed for your screen size. A **Choose a preset** window opens the first time (once, for players who already had Aura Master) and shows each preset on your screen before you apply it. `/am preset` opens it again or applies one by name. A fresh install now starts from the Simple preset's three containers<br>- Added skins: nine Ka0s looks for your containers, their handles, the debug console and, if you want, the settings pages. A picker asks the first time you log in, and `/am skin`, the minimap button's menu or the new General → Skin tab change it any time. Each font, texture and border follows the skin until you untick its **Use the skin's** box, and the tab can follow EllesmereUI's look<br>- Added a glow for Text containers: a ring of color around each letter, in the color, strength, thickness and offset you pick (**Glow behind the text** on Text style → Text)<br>- Test mode marks each container, or each chain of attached ones, with an amber "Test mode" strip. `/am test full` fills every container with up to 16 sample auras, a two-digit stack and a two-hour timer among them, to show where it wraps. The sample that's running out shows the pandemic highlight when you have it turned on<br>- An unlocked container's handle has a gear that opens its settings, and right-clicking the handle does the same.<br>- Settings moved: **Hide Blizzard buffs** and **Hide Blizzard debuffs** are on General → Master controls. Sorting joined Filters → General, and **Where spell lists don't apply** sits at the top of Filters → Categories. Layout's Frame, Anchor and Growth tabs are now **Scale and strata** and **Position and growth**. Bar style's background and border settings are on its first tab, **Bar**, Icon style's Size and Cooldown tabs are one **General** tab, and Text style's Font tab is now **Text**<br>- Settings renamed: the style entries in the list on the left are **Bar style**, **Icon style** and **Text style**. Master alpha is **Master opacity**, Scale and Opacity on Layout are **Container scale** and **Container opacity**, Enabled is **Enable this container** and Max duration is **Maximum duration**<br>- `/am containers` lists your containers in the debug console, where you can copy them<br>- Deleting a container, resetting all settings or applying a preset can't be confirmed from the settings once a fight starts<br>- Updated for game patch 12.1.5 |
| 1.1.0 | 2026-10-09 | - Added drag to attach: drag an unlocked container onto another and two dots joined by a line show where it will sit. Drag it far enough away to detach it, or let go sooner and it snaps back<br>- Added a Situations tab, last on Filters, that limits a container to the kinds of zone you pick and, on target and focus, to NPCs or players and to a reaction such as Hostile<br>- Fixed a target container drawing the same buff many times over on enemies. Where Blizzard won't filter by spell, your spell lists stand aside and the Situations tab decides what shows<br>- Split Soft CC into CC Root and CC Snare, and renamed Hard CC to CC Loss of Control. Existing containers show what they showed before<br>- Added `/am redraw` to repaint every container. Typing `/am profile` and a profile's name now switches to that profile from chat |
| 1.0.1 | 2026-09-27 | - Fixed bar names and timers that stayed blank until a `/reload` when a container used an addon font such as Ka0s Prototype. Aura Master now loads every font your containers use at login and again after each loading screen |
| 1.0.0 | 2026-09-27 | - First release: build your own buff and debuff displays for yourself, your target, your focus and your pet, drawn as bars, icons or lines of text<br>- Choose what each one shows with spell categories (the built-in ones or your own), who cast it, how long it lasts, and a whitelist and blacklist<br>- Put a container anywhere on screen, or attach it to another container or to any frame; unlocked, each one shows a handle and an optional name label<br>- Test mode fills every container with sample auras, so you can style it before a real buff turns up<br>- Weapon enchants, dispel-type colors, and `/am diagnostics` for bug reports |

## Credits

The trick that lets a permanent buff draw as a full bar, and the idea of learning which buffs carry
a timer so the rest can be shown on their own, both come from [TinyBuffBars](https://github.com/mixMugz/WoW-TinyBuffBars) by mixMugz, released
under the MIT license.

The **?** on each container's handle is drawn from [Phosphor](https://phosphoricons.com) by Phosphor Icons (MIT, the Fill weight). The **X** on each container's handle, the debug console's close, copy and clear buttons,
the help marks in the settings, and the skin picker's preview and settings buttons are drawn from
[Open Iconic](https://github.com/iconic/open-iconic) by Waybury (MIT). Only the icons the addon
draws are shipped. The icons are bundled inside the LibKa0s payload, with their license text
beside them.
