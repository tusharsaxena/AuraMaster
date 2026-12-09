# 01 — Inventory: Ka0s Aura Master test mode and sim data (2026-12-09)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data`, read-only on addon code. No focus area was passed, so
the whole addon is in scope. This is the first `docs/test-sim/` bundle; there is no earlier one to carry
deferrals from.

## Inputs

| Input | Value |
|---|---|
| Standard | Ka0s WoW Addon Standard **v2.128.0** (2026-12-08), fetched from raw GitHub `master` into the session scratchpad: `STANDARDS.md`, then `preview-mode`, `options-ui`, `launcher`, `slash-commands`, `skinning`, `standalone-windows`, `frame-layering`, `compat`, `clients`, `client-quirks`, `forever-quirks`, `events-frames-taint`, `localization`, `savedvariables`, `library-stack`, `testing`, `automated-tests`, `documentation`, `anti-patterns`, each found through the Sections list |
| Clients | `retail+forever` (`scripts/roster_clients.py AuraMaster`); TOC `## Interface: 120105, 16001` (`AuraMaster.toc:1`) |
| LibKa0s | v1.129.0, from the root `CLAUDE.md` provenance line. The vendored Sim minors (`Sim.lua` 7, `SimTimeline.lua` 3, `SimPanel.lua` 12, `SimPanelRender.lua` 5) pick `docs/api/Sim/version-7.3.12.5-docs.md` at tag `v1.129.0` of the sibling LibKa0s checkout. Its *Sample characters* section and *The host contract (H1–H10)* were read. The addon loads the Sim files through `libs/LibKa0s/LibKa0s.xml` but builds no session, so the host contract binds nothing here. |
| Documented deviations | `docs/ARCHITECTURE.md` → `## Documented deviations` holds four rows (`options-ui-§17`, `frame-layering-§3`, `skinning-§9`, `documentation-§6`). None of them touches test mode, the preview or sample data. |
| Last release answer | None. No `docs/automated-tests/<run>/ANALYSIS.md` carries `## Preview and simulation data`. The last release, `1.1.0-release`, is dated 2026-10-09, before the standard's v2.87.0 (2026-10-23) brought in the release re-look. preview-mode's *Kept current at every release* starts with the first release after v2.87.0, so the next `/dev-copilot:bump-version` owes the first answer. |
| Fresh audit | `docs/audits/2026-12-08/` raises no preview-mode finding. It records that the skin picker previews in test mode (`02_DEVIATIONS.md:392`). |
| Seed data used for currency | The frozen DB2 tables in this repo's own seed contract: `docs/spell-research/2026-11-15-retail/raw/SpellName.csv.gz` and `SpellMisc.csv.gz` (build `12.1.5.70783`), and `docs/spell-research/2026-11-14-forever/raw/SpellName.csv.gz`, `SpellMisc.csv.gz` and `SpellCategories.csv.gz` (build `1.60.1.70938`), both named in each bundle's `SOURCES.md:9` |

## 1.1 What the addon draws

The addon's one positionable display is the **aura container**: a HUD display of bars, icons or text
lines that Blizzard's `CustomAuraContainerTemplate` engine fills with real auras. A profile holds any
number of them. Everything else it draws is chrome around a container or a settings surface.

**Surfaces.**

- **The container's elements**, in three styles: bars (`modules/Style_Bars.lua`), icons
  (`modules/Style_Icons.lua`) and text lines (`modules/Style_Text.lua`, with the glyph glow in
  `modules/Style_TextGlow.lua`).
- **The container's chrome.** The drag strip, shown while unlocked; the name label; the outline; and
  the test-mode strip (`modules/Anchors.lua`, `modules/Container.lua`).
- **The preview extent**, a frame of ours sized to the placeholder block. Followers hang from it in test
  mode (`modules/Preview.lua:216-235`).
- **The settings panel.** The Text section's Preview box draws a sample aura through the same fill
  (`settings/Text.lua:303`). The Presets tab and the first-run preset picker preview a preset on the
  real screen in test mode (`modules/Presets.lua:233-253`, `settings/PresetPicker.lua`).
- **The skin picker**, which enters test mode while it is up (`core/SkinSetup.lua:357-384`).
- **The launcher**: a tooltip with a `Test mode` line, and a right-click menu with a *Test mode* entry
  (`core/LauncherSetup.lua:133-134`).
