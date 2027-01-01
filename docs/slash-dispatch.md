# Slash dispatch

`/am` and its long form `/auramaster`. Required because `NS.COMMANDS` carries 27 commands (as measured on 2026-12-08), over the
eight-or-more trigger (documentation-§3).

## Registration and dispatch

- **Registration** is AceConsole's `RegisterChatCommand`, twice, in `Slash.Register`
  (`settings/Slash.lua:735`), called from `OnInitialize`. There is no `SLASH_*` global. It is
  **never torn down**, which is what makes `enable` and `disable` a pair rather than a one-way
  door: every verb still answers while the addon is disabled (slash-commands-§2). The chat command,
  the dispatcher and `NS.COMMANDS` are **setup, not features**, so the stand-down does not reach
  them (slash-commands-§7).
- **Dispatch** is `LibKa0s-Slash-1.0` (slash-commands-§1), built from a descriptor at the bottom of
  `settings/Slash.lua`. The library trims the message, lowercases only the verb (paths are
  case-sensitive, and a color is several tokens), maps aliases, finds the verb in `NS.COMMANDS` and
  calls its handler with the rest of the line. A bare `/am` (empty, or only spaces) runs the
  `config` verb with an empty rest, so it opens the settings panel on its landing page, or prints the
  same combat refusal `config` does (slash-commands-§4, LibKa0s Slash minor 11). `/am help` prints
  the list. An unknown verb prints the library's unknown-command line and then help.
- **Aliases:** `options` → `config`.
- **Three verbs have a second caller.** `enable`/`disable`, `lock`/`unlock` and a bare `test` run
  through `Sl.SetEnabled`, `Sl.ToggleLock` and `Sl.ToggleTestMode`, published for the launcher's
  right-click menu (`core/LauncherSetup.lua`, launcher-§2), so the menu's *Enabled*, *Locked* and
  *Test mode* entries run the verb's own handler and print the verb's own line; the *Test mode*
  checkbox, the verb and the menu entry are three doors onto one `Preview.SetTestMode`.
- **One path is not the profile's.** The Minimap button row's CLI path is `global.minimap.shown`,
  which reads in the row's sense: `/am get global.minimap.shown` answers true while the button
  shows, and `/am set global.minimap.shown false` hides it. The storage is LibDBIcon's own
  `global.minimap.hide`, inverted once in `settings/Schema.lua` (launcher-§3); the storage key is
  not a path, so `/am get global.minimap.hide` answers `Setting not found`.
- **`NS.COMMANDS` is the addon's own**, an ordered array of positional triples `{name, desc, fn}`,
  passed *into* the library. The landing page renders the same table through `Slash.LandingRows`
  (`settings/About.lua`), so the page and `/am help` cannot drift.
- Every line the addon prints carries the cyan `[AM]` tag (`NS.PREFIX`, slash-commands-§4).

## The command list

What each verb does, in `NS.COMMANDS` order, as a player reads it; the handler behind each is
*The verbs*, below. Twenty-seven verbs as measured on 2026-12-08; `options` is an alias of `config`.

