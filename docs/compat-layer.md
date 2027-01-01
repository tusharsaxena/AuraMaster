# Compat layer

`core/Compat.lua` publishes **29** shims on `NS.Compat`, counted with the command documentation-§3
fixes:

```sh
grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.' core/Compat.lua    # 29
```

A shim is the one entry point a feature module calls in place of a new-in-12.x, version-variant or
enum-valued client API, so a renamed enum or a moved function is a one-file fix, and a headless run
(where none of these globals exist) degrades to a plain answer (compat). Every shim covers a
cross-**patch** difference or detects one API, never a game flavor, except shims 27–30: the client
seam (clients-§3), which only routes `LibKa0s-Compat-1.0`'s answer to "which client is this", so no
other file reads a `WOW_PROJECT_*` global or an interface number. What LibKa0s already supplies — the TOC
metadata ladder (`LibKa0s-Env-1.0`, `core/EnvSetup.lua`), the secret-safe stringifier
(`LibKa0s-Core-1.0`), and the spell-info reader and the three secret guards
(`LibKa0s-Compat-1.0`) — is not repeated here. Shim 16 delegates to that last major behind this
addon's number-only guard; the guards are wired in `core/Secrets.lua`, whose own bodies are only
their library-absent arm.

## The shims

| # | Shim | Wraps | Fallback | Why it exists | Called from |
|---|---|---|---|---|---|
| 1 | `HasAuraContainer()` | `AuraContainerSortMethod` and `CreateFrame` present | `false` | Without the 12.1 engine nothing can be drawn; say so once instead of erroring per render | `modules/Container.lua`, `modules/Diagnostics.lua` (and shim 17 `EnsureAuraContainer`) |
| 2 | `AurasAreSecret()` | `C_Secrets.ShouldAurasBeSecret()` (pcall) | `false` | The gate in front of every apply, restyle and aura scan | `modules/ContainerManager.lua`, `modules/TimedSpells.lua`, `modules/EmptyWatch.lua`, `modules/Diagnostics.lua`, `core/AuraMaster.lua` |
| 3 | `SortMethod(key)` | `AuraContainerSortMethod[member]` via `SORT_METHOD_ENGINE` | `0` | The addon stores its own sort keys; the engine enum is looked up at call time | `modules/Container.lua` |
| 4 | `SortDirection(key)` | `AuraContainerSortDirection.Normal/Reverse` | `0` / `1` | Same | `modules/Container.lua` |
| 5 | `EnchantSlot(key)` | `AuraContainerItemEnchantmentSlot.MainHand/OffHand/Ranged` | `0` / `1` / `2` | Same, for `AddItemEnchantment` | `modules/Container.lua` |
| 6 | `EnchantSortByDuration()` | `AuraContainerItemEnchantmentSortMethod.Duration` | `1` | Enchant ordering | `modules/Container.lua` |
| 7 | `EnchantPlacementAfter()` | `CustomAuraContainerItemEnchantmentPlacement.AfterAuraGroups` | `1` | Enchants drawn after the aura groups | `modules/Container.lua` |
| 8 | `FlowAxis(axis)` | `AnchorUtil.FlowLayoutAxis` | the string | The engine's flow layout axis | `modules/Container.lua` |
| 9 | `FlowDirection(dir)` | `AnchorUtil.FlowDirection` | the string | The engine's growth directions | `modules/Container.lua` |
| 10 | `TimerDirection(which)` | `Enum.StatusBarTimerDirection` | `nil` | The elapsed-time status bar behind the full-bar fill | `modules/Style_Bars.lua` |
| 11 | `Interpolation(smooth)` | `Enum.StatusBarInterpolation` | `nil` | The Smooth animation option | `modules/Style_Bars.lua` |
| 12 | `DispelStyle(member)` | `Enum.CustomAuraButtonDispelTypeTextureStyle` | `nil` | Dispel-colored fill, icon border and Text backdrop and edge, each keeping our own texture (`PreserveAsset`) | `modules/Style_Bars.lua`, `modules/Style_Icons.lua`, `modules/Style_Text.lua` |
| 13 | `CreateSecondsFormatter(format)` | `C_StringUtil.CreateSecondsFormatter` plus its setup (pcall); Blizzard's step curve from `C_CurveUtil.CreateCurve` | `nil` (the engine's own format); no curve → a `Days` maximum | The engine formats a secret duration the addon never sees | `modules/Style.lua` |
| 14 | `ExpiringTextColor(threshold, expiring, normal)` | `C_CurveUtil.CreateColorCurve` step curve over `DurationTextBindingProperty.RemainingDuration` | `nil` (text keeps its font color) | Recolor the time text in the last seconds without comparing a secret | `modules/Style.lua` |
| 15 | (retired) `GetMouseFocus()` | was `GetMouseFoci()[1]` | | Retired at the LibKa0s v1.132.0 re-vendor: the frame picker is LibKa0s-Widgets' `FramePick`, which reads `W.MouseFocus()` (the same `GetMouseFoci()[1]`, under pcall) | none |
| 16 | `GetSpellInfo(id)` | `LibKa0s-Compat-1.0`'s `GetSpellInfo` (`C_Spell.GetSpellInfo`, then the old global with its rank dropped): `name, iconID, castTime, minRange, maxRange, spellID`, callers read `name`; a non-number id answers `nil` here, before the library | `nil` (also the answer without the library: the major's documented no-rung value) | Spell names for the spell lists' sort and the cast-aura and overlap messages, the test-mode placeholders' names and icons, and the diagnostic report's names | `settings/GeneralSpells.lua`, `modules/CastAura.lua`, `modules/Preview.lua`, `modules/Style_Text.lua`, `modules/Diagnostics.lua` |
| 17 | `EnsureAuraContainer()` | `C_AddOns.LoadAddOn("Blizzard_AuraContainer")` when it is not loaded (pcall), then `HasAuraContainer()` | `HasAuraContainer()` | `Blizzard_AuraContainer` is load-on-demand: until it loads, neither `CustomAuraContainerTemplate` nor the enums shims 3–7 read exist (`docs/midnight-quirks.md`) | `modules/ContainerManager.lua` (`CM.Init`) |
| 18 | `DurationProperty(member)` | `Enum.DurationTextBindingProperty[member]` | `nil` | Each `{}` of a Text-style duration run names the property it reads | `modules/Style.lua` |
| 19 | `CreateRuleFormatter(breakpoints)` | `C_StringUtil.CreateNumericRuleFormatter` + `SetBreakpoints` (pcall) | `nil` | The Text style's stack count (hidden below 2) and its percent components (`%d`, rounded by `step = 1`; a client refusing `step` gets plain `%d`) | `modules/Style.lua`, `modules/Style_Text.lua` |
| 20 | `CreateDurationBinding(interval)` | `C_DurationUtil.CreateDurationTextBinding` + `SetZeroDurationText("")`, `SetExpiredText("")`, `SetUpdateInterval` only for a blink (pcall) | `nil` | A timeless or expired aura writes no duration text, bracket text included | `modules/Style_Text.lua` |
| 21 | `BlinkTextColor(threshold, blink, normal)` | `C_CurveUtil.CreateColorCurve` step curve over `RemainingDuration`, alternating alpha every 0.25 s | `nil` | Blink the Text style's duration run in the last seconds without reading a secret | `modules/Style.lua` |
| 22 | `SetAuraBorderColor(region, dispelType)` | `AuraUtil.SetAuraBorderColor(region, type)`, Blizzard's own color for the type, as the engine's `PreserveAsset` style paints with no `customDispelColorMap`; without `AuraUtil`, the client's `DebuffTypeColor[type]` | `false` (no region, no type, or no color for it) | A test-mode icon has no engine to tint its dispel strips (batch 8 TD-4, DB-1) | `modules/Style_Icons.lua` |
| 23 | `IdsApply(unit, auraType)` | `UnitIsPlayerControlledOrGroupMember(unit)` or `UnitCanAssist("player", unit, true, true)` for `HELPFUL`, `not UnitCanAssist(...)` for `HARMFUL` (each pcall-guarded and `NS.Secrets.CanAccess`-checked): Blizzard's `AuraContainerUtil.CanApplyIdentityCandidateFilters`, minus its per-aura never-secret exemption | `false` (an API absent, raising or answering secret, or no unit): the blizzard view can under-show, never duplicate | Whether the engine applies a group's spell ids to this unit, which picks the view of the plan a container sends (spell-list views, V2) | `modules/Container.lua` |
| 24 | `IsPlayerUnit(unit)` | `UnitIsPlayer(unit)`, pcall-guarded and `NS.Secrets.CanAccess`-checked (not documented as answering secret) | `nil` (the API absent, raising or answering secret, or no unit): `ContainerClass:ResolveView` takes the stricter Situations setting | Whether a target or focus is a player or an NPC, which picks the Situations setting where spell ids are not applied (filter situations, S2) | `modules/Container.lua` |
| 25 | `InstanceType()` | `IsInInstance()` second value, pcall-guarded, `NS.Secrets.CanAccess`-checked and string-checked | `nil` (the API absent, raising, answering secret, or not a string): `zoneAllows` allows the container | The kind of place the player is in, which the Situations -> Show in checkboxes gate on (filter situations, S3) | `modules/Container.lua` |
| 26 | `UnitReactionKind(unit)` | `UnitReaction(unit, "player")` in three bands (5 and above `"friendly"`, 4 `"neutral"`, 3 and below `"hostile"`), pcall-guarded, `NS.Secrets.CanAccess`-checked and number-checked (not documented as answering secret) | `nil` (the API absent, raising, answering secret or not a number, or no unit): `unitAllows` allows the container | How a target or focus stands toward the player, which the Situations -> Unit type gate's Reaction reads (filter situations, S6) | `modules/Container.lua` |
| 27 | `IsForever()` | `LibKa0s-Compat-1.0`'s `IsForever` | `false` (without the library: the stand-in answers Retail) | The client seam (clients-§3): the one place the addon asks which client it is on | no caller outside `tests/`: the per-client picks read shims 29 and 30 |
| 28 | `IsRetail()` | `LibKa0s-Compat-1.0`'s `IsRetail` | `true` (the stand-in answers Retail) | Same | Same |
| 29 | `ClientKey()` | `LibKa0s-Compat-1.0`'s `ClientKey`: `"retail"`, `"forever"` or `nil` | `"retail"` (the stand-in) | Same; picks a per-client list once at file load (clients-§5) | `defaults/Categories.lua`, `defaults/CastToAura_Forever.lua` |
| 30 | `ForClient(clients)` | `LibKa0s-Compat-1.0`'s `ForClient`: `nil` and `"both"` serve both clients, an array names them, an unknown token raises | the library's rule over a Retail client: true for `nil`, `"both"` and a list naming `retail` or `both` | A feature's client declaration (clients-§4), gated at registration | `defaults/Categories.lua`, `core/Constants.lua` |

## Rules for this file

- A feature module calls `NS.Compat.X`, never the global it wraps.
- Every shim answers something sensible when the API is absent, because the headless harness has
  none of them.
- No `WOW_PROJECT_ID` branching anywhere: the client is asked through shims 27–30, which route the
  library's answer, and their stand-in answers Retail without reading a project constant.
- A new shim adds a row here and moves the count above, in `docs/ARCHITECTURE.md`'s
  Documentation map and in `docs/module-map.md`'s `core/Compat.lua` row.