- **Chat lines.** The `/am test` lines and its refusal in combat (`settings/Slash.lua:392-404`,
  `modules/Preview.lua:36-40`).
- **Not drawing placeholder data.** The frame picker, the debug console, the diagnostics window and the
  hidden Blizzard buff and debuff frames.

**Options that change rendering** (`docs/schema.md`, read against the render code). Each value that
draws differently is a row in `02_COVERAGE.md`:

- **Container:** `style` (bars, icons, text), `auraType` (buffs, debuffs), `unit` (only the class
  color differs), and `filter.maxAuras` (the per-group cap).
- **Layout:** `axis`, `growH`, `growV`, `spacing`, `lineSpacing`, `perLine`, `scale`, `alpha`,
  `strata` and `level`, plus the name label's `label.*` rows.
- **Bars:** size, both textures and colors, `colorMode` and `bgColorMode` by dispel type, `drain`,
  `smooth`, the border block, the icon side and size, the spark and `sparkTimeless`, the three text
  blocks, `timeFormat`, the running-out color, and `pandemic` with its color.
- **Icons:** size, `zoom`, `dispelBorder`, the border block, the cooldown swipe (`cooldown`,
  `cooldownReverse`, `cooldownEdge`, `swipeAlpha`), `blizzardNumbers`, the two text blocks,
  `timeFormat`, the running-out color, and `pandemic`.
- **Text:** `autoSize`, `template`, both justifies, the icon block, the loop (`anim`, `animSpeed`,
  `animIntensity`, `animBounce`), the running-out color and `expiringBlink`, the three dispel-type
  options, and the glow block.
- **Profile-wide:** `dispelColors`, `enchantSlots`, the skin and its font and texture overrides, and
  Master scale and opacity.
- **Behavior:** `behavior.tooltips`, `tooltipAnchor`, `tooltipInCombat`, `clickThrough` and
  `cancelOnRightClick`.

**States per surface** (the matrix in `02_COVERAGE.md` takes one row per state that applies):

- **Amount.** Empty (the unlocked one-element outline). One. The placeholder set: five buffs, six
  debuffs or three enchants. Capped by `maxAuras`. Wrapped by `perLine`. A full container with many
  auras, a raid's worth of buffs.
- **Values.** Stacks of 2 to 9, and stacks of 10 or more. Under a minute. Under an hour. An hour or
  more. Timeless. A long name, a localized name, and an id the client cannot resolve.
- **Variety.** Every dispel type plus untyped. Buffs, debuffs and enchants. The class color of each
  unit.
- **Time.** Fresh, running out (under the threshold), in the pandemic window, timeless.
- **Mode.** Locked, unlocked, test mode, stood down, in a chain, in a preset preview, every skin.
- **Client.** Retail and WoW Forever draw the same features. Only the data differs: spell ids, and so
  names and icons.
- **Combat.** Test mode ends at combat start and refuses during it. Live buttons run under secret
  aura values, and restyles wait for combat to end.

**Event-driven features**, in the player's words:

- A buff or debuff lands, refreshes or falls off, and the container redraws (the engine).
- The target, focus or pet changes: the container shows the new unit's auras and repaints in its class
  color, and the Unit type gate opens or closes.
- Entering an instance opens or closes the zone gate.
- Combat starts and test mode ends, and so does a preset preview. Combat ends and held restyles apply,
  and the Blizzard frames are re-hidden.
- The aura restriction lifts and a stale class color catches up.
- A timed buff is learned (`modules/TimedSpells.lua`).
- A container's empty prediction flips its unlocked outline (`modules/EmptyWatch.lua`).
- A weapon enchant's name is redrawn after login.

## 1.2 The inventory

Discovery ran the command's two greps over tracked files outside `libs/`, `tests/_kit/` and `docs/`:
`modules/Preview.lua`, the `tests/` fixtures and suites, and `tools/spell-research/fixtures/` (seed-tool
DB2 fixtures, not preview data). The switch-and-builder grep found the rest; the citations below come
from it.

### A. Test mode

- **The switch.** `Preview.SetTestMode(on, why)` (`modules/Preview.lua:34-48`) is the only writer of
  `NS.State.testMode`. That value is session-only and starts `false` (`core/State.lua:21`).
