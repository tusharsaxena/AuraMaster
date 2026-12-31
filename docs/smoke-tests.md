# Smoke tests — Ka0s Aura Master

These are the in-client checks the headless suite (`docs/testing.md`) cannot make: what the client
draws, what it refuses, and what it does in combat. Run them on a live Retail client at the
`## Interface` the TOC names (the [WoW Forever](#wow-forever) checks name their own client), after a `/reload` on a clean session, with Lua errors on; turn the
debug console on only where a step says so. Checks are grouped by theme and each stands alone once
[Before you start](#before-you-start) is done. Record each run on the check's `Result:` line as
`PASS` or `FAIL`, who ran it and the date, plus a note on anything that failed. Every check has an
ID `<THEME>-<n>`. IDs are stable: a new check takes the next number in its theme, and a retired
check's number is not reused. Checks with no recorded pass, and checks new or corrected on
2026-09-29, are listed under [Pending sign-off](#pending-sign-off).

## Index

| ID range | Theme | What it covers |
|---|---|---|
| INSTALL-1 to INSTALL-13 | Install, load and upgrade | First login, the starter containers, `/reload`, SavedVariables from older builds, and the release build's clean load on each client |
| SLASH-1 to SLASH-11 | Slash commands | `/am` and `/auramaster`, help, unknown verbs, the container verbs, the schema CLI and `/am redraw` |
| PANEL-1 to PANEL-30 | Settings panel and launcher | The tree, landing page, General page, the Containers band and rail, the Blizzard-frame switches, the minimap button and broker, the text rows' save boxes |
| PROFILE-1 to PROFILE-13 | Profiles | The Profiles page, the `/am profile` verb, and what a profile holds |
| STATE-1 to STATE-6 | Master switch | Enable and disable, visibility, the inert disabled addon |
| COMBAT-1 to COMBAT-8 | Combat and restrictions | Deferred changes, the settings lock, resets in combat, Mythic+ keys, the settings confirmations refused in combat |
| DIAG-1 to DIAG-28 | Debug, diagnostics, perf | The debug console, its minimize mark, bulk `[Set]` lines, `/am diagnostics`, `/am perf`, the event trace, resizing the console, its copy window and the perf panel, the console's Diagnostics link, diagnostics turning logging on, the library's own lines (a slash refusal, a stand-down edge, the launcher's at-enable line), and what the log says about placement, visibility, presets, typed words and a settings upgrade |
| CONT-1 to CONT-39 | Containers | Create, duplicate, delete, rename, copy; handles, strips, the close mark and the settings mark, their order and tints, the strip's right-click; test mode (no TEST marker on a locked container, the strip's TEST tag, the docked test-mode strip); unit swaps; empty placeholders; the library's unlock anchor (PS-AM: where the strip sits on every move, the test strip docked on it, the flip off the screen's top, secret geometry); a full container in test mode (`/am test full`) |
| FILT-1 to FILT-71 | Filters and spell categories | Cast by, the category grids, Overrides, the add-a-spell box, aura ids, your own categories, weapon enchants and their names, the help marks' art, where spell lists apply, the Situations tab, its zones, its Unit type gate and Container visibility, the category name save boxes |
| LAYOUT-1 to LAYOUT-40 | Layout | Anchor modes, attaching, chains, growth, anchor points, seams, the name label, mouse and tooltips, the tooltip position with no cursor choice, the library's frame picker |
| DRAG-1 to DRAG-21 | Layout | Drag to attach (issue #22): dropping a container on another, the highlight on the target's strip, the side a drop picks, Shift, loops, detaching and its leeway (green hold, snap back, red past it), the growth-conflict popup, combat, a parent holding auras, frame-attached containers, the strip's tooltip, a drop between pulls in a key, a dropped side surviving a growth change, a drag cut short, a before-side drop with the line between the two join dots, the strip edge following the mark, the strip's tooltip through the library's placer, then above the strip, then above the nearest readable container for a secret strip |
| STYLE-1 to STYLE-33 | Bars and Icons style, fonts | Bars and Icons tabs, the spark, borders, dispel colors, pandemic, the font primer, the pandemic wash in test mode, the Needs tooltip tails |
| TEXT-1 to TEXT-39 | Text style | Templates and tokens, justify, the icon, dispel type word, backdrop and edge, animation, Size to fit, the glow behind the text |
| LAYER-1 to LAYER-6 | Frame layering | Bar borders over the fill, the outline and the name label over the auras, the snap highlight over a Dialog container, the strip at low opacity, the Strata tooltip |
| SETLAYOUT-1 to SETLAYOUT-17 | Settings layout (item 020, settings rework 2026-12-09, settings review 2026-12-30) | Every settings page item 020 moved, regrouped or relabeled, read as `docs/settings-panel.md` describes, with no setting lost, moved or reset; the confirm buttons' ellipsis; the default in every tooltip; the rows a switch grays |
| SKIN-1 to SKIN-59 | Skins | The skinning rollout: the one-time HUD reset under Ka0s Default, Ka0s Default otherwise unchanged, the Skin tab, each skin on the HUD, the unlock furniture, the settings pages and the tool windows, other addons stock, the font and texture companions and overrides, combat, EllesmereUI on, off and back, the copy, profiles, tooltips and popups, the first-run skin picker; the library follow-ups (each skin's HUD face, Ignore fonts on the HUD, the picker's title, the strings newly in the skin's face); the skin fonts run (the Font outline, From skin flags, `/am skin`, width parity, the HUD size scale, the own faces and glow back, the strips' re-fit); the LibKa0s v1.108.0 re-vendor (the strip edge on a switch, the spark's row); the six colors kept off the skin and v21's move undone (owner 2026-11-22); High Contrast's 1 px HUD shadow (LibKa0s v1.112.0) |
| DEGRADED-1 to DEGRADED-2 | Library-absent install | The launcher libraries missing; test mode without LibKa0s |
| LOC-1 to LOC-2 | Non-English client | Spell names from the client, adding a spell by its localized name |
| PRESETS-1 to PRESETS-54 | Presets | Each client: a new profile's Simple seed at the real screen size, the first-run preset picker before the skin picker (Escape, Not now, Empty), each preset in each style, Apply in Replace and Add, Stop preview, leaving the tab, closing the panel, a `/reload`, a profile switch and combat mid-preview, `/am preset` and its confirm, another Ka0s addon's skin picker, the cost of a swap, an existing profile after schema v19; the owner's round 1: the side stacks growing up, the corner group's place, the call-outs' look and place, the picker on the skin picker's spot with the call-outs clear of it, the side stacks' lower base, opened unlocked, its lock and test buttons, Apply locking, Not now putting the lock back; the owner's round 2: the call-outs' glow, the focus stack of its own and its clearance from the far stack, Player debuffs lined up with the focus column, the Presets tab on the General page; the owner's round 3: the right-hand cluster lined up, Player debuffs attached to Player buffs, equal bar widths, debuff bars colored by dispel type over a 50% background, the numbered names, the unlock hint in chat; the owner's round 4: the player stack nearer the center, the target cluster mirroring it, the call-outs at the picker's top, the picker once per account for existing players and never twice for a new one; the owner's round 5: every pick unlocking and turning test mode on, Empty previewing an empty screen; the SmokeTest baseline (Advanced), an icon row's side follower; the picker's footer on the library's (LibKa0s#89); the picker's title marks, settings and close (LibKa0s#86); the owner's 2026-11-23 restack: the towers' new order and colors in the preview, a fresh Advanced and Intermediate, bars 240 on every screen, an existing profile after schema v23 on each client; the picker keeping its gear under the companion rule (standard v2.119.0); its dropdown's selected preset reading apart in every skin (standard v2.120.0); a preset's icon rows without time text, fresh and after schema v25 |
| FADE-1 to FADE-14 | Window fade (LibKa0s#98) | The General > Window tab and its three rows; the preset picker fading in and out, a reversal by a double toggle, 0 s and the fade off; a container fading in on the stand-up and hiding at once on the stand-down, at its own opacity; the library's own windows following the setting; test mode fading its placeholders in and ending at once, and held across a stand-down to fade in with the stand-up; Tool window scale, the tab's fourth row, the default a composed row's tooltip says, and the windows Tool window scale's tooltip names |
| FOREVER-1 to FOREVER-16 | WoW Forever | Each check names its client: the AddOns list and a clean load on Forever, the default skin per client, a rank-1 aura in a buff container, Forever's own spell lists, each Blizzard token and flag row measured on Forever, the gate on an empty category, hiding the Blizzard buff and debuff frames, weapon enchants, a typed cast id rewritten, the Retail regression, and the test-mode placeholders naming Forever's own spells |

## Before you start

- **Clients (clients-§6).** The addon serves Retail and WoW Forever. Every check outside the
  [WoW Forever](#wow-forever) section runs on **Retail**, where its recorded result was taken; that
  section names the client for each of its checks.
- **Client.** Live Retail at the TOC's `## Interface` (120100 when this was written). `/console
  scriptErrors 1`, or BugSack, for the whole run: every check expects no Lua error and no
  `ADDON_ACTION_BLOCKED` or taint warning unless it says otherwise. Chat lines carry the cyan `[AM]`
  tag.
- **Place.** A training dummy, with a party or a friendly player nearby for the target and focus
  checks. COMBAT-2, COMBAT-7, DIAG-11 and DIAG-12 need a Mythic+ key or a boss encounter.
- **The starter set.** Most checks start from the four starters a fresh profile got before schema
  v19: #1 *Player buffs* (bars), #2 *Player debuffs* (icons, growing left), #3 *Target debuffs
  (mine)* (icons, growing right) and #4 *Player cooldowns* (Text). Since v19 a new profile starts
  from the Simple preset instead (PRESETS-1), so take a spare profile that still holds the four (a
  profile seeded before v19 keeps them, PRESETS-19; Profiles → Copy From copies one), or build them
  on a new one with `/am new` and rename them. Use the spare profile (PROFILE-2) so your own set is
  not touched.
- **The chain.** LAYOUT and some CONT checks use a chain: three Text containers A, B and C, each
  Justify Center and growing down, B attached to A and C attached to B (Layout → Anchor → Attach to
  *Another container*), both anchor-point rows left on Automatic. Name them so the names fit their
  strips.
- **Upgrade checks** (INSTALL-5 to INSTALL-8) need a copy of `WTF/Account/ACCOUNT/SavedVariables/AuraMaster.lua`
  saved by an older build. Back the file up first: a profile loaded once on a newer build cannot go
  back.
- **Opening the settings.** `/am` opens the panel. Filters, Layout and the style sections (Bars,
  Icons, Text) are entries of the rail on the Containers page, not Settings tree entries; the band's
  Container picker chooses which container they edit.

## Install, load and upgrade

**INSTALL-1. Fresh install.** Remove `WTF/Account/ACCOUNT/SavedVariables/AuraMaster.lua` and log in →
the world loads with no Lua error. Result: pass (owner-marked 2026-10-10)

**INSTALL-2. Starter containers.** On that fresh install, with no setup → the Simple preset's three
containers appear as bars (schema v19): *[01] Player buffs (all)* near the top-right corner (how far
in: PRESETS-38), *[02] Weapon
enchants* attached under it, and *[03] Player debuffs (all)* joined to its left side; and the first-run
preset picker shows (PRESETS-2). Your current buffs show in Player buffs (all), every one but your
weapon enchants, which show in Weapon enchants; take a debuff (a fall, or a mob's) → it appears in
Player debuffs (all). Before v19 this check named four starters; it was re-opened for the Simple
seed. Result:

**INSTALL-3. Reload.** `/reload` → no Lua error; every container is where it was. Result: pass (owner-marked 2026-10-10)

**INSTALL-4. Deleted starters stay deleted.** Delete all of them (Containers → General → Delete),
`/reload` → they do not come back, because the profile is marked seeded. Get them back with
General → Reset all settings (PROFILE-4). Result: pass (owner-marked 2026-10-10)

**INSTALL-5. Upgrade from before schema v2.** On a build before schema v2, in two profiles: untick a
starter spell in *Core healing* and add a spell to *Lesser healing* on one container; add a spell to
*Defensive cooldowns* on a second container; set a bar container's **Color by** to dispel type and
change its Magic color; leave a container's strata at Medium. Log in on this build → no Lua error.
General → Spell categories lists one *Healing* category (no Core or Lesser healing) holding the added
spell, with the starter unticked; *Defensive cooldowns* holds the other added spell. Dispel colors →
Magic shows the color you set. Layout → Frame → Strata reads High where it was Medium. Switch to the
other profile → the same. Result: pass (owner-marked 2026-10-10)

**INSTALL-6. Upgrade of a Weapon enchants container (schema v5).** Use a SavedVariables file with a
Weapon enchants container whose "Always shown" list held spells. Log in, then `/am debug on` → the
console's `[Init]` line reads `schema v12`. The container now reads unit Player, aura type Buffs,
only **Weapon enchants** shown on Filters → Categories, and an empty Overrides list; it draws no
group from the cleared whitelist. Apply an enchant (a sharpening stone, a rogue poison, a shaman
imbue) → it shows, with no "can never match" warning. The Aura type dropdown on Containers → General
offers Buffs and Debuffs only. Result: pass (owner-marked 2026-10-10)

**INSTALL-7. Size to fit on upgrade (schema v8 and v9).** On a SavedVariables file from before
schema v8 → every Text container keeps its Width and Height, and **Size to fit** is unticked on its
Text page. `/dump` a bars and an icons container's stored `text` table from `AuraMasterDB` → no
`autoSize` key; a Text container keeps its stored value. Change a bars container's Style to Text →
**Size to fit** starts ticked. Result: pass (owner-marked 2026-10-10)

**INSTALL-8. Chains stay put through the attach upgrades (schema v8 to v11).** Note where every
chain sits on the old build, locked and in test mode. Log in on this build, then `/am debug on` →
the console's `[Init]` line reads `schema v12`. Every chain sits where it did, locked and in test
mode, with these exceptions only: a follower that was on the old default side now reads Automatic in
both anchor-point rows and takes Automatic's place, so a Text follower justified Center moves to the
center, and one justified to its growth's end side to that end (LAYOUT-10); an Icons or Bars
follower under a Text parent justified Center moves to the center (LAYOUT-12). A follower that had a
picked side reads that pick in both rows (Side Bottom reads Parent **Bottom**, This **Top**). A
container attached to another with the old 0/-4 offsets reads 0/0 on its Layout page; any other
offsets are unchanged. `/am select` a screen container, `/am get container.attach.y` → `0`; `/am
diagnostics` lists no `attach.y=-4`. Switch a container that was on the screen to Another container
→ it gains no 4px nudge (its X/Y offsets read 0). `/am get container.attach.edge` → "Setting not
found". `/reload`, then `/am debug on` → nothing has moved, and the `[Init]` line still reads
`schema v12`. Result: pass (owner-marked 2026-10-10)

**INSTALL-9. Soft CC splits into CC Root and CC Snare (schema v12).** On the old build, in two
profiles: set a debuff container's **Soft CC (roots & snares)** to **Hide** in one, and leave another
container's at **Show**; on General → Spell categories remove **Entangling Roots** and **Hamstring**
from Soft CC and add a spell id of your own. Log in on this build, then `/am debug on` → the
`[Init]` line reads `schema v12`. On Filters → Categories the Spell categories grid holds **CC Loss
of Control**, **CC Root**, **CC Snare** and **Racials**, with no Soft CC row; the container that hid
Soft CC has **both** CC Root and CC Snare on **Hide**, the other has both on **Show**, in each
profile. On General → Spell categories, **CC Root** lacks Entangling Roots, **CC Snare** lacks
Hamstring, and your added id is on **both**. Root a dummy with Entangling Roots → a CC Root container
draws it and a CC Snare one does not; Hamstring it → the other way round. Result: pass (owner-marked 2026-10-10)

**INSTALL-10. The pruned LibKa0s copy loads (v1.75.0).** With Aura Master enabled, `/reload` → no
Lua error. `/am help`, `/am diagnostics` and the settings panel (`/am`) open as before. In the
installed folder, `Interface/AddOns/AuraMaster/libs/LibKa0s/media/icons/` holds only `clear.tga`,
`close.tga`, `copy.tga`, `help.tga`, `info.tga` and `LICENSE-open-iconic.txt`, with no `phosphor/` or
`game-icons/` folder, and the packaged zip is about 28 MB smaller than an unpruned v1.75.0 copy would
make it. Result: pass (owner-marked 2026-10-23)

**INSTALL-11. The schema proof still runs at load (FX-AM-SIZE).** `NS.ValidateSchema` moved to its own
file, `settings/Schema_Validate.lua`. Fully exit and restart the client: the file is new, and `/reload`
does not see new files. Log in with Lua errors on → no Lua error and no `schema error:` line in chat,
and `/am get container.bars.width` answers a number. Fail: a load error naming that file, or a
`schema error:` line. Result:

**INSTALL-12. The release build loads clean on each client (releasing-§2.B7). Client: Retail, then WoW
Forever.** On the build being released, with Lua errors on (`/console scriptErrors 1`, or BugSack), on
each client in turn: log in to the world → no Lua error and no taint warning; then `/reload` → still
no Lua error, every container is where it was and `/am help` answers in chat. Record each client on
its own part of the line, with the date it ran. Fail: any Lua error at login or after the reload, on
either client.
Result: Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)

**INSTALL-13. The schema split loads (AM-42). Client: Retail, then WoW Forever.** The bulk bracket moved
to its own file, `settings/Schema_Bulk.lua`. Fully exit and restart the client: the file is new, and
`/reload` does not see new files. Log in with Lua errors on → no Lua error. `/am debug`, then a page's
**Defaults** on a container you changed two settings of → both go back, and the console carries one
`[Set]` line for the act that counts 2 rows. Fail: a load error naming that file, or a `[Set]` line per
row. Result:

## Slash commands

**SLASH-1. Opening the settings from chat.** `/am` → Settings opens at **Ka0s Aura Master** with no
chat line. `/am` followed by only spaces, `/auramaster`, `/am config` and `/am options` (an alias of
`config`) → the same. In combat, `/am` and `/am config` → the gray "cannot open settings during
combat — Blizzard's category-switch is protected" line, no taint warning, and the panel does not pop
open when combat ends. Result: pass (owner-marked 2026-10-10)

**SLASH-2. Help.** `/am help` → the version line, then one row per command, 25 in all: a gold `/am
verb`, an em dash and a white description. `profile`, `test`, `redraw` and `diagnostics` are listed,
`redraw` right after `forgettimed`, `diagnostics` right after `debug`, and the `debug` row does not mention `diag`. Result: pass (owner-marked 2026-10-10)

**SLASH-3. Unknown verb.** `/am wibble`, and `/am preview` → the unknown-command line, then the help
block. Result: pass (owner-marked 2026-10-10)

**SLASH-4. Version.** `/am version` → the version on the TOC's `## Version` line, as `v<version>`.
Result: pass (owner-marked 2026-10-10)

**SLASH-5. List containers.** `/am containers` → one line per container in creation order (not by
name), the selected one marked `>`. Result: pass (owner-marked 2026-10-10)

**SLASH-5a. Containers is a report (LibKa0s#79, amends SLASH-5).** With `/am debug off` and the
console closed, `/am containers` → the debug console opens with an `/am containers` header and one
line per container in creation order, the selected one marked with a green `>` and a disabled one
ending ` - disabled`; chat shows exactly one line, `containers: N lines written to the debug console.
Use Copy to share it.`, where N is the container count plus one. Copy pastes the lines as plain words,
with no `|c` codes. Logging is still off afterwards (the title bar reads Debug Off). Delete every
container (or use a fresh profile with none), then `/am containers` → only `No containers yet — /am
new creates one` in chat, and the console does not open. Result: pending

**SLASH-6. New from chat.** `/am new target debuffs icons` → `Created …` naming a
target/debuffs/icons container, which appears on screen, becomes the selected one, and whose Layout →
Growth → Fill reads Rows. `/am new text` → a Text container whose Fill reads Columns. `/am new
nonsense` → `Unknown word 'nonsense' …`, nothing created. Result: pass (owner-marked 2026-10-10)

**SLASH-7. Select.** `/am select 1`, and `/am select player buffs` in any case → `Selected …`. `/am
select 999` → `No such container …`. Result: pass (owner-marked 2026-10-10)

**SLASH-8. The schema CLI.** `/am get container.name` → the selected container's name, annotated in
gray. `/am set container.layout.scale 1.5` → it grows; `/am reset container.layout.scale` → back.
`/am list` → every row, the `container.` rows annotated. `/am get container` and `/am set container 1`
→ both answer "Setting not found: container", and `/am list` reads as before. Result: pass (owner-marked 2026-10-10)

**SLASH-9. Light redraw.** With the starter containers showing, `/am debug on`, then `/am redraw light`
→ `Light redraw: N container(s) repainted`, N counting the containers on screen, and the console
shows `[Apply] redraw light: N container(s) flipped`. Every container still shows the same auras
with their timers running. `/am redraw LIGHT` → the same. `/am redraw everything` → `Usage: /am
redraw [light|full]` and nothing else. Pull a dummy and `/am redraw light` in combat → the same
line, no "will apply" notice, no taint warning and no `ADDON_ACTION_BLOCKED`. Result: pass (owner-marked 2026-10-10)

**SLASH-10. Full redraw.** Out of combat, `/am debug on`, `/am diagnostics`, then `/am redraw full`
→ `Full redraw: fonts primed, N container(s) repainted, every container re-dressed`, and the console
shows `[Apply] redraw full: N container(s) flipped, re-apply queued`, then `[Apply] applied M
container(s)`. `/am diagnostics` again → each `[Cont]` line's `retired=` count is the same as before:
no engine was rebuilt. Pull a dummy and `/am redraw full` in combat → `Full redraw: fonts primed, N
container(s) repainted; the re-dress waits until it is allowed`, then `[AM] Aura Master settings
changes will apply when combat ends.` (unless that line already printed this fight); leave combat →
`[Apply] applied M container(s)` with no error. Result: pass (owner-marked 2026-10-10)

**SLASH-11. Bare redraw.** Out of combat, `/am redraw` → the `Full redraw: …` line of SLASH-10. In
combat, `/am redraw` → `Light redraw: N container(s) repainted`, then `A full redraw has to wait
right now, so a light one ran; /am redraw full queues the rest`, and no "will apply" notice. Inside
a Mythic+ key or a boss encounter, out of combat between pulls → the same two lines. `/am disable`,
then `/am redraw`, `/am redraw light` and `/am redraw full` → each answers only `Ka0s Aura Master is
disabled — enable it with /am enable`; `/am enable` after. During the suspended arm of a perf
capture (`/am perf measure b`), `/am redraw` and `/am redraw full` → `Full redraw skipped: Aura
Master is stood down while a perf capture runs`, and `/am redraw light` → `Light redraw: 0
container(s) repainted`. Result: pass (owner-marked 2026-10-10)

## Settings panel and launcher

**PANEL-1. Landing page and tree.** `/am config` out of combat → Settings opens at **Ka0s Aura
Master**: the logo, the Notes line, the Slash Commands list matching `/am help`, and no tab strip.
The tree under it reads **General · Containers · Profiles**, with no Filters, Layout, Bars, Icons or
Text entry, indented or not. Result: pass (owner-marked 2026-10-10)

**PANEL-2. The General page.** General → the strip **[ Master controls ][ Presets ][ Spell categories
][ Dispel colors ][ Skin ]**, and no Container picker above it. Master controls reads, two per line: Enable
Aura Master | General visibility / Master scale | Master opacity / Lock frame | Debug console /
Minimap button | **Test mode** / **Hide Blizzard buffs** | **Hide Blizzard debuffs**, then **Reset
position** and **Reset all settings**. (Amended by AM-05, 2026-10-29: item 020's **Blizzard frames**
label and AM-01's **Skin** tab last. Rewritten by the settings rework 2026-12-09: the Blizzard frames tab
is gone and its two switches close Master controls; Presets is second.)
Result: pass (owner-marked 2026-12-10)

**PANEL-3. Master scale and alpha.** Change **Master scale** and **Master alpha** → every container
scales and fades together, multiplying each container's own Layout → Frame scale and opacity.
Result: pass (owner-marked 2026-10-10)

**PANEL-4. The Containers band.** Open Containers → the band above the rail and tab strip holds the
**Container** picker and **New container** side by side and aligned; the General section's first tab
is named **General**. Hover New container → its tooltip. The picker switches the page's subject.
Flip the picker between two containers 20 times, then `/dump collectgarbage("count")` → it stays
flat against a reading taken before. Result: pass (owner-marked 2026-10-10)

**PANEL-5. The Containers General tab.** Containers → General → **Enable this container** alone on
the first line with no heading over it, then the subsection heading **Name and what it shows** with
Name | Unit / Aura type | Style under it, then Duplicate and Delete, then, with two or more
containers, Copy settings from. Select a container and **Delete** it → the picker and New container
are still there, and the picker lists what is left. (Rewritten by the settings rework 2026-12-09:
Name moved under the heading, and Enable leads alone.) Result: pass (owner-marked 2026-12-10)

**PANEL-6. General Defaults keeps the name.** Rename #1 and change its Unit, then press **Defaults**
on Containers → General → Enabled, Unit, Aura type and Style go back to their defaults, and the name
you typed stays. Result: pass (owner-marked 2026-10-10)

**PANEL-7. The rail.** Open Containers with #1 selected → the band is on top, and the rail on the
left lists General · Filters · Layout · Bars. The rail's top edge is level with the top of the tab
art, not the empty space above it. Result: pass (owner-marked 2026-10-10)

**PANEL-8. Only the controls scroll.** Rail → Bar style → Bar, scroll to the bottom → only the
controls move; the band, the rail and the tab strip stay put. Result: pass (owner-marked 2026-10-10)

**PANEL-9. The first draw after a reload.** `/reload`, then open Containers as the first page of the
session → the tabs sit in one row to the right of the rail from the first frame, not stacked one per
row and none under the rail. Result: pass (owner-marked 2026-10-10)

**PANEL-10. The rail's look.** Look at the rail and hover each entry → the tree-pane look (a dark
fill and a thin gray tooltip border); entries gold, the selected one white on a blue bar, a highlight
on hover, visibly different from the gold tabs. Each entry's tooltip says what the section holds.
Result: pass (owner-marked 2026-10-10)

**PANEL-11. The style section follows the container.** Make a second bars container (Containers →
**New container**), then pick #1 in the band and open Bars → **Icon**. Pick the new container in the
band → the page stays on Bars → **Icon**, now showing the new container. On Bars, pick #2 (icons) in
the band → the style entry renames to Icons, its tabs follow, and the page stays on the style section,
not General. Back on #1's Bars, change Containers → General → Style to Icons → the same. Open Layout →
the band still has the same container selected. Result: pass (owner-marked 2026-10-10)

**PANEL-12. Each section keeps its tab.** Filters → Categories, then Layout, then back to Filters →
Filters opens on Categories. Rail → Bars → Time text, then another section, then Bars → it reopens
on Time text. Result: pass (owner-marked 2026-10-10)

**PANEL-13. Section Defaults.** Change a Layout setting and a Bars setting on #1. With Layout
selected, click **Defaults** → only the Layout rows go back to defaults, on #1 only; the Bars change
stays, and other containers are untouched. Result: pass (owner-marked 2026-10-10)

**PANEL-14. No containers.** With the Filters section open, delete every container (Containers →
General → Delete, each), close the panel, `/am config`, open Containers → the rail lists General
alone with "No containers yet. Click New container, or type /am new." There is no placeholder
"Container" tab and no "Create one on Containers" line. Click **New container** → Filters, Layout and
the style section appear. Result: pass (owner-marked 2026-10-10)

**PANEL-15. A new container lands on General.** Rail → Bars → Time text, then **New container** in the
band → a new container is made and selected, and the page shows the General section and tab with its
Name. Rail → Bars → it reopens on Time text. Keep the panel open, type `/am new` → the page moves to
General on the new container, the same as the button. Go to Filters, close the panel, type `/am new` →
the panel does not open; `/am` → it opens on General with that container. Result: pass (owner-marked 2026-10-10)

**PANEL-16. Media dropdowns.** Every media dropdown (bar texture, background, border, font) opens with
entries in it. Result: pass (owner-marked 2026-10-10)

**PANEL-17. Other Ka0s addons' pages are unchanged.** Open the settings of another Ka0s addon (KickCD
or MultiMeters) → their tab strips, content panels and scroll bars sit where they always did: a page
with no rail does not move. Result: pass (owner-marked 2026-10-10)

**PANEL-18. Container pickers sort by name.** Name three containers "zeta", "Alpha" and "beta" →
the band's Container picker (on every rail section) lists Alpha, beta, zeta, capitals not first,
each followed by its gray "(unit, aura type, style)". Containers → Copy settings from's source and
Layout → Anchor → Parent container (None first) list in the same order. Result: pass (owner-marked 2026-10-10)

**PANEL-19. Section wording.** Containers → General, hover **Aura type** → "Buffs or debuffs. The
Filters section offers the categories of whichever you choose; …". No tooltip or line in the panel
names a Filters, Layout, Bars, Icons or Text *page*. Result: pass (owner-marked 2026-10-10)

**PANEL-20. Hide Blizzard frames.** General → Master controls → **Hide Blizzard buffs** → the default buff
frame goes, with its weapon enchants; **Hide Blizzard debuffs** → the default debuff frame goes.
Untick → both return. In combat, `/am set hideBlizzardBuffs true`, then the other one → chat prints
`[AM] Aura Master settings changes will apply when combat ends.` once, and both apply when combat
ends. Result: pass (owner-marked 2026-10-10)

**PANEL-21. The AddOns list.** Esc → AddOns (or the character-select AddOns list) → *Ka0s Aura
Master* shows the addon's own logo, not a blank square and not a Blizzard icon. Result: pass (owner-marked 2026-10-10)

**PANEL-22. The minimap button.** A round button wearing that logo sits on the minimap ring. Drag it
around the ring → it follows; `/reload` → it is where you left it. Hover it → the title **Ka0s Aura
Master** followed by `v<the TOC version>`, `Enabled: Yes`, `Locked: Yes|No`, `Test mode: On|Off`
(green or red, matching General → Master controls), `Left-click: Open settings`, `Right-click:
Options menu`, nothing twice. `/am unlock` or `/am test` → the next hover says so. `/am disable` →
the tooltip still shows, `Enabled: No`, with the same two hints; `/am enable`. Result: pass (owner-marked 2026-10-10)

**PANEL-23. Left-click opens the settings.** Left-click the button → Settings opens at **Ka0s Aura
Master**, and neither the lock nor test mode changes. `/am disable`, left-click → the panel still
opens. `/am enable`. Result: pass (owner-marked 2026-10-10)

**PANEL-24. Right-click opens the options menu.** Right-click → a menu titled **Ka0s Aura Master**
with exactly three checkboxes, **Enabled**, **Locked** and **Test mode**, each matching General →
Master controls. Click **Test mode** → the menu closes, every container shows placeholders, chat
prints what `/am test` prints, and the Test mode checkbox ticks; right-click again → ticked; click it
→ they go. Click **Locked** → chat prints what `/am unlock` (or `/am lock`) prints, and the handles
appear (or go). Click **Enabled** → chat prints what `/am disable` prints, and the containers go.
Right-click now → **Locked (enable the addon first)** and **Test mode (enable the addon first)** are
grayed and do nothing; **Enabled** brings the addon back with the `/am enable` line. In combat, click
Test mode while it is off → the combat refusal `/am test` prints. Result: pass (owner-marked 2026-10-10)

**PANEL-25. The checkbox and the button agree.** Untick General → Master controls → **Minimap
button** → the button vanishes at once, no reload; tick it → it returns at the same angle. `/am set
global.minimap.shown false` → reopen the settings: the checkbox is unticked too. Result: pass (owner-marked 2026-10-10)

**PANEL-26. The button survives profile switches and resets.** Hide the button, then Profiles →
create and switch to a new profile → it stays hidden. Switch back, then General → **Reset all
settings** → still hidden, the checkbox unticked. Press General's own **Defaults** → still hidden,
while every other General row goes back to its default. `/am get global.minimap.shown` → `false`;
`/reload` → still hidden; `/am reset global.minimap.shown` → it comes back and `/am get` reads `true`.
`/am get global.minimap.hide` → `Setting not found`. Result: pass (owner-marked 2026-10-10)

**PANEL-27. A broker display.** With Titan Panel, Bazooka or ElvUI data texts installed, add *Ka0s
Aura Master* as a plugin → one row labeled exactly that, grouped with the other Ka0s addons rather
than filed under `A`, the same logo, no empty value cell. Its left click opens the settings, and its
right click the same three-entry menu as the minimap button's. Result: pass (owner-marked 2026-10-10)

**PANEL-28. Master controls after the sim checkbox library (R6-RV2, LibKa0s v1.85.0 round 6 second
re-cut).** General → Master controls reads exactly as PANEL-2 says: **Test mode** beside **Minimap
button**, and no **Sim mode** checkbox anywhere on the tab, because Aura Master has no simulation.
Tick and untick **Test mode** → the containers show and drop their placeholders as before, with no Lua
error. Fail: a Sim mode row, a moved or missing row, or a Lua error. Result:

**PANEL-29. Notes sit one row gap above the control under them (RV-AuraMaster; LibKa0s v1.129.0,
`TextRow{gapBelow}` and `Section{gapAbove}`, LibKa0s#127). Client: Retail, then WoW Forever.** Look at
the gap between each of these notes and the control right under it; every one should match the gap
between two settings rows, never text touching the control and never a double gap: General →
Presets (the lead-in over the Preset and Style dropdowns); General → Spell categories for a shipped
category, one you made and Weapon enchants (the lead-in over the category dropdown, and under Weapon
slots the second note over the slot toggles), and the gap above **Spells in this category**, **Make
a new category** and **Weapon slots** unchanged; General → Dispel colors (the last bullet over the
first color row, now a row gap where the bullets keep their hairline); Filters → Categories on #1,
#2 and #3 (the NOTE line over Show all / Hide all, the lists line over the grid, "A sub-option of the
Weapon enchants row above:" over its checkbox, and the Where spell lists don't apply note over its
dropdowns) and Filters → Overrides (each list's blurb over its add box); Layout → Position and growth
on a container with a follower (the count over the Growth rows) and on the follower (the gold note,
one gap); Text → General on a text container with Size to fit on (the fit note over the template
picker, the Justify note over the offsets); and a Filters tab showing an orange warning (the gap
under the last warning, a row gap where it was 10 px). Fail: a note touching its control, a gap
visibly twice the row gap, or a Lua error.
Result: owner reported pass (2026-12-25)

**PANEL-30. The text rows are save boxes (SB-AM, LibKa0s v1.151.1). Client: Retail, then WoW Forever.**
With two containers, open Containers → General: **Name** reads the name with a plain edge, a check mark
and **Saved**. Type another name → orange edge, lit **Save**, and the picker and drag handle still read
the old one. Click elsewhere, click another rail entry and back, close and open the window → still
there, still orange. Pick the other container → its own name, not orange; pick the first again → your
text, orange. **Escape** → the stored name. Type again and press **Enter** → the picker follows, and the
box shows a green edge and **Saved** for two seconds although the page is drawn again, then the plain
edge. Rename it back with the **Save** button. Empty the box and save → it stays empty and orange;
Escape. The same steps on Layout → Position and growth → **Frame name** (Attach to *Named frame*) and on
a Text container's **Custom template**, where a template with a token that does not exist (`$nope$`) is
refused with the reason in chat and stays in the box, orange. On Containers → General, type another name
in **Name** without saving and press the page's **Defaults** → your text is still there, orange, and the
container keeps its name; do the same with **Frame name** on Layout → that text is gone, as Defaults
resets that row (choose *Named frame* again to see the box). Last, type in **Name** without saving, then
switch the profile on the Profiles page and back → the box reads the stored name, not orange, and the
container keeps its name in both profiles; type again and `/reload` → it is gone. Fail: text stored or lost
by clicking away, text shown on another container or carried into another profile, an edge and a word that
disagree, or a Lua error.
Result:

## Profiles

**PROFILE-1. The page draws.** Open another addon's options page first, then Aura Master →
Profiles → the AceDBOptions controls render (current profile, New, Copy From, Delete, Reset Profile),
never a blank page under the header. Result: pass (owner-marked 2026-10-10)

**PROFILE-2. A new profile gets the starters.** Profiles → create a new profile → the four starter
containers appear on it. Switch back → your own set returns, each where you left it. Result: pass (owner-marked 2026-10-10)

**PROFILE-3. Copy.** Profiles → **Copy From** another profile into the active one → its containers
replace yours. Result: pass (owner-marked 2026-10-10)

**PROFILE-4. Reset all settings.** General → **Reset all settings** → the popup reads *"Reset this
profile to the addon's defaults? Everything you have configured or added in it is discarded — your
other profiles are not affected."* → **Yes** → the starter containers and default settings return;
other profiles are untouched. `/am resetall` does the same. Result: pass (owner-marked 2026-10-10)

**PROFILE-5. `/am profile` lists the profiles.** With two or more profiles, `/am profile` → a green
**Profiles** header with no trailing colon, one indented row per profile sorted without regard to
case, the current one followed by `(current)`, then `/am profile <name> switches profile`. Nothing
switches. Result: pass (owner-marked 2026-10-10)

**PROFILE-6. `/am profile <name>` switches.** `/am debug on`, then `/am profile <another profile>`,
typed in its exact case → `Switched to profile '<name>'.`; that profile's containers replace the
current set at once, and the debug console holds one `[Profile] changed -> <name>` line. Open
Profiles and leave it open, then `/am profile Default` → `Switched to profile 'Default'.`, and the
page's current profile reads Default without a reopen. Result: pass (owner-marked 2026-10-10)

**PROFILE-7. Already on it.** `/am profile <the current profile>` → `Already on profile '<name>'.`,
and nothing redraws. Result: pass (owner-marked 2026-10-10)

**PROFILE-8. An unknown name is refused.** `/am profile Nosuch` → `No profile named 'Nosuch'.`, then
the list; no profile is created (Profiles lists the same set, and no starter containers appear). With
a profile named `Raid`, `/am profile raid` → `No profile named 'raid'.`, then `Did you mean 'Raid'?`,
then the list, and nothing switches. Result: pass (owner-marked 2026-10-10)

**PROFILE-9. Quotes and spaces.** Create a profile named `Raid Night` on the Profiles page, switch
back to Default. `/am profile "Raid Night"` → `Switched to profile 'Raid Night'.` `/am profile
Default`, then `/am profile 'Raid Night'` → the same switch. `/am profile Default` again, then `/am
profile Raid Night` → the same switch again. Result: pass (owner-marked 2026-10-10)

**PROFILE-10. While disabled.** On Default, `/am disable`, then `/am profile` → the list, not the
disabled refusal. `/am profile <another profile>`, one whose General → **Enable Aura Master** is
ticked → it switches and the addon comes up with it: that profile's containers draw and **Enable Aura
Master** reads ticked. `/am profile Default` → the addon goes down again: every container hides and
**Enable Aura Master** reads unticked. `/am enable` → Default's containers draw. Result: pass (owner-marked 2026-10-10)

**PROFILE-11. Refused in combat.** Enter combat, `/am profile <another profile>` → `Can't switch
profiles in combat.`, and nothing switches. `/am profile` alone still lists the profiles in combat.
Result: pass (owner-marked 2026-10-10)

**PROFILE-12. A reset in combat tears containers down.** The Profiles page and `/am profile` are
refused in combat (COMBAT-3, PROFILE-11), so a reset is the one profile change combat allows. Out of
combat, make a fifth container (CONT-1) and point container 1 at focus. In combat, `/am resetall` →
the fifth container stops drawing, is torn down when combat ends, and no taint warning appears.
Container 1 draws nothing in combat, never focus auras under the reset container's name, and once
combat ends it draws the new container 1 (player buffs). Result: pass (owner-marked 2026-10-10)

**PROFILE-13. Your categories belong to the profile.** Make a category (FILT-31), then Profiles →
create and switch to a second profile → General → Spell categories does not list it, and the Filters
grid has no row for it. Switch back → it is there, with its spells and its Show or Hide. `/reload` on
each profile → no Lua error, and no `/am list` row for a category the loaded profile does not have.
Result: pass (owner-marked 2026-10-10)

## Master switch

**STATE-1. Enable and visibility.** Untick **Enable Aura Master** → every container disappears;
re-tick → back. Set **General visibility** to *Only in combat* → containers hide out of combat and
show in combat; *Only out of combat* is the reverse; *Never* hides them; *Always* restores. In
combat, `/am set visibility never` (the page itself is locked in combat) → every container hides at
once, with no "will apply when combat ends" line; `/am set visibility always` → they are back at
once. Result: pass (owner-marked 2026-10-10)

**STATE-2. Disable and enable from chat.** Out of combat, `/am disable` → `enabled = false` (gold
key, white value, the shape `/am get enabled` prints) and every container hides; General → **Enable
Aura Master** is unticked. `/am enable` → `enabled = true` and every enabled container shows again.
`/am unlock` and `/am lock` answer the same way, `locked = false` and `locked = true`. Result: pass (owner-marked 2026-10-10)

**STATE-3. The disabled addon is inert.** With it disabled: Blizzard's buff and debuff frames come
back if you had them hidden; changing target, entering and leaving combat and summoning a pet do
nothing at all; `/am` still opens the panel, and `/am list`, `/am get` and `/am set` still read and
repair settings; `/am lock` answers `Ka0s Aura Master is disabled — enable it with /am enable` on one
line. Ticking **General → Master controls → Test mode** answers that same line and the box stays
unticked. Result: pass (owner-marked 2026-10-10)

**STATE-4. Reload while disabled.** `/am disable`, `/reload` → it comes up disabled, still answers
`/am`, and built no container: `/framestack` over the screen shows no `AuraMasterAnchor` frame and
`/dump AuraMasterAnchor1` is nil. `/am enable` → every container draws at once. Result: pass (owner-marked 2026-10-10)

**STATE-5. Disable and enable in combat.** Enter combat with containers shown, `/am disable` → the
same `enabled = false` line, no gray refusal and no "will apply when combat ends" notice; the
containers' engines go quiet at once and the anchors finish hiding when combat ends. `/am enable` in
combat → the containers return at once. No taint warning either side. Result: pass (owner-marked 2026-10-10)

**STATE-6. The settings that start something, while disabled (AM-53). Client: Retail, then WoW
Forever.** `/am disable`, `/am`. General → **Presets**: pick another **Preset**, then another
**Style**, then click **Apply preset…** → each answers `Ka0s Aura Master is disabled — enable it with
/am enable` on one line, the dropdown goes back to what it showed, no confirm opens, and the tab never
says "Previewing". Containers → Layout → Position and growth, Attach to *Named frame*, **Pick a
frame…** → the same one line, the settings stay open and no outline follows the cursor. `/am enable` →
your own containers are back, and both controls work again. Fail: a preview or an outline while
disabled, a second line, or a preset's containers after enabling. Result:

## Combat and restrictions

**COMBAT-1. Changes wait for the end of combat.** Enter combat and change a container's bar width or
a filter with `/am set` → chat prints once `[AM] Aura Master settings changes will apply when combat
ends.`, and nothing changes on screen. Leave combat → the change lands with no reload and no error.
In combat, `/am lock` and a `/am set` rename print no notice. With a target container's border on
class color, target a player of another class and pull at once → no notice prints, and the border
takes the new class color when combat ends. Result: pass (owner-marked 2026-10-10)

**COMBAT-2. Changes wait for a key or encounter to end.** Inside a Mythic+ key or a boss encounter →
a change waits until the key or encounter ends, even if you drop combat between pulls. A change made
out of combat inside the key prints once `[AM] Aura Master settings changes will apply once aura
information is available again (after the encounter, key or match).` A change made in combat there
prints the combat line; nothing more prints the moment combat ends, and the next change still held
after the pull prints the restriction line once. Result: pass (owner-marked 2026-10-10)

**COMBAT-3. The settings lock covers every page.** Open the settings on a Bars page, then pull a
dummy → the whole page, the band, the rail and the tab strip included, goes under a gray "Settings
are locked during combat." cover. In one long pull, show General, Containers (each rail section),
Profiles and the landing page in turn → each is covered. On each, clicking a checkbox, dragging a
slider, typing in a box (Template, a spell id), a tab click, Defaults and Duplicate change nothing;
the values after combat are the ones from before the pull. Result: pass (owner-marked 2026-10-10)

**COMBAT-4. Switching page in combat.** With the settings open, pull, then click other Aura Master
categories and another addon's in the AddOns sidebar → each shows covered, the window stays open,
no `ADDON_ACTION_BLOCKED` and no "C stack overflow". The gray `settings are locked during combat —
changes are refused until it ends` line prints once per combat however many pages you show; a
second pull prints it once more. Change a value with `/am set` during the pull, then leave combat →
the cover lifts on the page you are on, its controls work at once, and it shows the new value with no
reload or reopen. Result: pass (owner-marked 2026-10-10)

**COMBAT-5. A rail entry in combat.** In combat, click a rail entry, then leave combat → nothing
changes during combat and one gray "locked" line prints; after combat the page draws normally.
Result: pass (owner-marked 2026-10-10)

**COMBAT-6. Reset all in combat.** In combat, `/am resetall` → the profile resets, its
acknowledgment prints, and no gray line. Open General → **Reset all settings** before a pull, leave
the popup up, pull, then **Yes** in combat → the same. Clicking the button itself in combat is
refused by the settings lock. The popup half is superseded by COMBAT-8 from LibKa0s v1.130.0.
Result: pass (owner-marked 2026-10-10)

**COMBAT-7. A reload inside a key.** In a Mythic+ key, out of combat between pulls, `/reload` →
every container draws right after the loading screen (the buffs you carry show), not only once the
key ends. `/am debug on`, then `/am diagnostics` → `apply queue: all=false`, and every `[Cont]` line
reads `engine=yes`. Pull the next pack → auras appear and time down in every container as usual.
This needs auras secret out of combat at login, which a key between pulls gives (a PvP match may
too; unverified). Result: pass (owner-marked 2026-10-10)

**COMBAT-8. Settings confirmations refuse in combat (LibKa0s v1.130.0).** For each of these, open
its confirmation out of combat, leave it up, pull a dummy, then click **Yes**: Containers → General →
**Delete container…**; Layout → *Attach to* a container that flows differently (the attach
question); General → Spell categories → **Delete this category…** on one of yours; General →
**Reset all settings**; General → Presets → pick a preset → **Apply preset…**. Each time nothing
changes, and the first refusal of the combat prints the library's one gray "settings are locked
during combat" line. A second refusal in the same combat prints nothing more. No "cannot delete a
container during combat" line comes from the popup. `/am delete` in combat still prints that line,
`/am resetall` in combat still resets, and `/am preset intermediate` → **Yes** in combat still prints
"cannot apply a preset during combat". Result: pass (owner-marked 2026-12-10)

## Debug, diagnostics and perf

**DIAG-1. A perf capture.** `/am perf` → status lines and the step panel. Run a capture as in
`docs/perf-analysis/README.md` → `/am perf report` prints the summary and the JSON line; containers
hide during the suspended arm and come back after **finish** with no reload. Result: pass (owner-marked 2026-10-10)

**DIAG-2. The debug console.** Bare `/am debug` → the console opens (again → it closes), and General's
**Debug console** checkbox follows it. `/am debug on` → lines such as `[Set] … = …` stream as you
change settings; `/am debug off` stops them. `/reload` → logging off, window closed. Result: pass (owner-marked 2026-10-10)

**DIAG-3. One line per bulk act.** With `/am debug on`, each bulk act logs one `[Set]` line and no
per-row lines: #1's Bars **Defaults** after changing Width → `[Set] reset bars: N rows` with N at
least 1, and again → `reset bars: 0 rows`; **Copy settings from** #1 to #2 → `[Set] copy container
1->2 (<section>): N rows`; General → **Reset position** → `[Set] reset positions: N rows`, then
`/am resetposition` straight after → `[Set] reset positions: 0 rows` (the first container's `-0`
offset over a stored `0` is no change); Filters → Categories → **Hide all** → one `[Set] hide all …`
line; General → **Reset all settings** → only `[Set] reset profile 'Default' to defaults`, no row
count; Profiles → **Copy** → only `[Set] copied profile 'A' -> 'B'`. Result: pass (owner-marked 2026-10-10)

**DIAG-4. A memory spot-check.** `/run print(collectgarbage("count"))`, change a bar container's
width 10 times, print it again, and record both numbers and the growth. Result: pass (owner-marked 2026-10-10)

**DIAG-5. `/am diagnostics` out of combat.** With a target, a focus and a pet, `/am diagnostics` → the
console opens, one chat line gives the line count, and the report runs from the begin marker to the
end marker with no `attempt to compare ... secret boolean` line. Its `[Aura]` names and stacks match
Blizzard's own buff and debuff frames; every container has its `[Cont]`, `[Filt]` and `[Plan]` lines,
each `[Plan]` reading `shown=` with a number, `?`, or a `<n>+<k>?` count (a `[Shown]` line with
`shown=?` for each button that could not be read). Press **Copy** → no color codes; paste it into a
file and nothing is cut off. Whitelist a spell whose buff is up → `[Shown]` lists a button and
`predicted:` reads shown (rank 1); record whether the button line carries the aura's inst/id or only
its name or icon. `/am test` → run it again: the same, no error; `/am test off` → a third run matches
the first. Result: pass (owner-marked 2026-10-10)

**DIAG-6. Diagnostics in combat and while disabled.** In combat on a dummy, `/am diagnostics` → the
units read unreadable, `[Cont]`, `[Filt]` and `[Plan]` still print, `frames=` is a number or `?`,
`shown=?`, and no `[Shown]` button lines. With #1 selected (`/am select 1`), in combat `/am set
container.filter.castBy mine` (the page itself is locked in combat) and run it again → #1 reads
PENDING (combat); after combat → plan in sync. `/am disable`, then `/am diagnostics` and `/am debug
diagnostics` → each runs, the state line reads enabled=false, and after the state flags the header
adds "addon disabled: containers are hidden and not updated; the plan lines are from the last apply".
`/reload` still disabled, `/am diagnostics` → "addon disabled: containers are not built; predictions
only", each `[Plan]` reads `not built (addon disabled)`, and `Shown` holds only `predicted:` lines.
`/am enable`, run it → no such line, and the verdicts read as before. Result: pass (owner-marked 2026-10-10)

**DIAG-7. Report caps.** With about eight containers and a long whitelist → the report stays under
the cap or ends with a `truncated` line, and the console never holds more than 3000 lines. Result: pass (owner-marked 2026-10-10)

**DIAG-8. The two forms, and no `diag`.** `/am debug on`, reproduce anything, then `/am diagnostics`
→ the report appends after the trace lines, so one **Copy** carries both. `/am debug diagnostics` →
the same report again. `/am debug diag` → no report: the console just toggles, as for any unknown
word after `debug`. Result: pass (owner-marked 2026-10-10)

**DIAG-9. Only the rows in use.** In a report: a container on the screen lists no `attach.container`
or attach offsets on its `#id non-default:` line (any it still stores sit on its `#id inert:` line);
a container attached to another puts a stored screen position, if any, on its `inert:` line. A bars
or icons container never lists `text.autoSize` on `non-default:`. A container with nothing inert
prints no `inert:` line. Result: pass (owner-marked 2026-10-10)

**DIAG-10. Both anchor points.** On the chain, `/am diagnostics` → the header reads the current
schema version; B's `[Cont]` line reads `attach=container#<A's id> point=TOP(auto)
relPoint=BOTTOM(auto) join=after-center` with both rows Automatic. Pick This container Top left → the
line reads `point=TOPLEFT(picked) relPoint=BOTTOM(auto)` with `join=free`; pick Center to Top right →
`point=CENTER(picked) relPoint=TOPRIGHT(picked) join=free`. A container on the screen or a named frame
prints no `point=` or `join=`. Put both rows back to Automatic. Result: pass (owner-marked 2026-10-10)

**DIAG-11. The event trace through a key.** In a Mythic+ key, `/am debug on`, then play on: a pull,
the kill, a boss and the key's end → the console carries `[Event] PLAYER_REGEN_DISABLED` /
`_ENABLED` lines at each pull and kill, and `[Event] ADDON_RESTRICTION_STATE_CHANGED secret=…
lockdown=… queued=… type=<n> active=<0|1|2>` lines; every `[Event]` line has `secret=… lockdown=…
queued=…` right after the event name. No `[Event]` line on a target, focus or pet change. Copy the
whole console into the bug thread: the `type=` values seen at the key's start, a boss and the key's
end are the record this check takes. Result: pass (owner-marked 2026-10-10)

**DIAG-12. The event trace at a boss.** Without a key, a boss encounter anywhere (a follower dungeon
or LFR boss) with `/am debug on` → `[Event] ADDON_RESTRICTION_STATE_CHANGED … type=1 active=1` at the
pull and `… type=1 active=0` at the kill. This does not stand in for COMBAT-7: a `/reload`
mid-encounter lands in combat, where the login build waits for combat to end by design. Result: pass (owner-marked 2026-10-10)

**DIAG-13. Resizing the debug console.** Bare `/am debug` → the console opens at 700 × 344 with a
size grip in its bottom-right corner. Drag the grip out → the window grows on both axes, the lines
reflow to the new width, the scrollbar and the line counter follow, and no line is lost. Drag it in
as far as it goes → it stops while every title-bar control and the title still fit, with the status
bar and a few lines showing. Close it and open it again → the size you left it at. `/reload` → it
opens at 700 × 344 again. With another Ka0s addon loaded, open its console too → it opens at its own
default, and resizing one leaves the other as it was. Result: pass (owner-marked 2026-10-10)

**DIAG-14. Resizing the copy window.** In the console press **Copy** → the copy window opens at
560 × 360 with a grip in its bottom-right corner. Drag the grip → it resizes on both axes and the
text area widens and narrows with it; the scroll bar's down arrow stays clickable above the grip.
Drag it in as far as it goes → it stops at 240 × 140. Close it and press **Copy** again → the size you
left. `/reload` → 560 × 360 again. Another Ka0s addon's copy window keeps its own size. Result: pass (owner-marked 2026-10-10)

**DIAG-15. Resizing the perf panel.** `/am perf` → the step panel opens at its usual size with a grip
in its bottom-right corner. Drag the grip → only the width changes, and every step row stretches to
it; dragging up or down does nothing. Drag it narrower → it stops at the width it opened at. Close
it and run `/am perf` again → the width you left. `/reload` → the usual width again. Another Ka0s
addon's perf panel is unaffected. Result: pass (owner-marked 2026-10-10)

**DIAG-16. The Diagnostics link.** Bare `/am debug` → in the title bar, top left, the word
**Diagnostics** sits just right of the Debug On/Off label with a small gap, drawn orange in the same
plain text as that label: no button art, border or background. Hover it → it brightens; move off →
orange again. With logging off, click it → logging turns on first: the label reads Debug On, chat
prints the `debug logging ON` line, and the console gains `[Debug] logging enabled` and the `[Init]`
summary; then the diagnostics report is written after them (begin to end marker, as DIAG-5, its
header reading `debug logging: on`) with the one chat line giving its line count, and `[Set]` lines
follow as you change a setting. Click it again → the report appends once more, with no second
`logging enabled` line, and logging stays on. Toggle the label between On and Off
→ the gap after it holds for either word. Drag the console in as far as it goes (DIAG-13) → the link
still fits beside the label and the title. Result: pass (owner-marked 2026-10-10)

**DIAG-17. Diagnostics turns logging on for the session.** `/reload` → logging is off (DIAG-2).
`/am diagnostics` → chat prints the `debug logging ON` line, then the report's line-count line; the
console holds `[Debug] logging enabled` and the `[Init]` summary ahead of the begin marker, the header
reads `debug logging: on`, and the console's title-bar label reads Debug On. Change a setting → a `[Set]` line streams. `/reload` → logging is off again. `/am debug
diagnostics` → the same: logging on for the session. `/reload` once more, then `/am debug on` and
`/am diagnostics` → the report appends with no second `logging enabled` line. `/am debug off` →
logging stops, and nothing turns it back on until the next report or `/am debug on`. Result: pass (owner-marked 2026-10-10)

**DIAG-18. A slash refusal shows in the console.** `/am debug on`, then bare `/am debug` to open the
console. `/am frobnicate` → chat prints the unknown-command line as before, and the console gains one
line, `[Cmd] refused frobnicate: unknown verb`. `/am disable`, then `/am lock` → chat prints the
disabled line (`Ka0s Aura Master is disabled — enable it with /am enable`), and the console gains one
`[Cmd] refused lock: disabled` line and nothing else for it. `/am set` → one
`[Cmd] refused set: usage`. `/am enable` afterwards. Result: pass (owner-marked 2026-10-10)

**DIAG-19. A stand-down edge shows in the console, once.** `/am debug on`, console open. `/am disable`
→ the console gains exactly one `[Lifecycle] stood down: added disabled (holds: disabled)` line, and
no `[State] stood down` line beside it. `/am enable` → exactly one
`[Lifecycle] stood up: released disabled (holds: none)`. Run `/am disable` again while it is already
disabled → no new `[Lifecycle]` line. In combat (a target dummy), `/am disable` → the `[Lifecycle]`
line, then `[State] stand-down: hiding held until combat ends (holds: disabled)`; leave combat →
`[State] stand-down finished after combat: …`. `/am enable`. Result: pass (owner-marked 2026-10-10)

**DIAG-20. The launcher's line lands at the first enable, and a Clear re-arms the gates.** `/reload`
→ logging is off. `/am debug on` → just after the `[Init]` summary the console holds one
`[Launcher] registered` line, written at login while logging was off and held until now (this addon
bundles LibDataBroker-1.1 and LibDBIcon-1.0, so neither `absent` line is expected).
`/am debug off`, `/am debug on` → no second `[Launcher]` line. Attach a container to a
frame that does not exist (Layout → Anchor, a made-up name) → one `[Anchor] … not found, on the screen for now` line;
change a setting on it → no second one. Press the console's **Clear**, then change the setting again
→ the fallback line is written once more. Result: pass (owner-marked 2026-10-10)

**DIAG-21. The console's icons survive the prune.** `/am debug on`, then open the console → its
title-bar close X, **COPY** and **CLEAR** buttons each draw an icon, not a blank square (the
declared `close`, `copy` and `clear`). Result: pass (owner-marked 2026-10-23)

**DIAG-22. The perf panel's close mark.** `/am perf start`, then open the perf panel → its close X
draws an icon, not a blank square. Result: pass (owner-marked 2026-10-23)

**DIAG-23. The console folds to its title bar (LibKa0s v1.133.0, LK-139). Client: Retail, then WoW
Forever.** `/am debug on`, open the console and drag its bottom-right grip to make it taller → its title
bar reads, right to left, close, settings, a minimize mark, **CLEAR** and **COPY**, and the minimize
mark draws an icon, not a blank square (the declared minimize art). Click it → the window shrinks to its
title bar where it stands (the bar does not move), the log, scrollbar, footer and grip hide, and the mark
draws the `expand` icon with the tip "Expand window". Close and reopen with `/am debug` → still folded.
Click the mark again → the log comes back at the height the grip set. `/reload` → the console opens
expanded. Result: pass (owner-marked 2026-12-16)

**DIAG-24. A container that cannot attach says what it waits for (DC-1, DC-8). Client: Retail, then WoW
Forever.** `/am debug on`, then Layout → Anchor of #2: attach it to a frame, with the made-up name
`SomeFrame` → one line, `[Anchor] container 2: SomeFrame not found, on the screen for now`. Change its
scale twice → no second `[Anchor]` line. Now give it the name of a frame that exists, for
example `PlayerFrame` → `[Anchor] container 2: placed on PlayerFrame after all`, or a line saying the
client refused it, with the error. Put it back on the screen. Result:

**DIAG-25. What shows, and why not (DC-3, DC-9). Client: Retail, then WoW Forever.** `/am debug on`,
frames locked, test mode off. Switch #1 off → `[Visible] … shown; hidden: #1 '<name>' (switched off)`; on
again → one line with every container back. General → visibility Only in combat → `0 of N shown, every one
hidden (General visibility: only in combat)`, and entering and leaving a fight each write one `[Visible]`
line. Back to Always. Untick the kind of place you are in on #1's Situations tab → `(this kind of place: …)`.
Set #3 to hostile targets only and target a friendly unit → `(unit type: hostile only)`; a second friendly
target writes no `[Visible]` line. `/am diagnostics` → #1's `[Cont]` line reads `shows=no (…)` with the same
reason, and `[Filt] #1 situations: …` names the place; a container at the defaults has no `situations:`
line. Put the settings back. Result:

**DIAG-26. A preset is one line, and combat says what waits (DC-6, DC-10, DC-13, DC-15). Client: Retail,
then WoW Forever.** `/am debug on`, `/am preset advanced` on a spare profile, and confirm → one
`[Presets] applied advanced (bars, replace): N deleted, 20 created (#…-#…)` line and one
`[Apply] applied 20 container(s) in N steps` line, with no `[Containers] created` line. Open the picker,
preview another preset and start a fight → `[Presets] restore held until combat ends`; after it,
`[Presets] preview ended (restored): 20 containers`. In combat `/am preset simple` →
`[Presets] apply simple (bars, replace) refused: in combat`. Result:

**DIAG-27. A setting and a refused word name what they mean (DC-7, DC-11). Client: Retail.** `/am debug on`.
Change #1's scale and then #2's → `[Set] container.layout.scale #1 = …` and `… #2 = …`. Pick a bar color →
`[Set] container.bars.<color> #… = {a=…, b=…, g=…, r=…}`, never `<secret>`. Add a spell to a list →
`= N entries`. `/am new banana` → `[Cmd] refused new banana: unknown word`; `/am delete nobody` →
`[Cmd] refused delete nobody: no such container`. `/am pick`, then right-click → `[Anchor] frame pick
canceled`. Result:

**DIAG-28. The settings upgrade is in the login's log (DC-4, DC-12, DC-14). Client: Retail, then WoW
Forever.** Log in with the settings of the last release, then `/am debug on` → right after `[Init]` one
`[Migrate] vX -> vY: N step(s), …` line, followed only by the steps that changed something, and no line
that says lines were dropped. `/reload`, `/am debug on` → no such `[Migrate]` line. With a new account (or
the add-on's SavedVariables moved away) → `[Migrate] v0 -> vY: N step(s), nothing to change` and the seeded
starter set, and nothing else. Result:

## Containers

**CONT-1. New container from the panel.** Containers → **New container** → a player-buff bar
container named *Container N* appears, offset from the last new one, and is selected. Result: pass (owner-marked 2026-10-10)

**CONT-2. Duplicate and delete.** **Duplicate** → a *… (copy)* container with every setting, nudged
20 px. **Delete** → a confirmation popup; **Yes** removes it, and any container attached to it falls
back to the screen. Result: pass (owner-marked 2026-10-10)

**CONT-3. Create and delete are refused in combat.** The page itself is locked in combat (COMBAT-3),
so these run from chat and from a popup opened before the pull. In combat, `/am new` → the gray
"cannot create a container during combat — it would not be drawn or placed until combat ends" line.
Out of combat click **Delete** and leave the popup up, pull a dummy, then click the popup's **Yes** →
the gray "cannot delete a container during combat — its display cannot be torn down until combat ends"
line; `/am delete` in combat → the same line. Nothing is created or removed. The popup half is
superseded by COMBAT-8 from LibKa0s v1.130.0. Result: pass (owner-marked 2026-10-10)

**CONT-4. Copy settings from.** Containers → General → **Copy settings from** → pick a source and
*Bar style* → the selected container takes only the source's bar look; its name and position are
unchanged. Pick What = *Label* → the label settings copy and the name does not. Result: pass (owner-marked 2026-10-10)

**CONT-5. Rename.** Rename a container on Containers → General (Enter to apply) → the handle label,
every picker and `/am containers` show the new name; a blank name is refused. With the container's
name label on (Layout → Label → **Show name label**) and the container selected (`/am select`), in
combat `/am set container.name <a new name>` (the page itself is locked in combat) → the label
changes at once. Result: pass (owner-marked 2026-10-10)

**CONT-6. Style switch with auras up.** Locked, with live auras in a container, switch its **Style**
Bars → Icons → Bars → Text → Icons → Text → each time the elements redraw in the new style only: no
cooldown swipe or icon border left over a bar, no bar, bar text or background behind an icon, no
leftover line on a Text container, and bars come back with their fill, name and time text. Watch a
few ticks of each countdown: a stray swipe can appear late, when the engine next updates the
duration. Result: pass (owner-marked 2026-10-10)

**CONT-7. Unlock keeps live auras.** `/am unlock` → every container shows its handle, and live auras
keep drawing. A container with nothing to show draws a faint outline one element in size, only while
it is predicted empty (CONT-24). Result: pass (owner-marked 2026-10-10)

**CONT-8. The handle.** Unlocked → each handle is a dark strip with a thin gold edge and a gold name
label, sitting outside its container: above it when the auras grow down, below when they grow up,
lined up with the edge the first aura starts from. The first bar or icon is fully visible, not under
the handle. The "?" mark sits at the strip's far end. An empty container's outline is a faint 1px
white box at the corner the flow starts from. Change a container's Width and growth, and move a
container it is attached to → no Lua error (none naming `Backdrop.lua`), and the outline and handle
look the same. Run this after a `/reload` and again after Profiles → Reset Profile. Result: pass (owner-marked 2026-10-10)

**CONT-9. The handle's tooltip.** *(Superseded by DRAG-20 and CONT-31 (AF-RV-AM, AF-STRIP-AM): the mark order and tooltip placement below are the pre-v1.107.0 behavior; run DRAG-20 and CONT-31 for today's.)* Hover a screen container's strip or its "?" → beside the strip
(its top level with the strip's top, a few px to the strip's right, or to its left when the strip is
near the screen's right edge, as DRAG-11), the name and "Drag to move. Drop it on another container to
attach it there; hold Shift to place it without attaching. Right-click for settings.", in the usual gold. B (attached to A) and a container
attached to a named frame show their strip name in a desaturated warm gray; hover B's strip or "?" →
the first line reads "Attached to '<A's name>'. Drag it away and let go once the marks turn red to
detach it; let go sooner and it snaps back. Drop it on another container to attach it there; hold
Shift to drop it without attaching. Right-click for settings.", and the
named-frame one's reads "Anchored to '<frame name>', so it cannot be dragged. Right-click for
settings.". With `/am test on`, the named-frame one's tooltip carries the gold line "Attached — set
its offsets in the Layout section." Set B's Attach to back to Screen → the name turns gold at once and
its tooltip says Drag to move; back to Another container → gray again. `/am test` → the orange TEST
tag still follows the gray name. Result: pass (owner-marked 2026-10-10)

**CONT-10. The screen edge.** `/am unlock`, drag a container that grows down flush against the top of
the screen, `/am lock`, then `/am unlock` → the container shifts down by the strip and its gap, so the
handle stays on screen; `/am lock` → it returns to the edge. Its stored position is the same before
and after. Result: pass (owner-marked 2026-10-10)

**CONT-11. Drag.** Unlocked, drag a screen-attached container by its strip → it moves, and after
`/reload` it stays. A drag that starts on the "?" moves it too. An empty container drags by its
handle. Unlock, enter combat, try to drag → it does not move. Result: pass (owner-marked 2026-10-10)

**CONT-12. Right-click opens the Containers page.** Close the panel; right-click a container's
strip, then its "?" → each time the panel opens on Containers with that container in the band's
picker, on the section you last left, not General. In combat, the right-click prints the gray
"cannot open settings during combat — Blizzard's category-switch is protected" line, nothing opens,
and the picker is unchanged afterwards. Result: pass (owner-marked 2026-10-10)

**CONT-13. The close mark.** *(Superseded by CONT-30 (AF-RV-AM, AF-STRIP-AM): the mark order and tooltip placement below are the pre-v1.107.0 behavior; run CONT-30 for today's.)* `/am unlock` → every strip shows a gray X immediately left of the "?",
the same size, turning white on hover; the name stays centered and does not run under the X, even for
a long name with the orange TEST tag. Hover the X → the tooltip names the container and says a click
disables it, its settings are kept, and Enabled on the Containers page brings it back. No "Anchoring
disallowed" error, on an attached container too. Result: pass (owner-marked 2026-10-10)

**CONT-14. Closing a container.** Left-click the X → that container's auras, placeholders, outline
and strip disappear, nothing else changes, and one chat line names it and says how to bring it back.
Containers → General with it selected → **Enabled** is unticked; tick it → the container and its strip
return at the same stored position. With that page already open on it, click its X → the checkbox
unticks live. Close a container others are attached to → the followers re-place exactly as when
Enabled is unticked in the panel. Result: pass (owner-marked 2026-10-10)

**CONT-15. What the close mark does not do.** `/am unlock`, left-drag starting on the X → nothing
moves, and releasing off the X does not disable it. In combat, unlocked, click an X → the container
hides with no Lua error, no taint and no `ADDON_ACTION_BLOCKED`. Result: pass (owner-marked 2026-10-10)

**CONT-16. The strip is never wider than its container.** Five one-bar-wide Bars containers with long
names, `/am unlock` and `/am test` → every strip's left and right edges line up with its bars; a name
too long ends in "..." with the orange TEST tag still whole after it, and the X and "?" fully visible.
Hover a shortened strip → the tooltip's title is the whole name. `/am test off` → the name without the
tag, shortened only if it still does not fit. Rename one to a short name → it is drawn whole at once.
A one-icon Icons container with a long name → its strip keeps the width of its name and marks,
running past the icon. No clipped label on a handle's first show. `/am lock` → no strips. Result: pass (owner-marked 2026-10-10)

**CONT-17. TEST on the handle.** `/am test`, then `/am unlock` → every handle reads its name, then an
orange **TEST**; end test mode → the tag goes on the next frame and the strip narrows. Result: pass (owner-marked 2026-10-10)

**CONT-18. Test mode.** `/am test` → every container fills with placeholder auras and its real auras
are hidden, without unlocking; an empty container's outline gives way to them. General → Master
controls → **Test mode** does the same. `/am test off` → the placeholders go and real auras return.
Start test mode and pull a mob → test mode ends and the checkbox unticks. `/am test` in combat → one
gray line, and nothing starts. Result: pass (owner-marked 2026-10-10)

**CONT-19. Each container previews its own kind.** `/am test` on the starter set → *Player debuffs*
and *Target debuffs (mine)* show Shadow Word: Pain, Hex, Frost Fever, Deadly Poison (3 stacks),
Rupture (running out, 4 s) and Mortal Wounds (no timer), each with its real icon and no question-mark
icon. *Player buffs* shows Power Word: Fortitude, Bloodlust, Shield Wall, Ignore Pain and Well Fed.
Result: pass (owner-marked 2026-10-10)

**CONT-20. Switching kind while previewing.** In test mode, switch a container's **Aura type**
between Buffs and Debuffs → the placeholders swap without a `/reload`, and a container attached to it
still sits just past the last placeholder (six for debuffs, five for buffs). **Max auras** 3 on a
debuff container → only Shadow Word: Pain, Hex and Frost Fever. Result: pass (owner-marked 2026-10-10)

**CONT-21. Weapon enchant placeholders.** A container showing only Weapon enchants (`/am new
enchants`), before applying a real enchant, `/am test` → it previews weapon enchants (Windfury Weapon,
Flametongue Weapon running out, Instant Poison with no timer), not buffs: one placeholder per slot
ticked under General → Spell categories → *Weapon enchants* (Main hand, Off hand and Ranged, all
ticked by default, so three). Untick **Ranged**, then `/am test off` and `/am test` → two
placeholders; tick it again. A Player buffs container with Weapon enchants also on still previews
buffs. A Text container of enchants under Size to fit sizes to those names. Result: pass (owner-marked 2026-10-10)

**CONT-22. Unit swaps.** With a target container, change target several times; with a focus
container, set and clear focus → each shows the new unit's auras at once, never the previous unit's.
Summon and dismiss a pet with a pet container → it follows. Result: pass (owner-marked 2026-10-10)

**CONT-23. The filter strings the empty prediction reads.** With a few buffs up, for each category
token a container uses, `/dump C_UnitAuras.GetAuraSlots("player","HELPFUL|BIG_DEFENSIVE",1)` (and the
same with the other tokens, `HELPFUL|PLAYER`, `HARMFUL|PLAYER` on a target) → a slot comes back
exactly when the engine shows a matching aura. A token the client rejects raises; the prediction then
answers not knowable, and that container never shows its placeholder outline. Result: pass (owner-marked 2026-10-10)

**CONT-24. The empty outline fills and empties.** #3 with a follower, unlocked, no target → its
outline shows, the follower below it. Target something and apply a DoT → within a moment the outline
hides and the follower sits past the last aura. Let it expire or clear the target → the outline comes
back and the follower returns under it. Result: pass (owner-marked 2026-10-10)

**CONT-25. An empty enchant container.** A Weapon enchants container with a follower, unlocked, no
oil → its outline shows. Apply an oil → it hides and the follower sits past the enchant. Let the oil
run out → the outline comes back within a second of it lapsing. Result: pass (owner-marked 2026-10-10)

**CONT-26. The handle's marks survive the prune.** `/am unlock` → every container's handle draws its
**?** help mark and its **X** close mark, neither blank. Hover the X → its tooltip is unchanged.
Result: pass (owner-marked 2026-10-23)

**CONT-27. A locked test mode draws no TEST over the placeholders (rewritten 2026-10-30, AM-02;
D-14).** Locked, `/am test` → every container fills with placeholders and none carries a **TEST**
word over them: check a bar container (its first bar's name reads whole, image-35's "TESTower Word"
gone), an icon container growing left and a Text container. `/am unlock` → each strip reads its name,
then the orange **TEST** tag (CONT-17); `/am lock` → the tag goes with the strip and no TEST appears on
the placeholders. `/am test off` → the placeholders go. Fail: a TEST word on a locked container, a
strip without its tag, or a Lua error. Result: Owner reported pass, 2026-10-31

**CONT-28. The test-mode strip on each chain (AD-88-AM, LibKa0s#88). Client: Retail, then WoW
Forever.** Locked, `/am test` → on the start side of each chain's root (above it growing down,
below it growing up: a screen container, a chain's first), just outside its placeholders and as wide as them, an amber strip with an info mark
and "Test mode - /am test ends it." (shortened with "..." on a one-icon container); it covers no
placeholder and no name label (turn a container's label on: the strip sits above the label). A
container attached under another (growing down) shows no strip of its own, and the chain's top
carries it; on a chain growing up, the strip is under the bottom container (the chain's root) and none
sits between two containers (AuraMaster#29, CONT-39). `/am unlock` → the strip sits above the drag strip, never over it, and the drag strip
still reads its name and the orange TEST tag; drag a container toward the screen's top edge and drop
it near the top → its strip moves under its placeholders. Hover the strip → no tooltip, and a click
on it reaches the world. Set a container's opacity to 30% → its strip stays fully drawn. `/am test
off` → every strip goes with the placeholders; start combat in test mode → the strips go with it.
Fail: a strip over a bar or icon, over a label or a drag strip, between two attached containers, a
strip left after test mode ends, or a Lua error. Result:

**CONT-29. The drag strip's settings mark (AD-86-AM, LibKa0s#86). Client: Retail, then WoW Forever.** *(Superseded by CONT-30 (AF-RV-AM, AF-STRIP-AM): the mark order and tooltip placement below are the pre-v1.107.0 behavior; run CONT-30 for today's.)*
`/am unlock` → every strip shows, right to left, the "?", the X and a gray gear immediately left of the
X, all three the same size; the name stays centered and does not run under the gear, even for a long
name with the orange TEST tag (shortened with "..." where it does not fit, CONT-16), and a one-icon
container's strip keeps the width of its name and its marks. Hover the gear → it brightens, and the
tooltip names the container and says a click opens its settings on the Containers page; rename the
container and hover again → the new name. Close the panel and left-click a strip's gear → the panel
opens on Containers with that container in the band's picker; right-click the gear → the same. A
left-drag starting on the gear moves the container as the strip does. In combat, the gear prints the
gray "cannot open settings during combat" line and nothing opens, with no Lua error and no taint.
Switch the skin to **Glass** → the gear takes the skin's mark colors as the X and "?" do. Fail: a
blank gear, a label under a mark, a gear that disables the container, or a Lua error. Result:

**CONT-30. The strip's marks read ? · settings · close, in the header's tints (AF-RV-AM, LibKa0s
v1.107.0). Client: Retail, then WoW Forever.** `/am unlock` → every drag strip shows, left to right,
the "?", the gear and the X, with the X in the strip's right corner where the "?" used to sit (CONT-13
and CONT-29 describe the old order, X and gear left of the "?"). The three sit closer together than
before, with no dead gap between them, and all three are the same size. At rest all three are the
same gray as the preset picker's title marks (`/am preset`). Hover the "?" or the gear → it turns the
picker's gold-orange hover color, as the picker's gear does; hover the X → it turns red, as the
picker's X does. The "?" lights on hover on every strip. The name stays centered and does not run
under the "?", even for a long name with the orange TEST tag, and a one-icon container's strip is a
little narrower than before. Switch the skin to **Glass**, then back to **Ka0s Default** → the marks
follow the header marks' colors in each. Clicks are unchanged: the gear opens that container on the
Containers page, the X disables it (CONT-14), right-click on any mark opens the settings. Fail: a
mark order other than ? · gear · X, a mark that brightens to white, a label under a mark, or a Lua
error. Result:

**CONT-31. Every strip's three marks, each with its own words (AF-STRIP-AM; the owner's ruling of
2026-11-19: all three marks on every strip). Client: Retail, then WoW Forever.** `/am unlock` with
several containers, one of them attached to another and one attached to a named frame → every strip
carries the "?", the gear and the X, none missing. Hover each mark of one strip → each tooltip opens
centered above the strip (DRAG-20): the "?" shows the strip's own lines (the name and the drag hint),
the gear names the container and says a click opens its settings on the Containers page, and the X
names the container and says a click disables it, its settings are kept, and Enable this container on
the Containers page brings it back. Neither the gear nor the X shows the drag hint. Click the gear →
the panel opens on Containers with that container selected. Close the panel, click the X → that
container and its strip go and one chat line says how to bring it back; on the Containers page tick
**Enable this container** for it → it returns at the same position with every setting as before
(its style, filters and layout unchanged). Fail: a strip with fewer than three marks, a mark showing
another mark's or the drag hint's words, a close that changes or loses a setting, or a Lua error.
Result: owner reported pass (2026-12-25)

**CONT-32. A right-click anywhere on a strip opens what its gear opens (SRC-AM-01; LibKa0s
v1.111.0, WidgetsDragHandle minor 17; standalone-windows *A right-click opens what the gear opens*).
Client: Retail, then WoW Forever.** The strip no longer passes its own right-click handler: the
library runs the gear's action instead, so this re-checks CONT-12 through the new path. Close the
panel, `/am unlock` with several containers, one of them attached to another. Click one strip's gear
→ the panel opens on Containers with that container selected; close it. Right-click the same strip on
its name band, then its "?", then its gear, then its X → each opens the same page on the same
container, and the X's right-click disables nothing (only its left click does, CONT-31). Right-click
another container's strip with the panel still open → the band's picker switches to that container.
In combat, a right-click does what the gear's click does there: the gray combat line, nothing opens.
Fail: a right-click that opens nothing, another page or another container, or a disabled container.
Result: owner reported pass (2026-12-25)

**CONT-33. The strip placed by the library on every move (SM-PS-AM-1; PS-AM, LibKa0s#120,
WidgetsDragHandle minor 18's place spec). Client: Retail, then WoW Forever.** `/am unlock` with a wide
Bars container with a long name, a one-icon container and a chain of two containers joined one after
the other. The bar's strip covers its bar exactly, end to end, one thin gap above it (below it after
setting Layout > Growth vertical to Up), its name shortened with "..." as before. Turn the name label
on for it → the order reads strip, label, bar. The one-icon container's strip is wider than the icon
and now **centered** on it, running out the same amount each side (it ran on along the growth from
the icon's corner before). This centering is the lead's call, not named in the ruling: record whether
you accept it (a behind follower's strip now also reaches half its overhang toward its parent). The chain reads strip, block, strip, block with no strip over a block.
Drag the bar container and let go → its strip is in place at once; General > Reset position → every
strip follows its container; switch profile and back → every strip in place. Fail: a strip left
behind after a move, a strip over its own block or a neighbor's, a capped strip wider or narrower than
its bar, or a Lua error.
Result: owner reported pass (2026-12-25)

**CONT-34. The test strip docked on the drag strip (SM-PS-AM-2; PS-AM, Widgets minor 31's
`dock = "anchor"`). Client: Retail, then WoW Forever.** Locked, `/am test` → each chain's top
container shows the amber test strip right outside its placeholder block (past the name label where
it shows), as wide as the block, and clicks on it fall through to the world. `/am unlock` → the drag
strip appears next to the block and the test strip moves out beyond it, the same width as the drag
strip; right-click the test strip → the panel opens on Containers with that container selected, as
the drag strip's right-click does. `/am lock` → the drag strip goes and the test strip moves back into
its slot. Fail: the test strip over the block, the label or the drag strip, a width different from the
drag strip's, a right-click that opens nothing while unlocked, a test strip that takes clicks while
locked, or a Lua error.
Result: owner reported pass (2026-12-25)

**CONT-35. The strip flips off the screen's top (SM-PS-AM-3; PS-AM, the anchor's flip). Client:
Retail, then WoW Forever.** `/am unlock` and `/am test`, then drag a container whose auras grow down
to the very top of the screen and let go. Fail if the drag strip or the test strip is drawn off the
screen: either both sit above the block, the container held down by the strip, or both flip together
under the block. Drag it back down → both return above it. Repeat with a container whose auras grow
up at the bottom of the screen. Then an after follower under a flipped root: its strip and block do not
overlap the root's flipped strips by more than the strip's own row (note it if they do; the chain's
spacing is reserved on the before side). Fail: a strip off the screen, the two strips on different
sides, or a Lua error.
Result: owner reported pass (2026-12-25)

**CONT-36. Secret geometry under the library's placement (SM-PS-AM-4; PS-AM retires AD-88-AM's
secret-edge guard). Client: Retail, then WoW Forever.** Attach one container to PlayerFrame (Layout >
attach to a named frame) and one to another container that holds live auras, `/reload`, then `/am
unlock` and `/am test`. Both show their drag strip, each as wide as its bar (or its icon row), not
shrunk to its name, and the chain's top shows its test strip (it was hidden on such a container
before) as wide as its placeholder block, unflipped at worst. `/am lock` → the test strip keeps that
width in the drag strip's slot. Enter and leave combat with both shown. Fail: a Lua error (an
arithmetic on a secret value), a missing drag strip, a drag strip narrower than its block, a test strip
missing or drawn as a sliver, or a strip left at a stale spot after combat ends.
Result: owner reported pass (2026-12-25)

**CONT-37. Secret geometry: the width stated to the library, and an overhanging strip (RV-AuraMaster;
LibKa0s v1.129.0, `place.width`, LibKa0s#131). Client: Retail, then WoW Forever.** Attach a bar
container to another container that holds live auras, set its bar **Width** to 30 and give it a name
longer than that, `/reload`, then `/am unlock` and `/am test`. The drag strip is wider than the bar
(its name does not fit 30) and the test strip docked beyond it is exactly as wide as the drag strip,
not the bar's 30. Set the width back to 300: both strips span the bar. Then CONT-36 again, which
the change must leave as it was. Fail: a Lua error, a test strip narrower than the drag strip beside
it, or either strip drawn as a sliver.
Result: owner reported pass (2026-12-25)

**CONT-38. A full container in test mode (TS-4 of `docs/test-sim/2026-12-09/`). Client: Retail, then
WoW Forever.** On the starter set, `/am test full` → chat says every container shows as many
placeholder auras as it can hold, and each container draws 16 placeholders (an enchants-only
container still draws its three slots), with its test strip and every container attached to it moved
to the end of the longer block. Set a bars container's **Max auras** to 4 → it draws 4. Set it back
to 0 and its **Per line** to 8 → its 16 wrap into two lines. Past the usual five, the placeholders
alternate 12 stacks and two hours left (TS-5): an icons container shows a whole "12" in an icon's
corner, and a bars container's time reads the hour form of each time format
you pick. `/am test` → the usual five come back
and test mode stays on. `/am test full`, then `/am test off` → test mode ends; `/am test` then starts
the usual five, not the full set. Fail: fewer than 16 on an uncapped container, a block that does not
wrap, a follower left over the block, or a Lua error. Result: pass (owner-marked 2026-12-10)

**CONT-39. No test strip on a seam of a stack growing up (AuraMaster#29). Client: Retail, then WoW
Forever.** `/am preset`, pick **Advanced** (Bars), then `/am test` with the picker closed (or keep the
preview up) → in the player's and target's side stacks, which grow up, every container's placeholders
read whole: the amber "Test mode - /am test ends it." strip sits once per stack, just under its
bottom container (Player buffs, short; Target special (mine)), and never in the seam between two
containers, under the next one's first bar. The focus stack and the far stack likewise carry their strip
under their bottom container. The stacks growing down (Player buffs (all) with Weapon enchants under
it, the corner pair) still carry it above their top container, as do side-by-side containers above
each. Repeat with **Simple** and **Healer** (Bars and Icons), and `/am unlock` → the strip moves out
beyond the drag strip on the same side. Fail: a strip partly hidden behind a neighboring container's
bar or icon, a strip between two containers, a stack with no strip, or a Lua error.
Result: owner reported pass (2026-12-25)

## Filters and spell categories

**FILT-1. Cast by.** Filters → General → **Cast by** → *Me (and my pet)* shows only your auras;
*Anyone but me* the rest. Result: pass (owner-marked 2026-10-10)

**FILT-2. The Filters tabs and the priority block.** On a buff container, Filters → **[ General ][
Categories ][ Overrides ][ Sorting ]**, no Spell lists tab on any aura type. **General** ends, past
Cast by, Duration and Max duration, with a **Filter priority logic** heading, the lead-in "Highest
priority first:" and the five numbered rank lines: each rank on its own line, a hairline gap between
them, no word cut off, no horizontal scrollbar. The rank lines read at the same size as the Whitelist
and Blacklist notes on Overrides, and the lead-in is in the normal font's color. Categories and
Overrides carry no lead-in or rank line: Categories opens on its first grid, Overrides on
**Whitelist**. A narrower WoW window → each line still wraps cleanly on its own. Result: pass (owner-marked 2026-10-10)

**FILT-3. The category grids.** On a buff container, Filters → **Categories** opens straight onto two
grids, **Blizzard categories** then **Spell categories** (its last row **Uncategorized**), each headed
once, with columns **Show · Hide** and the category name (hover it for its description). Click
**Hide** on a line → `/am get container.filter.categories.<key>` prints `Hide`. Right under the grid
sits **Hide enchants without a duration**, tied by name to the **Weapon enchants** row above it.
Result: pass (owner-marked 2026-10-10)

**FILT-4. A debuff container's Categories.** Switch the container's aura type to Debuffs → four
grids, **Blizzard categories**, **Spell categories**, **Dispel types** and **Who cast it**. Above the
Spell categories grid the line reads "These are the lists on the General page > Spell categories, shared by
every container."; the grid holds **CC Loss of Control**, **CC Root**, **CC Snare** and
**Racials**, each with a **See spells** link, then **Uncategorized** with none (plus any debuff
category of your own); under it a note reads "The CC lists and Racials only match on a target or
focus you can't assist. …". On a *player* container, straight under the **Spell categories** heading and above its
**Show all** / **Hide all**, a line reads "NOTE: on your own debuffs, these spell categories are not
applied." Result: pass (owner-marked 2026-10-10)

**FILT-5. The grid cells.** Look at a lit cell (Show or Hide) → an ordinary checkbox check, the same
shape and color as every other checkbox in the panel, no colored fill. Click the other cell on the
row → the check moves there in full; at no point are both or neither lit. A row set to Show → its
Hide cell looks exactly as clickable as any unlit checkbox, not grayed or lower in contrast. Set
**Uncategorized** to **Hide** → every other row's Hide column still looks the same and still clicks,
live. Result: pass (owner-marked 2026-10-10)

**FILT-6. Show and Hide by category.** On a buff container set *Group buffs* to **Hide**, every other
category (Uncategorized included) at Show → Mark of the Wild, Arcane Intellect or Battle Shout
disappears from it, nothing else changes. Set *Defensive cooldowns* to **Hide** on a defensive that
is also in *Cancelable* (left at Show) → it still shows (rank 3: a Show elsewhere rescues it). Set
every category to **Hide**, Uncategorized included, with the whitelist empty → the container goes
empty and shows "These filters can never match anything."; set *Defensive cooldowns* back to Show →
only defensive cooldowns appear. Set every category back to Show except *Uncategorized* → a
cancelable buff in none of the profile's Spell categories lists disappears too. Result: pass (owner-marked 2026-10-10)

**FILT-7. Many groups, nothing lost.** On a *player debuffs* container, set one debuff category (say
*Dispellable by anyone*) to **Hide** and leave the rest at **Show** → the container compiles to one
group per Show category plus a catch-all, not one. Apply enough different debuffs to populate several
categories → every one you expect appears: a debuff only in *Dispellable by anyone* disappears, one
in *Dispellable by anyone* and *Boss debuffs* still shows (rank 3); nothing missing, garbled or
duplicated. `/am perf` a few seconds with the container populated, then again with every category at Show → report if the
many-group container is far slower per apply, or if a group's auras never draw though its category
has live spells (the client capping `AddAuraGroup` calls). Set Sort by to Time Remaining → auras are
ordered category block by category block, each block sorted, not one run across the container, as
the Sorting row's description says. Result: pass (owner-marked 2026-10-10)

**FILT-8. Who cast it covers every debuff.** On a debuff container set both *From any player* and
*From non-players* to **Hide**. Apply a debuff to the dummy → it disappears. Have a pet, an NPC or
another player apply a different debuff to you or the dummy → it disappears too. Any debuff that still shows
with both Hidden reports its `isFromPlayerOrPlayerPet` as neither true nor false: report it, with the
spell. Result: pass (owner-marked 2026-10-10)

**FILT-9. Show all and Hide all.** Filters → Categories on a buff container → **Show all** and **Hide
all** under each grid's heading. Hide all on Spell categories → every row reads Hide, and the
container empties at once, in one pass with no flicker per row. On Player debuffs → the Dispel types
and Who cast it headings each have the pair too; hover one → "Set every category in this section to
Show (Hide), for this container.". Hide all under Dispel types → only its rows read Hide; Hide all
under Who cast it → only its two rows; Show all on each → back. #3's rows were never touched. A buff
container shows only its two pairs. Result: pass (owner-marked 2026-10-10)

**FILT-10. See spells lands on its own category.** Filters → Categories → Spell categories, click
**See spells** on a row that is not the first (*Support* or *Utility*) → General → Spell categories
opens with that category selected in the **Category** dropdown. From a different category on a
different container (*Racials*) → it lands on Racials. **See spells** on the **Weapon enchants** row →
Weapon enchants selected, showing the three slot toggles. Result: pass (owner-marked 2026-10-10)

**FILT-11. The Spell categories tab.** General → **Spell categories** → the **Category** dropdown
with **Restore this category's starter list** on the dropdown's line, right half. On a category of yours,
the rename box and **Delete** sit directly under the picker, with no heading between them, then
**Make a new category**, then **Spells in this category** with the library's rule under it, then the
**Add a spell** box and the list; each block is separated by the gap under it. Pick **Healing** → no
name box, no Delete, no heading and no sentence between the picker and **Make a new category**.
Pick **Weapon enchants** → the lead-in says it matches temporary enchants and there is nothing to
add or remove, a **Weapon slots** heading sits over the three slot toggles, and no "Spells in this
category" heading. Result: pass (owner-marked 2026-10-10)

**FILT-12. Starter lists.** Every spell row carries an X on its left and no checkbox; check the X's
height and vertical alignment against the name (the library's Icon widget is 26 px tall). Remove a
starter spell from *Defensive cooldowns* with its X, cast it → it no longer shows in any container
showing Defensive cooldowns. Type a spell of yours by name into **Add a spell** → it is listed with
its icon; cast it → it shows in a container showing Defensive cooldowns. **Restore this category's
starter list** → back to shipped. Filters → Overrides lists carry the X too, and it removes the
spell. Result: pass (owner-marked 2026-10-10)

**FILT-13. Lists read alphabetically.** The **Category** dropdown offers **Defensive cooldowns**,
**CC Loss of Control**, **CC Root** and **CC Snare**, as written in the dropdown, its tooltip and on
Filters → Categories. Pick **CC Snare** → the spells read in name order (Apathy, Arcane Pulse, Blast
Wave, …), not Hamstring first. Add a
spell of yours by name → it lands in the alphabet among the starters. An id the client cannot name
reads "Unknown spell <id>" at the end, and the order does not shuffle a second after the tab opens.
**Wake of Ashes** is in none of the CC lists; cast it with a CC Loss of Control container up → nothing is
drawn for it. Result: pass (owner-marked 2026-10-10)

**FILT-14. The add box takes a link.** Click into **Add a spell** and shift-click a spell in your
spellbook → its link lands in the box; Enter → the spell is added with its icon and name. The same on
Filters → Overrides → Whitelist. If the shift-click goes to the chat box instead, report it. Result: pass (owner-marked 2026-10-10)

**FILT-15. Suggestions while typing.** Type `rej` into **Add a spell** → a dropdown under the box
lists Rejuvenation with its icon and id, plus any matching spell in your spellbook, a ranked spell
showing its rank ("Rank 2"). Down, then Enter → that spell is added once and the dropdown closes;
type again and click a row → the same. A spell you know that is on no list of this addon is suggested
too. The same on Filters → Overrides → Whitelist. Result: pass (owner-marked 2026-10-10)

**FILT-16. A name the lists know resolves without the spellbook.** Type the full name of a category
starter your character does not have (*Ironbark* on a non-druid), Enter → it is added. Add a spell by
id to Filters → Overrides → Blacklist, then type its name on General → Spell categories → it resolves
too. Result: pass (owner-marked 2026-10-10)

**FILT-17. A shared name is refused until picked.** Add two spells sharing a name by id to the
Overrides Whitelist (the *Blood Fury* racials 20572 and 33697), then on General → Spell categories
type `Blood Fury` and Enter without picking → nothing is added, the line under the box reads "Several
spells are named 'Blood Fury' — pick one from the list, or use the id.", and the dropdown lists each.
Pick one → only it is added. Result: pass (owner-marked 2026-10-10)

**FILT-18. An unknown name.** Type `Zzz Spell`, Enter → nothing is added, and the line under the box
reads "No spell named 'Zzz Spell' in your spellbook. Names work for spells in your spellbook and ones
this list knows; otherwise use the id or shift-click a link." The same in the Whitelist's **Add a
spell** box on Filters → Overrides. Result: pass (owner-marked 2026-10-10)

**FILT-19. The add box's tooltip.** Hover **Add a spell** → the tooltip says "The id has to be the one
the AURA carries, which is not always the one you cast." before the sentence on where a name can come
from, which ends with the same hint as FILT-18 and promises nothing about names the game cannot find.
Result: pass (owner-marked 2026-10-10)

**FILT-20. A cast id swapped for its aura.** Aura Master filters on the id an aura carries, and many
spells are cast as one id and land as another (`defaults/CastToAura.lua` carries the mapping). Add
**Corruption** by name or as `172` → the entry appears as **146739**, and chat says "Corruption (172) is
cast, but the aura it applies is … — added 146739 instead, which is what the filter can match." The
swap is never silent. Result: pass (owner-marked 2026-10-10)

**FILT-21. A cast id with several auras.** Add **Renewing Mist**, or `115151` → it is stored exactly
as typed, and chat lists the candidates: "Renewing Mist (115151) never appears as an aura, so this
entry will match nothing. Auras with that name: … Add the one you meant.", the list giving 119611,
144080, 448430, 1238851 and 1242480, each as its name then its id in brackets. It does not pick one.
Add `119611` → it goes in silently; remove 115151. Result: pass (owner-marked 2026-10-10)

**FILT-22. An unknown id is never refused.** Add `999999` → it is added, with nothing said. Result: pass (owner-marked 2026-10-10)

**FILT-23. The note on a stored entry.** With 115151 still in a list, reopen the panel → its row
carries a gray second line naming the candidate auras, on a full-width row of its own (the library's
rule for notes). Result: pass (owner-marked 2026-10-10)

**FILT-24. The Overrides lists take the same path.** Filters → Overrides → add `115151` to the
whitelist → the same chat line as FILT-21. If the id also has a verdict note, the two are joined, the
never-matches sentence first. Result: pass (owner-marked 2026-10-10)

**FILT-25. The corrected shipped ids.** Each now matches: **Levitate** on yourself → a container
covering *Utility* shows it (111759); **Fear** on the dummy → a *CC Loss of Control* debuff container shows it
(118699); **Spirit Link Totem**, standing in it → the container covering it shows it (325174);
**Ursol's Vortex**, dummy inside it → a *CC Snare* container shows it (127797). `35546` Fatal Flourish
is knowingly still the cast id and matches nothing; if you ever see a lasting Fatal Flourish debuff,
note its id. Result: pass (owner-marked 2026-10-10)

**FILT-26. Overrides.** Add a buff to the **Blacklist** → gone. Add a buff by name to the
**Whitelist** on a container whose categories exclude it → it is listed with its icon and id, and it
shows. Add the same id to both lists → the Blacklist entry stays but the aura shows anyway, with a
gray note under the Blacklist entry saying so; remove it from the Whitelist only → the note goes and
the aura is hidden again. Whitelist a spell every category of the container sets to Hide → a gray
note under that entry names the category (or categories) it overrides. Result: pass (owner-marked 2026-10-10)

**FILT-27. A long note wraps under its entry.** Whitelist a spell whose categories are all Hidden on
a container where the note names several ("Shown here by the whitelist, overriding Defensive
cooldowns, Cancelable (set to Hide).") → the note wraps under the entry's name and id in gray,
overlapping neither the icon, the id nor **Remove**, and never pushing onto the next entry. Result: pass (owner-marked 2026-10-10)

**FILT-28. Max duration.** **Max duration** `60` → hour-long buffs disappear, short ones stay,
permanent ones go. Result: pass (owner-marked 2026-10-10)

**FILT-29. Only auras without a duration.** **Duration → Only auras without a duration** on a player
buff container → timed buffs disappear out of combat once learned; a brand-new timed buff cast in
combat may show once. `/am forgettimed` → they reappear until relearned out of combat. Result: pass (owner-marked 2026-10-10)

**FILT-30. Warnings.** Whitelist a spell on a *player debuffs* container that hides no category →
Filters shows the orange "On your own and your pet's debuffs, the Overrides lists are not applied."
line; set any category to **Hide** → it becomes "On your own and your pet's debuffs, spell categories
and Overrides are not applied. The Situations tab picks what draws there." On a *target buffs*
container → "On units you can't assist (hostile or neutral), ...". Set every category to **Hide** but *Defensive cooldowns*, then on
General → Spell categories remove every *Defensive cooldowns* spell → "These filters can never match
anything."; Restore afterward. Result: pass (owner-marked 2026-10-10)

**FILT-31. Make a category.** FILT-31 to FILT-39 run in order, on a player-buff bar container and a
target-debuff container. General → **Spell categories** → under **Make a new category**, type
`Cooldowns I watch`, leave **Aura type** on *Buffs*, click **Add** inside the box → the dropdown jumps to
**[Buffs] Cooldowns I watch (yours)**, `[Buffs]` in muted green and `(yours)` in muted gold; a line
under the rename box and in chat says it was created, empty, and where to set it to Show or Hide. The
list is empty, and there is no Restore button on the picker's line. (Amended by SB-REV, 2026-12-31: the
**Add** button inside the name box replaced a *Create category* button beside it. The result below was
given for that button; FILT-69 checks this one.) Result: pass (owner-marked 2026-10-10)

**FILT-32. It is a real category everywhere.** Filters → Categories on the buff container → the Spell
Categories grid holds **Cooldowns I watch (yours)** with **Hide** lit (a new category starts hidden
in every container that already existed), after the shipped lists and above **Weapon enchants** and
**Uncategorized** (still last). `/am list` shows the row (no `(yours)`), and
`/am get container.filter.categories.user…` answers **Hide**. The debuff container's grid has no such
row. Make a new player-buff container → its grid shows the category with **Show** lit; delete it
again. Result: pass (owner-marked 2026-10-10)

**FILT-33. It filters.** Add a buff you can cast on yourself to it. On the buff container Hide every
other category (Hide all on both grids, then this one back to Show) → cast the buff → it is drawn,
and your other buffs are not. Set the category to **Hide**, Uncategorized still Hidden → the buff
goes. Result: pass (owner-marked 2026-10-10)

**FILT-34. The overlap mark.** Add a spell already in a shipped buff category (Power Word: Shield,
in *Defensive cooldowns*) → one chat line naming the other category and saying an aura in two
categories is drawn once, under the first of them a container sets to Show. The entry reads `(X)
[icon] Power Word: Shield (17) (also in 1)`, the count in the id's gray on the entry's own line, its
neighbor still sharing the row. Hover it → the spell tooltip, with **Also in: Defensive cooldowns**
added. In *Defensive cooldowns* the same spell reads `(also in 1)`, its tooltip **Also in: Cooldowns I
watch (yours)**. On a very long name at a narrow panel the `(also in N)` is cut off first; the
tooltip still names the categories, and a wider window brings it back. Result: pass (owner-marked 2026-10-10)

**FILT-35. Rename it.** Type `Big cooldowns` in **Rename this category**, Enter → the dropdown, the
box, the Filters grid and `/am list` read the new name; the box shows what is stored; the answer line
says it was renamed and names the old name. The spells are still there, and the grid's Show or Hide is
unchanged. Result: pass (owner-marked 2026-10-10)

**FILT-36. The answer line knows what it is about.** With a line under the rename box, switch the
dropdown to another category → the line is gone. Make it say something again, close and reopen the
settings on the same tab → gone. Again, then Profiles → switch profile → come back → gone. Hopping to
General → Master controls and back keeps it. Result: pass (owner-marked 2026-10-10)

**FILT-37. An empty or duplicate name.** Clear the rename box, Enter → a line saying a category needs
a name, and the box stays empty, not saved; **Escape** puts the stored name back. Create a second
category with a name you already used → both are kept, the line says so, and the dropdown shows two
entries reading the same. (Amended by SB-REV, 2026-12-31: the refused text stays, where the stored name
was put back at once before. The result below was given for that; FILT-70 checks the refusal now.)
Result: pass (owner-marked 2026-10-10)

**FILT-38. Delete it.** Pick the second category, **Delete this category…** → the confirmation names it
and says the spell list goes, every container in every profile forgets whether it showed or hid it,
and anything it hid becomes visible again through Uncategorized. **No** → nothing changes. **Yes** →
the tab shows another category, a line says which was deleted and that the tab moved, the Filters
grid no longer holds the row, and `/am get` on its old path answers that the setting is unknown.
Result: pass (owner-marked 2026-10-10)

**FILT-39. A deleted category stops filtering.** Set the first category to **Show** on the buff
container with every other category Hidden, and confirm its buff is drawn. Delete it → the container
redraws: the aura comes back only through **Uncategorized** if that is Show. `/reload` → it stays
gone from the dropdown and the grid. Result: pass (owner-marked 2026-10-10)

**FILT-40. Weapon enchants on a buff container.** Apply a temporary weapon enchant (an oil, a stone,
a poison) → *Player buffs* shows it after the buffs, its **Weapon enchants** row on Filters →
Categories being Show by default. Set that row to **Hide** → the enchant drops out; **Show** → it
returns. **Hide enchants without a duration** hides a permanent one. Result: pass (owner-marked 2026-10-10)

**FILT-41. `/am new enchants`.** `/am new enchants` → a player buff container named *Container N*
whose Filters → Categories are all Hide but **Weapon enchants**: it shows your enchants and no buff.
`/am new enchants text` → the same as Text, showing the enchant's name and time. Result: pass (owner-marked 2026-10-10)

**FILT-42. The weapon's name after a fresh login.** Apply a temporary weapon enchant (an oil, a stone,
a poison) so *Player buffs* shows it. Exit the game completely and log back in (not `/reload`) → within
about two seconds of the loading screen ending, the enchant bar shows the weapon's name, not only its
icon and time. Then `/am debug on` and take a loading screen (a hearthstone, a portal or a dungeon
entrance) → the console shows `[Apply] enchants reset on N container(s) after the loading screen`, N
counting the shown containers with an enchant on, and the name is still there. If a name is ever
blank, run `/dump C_Item.GetItemName(ItemLocation:CreateFromEquipmentSlot(16))` and note what it
prints on this line. Result: pass (owner-marked 2026-10-10)

**FILT-43. The help marks draw the library's info art.** On the buff container, blacklist a spell that
a Show category holds, so Filters → **Overrides** marks it; and on General → **Spell categories** add
to your own category a spell a shipped category already holds, so the list marks it. Each mark is the
white `info` glyph tinted by its level (gold, amber or red), not Blizzard's blue information disc, and
no mark is a green or empty square. Result: pass (owner-marked 2026-10-10)

**FILT-44. Hovering a help mark.** Hover one of those marks → it brightens, and the tooltip lists the
help lines. Move off it → it returns to its own level's color, not to gold. Result: pass (owner-marked 2026-10-10)

**FILT-45. No help-art complaint in the console.** `/am debug on`, then open Filters → Overrides and
General → Spell categories with those marks drawn → the console shows no `[Cfg] help art:` line.
Result: pass (owner-marked 2026-10-10)

FILT-46 to FILT-52 check the spell-list views (2026-10-02). Blizzard applies spell ids to buffs on a
unit you can assist and to debuffs on a unit you cannot. Elsewhere a container that sets any category
to Hide draws only the categories set to Show on its Blizzard categories, Dispel types and Who cast it
grids, each aura once. Turn logging on (`/am debug on`) for the checks that read `[Filter]` lines.
Since filter situations (S2), that is the blizzard view, which a container draws there only with its
Situations settings at "Only my Blizzard categories set to Show"; FILT-46 to FILT-52 assume both
settings (NPCs and players) at that value, on every container they use.

**FILT-46. The Mythic+ repro: one bar per aura.** Make a *target buffs* bar container: every Blizzard
category **Hide**, at least five Spell categories **Show** (Defensive cooldowns, Offensive cooldowns,
Healing, Support, Utility and so on), **Uncategorized** **Hide**, **Max duration** `30`. In a Mythic+
key or a dungeon, target an enemy NPC that carries a short buff (the report was *Brutal Slams*,
stacked twice) → no bar is drawn more than once, and on this container nothing draws at all, since
no Blizzard category is set to Show. The console shows `[Filter] <name>: spell lists off, only
Blizzard categories set to Show (NPC; unit cannot be assisted)` when you target it. Set *Important (Blizzard)* to **Show** → the NPC's important buffs
each draw once, and nothing else does. Result: pass (owner-marked 2026-10-10)

**FILT-47. A hostile player.** In War Mode or a battleground, use a *target buffs* container with
*Defensive cooldowns* **Show**, *Cancelable* **Hide** and *Big defensives (Blizzard)* **Show**. Target
an enemy player who pops a big defensive → it draws once, from *Big defensives (Blizzard)*; a buff
only in *Defensive cooldowns* does not draw; no buff draws twice. `/am diagnostics` → the container's
line reads `spell lists: mode=dynamic view=blizzard situation=players`. Result: pass (owner-marked 2026-10-10)

**FILT-48. A friendly target.** Same container, target a friendly player or a party member → the
container filters exactly as set: *Defensive cooldowns* buffs draw, *Cancelable* ones the other
categories do not claim stay hidden, nothing draws twice. Switching from the FILT-47 target logs
`[Filter] <name>: spell lists on (unit can be assisted)`, and `/am diagnostics` reads `view=ids situation=-`.
Result: pass (owner-marked 2026-10-10)

**FILT-49. A duel flips the view without a retarget.** Target a friendly player and keep them
targeted. Start a duel → when it begins, the console logs `spell lists off, only Blizzard categories
set to Show (player; unit cannot be assisted)` for each target buff container and `spell lists on (unit cannot be assisted)` for *Target debuffs
(mine)*, with no target change and no Lua error, in combat too; each container redraws on its own.
When the duel ends the lines flip back. Nothing draws twice at any point. Result: pass (owner-marked 2026-10-10)

**FILT-50. A player debuff container with several spell categories.** On *Player debuffs* set
*CC Loss of Control*, *CC Root*, *CC Snare* and *Racials* to **Show**, *Dispellable by anyone* to **Hide**, and every other
category to **Show**. Take a stun or root from a dungeon mob or a training partner → each debuff
draws once, from the Blizzard categories, Dispel types or Who cast it rows set to Show; the four
spell categories add nothing and duplicate nothing. Set every Blizzard categories, Dispel types and
Who cast it row to **Hide** → the container stays empty whatever you take, since spell ids never apply
to your own debuffs. Result: pass (owner-marked 2026-10-10)

**FILT-51. The notes.** Filters → **Categories** → straight under the **Spell categories** heading:
*Player buffs* → no NOTE; *Player debuffs* → "NOTE: on your own debuffs, these spell categories are
not applied (see Situations)."; *Target debuffs (mine)* → "NOTE: on units you can assist, …"; a
*target buffs* container → "NOTE: on units you can't assist, …"; a *pet debuffs* container → "NOTE:
on your pet's debuffs, …". The **Overrides** tab opens with the same sentence ending "these Overrides
are not applied (see Situations)." on each of those, above **Whitelist**, and with none on *Player
buffs*. The orange warning
above every tab prints only on a container that sets a category to Hide or has an Overrides entry,
and on one that hides nothing it names only the Overrides lists (no "The Situations tab picks what
draws there.").
The README's Usage paragraph on where spell categories apply and the FAQ entry "Why don't my
target's buffs show on enemies?" read the same as these notes. Result: pass (owner-marked 2026-10-10)

**FILT-52. Mind control flips the view on the charmer.** On a raid or dungeon boss that mind-controls
(charms) a player, keep a *Target debuffs (mine)* container with *CC Loss of Control*, *CC Root*, *CC Snare* and *Racials*
**Show** and *Dispellable by anyone* **Hide**, targeting the boss. When you are charmed, the console
logs `spell lists off, only Blizzard categories set to Show (NPC; unit can be assisted)` for that container if the charm made the boss
assistable, with no target change and no Lua error; nothing draws twice while charmed. When the charm
ends the line flips back to `spell lists on (unit cannot be assisted)`. Result: pass (owner-marked 2026-10-10)

FILT-53 to FILT-59 check the Situations tab (filter situations, 2026-10-02), the last tab of
Filters: what a container draws where spell lists don't apply (**Every aura, once**, the default, or
**Only my Blizzard categories set to Show**), and the kinds of zone it shows in. Unlike FILT-46 to
FILT-52, these start from the defaults unless a step says otherwise.

**FILT-53. Mythic+ NPC buffs come back, once each.** Use the FILT-46 container as FILT-46 leaves
it (*Important (Blizzard)* **Show**, every other Blizzard category **Hide**, five or more Spell
Categories **Show**, **Uncategorized** **Hide**, **Max duration** `30`) with Filters → **Situations**
→ **On NPCs** at **Every aura, once**. In a Mythic+ key or a dungeon, target an enemy NPC carrying
short buffs (the report was *Brutal Slams*) → each buff of 30 seconds or less in no Blizzard
category set to Hide draws exactly once, none twice (an Important one included); a cancelable or
purgeable one stays hidden even when it is Important (in the every view a Show does not rescue a
Hide), and a buff over 30 seconds does not draw. The console shows
`[Filter] <name>: spell lists off, every aura (NPC; unit cannot be assisted)`, and `/am diagnostics`
reads `view=every situation=npcs`. Set *Important (Blizzard)* from **Show** to **Hide** → the NPC's
important buffs stop drawing and the rest still draw once. Result: pass (owner, 2026-10-02)

**FILT-54. A hostile player with Players at Only Blizzard.** Use the FILT-47 container with **On
NPCs** at **Every aura, once** and **On players** at **Only my Blizzard categories set to Show**. In
War Mode or a battleground, target an enemy player who pops a big defensive → it draws once, from
*Big defensives (Blizzard)* (or another Blizzard category set to Show: a purgeable or *Important*
buff draws too); a buff only in *Defensive cooldowns* or in no Blizzard category does not draw; no
buff draws twice; `/am diagnostics` reads `view=blizzard situation=players`. Target an enemy NPC next → its buffs that are in no Blizzard category set to
Hide (Cancelable here) draw, once each (`view=every situation=npcs`). Result: pass (owner, 2026-10-02)

**FILT-55. A friendly target is unchanged.** Same container, target a friendly player or a party
member → it filters exactly as before filter situations: the Spell categories set to Show draw,
*Cancelable* buffs no other category claims stay hidden, nothing draws twice, and `/am diagnostics`
reads `view=ids situation=-` whatever the two dropdowns say. Result: pass (owner, 2026-10-02)

**FILT-56. Switching a dropdown in combat.** Select the FILT-53 container in the panel, target an
enemy NPC and enter combat. The panel is locked in combat, so switch **On NPCs** with `/am set
container.filter.situations.npcs blizzard` → the NPC's buffs disappear at once, not after combat,
with no Lua error, and the console logs one `[Filter]` line naming the blizzard view. `/am set
container.filter.situations.npcs every` → they return at once. Result: pass (owner, 2026-10-02)

**FILT-57. Each zone checkbox.** On a locked container, untick one box at a time under Filters →
**Situations** → **Show in** and visit that kind of place: Open world, a dungeon (Dungeons), a delve
or scenario (Scenarios and delves), a raid (Raids), a battleground (Battlegrounds), an arena
(Arenas) → the container is hidden there and shows again after you leave for a ticked kind of
place, with no `/reload`. Unlock it inside the unticked kind of place → it shows so you can move it;
lock it → it hides again. Tick the box back → it shows at once. Note what a delve reports (it should
be Scenarios and delves). Result: pass (owner, 2026-10-02)

**FILT-58. A /reload inside a dungeon.** Untick **Dungeons** on a locked container, enter a
dungeon, then `/reload` inside it → after the reload the container is hidden from the first frame,
not drawn and then hidden. Leave the dungeon → it shows. Result: pass (owner, 2026-10-02)

**FILT-59. The tab and its rows.** Filters on any buff or debuff container → the tabs read General,
Categories, Overrides, Sorting, Situations, with Situations last, and on every tab a clear gap
separates the orange warning lines from the first section. A *target buffs* container → under
**Unit type** (the first section), **Where spell lists don't apply** opens with "On units you can't assist, spell lists don't apply to
this container.", then **On NPCs** and **On players**, then the line "Every aura still honors Cast
by, Duration, Max duration and the Blizzard, Dispel and Who cast it rows you set to Hide; …"; set
its **Duration** to *Only auras without a duration* → a further line "Every aura draws nothing extra here: 'Without
a duration' is built from spell lists." *Target debuffs (mine)* → "On units you can assist, …" and
the same two dropdowns. *Player debuffs* → "On your own debuffs, …" and one dropdown, **Your own and
your pet's debuffs**, whose tooltip names your own or your pet's debuffs (not "what a player
shows"). *Player buffs* → "Spell lists always apply to your own and your pet's buffs."
and no dropdown. Each then shows **Show in** and its six checkboxes, all ticked. Result: pass (owner, 2026-10-02)

FILT-60 to FILT-63 check the Situations tab's first section, **Unit type** (filter situations S6,
2026-10-02): which units a target or focus container shows for, by kind (NPCs or Players) and by
reaction to you (Friendly, Neutral or Hostile). They start from the defaults (All / All) unless a step
says otherwise.

**FILT-60. The section.** Filters → **Situations** on *Target debuffs (mine)* → at the top, above
**Where spell lists don't apply**, a section **Unit type** with two dropdowns, **Unit type** (All, NPCs, Players) and **Reaction**
(All, Friendly, Neutral, Hostile), both at All. Each tooltip says an unlocked container, or one in
test mode, still shows. On *Player buffs* and *Player debuffs*, and on a container switched to your
pet, the section shows "Always your own character or pet." and no dropdown. Result: pass (owner, 2026-10-02)

**FILT-61. Hostile NPCs only.** On a locked target container set **Unit type** NPCs and **Reaction**
Hostile. Target an enemy mob → its auras draw. Target a friendly player, a party member, a friendly
NPC and a neutral (yellow) mob in turn → the container shows nothing each time, label included, and
comes back on the next enemy mob, with no `/reload` and no Lua error. Repeat the swaps in combat
→ the same, at once. With no target → nothing to draw, no error. Unlock the container while
targeting a friendly player → it shows so you can move it; lock it → it hides again. Set both
dropdowns back to All → it shows on every target at once. Result: pass (owner, 2026-10-02)

**FILT-62. A reaction change without a swap.** On a locked target container set **Reaction**
Hostile, target a friendly player and start a duel with them → the container shows when the duel
starts (they turn hostile) and hides when it ends, with no target change. Set **Unit type** Players
and **Reaction** All instead, and with a party member targeted switch **Unit type** with `/am set
container.filter.unitFilter.kind npc` in combat → the container hides at once, not after combat;
`/am set container.filter.unitFilter.kind all` → it shows again. Result: pass (owner, 2026-10-02)

**FILT-63. Focus, and the copy.** Make a focus buffs container with **Unit type** Players and
**Reaction** Friendly. Focus a party member → it draws; focus an enemy mob → it hides, while a target
container set to All keeps drawing your target. Containers → **Copy settings from** that focus
container, section **Filters**, onto another target container → its **Unit type** section reads
Players / Friendly. Result: pass (owner, 2026-10-02)

**FILT-64. The help marks draw the library's info art after the prune.** On Settings → Containers →
Filters → Overrides, with a blacklisted spell that a category claims, and on General → Spell
Categories, on a claimed spell → the entry's help mark draws the library's info art: not blank, and
not the client's blue disc. Result: pass (owner-marked 2026-10-23)

**FILT-65. The Retail lists after the seed-file split (issue #27). Client: Retail.** Fully exit and
restart the client (`defaults/Categories_Retail.lua` is a new file, which `/reload` does not see) → no Lua
error at login. Filters → Categories shows the same rows in the same order, and General → Spell
categories → *CC Loss of Control* still lists Hammer of Justice, Polymorph and Storm Bolt, *Racials*
still lists Stoneform and Berserking. On WoW Forever the same page still lists Forever's own spells
(FOREVER-15's counterpart). Result: pass (owner-marked 2026-11-15)

**FILT-66. The ten ids the re-validation added draw with their names. Client: Retail.** General →
Spell categories → *Defensive cooldowns* lists Guardian Spirit and Frenzied Regeneration;
*Offensive cooldowns* lists Takedown, Stormkeeper, Malevolence, Invoke Xuen, the White Tiger,
Incarnation: Guardian of Ursoc and Berserk (the Guardian one); *Utility* lists Path of Frost and
Greater Invisibility. Each row shows its icon and name, none an *Unknown spell*. Result: pass (owner-marked 2026-11-15)

**FILT-67. A new id matches in a container. Client: Retail.** On an Elemental shaman (or any class
from FILT-66 you can reach), make a player buffs container whose Filters → Categories hide every row
but *Offensive cooldowns* → cast Stormkeeper → its aura draws; on a guardian druid, a container
showing only *Defensive cooldowns* draws Frenzied Regeneration. Result: pass (owner-marked 2026-11-15)

**FILT-68. The Filters page's subsection headings come from their rows (LibKa0s#135 AuraMaster S-3).
Client: Retail, then WoW Forever.** A player buffs container, then a target debuffs container: Filters →
Categories → *Where spell lists don't apply* heads the tab, its notes and the NPCs and Players rows sit
under it, and *Spell categories* is drawn once, over the grid, with *Hide enchants without a duration*
under the grid on the buffs container. Filters → Situations → *Which units* (its Unit type and Reaction
rows on the target container; *Always your own character or pet.* on the player one), then *Show in*
over the six zone checkboxes, each heading once. Fail: a heading missing, drawn twice or out of that
order, a row under the wrong heading, or a Lua error. Result: pass (owner-marked 2026-12-16)

**FILT-69. New category's name is an add box (SB-AM, LibKa0s v1.151.0). Client: Retail, then WoW Forever.**
General → **Spell categories** → under **Make a new category** the name box takes the whole line, its
button reads a muted **Add**, and there is no **Create category** button. Type `Affixes` → orange edge,
lit **Add**. Click elsewhere, click another tab and back, close and open the window → no category is made,
the name is still there, still orange. **Escape** → empty. Set **Aura type** to *Debuffs*, type `Affixes`
and press **Enter** → **[Debuffs] Affixes (yours)** is made and selected, and the box is empty with a green
edge and **Saved** for two seconds, then the muted **Add**. Make another with the **Add** button. Type a
single `|` and save → *A category needs a name.* on the page and in chat, and the text stays, orange.
Fail: a category made by clicking away, a made name left in the box, or a Lua error.
Result:

**FILT-70. Rename this category is a save box (SB-AM, LibKa0s v1.151.0). Client: Retail, then WoW Forever.**
With two categories of your own, pick the first → **Rename this category** reads its name with a check mark
and **Saved**. Type another → orange edge, lit **Save**, the dropdown unchanged. Click elsewhere, close and
open the window → still there, still orange. Pick the other category → its own name, not orange; pick the
first again → your text, orange. **Escape** → the stored name. Type again and press **Enter** → the dropdown
follows, the line under it says the old name, and the box shows a green edge and **Saved** for two seconds
although the page is drawn again. Rename it back with the **Save** button. Empty the box and save → the
reason on the page and in chat, and the box stays empty and orange. Fail: a rename by clicking away, the
text on another category, the stored name put back over a refused one, or a Lua error.
Result:

**FILT-71. Container visibility (settings review D-2). Client: Retail, then WoW Forever.** Locked, out of
combat, General visibility *Always*: Containers → Filters → Situations ends with **Combat** and one dropdown,
**Container visibility**, reading *Always*. Set it to **Only in combat** on one container → it disappears at
once and the others stay. Attack a training dummy → it appears as combat starts and leaves when it ends. Set
**Only out of combat** → the opposite. Unlock, then lock and turn on test mode → it shows both times. Set
General visibility to *Only out of combat* and this container to *Only in combat* → it never shows. **Defaults**
on the page → *Always*. No Lua error, and nothing blocked in combat. Result:

## Layout

**LAYOUT-1. Tabs, and Anchor drawn by mode.** Layout → **[ Frame ][ Anchor ][ Growth ][ Mouse ][ Label
]**. Anchor reads **Attach to**, then only the subsections that mode uses, with no Attach to the
screen button. *Screen* → only **Screen** under it, no empty headings; *Named frame* → **Named frame**
(Frame name with **Pick a frame…** beside it) and **Offset**; *Another container* → **Another
container** and **Offset**. Each redraws at once. With the page open, `/am set container.attach.mode
screen` → it redraws to Screen alone; `/am get container.attach.x` still answers while Offset is
hidden. Result: pass (owner-marked 2026-10-10)

**LAYOUT-2. Growth flips without a reload.** Out of combat and out of test mode: on a screen bar
container, Layout → Growth → Grow vertically Down → Up → the bars stack up from where the first one
sat, nothing hangs below it, and the handle (`/am unlock`) moves below the block; back to Down → they
stack down again. On an icons container, Grow horizontally Right → Left and back → likewise,
sideways. On a container attached to `PlayerFrame`, the same two flips → the first aura keeps its
attached corner and the others grow the new way. A follower's flip is LAYOUT-17. Every flip shows
real auras at once. Result: pass (owner-marked 2026-10-10)

**LAYOUT-3. The Point rows and the facing-growth hint.** On a container attached to `PlayerFrame`
(Named frame): This container anchor point's tooltip says it is the corner of the container's first
aura that is attached (its full size is secret), the Named frame anchor point the frame's corner. Set
This container Bottom left, Grow vertically Down, Grow horizontally Right → a hint under the rows
reads "Point is Bottom left and Grow vertically is Down, so the auras grow back over the frame this
container is attached to. Set Grow vertically to Up on the Growth tab instead." Top left with Up →
the same hint suggesting Down; a Left point with Grow horizontally Left (a Right point with Right) →
the horizontal hint; Bottom left with Down and Left → both lines, the vertical first. A pair that does
not face → no hint, and a change to the point or the growth redraws it at once. Screen and Another
container show no hint; the Screen rows' tooltips speak of the first aura too. Result: pass (owner-marked 2026-10-10)

**LAYOUT-4. Attach to another container.** Layout → Anchor → Attach to → *Another container*, pick one
→ it follows that container as it grows and shrinks. Attach A to B, then B to A → the second is
refused. Result: pass (owner-marked 2026-10-10)

**LAYOUT-5. The growth-conflict popup.** Set B to grow Up and A to grow Down, then B → Another
container → pick A → a popup names B, A and the changed growth. **Cancel** → the dropdown shows None
and nothing moves. Pick A again → **Attach** → B attaches and grows down; its Growth tab shows the
dimmed inherited values, and A's Growth tab says one container follows it. With another container
attached to B, the popup adds that it follows too. Attach to → Screen → B grows up again and one chat
line says so. `/am set container.attach.container <A's id>` on a container of differing growth in
container mode → no popup, one chat line. Open the popup, enter combat, press **Attach** → refused
with a gray line and nothing attaches. Result: pass (owner-marked 2026-10-10)

**LAYOUT-6. The frame picker.** **Pick a frame…** → the settings close, and a blue 2px outline tracks
the named frame under the cursor, its name beside it; move across several frames, aura buttons
included → the outline follows each, no Lua error. Left-click your player frame → the container
attaches to it and the settings reopen on Containers → Layout with the frame name filled in. Repeat
and press **Escape** → canceled, and the settings reopen on Containers → Layout. `/am pick` does the
same from chat. In combat, `/am pick` is refused with the gray "cannot pick a frame during combat —
attaching to a frame waits until combat ends" line (the button is under the combat cover, COMBAT-3).
Result: pass (owner-marked 2026-10-10)

**LAYOUT-7. A frame that is not there yet.** Attach to a frame name belonging to an addon that loads
on demand → the container sits at its screen position until that addon loads, then moves. Attach to
back to *Screen* → it detaches. Result: pass (owner-marked 2026-10-10)

**LAYOUT-8. A named frame's two anchor points.** Attach to *Named frame* → below Frame name one line
reads **Named frame anchor point** on the left and **This container anchor point** on the right, each
holding its own corner: a container set on an older build to Bottom left / Top left (container /
frame) reads Top left on the left and Bottom left on the right. Pick a corner in each → the container
moves at once. The Screen section still reads Point / Relative point. Result: pass (owner-marked 2026-10-10)

**LAYOUT-9. The two anchor-point rows.** On the chain, select B, Layout → Anchor → below **Parent
container** sit **Parent container anchor point** and **This container anchor point**, and no
**Side** row. Open each → the first entry reads "Automatic (<point>)", naming the point Automatic
gives, then the nine points: Top left, Top, Top right, Left, Center, Right, Bottom left, Bottom,
Bottom right. Pick one in each → B moves at once, and the line beside Parent container reads "Its
<this point> joins the <parent point> of '<A's name>'". A pair that looks odd (Bottom right to Top
left) is stored and drawn as asked: no refusal, no grayed entry, no note. With a pick in one row, open
it again → its Automatic entry still names Automatic's own point. Automatic in both → B returns to its
default place. Result: pass (owner-marked 2026-10-10)

**LAYOUT-10. Text under Text.** On the chain, both rows Automatic → each follower sits one Spacing
below its parent, centered under it, the rows reading "Automatic (Bottom)" (parent) and "Automatic
(Top)" (this). Set B's Justify to Left → it lines up on A's left (Bottom left / Top left); Right → on
its right. Change A's Width and toggle Size to fit → the centered ones stay centered. Put Justify back
to Center. Result: pass (owner-marked 2026-10-10)

**LAYOUT-11. Icons under Icons.** An Icons parent A filling rows growing right and down, an Icons
child B, both rows Automatic → B sits below A, its first icon under A's first icon, left edges
aligned: "Automatic (Bottom left)" and "Automatic (Top left)", and the line reads "Its Top left joins
the Bottom left of 'A'". Give A a **Per row** that wraps it → B sits below A's last line. Set A's Grow
horizontally to Left → B mirrors to A's right end ("Automatic (Bottom right)" / "Automatic (Top
right)"), with no `/reload`; back to Right → it returns. Result: pass (owner-marked 2026-10-10)

**LAYOUT-12. Bars under a centered Text, and growth up.** A Bars child attached to a Text parent
justified Center, both rows Automatic → the bars are centered under the text ("Automatic (Bottom)" /
"Automatic (Top)"). Parent Justify Left → the bars start on the parent's left; put Center back. Set
the parent's Grow vertically to Up → the bars sit centered above the text, the rows reading
"Automatic (Top)" (parent) and "Automatic (Bottom)" (this), and the strips and labels mirror as in
LAYOUT-22. Set it back to Down. Result: pass (owner-marked 2026-10-10)

**LAYOUT-13. An odd pair.** On B pick This container Center and Parent container Top right → B's
first element is centered on A's top right corner, plus its X/Y offsets and no Spacing gap.
`/am unlock` → the chain does not spread for B: nothing moves to make room, B is not pushed clear of
A's strip or label, and B's strip and label sit on B's own before side, where they may overlap A.
`/am lock` → B does not move. C, on Automatic below B, follows B. Put both rows back to Automatic.
Result: pass (owner-marked 2026-10-10)

**LAYOUT-14. A picked pair that is a side.** On B pick This container Top and Parent container Bottom
→ it behaves as the Automatic Bottom: one Spacing below A, centered; unlocked, the chain spreads for
B's strip and label, and closes up on lock (LAYOUT-19, LAYOUT-21). On an Icons follower with its
parent's label on, pick This container Top left and Parent container Top right → it is pushed clear
of the parent's label as in LAYOUT-23. Result: pass (owner-marked 2026-10-10)

**LAYOUT-15. The points from chat.** `/am select` B, then `/am set container.attach.relPoint
bottomright` → accepted in lower case, B moves, and the Parent container anchor point row reads
Bottom right. `/am set container.attach.childPoint Top` → accepted; `/am get
container.attach.childPoint` reads `TOP`. `/am set container.attach.childPoint auto` and `/am set
container.attach.relPoint AUTO` → both Automatic, `/am get` on either reads `auto`. `/am set
container.attach.childPoint middle` → an `Invalid value` line, and nothing moves. `/am set
container.attach.edge after-end` → "Setting not found: container.attach.edge". `/am reset
container.attach.relPoint` after a pick → back to Automatic. Result: pass (owner-marked 2026-10-10)

**LAYOUT-16. No join mark, and the join in the tooltip.** On the chain and the pairs of LAYOUT-11 and
LAYOUT-13: `/am unlock` → no dot, diamond or other mark on any join; `/am test` → none; `/am lock` with
test mode on → none. Hover B's strip while unlocked → the tooltip adds "Joined to the <point> of
'<A's name>'. Change the anchor points on Layout > Anchor." A container on the screen or a named frame
adds no such line. `/am test off`. Result: pass (owner-marked 2026-10-10)

**LAYOUT-17. The inherited flow.** Attach B to A where A fills columns growing down → B continues
below A's last element. Set A's Grow vertically to Up → B moves above A, none of B's own settings
changed, and without a reload B's own auras stack up from its first element too. B's Growth tab →
above the dimmed Fill, Grow horizontally and Grow vertically rows, which show A's values, it reads
"Fill and growth follow '<A's name>' because this container is attached to it." in dim gold (the gold
of "(yours)" on General → Spell categories), with a row's gap before Fill; Spacing stays live. A's
Growth tab shows its follower-count line. Set B's Attach to back to *Screen* → B's own flow returns.
Result: pass (owner-marked 2026-10-10)

**LAYOUT-18. The seam.** Locked, real auras, B attached to A, A a column growing down → the gap from
A's last bar to B's first equals the gap between B's bars (2px at Spacing 2, not 4). A's Grow
vertically Up → B sits above A, one B Spacing between them, no overlap. A an icon row growing right →
B starts under A, one B **Line spacing** below A's last line. B's Spacing 10 → B's inner gaps and the
seam change together, and A does not move. B's Scale 1.5 with A at 1 → the seam still equals B's
on-screen gap. `/am test` → the seam between the placeholders equals the locked one. B's Y offset -3 →
B drops 3px further. Result: pass (owner-marked 2026-10-10)

**LAYOUT-19. An unlocked chain spreads.** On the chain, labels off, test mode off, `/am unlock` → one
column, top to bottom: A's strip, A's block, B's strip, B's block, C's strip, C's block. No strip sits
beside the column or over another container's block, each strip is lined up with its own block, and
each strip sits one Spacing past the block before it. With none of the three showing an aura, each
faint outline sits in its own slot, strip between them, in the same order. A container attached to
`PlayerFrame` and one attached to another container, unlocked → no Lua error in or out of combat.
Result: pass (owner-marked 2026-10-10)

**LAYOUT-20. A chain in test mode.** On the chain, unlocked, `/am test` → the same order around the
placeholder blocks: each follower's strip one of its Spacings past the block before it and its
placeholders starting right under its strip, each block enclosed by an outline of its own, and no
placeholder under another container's strip. `/am lock` with test mode on → the strips and outlines
go, and each follower closes up to one Spacing past the block before it. `/am test off` while locked
→ no outline at all; unlocked → only an empty container's one-element outline. Result: pass (owner-marked 2026-10-10)

**LAYOUT-21. The chain closes up on lock.** From LAYOUT-19, `/am lock` → every strip goes, and the
chain closes up: B one Spacing below A's last line, C one below B's, plus any X/Y nudge. `/am unlock`
→ it spreads again at once. Toggle three times; enter combat unlocked → no Lua error, taint or
`ADDON_ACTION_BLOCKED`. Result: pass (owner-marked 2026-10-10)

**LAYOUT-22. Growth up mirrors the chain.** Labels on for all three, set A's Grow vertically to Up →
B sits above A and C above B; unlocked, each reads bottom to top strip, label, block. `/am lock` →
each label sits directly below its own block, centered, and the followers close up. `/am test` → the
same around the placeholders. Set it back to Down. Result: pass (owner-marked 2026-10-10)

**LAYOUT-23. A side follower.** An Icons A, one icon wide, with a long name and its label on; an Icons
B attached This container Top left to Parent container Top right (on A's right), label on. Unlocked →
B's strip and label sit above B, and B is pushed down past A's strip and label rows, so neither of
B's overlaps A's. `/am lock` → B stays one label row lower while A's label shows, so A's name never
runs over B's; untick A's label → B sits level with A. Put B on A's left (This container Top right,
Parent container Top left) → B is never pushed, and its strip lines up with its edge that faces A,
over none of A's elements. With C below B, C's strip sits above C, covering none of B's elements.
Put B back on A's right and untick both labels: while A's strip runs past its one icon (the long
name), unlocked → B sits one strip row lower than A, clear of A's strip; `/am lock` → B moves back
level with A. When A's strip is no wider than its icon, B sits level unlocked too. Result: pass (owner-marked 2026-10-10)

**LAYOUT-24. One geometry.** With B below A, on A's right and on A's left in turn, and A showing live
auras: locked and unlocked → B sits on the same side of A (below, it sits one strip row further down
while its strip shows); in test mode → on the same side of A's placeholder block; with A empty and
unlocked → on that side of A's one-element outline. Entering combat unlocked puts B back on A's
engine. Result: pass (owner-marked 2026-10-10)

**LAYOUT-25. An empty parent, no overlap.** *Player buffs* with five buffs up and an enchant container
attached to it, unlocked → Player buffs shows no outline, and the follower sits past its last bar,
covering none. `/am lock` and `/am unlock` → nothing moves; `/am test` on and off → the placeholders,
then the live layout. Two chained Text containers, the first empty, unlocked, with Size to fit on and
off → the strips and outlines never overlap. Result: pass (owner-marked 2026-10-10)

**LAYOUT-26. An empty chain in combat.** Unlocked, with an empty chain showing outlines, pull a dummy
→ at the pull every follower moves onto its parent's engine and the outlines hide; leave combat →
they return. `/am lock` and take a perf capture while buffs change → no `emptyPass` bucket appears.
Result: pass (owner-marked 2026-10-10)

**LAYOUT-27. A centered chain holds still when its middle link is empty.** Three Bars containers in
one column growing up, X (root, the target's crowd control) ← Y (your buffs on the target) ← Z (your
debuffs on the target), each joined This container Bottom to Parent container Top (and once more
Bottom right to Top right). Target a unit with your debuffs but no buff of yours, so Y is empty →
locked, out of combat, Z sits straight above the column, its bars lined up with X's; `/am unlock` →
still; relock and pull a dummy → still, through the fight; unlocked in combat → still. Give Y an aura
and let it fall off → Z moves only up and down, never sideways. Result: pass (owner-marked 2026-10-10)

**LAYOUT-28. An empty link adds nothing.** A column of Bars containers growing up from a named frame:
D on the frame at Y 2, E on D and F on E (This container Bottom to Parent container Top), G on F
(Automatic), and a reference R on the same frame at Y 2. This line prints each bottom (put your ids in
place of R, D, E, F and G's 10, 22, 21, 20, 19):

    /run local N=LibStub("AceAddon-3.0"):GetAddon("AuraMaster")for _,i in ipairs{10,22,21,20,19}do local c=N.ContainerManager.instances[i]if c then print(i,c.anchor:GetBottom())end end

`/am lock`, out of combat, on a target where D, E and F show nothing → G's bottom bar is level with
R's, with no step, and the line prints one bottom for all five. Let F show one aura → G sits one bar
(plus its seam) higher; let it expire → G drops back level, one bottom again. Result: pass (owner-marked 2026-10-10)

**LAYOUT-29. An empty link in combat.** Locked, pull a dummy with D, E and F empty → G's bottom bar
stays level with R's through the fight, moving only when an aura appears or ends on a link, by exactly
that link's bars. Judge by eye: in combat the line can read secret. Result: pass (owner-marked 2026-10-10)

**LAYOUT-30. Populated links stay where they were.** Give D two auras → G sits exactly two of D's bars
(plus the seams) above R's level, and D's first bar starts exactly where the empty D sat, with no 1px
gap or overlap against the frame. On a screen container, the first aura sits where it always did. A
centered join is still centered across the column, no sideways shift of half a pixel or more. `/am
unlock` and `/am test` → the placeholders and the unlocked chain look as they should. Result: pass (owner-marked 2026-10-10)

**LAYOUT-31. The name label, locked.** On a fresh profile, Layout → **Label** → tick **Show name
label** on each starter while locked → #1 (Bars) shows its name in gold 12, in the skin's face (Oxanium
on Ka0s Default; Friz Quadrata with **Use the skin's font** unticked), just above its first
element, centered, **Justify** reading Center; #3 (Icons, growing right) reads Left, lined up with its
first icon; #2 (growing left) reads Right, lined up on the right; #4 (Text) reads Center. Nothing else
moves. Grow vertically Up → the label moves below the first element. On #1 pick Left, then Right → the
name moves to that edge (4px in); Center → back. Set #3's Grow horizontally to Left → Justify reads
Right and the name right-aligns; pick Center and flip the growth → it stays centered. `/am get
container.label.justifyH` on an untouched one → `AUTO`; pick Left → `LEFT`; `/am reset
container.label.justifyH` → `AUTO`, the dropdown Center again. A Bars container changed to Text stays
centered. X/Y offsets and every font leaf (face, size, flags, shadow, color) apply live; with Show off
the offsets and font rows are grayed, but not the color swatch; the face picker is grayed too while
**Use the skin's font** is ticked. (Amended by AM-05, 2026-10-29: the label follows the skin's face,
AM-03.) Result: pass (owner-marked 2026-10-30)

**LAYOUT-32. The name label, unlocked.** `/am unlock` → the label stays, and the strip sits past it on
the same side, by the label's height plus the strip gap, never covering it; `/am lock` → the strip
goes and the label stays. `/am test`, locked and unlocked → the placeholders, the label and
(unlocked) the strip with its TEST tag, none overlapping. On the chain with every label on, unlocked →
each container reads strip, label, block, the root included: the label between its own strip and
block, never above its strip and never at the far left of the screen, centered inside its block's
width. Each follower sits one label row further down to make room. An Icons container attached below
another → its name sits above its own first icon, lined up with it as a root's is. Result: pass (owner-marked 2026-10-10)

**LAYOUT-33. Labels on a locked chain.** On the chain with every label on, `/am lock` → each label
sits directly on its own block, centered inside the block's width, none floating left of the column.
B's Justify Left, then Right → its name moves to that edge of B's block (4px in); its X and Y offsets
move it on top of that; put Center back. Untick B's label → C moves up one label row; untick all
three → the chain matches LAYOUT-21. Result: pass (owner-marked 2026-10-10)

**LAYOUT-34. The label with the rest.** On a target container with the label's class color on,
target a warrior, then a mage → the color follows; an NPC falls back to the swatch. Scale 2.0,
Opacity 0.5 and Master alpha → the label scales and fades with the container. Visibility *Only out of
combat* → entering combat hides container and label together, no `ADDON_ACTION_BLOCKED`. `/am
disable` hides it and `/am enable` brings it back; deleting the container removes it. Flush against
the top edge with the label above → note whether it is cut off (it is not clamped, a known
limitation). Result: pass (owner-marked 2026-10-10)

**LAYOUT-35. Fill follows the style.** On Containers → General switch a container's Style: to Icons →
Layout → Growth → Fill reads Rows; to Bars or Text → Columns. Grow horizontally and Grow vertically
are unchanged by the switch. Result: pass (owner-marked 2026-10-10)

**LAYOUT-36. Mouse.** Hover an aura → its tooltip at the configured position; untick **Tooltips in
combat** → none in combat. Right-click one of your own buffs in a player-buff container → it is
canceled; untick **Right-click to cancel** → nothing happens. **Click-through** → no tooltip, and
clicks pass through. A new container sits in the **Medium** strata (Layout → Frame → Strata). Result: pass (owner-marked 2026-10-10)

**LAYOUT-37. No world tooltip beside the aura's.** Put a bar container with two or more auras over a
world unit (an NPC or a player), Show tooltips on and Click-through off. Hover a bar → only the
aura's tooltip. Hover the gap between two bars, and the container's padding past the last bar →
still only the nearest aura's tooltip (or none past every bar), never the unit's beside it. A unit
tooltip that was up when the cursor entered fades rather than lingering. An icon container → the
same. Turn Click-through on → hovering a bar, and the gap between two, shows the unit's tooltip;
Click-through off again, then Show tooltips off → the unit's tooltip shows on the bar and in the gap
too. `/am test` and hover a placeholder over a unit → no unit tooltip; the gap between placeholders
shows the unit's tooltip by design (the blocker hides with the engine). Result: pass (owner-marked 2026-10-10)

**LAYOUT-38. The mouse blocker covers the whole container.** Anchor a bar container with Show
tooltips on and Click-through off over a unit frame, or ground you mouseover-target through, so its
padding sits over the target. Try a `/tar mouseover` macro through the padding → it fails while the
cursor is over the container, padding included; off the container it works again. Layout → Mouse's
**Show tooltips** text names this tradeoff, and Click-through on restores mouseover targeting
everywhere under the container. Result: pass (owner-marked 2026-10-10)

**LAYOUT-39. The aura tooltip position has no cursor choice (AD-92-AM, option B).** Layout → Mouse →
Tooltip position → the dropdown offers six choices (Below, to the left; Below, to the right; Above,
to the left; Above, to the right; Left; Right) and no "At the cursor". On a profile saved before this
build with a container set to At the cursor, `/reload` → that container reads **Below, to the left**,
and hovering one of its auras opens the tooltip below its left edge. Other containers keep their own
pick. Retail and Forever. Result:

**LAYOUT-40. The frame picker is the library's (LibKa0s v1.132.0, LK-FP). Client: Retail, then WoW
Forever.** Containers → Layout, Anchor to a named frame, **Pick a frame…** → the settings close; a
2px outline in the skin's pick color (light blue under Ka0s Default) tracks the named frame under the
cursor, with its name beside the cursor in the skin's accent and the gray "Left-click to attach,
right-click to cancel" under it; over nothing named the gray "Point at a named frame. Right-click to
cancel." Hover one of this addon's own containers → its named parent is offered, never an
`AuraMaster…` frame. Left-click the player frame → attached, the settings reopen on Containers →
Layout. Repeat and right-click → canceled, nothing attached. Repeat and press **Escape** → canceled,
the game menu does not open, and the next key you press (W, or Escape again) reaches the game as
usual. Switch the skin (`/am skin`) to another skin and pick again → the outline and the name wear the
new skin. `/am pick` does the same from chat; in combat it is refused with the gray "cannot pick a
frame during combat" line; a pick started before combat ends when combat starts. Fail: an outline
that does not follow, a pick of an AuraMaster frame, Escape that leaves the keyboard swallowed, or
a Lua error. Result: pass (owner-marked 2026-12-16)

**Drag to attach** (issue #22). These use the chain from [Before you start](#before-you-start), A, B
and C, plus two screen containers: D, Icons growing right and down, so its growth differs from the
chain's, and E, a Text container growing down like A. Unlock first (`/am unlock`), and turn the
debug console's logging on (`/am debug on`) to read the `[Anchor]` lines.

**DRAG-1. Drop to attach, with the highlight.** Drag E by its strip toward A → while E's strip comes
within about 24 px of one of A's sides, A's strip has its own gold edge turn green and 2 px thick,
with no box drawn over A's placeholders, a green dot sits on A's point where E would join (a corner
or the middle of one of its edges), a dot of the same size on E's own point of E's strip, and a 2 px
green line between the two. E is measured by its strip, and A by its strip taken out to its block on
the sides A grows toward (addendum A11): A grows down and right, so its strip sits on its block's top,
and A's bottom is the bottom of its block, its top the top of its strip, and its left and right sides
run from the bottom of its block to the top of its strip (never its name label). Coming from below A,
A's dot is on the bottom edge of A's block and E's dot on the top edge of E's strip, so let go with
E's strip just under A's block (E's strip over A's block, up near A's strip, is out of range once that
block is taller than about 20 px); the drop lands E's strip there, where the dots were. Coming from
above A (as DRAG-16), A's dot is on the top edge of A's strip and E's dot on the bottom edge of E's
strip, never on a placeholder's corner; the drop joins the blocks, so E lands about one element off
the dots (docs/known-limitations.md). Moving away hides
them all, and nothing else on screen changes while you drag. Drop E inside that range → E attaches there at once, with no popup: Layout → Anchor reads Attach to
*Another container*, Parent container A, the two anchor points of that side (Automatic where the
side is the default one), X and Y offsets 0. E's strip name turns gray, and moving A moves E. The log shows
`drop: attach to <A's id> <E's point>><A's point> (<side>)`, the side `free` for a pair above A. No Lua error, no `ADDON_ACTION_BLOCKED`. Result: pass (owner-marked 2026-10-10)

**DRAG-2. The side, then the third, on all four sides.** Give E the same width as A (E's General tab:
Size to fit off, the same Width (px) as A's bars). The side and the third are measured on E's strip
and on A's strip taken out to its block on the sides A grows toward (addenda A10, A11): A grows down
and right, so its strip sits on its block's top, its bottom is its block's bottom, its top its strip's
top, and its right and left sides run from the bottom of its block to the top of its strip. Drag E
(attached to A) by its strip to A, letting go each time with E's strip within about 24 px of one of
A's sides: below it (E's strip just under A's block), above it (E's strip just above A's strip), and
to its right and its left (E's strip level with A's block or strip, its edge just past A's right or
left edge). On each side let go three times: with the center of E's strip over the first third of that
side (its left third, or beside A its top third, a third of A's block and strip together), over its
middle third, and over its last third → A's strip lights up green each time, A's dot on that side
(below A on its block's bottom edge, elsewhere on the edge as above), E's on its strip, and the pair is
the side's start, middle or end by that third: centered, the MIDDLE pair (below A, E's top middle on
A's bottom middle), never the start pair. Below A, move E a few px sideways as well as up, its center
still over the middle third: E already hangs below A by its start pair, and a move straight up leaves
that pair's two dots exactly as far apart as the middle pair's gap, so the tie holds and the drop
snaps back (`drop: held (leeway)`). The drop joins the blocks, not the strips
(docs/known-limitations.md): below A (*after*), E's top lands on the bottom of A's block, E's strip
where it was let go; above A, E's bottom on A's top (the side A's lines start from,
so a free pair, placed past A's strip and name label, with no other gap); on its right (*ahead*, E's
left on A's right) and on its left (*behind*, E's right on A's left), by the top, middle or bottom of
A's block (the top and middle pairs up to about 20 px under their dots, which count A's strip). Layout → Anchor shows the matching pair each time, the default pair (below A, its start) as
Automatic and the others as both points picked. Result: pass (owner-marked 2026-10-10)

**DRAG-3. Shift places without attaching.** Drag D toward A with Shift held → no mark appears and A's
strip stays gold, even right on A's edge. Let Shift go while still close → A's strip turns green, with
the dots and the line; press it again → they go. Drop on
A's edge with Shift held → D stays on the screen where you let go, Attach to still *Screen*, and the
log shows `drop: moved`. Result: pass (owner-marked 2026-10-10)

**DRAG-4. No loops.** Drag A slowly around the screen → B and C travel with it, sitting right against
it, and neither strip ever lights up green; drop A → it stays on the screen where you let go (log
`drop: moved`). Likewise drag B → C travels with it and never lights up, though A may; drop B back on
the side of A it came from. No container's strip lights up while it is the one being dragged. Result: pass (owner-marked 2026-10-10)

**DRAG-5. Detach by dragging away.** Drag E (attached to A) well away from every container → once
it is about 128 px from where it was attached, the edge on A's strip, both dots and the line turn red; drop it
there → E stays exactly where you let go, now on the screen: Attach to reads *Screen*, the X and Y
offsets 0, and Layout → Anchor → Screen holds the position. Its strip name turns gold, A no longer
moves it, and after `/reload` it is still there. The log shows `drop: detach`. Result: pass (owner-marked 2026-10-10)

**DRAG-6. The growth-conflict popup, accepted.** Drop D on A's side (D grows differently from A's
chain) → D goes back to where it was before the drag and the growth-conflict popup of LAYOUT-5 names
D, A and what changes. **Attach** → D attaches on that side with X and Y 0 and takes A's growth. Result: pass (owner-marked 2026-10-10)

**DRAG-7. The growth-conflict popup, canceled.** Detach D (drag it away), then drop it on A again →
the popup. **Cancel** → D stays where it was before the drag, Layout → Anchor unchanged (*Screen*, its
old position), and nothing else moved. Result: pass (owner-marked 2026-10-10)

**DRAG-8. Combat starting mid-drag.** Start dragging D toward A, then let a pet or a damage-over-time
pull you into combat before you let go → the green mark (A's strip edge, the dots and the line)
disappears the moment combat starts and does not come back, and A's strip is back to its gold edge. Drop on A → D does not attach; it stays where you let go and keeps *Screen*. Repeat with
B (attached to A): drop it far away in combat → nothing is written; B waits where you let go, and
when combat ends it is back on A, still attached. Try to start a drag in combat → nothing moves. No Lua error, no `ADDON_ACTION_BLOCKED`; the log
shows `drop: held (combat)`. Result: pass (owner-marked 2026-10-10)

**DRAG-9. A parent holding auras.** Out of test mode, with real auras showing in A (so B hangs from
A's live engine), start dragging B → B may jump so that its center sits under the cursor (by up to the
distance from where you grabbed its strip to its center, strip and name label included) and then
follows the cursor smoothly; the drop attaches or detaches as in DRAG-1
and DRAG-5, and a drop before the cursor has moved about 128 px snaps B back onto A (DRAG-15); while
it holds, the mark is two green dots and a line, A's strip edged green and no box: A's dot on A's
strip's bottom (A's block reads secret while it holds auras, so its growth side stays on the strip),
B's on B's join point, and all of it turns red past that travel; the dot on B alone shows only while
A's strip is hidden. Drag B just right of A's strip, its middle level with the strip → the dots and
the line move to A's strip's right side and B's left side, green; drop → B re-attaches on A's right
side (the log shows `drop: attach to <A's id> LEFT>RIGHT (<side>)`). Below A, B is measured on A's strip
alone while A's block reads secret, so another pair there is picked only within about 24 px of the
strip's bottom; let go further down it snaps back. Pick B up and let it go at once, after its jump,
without moving the mouse → it snaps back on its stored pair (no other pair, of A or of a container
beside B, is picked until the cursor has moved about 24 px). Drag E toward A while A holds several auras → A's strip
lights up and the dots sit on A's strip, as in DRAG-1 (the snap measures every container by its strip,
populated or not, addendum A10), except below A: A's engine reads secret while it holds auras, so its
block is its first element, and A's bottom is that element's bottom (A11; docs/known-limitations.md).
A drop in range attaches. B's jump is a known limitation. No Lua error. Result: pass (owner-marked 2026-10-10)

**DRAG-10. A frame-attached container still does not drag.** Attach a container to `PlayerFrame` and
try to drag it by its strip → it does not move, its name is gray, and its tooltip reads "Anchored to
'PlayerFrame', so it cannot be dragged. Right-click for settings.". Clear its Frame name → the
tooltip reads "Set to a named frame, so it cannot be dragged. Right-click for settings.", never the
screen line's "Drag to move". Result: pass (owner-marked 2026-10-10)

**DRAG-11. The strip's tooltip.** *(Superseded by DRAG-20 (AF-RV-AM, AF-STRIP-AM): the mark order and tooltip placement below are the pre-v1.107.0 behavior; run DRAG-20 for today's.)* Hover D's strip → "Drag to move. Drop it on another container to
attach it there; hold Shift to place it without attaching. Right-click for settings."; hover B's →
"Attached to '<A's name>'. Drag it away and let go once the marks turn red to detach it; let go sooner
and it snaps back. Drop it on another container to attach it there; hold Shift to drop it without
attaching. Right-click for settings.", then the gold "Joined to the …
of '<A's name>'" line; the frame-attached one as DRAG-10. Rename A → B's tooltip names the new name on
the next hover. Each tooltip, the strip's and its X's and "?"'s alike, sits beside the strip, its top
level with the strip's top, a few px to the right of the strip, not at the cursor; drag D until its
strip is near the right edge of the screen → its tooltip sits to the strip's left instead, and is never
cut off by the screen's edge. ~~Attach a container under a parent that holds auras (in a dungeon,
where aura geometry is secret) and hover its strip → its tooltip is not on the strip's top but a little
right of where the cursor came in, its top just above the cursor, and stays put while the cursor moves
along the strip (it does not follow it); near the screen's right edge it sits left of the cursor
instead.~~ No Lua error. Result: pass (owner-marked 2026-10-10)

AMENDED by AD-92-AM (LibKa0s#92): the struck step is the text the owner passed on 2026-10-10, kept as
the record. Its cursor placement for a strip under a parent holding auras is retired (the rule says
never the cursor); DRAG-19 below is the check for that case now, and its result is owed. The result
above covers the rest of this check, which is unchanged.

**DRAG-12. A drop between pulls in a key.** In a Mythic+ key, out of combat between pulls (auras are
secret there with no combat lockdown), drop E on A's side → E attaches and sits on that side of A at
once; it is never left loose where you let go while Layout → Anchor already says *Another container*.
Drag B (attached to A) in combat in the key and drop it far away → when that pull ends B is back on A,
though the key keeps auras secret. No Lua error, no `ADDON_ACTION_BLOCKED`. Result: pass (owner-marked 2026-10-10)

**DRAG-13. A dropped side survives a growth change.** Drop E just to the right of A (*ahead*, start),
so it joins A's top-right → Layout → Anchor shows both anchor points, neither Automatic. Set A's Grow
horizontally to Left → E stays beside A and does not land on top of A's first element. Drop E just
below A (the default side) → both points read Automatic. Result: pass (owner-marked 2026-10-10)

**DRAG-14. A drag cut short.** Bind `/am lock` to a key (a macro), start dragging D and press the key
while the mouse button is still held → the strip hides and, within a moment, D stops following the
cursor and goes back to where it was before the drag; nothing is saved (`/reload` agrees), and the log
shows `drag canceled (its strip hid)`. Unlock and drag D → it moves and attaches as normal, and a
Layout change to D moves it at once. Result: pass (owner-marked 2026-10-10)

**DRAG-15. The detach leeway.** Drag E (attached to A, below it) slowly straight down, away from A →
at first the edge on A's strip, the dot on A's join point (on the bottom edge of A's block, the side A
grows toward, addendum A11), the dot on E's own point of E's strip and the line between them stay
green, though E is already out of snap range. Let go there → E snaps straight back to where it was on
A, Layout → Anchor is unchanged, `/reload` agrees, and the log shows `drop: held (leeway)`. Drag it
down again until E has moved about 128 px from where it rested (the dots are then about that apart) →
strip edge, dots and line all turn red at once; move back up → they turn green again; go past it once
more and let go → E detaches where you let go (as DRAG-5, log `drop: detach`). Now give E the same
width as A (as DRAG-2) and re-attach it below A by its default pair (Layout → Anchor: Automatic). Pick
E up by its strip and let go without moving it → it holds and snaps back, Layout → Anchor still
Automatic, though E's center is over A's middle third (`drop: held (leeway)`). Put D on the screen just
to E's right, its strip level with E's, and pick E up and let go again without moving it → it still
holds, and D's strip never lights up. Without Shift, drag E sideways, its strip still just under A's
block, until the center of E's strip is over A's right third → the marks move to the end pair (E's
strip's top right on the bottom right of A's block) in green, and a drop attaches E there (E's top
right on the bottom right of A's block). Re-attach E below A by its default pair again and repeat that
drag with Shift held → no other pair lights up, the marks stay on E's own pair in green, and a drop
snaps it back. Now make E about twice as wide as A and re-attach it below A by its default pair (its
left edge under A's left edge, so its center is over A's right third). Without Shift, drag it about
10 px left, its strip still just under A's block and its center still over A's right third, and let go
→ the marks move to the end pair (E's top right on A's bottom right) in green, and the drop attaches E
there, its right edge flush with A's (`drop: attach`), not a snap back. Moved straight up instead, with
no sideways move at all, the end pair's gap equals the distance between E's own pair's two dots, the
tie holds, and the drop snaps back (`drop: held (leeway)`). Now make A about 600 px wide (its General
tab: Size to fit off, Width (px) 600) and E narrow, and re-attach E below A by its default pair. Drag E
along under A's block, the center of E's strip still over A's left third, until its left edge is well
past 128 px from A's left edge → the marks stay green on E's own pair (E's top left on A's bottom
left), never red, and a drop snaps E back (`drop: held (leeway)`). Dragged along about 30 px lower
instead, out of range of A's block, the marks turn red once E has moved about 128 px (the leeway
alone). Hover E's strip → its tooltip explains all this (DRAG-11). No Lua error. Result: pass (owner-marked 2026-10-10)

**DRAG-16. A drop above the parent, with the line.** Drag E toward the middle of A's top (A grows
down, so its top is the side its lines start from, where its strip sits; A does not grow toward it,
so it stays the strip's, addendum A11) → A's strip gets the green edge once E's strip is within about
24 px of the top edge of A's strip (not of A's block under it, and not of E's placeholders), a green
dot about 10 px across sits on the middle of A's top edge (the top edge of A's strip, run on to the
right end of A's block, A growing right: the strip's middle while A's block is no wider than its
strip), a dot of the same size on the middle of the bottom edge of E's strip, and
a 2 px green line joins the two; as E moves the line and E's dot follow it, and strip edge, dots and line
show and hide together. Drop → E attaches above A, its first element's bottom just past A's strip (and A's name label, when shown),
with no other gap; E jumps up by about one element plus the strip gap from where the dots were (its
strip sits above its first element), and with more than one aura E's further elements grow down over A
(known limitation); turn A's name label on and off, and lock and unlock → E moves out and back in
step, and A's name stays readable;
Layout → Anchor shows both points picked (E's bottom on A's top), neither Automatic, and the log shows
`drop: attach to <A's id> BOTTOM>TOP (free)`. Drag E away → strip edge, dots and line all go at once,
and A's strip is gold again. Result: pass (owner-marked 2026-10-10)

**DRAG-17. The strip lights up, not a box.** Detach E (DRAG-5), then drag it toward A, B and C in turn → each
time only the strip of the container E would join turns green (its own 1 px gold edge repainted 2 px
green, never a second frame over it), the one it left goes back to its 1 px gold at once, and no box is
drawn over any container's placeholders; the dots sit on the edges of the strips, never on a
placeholder's corner, but below a container growing down, where its dot is on its block's bottom edge
(addendum A11).
Drag B (attached to A) away past the leeway → A's strip turns red with the dots and the line; move back
within it and let go → B snaps back onto A and every strip is gold again. Detach E again and drag it toward A
until A's strip turns green, then end the mark each of these ways in turn: move away from A; press Shift;
start combat; let go on A (it attaches); press a `/am lock` key, then `/am unlock` (DRAG-14) → each time A's strip is back
to its 1 px gold at once, never left green. (A container deleted, or a profile switched, mid-drag is
the headless suite's to cover: neither can be done while the button is held.) Each green edge sits exactly on its strip, also on a container whose
handle runs wider than its first element. (The box over a target with no visible strip is the
headless suite's to cover: an unlocked container always shows its strip.) No Lua error, no
`ADDON_ACTION_BLOCKED`. Result: pass (owner-marked 2026-10-10)

**DRAG-18. Beside, not end to end; both strips lit** (fourth smoke round, addendum A12 and A13). Stack
two wide containers, A over B, as a column (B attached to A's top or bottom), and detach E. Drag E so
its strip sits just right of A's strip, overlapping A's height, with its bottom a little nearer B's
top-right corner than its left edge is to A → A's strip turns green and the line is short, from A's
right edge to E's left edge (E's left side on A's right side), never a long line from B's top-right
corner to E's far right end. Drag E off A's top-right corner (a little above A and a little right of
it) → the line still joins A's right edge to E's left edge. Let go → E lands beside A, its left edge
on A's right edge. Throughout every drag above, E's own strip has the same 2 px edge as the strip it
would join, green, and red with its parent's past the leeway (DRAG-15); once let go, or once the marks
hide (move away, Shift, combat), both strips are back to their 1 px gold. No Lua error, no
`ADDON_ACTION_BLOCKED`. Result: pass (owner-marked 2026-10-10)

**DRAG-19. The strip's tooltip through the library's placer (AD-92-AM).** *(Superseded by DRAG-20 (AF-RV-AM, AF-STRIP-AM): the mark order and tooltip placement below are the pre-v1.107.0 behavior; run DRAG-20 for today's.)* Unlock, hover a screen
container's strip, then its "?", its X and its settings gear → each tooltip sits 2 px to the right of
the strip (a hair closer than before), its top level with the strip's top, never at the cursor and
never covering the strip; the content is unchanged (the name in gold, the drag hint, the X's and the
gear's own lines). Drag the container near the screen's right edge → the tooltip sits to the strip's
left. Make the strip as wide as the screen will allow, or put it at a screen edge with a wide tooltip,
so there is no room on either side → the tooltip sits centered above the strip. Attach a container
under a parent that holds auras (in a dungeon, where aura geometry is secret) and hover its strip, its
"?" and its X → the tooltip SHOWS every time, with its usual lines, beside the PARENT container (the
nearest container up the chain whose position still reads, normally the chain's screen container):
2 px right of it, or left of it near the screen's right edge, its top level with that container's
top. It is NOT beside the cursor and does not follow it. Chain two containers under the parent the
same way and hover the last one's strip → the same spot, beside the chain's first readable container.
Attach a container to a named frame (Frame mode, e.g. `PlayerFrame`) under a parent holding auras
→ hovering its strip shows the tooltip beside that frame. No Lua error ("Anchoring disallowed"
included). Retail and Forever. Result:

**DRAG-20. The strip's tooltip opens above the strip (AF-RV-AM, LibKa0s v1.107.0; the owner's ruling
of 2026-11-19). Client: Retail, then WoW Forever.** This replaces the beside placement DRAG-11, DRAG-19
and CONT-9 describe. Unlock, hover a screen container's strip, then its "?", its gear and its X → each
tooltip opens centered above the strip, a couple of px over its top edge, as the Drop Watcher window's
title marks do, never beside the strip and never at the cursor; the lines are unchanged (the name in
gold, the drag hint, the gear's and the X's own lines). Drag the container to the top of the screen
so there is no room above → the tooltip opens centered below the strip. Hover an aura in a container
→ its tooltip is where it was (the client's placement, Layout → tooltip position), not above the
strip. A strip whose position reads secret is DRAG-21's. No Lua error ("Anchoring disallowed"
included). Result: Passed (owner, 2026-11-24)

**DRAG-21. A strip whose position reads secret shows its tooltip above its container (SD-AM-99, LibKa0s
v1.108.0, LibKa0s#99; the owner's ruling R-3 of 2026-11-20). Client: Retail, then WoW Forever.** In a
dungeon (where aura geometry is secret), attach container B under a parent A that holds auras, `/am
unlock`, and hover B's strip, then its "?", its gear and its X → each tooltip shows, centered above the
nearest container up the chain whose position reads (A, or the frame A hangs from), never at the
cursor and never missing; the lines are DRAG-20's. Out of the dungeon, hover B's strip again → the
tooltip is back above B's own strip. No Lua error ("Anchoring disallowed" included). Fail: no tooltip
on a secret strip, a tooltip at the cursor, or a Lua error. Result: Passed (owner, 2026-11-24)

## Bars and Icons style, fonts

**STYLE-1. The Bars tabs.** On a bars container, rail → Bars → **[ General ][ Background & border ][
Name text ][ Time text ][ Stack text ][ Icon ][ Pandemic ]**. **General** opens on its Size subsection
(**Width**, **Height**) before Fill and Spark. Result: pass (owner-marked 2026-10-10)

**STYLE-2. A bar's icon border.** Bars → Icon → tick **Show border**, thickness 3 → a border frames
each bar's icon, and the art shrinks inside it rather than under it. Result: pass (owner-marked 2026-10-10)

**STYLE-3. No spark on a timeless aura.** Bar style → Bar → Spark → untick **Show spark on permanent
auras** → a permanent buff's full bar shows no spark (`/fstack`: its status-bar texture has no
width), and a timed buff's spark still rides its moving edge, just inside it; a spark placed wholly on
the elapsed side is clipped. In test mode the "Well Fed" placeholder loses its spark. If the permanent
bar still shows a spark, or the timed one loses it, report it. Result: pass (owner-marked 2026-10-10)

**STYLE-4. A timed bar's spark reads the same either way.** Two live timed auras of the same kind on
one bar container. Tick, then untick **Show spark on permanent auras** → a timed bar's
spark looks the same both times (color and brightness), differing only in position (centered on the
edge when ticked, just inside it when not). Repeat at a saturated **Spark color** (pure red or green)
and at a low-alpha one (about 25%) → still the same on and off. Unticked, no dark or black rectangle
around the spark and nothing sticking out above or below the bar, at the default color, the low-alpha
color and **Spark width** 32. A permanent aura's bar still shows no spark with the option off. Report
any difference, citing this check. Result: pass (owner-marked 2026-10-10)

**STYLE-5. Background opacity.** Bars → Background & border → Background reads **Background texture**
· **Background opacity** / **Background color** · **Use class color**. Drag **Background opacity**
down → the bars' background fades while the fill stays as it was. Result: pass (owner-marked 2026-10-10)

**STYLE-6. The fill by dispel type.** A bar container showing debuffs, Bar style → Bar → **Color by**
dispel type → each bar's fill takes its type's General → Dispel colors color; a debuff with no type
keeps the bar color. Set it back to one color → the fill returns to the bar color at once. Enter combat
with the aura still up → the fill keeps the bar color. In test mode on a debuff container → each
placeholder takes its type's color, Mortal Wounds the bar color; change the Poison swatch → the Deadly
Poison bar recolors while test mode is on. On a buff container only Bloodlust is Magic-colored. Result: pass (owner-marked 2026-10-10)

**STYLE-7. The background by dispel type.** Bars → Background & border → Color by **Dispel type** on
a target-debuff bar container → a Magic debuff's background is blue, a Curse's purple; a typeless
debuff and an Enrage-type buff keep the background's own color. The same in test mode. Color by Static
→ the background color alone, including on bar slots that had shown a dispel tint a moment before and
on the next auras to reuse them. Back on Dispel type, Background opacity 20% (and separately the
background color's own alpha 50%) → a typed and a typeless debuff's background both go see-through,
and the fill likewise at 20% Bar opacity. Then in combat, on debuffs applied after the pull → the
background keeps its 20%. A background that turns opaque in combat only means the engine refused the
region alpha: report it. Result: pass (owner-marked 2026-10-10)

**STYLE-8. Typeless debuffs.** Out of combat, target a dummy carrying a Paladin's Judgment and
Consecration and run the three `/run` lines in `docs/midnight-quirks.md` → "Many debuffs carry no
dispel type"; copy the output there. On a bar container colored by dispel type, say whether those
debuffs' background is dark (typeless) or blue (the engine reports a type; the probe's `dispelName`
column says which). The Bars **Color by** tooltips and General → Dispel colors say buffs and many
debuffs have no dispel type, naming class debuffs such as Judgment or Consecration. Result: pass (owner-marked 2026-10-10)

**STYLE-9. The Dispel colors tab.** General → **Dispel colors** → above the five swatches (no None
swatch), "One color per dispel type, shared by every container:" on its own line, then four lines
each opening with "- ": where the colors are read (bars by dispel type, and a text line's dispel
type word, backdrop or edge, ending "(Text style > Text)"), that buffs and many debuffs have no dispel
type, class debuffs such as Judgment or Consecration included, how those look, and that an icon's
dispel border keeps Blizzard's own colors. A hairline gap between the bullets, none sharing a line,
nothing cut off or scrolling sideways. Set Magic to pure red → a bar container colored by dispel
type shows a Magic debuff's fill red, while an icon container's Magic dispel border stays Blizzard's
blue. Each swatch's tooltip says it colors a bar's fill or background and a text line's dispel type
word, backdrop or edge, and that an icon's dispel border keeps Blizzard's own colors. Result: pass (owner-marked 2026-10-10)

**STYLE-10. The Icons tabs and the countdown.** Rail → Icons → **[ Size ][ Border ][ Cooldown ][ Time
text ][ Stack text ][ Pandemic ]**. On Cooldown tick **Blizzard countdown numbers** → on a timed aura
the countdown and the time text read the same whole second throughout, in each time format (both round
up: 12.7 s reads 13). Past 90 s the Blizzard format reads minutes, as the game's own buff text does.
If the two still disagree by a second, report it. Result: pass (owner-marked 2026-10-10)

**STYLE-11. The icon border color.** On an icon container showing a buff, Icons → Border → color
bright red, thickness 2 → every icon's border turns red at once. If a border does not change, `/fstack`
over that icon and report the frame it names. Result: pass (owner-marked 2026-10-10)

**STYLE-12. The dispel border's shape.** On an icon debuff container with a Solid 1 px black border,
Icons → Border → **Color the border by dispel type** on → each typed debuff shows a square edge in
Blizzard's type color exactly where its neighbors show black: no beveled corners, nothing in the icon
spacing; a typeless debuff and every buff keep yours. Thickness 4, then 8 → the colored edge always
matches the black edge's thickness. **Show border** off (or style None) → the typed icons still show a
1 px colored edge. A non-Solid border style → the colored edge is flat strips at the border's
thickness; report whether that looks acceptable. In test mode → Shadow Word: Pain (Magic), Hex
(Curse), Frost Fever (Disease), Deadly Poison (Poison) and Rupture (Bleed, if the client gives it a
color) show it, Mortal Wounds none; turn it off → every one goes at once. An icon buff container never
shows one, Bloodlust included. Record the color Blizzard gives a Bleed. Result: pass (owner-marked 2026-10-10)

**STYLE-13. Placeholder time text.** `/am test` on a bar container and switch Time text →
**Countdown** between Blizzard, short and detailed → the placeholders' time text follows and reads as
a live aura's does in that format. Tick Pandemic → **Recolor the time in the pandemic window** → the
*Shield Wall* placeholder (4 s left) takes the pandemic-window time color. Result: pass (owner-marked 2026-10-10)

**STYLE-14. Justify on bars and icons.** Bars → Name text → **Justify** Right → the name moves to the
right end of its box and stops short of the time text. Bars → Time text, name shown, **Justify** Left,
then Right → the time moves across a box as wide as its format's longest string ("59m"; "23h 59m" in
the detailed format), and the name stops short of that box. Icons → Time text Left, then Right → the
time moves across the icon's width. Result: pass (owner-marked 2026-10-10)

**STYLE-15. A 59-minute buff on a bar.** A 59-minute Power Word: Fortitude on a default bar reads `59
m` in full, not `59...`, and still does with the time text's X offset at -15. Result: pass (owner-marked 2026-10-10)

**STYLE-16. The Pandemic tab.** Bars and Icons each end with a **Pandemic** tab; Text has one between
Icon and Animation. On Bars and Icons it holds **Time color** (Recolor the time in the pandemic window,
Pandemic window (seconds left), Pandemic-window time color) and **Highlight** (Highlight the pandemic
window, Pandemic-window highlight color). On Text, Time color with those three and Blink in the
pandemic window, and the gray "The pandemic window needs a duration token, such as $remainingduration$,
in the template." under them on a template without one; Text → Animation holds the Loop rows alone.
No tooltip says "running out" or "refresh window", and `/am list` names the same paths as before.
Values set on a build that still had the Highlights tab are kept (a pandemic window of 8 still reads
8). Result: pass (owner-marked 2026-10-10)

**STYLE-17. An icon border through the pandemic settings.** An Icons container with auras up, Icons →
Border → Show border on (Solid, 2). Out of combat, change Icons → Pandemic one row at a time
(Highlight off and on, the highlight color, Recolor the time, the window's seconds) → no Lua error
(none naming `Backdrop.lua`), the border keeps drawing, and an aura in its pandemic window still
highlights and recolors its time. Repeat with the border off → the same. Result: pass (owner-marked 2026-10-10)

**STYLE-18. A bar's borders.** A bar container with Background & border → Show border on, and Icon →
Show border on. Change the bar's Width, then its Pandemic rows → both borders keep drawing at their
thickness and color, no Lua error, and the pandemic highlight still shows. Result: pass (owner-marked 2026-10-10)

**STYLE-19. A border style other than Solid.** On a bars, an icons and a Text container, pick another
Border style (a media pack's edge, or "Blizzard Tooltip") → no Lua error; test mode draws it at once,
while buttons already on screen keep their old look until `/reload`, then draw it. Change its color →
the live buttons recolor at once. Hover Border style → the tooltip says Solid redraws at once and any
other texture after a `/reload`. Back to Solid → the strips draw at once, with no texture edge left
under them. Result: pass (owner-marked 2026-10-10)

STYLE-20 to STYLE-30 check the font primer (`modules/FontPrimer.lua`), which draws every container
font once on a shown frame before any container text uses it. First untick **Use the skin's font** on
every container's text (since AM-03 it is ticked by default and the face picker is dimmed), then set
every container's text fonts to **Ka0s Prototype** (Bars name, time and stacks; Icons time and stacks; the Text line; the name
label), and disable any other addon that draws that font first. Between an aura appearing and the
check, do not lock, unlock, toggle test mode or change a setting: each rewrites every name and would
hide a blank.

**STYLE-20. A cold cache at login.** Quit the client, rename `World of Warcraft\_retail_\Cache` to
`Cache.old`, start it and log in with several of your own buffs up (a long class buff, a food or flask
buff) and a dummy nearby. Do not `/reload` or touch any setting → every bar, icon and Text line present
at login shows its text (name, time and stacks) from the moment it appears. Result: pass (owner-marked 2026-10-10)

**STYLE-21. New auras after login.** Straight after STYLE-20, out of combat, cast spells not yet cast
this session that put a buff on you and a debuff on the dummy → each new bar, icon and Text line shows
its text from the moment it appears. Result: pass (owner-marked 2026-10-10)

**STYLE-22. New auras in combat.** In the same session, attack the dummy and cast the rest of your
rotation → no bar, icon or Text line is ever blank, in combat or after it. Result: pass (owner-marked 2026-10-10)

**STYLE-23. A font change.** Out of combat, buffs up in a bars container, change its Bars → Name text
font to one no container has used this session (**Ka0s Kait**, or a new size of Ka0s Prototype) → the
names redraw in it, and any that go blank come back within about 1 s with nothing touched. Result: pass (owner-marked 2026-10-10)

**STYLE-24. A reload with auras up.** With auras up in every container, `/reload` → after the loading
screen every container's text shows; any blank at first fills in within about 2 s. Result: pass (owner-marked 2026-10-10)

**STYLE-25. The primed fonts in diagnostics.** `/am diagnostics` → the header has one `[Diag] fonts
primed: N [...] refresh=idle` line, N at least 1, listing `Ka0s Prototype.ttf` with each size and
outline your containers use (and `Ka0s Kait.ttf` after STYLE-23), and no Friz Quadrata entry. Result: pass (owner-marked 2026-10-10)

**STYLE-26. The primer's debug line.** `/am debug on`, open the console, change a container's font
size to one not used yet → one `[Fonts] primed 1 new font(s)` line. Change a setting that is not a
font (a bar height) → no new `[Fonts]` line. Result: pass (owner-marked 2026-10-10)

**STYLE-27. While disabled.** `/am disable`, wait a few seconds, `/am diagnostics` → the report still
prints the `fonts primed:` line, with the same list and `refresh=idle`. `/am enable` → every container
comes back with its text showing, none blank. Result: pass (owner-marked 2026-10-10)

**STYLE-28. Labels and literal text.** Turn on one container's name label and give a Text container a
template with literal text between tokens (`$spellname$ - $stacks$`), both in Ka0s Prototype, then
`/reload` with auras up → the label and the literal text show from the start, or fill in within about
2 s. Out of combat, turn on test mode and change the label font and a Bars name font to a size not
used yet → the label and the placeholder names and stack counts show in it, or fill in within about
1 s. Result: pass (owner-marked 2026-10-10)

**STYLE-29. The loading-screen gap.** Quit the client, delete `World of Warcraft\_retail_\Cache`, start
it and log in with permanent buffs up (a long class buff, an aura or a flask) in containers on Ka0s
Prototype. Do not `/reload` or touch any setting → every name present at login draws within about 2 s
after the loading screen ends and stays drawn. `/am diagnostics` right after the loading screen may
read `refresh=armed-world`, and a few seconds later `refresh=idle`; its `loading screen:` line gives
both times and the gap (record the gap here; `ended -` is a failure). Zone (a portal or an instance) →
nothing blanks after that loading screen either. Result: pass (owner-marked 2026-10-10)

**STYLE-30. Every font primed after a cold start.** Quit the client, delete the Cache folder, start it
and log in on a character whose containers use Ka0s Prototype (and Ka0s Kait, if any does). Do not
`/reload` or touch any setting. A few seconds after the loading screen, `/am diagnostics` → the
`fonts primed:` line lists every Ka0s font in use with each size and outline (every Ka0s Prototype
triple, not only Ka0s Kait), and ends `refused=0`. Result: pass (owner-marked 2026-10-10)

**STYLE-31. Borders after the file split (FX-AM-SIZE).** The element border moved to its own file,
`modules/Style_Border.lua`, with no change meant. Fully exit and restart the client. With a bars, an
icons and a Text container showing live auras, turn each border on in Solid, change its size and
color → it follows at once. Pick a style other than Solid → it shows on the next rebuild or `/reload`,
as the tooltip says. `/am unlock` → the outlines and drag strips draw as before; hover a debuff with a
dispel color → its strips still tint. Fail: a missing border, a border that stops following its
settings, or a Lua error naming `Style_Border.lua`. Result:

**STYLE-32. The pandemic wash on a placeholder (TS-3 of `docs/test-sim/2026-12-09/`). Client: Retail,
then WoW Forever.** With a bars container and an icons container on your buffs, and a debuff one of
each, tick Pandemic → **Highlight the pandemic window** on each and pick a bright highlight color.
`/am test` → on each, the running-out placeholder (Shield Wall on the buffs, Rupture on the debuffs,
Flametongue Weapon on an enchants-only container) carries the wash in the picked color and no other
placeholder does. Change the color → the wash follows. Untick the option → the wash goes. Fail: no
wash, a wash on another placeholder, a wash left after unticking, or a Lua error. Result: pass (owner-marked 2026-12-10)

**STYLE-33. The rows under Show spark and Show say what they need (LibKa0s#135 AuraMaster S-4). Client:
Retail, then WoW Forever.** A bars container, Bar style → Bar → Spark: hover *Spark width (px)*, *Spark
color* and its class color companion → each tooltip ends "Needs Show spark.". Untick **Show spark** →
Spark width dims; the color swatch stays live. Tick it → Spark width is live again. Bar style → Name
text, Time text and Stack text, and Icon style → Time text and Stack text: hover the Font block's rows
(Font, Font size, Font color, Font flags, Font shadow) → each ends "Needs Show.". Fail: a tooltip
without the tail, Spark width live while the spark is off, a dimmed swatch, or a Lua error. Result: pass (owner-marked 2026-12-16)

## Text style

TEXT checks run on a Text container on your buffs (an icon on the left, its border on) and one on the
target's debuffs, near a dummy.

**TEXT-1. The default template.** A player-buff container styled as Text → names, ` x3` stacks and ` -
12s`, all live in combat; a timeless buff shows its name only. Result: pass (owner-marked 2026-10-10)

**TEXT-2. Several durations.** Template `$spellname$ $remainingduration$ / $maxduration$
($remainingpercent$)`, Justify Left, then Right → the line reads and lines up both ways. Result: pass (owner-marked 2026-10-10)

**TEXT-3. The dispel type token.** `$spellname$[ ($dispeltype$)]` on a target-debuff Text container →
the correct type names; nothing, brackets included, on a typeless debuff. `[$dispeltype$]` on a Bleed
debuff → "Bleed"; on an Enrage-type buff → record what it reads. Result: pass (owner-marked 2026-10-10)

**TEXT-4. Loops.** Pulse, Blink and Bounce, each through a pull → no piece overlaps another while it
animates; a change made in combat starts when combat ends. Result: pass (owner-marked 2026-10-10)

**TEXT-5. The pandemic window.** Text → Pandemic → Recolor on, then Blink on → the duration run turns
the color, then blinks, in the last N seconds; the rest of the line keeps the font color. Blink on and
Recolor off → the alpha steps read as a blink, not a flicker or a smooth fade. Result: pass (owner-marked 2026-10-10)

**TEXT-6. The Icon tab.** On a new Text container (Icon position Hidden), the Icon tab shows Icon
position and a gray "Set Icon position to show the icon." and no other row, no Border heading
(rewritten by XX-67, options-ui-§22). Icon Left → the rows appear and the note goes, with no `/reload`.
Show border on at thickness 2 in red → a red border frames the icon on every line, the art inside it.
Back to Hidden and to Left → the size, gap, zoom and border keep what was set. Result:

**TEXT-37. The Loop rows follow the effect (XX-67).** Text → Animation, Effect: None → only Effect shows.
Pulse or Blink → Cycle duration (seconds) and Faded opacity. Bounce → Cycle duration (seconds) and Bounce height. Each
change redraws the tab once, no flicker, and a value set before stays when its row comes back. `/am get
container.text.animBounce` answers while the row is hidden. Fail: a dimmed row, or a Lua error. Result:

**TEXT-38. The Bar style's Icon tab (XX-67).** On a Bars container, Icon → Icon position Hidden → only
the position shows; Left or Right → the rows and the *Size and position* and *Border* headings return, values kept. Fail: a
row left drawn, or a Lua error. Result:

**TEXT-7. An icon on the right.** Icon position Right, with the border → the text starts after the
icon and its gap, and with Size to fit off a long line is cut at its box rather than drawn under the
icon. Result: pass (owner-marked 2026-10-10)

**TEXT-8. Changes keep every line.** `/am debug on`, then bare `/am debug` to open the console, with
auras showing, on the Text container with its icon on the left and its red border on: change Text →
General → **Width (px)** several times (drag, then type), then the other Text settings one after
another (font, size, template, icon size, the border) → every line keeps its text, its icon and its
border; no empty bordered squares, no `[Style] text icon failed` line in the console, no Lua error.
Rows that go blank must come with a `[Style] … failed:` line in the console and one Lua error naming
it: copy both word for word. A refused icon call costs the icon alone, the text still drawing; rows
that go empty with no such line are a defect too, so report the steps. Result: pass (owner-marked 2026-10-10)

**TEXT-9. Template refusals.** In the Template box, and with `/am set container.text.template
$spellname$ $bogus$` (no quotes) → chat prints `Invalid value for container.text.template` and,
indented, the rule that broke; the stored template does not change. Try each template rule once.
Result: pass (owner-marked 2026-10-10)

**TEXT-10. Nested clipping.** A template wider than the box, on a narrow Text container with Size to
fit off → the line is cut at the box edge, never drawn past it or under a neighboring container.
Result: pass (owner-marked 2026-10-10)

**TEXT-11. A Text button built in combat.** With a Text container up, gain a brand-new aura mid-fight
→ the new button dresses and animates like the others, with no error. Result: pass (owner-marked 2026-10-10)

**TEXT-12. Icon Left to None, live.** On an unlocked Text container showing its icon on the Left,
switch Icon position to None → the icon disappears cleanly, and none comes back on the next aura
change. Result: pass (owner-marked 2026-10-10)

**TEXT-13. A literal percent sign.** Template `$remainingduration$ % $maxduration$` → a literal `%`
between the two times, not a formatting artifact or an error. Result: pass (owner-marked 2026-10-10)

**TEXT-14. Bracketed stacks.** Template `[[[$stacks$]]]` → `[3]` (however many stacks) on a stacked
aura; nothing at all on a non-stacking aura. Result: pass (owner-marked 2026-10-10)

**TEXT-15. Center stacks the pieces.** Text → General → Justify Center, template *Centered: name over
time* → the name on one row and the time centered under it, each row centered; the container grows to
hold both, the outline and the handle following. Justify Left → one line again. Result: pass (owner-marked 2026-10-10)

**TEXT-16. Percent tokens.** Template `$spellname$ ($remainingpercent$%)` on a 30 s buff → `Name
(73%)`, a whole number, no space inside the brackets. On a buff without a duration (a mount) → record
whether it reads `( )`; `[ ($remainingpercent$%)]` shows nothing there. Run these probes and record
what each prints:

- `/run local f=C_StringUtil.CreateNumericRuleFormatter() f:SetBreakpoints({{threshold=0,format="%d%%"}}) print("["..f:FormatNumber(45.5).."]","["..f:FormatNumber(45).."]")`
  (`[]` for 45.5 and `[45%]` for 45 confirms the old rule's gap; `[45%]` twice rules it out);
- `/run local f=C_StringUtil.CreateNumericRuleFormatter() f:SetBreakpoints({{threshold=0,step=1,format="%d"}}) print("["..f:FormatNumber(45.5).."]")`
  (the current rule: `[46]` or `[45]`, never `[]`);
- `/run local s=UIParent:CreateFontString(nil,"OVERLAY","GameFontNormal") s:SetPoint("CENTER") s:SetText("") print(s:GetWidth(), s:GetStringWidth())`
  (a non-zero first number is the space seen between `(` and `)`).

Result: pass (owner-marked 2026-10-10)

**TEXT-17. The percent formatter's rounding.** `$remainingpercent$` near a round number (a buff at
99.6% remaining, ticking to 99% and 100%) → compare the live line with the Text preview's rounding
(to the nearest whole number). Report whether the live formatter rounds (99.6 → 100) or floors (99.6 →
99); a mismatch between the two is a defect. Result: pass (owner-marked 2026-10-10)

**TEXT-18. Built-in templates and the Preview.** Text → General → **Template** lists the built-ins
(Name, Name + time, …; a debuff container adds Name (type) and Name, type, time) and **Custom**. Pick
each → the read-only **Preview** under it and the live auras follow. *Centered: name over time* also
sets Justify to Center and previews `$spellname$[$remainingduration$]`, joined by " / " in the Preview
("Ignore Pain / 11s") while the live container shows the rows stacked. **Custom** → the template box
appears. Result: pass (owner-marked 2026-10-10)

**TEXT-19. The dispel type word in color.** A Text container on the target's debuffs, template Name,
type, time, Text style → Text → Dispel type → **Color the dispel type** on → a Magic debuff reads `Name
(Magic) - 12s` with only `Magic` in the Magic color from General → Dispel colors, the brackets and the
rest in the font color; a Curse in its color. Change the Magic swatch → the word follows after the
re-apply. In combat the word keeps its color as auras come and go. If the word shows raw `|cff…`
characters, report it. With a template without `$dispeltype$` the toggle is dimmed. The Dispel type
subsection (Color the dispel type, Backdrop in the dispel color, Backdrop opacity, Edge in the dispel
color, Edge thickness) sits on the Text tab (named Font until the settings rework 2026-12-09), not on Animation; toggles set on a build
that still had them on Animation keep their values. In test mode each placeholder line shows its type
word, tinted, and Mortal Wounds shows no type and no tint. Result: pass (owner-marked 2026-10-10)

**TEXT-20. The dispel backdrop.** Same container, **Backdrop in the dispel color** on → a typed
debuff's line has a box in its type's color behind the text, the text on top and readable; a typeless
debuff has none. **Backdrop opacity** changes its strength and is dimmed while the backdrop is off.
With the icon on the left, the box covers the text area only. With Pulse or Bounce, the box moves and
fades with the line. Test mode → each typed placeholder (Shadow Word: Pain, Hex, Frost Fever, Deadly
Poison, Rupture) has a box in its type's color, and Mortal Wounds has none. Turn the backdrop off →
every box goes at once. Result: pass (owner-marked 2026-10-10)

**TEXT-21. The dispel edge.** **Edge in the dispel color** on, backdrop off → a thin outline in the
type's color around a typed debuff's text area, none on a typeless one; **Edge thickness** 1 to 4
thickens it. Both on → the edge draws over the backdrop. On a buff container, a Magic buff (Power
Word: Fortitude, Arcane Intellect) is outlined too. `/reload` and combat → nothing to fix up. Result: pass (owner-marked 2026-10-10)

**TEXT-22. A type the palette does not cover.** A Text container on the target's buffs with Color the
dispel type, Backdrop and Edge all on, on a mob with an Enrage-type buff (an enraged dungeon mob) →
the line has no tint on its type word, no backdrop box and no edge, the same as a typeless aura, and
no blank space held for them. A box or edge that shows (white, or any color): report it with the mob
and the buff's name. Result: pass (owner-marked 2026-10-10)

**TEXT-23. A stacked icon keeps one row's height.** On the Text container with Icon position Left,
Text → General → Justify Center, template *Centered: name over time* → the rows stack and center and
the container grows to hold them, but the icon keeps its configured size. Set **Icon size (px, 0 =
line height)** to 0 → the icon is one row's height (the font size), not the height of the whole stack.
Justify Left with size 0 → the icon is the box's height again. Result: pass (owner-marked 2026-10-10)

**TEXT-24. The Text template section.** Text → General → the subsection is titled **Text template**.
Under the Custom template box, **Preview** is a disabled edit box holding the rendered line in the
container's font color, a colored dispel word riding live in it when that option is on. Under it, the
cheat sheet: two headed, bulleted lists with a gap before each heading, **Tokens** (one gold `$token$`
bullet each) and **Rules** (bracket hiding, the two escapes, how they combine, text outside `[ ]`
always showing, a separator inside the brackets of the field it leads), each rule's example on its own
indented line in the token gold. The headings are bright; only the Placement notes are gray. Result: pass (owner-marked 2026-10-10)

**TEXT-25. No gap between template pieces.** A target-debuff Text container, Justify Left, template
`$spellname$-$stacks$-$dispeltype$-$remainingduration$-$maxduration$-$elapsedduration$-$remainingpercent$-$elapsedpercent$`,
on a typed debuff with stacks → `Fire Breath-3-Magic-6 s-…` with no space either side of any `-`
between two non-empty fields. Justify Right → the same, laid from the right. An empty field (one stack,
no type) still leaves its `-` and a small gap; rewritten as `$spellname$[-$stacks$][-$dispeltype$]...`
the empty field's separator goes with it. A gap between two non-empty fields is a defect: report the
font, size and flags. Result: pass (owner-marked 2026-10-10)

**TEXT-26. The Justify note.** Text → General → Placement: a gray note under Justify and Vertical
justify, above the offsets, on Left, Center and Right alike. It says Center centers a one-piece
template only and stacks several fields in rows (text outside `[ ]` not drawn, the box growing, rows
kept when a field is empty, an icon at size 0 one row tall), and that aura text is secret so its width
cannot be measured. Each claim holds on a live container. Result: pass (owner-marked 2026-10-10)

**TEXT-27. Size to fit starts ticked.** A new profile's *Player cooldowns* starter has **Size to fit**
ticked, and so does a container made in an existing profile and set to Text. Tick it on a container
that had it off → the box resizes at once and the handle and outline follow; Width and Height gray
out with the note under them, and their tooltips say why. Result: pass (owner-marked 2026-10-10)

**TEXT-28. Size to fit follows the content.** With it on, change the font size, the template, the
countdown format, Icon Left with size 24, and Justify Center with a three-field template → each
resizes the box. Icon size 0 with Bounce → neither the icon nor the text is cut at the right; at
Vertical justify Middle or Bottom the bounce is not cut at the top (at Top it rises above the box,
uncut). A long-lived aura (hours or days) shows its whole time string. Result: pass (owner-marked 2026-10-10)

**TEXT-29. Size to fit and a long live name.** A `$spellname$` template, live, Size to fit on: gain
Guardian of Ancient Kings (or a buff whose name is longer than every sample) → the whole name draws,
past the box's edge if need be, from the justify point: Left runs right, Right runs left, Center both
ways, in and out of combat. Two such auras at once → neither is cut. Untick Size to fit (a narrow
Width) → cut at the box again; tick it → whole again, no `/reload`. `/am test` on and off with the
buff up → the samples, then the whole live name. In combat, gain and lose auras → no error and the
size does not change; untick Size to fit out of combat, then in combat `/am set
container.text.autoSize true` (the page itself is locked in combat) → it applies after combat. With a SharedMedia font, log in → at worst one
apply at the stored size, then sized to fit. Result: pass (owner-marked 2026-10-10)

**TEXT-30. The Glow rows.** Text style → Text: a **Glow** subgroup under Font, above Countdown and Dispel
type, with Glow behind the text, Glow color and its class-color box, Intensity, Thickness (px),
Offset X and Offset Y, and no other row. Glow behind the text is unticked on a new container and on
one saved by an older build, and nothing is drawn behind its text. While it is unticked every row but
the color pair is grayed out; tick it → they light up. The toggle's tooltip says the glow adds to the
outline and shadow and the icon and the box get none. Result: pass (owner-marked 2026-10-16)

**TEXT-31. The glow hugs each letter.** #4 *Player cooldowns* with a live aura, Font Outline on and
Shadow ticked: tick Glow behind the text → a black glow about 2 px wide, at full strength and
shifted 1 px right and 1 px down (the defaults since 2026-11-14), hugs each letter, under the letters, with no box around the line; the
black outline and the shadow still draw on the letters.
Font size 36 → the glow is even all the way round, the corners of each letter included. Icon position
Left, then Right → the glow never draws over the icon's art. Dispel type → Backdrop on with a Magic
buff → the backdrop tints over the glow. Justify Left, Right, and Center on a one-field template →
the glow follows the letters each time. Center on the default template
(`$spellname$[ x$stacks$][ - $remainingduration$]`) → the name row and the duration row glow, the
stacks row glows at 2 or more stacks and shows nothing at 1. Hover the text → the aura's tooltip;
right-click a buff → it is canceled. `/am diagnostics` → this container's `[Cont]` line reads
`twins=4`; untick the glow → `twins=0`. Result: pass (owner-marked 2026-10-16)

**TEXT-32. The glow's settings.** With it on, each applies at once, with no `/reload`: Glow color →
the new color; its class-color box → your class color; Intensity 5% → faint, 100% → full; Thickness
1 → a thin rim, 6 → a wide glow; Offset X 10 and Offset Y -10 → the glow moves off the text and the
text stays put. Unlock and drag the container → the glow moves with it. `/am set
container.text.glowThickness 3` → the panel row follows. The Text section's **Defaults** → the glow is
off again. Result: pass (owner-marked 2026-10-16)

**TEXT-33. The glow and the box.** Size to fit on → the glow draws in full, past the box. Untick it,
with a Width wider than the line and a Height of about one font line → the text draws whole, and the
glow is trimmed unevenly: above the line the up and up-right glow stays whole and only the up-left
point is cut; below it the down-right glow stays whole and the down and down-left points are cut, by
up to twice the Thickness (`docs/known-limitations.md`). Set a Width narrower than the line → the text and
the glow are both cut at the box's side edges; at an edge the preview's glow may show less of a copy
pushed past it, and more of the far side, than the live glow (`docs/known-limitations.md`).
`/am test` → the placeholders draw the same glow as the live line, and so does the preview in the
panel. Result: pass (owner-marked 2026-10-16)

**TEXT-34. The glow in combat.** Glow on, a target-debuff Text container, at a training dummy: apply
and refresh debuffs, let stacks rise and fall and durations run out → the gold stays under the right
aura's name and time as auras come and go and the text grows and shrinks, with no Lua error and no
drop in framerate. A timeless aura (a food buff) on a template with a duration → no glow where the
empty duration sits. Pandemic → Pandemic-window time color with Blink, an aura in its last seconds →
the time turns color and blinks on the text, and its glow stays the glow color and stays lit: in the
blink's off phase a glow-colored ghost of the digits shows where the time was (expected, the twins
don't blink; `docs/known-limitations.md`). Animation Pulse, then
Bounce → the glow fades and moves with the text, at most a few frames apart. On *Player buffs* with
the glow on, in combat → hover still shows the tooltip and right-click still cancels a buff. In
combat, `/am set container.text.glow false` (the page itself is locked in combat) → nothing changes
until combat ends, then the glow goes. Result: pass (owner-marked 2026-10-16)

**TEXT-35. The glow stays under the text at any frame level.** Glow on, Icon position Left, Layout →
Frame level 1, then 5 → the glow stays under the icon and under the text both times. Then, glow still
on and without a `/reload`, Frame level 20 → the glow still stays under the text and the icon. Then
run it again with the holders' fixed flag, which the addon does not set: Frame level 5, `/reload`,
and this line, which calls `SetFixedFrameLevel(true)` on every twin's holder until the next
`/reload`:
`/run for _,i in pairs(LibStub("AceAddon-3.0"):GetAddon("AuraMaster").ContainerManager.instances)do for _,h in ipairs(i.holders or{})do h:SetFixedFrameLevel(true)end end`
→ Frame level 20, then 1, with no `/reload` → the glow stays under the text and the icon both times.
Record both outcomes, without and with the flag, in `docs/midnight-quirks.md` → *A glyph glow needs
twin engines* (Probed). Result: pass (owner-marked 2026-10-16)

**TEXT-36. The glow on a long line.** Glow on, Font Outline on, Justify Left, a three-field template
(`$spellname$ - $stacks$ - $remainingduration$`) on an aura with stacks → the glow on the last
piece is centered on its letters, as it is on the first, and has not slid left or right of them.
Record any drift in `docs/known-limitations.md`. Result: pass (owner-marked 2026-10-16)

**TEXT-39. The glow rows say what they need (LibKa0s#135 AuraMaster S-4). Client: Retail, then WoW
Forever.** A text container, Text style → Glow: hover *Glow color* and its class color companion,
*Intensity*, *Thickness (px)*, *X offset* and *Y offset* → each tooltip ends "Needs Glow behind the
text.". Untick **Glow behind the text** → Intensity, Thickness and the two offsets dim, as before.
Fail: a tooltip without the tail, or a Lua error. Result: pass (owner-marked 2026-12-16)

## Frame layering

The layers table (`NS.Constants.LAYERS`, docs/appearance.md → *Frame layering*) gave several
frames a level or strata of their own on 2026-10-24 (item 030). These checks look at what changed on
screen. Each one also expects no Lua error.

**LAYER-1. A bar's border draws over its fill.** Starter #1 (bars), Bar style → Bar → Border on, style Solid,
size 2, a bright color. Try three bar textures, the default included → on a full bar the border shows
on all four sides, over the fill, never under it. The icon's border, if on, does the same. On an
icon container (#2), with the border and the dispel colors on: the swipe sits under the border, the
dispel edge sits over the border, and the countdown and stacks sit over both, as before. Result: pass (owner-marked 2026-10-24)

**LAYER-2. The unlocked outline draws over the auras.** Unlock (`/am unlock`) with a container
showing live auras, then `/am test` → the thin white outline is visible over the live buttons and over
the placeholders where they meet it. The strip still draws over the outline. Result: pass (owner-marked 2026-10-24)

**LAYER-3. A nudged name label draws over the block.** Layout → Label on, then set its Y offset so the
label sits over the first aura → the name reads on top of the aura, and under the strip while
unlocked. Result: pass (owner-marked 2026-10-24)

**LAYER-4. The snap highlight shows over a Dialog container.** Set a container to Layout → Frame →
Strata **Dialog**, unlock, and drag another container next to it → the green dots, the line and the
repainted strip edge all show over the Dialog container. Hover a strip mid-drag, or hover any frame
with a tooltip just after the drop → the tooltip draws over the highlight. Put the strata back to
Medium. Result: pass (owner-marked 2026-10-24)

**LAYER-5. The strip stays solid at low opacity.** Set a container's Layout → Opacity to 10% (or the
General page's Master alpha to 10%) and unlock → the auras fade, and the strip, its ? mark and its
X mark stay fully opaque and can be grabbed. Put the opacity back. Result: pass (owner-marked 2026-10-24)

**LAYER-6. The Strata row's tooltip.** Hover Layout → Frame → Strata → the tooltip explains the layers
(Background and Low under most of the interface, Medium the default, High over other windows, the same
layer as the Settings window). It then warns that Dialog and above also cover confirmation dialogs, the
debug console and the Settings window. The choices are still Background, Low, Medium, High and Dialog.
Result: pass (owner-marked 2026-10-24)

## Settings layout (item 020)

Item 020 (2026-10-24) moved, regrouped and relabeled settings rows and changed no stored setting.
Older checks in this file name the layout they were written against; read their paths through this
map: General → Display is **General → Blizzard frames**; Filters → Sorting is **Filters → General →
Order and cap**; the Situations tab's *Where spell lists don't apply* is at the **top of Filters →
Categories**, and its *Unit type* heading is **Which units**; Layout → Frame is **Layout → Scale and
strata**; Layout → Anchor and Layout → Growth are one tab, **Layout → Position and growth** (Growth a
subsection); the rail's Bar / Icon / Text are **Bar style / Icon style / Text style**; Icons → Size and
Icons → Cooldown are **Icon style → General**; Text → Font → Countdown → Time format is **Text style →
General → Text template**. Labels: *Max duration* → *Maximum duration (seconds, 0 = no limit)*, *Max
auras per group* → *Maximum auras per group*, *Strata* → *Frame strata*, *Scale* / *Opacity* →
*Container scale* / *Container opacity*, *Point* / *Relative point* / *X* / *Y* (Screen) → *This
container anchor point* / *Screen anchor point* / *X position* / *Y position*, *Enabled* → *Enable
this container*, *Duplicate* / *Delete* → *Duplicate container* / *Delete container…*, Placement's
*Anchor* → *Anchor point*, Glow's *Offset X* / *Offset Y* → *X offset* / *Y offset*.

The settings rework of 2026-12-09 (`docs/settings-rework/2026-12-09/`) moved rows again and changed
no stored setting. Read older paths through this map too: General → Blizzard frames is **General →
Master controls** (the last line before the resets); Bar style → General is **Bar style → Bar**, and
Bar style → Background and border is **Bar style → Bar** (its *Background* and *Border* subsections);
the Icon tabs' *Icon* and *Icon border* headings are **Size and position** and **Border**; Text style →
Font is **Text style → Text**; Icon style → Border has no heading of its own; Layout → Label's
Justify and offsets are under **Placement**, after the font block; Containers → General's *What it
shows, and how* is **Name and what it shows**, with Name under it.

Start each from a fresh profile's starter set, note a few values you change on each page, and
`/reload` at the end of each check.

**SETLAYOUT-1. The General page.** General → the strip reads **[ Master controls ][ Presets ][ Spell
categories ][ Dispel colors ][ Skin ]**, sentence case. Master controls closes with Hide Blizzard buffs |
Hide Blizzard debuffs on a line of their own, after Test mode and before Reset position | Reset all
settings, with no heading over them; each still hides its Blizzard frame out of combat. Master controls
reads Master opacity beside Master scale. `/reload` → both Hide rows and every Master row keep what you
set. (Amended by AM-05, 2026-10-29: the strip ends with AM-01's **Skin** tab. Rewritten by the settings
rework 2026-12-09: the Blizzard frames tab folded into Master controls.) Result: pass (owner-marked 2026-12-10)

**SETLAYOUT-2. Containers → General (rail).** The rail reads General · Filters · Layout · **Bar
style** (Icon style on #2, Text style on #4). The General tab reads **Enable this container** alone,
then *Name and what it shows* (Name | Unit / Aura type | Style), then **Duplicate container** | **Delete container…** (Delete on the
right; it still asks first). Hover the page's **Defaults** → "Restore every tab of the entry selected
on the left, for the container in the band, to its defaults. On General: Enable this container, Unit,
Aura type and Style; its name is kept." With two containers, What to copy offers **Layout: scale,
strata and growth**, and copying it moves Scale, Strata and Growth only, never the position. Hover
Style → "...Each has its own style section on this page's rail." Hover a container's strip X → it
names Enable this container. `/reload` → nothing changed. (Rewritten by the settings rework
2026-12-09: Name moved under the heading, renamed from *What it shows, and how*.) Result: pass (owner-marked 2026-12-10)

**SETLAYOUT-3. Containers → Filters.** The strip reads **[ General ][ Categories ][ Overrides ][
Situations ]**. General: *What to show* (Cast by | Duration / **Maximum duration (seconds, 0 = no
limit)** | Preset), then *Order and cap* (Sort by | Direction / **Maximum auras per group (0 = no
limit)**), then one paragraph about engine groups, then *Filter priority logic*. Hover Sort
by, Direction and Maximum auras per group → one sentence each, ending "see the note below". On #3
(target debuffs): Categories opens with **Where spell lists don't apply** (the unit line, On NPCs |
On players, the honor line), then Blizzard categories, Spell categories, Dispel types, Who cast it;
the Spell categories NOTE ends "(see above)", Overrides' NOTE ends "(see Categories)", and the orange
warning above every tab ends "Where spell lists don't apply, at the top of the Categories tab, picks
what draws there." Situations opens with **Which units** (Unit type | Reaction), then Show in. Set
On NPCs to *Only my Blizzard categories*, change Sort by and Maximum auras, `/reload` → all kept, and
the container draws as before. Result: pass (owner-marked 2026-10-24)

**SETLAYOUT-4. Containers → Layout.** The strip reads **[ Scale and strata ][ Position and growth ][
Mouse ][ Label ]**. Scale and strata: **Container scale** | **Container opacity** / **Frame strata** |
Frame level; hover Container scale → "...Multiplied by Master scale on the General page > Master
controls.", Container opacity the same with Master opacity. Position and growth on a screen container:
**Screen anchor point** | **This container anchor point** / **X position** | **Y position**, then
*Growth* (Fill ... Line spacing). On a container attached to another, *Growth* opens with the gold
"Fill and growth follow ..." line under its heading. Attach one to a named frame with a bottom anchor
point and Grow vertically Down → the gray hint above *Growth* opens "This container anchor point is
..." and ends "Set Grow vertically to Up below instead."; set Grow vertically to Up → the hint goes at
once. Hover a follower's strip → "...Change the anchor points on Layout > Position and growth." Mouse:
Click-through first, then *Tooltips* (Show tooltips | Tooltips in combat / Tooltip position), then
*Clicks* (Right-click to cancel). `/am list` → [layout] lists the screen point rows in the new order
with the same values. `/reload` → every value kept, every container where it was. Result: pass (owner-marked 2026-10-24)

**SETLAYOUT-5. Bar style.** On #1 the strip reads **Bar** · Name text · Time text · Stack text · Icon ·
Pandemic, six tabs. Bar reads *Size*, *Fill*, *Background*, *Border*, then *Spark*, the Spark rows last.
Icon reads *Size and position* (Icon position | Icon size / Icon spacing | Icon zoom), then *Border*. Each
text tab opens with **Show** alone on its line and no heading over it, then *Font*, then *Placement*
(Justify | **Anchor point** / X offset | Y offset). Change Width, Background opacity and Spark width,
untick Show on Name text → the names go; `/reload` → all kept. (Rewritten by the settings rework
2026-12-09: Background and border folded into the first tab, renamed Bar.) Result: pass (owner-marked 2026-12-10)

**SETLAYOUT-6. Icon style.** On #2 the strip reads **General** · Border · Time text · Stack text ·
Pandemic. General holds *Size* (Width | Height / Icon zoom) then *Cooldown* (the five swipe rows);
hover **Blizzard countdown numbers** → it ends "Needs Show cooldown swipe." (since SETLAYOUT-17 it also dims while the swipe is off).
Time text and Stack text open on Show, as on Bar style, with Placement's **Anchor point**. Change a
Size and a Cooldown row, `/reload` → kept. Result: pass (owner-marked 2026-10-24)

**SETLAYOUT-7. Text style.** On #4 General reads *Size* (+ the fit note), *Text template* (Template,
Custom template when Custom, **Time format**, Preview), *Placement* (+ its notes), then *Template
reference* (Tokens, Rules) last. Change Time format → the Preview's time changes under it. Text (named
Font until the settings rework 2026-12-09) holds Font, *Glow* (with **X offset** | **Y offset**) and *Dispel type*, and no Countdown. `/reload` → Time
format and the glow offsets kept. Result: pass (owner-marked 2026-10-24)

**SETLAYOUT-8. Nothing lost.** With the values changed in SETLAYOUT-1 to 7 still set, `/reload`, then
`/am list` → every value reads as you left it, on the same paths. Each page's **Defaults** restores its
own rows (Time format with Text style's, the Order and cap rows with Filters') and nothing else. No
Lua error on any page. Result: pass (owner-marked 2026-10-24)

**SETLAYOUT-9. The confirm buttons end in an ellipsis.** Containers → General (rail) → the button
reads **Delete container…**. General → Spell categories, pick a category you made → **Delete this
category…**; with a saved category Aura Master cannot read, **Forget unreadable categories…**. In each
the trailing … draws as one ellipsis glyph in your font, not a box or three dots squeezed together, and
each button still asks first. (Owner call of 2026-10-24 widening T-1; run bundle id SM-AM-OC1.) Result: pass (owner-marked 2026-10-24)

**SETLAYOUT-10. The rest of the settings rework (2026-12-09).** Containers → Layout → **Label**: Show
name label alone with no heading, then *Font*, then *Placement* (Justify | X offset / Y offset); untick
Show name label → Justify and the offsets gray out. Icon style (#2) → **Border**: Show border, Border
style and the rest down to Color the border by dispel type, with no heading over them. Text style (#4)
→ the strip reads General · **Text** · Icon · Pandemic · Animation; Text reads *Font*, *Glow*, *Dispel
type*; Icon reads *Size and position*, then *Border* (with Icon position Left). General → **Dispel
colors** → the first bullet ends "(Text style > Text)". On a new profile the first-run picker's footer
reads "Change it later on the General page > Presets." on one line, nothing cut off. Change a Label
Placement row, `/reload` → kept. Result: pass (owner-marked 2026-12-10)

**SETLAYOUT-11. Every row says its default (settings review D-4). Client: Retail, then WoW Forever.**
Hover any few rows on General → Master controls and Spell categories and on each Containers section →
each tooltip ends with its default, in the row's own words: Bar style → Bar → **Height (px)** "Default:
18 px.", Layout → Scale and strata → **Frame strata** "Default: Medium.", General → Spell categories →
**Main hand** "Default: on.". Layout → **Container scale** reads "Default: 1." and then "Multiplied by
Master scale…". Color swatches, **Name** and **Frame name** say none. Change a row → its tooltip still
gives the default, not the value you set. Result:

**SETLAYOUT-12. Use the skin's color says what wins (settings review D-5). Client: Retail, then WoW Forever.**
Bar style → Bar: hover **Use the skin's color** under Fill, Background and Border → each names its own surface
and swatch ("Draw this bar's fill…", "…background…", "Draw this border…") and says Use class color comes first.
Tick it with **Use class color** also ticked → the class color draws. Text style → Text: **Use the skin's
shadow** reads "Draw this text with the skin's shadow…". Result:

**SETLAYOUT-13. A text's rows gray with its Show (settings review D-6). Client: Retail, then WoW Forever.** Bar
style → Name text: untick **Show** → every row under it grays but the **Font color** swatch; hover X offset →
it ends "Needs Show." Tick it again → they come back, and **Font** stays gray while **Use the skin's font** is
on. The same on Time text (**Time format** too) and Stack text, and on Icon style's two text tabs. Result:

**SETLAYOUT-14. Layout's Mouse and Label rows (settings review D-7). Client: Retail, then WoW Forever.** Layout
→ Mouse: untick **Show tooltips** → Tooltips in combat and Tooltip position gray. Tick **Click-through** → all
four rows under it gray and no tooltip shows on the container; untick both back → live again, and tooltips
return. Hover each row → the words fit the tooltip and match what happens. Label with Show name label off →
Justify and both offsets are gray and end "Needs Show name label." Result:

**SETLAYOUT-15. Bar and icon names (settings review D-8, D-9). Client: Retail, then WoW Forever.** Bar style →
Bar: **Show spark on permanent auras** is on one line, not cut off, and grays while **Show spark** is off. Icon
position Left → **Icon size (px, 0 = bar height)**, **Icon spacing (px)** and **Icon zoom** read in full; size 0
draws the icon as tall as the bar, and a higher zoom cuts more off its edges. Text style → Icon the same, with
"0 = line height". Result:

**SETLAYOUT-16. The Pandemic tabs (settings review D-10). Client: Retail, then WoW Forever.** Bar style and Icon
style → Pandemic: untick **Recolor the time in the pandemic window** → **Pandemic window (seconds left)** grays
and both swatches stay live. Text style → Pandemic: the window grays only with **Recolor…** and **Blink in the
pandemic window** both off; with a template that has no duration the two switches gray too. Result:

**SETLAYOUT-17. Swipe and effect names (settings review D-11). Client: Retail, then WoW Forever.** Icon style →
General: untick **Show cooldown swipe** → Reverse the swipe, Draw the swipe's edge, **Swipe opacity** and
Blizzard countdown numbers gray. Tick it → Swipe opacity at 100% shades darkest. Text style → Animation,
Effect Pulse → **Cycle duration (seconds)** and **Faded opacity**, reading in full. Text style → Text: Backdrop
opacity and Edge thickness (px) gray with their own switch and say so. Result:

## Skins

The skinning rollout's checks (Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items AM-01
to AM-04; each row names the items it verifies), amended for its library follow-ups
(`docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, LibKa0s v1.81.0; rows marked *follow-ups*). **Fully exit and restart the client after checking
out the branch**: the skins' font and texture files are new, and `/reload` does not see new files, so
a reload alone leaves fallback squares and blank bars. Pick skins on `/am config` → General →
**Skin**. A new profile starts with **Ignore settings panel** on, so turn it off on the Skin tab
before any check that looks at the settings pages. Every check also fails on a Lua error or a taint
warning.

**SKIN-1. The one-time reset on an upgrade, under Ka0s Default (AM-03; O2, X5).** On the previous
build, in two profiles, keep a bars container on its default bar texture and fonts, and on a second
bars container set the Name text font to **Ka0s Prototype** and the fill texture to any other
texture. Fully restart and log in on this build with the skin on **Ka0s Default** → in both profiles
every bar's fill and background wear the **Ka0s Default** bar (dim at the top, a highlight low on the
bar and a short lip) in place of Blizzard's plain bar, and every container string (bar name, time and
stacks, icon time and stacks, Text lines, the name label) reads in **Oxanium**, a
squared technical face, in place of Friz Quadrata (the pass below was recorded on LibKa0s v1.81.0; since
v1.82.0 Ka0s Default's HUD face is **Prototype**, and schema v15 then takes a block's own-face pick other
than the skin's face and Friz Quadrata back off the skin, SKIN-4 and SKIN-31). The customized container changed too: O2 puts
every player's HUD back on the skin once. Since schema v16 the colors, borders and shadow follow too
(SKIN-39), and only every size is exactly as before. On the customized container,
Bars → Name text → untick **Use the skin's font** → the names go back to Ka0s Prototype; Bars →
General → untick **Use the skin's texture** → the fill's stored texture comes back (the picks were
kept, never rewritten). `/reload` → both stay unticked (the reset ran once).
Fail: a container still on Friz Quadrata or Blizzard's bar with its companion ticked, a changed
size, a stored pick lost, or the reset running again after the reload. Result: Passed (owner, 2026-11-02)

**SKIN-2. Ka0s Default otherwise looks as before (AM-02, AM-04; X1).** On **Ka0s Default** with
Ignore settings panel off, `/am unlock` and `/am test`, then walk the settings pages → apart from the
HUD's face and bar (SKIN-1) everything keeps its colors, edges and spacing: the gold drag strip with
its gold edge, an attached container's name in the warm gray, the orange `TEST` tag on the strip,
the white outline at low opacity, the green attach and red detach marks of a drag,
the frame picker's light-blue outline and gray hint (`/am pick`), the orange plan warnings at the top
of a container's tabs, the gray notes on Layout and Text, the gold emphasis on Text, the blue **See
spells** link on Filters, and the unit, aura-type and style colors in the Container picker. The one
change is the face of a few library-drawn strings, now Oxanium (SKIN-25). Fail: any of those in a
different color. Result: pass (owner-marked 2026-10-30)

**SKIN-3. The Skin tab (AM-01).** General → the strip ends **[ Dispel colors ][ Skin ]**. Skin →
**Skin source** (*Ka0s skins* on; *EllesmereUI* disabled with a line saying why, unless EllesmereUI is
loaded and can skin this addon), a **Look** heading over nine skins three to a line, each with its
color swatches, **Font and texture** (**Font** and **Texture**, both *Skin's default (the skin's key)* in a new profile, each entry drawn in its own face or beside its own bar),
the Scope (**Ignore settings panel**, on in a new profile, and **Ignore fonts**, off), **Copy to every
Ka0s addon…** and the note that skins change every visual element. Pick **Obsidian** → no reload, the
choice moves; `/am get skin.skin` → `obsidian`; `/am set skin.skin ka0s` → Ka0s Default again, live.
(Reopened by AM-F01: the two pickers are LibKa0s v1.83.0's previewing rows.) Result: Owner reported pass, 2026-10-31

**SKIN-4. Each skin on the HUD, live (AM-03).** With a bars, an icons and a Text container showing
live auras, plus `/am test`, pick each skin in turn: Obsidian, Azeroth, Glass, High Contrast, Ember,
WoW Default, WoW Midnight, WoW Forever, then Ka0s Default → with **no reload** every bar's fill and
background take the skin's own texture (Obsidian Ka0s Matte, Azeroth Ka0s Parchment, Glass Ka0s Glass
Bar, High Contrast Ka0s Solid, Ember Ka0s Forge, WoW Midnight Ka0s Satin, WoW Forever Ka0s Classic, WoW
Default Blizzard, Ka0s Default Ka0s Default), and every string the skin's own HUD face (*follow-ups*,
LK-04, LibKa0s v1.82.0, and v1.83.0's faces, D-06: Obsidian Expressway, Azeroth Open Sans Semibold,
Glass Avant Garde, High Contrast Doris PP, Ember Emblem, WoW Midnight Segoe UI Semibold, WoW Forever
Fira Sans SemiBold, WoW Default Ka0s Ubuntu (R3-FRIZ; Ka0s Friz Quadrata TT before), Ka0s Default Prototype; before the
follow-ups every skin but Ka0s Default drew Friz Quadrata here), at the outlines you set and at sizes
scaled to Ka0s Default's width (SKIN-30). Judge each face on the HUD: the
owner rules on them here. Text, fill and icon borders also follow the skin (SKIN-36). Dispel colors,
the spark, the pandemic wash and the running-out color keep their own colors in every skin. No name,
time or stack count goes blank, or each fills in within about
1 s (the font primer). Fail: a container on the previous skin's face or texture until `/reload`, a
fallback square, a white or missing fill, or text that stays blank.
Result: owner reported pass (2026-12-25)

**SKIN-5. The unlock furniture follows the skin (AM-02).** `/am unlock` and `/am test` with a chain
(see *Before you start*), then pick **Azeroth** and **High Contrast** in turn → the drag strips' fill,
edge, label (in the skin's face, *follow-ups*), **?** and **X** marks, an attached container's gray
name and the `TEST` tag, the strip's and the close mark's tooltip lines (the title and the how-to
line in the skin's tooltip title and body colors, an attached container's line in its title color),
and the white outline all repaint with no reload. The strip is a window, not the
settings panel: it does all this with **Ignore settings panel** on too.
Drag a container onto another → the attach highlight and the detach warning draw in the skin's good
and bad colors. `/am pick` → the frame picker's outline and label draw in the skin's colors. Fail: a
strip, mark, tooltip line or highlight on the old colors, or the tooltip frame itself reskinned (it
stays Blizzard's). Result: pass (owner-marked 2026-10-30)

**SKIN-6. The settings pages follow the skin (AM-01, AM-02, AM-04).** On **Obsidian** with Ignore
settings panel off, walk General (every tab), Containers (the band and its Container picker, the
rail, each section and its tabs) and Profiles → the nav rail, tabs, headings, check boxes, sliders,
color swatches' frames and every dropdown are skinned, including Aura Master's own: the Container
picker, the Filters dropdowns, the Text **Template** dropdown and the Spell categories pickers, whose
text stays left-aligned. The hand-built buttons (Spell categories **Add a spell** and the category
buttons, Layout **Pick a frame…**), the category name boxes, the Text **Preview** box (still in the
container's own font color) and the Profiles page all wear the skin too. The plan warnings, notes,
gold emphasis and **See spells** link take the skin's colors; the unit, aura-type and style colors
stay the same in every skin. Turn **Ignore settings panel** on → every page is stock again, live, and
the plan warnings, notes, gold emphasis and **See spells** link go back to the colors they draw on Ka0s
Default (*follow-ups*, D-03), so no page mixes stock controls with skinned notes. Fail: a control that
keeps the old skin until `/reload`, a skinned control or a skin-colored note with Ignore settings
panel on, or a dropdown whose text moves to the center. Result: pass (owner-marked 2026-10-30)

**SKIN-7. Other addons stay stock (AM-04).** With a non-default skin and Ignore settings panel off,
open Aura Master's pages, then another Ka0s addon's and another AceGUI addon's, and flip between them
a few times → Aura Master's controls are skinned; the other addons' pages are stock every time (the
AceGUI pool leak check). Result: pass (owner-marked 2026-10-30)

**SKIN-8. The tool windows follow the skin (AM-01).** With **Azeroth**, open the debug console
(`/am debug`), its **Copy** window and the perf panel (`/am perf`) → each wears Aura Master's skin: the
window edge and title, the console's lines and scroll bar, the buttons, the title bar's words (the
toggle and the **Diagnostics** link) and the perf panel's columns in the skin's face, and the
resize grip in the skin's icon tint (*follow-ups*). They are windows, not the settings panel: with
**Ignore settings panel** on (a new profile's default) they stay skinned. Turn **Ignore fonts** on
with the console open → its words and the perf panel's columns go back to the client's face, live,
and come back when it is turned off. Switch to **Ka0s Default** with the console open → it recolors
with no reload and looks as before the run, apart from those words in Oxanium (SKIN-25). Result: pass (owner-marked 2026-10-30)

**SKIN-9. Use the skin's font and texture (AM-03; D1, D2, X3).** On a bars container, General →
**Use the skin's texture** is ticked and the **Bar texture** picker is dimmed, showing the skin's
texture. Untick it → the picker comes alive and the fill draws its pick; pick a texture, then switch
skins → that fill stays on your pick while the background (still ticked) follows the skin. Tick it
again → it follows the skin. Do the same with **Use the skin's font** on Bars → Name text, Icons →
Time text, Text style → Text and Layout → Label → each governs only its own element. Click **New container** → its companions are ticked. Fail: a companion that
moves another element, a dimmed picker that still writes, or a new container on the stored picks.
Result: Passed (owner, 2026-11-02)

**SKIN-10. The Font and texture overrides (AM-01, AM-03).** On the Skin tab pick a **Font** (any
LibSharedMedia face) → every container string whose **Use the skin's font** is ticked redraws in it,
live; pick a **Texture** → every ticked fill and background takes it. Unticked elements keep their own
pick. Turn **Ignore fonts** on → every string keeps its own face, live: the skin-painted strings (the
drag strips, the settings pages with Ignore settings panel off) and every container's text, which
draws its own **Font** pick even with **Use the skin's font** ticked and a Font override set (the
library's own rule since the follow-ups, LK-01); the bar textures still follow the skin. With it on,
a ticked **Use the skin's font** picker (dimmed) shows the container's own **Font** pick, not the
skin's face (*follow-ups*). Turn it off → the skin's face (or the override) returns, on the HUD and in
the pickers. Set both overrides back to *Skin's default* → the skin's default face and texture return.
(Reopened by AM-F01: the row's label and the pickers changed in LibKa0s v1.83.0.) Result: Owner reported pass, 2026-10-31

**SKIN-11. A skin change in combat (AM-03; D12).** With containers showing auras, enter combat on a
dummy and pick another skin with `/am set skin.skin azeroth` → no Lua error and no taint warning; the
settings and furniture repaint as they can, and the containers keep their old face and texture until
combat ends, then take the new skin without a `/reload`. Result: pass (owner-marked 2026-10-30)

**SKIN-12. EllesmereUI on (AM-01; the library's eui source).** With EllesmereUI loaded, its
third-party skinning on and Aura Master on in its Third-Party list → Skin → **Skin source** offers
**EllesmereUI**; choosing it repaints the settings pages, the drag strips and the tool windows in the
EllesmereUI look, live, and the containers keep drawing with no blank text (record the face and
texture they wear). Result: pass (owner-marked 2026-10-30)

**SKIN-13. EllesmereUI off (AM-01).** Turn Aura Master off in EllesmereUI's Third-Party list (or
disable EllesmereUI) and `/reload` → the EllesmereUI choice is disabled, the failing condition and its
fix are listed, and Aura Master wears its Ka0s skin, HUD included. Result: pass (owner-marked 2026-10-30)

**SKIN-14. Back from EllesmereUI needs a reload (AM-01).** With EllesmereUI as the source, pick **Ka0s
skins** → a reload is offered; after the reload the Ka0s skin shows everywhere. Result: pass (owner-marked 2026-10-30)

**SKIN-15. Copy to every Ka0s addon (AM-01).** With another Ka0s addon that uses skins loaded, press
**Copy to every Ka0s addon…** on **Azeroth** → the other addon wears Azeroth live and its Skin tab
shows it; Aura Master is unchanged. With no other adopter loaded the button is disabled with its hint.
Result: pass (owner-marked 2026-10-30)

**SKIN-16. Profiles (AM-01).** Give two profiles different skins, switch between them on the Profiles
page and with `/am profile`, then reset one → the skin, the overrides and the Scope follow the profile
each time with no reload, the HUD included. Result: pass (owner-marked 2026-10-30)

**SKIN-17. Tooltips, popups and the minimap button (AM-02; X8).** Under **Azeroth** and **High
Contrast**, hover an aura, a drag strip and its close mark, and the minimap button → the lines Aura
Master writes are readable in the skin's colors, and the tooltip frame is Blizzard's; the Delete and
reset confirmations and the color picker are stock. Result: pass (owner-marked 2026-10-30). The media
pull-outs were also stock in that pass; they now wear the skin, so check them under SKIN-34 instead.

**SKIN-18. The skin picker on a fresh profile (AM-04; O3, X6).** Create a new profile on the Profiles
page → a small window titled **Choose a skin** opens about three quarters up the screen, with **Ka0s
Aura Master** on a line of its own above the dropdown, in full, never cut off (*follow-ups*, LK-11): a
dropdown showing the skin worn now, an eye and a gear beside it, **Apply** under it and a close mark.
For a character that never ran this build: log in → it opens about two seconds after the world
loads, already in the profile's skin. Close it, `/reload` → it does not come back on that profile;
reset the profile → it opens again. Fail: no window on a new or reset profile, or one on a profile
that already closed it. Result: pass (owner-marked 2026-10-30)

**SKIN-19. The picker previews, and its eye turns test mode on (AM-04; X6).** In the picker's
dropdown pick **Obsidian** → Aura Master repaints in Obsidian with no reload, the picker stays open,
and `/am get skin.skin` still prints the skin it opened with. Press the eye → test mode turns on and
every container shows its placeholders in the previewed skin, under the picker. Press the close mark
→ the stored skin comes back and the picker is marked seen. Fail: a pick that saves, an eye that does
nothing, or a close that keeps the preview. Result: pass (owner-marked 2026-10-30)

**SKIN-20. Apply and the gear save the pick (AM-04).** On a fresh profile preview **Azeroth** and
press **Apply** → the picker closes, Azeroth stays, `/am get skin.skin` → `azeroth`, and `/reload`
keeps it. On another fresh profile preview **Glass** and press the gear → it saves Glass and opens
General on its **Skin** tab. Result: pass (owner-marked 2026-10-30)

**SKIN-21. Apply to all, and one picker at a time (AM-04).** With a second Ka0s addon that uses skins
loaded, both on fresh profiles, `/reload` → only one picker opens; close it → the other's opens.
Reset both, `/reload`, and press **Apply to all Ka0s addons** on the one that opens → both addons wear
the skin and no second picker opens; `/reload` brings neither back. Result: pass (owner-marked 2026-10-30)

**SKIN-22. The picker in combat and while switched off (AM-04).** On a fresh profile, `/reload` and
enter combat before the two seconds pass → no picker until combat ends, then it opens. With the
picker open, `/am disable` → it closes without being marked seen and does not open while the addon is
off, `/reload` included; `/am enable`, then `/reload` → it opens again on that profile. Result: pass (owner-marked 2026-10-30)

**SKIN-23. A profile switch with a preview pending (AM-04).** Give a second profile **Azeroth** and
close its picker. On a fresh profile preview **Obsidian**, then switch to the Azeroth profile → the
picker closes and Aura Master wears Azeroth (never Ka0s Default or Obsidian). Switch back → Ka0s
Default, and the picker opens there again. Result: pass (owner-marked 2026-10-30)

**SKIN-24. Other Ka0s addons unchanged (AM-01).** With Aura Master on a non-default skin, open other
Ka0s addons' windows and settings pages → each looks exactly as before. Disable Aura Master,
`/reload` and compare → still unchanged. Result: pass (owner-marked 2026-10-30)

**SKIN-25. The strings newly in the skin's face (*follow-ups*, LK-06a to LK-06c; D-13).** Fully
restart on this build, on **Ka0s Default** with Ignore settings panel off → these strings, which drew
the client's Friz Quadrata before, now read in **Prototype** (Oxanium before LibKa0s v1.82.0): the drag strips' labels (`/am unlock`),
the debug console's title-bar words (`/am debug`), the perf panel's step and command columns
(`/am perf`), and the suggestion rows under the add-a-spell box on Filters (type a few letters of a
spell). The suggestion rows are a light gray (0.9) rather than white. Each strip's label still fits
its strip. Turn **Ignore fonts** on → each of them goes back to Friz Quadrata, live. Turn **Ignore
settings panel** on → the suggestion rows go back to the client's look, and a cast id's orange
**not an aura** tag on its row keeps Ka0s Default's orange in every skin (D-03); the strips and the tool
windows keep Prototype. Fail: a label cut off or overflowing its strip, a string that stays in
Prototype under Ignore fonts, or a Lua error. Result: Owner reported pass, 2026-10-31

**SKIN-26. The Font outline (AM-01; LibKa0s v1.82.0, D-06).** On a fresh profile, General → Skin →
**Font and texture** → **Font outline** reads **HUD text only** (the default since LibKa0s v1.83.0,
D-10; a profile that stored All text keeps it); `/am get skin.outline` → `hud`. With `/am test`,
`/am unlock` and the debug console open (`/am debug`): the console's words and the drag strips' labels
carry no outline and every container's text does; pick **All text** → the console and the strips gain
it, live; pick **Off** → the containers' text loses it too, except an element whose Font flags you
picked (SKIN-27); pick **HUD text only** → the containers' text comes back. `/am set skin.outline all` →
the dropdown reads All text; `/am set skin.outline thick` is refused. `/reload` keeps the choice, and a second
profile keeps its own (switch with `/am profile`). Turn **Ignore fonts** on → the dropdown grays out
and nothing the mode did shows. **Copy to every Ka0s addon…** → another Ka0s addon's Skin tab shows
the same Font outline. Fail: a mode that needs a `/reload`, an outline that stays under Off, or a Lua
error. Result: Owner reported pass, 2026-10-31

**SKIN-27. Font flags start on From skin (AM-01; D-07, schema v14).** On the previous build, give one
container's Bars → Name text Font flags **Thick outline** and leave the rest on **Outline**; upgrade
and log in on this build → the Name text reads **Thick outline**, and every other font's Font flags
reads **From skin**, in every profile (switch to a second one with `/am profile`); nothing changed on
screen. A new container's fonts read From skin. Set the Font outline (SKIN-26) to **Off** → the From
skin texts lose their outline and the Thick outline name keeps it. Pick **Outline** on one font
afterwards, `/reload` → it stays Outline, not From skin. Each font setting on Bars, Icons, Text and
Layout → Label carries Font, Use the skin's font, Font size, Font color, Use class color, Font flags
and Font shadow. Fail: a picked flag moved to From skin, a font without one of those rows, or a Lua
error. Result: Owner reported pass, 2026-10-31

**SKIN-28. `/am skin` (AM-01; D-16).** On a profile that has closed its first-run picker, `/am skin`
→ the **Choose a skin** window opens; pick and **Apply** → saved as SKIN-20. `/am help` lists **skin**
right after **config**, "Choose a skin: open the skin picker". In combat, `/am skin` twice → a gray
"cannot open the skin picker during combat" line each time and no window. `/am disable`, then
`/am skin` → the one disabled line and no window; `/am enable`. With another Ka0s addon's picker open
→ a line that this one opens when that one closes, and it does. Fail: no window on a seen profile, a
window in combat or while disabled, or a Lua error. Result: Owner reported pass, 2026-10-31

**SKIN-29. Width parity of the windows and the strips (AM-01; D-08, D-12).** With the Font outline on
**All text**, open the debug console (`/am debug`), the perf panel (`/am perf`), and `/am unlock` with
`/am test` and the chain (*Before you start*), then pick each skin in turn → the console's title words,
the perf panel's columns and every drag strip's label read about as wide as under Ka0s Default
(Prototype), none cut off or overflowing, and each strip re-fits its title after the switch with no
`/reload` (a long name capped at its bar stays capped and shortened with "..." in the new face). The
strings SKIN-2, SKIN-8 and LAYOUT-31 name as Oxanium read in Prototype on Ka0s Default. Fail: a label
cut off, a strip too wide or narrow for its title after a switch, or a Lua error. Result: Owner reported pass, 2026-10-31

**SKIN-30. HUD text scales with the skin's face (AM-01; D-09).** With a Bars container at the default
Name text size and a Text container at 36, both on **Use the skin's font**, pick **Obsidian** → both
draw a little larger (13/12 of the size), as wide as under Ka0s Default; the Font size sliders still
read 12 and 36. Untick **Use the skin's font** on the Text container → it draws at 36 in its own face.
Turn **Ignore fonts** on → every container draws at its stored size. Back to **Ka0s Default** → as
before. Tick it again, set that Text container's Horizontal justify to **Center** with a template of
three fields (for example `$spellname$ :: $stacks$ $remainingduration$`) and **Size to fit** on, then
pick **Obsidian** → the three stacked rows keep their 2-pixel gap, never overlapping, and the box grows
to hold them; under an 11-point skin they keep that gap, never spreading apart. Fail: a stored size
that moved, a skin's-face text that does not scale, stacked rows that overlap or spread, a box cut
short, or a Lua error.
Result: Owner reported pass, 2026-10-31

**SKIN-31. The own faces wait behind their companion (AM-03; D-15, schema v15 and v16).** On the
owner's account (the three `PLYR TXT` Text containers on **Ka0s Kait** with the glow on), log in on
this build → schema v16 puts them on the skin with everything else, so each draws the skin's face
(the ruling of 2026-11-01 names no exception for v15's own faces). Text style → Text → untick **Use
the skin's font** → Ka0s Kait draws again, and the black glow behind the text is the dense drop it was
before the skinning run (image-36's smudged double letters gone, red included). The stored glow
settings are unchanged. `/reload` → it stays unticked (v16 ran once). Fail: Kait lost, the glow still
smeared after unticking, or a Lua error. Result: Passed (owner, 2026-11-02)

**SKIN-32. The drag strips re-fit after a skin switch (AM-03; D-12).** `/am unlock` and `/am test`
with a long-named Bars container capped at its bar (its name shortened with "...") and a one-icon
container, then pick **Obsidian**, **Ka0s Default**, **High Contrast** in turn, and toggle **Ignore
fonts** and the **Font outline** → after each, with no `/reload`, the capped strip stays at its bar's
width with its name re-shortened to fit the new face, and the one-icon strip grows or shrinks to its
title; nothing is cut off mid-letter or runs past the strip. In combat a switch is refused, so nothing
moves. Fail: a strip still sized for the previous face until a `/reload`, or a Lua error. Result: Owner reported pass, 2026-10-31

**SKIN-33. A capped strip's name after a scale change (LibKa0s#68, XX-ADOPT).** `/am unlock` with a
long-named Bars container capped at its bar, its name shortened with "...". Layout → Scale and
strata → **Container scale**: drag it down and up, then the same with General → Master controls →
**Master scale** → after each, with no
`/reload`, the strip stays at its bar's width and the shortened name fits inside it, nothing cut off
mid-letter or run past the marks. Fail: a name that only corrects itself when renamed, or a Lua error.
Result: owner reported pass (2026-12-25)

**SKIN-34. A font row and a border row on the only media picker (M3-MEDIA).** On the Skin tab turn
**Ignore settings panel** off. On a bars container, rail → Bars → a text tab such as **Name text** →
open the **Font** dropdown: the closed row and every row of the list wear the skin, each face previewed
in itself, and a pick reaches the bar. Bars → **Background & border** → open **Border style**: the same
skinned list with a swatch per border, the row lines up with its neighbors, and a pick reaches the bar.
Switch to another skin and open both again: they follow it. Fail: a stock-looking dropdown, a blank list
or a Lua error.
Result: owner reported pass (2026-12-25)

**SKIN-35. Ka0s Default keeps its pixels (FS-AM-FLIP).** On a new profile on **Ka0s Default**, a bars, an
icons and a Text container look as they did before this build: blue fill, half-black background,
white text with no shadow, 1 px black icon borders, gold name label. Fail: any of those moved. Result: Failed (owner, 2026-11-02): re-opened as R3-L3

**SKIN-36. The colors follow the skin (D2, D3, D4).** With a bars, an icons and a Text container and the
name label on, pick Obsidian, Azeroth and High Contrast in turn → with no reload the fill, every string
and the label change with each skin, and the icon borders take the skin's style and thickness. The bar
background, bar border and icon border colors are each skin's own (`bar.bg`, `bar.border`,
`icon.border`), from its palette. Under Obsidian (the skin's bar border style is None) a bar with
**Show border** on draws its stored style and thickness in the skin's color, and with it off draws none.
Under Azeroth, High Contrast and WoW Midnight (Solid) and WoW Default (Blizzard Tooltip) a bar draws the
skin's border and thickness even with **Show border** off, and that row reads ticked and dims. Untick
**Use the skin's border** → the stored Show border, style and thickness draw again. The icon beside a bar
or a text line keeps its **Show border** in every skin: off stays off. Under WoW Default a textured edge, which reaches a live button after a
`/reload`, as the row's tooltip says; until then that button keeps a flat border in the skin's color
and thickness, never none. Fail: a surface on the previous skin's color until `/reload`. Result: Failed (owner, 2026-11-02): re-opened as R3-L3

**SKIN-37. The shadow follows the skin (D6).** Under Azeroth the text shows the skin's shadow, under High
Contrast a heavier one, under Ka0s Default none. Tick **Ignore fonts** under Azeroth → the stored *Font
shadow* decides. Untick **Use the skin's shadow** on one text → its stored *Font shadow* draws under every
skin. Fail: no visible shadow under Azeroth, or one left behind after a switch. Result: Passed (owner, 2026-11-02)

**SKIN-38. The companions (D2 to D6).** Bar style → Bar (Fill, Background, Border) and each text tab, Icon style →
Border, Text style → Text and Icon, and Layout → Label show **Use the skin's color** (the text tabs **Use the
skin's shadow** too), and each border **Use the skin's border**, which dims its style and thickness.
On a bar's own border they stay live under a skin whose bar border style is None (SKIN-36).
Untick one → the stored value draws at once, and only that element moves. A color swatch is never
grayed. Tick **Use class color** under Azeroth → the class color wins whatever the companion says. On a
target container with that box ticked, target an NPC and re-apply → the skin's color draws. Fail: a
swatch grayed, a companion moving another element, the skin over a class color, or the stored swatch on
an NPC while its companion is on. Result: Passed (owner, 2026-11-02)

**SKIN-39. The one step on an existing profile (schema v16).** On the previous build give a profile its
own bar, text and border colors, Font shadow on, THICKOUTLINE flags and a glow color. Update and log in
→ the HUD follows the skin and Font flags reads From skin. Untick each companion → your color and shadow
come back unchanged. `/reload`, press Defaults on General and Bars, switch profile and back → a companion
you left unticked stays unticked, unless that page's Defaults reset it. Class colors, dispel colors,
running-out colors and **Ignore settings panel** are as stored. Fail: a stored color lost, a class
toggle moved, or the step running twice. Result: Passed (owner, 2026-11-02)

**SKIN-40. Text glow (D5).** Text style → Text → **Glow behind the text** on Ka0s Default → the black ring
as before. Pick any other skin → the ring stays black (**Use the skin's color** beside the Glow color is
off on a new container since SF-AM-1; tick it → that skin's own glow color). With it off, your stored
color draws. The running-out and pandemic colors do not move.
Fail: a glow on the previous color until the next dress, or a warning tint recolored. Result: Passed (owner, 2026-11-02)

**SKIN-41. Gloss (A3).** Pick **Glass** with a bars container showing timed auras and with `/am test` →
the fill shows a soft shine on its top half that ends where the fill ends and drains with it, in both
drain directions. Any other skin, and Glass with **Use the skin's texture** unticked → none. Then in combat
on a dummy with live bars, `/am set skin.skin ka0s` and back to `glass` → no Lua error or taint warning
(the gloss is the one bar paint a skin switch replays at once). Fail: a shine on the drained part or past
the fill, one that stays, or an error. Result: Passed (owner, 2026-11-02)

**SKIN-42. The General page and the picker with the Scope cleared (L2, L5, L8).** Clear **Ignore settings
panel**, pick Azeroth → Container → the Unit, Aura type and Style values take the skin's colors in the
closed box and the list, each still apart from its neighbors, and the **[Buffs]** and **[Debuffs]** markers
in the spell lists follow. Hover a spell claimed by two categories → the overlap line reads in the skin's
tooltip color. With **Ignore settings panel** on, all of it is as before. `/am pick` → the frame name wears
the skin's body face at its old size, and with **Ignore fonts** the client's. Fail: a typed color with the
Scope cleared, a skin color behind a stock panel, or the frame name on the old face. Result: Passed (owner, 2026-11-02)

**SKIN-43. The glow is black in every skin (SF-AM-1).** New container (Text), Glow behind the text on:
Glow color's **Use the skin's color** is unticked and the ring is black under Ka0s Default, Obsidian,
Azeroth and High Contrast. A profile that still held the old default has it unticked after the load.
Fail: a colored ring under any skin. Result: Passed (owner, 2026-11-02)

**SKIN-44. Bars wear a dark background and border in every skin (SF-AM-2).** New Bars container, `/am test`:
under Ka0s Default, Obsidian, Azeroth and High Contrast each bar has a dark background, a black border
and the skin's own bar texture. Bar style → Bar → Background and Border: **Use the skin's color** is unticked
beside Background color and Border color, **Show border** is on. Fail: a light or tan background, or no
border, under any skin. Result: Passed (owner, 2026-11-02)

**SKIN-45. Fill, Text font and icon border colors stay yours (SF-AM-3).** New Bars, Text and Icons
containers under Obsidian: Bar style → Bar **Use the skin's color** under the Fill is unticked, Text
style → Text **Use the skin's color** is unticked, and Icon style → Border **Use the skin's color** and the
beside-icon border's are unticked; each stored color draws, unchanged by a skin switch. Tick one → it takes
the skin's color. The other fonts (bar name, time, stacks) still follow the skin. A profile that still held
the old defaults has them unticked after the load. Fail: a skin recoloring a stored fill, Text font or icon
border. Result: Passed (owner, 2026-11-02)

**SKIN-46. A stored pick of the deleted Friz lands on Ka0s Ubuntu (R3-FRIZ, schema v18).** On the previous
build, set one container's bar name Font (or the Skin tab's Font) to *Ka0s Friz Quadrata TT* in two profiles
and log out. Install the re-vendored build and fully restart the client (a new font file) → that text draws in
Ubuntu and the Font row reads *Ka0s Ubuntu*; switch to the other profile → the same. A font set to Blizzard's
own *Friz Quadrata TT* keeps it. Fail: the text on the game's default face, or a row still naming Ka0s Friz
Quadrata TT. Result: not run

**SKIN-47. No line under the debug console's title, and Ka0s Default's gold band (R4-RV2, LibKa0s v1.85.0).**
Pick Ka0s Default, bare `/am debug` opens the console; press its Copy button for the copy window → each title band is
the dark gold gradient (since round 5 darker than round 4, SKIN-49), and no line is drawn between the band
and the body, as in the Skin Tester's showroom. Switch to Obsidian and to WoW Midnight → still no line under
either title. The console's row lines and body are unchanged. The HUD's icon and bar edges are unchanged under
every skin (icon.border did not move). Fail: a divider under either title in any skin, or a near-black band
under Ka0s Default. Result:

**SKIN-48. The HUD's icon edges stay black under Ka0s Default (R4-RV3, LibKa0s v1.85.0).**
Pick Ka0s Default, with an icons container and a bars container whose icon has **Show border** on →
every icon edge is black, as before the round, and not the window outline gray (#4D4D57). Switch to
Obsidian, Azeroth and WoW Midnight → the edges keep their stored black while **Use the skin's color** is
unticked (SKIN-45); tick it on the Icon style → Border and the beside-icon border → the edges take each
skin's `icon.border` (SKIN-36), never its window outline. Back on Ka0s Default with it ticked → black
again. AuraMaster draws these edges itself and calls no S.IconBorder, so the library's new `hud` option
moves nothing here. Fail: a gray or any other non-black icon edge under Ka0s Default. Result:

**SKIN-49. The library windows' header band (R5-RV, LibKa0s v1.85.0 round 5).** Pick Ka0s Default. Bare
`/am debug` opens the console, its Copy button opens the copy window, `/am perf` opens the perf panel, and
`/am skin` opens the skin picker. Each title band is the dark gold gradient, darker than round 4 (SKIN-47)
and still clearly lighter than the body. It sits flush inside the window edge with no strip of body color
between the edge and the band, as in LootHistory, and each window shows exactly one band. The title is
centered across the band, and the title, the close button and any other header button sit on the band's
vertical middle. Switch to Obsidian and to WoW
Midnight: the same, in each skin's own band. Fail: a band missing, two bands, a dark strip between the edge
and the band, or a title or button visibly above or below the band's middle. Result:

**SKIN-50. The skin picker's list closes on an outside press (R5-RV, LibKa0s v1.85.0 round 5).** `/am skin`,
then open the skin list (the first dropdown). Press the picker window's body: the list closes. Open it again
and press the game world: it closes. Open it again and press the Font dropdown: the list closes and the Font
list opens. A press on a row of the skin list still picks that skin, and a second press on the dropdown
button still closes the list. Repeat from the settings Skin tab's picker. Escape still closes the whole
window. Fail: a list that stays open after a press outside it. Result:

**SKIN-51. Spell list icons are cropped and edged (R5-RV, LibKa0s v1.85.0 round 5).** Open General → Spell
categories with a category that holds spells, and a container's Filters page with an aura id list. Each
spell icon beside a list row shows no rough gray Blizzard corner (it is cropped) and has a 1 px edge in the
skin's window outline color. Switch skins: the edge follows each skin. Scroll the list and remove a row:
no edge is left behind on another row or on a plain text label elsewhere in the settings. Type part of a
spell name into either list's add box: each suggestion row's icon is cropped and edged the same way, and a
row with no icon shows no empty edge. Fail: a raw icon corner, no edge, or a stray edge on a text row or a
suggestion row. Result:

**SKIN-52. The skin picker's close routes after the round 6 library (R6-RV, LibKa0s v1.85.0 round 6).**
`/am skin`, pick another skin in the list without applying, and close the window with each route in turn,
reopening it between them: the close control, Escape, Apply, Apply to all and the gear. Each route closes
the window with no Lua error; the close control and Escape put the skin you had back, Apply and Apply to all
keep the pick, and the gear opens the settings on the Skin tab. Fail: a Lua error, a window that stays up, or
a close that keeps an unapplied pick. Result:

**SKIN-53. The skin picker previews in test mode (R6-PV, LibKa0s v1.85.0 round 6, `spec.preview`).**
With test mode off (`/am test off`), `/am skin` → test mode turns on while the picker is up: every
container shows its placeholders in the previewed skin, the Master controls **Test mode** checkbox is
ticked and the launcher menu's Test mode entry reads on, and the eye is lit; hover it → its tooltip
says test mode is on. Press the eye → test mode turns off (the placeholders go, the checkbox unticks)
and the eye dims; press it again → back on. Close the picker → test mode is off again. Repeat, closing
with Escape, Apply, Apply to all, the gear and a switch to a profile that has already closed the picker: each
leaves test mode off. Now
`/am test on` first, then `/am skin` → test mode stays on and the eye is lit; press the eye (off), close
→ test mode is back on. Finally open the picker, enter combat with it up → test mode ends as it always
does in combat; press the eye in combat → one gray "Test mode can't start in combat." line and nothing
starts. Fail: the picker opening over a hidden HUD with test mode off, an eye that does not toggle, a
close that leaves test mode other than it was before the picker, or the checkbox disagreeing with the
HUD. Result:

**SKIN-54. The LibKa0s v1.108.0 re-vendor on the HUD's furniture (SD-RV-AM). Client: Retail, then WoW Forever.**
Pick Ka0s Default, `/am unlock`, and note a strip's gold edge. Pick WoW Midnight, then High Contrast, then
back → each time every strip's edge changes to that skin's handle edge at once, with no `/reload`, and the
label and marks stay readable. Open a bars container's Bar style → Bar → Spark: the Spark color row has its
swatch and **Use class color** only, and no **Use the skin's color** row (the spark is game art, owner
U-11). Open any font block (Bars → Name text) → its **Use the skin's color** and **Use the skin's shadow**
rows each show once. Fail: a strip edge left in the previous skin's color, a Spark skin-color row, a
companion row shown twice, or a Lua error. Result: Passed (owner, 2026-11-24)

**SKIN-55.** Retired 2026-11-22: it checked six colors following the skin, which the owner overrode (SKIN-57).

**SKIN-56.** Retired 2026-11-22: it checked schema v21's move, which is retired (SKIN-58).

**SKIN-57. The default colors stay the addon's own (owner, 2026-11-22; SF-AM-2, SF-AM-3). Client: WoW Forever, then Retail.**
Pick WoW Forever. General → Presets → preview **Advanced** in Bars → the plain buff bars are blue, the
role bars gray, orange, tan and purple, the typed debuffs their dispel colors, every background and
border dark. Create a container of each style → **Use the skin's color** is unticked on Fill,
Background, the three icon borders and the Text font, and the text is white. Switch skins → none of
those colors moves. Fail: a brown default bar, a ticked box among them, or a Lua error. Result: Forever: owner reported "works as expected", 2026-11-23; Retail: passed (owner, 2026-11-24)

**SKIN-58. A profile v21 moved gets its colors back (schema v22). Client: WoW Forever, then Retail.**
With profiles last saved on schema v21, log in on this build → the active profile's default bars are
blue on a dark background, and picked colors are as they were. Switch to each other profile → the same.
Tick one Fill **Use the skin's color**, `/reload` → it stays ticked. On an account still at v20 (Retail)
→ no color changes at login. Fail: a profile still on the skin's colors, a pick recolored, the tick
undone, or a Lua error. Result: Forever: owner reported "works as expected", 2026-11-23; Retail: passed (owner, 2026-11-24)

**SKIN-59. High Contrast's bar text has a 1 px shadow (FB-AM-01, LibKa0s v1.112.0; the owner's finding
of 2026-11-24). Client: Retail, then WoW Forever.** Pick **High Contrast** (`/am skin`), leave General →
Skin → **Font outline** on *HUD text only*, and `/am test` (or apply the Advanced preset in Bars) → every
bar's name and timer draws a thin 1 px black shadow down and to the right under its outline, the same
offset as under Slate or WoW Midnight, with no heavy second copy of each letter. Switch to Slate and back
→ the shadow does not change size. KickCD, Party Frame Enhanced and Absorb Tracker HUD text under High
Contrast look the same as before apart from the thinner shadow. Fail: a 2 px black block under the
letters, no shadow at all, or a Lua error. Result:

## Presets

Container presets (`docs/superpowers/specs/2026-11-14-auramaster-presets-design.md`): Empty, Simple
(3), Intermediate (8), Advanced (20) and Healer (9), each in Bars or Icons, placed for the screen
size and previewed on the real screen in test mode. Each check names its client. A check that says
**Retail, then WoW Forever** is run once on each, with the WoW Forever setup in
[WoW Forever](#wow-forever). Every rule of [Before you start](#before-you-start) holds. Run these on
a spare profile, never on your own: Replace deletes every container in the profile.

**Code:** `defaults/Presets.lua` (the data and the placement builder), `modules/Presets.lua` (apply,
preview and its restores), `settings/PresetPicker.lua` (the first-run window and the confirm),
`settings/GeneralPresets.lua` (the Presets tab), `core/Database.lua` (the Simple seed, schema v19),
`core/AuraMaster.lua` (login, profile events and combat).

**What the presets place** (after the owner's round-1 to round-4 feedback, presets spec sections
15, 15.1, 16, 17 and 18, and since 2026-11-17 the owner's own WoW Forever SmokeTest profile, which
Advanced reproduces on their screen, PRESETS-42). The player's stack left of center, just reaching
the call-out column's stored width. A right-hand cluster hung from the screen's center line, its target stack
mirroring the player's (as far right of the center line as the player's is left of it) wherever the
cluster fits, and moved left as one just enough to keep Player buffs (all) 10 in from the right edge
where it does not (16:9 and narrower): from the target stack out, a gap, then under Player debuffs
(all), on its left edge, the focus stack (Intermediate, Advanced and Healer), growing up from a base
about halfway down, and under that the far stack (Advanced's target icon rows); and Player debuffs
(all) joined to the left side of Player buffs (all), top to top, with Weapon enchants under Player
buffs (all) (all three in every preset), growing down from about 90 down at 1080 tall. The cooldown
call-outs show as Text, each line centered on the screen's center line, in the owner's colors with a
thin black glow (Advanced, and Healer's Raid cooldowns), the block's top at about the preset
picker's top, behind the window while it is up. The player's and target's stacks grow up from one
base about 65% of the way down, the far one from about 70%. Every bar container is as wide as Player
cooldowns. A corner stack's top container (Player buffs (all)) and a side or focus stack's bottom
one are placed on the screen; every other container is attached to the one before it, below it in
the corner, beside it for Player debuffs (all), above it in a side or focus stack, flush against it
(the call-outs a few pixels apart). Every container's name starts with its number in the owner's order, `[n] ` (PRESETS-35);
where only the place matters, the checks name a container without it.

**PRESETS-1. A brand-new profile starts from Simple, at the real screen size. Client: Retail, then
WoW Forever.** Profiles → type a new profile name → the three Simple containers appear, as bars:
**[01] Player buffs (all)** near the top-right corner, its right edge about 10 in from the screen's right edge
on 16:9 and narrower, further in on a wider screen (how far: PRESETS-31 and PRESETS-38), **[02] Weapon enchants** attached under it, and **[03] Player debuffs (all)**
joined to its left side (PRESETS-32), the three bars the same width (PRESETS-33). No
container sits over the action bars or the unit frames. `/am test` → each fills with sample auras;
the corner columns end well above the screen's middle. `/am test` off. Set **UI scale** off, then on
at its smallest (Options → Graphics → UI Scale), each time making another new profile: the layout
keeps its proportions and the corner columns keep the same place on the screen. A profile already made keeps
where its containers were placed. *The login seed:* with UI scale on at its smallest, exit the
game, move `AuraMaster.lua` out of `WTF/Account/<account>/SavedVariables/` and log in, so the first
profile is seeded as the addon loads rather than in session. Select **[01] Player buffs (all)** on the
Containers band and note `/am get container.bars.width`, then `/am preset simple` → Apply → the
width and the corner placement are the same (a different width means the UI scale was not yet
applied when the addon loaded). Put the file back. Result:

**PRESETS-2. The picker on a new profile, before the skin picker. Client: Retail, then WoW Forever.**
On that new profile (PRESETS-1) → the **Choose a preset** window shows at once, centered across the
screen in its upper half, where the skin picker opens (where exactly: PRESETS-23), and the containers
are unlocked (PRESETS-24).
It shows Ka0s Aura Master under the title, a dropdown (Empty - no containers, Simple - 3 containers,
Intermediate - 8 containers, Advanced - 20 containers, Healer - 9 containers) with Simple selected, a
Bars / Icons switch, one line describing the pick, the buttons **Containers: unlocked** and **Test
mode: off**, **Apply** and **Not now**, the line "The skin picker opens next." under the
description (not there when the skin picker is not due, PRESETS-40), and the footer "Change it later
on the General page > Presets." along the window's bottom edge, under a thin rule (PRESETS-44). Opening it previews nothing: test mode stays off and Simple is
on screen. The skin picker does not show while this window is up. Drag the window → it moves and
stays on screen. Pick **Intermediate** → its containers replace Simple, test mode turns on, and the
line "On your screen now, filled with sample auras. Nothing is saved until Apply." appears. Pick
**Empty** → the Bars / Icons switch hides and every container leaves the screen (an empty preview);
test mode stays on and the containers stay unlocked. Click **Containers: unlocked** and **Test mode:
on** to flip them off → turning test mode off ends the Empty preview, so your own containers come
back on screen. Pick **Simple** → both buttons come back on (every pick sets them). Pick **Empty**
again, then **Not now** → your own containers return; nothing is deleted until Apply. Result:

**PRESETS-3. Escape restores, and Not now keeps Simple. Client: Retail.** On a new profile, pick
**Advanced** in the picker → the 20 Advanced containers replace Simple, test mode turns on and every
container fills with sample auras. Press **Escape** → the window closes, test mode turns off, and the
three Simple containers are back where they were. Then the skin picker shows (it turns test mode on
itself, SKIN-53); close it. `/reload` → neither picker shows again on this profile. Make another new profile and pick Healer, then **Not now** →
the same: Simple back, test mode off, the skin picker next. Another new profile, then the window's
close mark → the same. Result:

**PRESETS-4. Simple in Bars and Icons. Client: Retail, then WoW Forever.** `/am preset` → the
picker. Pick **Simple** → test mode on, the three containers fill. Switch to **Icons** → Player
buffs (all) becomes an icon row growing left from the right edge, Weapon enchants an icon row under
it, and Player debuffs (all) an icon row joined to the left end of Player buffs (all)'s row (where
that row ends: PRESETS-32). Back to **Bars** → bars again. Not now → your containers back. Result:

**PRESETS-5. Intermediate in Bars and Icons. Client: Retail, then WoW Forever.** `/am preset`, pick
**Intermediate** → Simple's three, plus Player buffs, short with Player cooldowns above it left of
center, Target debuffs (mine) with Target cooldowns above it in the target column, a small gap left
of Player debuffs (all)'s column (PRESETS-31), Focus debuffs (mine)
on its own under Player debuffs (all), about halfway down (PRESETS-28), all filled with sample auras; the side stacks stand on a base about a third of the way up
the screen and grow up from it (PRESETS-20). Switch to **Icons** → every bar container becomes an
icon row; the stack left of center grows right, and the stacks right of center grow left, away from
the right edge. Each stack's members sit right on the one before and never overlap it. Not now → your containers back. Result:

**PRESETS-6. Advanced in Bars and Icons. Client: Retail, then WoW Forever.** `/am preset`, pick
**Advanced** → 20 containers: Offensive, Defensive and Raid cooldowns as Text in the middle, the
player's stack left, from its base up (Player buffs, short; Player cooldowns; Player special (mine)),
the target's stack in the target column, from its base up (Target debuffs (mine), Target buffs (mine), Target crowd
control, Target cooldowns, players, Target cooldowns, NPCs, Target stealable, which is off and shows
nothing, and Target special (mine) at the top), the far stack on Player debuffs (all)'s left edge, from its base up, Target debuffs (all) and
Target buffs (all) as icons, and the focus stack between Player debuffs (all) and the far stack, growing up from its
base about halfway down, Focus debuffs (mine) with Focus buffs (mine) above it, as bars one over the other
(PRESETS-28). Text stays Text
and the two icon rows stay icons in both styles; the call-outs grow down without reaching the side
stacks beside them. Switch to **Icons** and back.
Not now → your containers back, and General → Spell categories lists no *Special player buffs* or
*Special target debuffs*. Result:

**PRESETS-7. Healer in Bars and Icons. Client: Retail, then WoW Forever.** `/am preset`, pick
**Healer** → Simple's three, plus Raid cooldowns as Text in the middle, Player cooldowns left of
center, Your heals on target and Dispellable by you on target right of center, Your heals on focus
and Dispellable by you on focus in the focus stack under Player debuffs (all) (PRESETS-28). Target a friendly player you have healed → Your heals on
target shows your heals on them. Switch to **Icons** and back. Not now → your containers back.
Result: owner reported pass (2026-12-25)

**PRESETS-8. Apply in Replace mode, from the picker and the tab. Client: Retail.** On a new profile
(nothing of yours changed since its seed), pick **Intermediate**, then **Apply** → no confirm, the
eight containers stay, test mode turns off, and chat says "Applied the Intermediate preset (Bars)."
Now make a container (`/am new`), `/am preset`, pick **Simple**, then **Apply** → a confirm reads
"Replace your 9 containers with the Simple preset? Your containers are deleted."; **Cancel** → the
window and the preview stay up and nothing is kept; **Apply** again and accept → Simple's three
stay and the window closes. On another new profile, make a container first, then pick Simple in its
first-run picker and **Apply** → it asks too (the seed is no longer untouched). On a third, pick
**Empty** and **Apply** → no confirm, and the profile holds no container. On General →
**Presets**, pick **Healer**, keep *Replace all my containers*, **Apply preset…** → the
same confirm, naming 3; Apply → Healer's nine stay, the status line no longer says Previewing.
Result: owner reported pass (2026-12-25)

**PRESETS-9. Apply in Add mode. Client: Retail.** On a profile holding Simple's three, open
General → Presets, pick **Simple**, set *When applied* to **Add next to my
containers**, **Apply preset…** → a confirm reads "Add the Simple preset's 3 containers next to your
own?"; Apply → six containers: your three, plus **[01] Player buffs (all) (2)**, **[02] Weapon enchants (2)**
and **[03] Player debuffs (all) (2)** over them (the suffix after the name, the number before it).
Layout → Position and growth on [02] Weapon enchants (2) →
it is attached to *[01] Player buffs (all) (2)*, not to your [01] Player buffs (all). Chat says "Added the
Simple preset (Bars) next to your containers." Apply **Advanced** in Replace, fill *Special player
buffs* with one spell (General → Spell categories), then apply Advanced again → still one *Special
player buffs* and one *Special target debuffs*, the spell still listed, and Player special (mine)
shows it. Result:

**PRESETS-10. Stop preview. Client: Retail.** General → Presets, pick **Advanced** →
the status line reads "Previewing Advanced (Bars) on your screen in test mode. …" and the panel stays
open over the preview; move it aside to look. **Stop preview** → your containers back, test mode
off, the status line back to "Pick a preset or a style to see it on your screen." Changing *When
applied* alone previews nothing. Result:

**PRESETS-11. Leaving the tab restores. Client: Retail.** On the Presets tab, pick **Healer** →
previewing. Click the **Master controls** tab → your containers back and test mode off. Back on
Presets, pick Healer again, then click the **Spell categories** tab → the same. Pick Healer once more,
then open the **Containers** page in the settings list → the same. Result:

**PRESETS-12. Closing the panel restores. Client: Retail.** On the Presets tab, pick
**Intermediate** → previewing. Close the settings window with its close button → your containers
back and test mode off. Again, closing it with **Escape** → the same. Result:

**PRESETS-13. A /reload mid-preview. Client: Retail, then WoW Forever.** Note your containers' names
and where they sit (`/am containers`). Pick **Advanced** on the Presets tab, then `/reload` while it
is previewed → after the loading screen your own containers are back, with the same names, ids,
positions and attachments (`/am containers` reads as before), test mode is off and no Lua error
shows. Do the same from the first-run picker on a new profile → Simple is back after the reload and
the picker shows again (it was never closed). Then log out to character select mid-preview and log
back in → the same. Result:

**PRESETS-14. A profile switch mid-preview. Client: Retail.** On profile A, pick **Advanced** on the
Presets tab, then switch to profile B (`/am profile B`, or the Profiles page) → B's own containers
show, test mode is off, and B holds no Advanced container. Switch back to A → A's own containers,
none of Advanced's. Result:

**PRESETS-15. Combat mid-preview. Client: Retail.** *Immediate restore:* out of any instance, pick
**Advanced** on the Presets tab, then hit a training dummy → chat says "Preset preview ended: combat
started, and your containers are back."; your own containers show and track real auras through the
fight, and test mode is off. *Held restore:* inside a Mythic+ key between pulls (auras secret), pick
**Healer** (the panel draws it; containers may wait for the next safe moment), then pull → chat says
"Preset preview ended: combat started, and your containers come back when it ends."; the preview's
containers show real auras through the fight; when combat ends your own containers come back with no
Lua error. While in combat, `/am preset` is refused with a gray line naming combat. Result:

**PRESETS-16. /am preset asks before Replace. Client: Retail, then WoW Forever.** On a profile with
containers (one picker already closed): `/am preset` → the picker opens whatever it was before.
`/am preset advanced` → the confirm "Replace your N containers with the Advanced preset? …", N your
count; **Cancel** → nothing changes. `/am preset advanced icons` → Apply → Advanced in Icons, chat
says "Applied the Advanced preset (Icons)." `/am preset simple add` → the Add confirm, Apply → three
more, suffixed (2). `/am preset bogus` and `/am preset simple sideways` → the usage line "Usage: /am
preset [simple|intermediate|advanced|healer|empty] [bars|icons] [add]", nothing changed. `/am preset
empty add` → "The Empty preset has no containers to add." `/am preset empty` → the confirm, Apply →
no containers. `/am disable`, `/am preset` → the disabled line naming `/am enable`; `/am enable`.
Result: owner reported pass (2026-12-25)

**PRESETS-17. Another Ka0s addon's skin picker. Client: Retail.** With another Ka0s addon enabled
(any that shows a first-run skin picker) on a brand-new character → Aura Master's preset picker
shows first; record whether the other addon's skin picker shows over it, on the same spot (a known limitation,
`docs/known-limitations.md`). Both windows can be dragged apart, each works, and Aura Master's own
skin picker shows only after its preset picker closes. Result:

**PRESETS-18. The cost of a swap. Client: Retail.** `/am preset`, then pick in turn Advanced, Healer,
Advanced, Intermediate, Advanced, switching Bars and Icons between picks, as fast as the dropdown
allows → each pick draws in place with no visible freeze; record roughly how long Advanced takes to
draw. After **Not now**, `/am containers` lists exactly your own containers, and General → Spell
categories lists no *Special player buffs* or *Special target debuffs*. With `/am debug on`, record
the `[Presets]` lines one swap writes. Result:

**PRESETS-19. An existing profile keeps its containers after v19. Client: Retail.** With a
SavedVariables file saved by a build before schema v19 (one with the four old starters, and one with
your own containers), log in on this build → no Lua error, every profile keeps its containers
unchanged, and no container change appears. The preset picker shows once, on the active profile,
since the owner's round 4 (PRESETS-40 runs that showing); close it with **Not now** → nothing
changes. With logging on from the
session before (`/am debug on`), the console shows one `[Migrate] v19 profile '<name>'` line per
profile marked. `/am preset` still opens the
picker on demand. Result:

The next seven check the owner's round-1 feedback (presets spec section 15). Run each at the real
screen size, and at 1920 x 1080 where it says so (Options → System → Resolution, or a 1080-tall
window).

**PRESETS-20. The side stacks grow up. Client: Retail, then WoW Forever.** `/am preset`, pick
**Advanced** (Bars) → the player's and target's stacks stand on one base about 65% of the way down
(about 378 above the bottom edge at 1080 tall, the owner's 2026-11-17 baseline), the far stack on
its own about 70% down (340 above it, PRESETS-31), and each grows up: the bottom container is the
first of its stack (Player buffs, short; Target special (mine); Target debuffs (all)), and each next
one sits right on the one before, no gap but its drag strip while unlocked. The focus stack grows up the same way from its own base,
higher up (Focus debuffs (mine) at the bottom, PRESETS-28). As a container's sample auras fill it, the stack above it
moves up, never down into the unit frames. Switch to **Icons** → the same, as icon rows. Pick
**Intermediate** and **Healer**, each in Bars and Icons → the same (Healer: Your heals on target
with Dispellable by you on target above it, Your heals on focus with Dispellable by you on focus
above it). The one stack known to run off a short screen is Advanced (Bars)'s target stack: on a
1080-tall screen it ends under the top edge locked and, just, unlocked (as the picker opens it), and
on a 768-tall one (UI scale off) it runs past it either way; record where it ends. Record too whether
your unit frames or action bars reach a stack's bottom container (both: `docs/known-limitations.md`).
Not now → your containers back. Result:

**PRESETS-21. The corner group's place. Client: Retail, then WoW Forever.** On a new profile → the
three Simple containers sit near the top-right corner, just in from the right edge and down from the
top edge (not flush with either; how far in: PRESETS-31, and on 21:9 PRESETS-38), Player debuffs (all) joined to the left side of Player buffs (all) (PRESETS-32), Weapon
enchants under Player buffs (all), and all three grow down. `/am test` → the corner columns fill and end above the
side stacks' bases at every ratio you can set (16:9, 16:10, 21:9, a 4:3 window). With Advanced
previewed, record whether the top of any side stack reaches a corner column
(`docs/known-limitations.md`). `/am test` off. Result:

**PRESETS-22. The call-outs' look and place. Client: Retail, then WoW Forever.** `/am preset`, pick
**Advanced** → Offensive, Defensive and Raid cooldowns show as Text, each sample line centered on
the screen's center line (not left-aligned), in a larger font than the other containers' text,
Offensive cooldowns green, Defensive cooldowns red and Raid cooldowns orange, each line with a thin
black glow behind it, nudged a pixel right and down (its settings: PRESETS-27), and no name label
above it; the three stacked down from about the window's top (where the skin picker opens too, the
upper middle of the screen), running down behind the window (where exactly: PRESETS-39), the last
line above the bottom edge. A skin change (`/am skin`) leaves those
colors alone. Pick **Healer** → its Raid cooldowns line looks the same, in the owner's size (36),
from about the window's top. Switch both to **Icons**
→ the call-outs stay Text and look the same. Not now → your containers back. Result:

**PRESETS-23. The picker's place. Client: Retail, at 1920 x 1080 and at your own size.** `/am
preset` → the window opens centered across the screen, its center about three quarters of the way
up: close it and confirm that the skin picker which follows opens on the same spot. Pick **Healer**,
then **Advanced**, each in Bars and Icons → the call-outs start at about the window's top and run
down behind it, at every size, which the owner accepts since round 4 (PRESETS-39; known,
`docs/known-limitations.md`). Drag the window → it moves and stays on screen. `/reload` with the window down, `/am preset` → it opens in the same place.
Result: owner reported pass (2026-12-25)

**PRESETS-24. The picker opens unlocked and in test mode, with lock and test buttons. Client: Retail,
then WoW Forever.** With the containers locked (`/am lock`) and test mode off, `/am preset` → the
containers show their drag handles and fill with sample auras, and the window's buttons read
**Containers: unlocked** and **Test mode: on** (owner, 2026-11-16: both as soon as it shows, the
first-run showing too). Click **Containers: unlocked** → the handles go away and it reads
**Containers: locked**; click it again → back. Click **Test mode: on** → the sample auras go and it
reads **Test mode: off**; click it again → on. Pick **Advanced** (test mode stays on), then click **Test mode: on** →
the preview ends with your containers back, as Not now would, and the window stays up. `/am lock`
and `/am test` typed with the window up → its buttons follow. Drag a previewed container somewhere
else, then **Apply** → it stays where you dropped it. Result:

**PRESETS-25. Apply locks and turns test mode off. Client: Retail, then WoW Forever.** `/am
preset`, pick **Intermediate**, leave the containers unlocked and test mode on, **Apply** (and accept
the confirm if one shows) → the window closes, the containers are locked (no handles) and test mode
is off. `/am unlock`, then `/am preset`, pick nothing, **Apply** → the same: locked, test mode off.
Result: owner reported pass (2026-12-25)

**PRESETS-26. Not now, the close mark, Escape and a `/reload` put the lock back. Client: Retail.** With the
containers locked, `/am preset`, pick **Healer**, then **Not now** → your containers back, test mode
off, and the containers locked again. `/am unlock`, then `/am preset`, pick **Healer**, then
**Not now** → test mode off and the containers still unlocked. Repeat both with the close mark and
with **Escape** → the same. With the window up, turn test mode on with its button (no pick) and
close it → test mode off. With the containers locked, `/am preset`, pick **Healer**, then `/reload`
with the window still up → after the reload your own containers are back, the window opens again,
and **Not now** leaves the containers locked. Result:

**PRESETS-27. The call-outs' glow. Client: Retail, then WoW Forever.** `/am preset`, pick
**Advanced** (Bars), **Apply** on a spare profile. Each of Offensive cooldowns, Defensive cooldowns
and Raid cooldowns: `/am test`, look at the sample lines → each letter has a thin black glow, offset
about a pixel right and a pixel down, and the lines read cleanly, with no heavy black block around
or between the letters (the round-2 complaint). Then select each on the Containers band, Text style
→ Text → **Glow**: Glow behind the text ticked; Glow color black, its class-color box unticked and
*Use the skin's color* unticked; Intensity 100%; Thickness (px) 2; X offset 1; Y offset -1. `/am skin`
to another skin → the glow stays black. Apply **Healer** the same way → its Raid cooldowns shows the
same glow and the same settings. Switch either to **Icons** and back before applying → the same.
The owner's list named three more glow values that the glyph glow retired and the panel no longer
shows, so there is nothing more to check (presets spec section 16.5). If the owner's own settings, from the screenshot that did not come through, differ
from these, record which. `/am test` off. Result:

**PRESETS-28. The focus stack stands on its own and grows up. Client: Retail, then WoW Forever.**
`/am preset`, pick **Advanced** (Bars) → Focus debuffs (mine) and Focus buffs (mine) sit one over the
other, Focus buffs (mine) above, in a column of their own under Player debuffs (all) and above
Target debuffs (all) and Target buffs (all); with sample auras both fill as stacked bars, and neither
spreads out sideways (the round-2 complaint). **Apply**, then on the Containers band select **[19] Focus
debuffs (mine)**, Layout → Position and growth → Attach to reads **Screen** (no container: the "None"
of the owner's request), growth up; **[20] Focus buffs (mine)** → attached to [19] Focus debuffs (mine), above
it. Neither is attached to Target buffs (all) or Target debuffs (all). Fill Focus debuffs (mine) (sample
auras) → Focus buffs (mine) moves up with it. In every preset, as bars, every bar container lays its
bars out one over the other, none side by side. Pick **Intermediate** (Focus debuffs (mine) alone)
and **Healer** (Your heals on focus, Dispellable by you on focus above it) → the same, each in its own
stack, Attach to **Screen** on its bottom container. Switch to **Icons** → the focus rows grow left
from their column's right edge, the stack still up. *Its clearance:* with Advanced (Bars) applied,
unlocked and `/am test` on, the focus stack's bottom edge stands clear above the far stack's top, a
clear gap (about 50 or more pixels at 1080 tall). Start dragging Focus debuffs (mine) and drop it
where it was, without moving toward the far stack → no snap highlight on Target buffs (all) or Target
debuffs (all), and Attach to still reads **Screen**. Repeat at a 768-tall UI (UI scale off). Record
any container that does highlight on such a small drag (the known pairs:
`docs/known-limitations.md`, presets). `/am test` off, `/am lock`. Result:

**PRESETS-29. Player debuffs lined up with the focus column. Client: Retail, then WoW Forever, at
1920 x 1080 and at your own size.** `/am preset`, pick **Advanced** (Bars), `/am test` → the left
edge of **Player debuffs (all)** lines up with the left edge of **Focus buffs (mine)** and **Focus
debuffs (mine)** below it, and of **Target buffs (all)** and **Target debuffs (all)** below them, on
one vertical line. Since round 4 the cluster hangs from the center line and moves left to fit
(PRESETS-38): at 1920 x
1080 with UI scale at 1, Player buffs (all)'s right edge about 10 pixels in from the right edge, and
Player debuffs (all)'s left edge about 493 in, with a small gap (about 2) between the two columns.
Pick **Intermediate** and **Healer** → Player debuffs (all) lines up with their focus column too.
Switch to **Icons** → the focus and far rows still start from that column, but Player debuffs
(all)'s row follows Player buffs (all)'s and lines up with them only while Player buffs (all)'s row
is full (PRESETS-32; known, `docs/known-limitations.md`, presets). The focus column no longer meets
the target column: the two have a clear gap. `/am test` off. Result:

**PRESETS-30. The Presets tab is on the General page. Client: Retail.** Open the settings (`/am`) →
the **General** page's tabs read Master controls, **Presets**, Spell categories, Dispel colors and
Skin, in that order. Open the **Containers** page → its General section has one
tab, General, and no Presets tab. On General → **Presets**, pick **Advanced** → it previews, the
status line reads "Previewing …", **Stop preview** puts your containers back, and **Apply preset…**
asks before it keeps (PRESETS-8 to PRESETS-12 run the rest from this tab). On a new profile the
first-run picker's footer reads "Change it later on the General page > Presets.", with "The skin picker opens
next." under its description.
Result: owner reported pass (2026-12-25)

The next six check the owner's round-3 feedback (presets spec section 17). The owner's screenshots
came from a 21:9 screen; run each at your own size, and at 1920 x 1080 where it says so.

**PRESETS-31. The right-hand cluster lined up. Client: Retail, then WoW Forever, at 1920 x 1080 and
at your own size.** `/am preset`, pick **Advanced** (Bars), `/am test` → from the right edge in:
Player buffs (all), its right edge about 10 pixels in from the screen's right edge (at 1920 x 1080
with UI scale at 1; on 21:9 further in, PRESETS-38) and its top about 90 down, Weapon enchants under it; Player debuffs (all) next to
it, the two tops level (PRESETS-32); under Player debuffs (all), on its left edge, the focus stack
(Focus debuffs (mine) at its bottom, about halfway down); under the focus stack the far stack (Target
debuffs (all) with Target buffs (all) above it), its left edge on the same line, with a clear gap
(about 50 pixels or more at 1080 tall) between the focus stack's bottom and the far stack's top; and
the target stack left of that column, a gap of about 104 pixels between the target stack's right
edge and the focus column's left edge. The target stack's bottom container stands level with the
player's stack's left of center, higher than the far stack's bottom line. The target stack's top
ends near Player debuffs (all)'s top: at 1080 tall about 18 pixels under it locked, and about 62
over it unlocked, as the picker opens it (its seven drag strips; known, `docs/known-limitations.md`,
presets); record where it ends at your size. The call-out block keeps the screen's center: at 1920 x
1080 the target column reaches about 77 pixels into the block's stored width, and the lines, sized
to fit, may clear it; on 16:10 and narrower
(and on 4:3 and 5:4 windows) it runs into it (known, the same file, with the figures); record by how
much at your size (on 21:9 only the stored width, about 14, PRESETS-38). Pick **Intermediate** and **Healer** → the same cluster with their containers
(no far stack: the target stack's base is the same line). Switch each to **Icons** → the same
columns, as icon rows. Every container stays on screen, Player buffs (all)'s right edge never at the
screen's edge. Not now → your containers back, `/am test` off. Result:

**PRESETS-32. Player debuffs attached to Player buffs. Client: Retail, then WoW Forever.** On a spare
profile, `/am preset advanced` → Apply. Select **[03] Player debuffs (all)** on the Containers band,
Layout → Position and growth → Attach to reads **[01] Player buffs (all)**, and the attach line reads
"Its Top right joins the Top left of '[01] Player buffs (all)'": the right side of Player debuffs
(all) against the left side of Player buffs (all), tops level. **[02] Weapon enchants** is still
attached under [01] Player buffs (all). `/am unlock`, drag Player buffs (all) a little → Player
debuffs (all) moves with it, and so does Weapon enchants; drag it back. `/am lock`. Apply **Simple**,
**Intermediate** and **Healer** the same way → the same attachment. `/am preset advanced icons` →
Apply → the same attachment in Icons: with `/am test` on, Player debuffs (all)'s row starts at the
left end of Player buffs (all)'s row, so with fewer buffs than fill that row it sits further right
than the focus column (known, `docs/known-limitations.md`, presets). `/am test` off. Result:

**PRESETS-33. Every bar is as wide as Player cooldowns. Client: Retail, then WoW Forever.** `/am
preset`, pick **Advanced** (Bars), `/am test` → every bar container's bars are the same length as
Player cooldowns', Player buffs (all) and Weapon enchants included (the round-3 complaint: they were
narrower). On a spare profile Apply it, then select in turn [01] Player buffs (all), [02] Weapon
enchants, [03] Player debuffs (all), [08] Player cooldowns, [11] Target debuffs (mine) and [19] Focus
debuffs (mine) and read `/am get container.bars.width` → the same number on each (240 at 1920 x 1080
with UI scale at 1). Apply **Simple**, **Intermediate** and **Healer** in Bars → the same width on
every bar container. In **Icons** each icon row still fills its column, its icons about 24 px. Result:

**PRESETS-34. Debuff bars by dispel type, every bar on a 50% background. Client: Retail, then WoW
Forever.** On a spare profile apply each of **Simple**, **Intermediate**, **Advanced** and
**Healer** in Bars. For each debuff bar container (Player debuffs (all), and where the preset has
them Target debuffs (mine), Focus debuffs (mine), Dispellable by you on target, Dispellable by you
on focus): Bar style → Bar → Fill → **Color by** reads **By dispel type**. Each buff bar container
reads **One color**. Five read **One color** in a color of their own, the owner's (PRESETS-42):
Player buffs, short and Target special (mine) dark gray, Target crowd control orange, Target
cooldowns, players tan, Weapon enchants purple. On every bar container,
buff or debuff: Bars → Background & border → Background → **Background opacity** reads 50%. `/am
test` → the debuff bars' fills take the General → Dispel colors of their samples (a sample with no
dispel type keeps the bar color), and the bars' backgrounds are see-through. `/am skin` to another
skin → Color by and Background opacity stay as they were. In Icons every one of these is an icon row
or Text, so the two settings do not show. Result:

**PRESETS-35. The numbered names. Client: Retail, then WoW Forever.** `/am preset`, pick
**Advanced** → the Containers band's container dropdown lists, in this order: [01] Player buffs
(all), [02] Weapon enchants, [03] Player debuffs (all), [04] Offensive cooldowns, [05] Defensive
cooldowns, [06] Raid cooldowns, [07] Player buffs, short, [08] Player cooldowns, [09] Player special
(mine), [10] Target special (mine), [11] Target debuffs (mine), [12] Target buffs (mine), [13] Target
crowd control, [14] Target cooldowns, players, [15] Target cooldowns, NPCs, [16] Target stealable,
[17] Target debuffs (all), [18] Target buffs (all), [19] Focus debuffs (mine), [20] Focus buffs
(mine); `/am containers` lists them in the same order. **Simple** → [01] Player buffs (all), [2]
Weapon enchants, [03] Player debuffs (all). **Intermediate** → those three, then [04] Player buffs,
short, [05] Player cooldowns, [06] Target debuffs (mine), [07] Target cooldowns, [08] Focus debuffs
(mine). **Healer** → the three, then [04] Raid cooldowns, [05] Player cooldowns, [6] Your heals on
target, [7] Dispellable by you on target, [8] Your heals on focus, [9] Dispellable by you on focus.
No number is skipped or repeated within a preset. Each in Icons too → the same names. A brand-new
profile's seed reads [1] to [3] as Simple does (INSTALL-2). On a non-English client the numbers are
the same and the name after each is in the client's language. Not now → your containers back.
Result: owner reported pass (2026-12-25)

**PRESETS-36. The unlock hint in chat. Client: Retail, then WoW Forever.** `/am preset` → close the
picker with **Apply** → chat prints one line, "[AM] Type /am unlock to enter unlock mode and move
your containers.", with the addon's cyan [AM] prefix. Open it again and close it with **Not now**,
then the window's close mark, then **Escape** → one such line each time, never two. With the window
up, `/am preset simple` → no line while its confirm is up; answer it (Apply, or Cancel) → one line.
On a new profile the first-run picker's close prints it the same way, before the skin picker shows.
With the window up, switch profiles (`/am profile <other>`) → the window goes down and no line
prints (that close is the addon's, not yours). Type `/am unlock` → the containers show their drag
handles; `/am lock`. Result:

The next five check the owner's round-4 feedback (presets spec section 18, which wins over sections
15 to 17). The owner's screenshots came from a 21:9 screen: run each at 2560 x 1080 (or your own
21:9 size) and at 1920 x 1080, with UI scale at 1, unless it says otherwise.

**PRESETS-37. The player stack nearer the center. Client: Retail, then WoW Forever.** `/am preset`,
pick **Advanced** (Bars), `/am test` → the player's stack (Player buffs, short; Player cooldowns;
Player special (mine)) stands left of the call-outs, where the owner's 2026-11-17 baseline put it:
its right edge 186 pixels left of the screen's center line and its left edge 426 left of it (at
1920 x 1080 from 534 to 774 pixels in from the left edge; at 2560 x 1080 from 854 to 1094), 14 into
the call-out column's stored left edge (200 left of the center line; the lines, sized to fit, are
narrower, so it clears them). Its base about 65% of the way down; it grows up. Pick
**Intermediate** (Player buffs, short, Player cooldowns) and **Healer** (Player cooldowns) → the same
column. Switch each to **Icons** → the rows start from that column's left edge and grow right, toward
the call-outs, and, locked, end short of them. Not now → your containers back, `/am test` off. Result:

**PRESETS-38. The target stack mirrors the player stack. Client: Retail, then WoW Forever.** `/am
preset`, pick **Advanced** (Bars), `/am test`. *At 2560 x 1080:* the target stack's left edge sits
186 right of the center line (1466 pixels in from the left edge), the mirror of the player stack's
right edge (PRESETS-37), and the rest of the right-hand cluster moved with it, every gap of
PRESETS-31 kept: the focus and far stacks 104 right of the target stack's right edge, on Player
debuffs (all)'s left edge (750 in from the right edge), Player debuffs (all) joined to Player buffs
(all), tops level, with about 2 between, and Player buffs (all)'s right edge about 267 in from the
screen's right edge, no longer near it. The target column reaches about 14 into the call-out
block's stored width, which the lines, sized to fit, clear. *At 1920 x 1080:* the cluster does not
fit at the mirror, so it moved left as one just far enough to keep Player buffs (all)'s right edge
about 10 in: the target stack's left edge 123 right of the center line (1083 in), every gap the
same, and the target column meets the call-out block as recorded
(known, `docs/known-limitations.md`, presets); record by how much. On a 16:10 or a 4:3 window →
the same rule, the cluster further left, no container off the screen. Pick **Intermediate** and
**Healer** → the same cluster with their containers. Switch each to **Icons** → the same columns,
as icon rows. Not now → your containers back, `/am test` off. Result:

**PRESETS-39. The call-outs at the picker's top. Client: Retail, then WoW Forever, at 1920 x 1080,
at a 768-tall UI (UI scale off) and at your own size.** `/am preset`, pick **Advanced** (Bars) → the
call-out block's top line starts at about the window's top edge (90 pixels down at 1080 tall, 12 at
768, 180 at 1440), much higher than before round 4, and the lines run down behind the window, which
the owner accepts; the block stays centered across the screen, in the owner's size (36) at 1080
tall, and its last line stays above the bottom edge. Drag the window away → the lines under it read
cleanly. Pick **Healer** → its Raid cooldowns line starts at the same height. Switch both to
**Icons** → the same. Not now → your containers back. On a spare profile apply Advanced, `/am test`
→ the call-outs sit at that same height with no window up. `/am test` off. Result:

**PRESETS-40. An existing player sees the picker once per account. Client: Retail, then WoW
Forever.** Copy `WTF/Account/<account>/SavedVariables/AuraMaster.lua` aside first. On SavedVariables
saved by a build before this one, with two or more profiles of your own (as PRESETS-19 sets up, or
any file whose `global` holds no `presets` entry), log in → the **Choose a preset** window shows
once, at this login, on the active profile, with your own containers on screen and unchanged, the
containers unlocked (PRESETS-24), and the footer reads "Change it later on the General page > Presets." (on
a profile whose skin picker was already closed, as an existing one's usually was). Opening it previews nothing. Pick **Advanced** → the preview, then **Not
now** → your containers back, unchanged, and `/am get global.presets.pickerSeen` reads true.
`/reload` → no picker. Switch to your other profile (`/am profile <other>`) → no picker. Log in
another character of the same account that uses one of these profiles → no picker. Put the copy back and repeat, closing with the
window's close mark, then with **Escape** → the same each time. Put it back once more, pick
**Simple**, **Apply** → a confirm names your container count; **Cancel** → nothing changes; Apply
again and accept → Simple replaces your containers, and the picker never shows again on any profile.
General → Master controls → **Defaults** → `/am get global.presets.pickerSeen` still reads true.
Put the copy back when done. Result:

**PRESETS-41. A brand-new install sees it once, and combat holds it. Client: Retail.** Move
`AuraMaster.lua` out of the SavedVariables folder and log in → the picker shows once (PRESETS-2);
close it with **Not now** → `/reload`, then log out and back in → no picker either time. A new profile
(Profiles → type a name) still offers it once, as before (PRESETS-1). *Combat:* `/am reset
global.presets.pickerSeen`, hit a training dummy and `/reload` while still in combat → after the
loading screen no picker while combat lasts; stop and let combat end → the picker shows then, with
no Lua error. Close it. Put your own `AuraMaster.lua` back. Result:

**PRESETS-42. Advanced is the owner's SmokeTest profile. Client: WoW Forever, then Retail.** On
the owner's own screen (3440 x 1440, UI scale 1.2), on a spare profile: `/am preset advanced` →
**Bars** → Replace → `/am test`. Compare with the SmokeTest profile (Profiles → SmokeTest, `/am
test`, then back): every container in the same place. Select each head and read Layout → Position:
**[01] Player buffs (all)** Center on Center, 992, 490; **[07] Player buffs, short** -340, -170;
**[10] Target special (mine)** 340, -170 (both Center on Center); **[04] Offensive cooldowns** Top
on Top, 0, -140; **[17] Target debuffs (all)** Bottom left on Top, 589, -822; **[19] Focus debuffs
(mine)** 589, -611. The player stack, bottom up, [07], [08], [09]; the target stack [10] to [15]
([16] Target stealable is stored off). Select **[08] Player cooldowns** → attached to [07], its own
point **Bottom**, the other's **Top**, X and Y 0; **[03] Player debuffs (all)** Top right to Top
left, X 0; **[05] Defensive cooldowns** and **[06] Raid cooldowns** Automatic, X and Y 0; **[18] Target buffs (all)** Bottom left to
Top left, its icons 24. Bar colors, Fill → Color by **One color**: [07] and [10] dark gray, [13]
Target crowd control orange, [14] Target cooldowns, players tan, [02] Weapon enchants purple;
Player debuffs (all), Target debuffs (mine) and Focus debuffs (mine) **By dispel type**; every
other bar the default blue. Apply **Simple**, **Intermediate** and **Healer** in Bars → the corner
group, the player stack's and target stack's bottom containers at the same three places, Weapon
enchants purple, Player buffs, short gray where the preset has it. Each preset in **Icons** → every
icon row's icons about 24, each member flush on the one before it from the side its row starts. No
Lua error. `/am test` off. Result:

**PRESETS-43. An icon row's side follower stays beside the whole row. Client: WoW Forever, then
Retail.** On a spare profile: `/am preset advanced` → **Icons** → Replace → unlock → `/am test`.
**[01] Player buffs (all)**'s drag strip spans its whole row (its Per row count of icons), not one
icon plus its name, and **[03] Player debuffs (all)** sits left of that whole row, its strip level
with [01]'s and its icons level with [01]'s, though [01] shows fewer icons than a full row. **[02]
Weapon enchants** under [01] overlaps nothing of [03]. Select [03] → Layout → Position: Top right
to Top left of [01], X and Y 0; set the two points to **Right** and **Left** → [03] stays beside
the whole row, centered on [01]'s first row; set them to **Top left** and **Top right** → [03] moves
to [01]'s right, as before. Back to Top right / Top left. Lock → `/am test` off: with fewer buffs, or
none, [03] does not slide toward the screen edge. Apply **Simple**, **Intermediate** and **Healer**
in Icons → the same for their Player debuffs (all). No Lua error. Result:

**PRESETS-44. The picker's footer is the library's. Client: Retail, then WoW Forever.** `/am preset`
→ along the window's bottom edge a footer about 24 px tall with no band of its own (the window's
background shows through), a thin rule along its top meeting the window's edges, and the line
"Change it later on the General page > Presets." in the muted gray, left-aligned, whole on one line with no
"..." (the same on a new character's first-run showing, where "The skin picker opens next." is a line
of its own under the description instead, PRESETS-2). **Apply** and **Not now** end a small gap
above the rule, nothing drawn under it. Switch the skin (General → Skin) to **Glass** and to **WoW
Forever** → the rule and the line take each skin's colors, the footer's height stays the same. The
window's other text, tooltips and buttons are as before. No Lua error. Close it with **Not now**.
Result: owner reported pass (2026-12-25)

**PRESETS-45. The picker's title marks (AD-86-AM, LibKa0s#86). Client: Retail, then WoW Forever.**
`/am preset` → in the title bar's top-right corner, left to right, a gray gear and the close X, the
same size, level with each other and with the title "Choose a preset", the title not running under
them. Hover the gear → "Open settings" above it, in the skin's tooltip title color, and the gear
lights in the skin's link color (orange under Ka0s Default); move off → gray again. Hover the X →
"Close" above it, and it lights red. Pick **Intermediate** (the preview shows), then click the gear →
the picker closes as **Not now** does (the preview is restored, test mode off, the lock put back, one
unlock hint in chat) and Aura Master's settings open, not under the picker; `/am preset` again → it
opens, so the gear counted as a close. On a new character's first-run showing, the gear opens the
settings with no skin picker over them (the skin picker is MODAL too and stays due); `/reload` → the
skin picker is offered then, and a **Not now** close of the picker still offers it at once. Switch the skin to **Glass** and **WoW Forever** → the gear and the X
take each skin's rest and hover colors. Fail: a blank gear, the gear right of the X, the settings
opening under a picker still up, the skin picker covering the settings the gear opened, a second
unlock hint, or a Lua error. Result:


**PRESETS-46. The restacked towers in the preview (the owner's 2026-11-23 feedback). Client: Retail,
then WoW Forever.** `/am preset`, pick **Advanced** in **Bars** → the player stack left of center, top
to bottom: **[09] Player buffs, short** (blue, as Player cooldowns' bars were), **[08] Player
cooldowns** (tan, Target cooldowns, players' color), **[07] Player special (mine)** (#393939, a dark gray) at the
bottom, its title bar under its bars as before. The target stack right of center, top to bottom:
**[15] Target buffs (mine)** (blue), **[14] Target debuffs (mine)** (dispel colors), **[13] Target
cooldowns, NPCs** (tan), **[12] Target cooldowns, players** (tan), **[11] Target crowd control**
(orange), **[10] Target special (mine)** (#393939, the same dark gray) at the bottom. At the bottom right, **[18] Target buffs (all)** above **[17] Target debuffs (all)**, as before;
in unlock mode **[17]** → Layout reads attached to **[18]**, its Top left to the Bottom left, and
**[18]** placed on the screen. Every bar 240 wide (hover the edges in
unlock mode, or Bars → Width reads 240), the same height as before. Pick **Intermediate** → its player
stack: **[05] Player buffs, short** (blue) over **[04] Player cooldowns** (tan); its target stack:
**[07] Target debuffs (mine)** over **[06] Target cooldowns** (tan). Pick **Healer** → **[05] Player
cooldowns** tan. Close with **Not now** → your own containers come back. Fail: a tower in the old
order, a gray Player buffs, short, a blue cooldown bar, a bar wider or narrower than 240, or a Lua
error. Result:

**PRESETS-47. A fresh Advanced apply. Client: Retail, then WoW Forever.** On a spare profile,
`/am preset advanced bars` → confirm → the twenty containers as PRESETS-46 shows them, now stored:
Containers → the list reads [01] to [20] in order, [07] Player special (mine), [08] Player cooldowns,
[09] Player buffs, short, [10] Target special (mine), [11] Target crowd control, [12] Target
cooldowns, players, [13] Target cooldowns, NPCs, [14] Target debuffs (mine), [15] Target buffs (mine),
[16] Target stealable (off), [17] Target debuffs (all), [18] Target buffs (all). **[17]** → Layout →
attached to **[18]**, Top left to Bottom left, flush; **[18]** on the screen; add debuffs and buffs
on a target dummy → [18] grows down and pushes [17] down, nothing overlaps. **[08] Player cooldowns** → Layout → attached to **[07]**; **[09]** to
**[08]**; **[11]** to **[10]**, and up the target tower to **[16]** on **[15]**. Bars → Width 240 on
every bars container. `/reload` → the same. On a screen other than 1920 x 1080 (or at another UI
scale) the bars are still 240 wide and the stacks still sit where the screen puts them; the focus and
far stacks line up with Player debuffs (all)'s left edge (this supersedes PRESETS-42's 266-wide bars
and its focus and far stacks at 589). Fail: a wrong order, a member attached to the wrong container,
a width other than 240, or a Lua error. Result:

**PRESETS-48. An existing Advanced profile after the upgrade (schema v23 and v24). Client: Retail.** On the
SmokeTest profile (built by Advanced before this change and not rearranged since), log in on the new
build → no Lua error; the player tower now reads, top to bottom, [09] Player buffs, short (blue),
[08] Player cooldowns (tan), [07] Player special (mine) (#393939), standing where the tower stood (its bottom
bar where [07] Player buffs, short was); the target tower [15] Target buffs (mine) down to [10]
Target special (mine) (#393939), [13] Target cooldowns, NPCs tan; the far pair turned round, [18]
Target buffs (all) on the screen where its top was and [17] Target debuffs (all) under it; every preset bar 240 wide where it was 266
or 267; the focus and far stacks' bottom containers moved right onto Player debuffs (all)'s left
edge (589 to 629 on a 1200-tall UI), where you had not moved them. Each container kept its spells: open **[09] Player buffs, short** → its whitelist and filters
are the ones Player buffs, short had. A container you had recolored, resized or moved off its tower
keeps what you gave it (`/am debug on`, `/reload`: the `[Migrate] v23 profile` and `v24 profile` lines count what was
left as you set it). The hand-built Default profile is unchanged. Fail: a container that lost its
spells or settings, a tower left half-restacked, a changed field you had set yourself, or a Lua
error. Result:

**PRESETS-49. An existing profile after the upgrade (schema v23 and v24). Client: WoW Forever.** Also on a client that ran the
first v23 build (stamped 23): the special colors and the far pair still change, from v24. Log in on the
new build with the Forever account → no Lua error. **Default** (the owner's, Player special (mine)'s
own dark color and the 240 widths set by hand): the towers restacked as PRESETS-48, Player special
(mine) keeps its own dark color (already #393939), [10] Target special (mine) turns #393939, [08] Player cooldowns and [13] Target cooldowns, NPCs tan, [09]
Player buffs, short blue, Target stealable 240, every other width as it was; the player tower's head,
now [07] Player special (mine), is anchored where [07] Player buffs, short was (the frame you
attached it to). **DefaultBackupv2** (rearranged by hand): its order and numbers stay, only [08]
Player cooldowns turns tan. **SmokeTest** (Target stealable renamed [15]): the player tower
restacks, the target tower keeps its order and numbers, [15] Target cooldowns, NPCs turns tan, the
widths go to 240 but Target stealable's, and its focus and far stacks move onto Player debuffs (all)'s
left edge (589 to 629), [10] Target special (mine) and [07] Player special (mine) #393939, and the far
pair turns round as PRESETS-48 says; in Default they hang from the frames you picked and stay, as
does Default's far pair. Switch through **SmokeTest2** to **SmokeTest5** → each
restacked, recolored and resized as Appendix A of the restack spec lists. Fail: any difference from
that appendix, or a Lua error. Result:

**PRESETS-50. A preset applied over an upgraded profile. Client: Retail, then WoW Forever.** On the
profile PRESETS-48 or PRESETS-49 upgraded, `/am preset advanced bars add` → confirm → twenty more
containers, each named with a " (2)" suffix, in the new order and colors; `/reload` → the upgrade
does not run again and none of the twenty changes. Fail: the step touching the added containers or
the upgraded ones a second time, or a Lua error. Result:

**PRESETS-51. The preset picker keeps its gear (FB-AM-01, standard v2.119.0, LibKa0s v1.112.0).
Client: Retail, then WoW Forever.** The new rule gives every window but a companion a settings gear; the
preset picker is not a companion (it opens at first run, not from a control on another window). Open it
(`/am preset` with no name) → its title band carries the gear and the
close, the gear closes the picker as Not now does and opens Aura Master's settings. `/am unlock` → every
container's strip still carries its gear. Open the debug console's **Copy** → the copy window carries the
close alone (a companion of the console). Fail: a picker or strip without its gear, a gear on the copy
window, or a Lua error. Result:

**PRESETS-52. The preset picker's selected preset reads apart (FB2-AM-01, standard v2.120.0, LibKa0s
v1.113.0). Client: Retail, then WoW Forever.** Open the picker (`/am preset` with no name) → open its
preset dropdown → the selected preset (Simple) is drawn in Ka0s Default's gold, and every other preset
in the plain menu text. Pick **Advanced** and open the dropdown again → Advanced is now the one in gold.
**Not now**, then `/am skin` → **Azeroth** → `/am preset` → open the dropdown → the selected preset is
gold, not the parchment text the other rows wear. The same with **Obsidian** → the selected preset is
gold, not that skin's accent. On WoW Forever do it first under the default **WoW Forever** skin → the
selected preset is gold, not the skin's tan accent. Fail: a selected preset drawn like its neighbors, or
in a skin's accent instead of gold, in any skin, the old preset still marked after a pick, or a Lua
error.
Result: owner reported pass (2026-12-25)

**PRESETS-53. A preset's icon rows draw no time text (the owner's 2026-11-26 request). Client: Retail,
then WoW Forever.** On a spare profile, `/am preset advanced bars` → confirm → target a player or NPC
with buffs and debuffs → [18] Target buffs (all) and [17] Target debuffs (all) show their icons, each
with its swipe and stack count and no time text under it (no "1..."). Open [17]'s Icon style →
**Time text** → **Show** is off; tick it → the time text comes back; untick it. `/am preset intermediate
icons` → confirm → every icon row shows no time text. Create a container by hand and set its style to
Icons → its **Show** is on and its icons carry the time text. Fail: a preset icon row with time text,
a hand-made icon container without it, or a Lua error. Result:

**PRESETS-54. An existing profile after schema v25. Client: Retail, then WoW Forever.** Before
updating, on a spare profile made with Advanced (Bars): leave [18] Target buffs (all) as it is, turn
[17] Target debuffs (all)'s Icon style → **Time text** → **Show** off, and rename a copy of either to
something without its number. Log in on the new build → no Lua error. [18] shows no time text and its
**Show** is off; [17] stays off; the renamed copy keeps its time text; every bar container is as it
was. `/reload` → nothing changes again. Fail: a renamed or hand-made icon container losing its time
text, a preset icon row still showing it, or a Lua error. Result:

## WoW Forever

Every check here names its client. Most run on a live **WoW Forever** client (1.60.1, interface
16001), where the client keeps its own `WTF` and draws its own frames; FOREVER-15 runs on **Retail**,
to show the port changed nothing there. Every rule of [Before you start](#before-you-start) holds:
no Lua error and no taint warning. Design of record:
`docs/superpowers/specs/2026-11-14-auramaster-forever-port-design.md`; what serves which client:
`docs/module-map.md` → *Per-client features*.

**Code:** `AuraMaster.toc` (the two-number `## Interface:` line and the Forever files' load order),
`core/Compat.lua` (`ClientKey`, `ForClient`), `core/SkinSetup.lua` (`NS.DEFAULT_SKIN`),
`defaults/Categories.lua` (`seeded`, the gate), `defaults/Categories_Forever.lua`,
`defaults/CastToAura_Forever.lua`.

**Setup.** Link the checkout into the Forever client once, from an elevated Windows prompt, then fully
restart the client:
`mklink /d "G:\Games\Blizzard\World of Warcraft\_forever_\Interface\AddOns\AuraMaster" "D:\Profile\Users\Tushar\Documents\GIT\AuraMaster"`.
Forever's SavedVariables are `_forever_/WTF/Account/ACCOUNT/SavedVariables/AuraMaster.lua`. Props: a
character of each class you can reach (a warrior, a mage, a paladin and a priest cover most checks), a
training dummy, a dungeon with a boss for FOREVER-9, and an oil or a sharpening stone for FOREVER-13.
The token and flag checks (FOREVER-6 to FOREVER-10) are measurements: record what drew, matched or
not, because whether a Blizzard token ever matches on Forever cannot be seen offline. A token that
never matches is gated to Retail as a follow-up, with that `Result:` line as its evidence. What each
category matched is recorded on the probe sheet, `docs/forever-probes.md` (P1 to P5).

**FOREVER-1. The AddOns list. Client: WoW Forever.** At character select → **Ka0s Aura Master** is
listed with its logo and is **not** marked *Out of date*, and "Load out of date AddOns" does not need
to be ticked for it to load. Result:

**FOREVER-2. A fresh install loads clean. Client: WoW Forever.** With no `AuraMaster.lua` in
Forever's SavedVariables, log in → no Lua error, and the Simple preset's three containers and the
preset picker appear as INSTALL-2 describes.
`/am debug on` → the console's `[Init]` line reads the current schema, `schema v<N>` with N the
last step in `core/Database.lua`'s `SCHEMA_STEPS` (`NS.SCHEMA_VERSION`), and names no error. `/am`,
`/am help` and `/am diagnostics` answer, and the settings panel draws General, Containers and Profiles
with no error. `/reload` → the same. Result:

**FOREVER-3. The default skin on a fresh profile. Client: WoW Forever, then Retail.** On Forever,
create a profile on the Profiles page → `/am get skin.skin` reads `forever`, and General → Skin shows
**WoW Forever** selected; the bars, the strips and the settings pages wear it. Pick Ka0s Default, then
WoW Forever again → the HUD and the panel repaint each time, with no error. On Retail, a fresh profile
reads `ka0s` (Ka0s Default), as before. Result:

**FOREVER-4. A rank-1 spell's aura shows in a buff container. Client: WoW Forever.** Make a player
buff container (`/am new`), and on its Filters → Categories set only **Group buffs** to Show. Have
rank 1 of Power Word: Fortitude (1243), Mark of the Wild (1126) or Arcane Intellect (1459) put on you
(a low-level caster, or rank 1 from the spellbook) → the container draws it with its icon and timer.
Then the highest rank you can get → it draws as well, because every rank ships. General → Spell
categories → *Group buffs* lists the ranks by name and id. Result:

**FOREVER-5. The spell categories hold Forever's spells. Client: WoW Forever.** General → Spell
categories → *Defensive cooldowns* lists only spells this client has (Shield Wall, Divine Shield, Ice
Block, Evasion, Barkskin and the rest). No list under Spell categories names a Retail-only spell such
as Die by the Sword, Icebound Fortitude, Fortifying Brew, Blur or Obsidian Scales (the editor draws
one list per category sorted by name, with no class groups; the class keys are pinned by
`tests/test_categories_clients.lua`). On a warrior, Shield Wall → a player buff container with
**Defensive cooldowns** on Show draws it. Polymorph the dummy (any rank) on a mage → a target debuff
container with **CC Loss of Control** on Show draws it; Frost Nova it → **CC Root** draws it;
Hamstring it on a warrior → **CC Snare** draws it. Result:

**FOREVER-6. Big defensives and External defensives. Client: WoW Forever.** On a player buff
container set only **Big defensives (Blizzard)** to Show. On a warrior pop Shield Wall; on a paladin
Divine Shield; on a mage Ice Block → record for each whether it draws. Set only **External defensives
(Blizzard)** to Show and have a paladin cast Blessing of Protection or Blessing of Sacrifice on you →
record whether it draws. Result:

**FOREVER-7. Important. Client: WoW Forever.** On a player buff container and a target debuff
container, set only **Important (Blizzard)** to Show, and play through a few pulls and a dungeon
boss → record every aura it ever drew, or that it drew none. Result:

**FOREVER-8. Crowd control. Client: WoW Forever.** On a target debuff container set only **Crowd
control** (the Blizzard token row, not the CC spell categories) to Show. Polymorph a mob on a mage,
Hammer of Justice it on a paladin, Fear it on a warlock → record for each whether it draws. Then the
same with **CC Loss of Control** alone on Show, for comparison. Result:

**FOREVER-9. Boss, Role and Priority debuffs. Client: WoW Forever.** In a dungeon with a boss that
debuffs the party, on a player debuff container set only **Boss debuffs** to Show, then only **Role
debuffs**, then only **Priority** → record for each whether anything drew during the boss fight and
what. Result:

**FOREVER-10. The dispel, raid and source rows. Client: WoW Forever.** On a player debuff container,
grouped with a healer, have a dispellable debuff put on you (a magic debuff from a caster mob, a
poison or a curse) → record which of **Raid (you can dispel)**, **Raid in combat**, **Dispellable by
your group**, **Dispellable by anyone** and **Has a dispel type** draw it, each set alone to Show.
On the same container, record **From non-players** against **From any player**, each set alone to
Show, on a debuff from a mob and on one from a player (a duel, such as a warlock's curse). On a
target buff container on a mob with a buff, record **Stealable / purgeable** and **Castable/
Dispellable by you** (a priest's Dispel Magic or a shaman's Purge as the class to test with). On a
player buff container, record **Cancelable** on any self buff. Result:

**FOREVER-11. A gated category is absent. Client: WoW Forever.** Build 1.60.1.71619's data gates no
category: `NS.CategorySeedsForever.EMPTY` is empty, so this check confirms the full set and is the
one to re-run when a re-derive gates a key. Filters → Categories → the spell-category grid lists all
eleven buff categories on a buff container and CC Loss of Control, CC Root, CC Snare and Racials on a
debuff container, and General → Spell categories lists the same, each with its spells, and no empty
row and no row named by a raw key. `/am select` a buff container, `/am get
container.filter.categories.stances` → it answers a state. Once a key is gated: the same grid and
list do not show it, `/am get container.filter.categories.<key>` answers "Setting not found", and a
profile copied from Retail that set it loads with no error. Result:

**FOREVER-12. Hiding the Blizzard buff and debuff frames. Client: WoW Forever.** General → Master
controls → **Hide Blizzard buffs** → Forever's default buff frame goes, with its weapon enchants;
**Hide Blizzard debuffs** → its default debuff frame goes. Untick → both return. In combat, `/am set
hideBlizzardBuffs true` → chat prints the "will apply when combat ends" line once and it applies when
combat ends (PANEL-20). `/reload` with both ticked → both stay hidden. Result:

**FOREVER-13. Weapon enchants. Client: WoW Forever.** Apply an oil or a sharpening stone to your
weapon → a player buff container with **Weapon enchants** on Show draws it with the weapon's name and
a timer (FILT-40). `/am new enchants` → a container that draws only the enchant. Right-click it →
the enchant is canceled. Result:

**FOREVER-14. A typed Forever cast id is rewritten to its aura. Client: WoW Forever.** On a warrior,
General → Spell categories → pick a buff category → **Add a spell**, type `2687` (Bloodrage) → the
entry appears as **29131**, and chat says Bloodrage (2687) is cast but the aura it applies is
29131, "added 29131 instead". Then type `19750` (Flash of Light) → it is stored as typed, and chat
lists the same-named auras to choose from (412020 among them, a rune's id) and picks none. Remove
both. Result:

**FOREVER-15. Retail regression: the categories and lists are unchanged. Client: Retail.** On Retail,
with the build that carries the port → no Lua error at login. Filters → Categories shows the same
rows in the same order as before the port, and General → Spell categories → *Defensive cooldowns*
still holds Retail's spells, Retail-only names such as Die by the Sword, Icebound Fortitude,
Fortifying Brew, Blur and Obsidian Scales included. FILT-20's Corruption still becomes 146739. A fresh profile wears Ka0s Default
(FOREVER-3). Result:

**FOREVER-16. Placeholder names and icons (TS-1 of `docs/test-sim/2026-12-09/`). Client: WoW
Forever.** With a buff, a debuff and an enchants-only container (`/am new enchants`), `/am test` →
every placeholder shows a WoW Forever spell's name and its own icon, and none is a question mark, a
blank icon or *Unknown spell*: Power Word: Fortitude, Power Infusion, Shield Wall, Lightning Shield and
Well Fed on the buffs; Shadow Word: Pain, Curse of Tongues, Devouring Plague, Deadly Poison, Rupture
and Mortal Strike on the debuffs; Windfury Weapon, Flametongue Weapon and Instant Poison on the
enchants. On a debuff Icons container, turn **Dispel border** on → each typed placeholder draws its
type's edge, Rupture's Bleed included (record the Bleed edge's color: it answers the palette question
on this client). Open a Text container's Text tab → its Preview box reads Lightning Shield. CONT-19
and CONT-21 stay Retail rows. Result: pass (owner-marked 2026-12-10)

## Library-absent install

**DEGRADED-1. Without the launcher libraries.** Rename `libs/LibDBIcon-1.0` aside, `/reload` → one
chat line naming Aura Master and the missing library, no error frame, and the addon otherwise works.
Rename `libs/LibDataBroker-1.1` aside too, `/reload` → the same. Put both back. Result: pass (owner-marked 2026-10-10)

**DEGRADED-2. Test mode without LibKa0s (TS-2 of `docs/test-sim/2026-12-09/`). Client: Retail, then
WoW Forever.** Quit the client, rename `libs/LibKa0s` aside, start it and log in → the chat line
naming the missing library. `/am test` → every container draws its placeholders, and each container
at the top of its chain shows a small TEST just above its placeholder block, outside it,
covering no placeholder; a container joined below another shows none of its own. `/am test off` →
every TEST goes with the placeholders. Quit, put the folder back. Fail: placeholders with no TEST
above them, a TEST over a placeholder, or a Lua error. Result: pass (owner-marked 2026-12-10)

## Non-English client

Only the enUS locale ships, so the addon's own words stay English on every client; the spell names
it shows come from the client. Run these on a non-English client (a language pack on the PTR, or a
non-English account).

**LOC-1. Spell names come from the client.** Log in with the starter set → no Lua error. `/am test`
→ the placeholders show their spells' names in the client's language, each with its real icon. General
→ Spell categories → *Defensive cooldowns* → the starter spells read in the client's language, sorted
by name with case ignored for the plain letters A to Z; a name that starts with an accented or
non-Latin letter sorts after every name that starts with a plain one (the list sorts the lowercased
names byte by byte, not by the language's alphabet). A Text container on your buffs shows the live aura names in the client's
language. The addon's own labels, chat lines and the `$dispeltype$` word are English, with no raw key
and no blank label. Result: pass (owner-marked 2026-10-10)

**LOC-2. Adding a spell by its localized name.** On General → Spell categories → **Add a spell**, type
the client-language name of a spell in your spellbook → it is suggested, and Enter adds it with its
icon. Type the same spell's English name → record whether it resolves. Its id and a shift-clicked link
add it either way. Result: pass (owner-marked 2026-10-10)

## Window fade (LibKa0s#98)

The fade (FF-2 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, LibKa0s v1.134.0):
every window and display this addon shows or hides itself fades through the library's fader, with
the profile's General > Window settings. Each check names its clients. Start each one with the
Window tab at its defaults (on, 0.2 s, 0.2 s) unless it says otherwise.

**FADE-1. The Window tab. Client: Retail, then WoW Forever.** Open the settings, General → the tabs
read Master controls, Presets, Spell categories, Dispel colors, **Window**, Skin. Window holds **Fade
windows and displays** (ticked), **Fade-in duration (s)** and **Fade-out duration (s)** (both 0.2,
sliders 0 to 1 in 0.05 steps), each with its tooltip. Untick the checkbox → both sliders gray out;
tick it → they come back. `/am get general.fadeIn` answers 0.2; the page's Defaults puts all three
back. Result: pass (owner-marked 2026-12-16)

**FADE-2. The preset picker fades in. Client: Retail, then WoW Forever.** Out of combat, `/am preset`
→ the preset picker appears from nothing to full opacity over about a fifth of a second, not at
once. Set Fade-in duration to 1 and repeat → the fade takes about a second. Result: pass (owner-marked 2026-12-16)

**FADE-3. The preset picker fades out. Client: Retail, then WoW Forever.** With the picker up, press
**Not now** → it fades out over about a fifth of a second, then is gone; chat shows the unlock hint
once, and the skin picker (when due) opens once, not twice. Repeat with the close mark and with Escape
→ the close mark fades it out; Escape hides it at once (the client's own close), and each prints the
hint once. Result: pass (owner-marked 2026-12-16)

**FADE-4. A reversal by a double toggle. Client: Retail.** Set Fade-out duration to 1. `/am preset`,
press **Not now**, and before it has faded type `/am preset` again → the window comes back up from the
opacity it had reached (it never disappears and does not restart from nothing) and is fully usable;
then press Escape → it closes as a normal close (the unlock hint once). Result: pass (owner-marked 2026-12-16)

**FADE-5. 0 s shows and hides at once. Client: Retail.** Set both durations to 0. `/am preset` → the
picker appears at once at full opacity; **Not now** → it is gone at once. Result: pass (owner-marked 2026-12-16)

**FADE-6. The fade switched off. Client: Retail, then WoW Forever.** Untick **Fade windows and
displays** (durations left at 0.2). `/am preset` and **Not now** → the picker appears and goes at once.
`/am debug` twice → the debug console opens and closes at once. Tick it again → both fade again.
Result: pass (owner-marked 2026-12-16)

**FADE-7. A container fades in on the stand-up, at its own opacity. Client: Retail, then WoW
Forever.** Give a container that shows auras a Layout opacity of 50% and set Master opacity to 80%.
Out of combat, `/am disable` → every container disappears at once (no fade-out). `/am enable` → the
containers fade in over about a fifth of a second, the chosen one ending at 40% opacity (not at full
and not jumping), the others at 80%. Result: pass (owner-marked 2026-12-16)

**FADE-8. A container is never shown in combat. Client: Retail.** `/am disable`, enter combat (a
target dummy), `/am enable` → no container appears in combat and no Lua error; leave combat → they
fade in. Visibility rules (In combat only) and target swaps still show and hide auras at once: they
are the aura engine's, not a window's show. Result: pass (owner-marked 2026-12-16)

**FADE-9. The library's windows follow the setting. Client: Retail.** With the defaults, `/am debug`
→ the console fades in; `/am debug` again → it fades out; its **COPY** window fades in and out too.
`/am perf start` and open the perf panel → it fades in and out. Set Fade-out duration to 1, close the
console with `/am debug` and reopen it at once → it comes back from where it was, not hidden. Result: pass (owner-marked 2026-12-16)

**FADE-10. Test mode fades the placeholders in. Client: Retail, then WoW Forever.** With the Window
tab at its defaults, out of combat, `/am test` → each container's placeholders appear from nothing over
about a fifth of a second, while the amber test-mode strip is there at once. Set Fade-in duration to 1
and repeat → the fade takes about a second. Untick **Fade windows and displays** → they appear at once.
`/am test off` → the placeholders go at once and the live auras are back, never both drawn together.
`/am test`, then `/am test full` while on → the full set draws with no second fade. The General >
Master controls **Test mode** checkbox, the launcher menu's **Test mode** entry, the preset picker's
test button and a preset preview fade the placeholders in the same way. Result: pass (owner-marked 2026-12-17)

**FADE-11. The stand-up fade on placeholders. Client: Retail, then WoW Forever.** A check of FADE-7's
fade that needs no live auras. Give a container a Layout opacity of 50% and set Master opacity to 80%.
Out of combat, `/am test`, then `/am disable` → every container and its placeholders go at once, no
fade-out. `/am enable` → the containers come back with their placeholders (test mode is still on),
fading in over about a fifth of a second, the chosen one ending at 40% opacity and the others at 80%,
each fading once (not a slower, doubled ramp). `/am test off` ends it. Result: pass (owner-marked 2026-12-17)

**FADE-12. Tool window scale (RV-AM, LibKa0s#167). Client: Retail, then WoW Forever.** Settings → General →
Window → a fourth row, **Tool window scale**, 0.5 to 2, at 1. Set it to 1.5 with the debug console open (`/am
debug`) → the console grows around its own center. Open the copy window (the console's **Copy**), the
performance panel (`/am perf`) and the skin picker (`/am skin`) → all are larger, and each opens where it did
before. No container changes size, nor does the preset picker (`/am preset`). Fold the console → its title bar
stays put. Set the row back to 1 → every open one returns to its size. At scale 2, on the smallest screen you
use, the console's title bar and close mark can still be reached; drag it, `/reload`, open it → it is on screen.
Fail: a window that jumps, one that opens somewhere else or off screen, a close mark out of reach, or a Lua
error. Result: pass (owner-marked 2026-12-29)

**FADE-13. A composed row's tooltip says its default (RV-AM, LibKa0s#168). Client: Retail, then WoW Forever.**
Hover three rows the library composes: General → Master controls → Master scale ("Default: 1."), General →
Window → Fade-in duration ("Default: 0.2 seconds.") and, on a container drawn as bars, Containers → Bars →
Background opacity ("Default: 100%."). Each tooltip gives the default once, and before any "Needs ..." line.
Fail: no default, the default twice, or a Lua error. Result: pass (owner-marked 2026-12-29)

**FADE-14. Tool window scale names this addon's windows (R2-AM, LibKa0s#179). Client: Retail, then WoW Forever.**
Settings → General → Window → hover **Tool window scale** → "Scales this addon's debug console, copy, performance
and skin picker windows. Separate from Master scale.", then "Default: 1." Open each: `/am debug`, the console's
**Copy**, `/am perf` and `/am skin`. Fail: an export, simulator or icon window named, one of the four missing, or
a Lua error. Result:

## Pending sign-off

On 2026-10-10 the owner marked every check in this
file as passed, recorded on its `Result:` line as `pass (owner-marked 2026-10-10)`; a check that already carried a dated owner pass
keeps it. A check added or rewritten after that date is listed here until its `Result:` line records
a pass. The last ones, INSTALL-10, DIAG-21, DIAG-22, CONT-26 and FILT-64 (the LibKa0s v1.75.0 re-vendor)
and CONT-27 (the preview-mode test marker), passed on 2026-10-23.

On 2026-10-24 the owner reported that every check of the keybindings, settings layout and frame
layering run passed: LAYER-1 to LAYER-6, SETLAYOUT-1 to SETLAYOUT-8 and SETLAYOUT-9, each recorded
on its `Result:` line as `pass (owner-marked 2026-10-24)`.

On 2026-10-30 the owner reported that every check of the skinning rollout (Ka0sAddonsCommonTasks
`docs/2026-10-29-SKINNING_ROLLOUT/`, AM-01 to AM-05) and its library follow-ups (Ka0sAddonsCommonTasks
`docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, AM-RV to AM-02, LibKa0s v1.81.0) passed: SKIN-1 to SKIN-25,
PANEL-2, SETLAYOUT-1 and LAYOUT-31, each recorded on its `Result:` line as
`pass (owner-marked 2026-10-30)`.

Open from the 2026-10-30 skin fonts run (Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`,
AM-01, LibKa0s v1.82.0): SKIN-26 to SKIN-30 are new, and SKIN-4 and SKIN-25 are re-opened (their faces
moved to Prototype and Expressway, and the HUD sizes scale). From AM-02: CONT-27 is rewritten (a locked
test mode draws no TEST marker, D-14); LAYER-2, SKIN-1, SKIN-2 and SKIN-5 only lost their mention of
that marker and keep their recorded passes; SKIN-1 keeps its pass, noted as recorded on the Oxanium
face. The review of AM-01 to AM-03 extended the still-open SKIN-30 to a stacked, sized-to-fit Text
container. From AM-03: SKIN-31 (the own faces and the glow back, schema
v15) and SKIN-32 (the strips' re-fit after a skin switch) are new. Their `Result:` lines are empty until
the owner runs them.

Open from the 2026-10-31 font pickers and skin faces run (Ka0sAddonsCommonTasks
`docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`, AM-F01, LibKa0s v1.83.0): SKIN-3, SKIN-4 and SKIN-10 are
re-opened (the Skin tab's pickers preview, the leading row reads *Skin's default*, and six skins moved
faces), SKIN-26 is rewritten for the new default (HUD text only, D-10), and SKIN-29 and SKIN-30 stay open
and now measure the new faces. **Fully exit and restart the client**: the new fonts are new files, and
`/reload` does not see them.

On 2026-10-31 the owner reported that every check of the 2026-10-30 and 2026-10-31 runs above passed:
SKIN-3, SKIN-4, SKIN-10, SKIN-25 to SKIN-32 and CONT-27, each recorded on its `Result:` line as
`Owner reported pass, 2026-10-31`.

Open from the 2026-10-31 findings remediation (Ka0sAddonsCommonTasks
`docs/2026-10-31-FINDINGS_REMEDIATION/`, FX-AM-SIZE): INSTALL-11 and STYLE-31 are new. Both cover moved
code with no change meant. **Fully exit and restart the client**: the two new files are not seen by
`/reload`.

Open from the same run's LibKa0s v1.84.0 adoption (M2_LIBRARY_RELEASE.md): SKIN-33 is new (XX-ADOPT);
TEXT-37 and TEXT-38 are new and TEXT-6 is re-opened (XX-67).

Open from the same run's re-cut v1.84.0 (M3, `Ka0sMedia_*` the only media picker): SKIN-34 is new.

Open from the full skinning run (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`, FS-AM-FLIP,
FS-AM-FIX, LibKa0s v1.85.0): SKIN-35 to SKIN-42 are new, and SKIN-1, SKIN-4, SKIN-9 and SKIN-31 are
re-opened because their expected results moved. **Fully exit and restart the client**: the library's new
icons are not seen by `/reload`. SKIN-36 and SKIN-38 moved again at FS-AM-GATE, with the owner's rulings
of 2026-11-01 on a skin's bar border, and SKIN-40 with every skin's own glow color.

Open from the smoke feedback run (Ka0sAddonsCommonTasks `docs/2026-11-01-SMOKE_FEEDBACK/`, SF-AM-1):
SKIN-43 to SKIN-45 are new, and SKIN-36, SKIN-38 and SKIN-40 are re-opened, because their expected results moved.

Open from the owner's third smoke round (Ka0sAddonsCommonTasks `docs/2026-11-02-SMOKE_ROUND3/`, R3-FRIZ):
SKIN-46 is new, and SKIN-4 names Ka0s Ubuntu as WoW Default's face. **Fully exit and restart the client**:
the library's new font file is not seen by `/reload`.

On 2026-11-02 the owner reported that every check on the smoke lists of the full skinning run and its smoke feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/` and `docs/2026-11-01-SMOKE_FEEDBACK/`) passed, apart from DpsRace's clock font, the skinned look of the AceGUI Dropdown and the Ka0sMedia_Font and Ka0sMedia_Statusbar pickers, FadeNineSlice and IconBorder (`docs/2026-11-02-SMOKE_ROUND3/`, R3-SMOKE). Passed, recorded on each `Result:` line as `Passed (owner, 2026-11-02)`: SKIN-1, SKIN-9, SKIN-31, SKIN-37, SKIN-38, SKIN-39, SKIN-40, SKIN-41, SKIN-42, SKIN-43, SKIN-44 and SKIN-45. Failed, re-opened as R3-L3 (IconBorder's 1 px outline and zoom) and recorded as `Failed (owner, 2026-11-02): re-opened as R3-L3`: SKIN-35 and SKIN-36. Still owed: SKIN-4, whose expected result the third smoke round itself changed after the owner's run.

Open from the owner's fourth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/`, R4-RV2):
SKIN-47 is new, and SKIN-48 from R4-RV3.

Open from the owner's fifth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, R5-RV):
SKIN-49 to SKIN-51 are new, and SKIN-47's band is darker than it said.

Open from the owner's sixth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`, R6-RV):
SKIN-52 is new, and SKIN-53 from R6-PV. SKIN-19's eye now toggles test mode, and the picker turns
it on as it opens (SKIN-53); SKIN-19 keeps its recorded pass for the rest of its steps. PANEL-28 is new from R6-RV2.

Open from the WoW Forever port (`docs/superpowers/plans/2026-11-14-auramaster-forever-port.md`, AM-FP07):
FOREVER-1 to FOREVER-15 are new. FOREVER-1 to FOREVER-14 run on a live WoW Forever client, FOREVER-15
on Retail. **Fully exit and restart the client**: the port's generated files are new, and `/reload`
does not see them.

Open from the presets run (`docs/superpowers/plans/2026-11-14-auramaster-presets.md`, AM-PR07):
PRESETS-1 to PRESETS-19 are new, and INSTALL-2 is re-opened, because a new profile now starts from
the Simple preset; INSTALL-4 and FOREVER-2 only follow its wording. Their `Result:` lines are empty
until the owner runs them.

Open from the owner's round-1 feedback on the presets (presets spec section 15, AM-PR09 to AM-PR11):
PRESETS-20 to PRESETS-26 are new, and PRESETS-2, PRESETS-5 and PRESETS-6 now describe the picker's
place, the side stacks growing up and the call-outs' place. Their `Result:` lines are empty until the
owner runs them.

Open from the owner's rulings on the round-1 conflicts (presets spec section 15.1, AM-PR12):
PRESETS-2, PRESETS-5, PRESETS-17, PRESETS-20, PRESETS-22 and PRESETS-23 now describe the picker on the
skin picker's spot, the call-outs under it and the lower base. Their `Result:` lines stay empty
until the owner runs them.

Open from the owner's round-2 feedback on the presets (presets spec section 16, AM-PR13 to AM-PR15):
PRESETS-27 to PRESETS-30 are new, PRESETS-5, PRESETS-6, PRESETS-7, PRESETS-20, PRESETS-21 and
PRESETS-22 now describe the focus stack, the corner group's new place and the call-outs' glow, and
PRESETS-2 and PRESETS-8 to PRESETS-12 name the tab's place on the General page. Their `Result:`
lines are empty until the owner runs them.

Open from the owner's round-3 feedback on the presets (presets spec section 17, AM-PR16 to AM-PR18):
PRESETS-31 to PRESETS-36 are new; PRESETS-1, PRESETS-4 to PRESETS-6, PRESETS-9, PRESETS-20,
PRESETS-21, PRESETS-28 and PRESETS-29 now describe the right-hand cluster hung from the right edge,
Player debuffs (all) joined to Player buffs (all) and the numbered names, and INSTALL-2 names the
seed's numbered containers. Their `Result:` lines are empty until the owner runs them.

Open from the owner's round-4 feedback on the presets (presets spec section 18, AM-PR19 to AM-PR21):
PRESETS-37 to PRESETS-41 are new; INSTALL-2, PRESETS-1, PRESETS-2, PRESETS-19, PRESETS-21 to
PRESETS-23, PRESETS-29 and PRESETS-31 now describe the player stack nearer the center, the
right-hand cluster hung from the center line and moved left only to fit, the call-outs from the
picker's top and the picker shown once per account to an existing player. Their `Result:` lines are
empty until the owner runs them.

Open from the owner's round-5 feedback on the presets (presets spec section 19, AM-PR22): PRESETS-2
now describes every pick leaving the containers unlocked and test mode on, and Empty previewing an
empty screen until Apply or Not now. Its `Result:` line is empty until the owner runs it.

On 2026-11-15 the owner reported that FILT-65 to FILT-67, the checks of the Retail seed re-validation
(issue #27), passed, each recorded on its `Result:` line as `pass (owner-marked 2026-11-15)`.

Open from the preset numbering fix (owner, 2026-11-15): a preset's container names now carry a
two-digit number (**[01] Player buffs (all)** to **[20] Focus buffs (mine)**), so the Containers band and every
container dropdown list Advanced's twenty in order rather than [10] before [2]. The PRESETS checks that quote a
name read the new form; re-run PRESETS-2 and check one dropdown with Advanced applied. Containers a profile
already holds keep the names they were created with.

Open from the picker's opening state (owner, 2026-11-16): the preset picker now turns test mode on as
soon as it shows, on the first-run showing and on `/am preset`, beside the unlock it already made.
PRESETS-24 is rewritten for it; re-run it, and make a new profile once to see the first-run window open
with **Containers: unlocked** and **Test mode: on**.

Open from the owner's 2026-11-17 SmokeTest baseline and its follow-up: PRESETS-42 (Advanced is the
SmokeTest profile; the owner saw it match in game on 2026-11-17, before the call-outs' Y went to 0)
and PRESETS-43, new: an Icons row of a set per-row count now spans its whole row with its drag strip,
and a container joined to its side sits past that whole row, level with it, whatever it shows.

Open from the LibKa0s v1.105.0 adoption (Ka0sAddonsCommonTasks `docs/2026-11-17-LIBKA0S_V1_105_ADOPTION/`,
AD-89-AM): PRESETS-44 is new, and PRESETS-2 now places the footer on the window's bottom edge. The
picker's footer line is the library's `W.Footer` (24 px, no fill, a hairline in the skin's divider).
From the review of AD-89-AM: the footer keeps its one short line, and "The skin picker opens next."
moved under the description (PRESETS-2, PRESETS-30 and PRESETS-44 say so). From AD-88-AM: CONT-28 is
new, the docked test-mode strip on each chain's top. From AD-86-AM (LibKa0s#86): PRESETS-45 is new,
the picker's title marks on the library's `W.HeaderButtons` (settings, then close), and CONT-29 is
new, the drag strip's settings mark left of the X.
Their `Result:` lines are empty until the owner runs them.

Open from the adoption feedback run (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/`,
AF-RV-AM, LibKa0s v1.107.0): CONT-30 is new, the strip's marks reading ? · settings · close in the
window header's tints and packed closer, and DRAG-20 is new, every strip tooltip centered above the
strip. They supersede the order in CONT-13 and CONT-29 and the beside placement in CONT-9, DRAG-11 and
DRAG-19. Their `Result:` lines are empty until the owner runs them. From AF-STRIP-AM: CONT-31 is new,
every strip's three marks with their own tooltips and the X's restore path; the addon's beside-the-strip
tooltip hook is retired, so a strip whose position reads secret showed no tooltip until LibKa0s
v1.108.0 (DRAG-21).

Open from the skin-defaults run (Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`,
SD-RV-AM, LibKa0s v1.108.0): SKIN-54 is new, a strip's edge following a skin switch and the spark's
color rows. SKIN-55 and SKIN-56 (SD-SK-AM) were retired on 2026-11-22 by the owner's override, which
adds SKIN-57, the default colors staying the addon's own, and SKIN-58, schema v22's restore keeping
picks and the presets' colors. From SD-AM-99 (LibKa0s#99): DRAG-21 is new, a strip whose position
reads secret showing its tooltip above its nearest readable container; DRAG-20 no longer asks for that
case. Their `Result:` lines are empty until the owner runs them, but for SKIN-57 and SKIN-58, which the
owner reported working on WoW Forever on 2026-11-23: their Retail halves are owed.

Open from the strip right-click run (Ka0sAddonsCommonTasks `docs/2026-11-23-STRIP_RIGHT_CLICK/`,
SRC-AM-01, LibKa0s v1.111.0, standard v2.118.0): CONT-32 is new, a right-click on a strip or any of
its marks opening the gear's page, now through the library rather than the strip's own handler. Its
`Result:` line is empty until the owner runs it.

Open from the feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/`, FB-AM-01,
LibKa0s v1.112.0, standard v2.119.0): SKIN-59 (High Contrast's bar text with a 1 px shadow, the owner's
finding A) and PRESETS-51 (the preset picker and the strips keep their gear, the copy window carries the
close alone) are new. Their `Result:` lines are empty until the owner runs them.

Open from round 2 of the feedback batch (Ka0sAddonsCommonTasks
`docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md`, FB2-AM-01, LibKa0s v1.113.0, standard v2.120.0):
PRESETS-52 is new, the preset picker's selected preset drawn apart from the other presets in every
skin. Aura Master has no simulator and draws no named sample person, so the round's sim-panel and
sample-name rules add no check here. Its `Result:` line is empty until the owner runs it.

Open from the preset icon time text change (`docs/superpowers/specs/2026-11-26-preset-icon-time-text-design.md`,
PIT-1, schema v25): PRESETS-53 (a fresh preset's icon rows without time text, a hand-made icon
container with it) and PRESETS-54 (an existing profile after schema v25) are new. Their `Result:` lines
are empty until the owner runs them.

Open from the LibKa0s v1.124.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`,
PS-AM, LibKa0s#120): CONT-33 to CONT-36 are new, the strip placed by the library's unlock anchor on
every move, the test strip docked on it, the flip off the screen's top and secret geometry. Their
`Result:` lines are empty until the owner runs them.

Open from the LibKa0s v1.129.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`,
RV-AuraMaster, LibKa0s#131 and #127): CONT-37 and PANEL-29 are new: the strip width stated to the
library as `place.width` on secret geometry, with a test strip as wide as an overhanging drag strip,
and every settings note one row gap above the control under it. Their `Result:` lines are empty
until the owner runs them.

On 2026-11-24 the owner reported these checks passed on their smoke sheet (a copy of
`Ka0sPendingSmoke-2026-11-23.csv`), recorded on the owner's word: from the skin-defaults run
(Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`, LibKa0s v1.108.0) DRAG-20, DRAG-21 and
SKIN-54, each recorded on its `Result:` line as `Passed (owner, 2026-11-24)`; and from the six-colors
restore (`fix/2026-11-22-own-colors-restore`, merged 2026-11-23) the Retail halves of SKIN-57 and
SKIN-58, recorded as `Retail: passed (owner, 2026-11-24)`.

Open from the settings rework of 2026-12-09 (`docs/settings-rework/2026-12-09/`, Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/`): PANEL-2, PANEL-5, SETLAYOUT-1, SETLAYOUT-2 and SETLAYOUT-5 are
rewritten, SETLAYOUT-10 is new, and PRESETS-44 needs a fresh in-game sign-off: its footer line grew
to "Change it later on the General page > Presets." and must still fit whole on one line. Their `Result:`
lines are empty until the owner runs them. PANEL-8,
PANEL-20, FOREVER-12, FILT-36, LAYER-1, STYLE-3, STYLE-6, STYLE-9, TEXT-6, TEXT-19, TEXT-30, TEXT-38, SETLAYOUT-7,
SKIN-9, SKIN-31, SKIN-38, SKIN-40, SKIN-44, SKIN-45, SKIN-54, PRESETS-27, PRESETS-30 and PRESETS-34
only had their step paths moved to the new tab names and keep what they recorded. PRESETS-2 and
PRESETS-40 only had their quoted footer text brought in step with the new line and keep what they
recorded.

Open from the test and sim mode re-look of 2026-12-09 (`docs/test-sim/2026-12-09/`, Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/`): FOREVER-16 is new, the test-mode placeholders naming WoW Forever's
own spells; DEGRADED-2 is new, test mode marked by a TEST badge when LibKa0s is absent; STYLE-32
is new, the pandemic wash on the running-out placeholder; and CONT-38 is new, `/am test full`. Their
`Result:` lines are empty until the owner runs them.

On 2026-12-10 the owner reported these checks of the 2026-12-09 polish run (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/`) passed: PANEL-2, PANEL-5, SETLAYOUT-1, SETLAYOUT-2, SETLAYOUT-5,
SETLAYOUT-10, COMBAT-8, CONT-38, STYLE-32, FOREVER-16 and DEGRADED-2, each recorded on its `Result:`
line as `pass (owner-marked 2026-12-10)`. PRESETS-44 is still open.

Open from the AuraMaster#29 fix (`fix/2026-12-11-test-strip-up-chain-29`): CONT-39 is new, no test
strip on a seam of a stack growing up, and CONT-28 is rewritten (on a chain growing up the strip now
sits under the chain's root, not on its topmost container). Their `Result:` lines are empty until the
owner runs them.

Open from the LibKa0s v1.132.0 re-vendor (RV-AM, Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`):
LAYOUT-40 is new, the frame picker as LibKa0s-Widgets' `FramePick`, and LibKa0s#135's AuraMaster rows
add FILT-68 (S-3) and STYLE-33 and TEXT-39 (S-4). Their `Result:` lines are empty until the owner runs
them.

Open from the LibKa0s v1.133.0 re-vendor (RV133-AM, Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`,
the M6 minimize rollout): DIAG-23, the debug console's minimize mark and fold. Its `Result:` line is
empty until the owner runs it.

Open from the window fade (FF-2 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`,
LibKa0s v1.134.0): FADE-1 to FADE-9. Their `Result:` lines are empty until the owner runs them.

Open from the test and sim mode re-look of 2026-12-16 (`docs/test-sim/2026-12-16/`, TS2-1): FADE-10,
test mode fading its placeholders in, and FADE-11 (TS2-2), the stand-up fade seen on the
placeholders. Their `Result:` lines are empty until the owner runs them.

Open from the frame-budget fixes (PL-R-AuraMaster of Ka0sAddonsCommonTasks
`docs/2026-12-19-PERF_LOADS_WINDOWS/`): PLR-1 to PLR-10 in *Frame budgets* below. Their `Result:` cells
are empty until the owner runs them.

Open from the icon crop and kept tabs (IR-R-AuraMaster of Ka0sAddonsCommonTasks
`docs/2026-12-21-IS_REDESIGN_LK140/`, LibKa0s v1.138.0): IRR-1 to IRR-10 in *Icon crop and kept tabs*
below. Their `Result:` cells are empty until the owner runs them.

Open from the 2026-12-24 pre-release remediation (Ka0sAddonsCommonTasks `docs/2026-12-24-SETTINGS_RELEASE/`):
INSTALL-12, the release build's clean load on each client (releasing-§2.B7), run on every release
build. Its `Result:` line is empty until the owner runs it.

Open from the LibKa0s v1.148.0 re-vendor (2026-12-28; `docs/revendor/2026-12-28-v1.148.0/`, RV-AM of
Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`): FADE-12, Tool window scale, and FADE-13, the default a
composed row's tooltip says. Their `Result:` lines are empty until the owner runs them.

Open from the LibKa0s v1.149.0 re-vendor (2026-12-29; `docs/revendor/2026-12-29-v1.149.0/`, R2-AM of
Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`): FADE-14, the windows Tool window scale's tooltip names. Its
`Result:` line is empty until the owner runs it.

On 2026-12-16 and 2026-12-17 the owner marked these open checks passed, each recorded on its `Result:`
line as `pass (owner-marked <date>)`: DIAG-23, LAYOUT-40, FILT-68, STYLE-33, TEXT-39 and FADE-1 to
FADE-9 on 2026-12-16, FADE-10 and FADE-11 on 2026-12-17.

On 2026-12-25 the owner reported every check new since the 2.1.0 release, and the release load check
on each client, as passed, each recorded on its `Result:` line as `owner reported pass (2026-12-25)`:
INSTALL-12 (Retail and WoW Forever), PANEL-29, CONT-31 to CONT-37, CONT-39, SKIN-4, SKIN-33, SKIN-34,
PRESETS-7, PRESETS-8, PRESETS-16, PRESETS-23, PRESETS-25, PRESETS-30, PRESETS-35, PRESETS-44,
PRESETS-52, PLR-1 to PLR-11 and IRR-1 to IRR-10.

Open from the save boxes (SB-AM of Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`,
`docs/revendor/2026-12-31-v1.151.0/` and `2026-12-31-v1.151.1/`): PANEL-30, the text rows the library draws, and FILT-69 and FILT-70, the
two category name boxes. Their `Result:` lines are empty until the owner runs them. FILT-31 and
FILT-37 are amended for the new boxes, and their recorded results are for the boxes before: FILT-69 and
FILT-70 check what changed.

Open from the standards audit of 2026-12-31 (`docs/audits/2026-12-31/`): STATE-6, the settings controls
that refuse while the addon is disabled (AM-53), and INSTALL-13, the load of the split schema file
(AM-42). Their `Result:` lines are empty until the owner runs them.

Open from the settings review of 2026-12-30 (`docs/settings/2026-12-30/`), as ruled on 2026-12-31:
SETLAYOUT-11 to SETLAYOUT-17, the default in every tooltip and the rows its decisions reworded, renamed or
gray, and FILT-71, Container visibility. Their `Result:` lines are
empty until the owner runs them.

Open from the debug coverage check of 2026-12-30 (`docs/debug-coverage/2026-12-30/`), as ruled on
2026-12-31: DIAG-24 to DIAG-28, what the log says about placement, visibility, presets, typed words and a
settings upgrade. Their `Result:` lines are empty until the owner runs them. DIAG-20's expected text is
amended for the new wording, and DIAG-24 checks it.

## Help glyph (2026-11-27)

The owner picked the help and missing-icon glyphs (Ka0sAddonsCommonTasks round 6). Unrun.

| ID | Check | Result |
|---|---|---|
| GLYPH-1 | Unlock the containers: each container's handle shows the **?** help mark as a white filled circle with the question mark cut out (Phosphor `ph:question`), not the bare **?**; hovering it still shows the help tooltip. | |

## Frame budgets (2026-12-20)

The perf audit's fixes (PL-R-AuraMaster, `docs/performance.md` → *The 2026-12-19 perf audit's
fixes*). Each check names its clients. Start with the Advanced preset applied (20 containers) unless
it says otherwise. Hitches are judged by eye; `/am perf` can confirm one. Owner reported pass on
2026-12-25.

| ID | Check | Result |
|---|---|---|
| PLR-1 | **Test mode at 20, Retail then WoW Forever.** Out of combat, `/am test on` → the placeholders appear over a few frames, no hitch; every container fills, followers hang where they belong while the rest fill. `/am test full` → the full sets fill over about half a second, no hitch; `/am test off` → all hide at once. | owner reported pass (2026-12-25) |
| PLR-2 | **Combat during the fill, Retail.** `/am test full`, then pull a target dummy at once → the fill pauses and the preview ends with combat as before; after combat nothing half-dressed is left on screen. | owner reported pass (2026-12-25) |
| PLR-3 | **The idle warm, Retail then WoW Forever.** `/reload`, wait ten seconds out of combat, then `/am test on` → the placeholders appear in the first frame or two, no visible hitch. `/reload` and pull at once → no hitch during the pull; the warm runs once combat is over. | owner reported pass (2026-12-25) |
| PLR-4 | **The picker's loading line, Retail.** `/am preset`, pick Advanced → the status line under the dropdown reads **Filling the preview...** for a moment and then the usual status; the 20 previews land over a few frames, no hitch. | owner reported pass (2026-12-25) |
| PLR-5 | **Quick picks fold, Retail.** In the picker, click through Simple, Intermediate, Healer and Advanced quickly (a quarter second apart or faster) → the dropdown follows each click at once, the screen previews Simple at once and then, about a third of a second after the last click, Advanced; Intermediate and Healer are never built (`/am debug` shows two `Preset pick` [TIMING] lines), and no chat errors. Apply while **Filling the preview...** shows → Apply works and the containers come up as previewed. | owner reported pass (2026-12-25) |
| PLR-6 | **The apply pass in slices, Retail then WoW Forever.** `/am redraw full` → every container redraws over a few frames, no hitch; switch the skin under General → Skin → the same. A `/reload` builds every container in the loading screen as before. | owner reported pass (2026-12-25) |
| PLR-7 | **A pass held by combat, Retail.** Change the skin, then pull before it lands → the rest waits for combat to end (the usual "will apply when combat ends." line for a player change), then lands over a few frames. | owner reported pass (2026-12-25) |
| PLR-8 | **Spell categories, a page at a time, Retail then WoW Forever.** General → Spell categories on Hard crowd control → 40 spells and a **Show 22 more** button under them (Forever: its own count); click it → the rest appear. Pick Defensive cooldowns → a page again. Add a spell by id → the whole list shows with the new spell in it, and the chat line names any other category claiming it. Hover an entry → its **Also in:** line as before. | owner reported pass (2026-12-25) |
| PLR-9 | **Filters → Categories and the Bars rail, Retail.** On a buff container, then a debuff container, switch to Filters → Categories and back a few times; then the rail to Bars → each switch draws without a visible hitch, and the rows are the container's own aura type's. (Measured only; the fix is library work.) | owner reported pass (2026-12-25) |
| PLR-10 | **Each client keeps its own seed data, WoW Forever then Retail.** General → Spell categories lists the client's own spells; typing a spell name whose cast and aura ids differ (Forever: Charge) stores the aura's id as before. | owner reported pass (2026-12-25) |
| PLR-11 | **[TIMING] lines, Retail then WoW Forever.** `/am debug` on, then `/am preset` (pick Healer, Apply), `/am test on`, `/am test full`, `/am test off` → the console shows a `[TIMING]` line for `Preset picker (first)`, `Preset pick`, `Preset apply`, `Test mode on`, `Test mode full` and `Test mode off`, each with its ms; `/am diagnostics` ends with a `timing` section listing them. Note any line marked `(over the N ms budget)` or any `long frame` line in Result. | owner reported pass (2026-12-25) |

## Icon crop and kept tabs (2026-12-22)

The LibKa0s v1.138.0 adoptions (IR-R-AuraMaster): every aura icon cropped 0.08 through the library
with the player's zoom floored at it (skinning-§11, `docs/ARCHITECTURE.md` → *Skins, frame layering
and tooltip placement*), the Filters section's kept tabs (LibKa0s#160, `docs/performance.md` → *Kept
tabs*), and the library's first visit and title bounding (#160, #140). Each check names its clients.
Owner reported pass on 2026-12-25.

| ID | Check | Result |
|---|---|---|
| IRR-1 | **Icon art at the default zoom, Retail then WoW Forever.** `/am test on` with an Icons container, a Bars container with its icon on, and a Text container with its icon on → every aura icon shows no gray bevel at its edge and looks as it did before (the default was already 0.08); nothing is squashed or offset inside its border. | owner reported pass (2026-12-25) |
| IRR-2 | **The zoom sliders start at the crop, Retail.** Containers → Icons → General: **Icon zoom** cannot go below 0.08; Bars → Icon and Text → Icon: the same. Drag one to 0.20 → that style's icons crop tighter at once; back to 0.08 → as in IRR-1. | owner reported pass (2026-12-25) |
| IRR-3 | **A stored zoom below the crop, Retail.** On a profile from an older build with an Icon zoom below 0.08 (or one set below it before this build), open the slider → it reads 0.08 and the icons draw as at 0.08, with no bevel; the saved value is not rewritten until you move the slider. | owner reported pass (2026-12-25) |
| IRR-4 | **A non-square icon, Retail then WoW Forever.** Icons → General: Width 40, Height 20, Icon zoom 0.08 → each icon is cropped top and bottom to fill the box, never squashed, with no bevel on its left and right edges; Width 20, Height 40 → cropped left and right instead. | owner reported pass (2026-12-25) |
| IRR-5 | **Filters keeps its tabs, Retail.** Containers → Filters on a buff container: Categories, then General, then Categories again → the grids are back at once, with no visible redraw; set a category to Hide, go to Situations and back → it still reads Hide. The rail to Layout and back to Filters → the tab you left, as you left it. | owner reported pass (2026-12-25) |
| IRR-6 | **A kept tab follows what it shows, Retail.** On the same container, change its unit to Target (General section), then back to Filters → Categories → the *Where spell lists don't apply* section names units you can't assist. Switch the skin under General → Skin and return to Categories → the **See spells** links and the **(info)** marks take the new skin's colors. Make a category of your own on General → Spell categories and return → it is in the grid with its *yours* mark. | owner reported pass (2026-12-25) |
| IRR-7 | **Another container, another profile, Retail.** On Filters → Categories pick another container in the band → its own categories show (a debuff container's rows, not the buff container's). Switch the profile on the Profiles page and return to Filters → the new profile's containers and values show, with nothing left from the old one. | owner reported pass (2026-12-25) |
| IRR-8 | **A long tab's first visit, Retail then WoW Forever.** `/reload`, open Containers → Filters → Categories on a debuff container → the rows in view appear in the click's frame and the rest within a few frames, with no hitch; do it again and scroll down at once → the rows under the view fill first, and no row is ever half drawn. | owner reported pass (2026-12-25) |
| IRR-9 | **Window titles, Retail.** Open `/am preset` (the preset picker) and `/am debug` (the debug console) → each title is centered and whole. Narrow the debug console until its title cannot fit → the title slides left and ends in an ellipsis, never drawn under the close or settings marks; widen it again → centered. | owner reported pass (2026-12-25) |
| IRR-10 | **Overrides follows a category change, Retail.** On a buff container add a spell to the Whitelist (Filters → Overrides) and to a category on General → Spell categories, then set that category to Hide on Filters → Categories → Overrides shows the spell's "?" mark, whose tooltip reads *Shown here by the whitelist, overriding <category> (set to Hide)*. Go to Categories, set the category to Show, then back to Overrides → the mark's tooltip no longer names the Hide (the tab is drawn anew, not shown from before). | owner reported pass (2026-12-25) |