| Command | What it does |
|---|---|
| `/am help` | List available commands |
| `/am config` | Open the settings panel (a bare `/am` does the same) |
| `/am skin` | Choose a skin: open the skin picker |
| `/am enable` | Turn Aura Master on (every enabled container shows again) |
| `/am disable` | Turn Aura Master off (hides every container) |
| `/am list` | List every setting and its current value (container settings read the selected container) |
| `/am get path` | Print a setting's current value |
| `/am set path value` | Set a setting |
| `/am reset path` | Reset one setting to its default |
| `/am resetall` | Reset every setting to defaults (a profile reset) |
| `/am profile [name]` | List profiles, current marked; with a name, switch to that existing profile (quotes stripped, case kept; an unknown name is refused, never created; refused in combat). The behavior is `LibKa0s-Slash-1.0`'s `CliProfile` (`docs/profiles.md`); answers while disabled |
| `/am containers` | List your containers in the debug console; the selected one is marked. A report (debug-logging-§15): one chat pointer line, written with logging off; none yet is one chat line (`docs/debug.md`) |
| `/am select id-or-name` | Choose the container settings apply to |
| `/am new [unit] [type] [style]` | Create a container (`player`/`target`/`focus`/`pet`, `buffs`/`debuffs`/`enchants`, `bars`/`icons`/`text`) |
| `/am delete id-or-name` | Delete a container |
| `/am preset [name] [bars\|icons] [add]` | Open the preset picker, or apply a preset behind its confirm |
| `/am lock` | Lock every container in place |
| `/am unlock` | Unlock containers so they can be dragged |
| `/am test [on\|off\|full]` | Toggle test mode: placeholder auras on every container; `full` fills each to as many as it holds, up to 16; refused in combat |
| `/am pick` | Attach the selected container to a frame by clicking it |
| `/am resetposition` | Move every container back to its default screen position |
| `/am forgettimed` | Forget which buffs were learned to have a duration |
| `/am redraw [light\|full]` | Repaint every container. `light` turns every live engine off and on again now, in any state, combat and aura secrecy included (the weapon-enchant flip, SP-AMX-01). `full` primes the fonts, does the same flip, then asks for one system apply of every container, which re-dresses every button in place; while combat or aura secrecy holds applies that part waits, the line says so and the usual deferral notice follows. A bare `/am redraw` runs `full` when nothing holds an apply, else `light` with a line saying a full one waits. While a perf capture stands the addon down, `full` and a bare `/am redraw` do nothing and say so, and `light` repaints 0. Neither form retires or builds an engine |
| `/am debug [on\|off\|diagnostics]` | Toggle the debug console; `on`/`off` enable or disable logging; `diagnostics` writes the diagnostic report, the same as `/am diagnostics` |
| `/am diagnostics` | Write the diagnostic report to the debug console (`docs/debug.md`); answers while disabled |
| `/am perf …` | Measure performance — bare `/am perf` opens the workflow |
| `/am version` | Print the addon version |

`enable` and `disable` are **aliases, not state**: both write the Master controls Enable row's own
path through `NS.SetByPath`, so the verb and the checkbox cannot disagree. The dispatcher is
registered in `OnInitialize` and is never torn down, so every verb — `enable` above all — still
answers while the addon is disabled (slash-commands-§2). What disabling *does* do is
`docs/ARCHITECTURE.md` → *The disabled state*.

### `/am test` and the test-mode strip

`/am test` is the test mode's verb (preview-mode): unlocking no longer previews, so the placeholders
have a switch of their own, shared with the Master controls *Test mode* checkbox and the launcher
menu's *Test mode* entry. While it is on and unlocked, each strip reads its name and then an orange
TEST. Nothing draws a TEST over the placeholders: the owner removed that marker (D-14 of
Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, image-35, where it covered a bar's
name). The test mode's marker is LibKa0s-Widgets-1.0's amber mode strip (`Anchors.UpdateTestStrip`,
AD-88-AM, LibKa0s#88; preview-mode's *Where the strip sits*, v2.110.0, which retired WS-01's HUD
exemption): since PS-AM (LibKa0s#120) docked by the library on the container's drag strip
(`dock = "anchor"`): beyond the drag strip unlocked and in its slot locked, so outside the name label
and the block, as wide as the drag strip, and flipped with it when the stack would leave the
screen. It takes the mouse, its right-click the drag strip's, only while the drag strip shows. A
strip sits on a container's before side (above the block growing down, below it growing up), so an
after follower, whose before side is its parent's seam, carries none, and each chain's strip sits on
its root: at the chain's top growing down, under its bottom growing up (AuraMaster#29). The seam
does not move (SS-3). It is placed again after a drop
(`Snap.Drop`, `Anchors.PlaceStrips`). The library reads every edge through its guarded measure, so a
block whose edges read secret (a container on a frame that holds an aura engine) still carries the
strip, unflipped. Without LibKa0s-Widgets-1.0 there is no strip, and each container that would carry
one shows a small TEST on its placeholder block's top edge instead (`Anchors.UpdateTestBadge`,
TS-2 of `docs/test-sim/2026-12-09/`), so the mode is still marked.