- **The doors onto it**, all driving that one handler:
  - The Master controls *Test mode* row: `testModePath = "state.testMode"`, emitted by the composer
    (`settings/General.lua:58`, `:98`), its get and set at `settings/General.lua:169`, `:179`.
  - `/am test [on|off]` (`settings/Slash.lua:83`, `:392-404`), and `Sl.ToggleTestMode`
    (`settings/Slash.lua:692`).
  - The launcher menu's `isTestMode` and `toggleTestMode` (`core/LauncherSetup.lua:133-134`).
  - The skin picker's `spec.preview` (`core/SkinSetup.lua:357-384`).
  - The preset preview (`modules/Presets.lua:252`) and the preset picker's test button
    (`settings/PresetPicker.lua:293`).
- **What turns it off.**
  - Its own switch.
  - Combat start: `PLAYER_REGEN_DISABLED` (`core/AuraMaster.lua:186`).
  - A start in combat is refused with one gray line (`modules/Preview.lua:36-40`).
  - *Reset all settings* (`tests/test_pages_general.lua:106` pins it).
  - A start while stood down is refused (`tests/test_disabled.lua:580`).
  - The end of a preset preview (`modules/Presets.lua:203`, `:204`).
  - Re-locking does not end it: `ContainerClass:ShouldShow` reads the mode apart from the lock
    (`modules/Container.lua:734-742`).
- **The surfaces it fills.** Every enabled container that is not parked. While previewing, the engine
  is disabled so real auras do not draw underneath (`modules/Container.lua:918-924`). The placeholders
  are our own Buttons, dressed by the same `Style` code as an engine button and filled by
  `styler.FillPreview` (`modules/Preview.lua:180-203`).
- **The data sets** (`core/Constants.lua:436-459`, `C.PREVIEW_AURAS`). Each is a static literal table,
  so deterministic, in a constant, never SavedVariables.
  - `HELPFUL`, five buffs: Power Word: Fortitude 21562, Bloodlust 2825 (Magic), Shield Wall 871 (4 s,
    running out), Ignore Pain 190456 (3 stacks), Well Fed 19705 (no timer).
  - `HARMFUL`, six debuffs: Shadow Word: Pain 589 (Magic), Hex 51514 (Curse), Frost Fever 55095
    (Disease), Deadly Poison 2818 (Poison, 3 stacks), Rupture 1943 (Bleed, 4 s), Mortal Wounds 115804
    (untyped, no timer).
  - `ENCHANT`, three enchants: Windfury Weapon 33757, Flametongue Weapon 318038 (4 s), Instant Poison
    315584 (no timer).
- **The read path.**
  - `Preview.AurasFor(cfg, plan)` picks the set (`modules/Preview.lua:92-98`).
  - `placeholderCount` caps it by `maxAuras` and by the enchant slots (`modules/Preview.lua:160-170`).
  - `resolve` asks `NS.Compat.GetSpellInfo(spellId)` once per session for the client's own name and
    icon, and falls back to the literal `name` and `icon` when the client answers nothing
    (`modules/Preview.lua:106-117`).
- **State words.** None. `/am test` takes only `on` and `off` (`settings/Slash.lua:392`).

### B. The unlock preview

None. Unlocking is not the preview in this addon (B1, 2026-09-19, `modules/Preview.lua:13-16`). An
unlocked container keeps drawing its live auras. An **empty** one shows a one-element outline so it can
be found and dragged (`modules/Container.lua:785-825`, `modules/EmptyWatch.lua`). That outline is the
only thing unlocking draws in place of content, and it is marked `U` in the matrix. Re-locking hides it.

### C. The simulator

None. The addon builds no `LibKa0s-Sim-1.0` session: no `NewSeam`, no `Sim:New`, no `sim` verb, no
launcher *Sim mode* entry and no Master controls *Sim mode* row. preview-mode's simulator is a **MAY**.
`scope.md` gives the structural reason a simulator could not show the main thing the addon draws: the
aura engine shows only real auras ("Fake auras inside the engine", `docs/scope.md`, *Out of reach on
this client*).

### D. One-shot previews and showcases

