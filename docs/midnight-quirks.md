# Midnight quirks — the 12.1 aura restrictions and how this addon works around them

This file has two parts: the collection's client-quirks catalog, vendored whole from the Ka0s WoW Addon Standard between the markers below and never edited here, and then this addon's own quirks under `## AuraMaster-specific quirks`.

<!-- BEGIN VENDORED: quirks catalog v2.153.1 (source: WowAddonStandards) -->
> Part of the **[Ka0s WoW Addon Standard](https://github.com/tusharsaxena/WowAddonStandards/blob/master/standards/STANDARDS.md)** — the split standard. This section is vendored whole into the `docs/midnight-quirks.md` of every addon that ships on Retail (§1), so its links are absolute. Cross-references use the `filename-§N` form (see the index's section map).

## Client quirks

The **Retail** catalog: the client behaviors the collection paid for more than once on Retail. Its WoW
Forever counterpart is forever-quirks, a separate catalog vendored into `docs/forever-quirks.md` (owner
ruling of 2026-11-10); an addon carries the catalog of each client its roster **Clients** value names (§1). Each entry here was discovered
**independently in two or more Ka0s repositories**, written up in each, and promoted by a harvest so the
next addon reads it instead of rediscovering it. A behavior one repo found stays in that repo's
`docs/midnight-quirks.md` until a second repo meets it.

*Why this section exists.* By 2026-11-06 eleven addons kept a private `docs/midnight-quirks.md`, 2,073
lines and about 133 entries between them, and about 81 of those entries were 21 behaviors written up
independently two to eight times. Nine of the eleven opened with their own restatement of the 12.0 secret
rules. Three write-ups contradicted this standard, and one contradiction was this standard's own error
(events-frames-taint-§2, *The combat-start edge*). A catalog was proposed and deferred twice, on
2026-08-25 and 2026-09-22, because an inventory rots; the build stamp per entry (§1) is the answer to that
objection (WowAddonStandards `harvests/2026-11-06/02_FINDINGS.md`, F3-01; every write-up quoted in
`harvests/2026-11-06/03_EVIDENCE.md`, Part A).

### 1. How an entry is written, and how it expires (MUST)

Every entry **MUST** carry:

- **The behavior**, stated as what the client does, not as advice.
- **Measured:** the client build or date it was observed on, where any write-up recorded one. An entry with
  no measurement says *not measured*; that is a weaker entry, not a missing field.
- **Cost:** what happened to an addon that did not know it.
- **Client:** the client it was measured on (clients-§1). Every entry here is a Retail entry, and an entry that names no client is Retail. A behavior measured on WoW Forever is written in forever-quirks, not here, and is not assumed to hold on Retail; forever-quirks-§2 states which of this catalog's entries have been measured on Forever.
- **Do:** the workaround, as a rule an addon can follow.
- **Source:** the deepest write-up — the repo and document that probed furthest — and the harvest that
  promoted it. Every version is quoted in that harvest's `03_EVIDENCE.md`.

**Expiry.** An entry describes a client, and clients move. When the retail interface number moves past the
newest *Measured* stamp in an entry and an addon observes otherwise, the entry is corrected in a standard
release — not worked around in the addon. An entry nobody can reproduce moves to §6 as an open probe rather
than being deleted, because the behavior may only have moved.

**What an addon does with this section (MUST): carry it as a vendored block.** This section and its
Forever counterpart, forever-quirks, are the parts of the standard an addon carries a **copy** of, because it is reference data about the game client
that a working addon needs offline, next to the code that works around it — not a rule, which is only ever
pointed at. Every addon whose roster **Clients** value includes Retail (`Retail · Forever`, `Retail` or
`Retail (port pending)`, clients-§2) carries `docs/midnight-quirks.md` (documentation-§3), and it is two parts: the vendored block,
opened by a `BEGIN VENDORED` HTML comment naming the catalog's version and source and closed by an
`END VENDORED` HTML comment, each spelled exactly as `/dev-copilot:wow-revendor-standards` writes it; then
the addon's own section. The markers are described here rather than shown, because this text travels
inside them: a literal marker in the vendored copy would give the file a second end marker for the next
re-vendor to cut at.

```markdown
[the BEGIN VENDORED comment, stamped quirks catalog v<X.Y.Z>]
… this section, whole …
[the END VENDORED comment]

## <Addon>-specific quirks

… the addon's own quirks: one no second repo has met, its per-event costs, its own probe tables …
```

- The block is **copied whole and replaced wholesale** by `/dev-copilot:wow-revendor-standards`, stamped with
  the standard version it came from, under the same discipline as `libs/LibKa0s/` (anti-pattern #45): never
  a subset, **never edited inside the markers**. A local edit inside them is reverted by the next revendor,
  and the behavior it fixed comes back with no cause in the addon's history; a correction belongs in the
  addon's own section, where the next harvest finds it.
- The addon's own section **MUST NOT** restate a behavior the block carries. When a harvest promotes an
  entry, the revendor prunes the addon's copy: the upstream entry is the deeper write-up, and two live
  copies of one finding is the shape that drifted three times into contradiction.
- An addon with no quirks of its own still carries the block, with an empty own section.
- **One file per client.** A `Forever` addon carries no `docs/midnight-quirks.md`: it carries
  forever-quirks in `docs/forever-quirks.md` instead, and a `docs/midnight-quirks.md` left in it is a
  retired name (documentation-§3). A `Retail · Forever` addon carries both files and files each finding of
  its own under the client it was measured on (forever-quirks-§1).

**Contested behaviors are not rules.** Where two repos recorded opposite behavior and nobody has probed
the difference, the entry goes in §6 with both sides and the probe that would settle it.

Behaviors this standard already states elsewhere are not repeated here: the unknown-event raise
(events-frames-taint-§1), `Settings.OpenToCategory`'s numeric ID and collapsed parent (options-ui-§2),
the protected category switch in combat (options-ui-§2, anti-pattern #88), a secret through `tostring` and
`..` (events-frames-taint-§8), lockdown at `PLAYER_REGEN_DISABLED` (events-frames-taint-§2), the spec
readers' move to `C_SpecializationInfo` (compat, `LibKa0s-Compat-1.0`) and `SendChatMessage`'s move to
`C_ChatInfo` (compat).

### 2. Secret values

**A secret boolean cannot be tested at all.** `if`, `not`, `==` and `and`/`or` on a secret boolean raise
("attempt to compare … (a secret boolean value)"); the value is unusable in Lua, not merely unprintable.
A **non-boolean** secret (a string, a number, a table) may be compared with `nil` (`v == nil`,
`v ~= nil`): nil-ness is never secret, and five repos build iteration and stale checks on it. A truth test
on one (`if s then`, `s or 0`) is contested (§6); until it is probed, compare with `nil`.
`DurationObject`'s `HasExpired`, `HasStarted`, `IsActive` and `IsZero` come back secret in combat, and an
engine button's `IsShown` has answered a secret boolean out of combat. *Measured:* 12.0.7 (probe table);
12.1 (`IsShown`). *Cost:* a raise on every refresh tick of the path that tests it. *Do:* check
`issecretvalue` before any test; route a secret boolean to a C-side consumer
(`C_CurveUtil.EvaluateColorValueFromBoolean`, `SetAlphaFromBoolean`), or treat it as the cautious answer
(a secret lockdown reads as locked, a secret restriction as active, a secret claim as no claim). Two repos
disagree on whether to gate before the C-side call; that disagreement is recorded in `LibKa0s`
`docs/api/Compat` and is not ruled here. *Source:* KickCD `docs/midnight-quirks.md`, "Secret booleans are
unusable"; seven repos (harvest 2026-11-06, Q6). The `nil` comparison: MultiMeters `docs/ARCHITECTURE.md`,
the one exception its secret handling leans on ("`value or 0` is a truth test and raises; `value == nil and
0 or value` does not"); five repos (harvest 2026-12-07).

**A secret cannot be a table key.** Indexing or assigning with a secret key raises "attempted to perform
indexed assignment on a table that cannot be indexed with secret keys". `UnitGUID` on a follower-dungeon
pet (`party3pet`) answers a secret string. *Cost:* a raise on every refresh tick for a roster keyed by
GUID. *Do:* guard a key with `IsSafeKey` (`LibKa0s-Compat-1.0`) or `issecretvalue` before keying; a
secret GUID is never a handle. *Source:* MultiMeters `docs/midnight-quirks.md`, the follower-dungeon pet
GUID; seven repos (Q7).

**A secret never reaches SavedVariables, and one that does is written as `nil`.** A value captured as
secret stays secret after combat ends, and the client writes a secret to SavedVariables as `nil` — or,
where it was a key, loses the entry. *Measured:* a reload probe, 2026-10-25. *Cost:* silent data loss on
the next reload. *Do:* store a plain value or nothing; never store a captured secret to read later.
*Source:* Combat Trail `docs/known-limitations.md`, the reload probe its race mode carries; three repos (Q21).

**A frame handed a secret has secret geometry, and so does everything anchored to it.** After
`StatusBar:SetValue(secret)` (or `SetAlphaFromBoolean`, or anchoring to an aura engine container) the
frame `HasSecretValues`: its width, points and frame level read secret, out of combat too, and the
taint runs down the anchor chain to every frame anchored to it; a tooltip showing hidden information has
secret geometry. A secret size's `type` is `"number"`, so a type check lets it through, and
`BackdropTemplate`'s own arithmetic on a secret size raises. *Cost:* a raise inside Blizzard code, or a
layout computed from a secret. *Do:* compute layout from configuration and never read geometry back from a
frame that was handed a value; keep a record of the alpha you set rather than calling `GetAlpha()`; read a
frame level under a restricted anchor through a secret-safe guard (frame-layering). *Source:* AuraMaster
`docs/midnight-quirks.md`, the aura engine container entries (measured and dated); six repos and
`LibKa0s` `docs/api/Widgets` (Q8).

**While auras are secret, the aura readers raise rather than answer.** `C_Secrets.ShouldAurasBeSecret()`
answers true in every combat context, the open world included, and while it does
`C_UnitAuras.GetAuraDataByIndex`, `GetUnitAuras` and `GetAuraSlots` raise "Auras cannot be accessed when
secret while tainted by '<addon>'" on every call. The `UNIT_AURA` payload table arrives plain, but its
`addedAuras` is secret, so no aura id reaches addon code that way or through
`GetAuraDataByAuraInstanceID` either. Out of combat every route reads, inside a dungeon between pulls too.
*Measured:* 12.1.0 (120100), 2026-09-18, in open-world combat, on a target dummy, on dungeon trash and in a
boss encounter: 7,500 calls, 0 readable ids. *Cost:* a scan that guards the return with `issecretvalue`
never reaches the guard; the raise takes the whole pass down. *Do:* ask `ShouldAurasBeSecret` (or the
restriction) before any aura read, `pcall` the read and treat a failure as "secret now", keep the last
plain result, and catch up after combat; show auras in combat only through Blizzard's own engine. The same
raise is measured on Forever (forever-quirks-§3). *Source:* AuraMaster `docs/midnight-quirks.md`, "Aura
data is secret, and in 12.1 it is secret wholesale"; two repos, with OutfitterReborn `modules/States.lua`
(harvest 2026-12-07).

**The `C_StringUtil` number-formatter instances refuse a secret; `AbbreviateNumbers` takes it.** A
formatter instance (`CreateAbbreviatedNumberFormatter`, `CreateNumericRuleFormatter`) is documented
`AllowedWhenUntainted`, and its `:FormatNumber(n)` raises on a secret from addon code, which is always
tainted. `AbbreviateNumbers` is `AllowedWhenTainted`: it formats a secret, and takes a
ladder of its own through its second argument, an **options table** that holds the config:
`AbbreviateNumbers(v, { config = CreateAbbreviateConfig(tiers) })`. Without one it drops the decimals from
10M up ("24M"). Two mistakes fail without an error: the config passed bare is ignored, and the tiers must run
**largest first**. A value below every tier is written raw, decimals and all, and a breakpoint of 0 is
refused, so end the list in a tier just above 0 (`1e-9`). *Measured:* a live DPS of 251 / 13 drew
`19.3076923076...` in Combat Trail, which passed the config bare and smallest first (2026-12-30).
*Measured:* the owner's in-combat screenshot, 2026-11-13 (12.1.5): the live figures read `24M` and
`363477`, served by `AbbreviateNumbers` and `FloorToNearestString`, not by an instance. *Cost:* a raise per
secret cell per refresh, caught or not, and a cell that falls back to a bare figure. *Do:* format a plain
value with the instance and a secret one with `AbbreviateNumbers`, trusting a config only after it renders
known plain values exactly; never divide or round a meter value in Lua. Handing a formatter to an engine
binding (an aura engine's `SetApplicationCount`) is not this case, because the engine calls it untainted.
Measured on Forever too, with three more `C_StringUtil` readers that take a secret (forever-quirks-§3).
*Source:* MultiMeters `modules/Format.lua`, the formatter-instance header; two repos, with CombatTrail
`docs/midnight-quirks.md` (harvest 2026-12-07).

**A restricted spell's cooldown: branch on `isActive`, paint with the duration object.** In a restricted
state `C_Spell.GetSpellCooldown`'s timings are secret while `isEnabled` and `isActive` stay plain
(documented NeverSecret). `GetSpellCooldownDuration` answers a **zeroed** object, not `nil`, when there is
no cooldown, and a fresh object per call. *Cost:* raw `SetCooldown` with a secret start or duration raises;
a nil check passes the zeroed object. *Do:* decide from `isActive`; paint with
`Cooldown:SetCooldownFromDurationObject`, which accepts the object from tainted code. *Source:* KickCD
`docs/midnight-quirks.md`, the cooldown probe table; four repos (Q9).

**`notInterruptible` is secret, and the interruptibility events make it plain.** The cast info's
`notInterruptible` is secret; `UNIT_SPELLCAST_INTERRUPTIBLE` / `_NOT_INTERRUPTIBLE` deliver it plain.
`CastingBarFrameTemplate`'s built-in `OnUpdate` compares `GetTime()` with a secret `maxValue` and raises
when the bar shows another unit. *Do:* split the gate — the color path takes the secret C-side, the logic
path takes the event's plain value; do not inherit `CastingBarFrameTemplate` for a unit other than the
player. *Source:* KickCD `docs/midnight-quirks.md`, "split the gate in two"; two repos (Q13).

**`InChatMessagingLockdown` can answer a secret.** *Do:* read it through a guard and treat a secret as
locked. *Source:* DropWatcher and QuickComms `core/Compat.lua` (byte-identical), Combat Trail; three repos (Q27).

### 3. Events

**A valid event can register without complaint and never fire.** `GUILDBANKFRAME_OPENED` and
`GUILDBANKFRAME_CLOSED` register and never fire (*Measured:* 12.0.7); `UNIT_SPELLCAST_SUCCEEDED` is suppressed for protected interrupts;
`UNIT_HEALTH` and `UNIT_NAME_UPDATE` never fire for compound tokens such as `party1target`;
`GET_ITEM_INFO_RECEIVED` does not fire for an item already cached. This is the inverse of the
unknown-event raise (events-frames-taint-§1) and it is silent: nothing errors. *Cost:* a feature that
never runs, with nothing in the log. *Do:* confirm a new event fires in game before building on it, and
prefer an edge with a second source (a frame's `OnShow`, a gated timer) where the event is known to be
silent. *Source:* BankLedger `docs/midnight-quirks.md`, `GUILDBANKFRAME_OPENED`; four repos (Q20).

**Client state can lag its own event, or change with no event at all.** `IsMounted()` has flipped by the
time `PLAYER_MOUNT_DISPLAY_CHANGED` arrives while `C_PlayerInfo.GetGlidingInfo`'s `canGlide` sometimes has
not; after `INSPECT_READY` some slots still answer an item id with no link; switching bank tabs fires no
event, and the live warband tab has taken over a second to catch up; chat lockdown clears with no event.
*Cost:* a read at the edge answers the old state, and the display stays wrong until the next unrelated
event. *Do:* answer at the edge **and once more after a short settle** (a fraction of a second, a bounded
retry), never a poll. *Source:* MultiMeters `docs/midnight-quirks.md`, "some client state lags its own
event"; six repos (Q19).

**An empowered cast fires `UNIT_SPELLCAST_EMPOWER_*`, not the channel events.** `UnitChannelInfo`
reports it, but `UNIT_SPELLCAST_CHANNEL_START` / `_STOP` do not fire for it, and its release fires
`UNIT_SPELLCAST_SUCCEEDED` with the same cast GUID. *Do:* register the `EMPOWER_*` events wherever channels
are tracked. *Source:* KickCD `docs/midnight-quirks.md`, empowered casts; three repos (Q12).

**`ADDON_RESTRICTION_STATE_CHANGED` fires *before* enforcement.** The `Activating` state arrives before the
restriction begins, and access is still permitted during that dispatch; a dungeon restriction type has
gone active on entry and not cleared, yet auras, meter values and GUIDs stayed readable out of combat inside
the dungeon and between packs of a key: secrecy followed the Combat type (AuraMaster, measured 12.1.0;
MultiMeters; harvest 2026-12-07). Read the restriction type by its `Enum.AddOnRestrictionType` member
name — a member can be missing on some builds. *Measured:* 12.1.0, 2026-09-18. *Do:* treat `Activating`
as the last moment to read, not as the start of the restriction. The payload's second argument is
contested (§6). *Source:* AuraMaster `docs/midnight-quirks.md`, the restriction types; six repos (Q10).

### 4. Combat and secure frames

**Blizzard's aura buttons are forbidden to addon code, and `IsForbidden()` can say otherwise.** In
combat every call on a Blizzard aura button's objects raises "Attempt to access forbidden object from code
tainted by an AddOn"; in an instance (seen in Mythic+) the same buttons answer `IsForbidden()` `false` and
still refuse every read, `GetChildren` included. *Do:* never read Blizzard aura buttons; where a frame
must be inspected, `pcall` the read and treat a failure as forbidden. *Source:* PartyFrameEnhanced
`docs/midnight-quirks.md`, forbidden aura buttons; three repos (Q14).

**Escape runs a protected `Hide()` in combat.** A secure or protected frame listed in `UISpecialFrames` is
hidden by `CloseSpecialWindows`, which is a protected action in combat. *Do:* list a non-secure proxy in
`UISpecialFrames` and hide the protected frame from it out of combat, or keep protected frames out of the
list. *Source:* WhatGroup `docs/midnight-quirks.md`, the escape proxy; two repos (Q24).

**An addon's write to Blizzard's secure surface during boot can taint the game menu's buttons.** A
`StaticPopupDialogs` entry written at file load, a `SecureActionButtonTemplate` created at login, or a
`UISpecialFrames` insert at login has made the game menu's Logout (and Settings, Macros) raise
`ADDON_ACTION_FORBIDDEN … 'callback()'`, attributed to the addon, on a fresh `/reload` with no use of the
addon. Registering a settings category at login does not: WhatGroup first listed it as a cause and
retracted that as a misdiagnosis, and options-ui-§9 keeps registration at login. *Measured:* not stamped;
reproduced and fixed in two repos. *Cost:* the player cannot log out from the menu, and the error names the
addon. *Do:* create popups, secure buttons and `UISpecialFrames` entries on first use, not at load; build a
settings canvas's body on the frame after its `OnShow`, not inside it, because the menu's flows can
dispatch that `OnShow` inside a secure-execute chain. Why the taint reaches the menu is contested (§6).
*Source:* WhatGroup `docs/midnight-quirks.md`, "Lazy popup and secure button (GameMenu Logout taint)"; two
repos, with LibKa0sSkinTester `settings/Schema.lua` (harvest 2026-12-07).

### 5. Item, tooltip, enum and realm data

**Item data is nil until cached, and the load event has holes.** `GetItemInfo` answers nothing for an
uncached item; `GET_ITEM_INFO_RECEIVED` does not fire on an addon's first scan for an item the client
already holds; an uncached item's tooltip is not empty but a legible `RETRIEVING_ITEM_INFO` line; a failed
load drops its wait and nothing asks again. *Cost:* a blank or wrong row that never repairs. *Do:* load
through `LibKa0s-Item-1.0`'s cache-then-callback path (library-stack-§7), treat `RETRIEVING_ITEM_INFO` as
not-yet-loaded, and re-ask after a failed load. *Source:* ConsumableMaster `docs/midnight-quirks.md`, the
first-scan hole; seven repos (Q15).

**`C_TooltipInfo` returns raw templates.** Tooltip lines can carry the unexpanded plural grammar
`|4singular:plural;` (*Measured:* 12.1.5, "for the next 3 |4hour:hrs; 49 min") and a no-break space that
Lua's `%s` does not match. *Cost:* a parser that knew only the expanded words read no duration and called a
tradeable drop expired. *Do:* expand `|4…;` before matching, and match the no-break space explicitly.
*Source:* DropWatcher `docs/midnight-quirks.md`, the trade window; two repos (Q16).

**Tooltip line text can be secret** under an addon restriction, including through `TooltipDataProcessor`.
*Do:* guard each line before matching. *Source:* DropWatcher `docs/midnight-quirks.md`; two repos (Q17).

**Blizzard renumbers enums; resolve a member by name, never by number.** One build's
`Enum.TooltipDataLineType` and bank-tab values are not the next build's, and a member can be absent on a
build. *Cost:* a numeric guess for a member the build does not expose landed on an unrelated bank
container. *Do:* read `Enum.X.Member`, and handle its absence; localization-§4 already forbids the string
spelling. *Source:* DropWatcher `docs/midnight-quirks.md`, the research's enum values; five repos (Q18).

**`GetNormalizedRealmName` is nil early in login.** *Cost:* a stored `Name-` key with no realm. *Do:* never
build a `Name-Realm` key before the realm is known; defer, or fall back to `GetRealmName` with its spaces
and hyphens removed. *Source:* DropWatcher `docs/midnight-quirks.md`, realm names; four repos (Q25).

**On Forever a character's name is two words, and its realm is a long label.** Moved to forever-quirks-§4
in v2.117.0, with the Forever catalog; it was here from v2.103.0 to v2.116.0.

**A template-less `FontString` with no font raises on `SetText`.** "Font not set" from a `FontString`
created without a template or `SetFontObject` takes the addon down at load; a mock that does not enforce it
passes every test. *Do:* give every bare `FontString` a font object before its first `SetText`; the kit's
mock enforces it. *Source:* MultiMeters `tests/mock_frame.lua`, the font-not-set guard; three repos and
`LibKa0s` (Q22).

**An addon-supplied font file loads lazily, and text drawn before it loads stays blank.** A font a media
pack or the addon registers (any path outside `Fonts\`, which the client always has loaded) is loaded on
first use. Text first drawn in it before the load completes draws empty, measures 0 or nil, and stays empty
until it is written again. Drawing on a hidden frame does not load the font; drawing on a shown frame does.
`PLAYER_ENTERING_WORLD` fires while the loading screen is still up, and `LOADING_SCREEN_DISABLED` marks its
end. *Measured:* an A/B with the client cache renamed away, 2026-09-27 (12.1): only the addon font's text
ever blanked, and drawing each addon font on a shown frame first removed every blank. *Cost:* a label
written once (an engine-written aura name, a one-shot layout width) stays blank or mis-sized for its whole
life. *Do:* prime every addon font on a shown off-screen frame before drawing in it, prime again after
`LOADING_SCREEN_DISABLED`, and read a 0 or nil width as "not yet" (estimate from the size) rather than as
fact. *Source:* AuraMaster `docs/midnight-quirks.md`, "An addon font loads lazily, and the engine writes a
name once"; three repos, with RangeMaster `modules/Style.lua` and DropWatcher `modules/CompactGroup.lua`
(harvest 2026-12-07).

### 6. Open probes — contested behaviors (not rules)

Each needs an in-game probe, recorded with the build, before any section of this standard changes.

- **WoW Forever behaviors.** Moved to forever-quirks in v2.117.0: its §5 holds the Forever open probes,
  the missing-API surface (LibKa0s#44) among them.
- **`string.format` on a secret.** events-frames-taint-§8 says it raises, with three repos; two say it
  works, one with a mid-combat observation. The likely difference is the specifier (`%s` against `%d` and
  `%.1f`) or that the result is itself a secret string. Probe each specifier, in combat, on a damage-meter
  value and a `UnitHealth` value. Until then §8's rule stands. A lead, not a resolution: on Forever
  `string.format("%d", secret)` answered a secret string (CombatTrail, build 70888, listed in
  forever-quirks-§5), and a Forever measurement does not settle a Retail probe.
- **`ADDON_RESTRICTION_STATE_CHANGED`'s second argument.** One repo documents an
  `Enum.AddOnRestrictionState` value; three (one measured) record a boolean as well. Handle both shapes.
  The 2026-09-22 harvest called this settled, and it is not. A lead: AuraMaster records it both ways,
  `(type, active)` in `docs/midnight-quirks.md` and `active=<0|1|2>` read as `Enum.AddOnRestrictionState`
  in `docs/debug.md` (harvest 2026-12-07).
- **`SetAllPoints(parent)` on a secure button at load.** One repo records "Cannot anchor protected frames
  to regions" and uses the implicit-parent form; another anchors its secure rows with `SetAllPoints(row)`
  at birth and treats it as working, with its in-game smoke check still owed.
- **The game menu's taint path** (§4, the boot-time secure-surface entry). Two repos explain the taint
  as the menu's button callbacks being built once during boot, inheriting whatever an addon touched
  before (WhatGroup, LibKa0sSkinTester); LootHistory reads Blizzard's source as rebuilding the Log Out and
  Exit callbacks on every show (`docs/farm.md`, at wow-ui-source@ab5cb850), which that explanation does not
  fit. The behavior and its fix stand either way. A probe that touches the surface *after* the menu has
  been shown once, then logs out from it, would settle the mechanism.
- **A truth test on a non-boolean secret** (§2). One repo records `value or 0` raising on a secret number
  (MultiMeters); two branch `if name then` on a possibly secret cast name in shipped combat paths and
  call it safe (PartyFrameEnhanced, KickCD). Probe `if s then`, `not s` and `s or 0` in combat on a secret
  string (a cast name) and a secret number (`UnitHealth`). Until then compare with `nil`, which §2 states
  is safe.
<!-- END VENDORED -->

## AuraMaster-specific quirks

Every behavior of the Retail 12.x client ("Midnight") this addon shapes itself around, and the code
that does it. When something breaks at patch time, look here first. Retail only — these are
cross-patch facts, never game-flavor branches.

## Aura data is secret, and in 12.1 it is secret wholesale

**The restriction.** While an addon restriction is active — the player in combat, an instance
encounter in progress, a Mythic+ keystone running, a PvP match running, or a restricted map — the
client returns aura data to addon code as **secret values**. From 12.1 an aura-data struct is fully
secret while auras are secret, the `UNIT_AURA` payload is secret, and the by-index, by-slot and
by-instance-id aura APIs error when an addon calls them. Tainted code may store a secret, pass it to
a function or hand it to a widget setter; it may not compare it, do arithmetic on it, use it as a
table key, index it or run `#` on it.

**What this addon does.**
- **It reads no aura in combat.** All display goes through Blizzard's aura engine (next section).
- `core/Secrets.lua` is the only file that asks whether a value is secret (`IsSecret`, `CanAccess`,
  `IsReadableNumber`, `IsSafeKey`), and it degrades to "nothing is secret" on a client without
  `issecretvalue` / `canaccessvalue`.
- `Compat.AurasAreSecret()` (`core/Compat.lua:104`) wraps `C_Secrets.ShouldAurasBeSecret()` and gates
  everything that would touch an aura or an aura button.
- The one place that does read auras, `modules/TimedSpells.lua`, runs only when that answers false,
  and checks every field through `core/Secrets.lua` before comparing or keying on it.
- Every chat and debug line goes through `NS.SafeToString` (LibKa0s-Core), so a secret can never
  reach `table.concat` or `string.format`.

**Measured in-game, client 12.1.0 (120100), 2026-09-18** (a throwaway probe for issue #8, run in
open-world combat, on a target dummy, on dungeon trash and during a boss encounter):
- `ShouldAurasBeSecret()` answered true in **every** combat context, the open world included, not
  only in instances.
- In combat, `C_UnitAuras.GetAuraDataByIndex`, `GetUnitAuras` and `GetAuraSlots` **raised on every
  call** (7,500 calls, 0 readable ids) with *"Auras cannot be accessed when secret while tainted by
  '<addon>'"*. Every addon is tainted, so no addon code reads an aura id in combat.
- The `UNIT_AURA` payload table itself arrived plain, but its `addedAuras` was secret in combat, so no
  id reaches addon code through the payload or `GetAuraDataByAuraInstanceID` either.
- Out of combat every route read every id and name, inside a dungeon between pulls too.
- `ADDON_RESTRICTION_STATE_CHANGED` carries `(type, active)`. Type `0` tracked combat and fired with
  `PLAYER_REGEN_DISABLED` / `_ENABLED`. Types `1` and `5` went active together at
  `ENCOUNTER_START` and cleared at `ENCOUNTER_END`. Type `4` went active on entering a dungeon
  and did not clear, yet auras stayed readable there out of combat.

So learning spell ids from auras can only happen out of combat: `modules/TimedSpells.lua`'s gate
is the most any feature can have. A seen-aura cache that had to learn in combat (#8) was dropped
for this reason.

## The display is Blizzard's AuraContainer

**The restriction.** An addon that cannot read auras cannot decide what to draw. 12.1 supplies the
replacement: the `AuraContainer` widget (`CustomAuraContainerTemplate`), which registers `UNIT_AURA`
itself, gathers auras against declared groups, and creates and fills `AuraButton`s in secure code.
`SecureAuraHeaderTemplate` is no longer available on Retail.

**What this addon does.** Every container is one main `AuraContainer` engine (`modules/Container.lua:469`). A Text
container with Glow on adds `C.TEXT_GLOW_TWINS` twin engines with the same groups, which draw only
its glow (*A glyph glow needs twin engines*, below). The addon
declares groups — `AddAuraGroup(key, filterString, { candidateFilters, sortMethod, sortDirection,
maxFrameCount, layout, initializeFrame })` — compiled from the settings by
`modules/FilterCompiler.lua`, and dresses each button in `initializeFrame` (`modules/Style.lua`). The
engine owns everything per aura: gathering, sorting, layout, timers, the tooltip, cancel.

## Aura buttons lock while auras are secret

**The restriction.** An `AuraButton` becomes forbidden to tainted code whenever auras are secret —
after its `initializeFrame` has run. Its child regions cannot be reparented afterwards. The engine
applies these access restrictions from `PLAYER_ENTERING_WORLD`.

**What this addon does.**
- **Builds at `PLAYER_LOGIN`** (`core/AuraMaster.lua:47`), before the restrictions apply, so every
  button's first dressing has an unrestricted window. That build ignores aura secrecy (never combat
  lockdown): a `/reload` or relog mid-key logs in with auras already secret, and holding the build
  there left every container blank until the key ended (`FlushPending("startup")`,
  `modules/ContainerManager.lua:437`).
- **Defers every structural apply and restyle** while `Compat.AurasAreSecret()` or
  `InCombatLockdown()` is true (`ContainerManager.MustDefer`, `modules/ContainerManager.lua:252`),
  prints one notice, and flushes on `PLAYER_REGEN_ENABLED`, `PLAYER_ENTERING_WORLD` and
  **`ADDON_RESTRICTION_STATE_CHANGED`** — secrecy can end without a combat transition (a key or an
  encounter finishing).
- **Creates every region as a descendant of the button**, once, in `initializeFrame`, stored on
  `frame.__am` (`modules/Style_Bars.lua:32`, `modules/Style_Icons.lua:25`).
- **Guards every binding** with `pcall` (`Style.Bind`, `callEngine`), so a refusal costs one binding,
  not the engine's frame batch.

## An engine button's shown state is secret out of combat

**What was seen.** Out of combat, with `Compat.AurasAreSecret()` false, `/am diagnostics` raised
"attempt to compare local 'v' (a secret boolean value)" in the `frameShown` helper of
`modules/Diagnostics.lua` (owner smoke run of batch 8, 2026-09-25, test mode on). The pcall covered
the `IsShown` call, which succeeded; the comparison of its answer ran outside it and raised.

**The restriction.** "Auras are not secret" does not mean "an engine button is readable". The engine
drives each aura button's Shown aspect from aura data, so `IsShown` on a button from
`GetAuraGroupFrame` can answer a SECRET boolean out of combat, like the button's size and frame level
(the two sections below). In combat the same call raises outright (Text chains and animations,
below). Not yet settled in game: whether it is secret on every button, or only on buttons a disabled
engine hid (test mode disables every engine).

**What this addon does.** Nothing compares a value read off an engine button without testing it with
`NS.Secrets.CanAccess` first. The diagnostic report's `frameShown` answers true, false or nil (not
knowable), prints `shown=?` or `shown=<n>+<k>?` for a group, and lists a button it cannot judge as
`shown=?` rather than dropping it (batch 9, DX-1).

## An engine cannot say whether it is empty

**The restriction.** `GetAuraGroupFrameCount` answers the pool of buttons the engine has created,
which never shrinks: a released button is kept, and stays anchored, so which ones are in use is not
revealed. The engine sets its own size through a secret after each layout, and there is no callback
when it fills or empties. Anchors cannot express "the larger of the engine and a placeholder", and
writing a minimum size onto the engine would taint it.

**What this addon does.** It predicts emptiness instead (`modules/EmptyWatch.lua`, batch 9 HG-1): a
readable pool of 0, or a unit that does not exist, is certainly empty; otherwise it asks `C_UnitAuras`
the engine's question per compiled group, and `GetWeaponEnchantInfo` for enchant slots. Anything
secret, raising or outside what it can check answers nil, which counts as not empty. Only a parent
predicted empty hangs its followers from its one-element placeholder while unlocked.

## An empty engine is one unit, not nothing (measured 2026-09-26)

**The restriction.** An engine that holds no aura is not zero-sized. The flow layout sizes it
`math.max(size, 1)` on each axis (`AnchorUtil.ApplyFlowLayout`), so it is a 1x1 rect, and that is
also true of an engine that held auras and then emptied: the owner's second measurement saw it return
to 1 unit, not 0. The engine's height and top are **secret** in client even out of combat
(`issecretvalue` answers true), so neither can be read to place anything. The owner measured a locked,
empty chain: #22 on a named frame at y=2, #21 on #22, #20 on #21 (after-center), #19 on #20
(Automatic, after-start). The container bottoms (`anchor:GetBottom()`, readable because the anchor
itself holds nothing secret) read 281.99996948242 for #22, 283 for #21, 283.99996948242 for #20 and 285
for #19. So each empty link added one unit, and #19 sat 3 units above #10, which is on the same frame
at y=2 (281.99996948242).

**What this addon does.** It pins the engine one unit behind its anchor's start corner and pads the
engine's start sides by that unit, so an empty engine ends exactly at the start and a populated one
still starts its first element there. A follower hung from the engine takes the unit back on its
relative point. Nothing reads the engine's geometry (`docs/data-flow.md`, the engine lead).

## Anchoring an aura container

**The restriction.** Once an engine has an aura group, it forbids untrusted layout scripts, and an
addon can no longer anchor it. Another frame may only anchor **to** an aura container if it inherits
`DisableUntrustedLayoutScriptsTemplate`. Containers with groups no longer receive `OnSizeChanged`, and
their geometry can be secret.

**What this addon does.** The engine is anchored to its container's anchor frame *before* the first
`AddAuraGroup` (`modules/Container.lua:477-480`). Every anchor frame, and the frame picker's outline,
inherits `DisableUntrustedLayoutScriptsTemplate`, so a container can attach to another container's
engine (`modules/Anchors.lua`) and the picker can outline one. Positions are computed from settings,
never read back off an engine frame; the anchor is sized to one element from config.

**The cost of the template: no tooltip can anchor under an anchor.** The restriction carries down the
anchor chain. `GameTooltip` does not inherit the template, so `GameTooltip:SetOwner` on the drag handle
or its help mark, both anchored under the anchor, raises "Anchoring disallowed as dependent object
would inherit forbidden aspects: UntrustedLayoutScriptExecution". The handle's tooltip is owned by
`UIParent` instead, so it depends on nothing under the anchor: since LibKa0s v1.107.0 the library
places it centered above the strip from the strip's rect, by absolute points on `UIParent`
(WidgetsDragHandleTip minor 2, LibKa0s-Tooltip-1.0's `PlaceAttached`), and this addon passes no
placement of its own (AF-STRIP-AM retired the beside hook, `modules/Anchors_Tooltip.lua`). Where that
rect reads secret (a container attached under a parent holding auras), a relative point into the
restricted tree would be refused and leave the shown tooltip with no anchor. Since LibKa0s v1.108.0
(WidgetsDragHandleTip minor 3, LibKa0s#99) the library instead places it above the strip's nearest
ancestor whose rect reads, by the same absolute point on `UIParent`, and hides it when none reads.

## Groups are add-only, and some setters reset a group

**The restriction.** An engine cannot remove a group, and WoW never frees a frame.
`SetAuraGroupCandidateFilters` clears and re-gathers the group's auras.

**What this addon does.** A plan of the same shape (group count, enchant slots and their
hide-permanent flag, style, growth corner —
`FilterCompiler.StructureKey`) is applied in place, calling only the setters whose values changed;
candidate filters are compared with `FilterCompiler.Signature` first (`modules/Container.lua:359-362`). A
new shape disables, hides and retires the old engine and builds a new one (`Container:Retire`).

## Spell-id filters apply only where Blizzard's predicate allows them

**The restriction.** A group's identity candidate filters (`includeSpellIDs`, `excludeSpellIDs`) are
applied only where `AuraContainerUtil.CanApplyIdentityCandidateFilters(unitToken, auraData)` returns
true (Blizzard_AuraContainerUtil.lua, read from the wow-ui-source mirror on 2026-10-02). In order:

1. The aura's spell is `NeverSecret` (`C_Secrets.GetSpellAuraSecrecy(spellId) ==
   Enum.SecrecyLevel.NeverSecret`, for example Sated and Exhaustion): applied, on any unit.
2. A helpful aura on a unit for which `UnitIsPlayerControlledOrGroupMember(unitToken)` is true (the
   player, the pet, a vehicle, `partyN`, `raidN` and their pets; it reads the token, so never `target`
   or `focus`): applied.
3. A harmful aura on a unit for which `UnitCanAssist("player", unitToken, true, true)` is true: not
   applied.
4. A helpful aura on a unit for which that same `UnitCanAssist` call is false: not applied.
5. Otherwise: applied.

So buffs are filtered by id on a unit you can assist and debuffs on a unit you cannot; your own and
your pet's debuffs never are. Where the predicate fails, `DoesAuraPassCandidateFilters` skips BOTH id
filters and still evaluates the rest of the group (dispel types, the aura flags, `maxDuration`) and
its filter string. A group whose only real constraint is its ids then matches every aura of its type,
and several such groups each draw the same aura: the M+ report of one NPC buff drawn 14 times on a
hostile target (seven spell-category groups times two instances).

**What this addon does.** Every compiled group carries three views (`modules/FilterViews.lua`,
stamped as `group.views` by `FV.Views` at `modules/FilterCompiler.lua:582`): the ids view, exactly
as compiled, an every view (filter situations), and a blizzard view (the no-ids view until filter
situations) in which the whitelist, every spell-category and Uncategorized Show group and the
catch-all match nothing (`candidateFilters = { includeDispelTypes = {} }`, which fails every aura
and which `ValidateCandidateFilters` accepts as a table), while a Blizzard Show group keeps its
token, flag or dispel constraint minus the earlier ones. Every group that still draws in the
blizzard view (a Blizzard Show group, and the single group of a container that hides nothing) keeps
the base's own `excludeSpellIDs`, the Overrides blacklist and Timeless's learned ids, and drops the
whitelist's and the earlier spell categories' excludes (SV-05): Blizzard applies excludes to a
`NeverSecret` spell on every unit (step 1), so a blacklisted Sated stays hidden there and a
whitelisted one is not excluded by the group that would otherwise draw it. Every view has the same
group count, so switching never rebuilds the engine. A container with a category Hidden on a unit
whose ids are not always applied also ends in one remainder group, NEVER in the ids and blizzard
views, which is the whole every view: every aura passing the base and in no Hidden Blizzard, Dispel
or Who cast it category, once (`FV.AppendRemainder`;
docs/superpowers/specs/2026-10-02-filter-situations-design.md S1). Where the remainder cannot draw
(both Who cast it rows Hidden, or "Only auras without a duration" on buffs) the other groups keep
their blizzard view, so the every view is the blizzard view (SI-06). `FC.IdsMode` pins buffs on the
player and the pet to the ids view and their debuffs to the view their Players setting picks; for a
target or focus, `Compat.IdsApply` (`core/Compat.lua:388`) asks steps 2 to 4 above and answers false
when a call raises or its answer is secret, and where it is false `Compat.IsPlayerUnit`
(`UnitIsPlayer`, guarded the same way though not documented as secret; nil when not knowable, and
the stricter setting is taken then) picks the NPCs or Players setting (filter situations S2).
Follower-dungeon NPCs and delve companions answer false, so they count as NPCs. It does not model step 1, so a `NeverSecret` aura claimed only by a
spell category is not drawn in the blizzard view. The empty-container prediction
(`modules/EmptyWatch.lua`) does not model it either: where the view is not ids, it ignores spell
ids, so a container whose only aura is a blacklisted `NeverSecret` one (a blacklisted Sated on a
debuff container) is predicted not empty while the engine draws nothing. That costs only a
placeholder hang on an unlocked container, and is accepted.
`ContainerClass:ApplyView` (`modules/Container.lua:400`) sends `SetAuraGroupFilterString` and
`SetAuraGroupCandidateFilters` only where the two views differ. Blizzard's Lua checks neither combat
nor secrecy in either setter and both end in `UpdateAllAuras`, so the switch runs in combat. It runs at
every build and update, on `PLAYER_TARGET_CHANGED` and `PLAYER_FOCUS_CHANGED` before the refresh, and
on `UNIT_FACTION` and `UNIT_FLAGS` for `target`, `focus` and `player` (`CM.ApplyViews`,
`modules/ContainerManager.lua:548`), which catches duels, mind control and an NPC turning hostile.
A Situations write switches the view the same way, at once (the rows' `view` effect). A move logs
`[Filter] <container>: spell lists off, every aura (NPC; unit cannot be assisted)` or `... on ...`,
and `/am diagnostics` prints each container's mode, view and situation. The Filters section says so four times: the
orange warning above every tab (`identityWarning`, `modules/FilterCompiler.lua:418`, printed only when
the container hides a category or has an Overrides list, and naming only the Overrides lists when it
hides nothing), a NOTE under the Spell categories
heading and at the head of Overrides on every container whose mode is not "always", each ending
"(see above)" on Spell categories and "(see Categories)" on Overrides since item 020, and the Where
spell lists don't apply section at the top of the Categories tab (the Situations tab's until then),
which names the same units, holds the setting and says what the every view cannot honor there: spell categories, Uncategorized, the Overrides lists
and "Without a duration", all built from the spell ids Blizzard drops (`settings/Filters.lua`).

## There is no "no duration" filter, and `maxDuration` drops permanent auras

**The restriction.** Candidate filters include `maxDuration`, and setting it excludes permanent
auras. Nothing selects auras *without* a duration.

**What this addon does.** "Only auras with a duration" is `maxDuration = math.huge`. "Only auras
without a duration" excludes every spell id the addon has seen carry a duration, learned out of
combat by `modules/TimedSpells.lua` into `global.timedSpells` — TinyBuffBars' approach (MIT). A max
duration is ignored in that mode, with a warning.

## A permanent aura would draw an empty bar

**The restriction.** The engine drives a `StatusBar` by time (`SetDurationBar`, direction elapsed or
remaining). Driven by remaining time, a permanent aura has none and draws empty.

**What this addon does.** The status bar runs on **elapsed** time with an invisible texture, and the
addon's own `fill` texture stretches from the bar's start to that texture's moving edge
(`modules/Style_Bars.lua:177`). Zero elapsed is a full bar; a timed aura drains. The technique is
TinyBuffBars' (MIT).

## Nothing tells a region whether an aura has a duration

**The restriction.** No binding shows or hides an arbitrary region by whether the aura has a
duration, and the duration itself is secret, so Lua cannot test it. `SetDurationBar` neither hides
nor resets the bar for a permanent aura.

**What this addon does.** With Bar style → Bar → **Show the spark on auras without a duration** off, a
live bar's spark rides a clip frame (`SetClipsChildren`) bounded by the elapsed region, the engine's
status-bar texture, and sits wholly on that side of the moving edge (`modules/Style_Bars.lua:160`).
A timeless aura has zero elapsed, so the clip frame has no width and the spark is clipped away. A
timed bar's spark sits just inside its edge rather than centered on it. This rests on the client
leaving a zero-duration bar's texture at zero width, which is an in-game check (smoke check STYLE-3). The
preview reads its placeholders' durations and hides the spark directly.

## Text chains and animations on engine buttons

**Measured in-game, client 12.1.0 (120100), 2026-09-18** (two throwaway probes, 40 player-buff
buttons each, for issue #2):
- Every binding the Text style uses was accepted: `SetSpellName`; `SetApplicationCount` with a
  `C_StringUtil.CreateNumericRuleFormatter` whose breakpoints `{0: ""}, {2: " x%d"}` hide a single
  stack; `SetDurationText` with `textFormat = { formatString, components }` (several `{}` in one
  string) and a prebuilt `C_DurationUtil.CreateDurationTextBinding()` carrying
  `SetZeroDurationText("")`, `SetExpiredText("")` and `SetUpdateInterval(0.1)`; a stepped
  `C_CurveUtil` color curve on `RemainingDuration`. `RemainingPercent` arrives on a 0–100 scale.
- A timeless aura writes nothing through that binding, so text folded into the duration's format
  disappears with it.
- A stepped curve with alternating alpha blinks the duration text in the last seconds, in and out of
  combat.
- AnimationGroups started at dress time keep playing through combat and after it. In combat every
  call on the button's objects raises "Attempt to access forbidden object from code tainted by an
  AddOn" (`AnimationGroup:IsPlaying/Play/Stop`, `Region:IsShown`, `IsAnchoringSecret`), so an
  animation is set up at dress time only.
- `FontString:IsAnchoringSecret()` answers true even out of combat for an engine-written name: no
  width in a chain can be read, so a multi-piece line cannot be centered as one line (Center stacks
  it in rows instead, feedback #1).
- A **Scale** animation broke a left-justified chain (the glyphs grew about 8 % past their boxes and
  overlapped the next piece); an Alpha animation did not. Round 2, four chains each piece boxed and
  tinted, laid out cleanly in and out of combat: the client sizes an engine-written, single-anchored,
  auto-sized font string to its secret text, and a chain anchored to it lays out right.

So a Text line is a chain of single-anchored, auto-sized font strings (`modules/Style_Text.lua`),
its loops are Alpha and Translation only, built and played at dress time.

**The gap between pieces (smoke batch 2, item 8).** The client pads an auto-sized font string on both
sides, so pieces chained edge to edge showed gaps no template asked for (`Fire Breath - Magic - 6 s`
for `$spellname$-$dispeltype$-...`), while the duration run, one engine string, had none. The padding
belongs to the font, not the text, so it is measured on the addon's own hidden, never-secret string:
`W("a") + W("b") - W("ab")`, never below 0, once per font, size and flags (`Style.PiecePadding`), and
each chained piece is anchored that far back over the one before, every piece justified to the
chain's side. A font it cannot measure chains at 0, as before. An empty field still has a width no
addon code can read, so its separator cannot be dropped by measuring: a separator written inside the
field's brackets (`$spellname$[-$stacks$]`) goes with the field, and the Text section's Rules list says so.

## Additive bindings stack

**The restriction.** `AddDispelTypeTexture` and `AddPandemicRegion` append to the button.

**What this addon does.** Every live restyle empties both lists FIRST, before any other binding,
through `Style.ClearAdditiveBindings` (`modules/Style.lua:441`), and then adds again
(`modules/Style_Bars.lua:366-373`, `modules/Style_Icons.lua:176-178`). The order matters: every `Set*` /
`Add*` binding re-runs the engine's whole apply pass, which re-tints, shows or hides each dispel
texture still listed, while `ClearDispelTypeTextures` itself touches no region. A clear made after
the bindings let a bar switched away from Color by → Dispel type keep the tint (B-4). For the same
reason the dress shows the bar's fill every time: the engine's pass on a button holding no aura
hides it, and clearing does not show it again.

## The engine does not notice a unit token changing

**The restriction.** A container on `target` keeps showing the previous target's auras until told;
`UpdateAllAuras` exists for external refreshes such as target changes.

**What this addon does.** `PLAYER_TARGET_CHANGED`, `PLAYER_FOCUS_CHANGED` and `UNIT_PET` (for the
player) call `UpdateAllAuras` on every container on that unit (`core/AuraMaster.lua:210-229`).

## An addon font loads lazily, and the engine writes a name once (measured 2026-09-27)

**The restriction.** Two client facts meet here. First, WoW loads an addon-supplied font file (one a
media pack registers with LibSharedMedia) lazily: text first drawn in it before the load completes
comes out empty, and stays empty until it is written again. A font built into the client, any path
under `Fonts\`, is always loaded. Drawing text in the font on a **hidden** frame does not load it;
drawing on a **shown** frame does. Second, an engine button writes its spell name from `auraData.name`
only when an aura is assigned to it or updated (`ApplyAuraInstance` calls `ApplySpellName` from
`OnAuraInstanceAssigned` and `OnAuraInstanceUpdated`), and at no other time. Most addons rewrite
their text all the time and heal a blank on the next write; a bar name the engine wrote into a font
that had not loaded yet keeps the blank for the aura's whole life. What does rewrite a name:
`UpdateAllAuras`, which rebuilds every button (on a disabled engine it clears the auras instead), the
engine's `SetEnabled` when its state flips, which runs `UpdateAllAuras`, and any `Set*` binding, which
reruns the button's apply. So a lock toggle, test mode, a visibility change or a restyle all hid the
blank by accident. Blizzard's source, with the line numbers of the copy read:
`docs/superpowers/research/2026-09-27-blank-bar-names-findings.md`.

**Measured in-game, 2026-09-27** (the owner's runs for issue #24):
- With `_retail_\Cache` renamed away, a fresh login drew almost every aura present at login as a
  blank bar, and those bars stayed blank through combat. Auras gained later mostly showed their names.
- A probe addon logged every aura the player and target gained: **the name was in the aura data at
  the moment each aura arrived, every time**, including the auras whose bars were blank. The engine
  was handed the name and drew nothing.
- An A/B in one profile, three containers on the built-in Friz Quadrata TT and the rest on the addon
  font Ka0s Prototype, filmed and timed frame by frame: **only Ka0s Prototype text ever blanked**, and
  a blank row lacked its time text as well as its name. The Friz Quadrata rows drew from their first
  frame.
- The time-width measurement already drew in the font, on a hidden frame, and the blanks still
  came. A probe that drew the alphabet in each addon font on a **shown** frame before AuraMaster built
  its bars removed every blank, on master with no other change.

**What this addon does.** `modules/FontPrimer.lua` draws every font the containers use before any
container text is drawn in it. At `CM.StartListening` (login and every stand-up, before the first
build), in the `CONFIG_CHANGED` handler before the apply is requested, and in `CM.Announce` before a
profile switch or a registry change is built, `FontPrimer.PrimeAll` resolves every (file, size, flags)
triple any container in the active profile uses, enabled or not, through `Style.FontKey`, the same
resolution `Style.ApplyFont` sets. It skips a `Fonts\` path and draws each new triple once per
session: a font string on one 1x1 frame on `UIParent`, placed above the top edge of the screen and
**shown**, written with a sample of letters, digits and punctuation. A triple whose `SetFont` the
client refuses is not counted as primed. Every later priming and the end of every loading screen
retries it on the same font string (FP-07: the owner's run of 6994c46 had every Ka0s Prototype triple
refused at `PLAYER_LOGIN`). The frame is hidden 1 s later.
When a priming drew anything new, text may already have been drawn in that font (a font changed in
settings, or a `/reload` that builds with auras up), so 0.5 s later it runs `ContainerClass:Refresh`
(the engine's `UpdateAllAuras`) once on each live container that has an engine, is neither parked nor
stale, and is shown and not previewing. That is not a protected call and reads no aura, so it may run
in combat.

**Nothing is drawn under the loading screen** (FP-06, the owner's first in-game run). The priming at
`PLAYER_LOGIN` runs under the loading screen, and a 1 s hide and a 0.5 s refresh armed there both
ran before it ended: the auras present at login were then the first text drawn in the font, came
out blank and stayed blank until a `/reload`, while every aura cast later drew. So a priming before
the first loading screen ends shows the frame and arms nothing. `PLAYER_ENTERING_WORLD` is not that
end: the client fires it while the loading screen is still up, and fires `LOADING_SCREEN_DISABLED`
when it ends, seconds later on a slow or cold-cache login. So `FontPrimer.OnLoadingScreenEnd` (from
`addon:OnLoadingScreenEnd`) first runs a priming pass, then keeps the frame shown 2 s more and runs the refresh 1.5 s after the
loading screen ends, when anything was primed since the last loading screen; `PLAYER_ENTERING_WORLD`
only notes the time, unless the client refused `LOADING_SCREEN_DISABLED`. The working assumption is
that the loading screen draws nothing at all; the smoke check STYLE-29 tests it, and the report's
`loading screen:` line shows the gap. Nothing runs while the addon is stood down. The pattern is ChonkyCharacterSheet's
`CCS:PrimeFontsAndTextures`. How to check it: `docs/debug.md` (*Bar names that do not show*).

## Weapon enchants

**The restriction.** Temporary weapon enchants are not auras; the engine shows them per slot through
`AddItemEnchantment(slot, options)`, which returns a frame outside any group. The player's enchants
also live inside Blizzard's `BuffFrame`.

**What this addon does.** Enchant slots (`Compat.EnchantSlot`, main hand / off hand / ranged) are
added after the groups, ordered by duration, with `hidePermanent`, and their frames are kept in
`enchantFrames` so a restyle can reach them. `hidePermanent` is taken only when a slot is added, so
toggling *Hide enchants without a duration* is a change of shape and rebuilds the engine; a change of
sort direction re-sends the enchant sort in place, once. Hiding Blizzard's buff frame takes its
enchants with it, and the setting's description says so.

**How the engine names an enchant.** Enchant data carries no name, so the engine names the frame
after the equipped item: `Item:CreateFromEquipmentSlot(slot):GetItemName()`
(Blizzard_AuraContainerUtil.lua, `SetSpellNameForAura`). That is why the bar reads the weapon's
name, not the oil's. When the item's data is not loaded yet it writes an empty name and waits for
one `ITEM_DATA_LOAD_RESULT`; a failed load drops that wait, and nothing else asks again. The engine
also only updates an unchanged enchant in place: same frame, same string. Unlike a pooled aura
frame, an enchant frame is never cleared and reassigned while the engine is on; only a disabled
engine clears its enchants. So a name drawn empty at login stays empty until a `/reload`, whether the
cause was the item's data (not loaded yet) or the font (not loaded yet, the font primer's case
above). `UpdateAllAuras` and a restyle only write the same string again. The owner's check while a
bar is blank: `/dump C_Item.GetItemName(ItemLocation:CreateFromEquipmentSlot(16))`. A name there
points at the font, nil at the data.

**What this addon does about the name (SP-AMX-01).** `ContainerClass:ResetEnchants` turns a live
engine off and on again (`SetEnabled(false)`, then `SetEnabled(true)`): the disable clears its
enchant frames and the enable draws them afresh, with a fresh name lookup. It flips only an engine
that has enchant frames and should be on: not parked, not `staleData`, shown (`ShouldShow`) and not
previewing. `SetEnabled` is the call the visibility pass makes in combat, and enchant data is not a
secret aura, so the reset runs in combat and while auras are secret. Two triggers arm it through one
debounced `C_Timer` in `modules/ContainerManager.lua`: every loading screen's end
(`LOADING_SCREEN_DISABLED`, 1.75 s later: after the font primer's 1.5 s world refresh and before its
2 s hide, and whether or not the primer drew anything), and an equipped weapon's item data arriving
(`ITEM_DATA_LOAD_RESULT` or `GET_ITEM_INFO_RECEIVED` for the item in slot 16 or 17, a successful
load only, 0.5 s later, after the engine's own retry). A trigger that comes while one is armed keeps
the later deadline, so a burst of item events flips once. Both item events are lifecycle events, so a
stand-down removes them, and it cancels an armed reset. Each reset writes one line,
`[Apply] enchants reset on N container(s) after the loading screen` (or `after item data`).

**By hand: `/am redraw` (SP-AMX-02).** `light` is the same flip on every live container, enchant
slots or not (`ContainerClass:Flip`, which `ResetEnchants` calls), so it repaints aura bars as well
as enchant names, and runs in combat and while auras are secret. `full` primes the fonts first and
then asks for one system apply of every container, which re-dresses every button in place; that part
is held like any apply while combat or aura secrecy lasts. Neither form retires or builds an engine:
frames are never freed, so a rebuild per run would leak one engine frame per container, or five for a glowing Text container.

## Combat state: which question to ask

- **`UnitAffectingCombat("player")`** answers General visibility (`Container:ShouldShow`) — the
  player's combat state, available at the `PLAYER_REGEN_DISABLED` edge.
- **`InCombatLockdown()`** gates secure-adjacent writes: building or rebuilding an engine,
  reparenting Blizzard's frames, starting a drag, the frame picker, opening a settings category,
  creating a container, and tearing one down. A container that leaves the registry in combat is
  parked (engine disabled, anchor untouched) and destroyed once combat ends.
- **Visibility in combat is the engine's `SetEnabled`**, not `Show`/`Hide` on an ancestry holding
  aura buttons (`modules/Container.lua:803`).

## An unknown event name raises

**The restriction.** Registering a name the client does not know raises `Attempt to register unknown
event "<NAME>"` instead of being ignored. In a block of plain `RegisterEvent` calls, every event after
the failing one is skipped and nothing is reported. Every name this addon registers is valid on 12.1,
so the failure is latent: it would only show up once a patch retires one of them.

**What this addon does.** Every registration goes through `NS.SafeRegisterEvent`, which is
`LibKa0s-Core-1.0`'s `SafeRegisterEvent` (`core/CoreSetup.lua`), or its unit-event twin
`NS.SafeRegisterUnitEvent`. That covers the twelve lifecycle events (`LIFECYCLE_EVENTS` in
`core/AuraMaster.lua`), the timed-spell gate and its unit frame's `UNIT_AURA`
(`modules/TimedSpells.lua`), the empty-container prediction's two unit frames and their swap events
(`modules/EmptyWatch.lua`), the container manager's view frame's `UNIT_FACTION` and `UNIT_FLAGS` for
`target` and `focus` (`modules/ContainerManager.lua`), and the stand-down's pending `PLAYER_REGEN_ENABLED`
(`core/LifecycleSetup.lua`). A refused name is recorded once in `NS.RejectedEvents`. The `[Init]`
line adds `rejected events: …` when that list is not empty, and a name refused while logging is on
is traced right away, as `[Init] event <NAME> rejected by this client`.

**The trade, taken on purpose (events-frames-taint-§1).** The library asks the client first:
`C_EventUtils.IsEventValid` when it is there, and a private probe frame when it is not. A refused name
never reaches AceEvent, so on a client that does not know an event, the addon loses what that event
would have told it and keeps everything else:

- a refused lifecycle event loses its own handler's trigger;
- a refused `UNIT_AURA` leaves the timed-spell scan not listening (the "without a duration" filter
  stops learning new spells);
- a refused `UNIT_AURA` on the empty-container prediction's frames leaves it deaf to aura changes on
  those units, and their swap events are then not registered either;
- a refused `PLAYER_REGEN_ENABLED` leaves the stand-down's secure half unheld, so it is retried on the
  next stand-down or stand-up rather than when combat ends.

Losing one of those is survivable. Losing the whole block is not. Without LibKa0s, the `Core` stub has
only the `pcall` step and no front gate, as the library's degradation note prescribes.

## Smaller API moves this addon absorbs

- **Filter tokens.** 12.1 re-added `IMPORTANT`, added `DISPELLABLE` and `!` negation, and removed
  `NOT_CANCELABLE` (use `!CANCELABLE`). The categories use `BIG_DEFENSIVE`, `EXTERNAL_DEFENSIVE`,
  `IMPORTANT`, `RAID`, `CANCELABLE`, `CROWD_CONTROL`, `RAID_IN_COMBAT`, `RAID_PLAYER_DISPELLABLE` and
  `DISPELLABLE`, and hide with `!TOKEN`.
- **Engine enums** (`AuraContainerSortMethod`, `AuraContainerSortDirection`,
  `AuraContainerItemEnchantmentSlot`, `AnchorUtil.FlowLayoutAxis`/`FlowDirection`,
  `Enum.StatusBarTimerDirection`, `Enum.StatusBarInterpolation`,
  `Enum.CustomAuraButtonDispelTypeTextureStyle`) are read through `core/Compat.lua`, each with a
  plain fallback.
- **Duration text** is formatted by the engine from a `C_StringUtil.CreateSecondsFormatter` the addon
  builds, and recolored in the last seconds by a `C_CurveUtil` step color curve over remaining time —
  neither needs the addon to see the duration (`Compat.CreateSecondsFormatter`,
  `Compat.ExpiringTextColor`). Both are built once per look and the same object is handed to every
  button that shares it (`modules/Style.lua`). That the engine accepts one formatter or curve shared
  across buttons is not yet verified in the client; if it does not, the memo moves to one per
  container.
- **The engine's default duration text truncates** (`DefaultAuraDurationFormatter` in
  `Blizzard_AuraContainerShared.lua` sets `SecondsFormatterRounding.Truncate`), so 12.7 s reads "12"
  beside a cooldown countdown that reads 13. Every format the addon builds sets `RoundUp` instead, and
  the Blizzard format is a copy of that default (one letter, one unit, the same step curve for the
  largest unit) that rounds up. The countdown's own rounding is in C++ and undocumented, so the match
  is an in-game check.
- **`UnitReaction(unit, "player")`** answers how `unit` stands toward the player, 1 (hated) to 8
  (exalted), and nil when there is no such unit. Blizzard's API documentation flags neither it nor
  `UnitIsPlayer` as secret. The Situations -> Unit type gate (filter situations S6) reads it through
  `Compat.UnitReactionKind` in three bands, 5 and above friendly, 4 neutral, 3 and below hostile
  (a player's reaction to another player uses the same bands, so a duel opponent reads hostile), pcall-guarded
  and `CanAccess`-checked anyway; an answer it cannot read, or no unit, lets the container show.
  No reaction event fires on a swap, so the gate is re-read on `PLAYER_TARGET_CHANGED` /
  `PLAYER_FOCUS_CHANGED` and on `UNIT_FACTION` / `UNIT_FLAGS` for target, focus and the player, the
  events the view switch already hears (`CM.ApplyUnitGate`).
- **`GetMouseFocus` was removed in 11.0** in favor of `GetMouseFoci`; the frame picker uses the first
  frame it returns (LibKa0s-Widgets' `W.MouseFocus`, since the library took the picker at v1.132.0).
- **Right-click cancel** is `SetCancelAuraButtons("RightButtonUp")` — one phase, so a button
  reassigned between press and release cannot cancel the wrong aura.
- **Blizzard's buff display is an Edit Mode system**, so `Hide()` does not stick and spreads taint;
  it is reparented to a hidden frame instead, out of combat (`modules/BlizzardFrames.lua`).

## Creating a container

Four client facts decide how `modules/Container.lua` builds an engine, each read from Blizzard's own
`Blizzard_AuraContainer` source (and matching what EllesmereUI's aura kit does):

- **The engine is a load-on-demand add-on.** `CustomAuraContainerTemplate` and every enum
  `core/Compat.lua` reads live in `Blizzard_AuraContainer`, which is not loaded until something asks.
  `Compat.EnsureAuraContainer()` calls `C_AddOns.LoadAddOn("Blizzard_AuraContainer")` before the first
  container is built; without it `Compat.HasAuraContainer()` would answer false on a healthy client.
- **It needs a size from the start.** The engine drains its parse and layout work from an `OnUpdate`
  that runs only while visible, so a new engine gets a provisional `SetSize(1, 1)` right after it is
  anchored; every layout pass replaces it with the real size.
- **Anchor first, groups second, unit last.** `AddAuraGroup` forbids untrusted layout work on the
  container, after which it can no longer be anchored — so the engine is anchored before its first
  group, and never re-anchored or cleared afterwards (a retired engine is disabled and hidden where it
  stands). So the growth corner it is pinned at is part of its shape: a Grow vertically or Grow
  horizontally change that moves the corner rebuilds the engine rather than sending the new flow
  anchor point to one still pinned at the old corner. `SetUnit` comes last, once every group exists, so `UNIT_AURA` is registered for a container
  that already knows what it is looking for.
- **A disabled engine draws nothing.** `SetEnabled(false)` unregisters its events and its next rebuild
  clears every button (`ManagedAuraContainerPrivateMixin:ParseAllAuras`), which is why preview and the
  General visibility gate disable the engine instead of hiding frames an aura button descends from.

The frame picker cancels itself if combat starts mid-pick: its overlay toggles keyboard propagation,
which is protected under combat lockdown (LibKa0s-Widgets' `FramePick`, which `modules/FramePicker.lua`
starts).

## An attached anchor's geometry is secret

**The restriction.** A frame anchored to an aura engine container — or to any frame anchored to one —
inherits its secret geometry, and so does everything anchored under it. Its width, its points and its
frame level (`FrameLevel` is a `SecretAspect`) can read back as secret numbers even out of combat, and
arithmetic on a secret raises "attempt to perform arithmetic on a secret number value" (feedback E,
2026-09-19: the drag handle's label, on a container attached to another).

**What this addon does.** Nothing reads a measurement off a region that can be **attached**. The
handle's label is measured on a detached font string the strip's own widget keeps
(`lib.__DragHandleMeasurer`, which this addon hands `NS.Secrets.NumberOr` as its `number` guard), and every
frame level or offset read on an attachable frame (the anchor, an attach target's anchor, an engine)
goes through `NS.Secrets.NumberOr`, falling back to the stored level or 0, or through
`NS.Secrets.CanAccess` (`Anchors.SavePosition`, which only stores a drag when every field it read is
readable, never a fallback number). The two exceptions D-E leaves alone are the element builds in
`modules/Style_Bars.lua` and `modules/Style_Icons.lua`, which call `GetFrameLevel` on a frame
`initializeFrame` itself just created (the bar, the cooldown), not one anchored to anything, and take
the button's level as that minus one rather than reading the engine-anchored button; they have run
unguarded in combat builds since batch 1.

## A backdrop on an engine button reads a secret size (B2-3)

**What was seen.** With an Icons container's border on, a change to its pandemic-window settings
raised "attempt to perform arithmetic on local 'width' (a secret number value, while execution
tainted by 'AuraMaster')" at line 226 of Blizzard's `Blizzard_SharedXML/Backdrop.lua`, from
`SetBackdrop` in `Style.ApplyBorder`, and the icons stopped highlighting while bars kept theirs. A Text
line with its icon border on drew empty rows after a Width change (smoke batch 2, item 7), most likely
for the same reason.

**The restriction.** Once the engine has laid a button out, the button's size reads secret, and so
does the size of every frame anchored to it: the border frame covering the button, a bar's icon box, a
Text line's icon border. Blizzard's Backdrop does arithmetic on the frame's size
(`SetupTextureCoordinates`, width divided by the edge size) on every `SetBackdrop`, and again from
`BackdropTemplate`'s own `OnSizeChanged` script whenever the frame is resized. A button's first dress
runs before the layout, which is why a border first drawn looked right and only a restyle raised.
The restyle stopped at the border, after `Style.ClearAdditiveBindings` had emptied the pandemic list
and before `Icons.Bind` could add it back: that is the lost highlight.

**What this addon does.** No aura-button border reads a size (`Style.ApplyBorder`,
`modules/Style_Border.lua:174`):
- **Solid**, the default, is four strip textures of our own on the border frame, each anchored between
  two corners, its thickness a plain setting (the pattern of a Text line's dispel edge). Nothing is
  read, so a Solid border redraws on every restyle.
- **Any other style** keeps a backdrop, on a frame of its own: a plain frame with
  `BackdropTemplateMixin` mixed in, never a `BackdropTemplate`, so no `OnSizeChanged` script exists to
  run the arithmetic on a resize. `SetBackdrop` runs only when the edge or thickness changed and the
  frame's width and height both read as plain numbers (`pcall` plus `NS.Secrets.IsReadableNumber`);
  otherwise the backdrop last applied stays and is only recolored (`SetBackdropBorderColor` does no
  arithmetic). A new texture or thickness therefore reaches a live button when it is next built: a new
  button, a rebuild (a style change) or a `/reload`. The Border style tooltip says so.
- Every border frame is a plain frame (`Style.NewBorder`). Switching between Solid and another style
  hides the other drawing.
- **Defense in depth.** The border steps of `Icons.Apply` and `Bars.Apply` (the bar border and the icon
  border) run through `Style.GuardedBorder`: a border the client still refuses costs the border
  (hidden, and reported through `Style.ReportError`), never the engine bindings after it. A Text line's
  icon border stays inside its icon block's guard.

**The frames of ours under a container's anchor, and the picker's outline** (follow-up, 2026-09-20).
The same arithmetic threatened three more frames, each a `BackdropTemplate` before: the unlocked
outline (`ContainerClass:ApplyOutline`) and the drag handle (`Anchors.BuildHandle`, a
LibKa0s-Widgets-1.0 strip since v1.48.0, handed our painter and our numeric guard) are built under
the container's anchor, whose geometry reads secret once the container is attached to another frame
or container that is itself secret (an engine container, or a frame anchored to one); and the frame
picker's outline (LibKa0s-Widgets' `FramePick` since v1.132.0; `modules/FramePicker.lua` before) covers whatever frame the cursor is on, another addon's
aura container or a laid-out button included, and takes that frame's size. Their `SetBackdrop` ran
the arithmetic when built, and the template's `OnSizeChanged` ran it again on every resize (a width
change, a growth change re-placing the handle, the cursor moving to another frame). All three are
now plain frames (the picker's keeps `DisableUntrustedLayoutScriptsTemplate`), their edges drawn once
when built with the border's own four strips (`Style.DrawEdge`, the Solid path of
`Style.ApplyBorder`), which hang from the frame's corners and follow every resize without reading a
size. The handle's dark fill is one texture of its own (`SetColorTexture`, black at 0.75) instead of a
backdrop `bgFile`. The look is unchanged: the outline a 1px white edge at 0.35, the handle a 1px gold
edge at 0.6 over its fill, the picker a 2px blue edge. No `BackdropTemplate` or `SetBackdrop` is left
in `modules/` or `settings/` outside `Style.ApplyBorder`'s guarded non-Solid path.

## An empty duration run still takes a space (open, feedback #5)

**What was seen.** The owner's template `($remainingpercent$)` drew `( )`: the literal `(`, then the
duration run, then the literal `)`, with a space where the number should be. The run is one
single-anchored, auto-sized font string the engine writes into, so whatever it wrote was EMPTY, and
the gap is that empty string's own width.

**What could empty it**, and what this addon changed:
- **H1: the rule formatter.** The percent rule was `"%d%%"`, and `RemainingPercent` arrives as a
  fractional 0–100 value. If the client's `%d` writes nothing for a non-integer, the run is empty. Fixed
  here either way: the rule is now `"%d"` with `step = 1` (`modules/Style.lua`'s `PERCENT_BREAKPOINTS`),
  so `%d` only ever sees a whole number, and the player types the `%`.
- **H2: a timeless aura.** The engine disables the duration binding for a zero duration
  (`ApplyDurationText`: `binding:SetEnabled(not auraDuration:IsZero())`), and the binding's zero text is
  `""` (`Compat.CreateDurationBinding`). Nothing to fix: this is text outside `[ ]` showing on a
  timeless aura, by design. The Text section's cheat sheet now says to write `[ ($remainingpercent$%)]`.
- **The gap itself** would then be the client laying an empty, single-anchored font string out with a
  non-zero width, which no addon code can read (the string is engine-written and secret) or trim.

**The in-game check** (docs/smoke-tests.md, STYLE-8) runs three `/run` probes that tell these apart:
the rule formatter on `45.5` and `45`, the binding's zero-duration text, and an empty font string's
width.

## Many debuffs carry no dispel type (smoke batch 2, item 2)

**What was seen.** A bar container on the target's debuffs, colored by dispel type, drew a Paladin's
Consecration, Judgment, Empyrean Hammer, Seal of Reprisal and Blessed Hammer in blue, and a Text line's
`$dispeltype$` showed nothing for them. Text and bars read the same engine key, the aura's `dispelName`
or `"None"`, so they cannot disagree about one aura: those debuffs almost certainly carry no dispel
type (a Magic, Curse, Disease or Poison type is what a player can dispel, and a class's own damage
debuffs usually have none; bleeds carry `Bleed`). The blue is most likely the bar's default fill,
close to the Magic swatch, which a typeless aura keeps.

**What this addon does.** Nothing changes in code: a typeless aura keeps the surface's own color and
draws no type word, backdrop or edge. The Bars section's Color by tooltips and the General page > Dispel colors
say that buffs and many debuffs have no type, rather than citing one rare debuff.

**The probe.** Out of combat, with a target carrying the debuffs, paste the three lines one at a time.
They print, per harmful aura: its index, name, `auraInstanceID`, `isFromPlayerOrPlayerPet`,
`dispelName`, and the red channel of the color a curve returns for its dispel type (the curve maps the
type's enum `x` to red `x/15`, so the enum is `red * 15`). Every value goes through an `issecretvalue`
guard and every call through `pcall`.

```
/run S=function(v)return issecretvalue and issecretvalue(v)and"SECRET"or tostring(v)end K=C_CurveUtil.CreateColorCurve()K:SetType(1)for x=0,15 do K:AddPoint(x,CreateColor(x/15,0,0,1))end
/run R=function(i,a)local k,c=pcall(C_UnitAuras.GetAuraDispelTypeColor,"target",a.auraInstanceID,K)print(i,S(a.name),S(a.auraInstanceID),S(a.isFromPlayerOrPlayerPet),S(a.dispelName),k and c and S(c.r)or S(c))end
/run for i=1,40 do local o,a=pcall(C_UnitAuras.GetAuraDataByIndex,"target",i,"HARMFUL")if not(o and a)then print("end",i,S(a))break end R(i,a)end
```

**Result (2026-09-19, out of combat, the owner's own debuffs on a target):**

```
1 Blood Plague    69 true Disease 0.20000001788139
2 Insidious Chill 73 true nil     0
3 Wave of Souls   77 true Magic   0.066666670143604
4 Brittle         83 true nil     0
5 Ratfang Toxin   13 true Poison  0.26666668057442
end 6 nil
```

Every aura was applied by the player (`true`), and three of five carry a type: Disease (enum 3),
Magic (1), Poison (4). Being cast by the player does not strip the type. The other two print
`dispelName` `nil` and enum 0 ("None"). The engine itself reports those debuffs as typeless, so
showing no `$dispeltype$` word and keeping the surface's color is correct. Out of combat none of the
values was secret.

## A glyph glow needs twin engines

**The restriction.** The engine writes a button's name, stacks, dispel word and time from the secure
side, through forbidden handles, each binding (`SetSpellName`, `SetApplicationCount`,
`SetDispelTypeText`, the duration text binding) to exactly one font string. No hook sees the write,
and in combat the button's strings refuse every addon call, so no addon code can copy the live,
secret text into a second string. A frame of textures behind the line drew a solid box instead (owner
smoke, 2026-10-15).

**Measured in-game, client 12.1, 2026-10-16** (the owner's throwaway probe, `AMGlowProbe`):
- **The Slug outline is always black.** `OUTLINE,SLUG`, `OUTLINE|SLUG`, `THICKOUTLINE,SLUG` and `SLUG`
  all draw a black rim, and a colored shadow at offset 0 does not tint it.
- **A ring of glow-colored copies reads as a glow.** The owner picked a radius of 2 px, eight copies
  at alpha about 0.55, with the main text drawn on top.
- **`CreateFontString` takes no sublevel argument.** The order within a layer needs
  `SetDrawLayer(layer, sublevel)`; without it the last-created string draws on top.
- **Twin engines work.** Nine `CustomAuraContainerTemplate` engines side by side, one main and eight
  twins, each with the same unit, filter, sort and layout and each offset by a ring direction × 2 px:
  every twin built the same buttons, the gold copies stayed under the right aura's name and timer as
  auras came and went, the tooltip and right-click cancel on the main still worked, in and out of
  combat, and the framerate did not drop.
- **A button with no size is never placed.** A button `initializeFrame` leaves unsized is never laid
  out, so it is sized there (`frame:SetSize`), as `Text.Apply` does for every Text button.
- **An engine's size and points read secret.** `GetSize` on an engine returns secret values, and the
  probe printed its points and a button's shown and visible state as `secret`, so none of them is
  ever logged or compared as a number.
- **Shadow pairing halves the twins** (`/amgp twin4s`). Four twins, each drawing at +d with its font
  string's shadow in the glow color at −2d, look the same as eight.

**What this addon does.** A Text container with Glow on builds `C.TEXT_GLOW_TWINS` twin engines
(`core/Constants.lua:362`: 4 under shadow pairing, `C.TEXT_GLOW_PAIRED`, else 8) beside its main
(`modules/Container_Twins.lua`). Each takes the main's unit, groups, view, enchant slots and flow
through the same calls in the same order, hangs from a holder of ours at Thickness × its ring
direction plus Offset X and Y, and sits three frame levels below the main, written before its first
group. Its buttons are dressed by the same `Text.Apply` as the main's with a twin index: each piece in
the glow color, the outline dropped, the shadow in the glow color at the ring's opposite point, the
icon laid out but hidden, no dispel tints and no time color, and no mouse
(`modules/Style_TextGlow.lua`). A placeholder writes its own text, so its ring is copy strings of
ours, put under the icon with `SetDrawLayer("BACKGROUND", 0)`. The `[Cont]` line's `twins=` counts a
container's twins (`docs/debug.md`).

**Probed in-game, 2026-10-16** (smoke TEXT-35, owner pass): `SetFrameLevel` on an engine before its
first group holds, and a Frame level change with the glow on (1, 5, then 20 and 1 with no `/reload`)
keeps the glow under the text and the icon, so `Twins.Place` re-leveling the holders from the main's
level on every apply is enough and nothing is rebuilt. `SetSize` and `SetPoint` in that window were
already proven. The same held with `SetFixedFrameLevel(true)` on the holders: the design's fallback
(`docs/superpowers/research/2026-10-16-text-glow-twins-design.md`, R2) is not needed, and the addon
does not set the flag.

## Taint notes

- **No secure template of our own.** The only protected machinery is Blizzard's aura engine. Each
  container's anchor (`AuraMasterAnchor<id>`) inherits `DisableUntrustedLayoutScriptsTemplate`,
  Blizzard's opt-in for a frame anchored to an aura container (`modules/Container.lua:49-50`).
- **Nothing under an anchor may own a tooltip.** The template's restriction reaches every frame
  anchored under the anchor, the drag handle and its help mark included, and the client refuses
  `GameTooltip:SetOwner` on any of them ("Anchoring disallowed as dependent object would inherit
  forbidden aspects: UntrustedLayoutScriptExecution"). The handle's tooltip is therefore owned by
  `UIParent` and pinned to `UIParent` centered above the strip by the library (LibKa0s v1.107.0,
  AF-STRIP-AM), never the cursor; where the strip's rect reads secret it opens above the nearest
  readable ancestor instead (LibKa0s v1.108.0, LibKa0s#99), and is hidden only when none reads.
- **Anchors stay out of the client's layout cache.** An anchor is movable (a handle drag moves it
  with `StartMoving`), and the client saves a movable frame's position and restores it at login.
  `Container.New` calls `SetDontSavePosition(true)`, so the stored `container.position` is the only
  position an anchor ever has.
- **The drag handle sits outside the anchor and re-anchors nothing while it shows.** It is our own strip,
  placed against the anchor on the side the auras do not grow into; the anchor, the engine and the
  preview stay where they are. While it shows, the anchor's clamp rect is widened over it
  (`SetClampRectInsets`). Placing the strip and widening the clamp both happen only out of combat,
  because the anchor parents an aura engine: under lockdown the handle keeps its last placement and
  only shows or hides, except that a handle never placed (first shown in combat) is placed once so
  it draws. The next visibility pass after combat catches both up. A drag of a container attached to
  another is the one time its anchor is re-hung: `Snap.BeginDrag` (`modules/Anchors_Snap.lua`, issue
  #22) hangs it from `UIParent` before it moves, out of combat only, so the move never starts from
  the parent's geometry, which may read secret.
- **The engine is anchored before its first `AddAuraGroup`**; after that an addon can no longer
  anchor it (`modules/Container.lua:477-480`).
- **A twin engine is moved only through its holder, and only out of combat.** A glow twin hangs from
  a plain frame of ours pinned to the anchor (`modules/Container_Twins.lua`); a thickness or offset
  change re-points the holder in `Apply`, which never runs under `MustDefer`, so an engine's
  ancestry is never moved in combat. A twin button takes no mouse and binds no cancel or tooltip, so
  the main's button keeps the only tooltip and right-click cancel.
- **No structural work while auras are secret or under combat lockdown.** `ContainerManager.MustDefer`
  (`modules/ContainerManager.lua:252`) holds every build, update and restyle; aura buttons refuse addon
  access while auras are secret.
- **Visibility in combat goes through the engine's `SetEnabled`**, never `Show`/`Hide` on an aura
  button's ancestry (`modules/Container.lua:803`).
- **The font primer's frame hangs from `UIParent`, not from any anchor**, so nothing it does reaches
  an aura engine's ancestry. Its one engine call, the follow-up `UpdateAllAuras`, is not protected,
  reads no aura, and skips a disabled engine, which it would clear (`modules/FontPrimer.lua`).
- **The weapon-enchant reset is two `SetEnabled` calls** (`ContainerClass:ResetEnchants`), the same
  combat-legal call the visibility pass makes, so it runs in combat and while auras are secret. It
  rebuilds nothing, touches no button, and skips every engine that should be off (parked, stale, not
  shown or previewing), because it ends with the engine on (*Weapon enchants*, above).
- **Blizzard's `BuffFrame` and `DebuffFrame` are reparented, never hidden**, and only out of combat
  (`modules/BlizzardFrames.lua`, events-frames-taint-§3).
- **Protected opens are refused, not deferred.** The options panel (the library, options-ui-§2),
  `NS.OpenOptionsPage` (`settings/OptionsSetup.lua:452`), the frame picker and a handle drag all
  refuse under `InCombatLockdown()`.
- **A settings page shown in combat is locked, never closed** (LibKa0s v1.46.1, options-ui-§2). A
  page reached in combat (the AddOns sidebar), or open when combat starts, is covered whole — header
  band, the container band and the tab strip included — by the library's gray "Settings are locked
  during combat." cover; nothing renders, and every write through the options surface (a control,
  Defaults, a library-drawn button, a tab click) is refused with one gray notice per combat, until
  `PLAYER_REGEN_ENABLED` lifts the cover and draws the page from current state. Nothing of ours
  touches Blizzard's settings window in combat (closing it from addon code ran its commit path
  tainted). This addon keeps no page-level lock of its own; its act-level gates stay, since each also
  serves a slash verb: `CM.Create` (New, Duplicate, `/am new`), the Delete popup (`/am delete`) and
  the frame picker (`/am pick`), which closes the settings window only out of combat.
- **Teardown under lockdown is parked, never hidden.** A container that leaves the registry while
  `MustDefer` is true is parked (`Container:Park`): its engine is disabled through `SetEnabled`, its
  preview and handle (our own frames) are hidden, and the anchor and engine ancestry are left alone.
  The next `FlushPending` that may touch frames destroys it; if its id comes back first, the same
  instance is revived and no second `AuraMasterAnchor<id>` is created.
- **A destroyed instance is kept dormant under its id.** Frames are never freed, so `CM.Sync` (and
  the parked teardown after combat) keeps every destroyed instance in a dormant table instead of
  dropping it. An id that comes back out of combat (a profile switch between profiles with different
  container counts, a copy, or a reset that rewinds the id counter) revives that instance marked
  `staleData`, and the apply `CM.Announce` queues rebuilds it for the data now stored there, re-places
  and re-shows its anchor, and unparks it. `CreateFrame("Frame", "AuraMasterAnchor"..id)` runs once
  per id per session.
- **A profile change in combat parks every reused id.** Ids are reused across profiles (a reset
  reseeds the starters from id 1), so an instance kept or revived under its id by a switch, copy or
  reset may be built for another container. Under `MustDefer`, `CM.Sync(true)` parks each one
  (engine disabled, nothing hidden); `Container:ShouldShow` keeps a parked instance off through every
  visibility pass, and the deferred apply rebuilds it for the new data and unparks it. An instance a
  profile change parks because the new profile lacks its id is marked `staleData`, so a later Create
  or Duplicate that reuses the id (a reset rewinds the counter) revives it still parked too.
- **Registry verbs that create or destroy frames are refused in combat** with a gray line
  (options-ui-§2): `/am new`, `/am delete`, and Containers' New container, Duplicate and
  Delete popup. `ContainerManager.Create` refuses itself, so every creating caller is covered.
- **Reset all is Profiles → Reset Profile, in combat as well (options-ui-§12).** `/am resetall` and
  the General page's Reset-all popup both run `db:ResetProfile()`, the same call AceDBOptions' button
  makes, and neither is refused. In combat all three take the parked teardown above: a container the
  reset drops draws nothing until combat ends and is torn down then. Ours also restore the session
  rows, so the debug console closes and test mode ends; AceDBOptions' button leaves them alone. The
  reset profile is locked, so the handles and outlines go through `ApplyVisibility` (combat-safe).
- **Test mode ends when combat starts.** `PLAYER_REGEN_DISABLED` switches it off before the
  visibility pass (`addon:OnCombatChanged`), so no placeholder covers real auras in a fight, and
  `Preview.SetTestMode` refuses a start under `InCombatLockdown()` with one gray line. Unlocking
  keeps the live engine drawing under the drag handle and a faint outline, a frame of ours under the
  anchor that takes no mouse.
- **A profile switch, copy or reset in combat may create anchor frames.** Those are plain frames,
  which is combat-legal; their engines are built by the deferred apply once combat ends.
- **Every engine and button binding is `pcall`-guarded** (`callEngine`, `Style.Bind`), so a binding
  the client rejects costs that binding, never the engine's frame batch. A live re-dress is guarded
  per button (`Container:Restyle`), and a Text line's icon block per dress, so a refusal there costs
  the button, or only the icon; neither is silent: `Style.ReportError` writes a `[Style]` debug line
  once per distinct error while logging is on (`NS.DebugOnce`) and hands the error to the client's
  error handler once per session per message.
- **No aura-button border reads its size** (B2-3). A laid-out engine button's size reads secret, and
  so does every frame anchored to it, while Blizzard's Backdrop does arithmetic on the frame's size on
  every `SetBackdrop` and from `BackdropTemplate`'s `OnSizeChanged` (line 226 of Blizzard's
  `Backdrop.lua`). Every border frame is a plain frame (`Style.NewBorder`); Solid, the default, is
  drawn with four strip textures, and any other style with a backdrop on a plain frame that mixes in
  `BackdropTemplateMixin` without the template's size script, applied only while its size reads plain
  and recolored otherwise (`Style.ApplyBorder`). The Icons and Bars border steps run through
  `Style.GuardedBorder`, so a refused border never costs the engine bindings after it
  (*A backdrop on an engine button reads a secret size*, above). The unlocked outline, the drag handle (both under the anchor, whose
  geometry reads secret when the container is attached to a secret frame) and the frame picker's
  outline are plain frames too, their edges the same strips (`Style.DrawEdge`) and the handle's fill a
  texture of its own, so none of them runs Backdrop arithmetic when built or resized.
- **Secret values never reach a string operation.** Only `modules/TimedSpells.lua` reads aura data,
  only while `Compat.AurasAreSecret()` is false, and through the `core/Secrets.lua` gates; chat and
  debug lines go through `NS.SafeToString`.
- **Right-click cancel uses one click phase** (`RightButtonUp`) so a button reassigned between press
  and release cannot cancel the wrong aura (`modules/Style.lua:792`).
- **Animations on engine buttons are set up at dress time only.** `modules/Style_Text.lua` builds its
  three AnimationGroups with the regions and calls `Stop`/`Play` only in a dress (initializeFrame or a
  restyle while auras are readable), each through `Style.Bind`, so a refusal costs one call and is
  logged. There is no Scale loop: glyphs scaled past their anchored boxes overlap the next piece.