The placeholders fade in as the mode starts, under a holder of their own beneath the anchor, and go at
once when it ends (TS2-1 of `docs/test-sim/2026-12-16/`). A stand-down ends test mode
(AM-57): `/am disable`, or a performance capture, hides every container and its placeholders at once and
turns the mode off, and the stand-up brings the containers back fading in with live auras, at each
container's opacity times Master opacity. Test mode started inside that fade shows its placeholders under
it, with no second fade (TS2-3; smoke FADE-11, STATE-7).

## The verbs

| # | Verb | Kind | Handler |
|---|---|---|---|
| 1 | `help` | library | `cli:PrintHelp()` — version line plus one row per command |
| 2 | `config` | host | `NS.OpenOptionsPanel()`, which opens the top-level landing category; refused in combat with a gray notice (options-ui-§2). A bare `/am` runs it too |
| 3 | `skin` | host | `NS.RunSkinVerb()` (`core/SkinSetup.lua`): LibKa0s v1.82.0's `O.SkinVerb(NS.SkinPickerSpec())`, the reserved verb (ruling D-16), which shows the picker a new profile shows whatever `skin.pickerSeen` says (with test mode off it turns test mode on while the picker is up, the eye toggles it and the close puts it back, R6-PV); in combat the library prints its gray line on every call, behind another Ka0s addon's picker it queues, and without LibKa0s it prints `/am skin is unavailable: the LibKa0s library did not load.` A feature verb, refused while disabled |
| 4 | `enable` | host | `NS.SetByPath("enabled", true)`, the path the General → Master controls "Enable Aura Master" checkbox takes; not refused in combat, and a seam error is printed |
| 5 | `disable` | host | `NS.SetByPath("enabled", false)`; the visibility pass disables every engine through its own `SetEnabled`, combat included |
| 6 | `list` | library | `cli:CliList()` over `NS.Schema`, grouped by page |
| 7 | `get path` | library | `cli:CliGet` → `NS.GetSetting(path)`; also answers sub-tables such as `container.filter.whitelist` |
| 8 | `set path value` | library | `cli:CliSet` → type-aware parse (a string row takes the whole rest of the line, trimmed; the descriptor's `parse` hook, `parseValue`, first hands the text to a row's own `cliParse`, which the two anchor-point rows use to take the nine point names in any case or `auto`, batch 11 G7) → `NS.SetByPath(path, value)`; a refusal (`false, err, why`) is returned whole and the library prints it as `Invalid value for <path>` with the reason indented under it, no echo (LibKa0s-Slash minor 15) |
| 9 | `reset path` | library | `cli:CliReset` → `NS.ApplyDefault(row)`; takes a path, never a page. A `noReset` row (`container.name`) answers false, and the library prints `<path> has no default to restore` instead of an echo. Only that row does: a seam refusal (no container yet) prints the seam's reason from the descriptor, then the library's echo |
| 10 | `resetall` | host | `NS.Helpers.RestoreAllDefaults()` — the profile reset (options-ui-§12); not refused in combat, where it takes the parked teardown like Profiles → Reset Profile |
| 11 | `profile [name]` | library | `cli:CliProfile(rest)` over the descriptor's `profiles` (`NS.db`): bare lists the profiles, current marked; a name (one pair of quotes stripped, case and spaces kept) switches to that existing profile through `NS.db:SetProfile`, whose `OnProfileChanged` runs `NS.OnProfileChanged` and its one `[Profile]` line; the current name answers `Already on profile`, an unknown name is refused with a did-you-mean and the list and never created, and a switch in combat is refused (LibKa0s-Slash minor 17; `docs/profiles.md`) |
| 12 | `containers` | host | A report through `NS.DebugLog:Report` (debug-logging-§15, LibKa0s#79): under the library's `/am containers` header in the debug console, one line per container: `name  #id - unit - type - style` (the `#id …` fields gray, ` - disabled` appended for a disabled container), the selected one marked `>`. Written whether or not logging is on, the console revealed, and chat gets one pointer line, `containers: N lines written to the debug console. Use Copy to share it.` With no containers, `No containers yet` stays in chat and nothing is written. Without LibKa0s the list prints in chat, with no pointer |
| 13 | `select id-or-name` | host | `NS.State.SetActiveContainer(id)`; `#N` is always the id, otherwise an exact name (case-insensitive) wins over a bare number's id, and a shared name or a bare number that is one container's name and another's id is refused (below) |
| 14 | `new [words]` | host | `ContainerManager.Create(overrides)` then selects it; `Create` refuses in combat and the refusal prints gray |
| 15 | `delete id-or-name` | host | `ContainerManager.Delete(id)`; refused in combat with a gray notice; resolves like `select`: `#N` is always the id, a name wins over a bare number's id, and a shared name or a name/id cross-match is refused (below) |
| 16 | `preset [name] [bars\|icons] [add]` | host | `runPreset`: bare opens the preset picker (`NS.ShowPresetPicker()`, `settings/PresetPicker.lua`) whatever `presets.pickerSeen` says, refused in combat on one gray line; a preset name applies it through `NS.ConfirmPreset`, Bars and Replace unless the line says `icons` or `add`, behind the confirm that names the count Replace removes or Add adds (with the picker's window up it is the player's close of it: `pickerSeen` set, the unlock hint printed and the skin picker offered once the confirm is answered); any other word prints the usage line. A feature verb, refused while disabled |
| 17 | `lock` | host | `NS.SetByPath("locked", true)` — hides the handles and outlines |
| 18 | `unlock` | host | `NS.SetByPath("locked", false)` — each container's handle and a faint outline; live auras keep drawing |
| 19 | `test [on\|off\|full]` | host | Bare toggles test mode, `on`/`off` set it, through `Preview.SetTestMode`: placeholder auras on every container; `full` holds the full state (`NS.State.testFull`, TS-4): each container draws its set repeated in order up to `Preview.FULL_COUNT` (16), capped by *Max auras* and an enchants-only container's slots, with edge values past the default set (TS-5); a bare `/am test` while full, or `on`, puts the default set back; a start in combat is refused on one gray line, and any other word prints `Usage: /am test [on\|off\|full]` |
| 20 | `pick` | host | Starts `FramePicker` for the selected container; refused in combat |
| 21 | `resetposition` | host | `ContainerManager.ResetPositions()` |
| 22 | `forgettimed` | host | `TimedSpells.Forget()` |
| 23 | `redraw [light\|full]` | host | `runRedraw`: `light` → `ContainerManager.RedrawLight()`, every live engine turned off and on again now (`ContainerClass:Flip`), in combat and while auras are secret too; `full` → `ContainerManager.RedrawFull()`, `FontPrimer.PrimeAll()`, the same flip, then `RequestApply(nil, true)`, whose apply re-dresses every button in place; when `CM.MustDefer()` holds, the line says the re-dress waits and `CM.NoteDeferred()` prints the usual deferral notice once per blocked stretch. Bare runs `full` unless `CM.MustDefer()` holds, then `light` plus a line saying a full one waits. While the addon is stood down (a perf capture's `perf` hold), `RedrawFull` answers nil and the line says the full redraw was skipped; `light` flips nothing and reports 0. Any other word prints `Usage: /am redraw [light\|full]`. No engine is retired or built (SP-AMX-02) |
| 24 | `debug [on\|off\|diagnostics]` | host | Bare toggles the console window; `on`/`off` go through `NS.DebugLog:SetEnabled`; `diagnostics` runs `NS.DebugLog:RunDiagnostics` (`docs/debug.md`). Any other word, `diag` included, toggles the window: there is no `diag` alias (owner, 2026-09-25) |
| 25 | `diagnostics` | host | `NS.DebugLog:RunDiagnostics()`, the one-shot diagnostic report in the debug console (`docs/debug.md`); the same report as `/am debug diagnostics` |
| 26 | `perf …` | host | Prints the lines `NS.Perf.OnCommand(rest)` returns (performance-§4); `docs/performance.md` |
| 27 | `version` | host | `v` + `NS.Version()` |

The **Kind** column says who implements the verb, not who gates it — see below.

## While the addon is disabled

`/am disable` makes the addon **inert** — every registration gone, every timer canceled, every frame
hidden, nothing written from a game event (slash-commands-§7, `docs/ARCHITECTURE.md` → *The disabled
state*). It does **not** take the command surface with it. A verb that **drives the addon's
features** answers on one tagged line naming `/am enable` and does nothing else:

    [AM] Ka0s Aura Master is disabled — enable it with /am enable

That wording is the **collection's**, not this addon's: `LibKa0s-Slash-1.0` builds it from the
descriptor's `brandName` and `slash`, so every Ka0s addon says it the same way and none of it is an
`L[]` key here.

Refusing: `skin`, `new`, `delete`, `preset`, `lock`, `unlock`, `test`, `pick`, `resetposition`, `forgettimed`, `redraw`.

Still answering, always: `help`, `config`, `version`, `enable`, `disable`, `debug`, `perf` and the
schema CLI (`get`, `set`, `list`, `reset`, `resetall`) — **and the bare `/am`, which opens the
settings panel**, in either state. A player must be able to read and repair settings, and to reach
the panel, while the addon is off, and `enable` above all or the pair is one-way. `help` prints its
index in full with the refusal line under the header, because the player has to be able to SEE
`enable` to type it. `containers` and `select` stay live too, and that is this addon's own addition:
almost every schema path here is container-relative, so those two are how a player aims `get`, `set`
and `reset` at the container they mean. Neither draws, creates or deletes anything. `diagnostics` is
the third addition: like `debug` it is a diagnostic, not a feature, and the report is most wanted
when something is misbehaving. `profile` is the fourth: the library does not reserve it, so the host
names it, and a switch to a profile where the addon is on is how a disabled player brings it back
(`NS.OnProfileChanged` re-reads the latch).

The settings controls that start a feature refuse the same way, on the same line, through one helper
(`NS.Slash.RefuseWhileDown`, `settings/Slash.lua`): the Master controls **Test mode** checkbox, the
General page's **Presets** tab (a pick of a preset or a style, and Apply preset…) and Layout's **Pick
a frame…**. Turning test mode off and Stop preview stay allowed, and the launcher menu's *Test mode*
entry is grayed. While a performance capture's `perf` hold alone has the addon down, those controls
answer `Not available during a performance capture.` instead, because `/am enable` would change
nothing then (*Which refusal, by hold*).

**The gate is the library's**, closed by the descriptor's `isEnabled` (`NS.EnabledStored`, the one enabled predicate `core/LifecycleSetup.lua` publishes) at the bottom of
`settings/Slash.lua`, with `liveVerbs` naming the live set as data. There is no wrapper around the
verb table and no per-verb guard: a verb added to `NS.COMMANDS` refuses by default until
`liveVerbs()` names it. The degraded stub in the same file carries the same gate over the same
descriptor fields, so a library-less build answers identically.

**Its refusals are logged by the library.** The descriptor's `debug` is the gated sink (LibKa0s-Slash
minor 18): every refusal the dispatcher decides (this gate, an unknown verb, `get` / `set` / `reset`
usage and not-found, a parse or write refusal, the `profile` verb's) writes one
`[Cmd] refused <verb>: <guard>` line to the debug console after its chat line. No host verb logs a
second one, and nothing here matches the gate's chat line to find it (`docs/debug.md` → *Coverage*).

**A green surface is not a stand-down.** Everything in this section is about what `/am` *says*; that
the addon is actually inert is `tests/test_disabled.lua` steps 1–6.

### `/am new` words

Any order, any subset, case-insensitive; each word sets one field of the new container
(`NEW_WORDS`, `settings/Slash.lua:305`):

| Words | Field |
|---|---|
| `player`, `target`, `focus`, `pet` | `unit` |
| `buff`, `buffs` / `debuff`, `debuffs` | `auraType` (`HELPFUL` / `HARMFUL`) |
| `enchant`, `enchants` | a player buff container showing only the Weapon enchants category: `auraType = HELPFUL`, `unit = player`, `filter.categories = Cat.EnchantOnlyStates()` (schema v5; a unit or aura-type word is overridden, so `/am new debuffs enchants` still makes a player buff container: enchants are only ever the player's buffs) |
| `bar`, `bars` / `icon`, `icons` / `text` | `style` |

An unknown word prints `Unknown word 'x' — try /am new target debuffs icons` and creates nothing.

### Names on `select` and `delete`

A name is matched without regard to case. Every write of `container.name` stores a name that is
unique regardless of case, so a match normally finds one container. A profile saved before that rule
can still hold two containers named, say, `Dup` and `dup`. When a name matches more than one
container, the command guesses neither. It acts on nothing and prints
`More than one container is called 'dup' — use its number from /am containers.` Nothing is renamed or
migrated. Addressing the container by its number works as before.

A name may be a bare number, such as `3`, so `findContainer` (`settings/Slash.lua`) resolves the
argument in this order:

1. `#N` (digits after a `#`) is always container number N and is never read as a name, so every
   container can be reached by number.
2. Otherwise an exact name match, without regard to case, wins. A name two containers share is
   refused as above.
3. A bare number that is one container's name and a different container's number is refused, and
   nothing is selected or deleted: `'3' is the name of container #1 and the number of container #3 —
   type #3 for the number.` `delete` cannot be undone, so it never guesses which one was meant.
4. A bare number that no container is named is the container with that number. When the container
   named `3` is also container #3, that container answers.

## Container-relative paths on the CLI

A path beginning `container.` resolves against the **selected** container — the one the settings
banner last chose, or `/am select`, or the first container when nothing has been chosen this session
(`NS.ActiveContainer`, `settings/Schema.lua:203`). So `/am set container.bars.width 300` means the
same thing on the CLI as the Width slider does in the panel. Every `container.` line `/am list` and
`/am get` print is annotated in gray with the container's name (`cli:SetRowAnnotator`,
`settings/Slash.lua:673`), so a value never reads as the only one. `/am containers` then `/am select`
changes the target.

A Filters category row (`printLabel`) prints the label the Categories grid shows, Show or Hide
(schema v3), with the stored value `/am set` takes after it in gray: `Hide (hide)`. The descriptor's
`format` hook (`formatValue`, `settings/Slash.lua:590`) does it; every other row prints as the
library formats it.

Examples:

```
/am new target debuffs icons
/am select Player buffs
/am set container.filter.castBy mine
/am set container.layout.perLine 8
/am get container.filter.categories.crowdControl
/am reset container.bars.height
```

The whole-set carve-outs (`container.filter.whitelist`, `.blacklist`, and the profile-wide
`categorySpells`) are settable
through the seam but have no row, so `/am list` does not print them; the Filters section is their editor.

## Degraded path

With `LibKa0s-Slash-1.0` absent, `settings/Slash.lua:510` builds a stub dispatcher: the host verbs keep
working (they never went to the library), a bare `/am` runs `config` as the library's does (the panel's
own stub then says the library is missing), `help` prints a plain command list, and `list`, `get`, `set`
and `reset` each print the one library-absent line (`/am set is unavailable: the LibKa0s library did not
load.`). The stub's `CliProfile` and `ProfileSwitch` (the live instance has both from Slash minor 17)
print that line for `/am profile` and switch nothing. The stub copies none of the library's formatting
or parsing; its refusal line for a disabled addon is formatted from `STUB_DISABLED_LINE_FORMAT`, the
library's `DISABLED_LINE_FORMAT` byte for byte, published as `Sl.__stubDisabledLineFormat` in both
builds so `tests/test_surface_parity.lua` pins it to the live major. `/am enable`, `/am disable`,
`/am lock` and `/am unlock` still store their paths in that build through `NS.WRITE_THROUGH`
(`docs/settings-panel.md`, *The degraded panel*). `tests/degraded_env.lua` loads the addon that way.

## Adding a verb

The recipe is in `docs/common-tasks.md` → *Add a slash verb*.