- **The Text section's Preview box.** `Text.PreviewLine` on `C.TEXT_SAMPLE_AURAS[auraType]`
  (`settings/Text.lua:303`, `core/Constants.lua:425-428`). It draws text only: Ignore Pain for buffs,
  Shadow Word: Pain for debuffs. Size to fit measures the same samples and `Style.TIME_SAMPLES`
  (`modules/Style_Text.lua:819-830`).
- **The preset preview on the real screen.** It writes a Replace and turns test mode on
  (`modules/Presets.lua:233-253`). The snapshot it keeps in `presets.previewSnapshot` is the player's own
  containers, saved so a crash gives them back. It is not simulated data. The presets spec ratified it
  (`docs/scope.md`, *Presets*).
- **The first-run preset picker.** Its lock and test buttons drive the same switch
  (`settings/PresetPicker.lua:293`).
- **The skin picker preview**, shown in test mode (above).
- **No `debug hold`.** No one-shot value hold exists.

### E. Sample people

None. The addon draws no named person anywhere: its placeholders are auras, not players.
`tests/test_sample_names.lua` fails the run on a `Sample…` or `Mock…` person literal in any tracked
file outside `libs/`, `tests/` and the frozen bundles. No real realm and no `Name-Realm` pair appear in
shipped code.

### F. Suites

Every case below goes red if the data stopped reaching the renderer. Each asserts on what
`FillPreview` received or on a recorded region, never on the constant alone.

- **`tests/test_preview.lua`**, 32 cases. Every placeholder is drawn where `Preview.Offset` puts it
  (`:35`). The cap (`:54`, `:103`). The enchant set per slot (`:64`, `:573`). Redress and hide
  (`:86`, `:117`). The class snapshot (`:142`). Wrap (`:160`). Dispel tints (`:183`, `:213`). Style
  switches and pools (`:241`-`:287`). Hover (`:311`). The extent (`:335`-`:372`). Text pieces and glow
  (`:395`, `:418`). The set by aura type (`:470`-`:496`). The client's name and icon with the literal
  fallback (`:511`). The debuff set's composition (`:546`). Size to fit (`:590`). The markers (`:630`,
  `:649`). Parking (`:667`).
- **`tests/test_anchors_teststrip.lua`**, 8 cases: the strip on each root, docking, chains, stacking,
  re-placing, the drop, parking, and secret geometry (`:53`-`:200`).
- **`tests/test_render_coverage.lua:449`, `:457`, `:465`.** Every Bars, Icons and Text row reaches a
  drawn region on a live button **and** on the preview. A row marked `coverage = "engine-only"` must
  fail to reach the preview, so a stale exemption also fails. Four rows carry that mark:
  `container.bars.smooth` (`settings/Bars.lua:58`), `container.bars.pandemic`
  (`settings/Bars.lua:223`), `container.icons.pandemic` (`settings/Icons.lua:135`) and
  `container.text.expiringBlink` (`settings/Text.lua:507`).
- **`tests/test_presets_preview.lua`**, 20 cases: the preset preview's snapshot, restore, combat and
  profile switches.
- **The doors, the refusals and the lifetime:**
  - Master controls: `tests/test_pages_general.lua:80`, `:96`, `:106`.
  - Session-only: `tests/test_state.lua:33`.
  - The verb: `tests/test_slash.lua:136`, `:154`.
  - The launcher: `tests/test_launcher.lua:285`, `:309`, `:365`, `:382`, `:575`.
  - The skin picker: `tests/test_skin_picker.lua:239`, `:250`, `:288`.
  - Stood down: `tests/test_disabled.lua:580`.
- **The Text Preview box:** `tests/test_pages_text.lua:159`-`:196`, `:570`, `:593`.
- **Placeholder time text and layout:** `tests/test_style.lua:143`, `:152`, `:208`, `:745`.
- **Sample names:** `tests/test_sample_names.lua`.

### G. Smoke rows

Rows that run test mode or a preview, from `docs/smoke-tests.md`. An unnamed client is Retail, as the
file's introduction says.

| ID | What it checks | Client | Signed off |
|---|---|---|---|
| CONT-14 | Closing a container clears its placeholders | Retail | yes |
| CONT-17 | The TEST tag on the drag strip | Retail | yes, owner 2026-10-10 |
| CONT-18 | Test mode on and off, combat ends it, refused in combat | Retail | yes, owner 2026-10-10 |
| CONT-19 | Each container previews its own kind, with names and real icons | Retail only | yes, owner 2026-10-10 |
| CONT-20 | Switching kind while previewing; the cap | Retail | yes, owner 2026-10-10 |
| CONT-21 | Weapon enchant placeholders | Retail only | see the row |
| CONT-27 | No TEST over locked placeholders | Retail | see the row |
| CONT-28 | The test-mode strip on each chain | Retail, then WoW Forever | see the row |
| CONT-34 | The test strip docked on the drag strip | Retail, then WoW Forever | see the row |
| LAYOUT-20 | A chain in test mode | Retail | see the row |
| STYLE-13 | Placeholder time text and the running-out color | Retail | yes, owner 2026-10-10 |
| TEXT-18 | Built-in templates and the Preview box | Retail | see the row |
| SKIN-5, SKIN-19, SKIN-32, SKIN-41, SKIN-44, SKIN-53 | The skin picker previews in test mode; the furniture and bars in test mode | Retail | see each row |
| PRESETS-10, -13, -14, -15, -24, -25, -42, -46 | The preset preview and the picker's test button | per row; -13, -25 and -42 on both clients | see each row |
| LOC-1 | Placeholder names come from the client | Retail, non-English | see the row |

No smoke row runs test mode's placeholder **names and icons** on WoW Forever. CONT-28 and CONT-34
check the strip there, not the placeholders' content.

### H. Docs

- `README.md:53-55`, `:94`, `:99`, `:170`.
- `docs/scope.md`, *What it does*, the Test mode bullet.
- `docs/slash-dispatch.md:62`, `:78-85`, `:120`, `:160-161`.
- `docs/debug.md:351` (the `Preview` tag).
- `docs/known-limitations.md:187-188`, `:306-311`.
- `docs/module-map.md:121`.
- `docs/settings-panel.md:909`.

## 1.4 The client split

Both clients draw every surface above. No test-mode surface is gated to one client
(`docs/module-map.md`, *Per-client features*: "The spell categories are the per-client data, not
per-client features"). What differs is the data. The placeholder sets are one table for both clients.
They are not split per client the way the seed lists are (`defaults/Categories_Retail.lua`,
`defaults/Categories_Forever.lua`).

**Currency per client.** Each id was checked in the frozen `SpellName` of each client's seed bundle. Each
literal fallback icon was checked against every `SpellMisc.SpellIconFileDataID` on that client.

| Set | Spell id | Retail 12.1.5.70783 | WoW Forever 1.60.1.70938 | Fallback icon used by any Forever spell |
|---|---|---|---|---|
| HELPFUL | 21562 | Power Word: Fortitude | resolves, as **Prayer of Fortitude** (a different spell's name and icon) | — |
| HELPFUL | 2825 | Bloodlust | **missing** | yes (136012) |
| HELPFUL | 871 | Shield Wall | Shield Wall | — |
| HELPFUL | 190456 | Ignore Pain | **missing** | **no** (1377132) |
| HELPFUL | 19705 | Well Fed | Well Fed | — |
| HARMFUL | 589 | Shadow Word: Pain | Shadow Word: Pain | — |
| HARMFUL | 51514 | Hex | **missing** | yes (237579) |
| HARMFUL | 55095 | Frost Fever | **missing** | yes (237522) |
| HARMFUL | 2818 | Deadly Poison | Deadly Poison | — |
| HARMFUL | 1943 | Rupture | Rupture | — |
| HARMFUL | 115804 | Mortal Wounds | **missing** | yes (132355) |
| ENCHANT | 33757 | Windfury Weapon | **missing** | **no** (462329) |
| ENCHANT | 318038 | Flametongue Weapon | **missing** | yes (135814) |
| ENCHANT | 315584 | Instant Poison | **missing** | yes (132273) |

- **Retail.** All 14 ids resolve, so every placeholder draws the client's own name and icon. That
  matches CONT-19's signed-off row.
- **WoW Forever.** 6 of 14 resolve.
  - The other eight draw their English literal name: a Retail spell that does not exist on the client,
    Frost Fever (a Death Knight disease on a client with no Death Knights) among them.
  - Two of the eight fall back to an icon file no Forever spell uses: 1377132 (Ignore Pain) and 462329
    (Windfury Weapon). Each probably draws a blank or missing-texture icon. Only an in-game read
    settles it, so it becomes a smoke row (`03_FIX_LIST.md` TS-1).
  - 21562 resolves to Prayer of Fortitude rather than Power Word: Fortitude.
  - The Text Preview box's buff sample, Ignore Pain (`core/Constants.lua:426`), is a Retail-only name
    on Forever as well. It draws no icon there.
- **Forever has replacements with the same shape**, verified in the same frozen `SpellName` and, for the
  dispel type, `SpellCategories.DispelType`:
  - Power Word: Fortitude rank 1 is 1243.
  - Power Infusion 10060 is Magic.
  - Curse of Tongues 1714 is Curse.
  - Devouring Plague 2944 is Disease.
  - Mortal Strike 12294 is untyped.
  - Windfury Weapon 8232, Flametongue Weapon 8024 and Instant Poison 8679 are the enchants.
  - Shadow Word: Pain 589, Deadly Poison 2818 and Rupture 1943 already resolve.
  - Forever has no Ignore Pain. A stacking buff is picked in Phase 2b, against the same table.
- **The Bleed tint on Forever.** The placeholders tint a Bleed edge through
  `NS.Compat.SetAuraBorderColor` (`core/Compat.lua:460-471`). That falls back to the client's
  `DebuffTypeColor`, and whether Forever's palette carries `Bleed` has not been measured. It goes in the
  same smoke row.
- **Identity shape.** Not applicable: no sample person is drawn.

## 1.5 Secret values and combat

- **Test mode cannot show a combat state.** It ends at `PLAYER_REGEN_DISABLED`
  (`core/AuraMaster.lua:186`) and refuses a start in combat (`modules/Preview.lua:36-40`). Both are
  pinned by cases (`tests/test_pages_general.lua:96`, `:106`) and by CONT-18 in game. There is no
  simulator to refuse.
- **What arrives secret.** On Retail in combat, aura data is secret, and the engine's buttons refuse
  addon access (`client-quirks-§2`; `docs/scope.md`, *Out of reach*). The addon does not read aura
  values in combat. It hands the engine declarations, and the engine draws.
- **Paths that do meet secrets:**
  - **Frame geometry under an attached anchor**, which the strips, the outline and the extent measure.
  - **The two aura readers.** `modules/EmptyWatch.lua` and `modules/TimedSpells.lua` are gated by
    `core/Secrets.lua` (`modules/EmptyWatch.lua:339`).
- **Headless cases with secrets.** `tests/wow_mock.lua` plants a sentinel secret number: a table whose
  arithmetic and comparison metamethods raise the client's error, named by a planted `issecretvalue`.
  Suites built on it include:
  - `tests/test_anchors_teststrip.lua:200`: the strip on secret edges.
  - `tests/test_anchors_handle.lua`, `test_anchors_attach.lua` and `test_anchors_place.lua`.
  - `tests/test_emptywatch.lua`, `test_timedspells.lua` and `test_secrets.lua`.
  - The sentinel raises on exactly the operations a plain number would let through. It is this repo's
    own stand-in for the kit's `tests/_kit/secrets.lua`, and it covers the same ground for these
    paths.
  - In the matrix these rows are `K`, not `—`.
- **The combat transition.** Test mode ending at combat start is `K` and `M` (CONT-18). A preset
  preview ended by combat is `K` (`tests/test_presets_preview.lua:314`, `:351`) and `M` (PRESETS-15).
  Restyles held until combat ends are `K` (`modules/ContainerManager.lua`, `CM.MustDefer`) and `M`
  (COMBAT-1). Each display goes back to its live engine when test mode ends
  (`modules/Container.lua:918`).
- **The restriction model.** The aura restriction catch-up (`ADDON_RESTRICTION_STATE_CHANGED`, the
  `options-ui-§17` deviation row) is `K`. No restricted send exists: the addon sends no chat.

## 1.7 The baseline

Run on 2026-12-09 through `~/.claude/dev-copilot/bin/ka0s-bounded`, output in the session scratchpad:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 240 files |
| `lua tests/run.lua` (Retail profile) | 2639 passed, 0 failed, 1 skipped, 2640 total |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2638 passed, 0 failed, 2 skipped, 2640 total |
| `python3 -m pytest -q tools/spell-research` | 458 passed |

The baseline is green, so Phase 2 is not blocked on it.
