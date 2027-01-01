# Aura Master: debug coverage, coverage and counts, 2026-12-30

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 login | `[Migrate]`, `[Init]` | the schema version, the profile | a step that failed (DC-4); a preview put back and a skipped category at login (DC-12); the newest steps are dropped (DC-14) |
| F2 off and on | `[Lifecycle]`, `[State]`, `[Set]` | `state` | |
| F3 drawn | `[Apply]`, `[Engine]`, `[Style]` | engine, plan, pending or drift | one line per slice (DC-15) |
| F4 shown or hidden | the setting that was written | `shows=yes` or `no` | that it was hidden, and why (DC-3); the place and unit choices in the report (DC-9) |
| F5 held | `[Apply] deferred`, `[Event]` | the queue | containers set aside until combat ends (DC-10) |
| F6 placement | the fallback, a refused loop | where it should be | which target, a refusal by the client, a late landing (DC-8); where it is in fact (DC-9) |
| F7 drag | `[Anchor]`, `[Set]` | position | |
| F8 containers | `[Containers]`, `[Set]` | all of them | lookups that find nothing, a wrong word (DC-11) |
| F9 settings | `[Set]` | what differs | which container; a color or a list prints as a secret (DC-7) |
| F10 presets | `[Presets]`, `[Containers]` | the containers | every refusal but combat, and a preset that failed part-way (DC-6); a line per container (DC-13) |
| F11 profile | `[Profile]`, `[Set]` | the profile's name | |
| F12 spell lists | `[Filter]` | view and situation | |
| F13 combat, loading | `[Event]`, `[Fonts]` | the library's combat line | |
| F14 enchants | the redraw's count | slots, frames | a slot the client refused (DC-5) |
| F15 test mode | `[Preview]` | `testMode` | |
| F16 categories | `[Set]` | how many | refusals (DC-11) |
| F17 timed spells | `[Timed]` | how many | |
| F18 fonts, redraw | `[Fonts]`, `[Apply]` | fonts | a full redraw skipped (DC-11) |
| F19 pickers | `[TIMING]`, `[Set]` | whether it was seen | held by combat (DC-10) |
| F20 frame picker | the name written, refused in combat | none | not started, canceled (DC-11) |
| F21 Blizzard's frames | `[Apply]`, `[Set]` | the setting | |
| F22 pages | the library's `[Cfg]` | `timing` | |
| F23 errors | once per error | plan warnings | |

## Bug reports tried

The repository has four closed bugs (`gh issue list --label bug`). One of them (#4) is nothing a player sees. The CurseForge
journal holds no comments for this addon. The last three reports are the ones its flows make likely.

| Report | From the log and the report today |
|---|---|
| "Bar names stay blank after login" (#24) | Yes. `[Fonts]` and `fonts primed` say what was refused and when the loading screen ended. |
| "An aura is filtered wrongly" (#15) | Yes. The report prints every aura's id and a prediction per container, with the rule that decided it. |
| "My container vanished" | No. The log has nothing, and the report says `shows=no` with no reason. The boxes for places and unit types are not in the report either. |
| "My weapon enchant is missing" | Half. The report gives `enchantFrames=0`. Nothing says that the client refused the slot. |
| "My container is not where I put it" | Half. The log says the target is unavailable, which is also what it says when the client refused the anchor. |

The strip covered in test mode (#29) is a drawing matter that no log line would show.

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game. Retail and WoW Forever wrote
the same lines, step for step.

| | Retail | WoW Forever |
|---|---|---|
| Lines in a normal session (steps 1 to 3) | 347 | 347 |
| Lines in a steady state of 100 passes (step 4) | 0 | 0 |
| Lines in the report, 3 containers and 20 auras, running | 113, of 1200 allowed (18 are the library's) | 113 |
| The same, stood down | 114 | 114 |
| Lines in the report, the Advanced preset's 20 containers | 379 | 379 |
| Lines written with logging off | 0 | 0 |
| Calls made on the way to a debug call with logging off | 2080 | 2096 |

A fight writes two lines, its start and its end. A hundred fights are two hundred lines (201 with a flush), counted apart:
each one is something that happened, not a steady state.

Most of the 2080 calls are one key: `fallbackKey` turned 497 container ids to text (501 on WoW Forever). The hook counts
calls only, so it cannot see text joined with the `..` operator. Those places were found by reading. `inBulk`, `modeWord`
and the short `debug` helpers build nothing.

**Not measured:** a button the engine draws, a drag that ends on a target (the fakes give no rectangles), and a real secret
value. Those need the game. The step "the client refuses the anchor" did not reach the refusal, so DC-8 rests on reading.

The commit gate at this commit: the suite passed on both clients (2738 passed on Retail, 2737 on WoW Forever, 0 failed),
`luacheck` gave 0 warnings and 0 errors, and the perf scenarios were inside their ceilings. **One Python test is red:**
`tools/spell-research/test_retail.py`, `test_the_newest_bundle_is_fully_ruled` (457 passed, 1 failed). It waits for the
owner's answers to the seed step's questions and has nothing to do with this check.

```text
cap: 1200
Lines per step, logging on:
  35  1 login, first loading screen, then debug on
   5  2 container: /am new twice
   0  2 container: /am new with a wrong word
   1  2 container: /am new in combat
   3  2 container: duplicate
   0  2 container: another one selected
   0  2 container: select and delete one that is not there
   2  2 container: deleted
   1  2 container: renamed
   2  2 container: settings copied, then a copy of itself
   2  2 container: positions reset
   3  2 container: one setting, on two containers
   2  2 container: a color
   2  2 container: a spell added to a list
   2  2 container: a spell category edited
   1  2 container: a setting refused
   2  2 hidden: switched off, and on
   4  2 hidden: visibility Only in combat, a fight, Always
   9  2 hidden: not in dungeons, into one and out
   3  2 hidden: across a zone border (no loading screen)
   6  2 hidden: hostile targets only, a friend then an enemy
   5  2 apply: a setting in combat, then the fight ends
   4  2 apply: a setting while auras are secret, then readable
   3  2 apply: a container that raises
   4  2 apply: an enchant slot the client refuses
   3  2 apply: redraw, both ways
  10  2 apply: a container deleted by a profile event in combat
   4  2 attach: to a frame that does not exist, then it does
   1  2 attach: the client refuses the anchor
   5  2 attach: to a container, then to the screen
   5  2 attach: a loop refused
   1  2 attach: the picker started, canceled; refused in combat
   8  2 drag: one container moved
   7  (modes) test mode on, full, off
   8  (modes) test mode ended by combat, refused in combat
  54  2 preset: Advanced previewed, then ended
  37  2 preset: Advanced applied
  28  2 preset: Simple applied
   0  2 preset: refused (combat, a wrong name, Empty added)
  32  2 preset: a preview up when secret combat starts, restored after
   7  2 picker: due in combat, then shown
   3  2 category: made, renamed, one with no name, deleted
   3  2 timed: a spell learned, then forgotten
   6  2 Blizzard frames: hidden in combat, landed after
  10  2 profile: switched, copied, back
   3  2 profile: reset all
   4  3 settings: opened, each container section once
   1  3 settings: refused in combat
   1  3 a setting
   2  3 a fight, nothing waiting
   4  3 a loading screen
   6  3 off, a verb refused, on
   8  3 off in combat, on after it
   0  (first) target swaps, one enemy to the next
   0  4 target swaps, one enemy to the next x100
   0  (first) a zone border, nothing gated
   0  4 a zone border, nothing gated x100
   0  (first) ADDON_LOADED
   0  4 ADDON_LOADED x100
   0  (first) item data
   0  4 item data x100
   0  (first) a timed-spell scan that learns nothing
   0  4 a timed-spell scan that learns nothing x100
   0  (first) a visibility pass
   0  4 a visibility pass x100
   1  (first) a combat end while auras stay secret
   0  4 a combat end while auras stay secret x100
   0  (first) a frame that never comes
   0  4 a frame that never comes x100
 201  (edges) 100 fights
normal session (steps 1 to 3): 347 lines
steady state (step 4, 100 passes): 0 lines
report, 3 containers, 20 auras on the player, running: 113 lines, capped=false
      state          5 lines
      profile config 1 lines
      auras          26 lines
      containers     58 lines
      timing         5 lines
      (library)      18 lines
report, the same, stood down: 114 lines, capped=false
      state          6 lines
      profile config 1 lines
      auras          26 lines
      containers     58 lines
      timing         5 lines
      (library)      18 lines
report, the Advanced preset, 20 containers, running: 379 lines, capped=false
      state          5 lines
      profile config 1 lines
      auras          26 lines
      containers     324 lines
      timing         5 lines
      (library)      18 lines
logging off: 0 lines in the buffer, 2080 calls made on the way to a debug call
     1  core/AuraMaster.lua:343 currentProfile
     1  core/AuraMaster.lua:350 ?
     1  core/AuraMaster.lua:350 currentProfile
     1  core/AuraMaster.lua:350 tostring
     1  defaults/UserCategories.lua:677 ?
     1  defaults/UserCategories.lua:677 tostring
     1  defaults/UserCategories.lua:827 ?
     1  defaults/UserCategories.lua:827 tostring
     1  modules/Anchors_Snap.lua:1008 debug
     1  modules/Anchors_Snap.lua:1015 logCandidates
     1  modules/Anchors_Snap.lua:1150 logCandidates
     1  modules/Anchors_Snap.lua:1154 debug
     2  modules/Presets.lua:263 debug
     2  modules/Presets.lua:284 debug
     4  core/AuraMaster.lua:332 currentProfile
     4  modules/Presets.lua:137 debug
     4  modules/Presets.lua:83 debug
     9  modules/Preview.lua:75 modeWord
    55  settings/Schema.lua:633 inBulk
   105  modules/Anchors.lua:335 noteFallback
   105  modules/Anchors.lua:57 fallbackKey
   115  modules/Anchors.lua:337 forgetFallback
   277  modules/Anchors.lua:329 forgetFallback
   392  modules/Anchors.lua:64 fallbackKey
   497  modules/Anchors.lua:42 ?
   497  modules/Anchors.lua:42 tostring
```

## The script

Run from the addon's root, through the bounded runner. `lines` prints every line of the session.

```lua
-- measure.lua: one normal session of Aura Master, headless, with its console lines counted.
-- From the addon's root: [KA0S_KIT_CLIENT=forever] ka0s-bounded lua <this file> [lines]
local VERBOSE = arg and arg[1] == "lines"
local Loader = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")
Loader.addonName = "AuraMaster"
local LIB, FILES = Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml"), Loader.tocFiles("AuraMaster.toc")
_G.AM_TEST = { Loader = Loader, buildMocks = buildMocks, loadedLibFiles = LIB, loadedAddonFiles = FILES,
  Starters = dofile("tests/starters_fixture.lua") }
local fresh = dofile("tests/fresh_env.lua")

-- The lines of the addon's own files that belong to a debug call: [file][line] = true.
local SINKS = { "NS%.Debug[A-Z]?%a*%s*%b()", "Dl%.Debug%a+%s*%b()", "[^%w.:]debug%s*%b()", "logCandidates%s*%b()",
  "forgetFallback%s*%b()", "noteFallback%s*%b()", "fallbackKey%s*%b()", "DebugLog%.Debug%a+%s*%b()" }
local spans = {}
for _, file in ipairs(FILES) do
  if not file:find("^libs/") then
    local fh = assert(io.open(file, "rb"))
    local src = fh:read("*a")
    fh:close()
    for _, sink in ipairs(SINKS) do
      local at = 1
      while true do
        local s, e = src:find(sink, at)
        if not s then break end
        local _, first = src:sub(1, s):gsub("\n", "")
        local _, more = src:sub(s, e):gsub("\n", "")
        spans[file] = spans[file] or {}
        for l = first + 1, first + 1 + more do spans[file][l] = true end
        at = e + 1
      end
    end
  end
end

local function session(logging)
  local NS, m = fresh({ before = function(mk)
    mk.geterrorhandler = function() return function() end end
    mk.BuffFrame, mk.DebuffFrame = mk.__stubFrame(), mk.__stubFrame()
  end })
  NS.Helpers.SkinPicker = function() return nil end
  m.GetInventoryItemID = m.GetInventoryItemID or function() return nil end
  local D, CM, S = NS.DebugLog, NS.ContainerManager, NS.State
  local buffer, rows = D.buffer, {}
  local function slash(s) NS.Slash:OnSlash(s) end
  local function settle() for _ = 1, 12 do m.__fireTimers() end end
  local function step(name, fn, quiet)
    local before = #buffer
    local ok, err = pcall(fn)
    settle()
    if not ok then io.stderr:write("STEP FAILED ", name, ": ", tostring(err), "\n") end
    rows[#rows + 1] = { name = name, n = #buffer - before, quiet = quiet }
    if VERBOSE and logging then
      print(("-- %s: %d"):format(name, #buffer - before))
      for i = before + 1, #buffer do print("   " .. (buffer[i]:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))) end
    end
  end
  local function set(path, v, id) return NS.SetByPath(path, v, id) end
  local function combat(on)
    m.__lockdown = false
    if on then NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED") m.__lockdown = true
    else NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED") end
  end
  local realAffecting = m.UnitAffectingCombat
  m.UnitAffectingCombat = function(u) if u == "player" then return m.__lockdown or m.__pull or false end
    return realAffecting and realAffecting(u) end
  local function fight(on) m.__pull = on combat(on) end
  local function place(kind)
    m.__context.inInstance = kind ~= "none"
    m.__context.instanceType = kind
  end
  local function target(isPlayer, reaction)
    m.__unitExists.target, m.__isPlayer.target, m.__reaction.target = true, isPlayer, reaction
    m.__canAssist.target = reaction >= 5
    NS.addon:OnUnitSwap("PLAYER_TARGET_CHANGED")
  end
  local function world(login)
    NS.addon:OnEnterWorld("PLAYER_ENTERING_WORLD", login, false)
    NS.addon:OnLoadingScreenEnd("LOADING_SCREEN_DISABLED")
  end

  NS.HidePresetPicker()
  NS.Presets.MarkPickerSeen()
  step("1 login, first loading screen, then debug on", function()
    world(true) settle()
    if logging then D:SetEnabled(true) end
  end)

  -- containers
  local tid, pid
  step("2 container: /am new twice", function()
    slash("new target buffs icons") tid = S.activeContainerId
    slash("new player debuffs") pid = S.activeContainerId
  end)
  step("2 container: /am new with a wrong word", function() slash("new banana") end)
  step("2 container: /am new in combat", function() m.__lockdown = true slash("new") m.__lockdown = false end)
  step("2 container: duplicate", function() CM.Duplicate(pid) end)
  step("2 container: another one selected", function() slash("select 1") end)
  step("2 container: select and delete one that is not there", function() slash("select nobody") slash("delete nobody") end)
  step("2 container: deleted", function() slash("delete " .. NS.Database.GetContainers()[#NS.Database.GetContainers()].id) end)
  step("2 container: renamed", function() set("container.name", "My debuffs", pid) end)
  step("2 container: settings copied, then a copy of itself", function() CM.CopyFrom(1, pid, "layout") CM.CopyFrom(1, 1) end)
  step("2 container: positions reset", function() slash("resetposition") end)
  step("2 container: one setting, on two containers", function()
    set("container.layout.scale", 1.2, 1) set("container.layout.scale", 1.3, pid)
  end)
  step("2 container: a color", function()
    set("container.bars.bgColor", { r = 0.1, g = 0.2, b = 0.3, a = 1 }, 1)
  end)
  step("2 container: a spell added to a list", function() set("container.filter.whitelist", { [774] = true }, 1) end)
  step("2 container: a spell category edited", function()
    set("categorySpells", { defensives = { [774] = true } })
  end)
  step("2 container: a setting refused", function() slash("set container.layout.scale banana") end)

  -- why a container shows or does not
  step("2 hidden: switched off, and on", function() set("container.enabled", false, 1) set("container.enabled", true, 1) end)
  step("2 hidden: visibility Only in combat, a fight, Always", function()
    set("visibility", "inCombat") settle() fight(true) fight(false) settle() set("visibility", "always")
  end)
  step("2 hidden: not in dungeons, into one and out", function()
    set("container.filter.zones.party", false, 1) settle()
    place("party") world(false) settle() place("none") world(false)
  end)
  step("2 hidden: across a zone border (no loading screen)", function()
    set("container.filter.zones.party", true, 1) set("container.filter.zones.none", false, 1) settle()
    place("party") NS.addon:OnZoneChanged() place("none") NS.addon:OnZoneChanged()
    set("container.filter.zones.none", true, 1)
  end)
  step("2 hidden: hostile targets only, a friend then an enemy", function()
    set("container.filter.unitFilter.reaction", "hostile", tid) settle()
    target(true, 6) target(false, 2)
    set("container.filter.unitFilter.reaction", "all", tid)
  end)

  -- applies
  step("2 apply: a setting in combat, then the fight ends", function()
    fight(true) set("container.layout.scale", 1.1, 1) settle() fight(false)
  end)
  step("2 apply: a setting while auras are secret, then readable", function()
    m.__aurasSecret = true set("container.layout.scale", 1, 1) settle()
    m.__aurasSecret = false NS.addon:OnRestrictionChanged("ADDON_RESTRICTION_STATE_CHANGED", 1, 0)
  end)
  step("2 apply: a container that raises", function()
    local inst = CM.instances[1]
    inst.Apply = function() error("boom", 0) end CM.RequestApply(1) settle() inst.Apply = nil CM.RequestApply(1)
  end)
  step("2 apply: an enchant slot the client refuses", function()
    local real = m.CreateFrame
    m.CreateFrame = function(kind, ...)
      local f = real(kind, ...)
      if kind == "AuraContainer" then f.AddItemEnchantment = function() error("no slot", 0) end end
      return f
    end
    NS.State.SetActiveContainer(nil) slash("new enchants") settle() m.CreateFrame = real
    slash("delete #" .. S.activeContainerId)
  end)
  step("2 apply: redraw, both ways", function() slash("redraw light") slash("redraw full") end)
  step("2 apply: a container deleted by a profile event in combat", function()
    m.__lockdown = true NS.db:SetProfile("Alt") settle() m.__lockdown = false
    NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED") settle() NS.db:SetProfile("Default")
  end)

  -- anchors
  step("2 attach: to a frame that does not exist, then it does", function()
    set("container.attach.frame", "AMTestTarget", pid) set("container.attach.mode", "frame", pid) settle()
    m.__globals.AMTestTarget = m.CreateFrame("Frame") m.__globals.AMTestTarget.GetObjectType = function() return "Frame" end
    NS.addon:OnAddonLoaded()
  end)
  step("2 attach: the client refuses the anchor", function()
    local a = CM.instances[pid].anchor
    local real = a.SetPoint
    a.SetPoint = function(self, p, to, ...) if to == m.__globals.AMTestTarget then error("refused", 0) end return real(self, p, to, ...) end
    CM.RequestApply(pid) settle() a.SetPoint = real
  end)
  step("2 attach: to a container, then to the screen", function()
    set("container.attach.container", 1, pid) set("container.attach.mode", "container", pid) settle()
    set("container.attach.mode", "screen", pid)
  end)
  step("2 attach: a loop refused", function()
    set("container.attach.container", 1, pid) set("container.attach.mode", "container", pid)
    set("container.attach.container", pid, 1) set("container.attach.mode", "screen", pid)
  end)
  step("2 attach: the picker started, canceled; refused in combat", function()
    slash("select " .. pid) slash("pick") NS.FramePicker.Stop() m.__lockdown = true slash("pick") m.__lockdown = false
  end)
  step("2 drag: one container moved", function()
    set("locked", false) settle()
    NS.Anchors.Snap.BeginDrag(CM.instances[1]) NS.Anchors.Snap.Drop(CM.instances[1])
    settle() set("locked", true)
  end)

  -- test mode, presets
  step("(modes) test mode on, full, off", function() slash("test on") slash("test full") slash("test off") end)
  step("(modes) test mode ended by combat, refused in combat", function() slash("test on") fight(true) slash("test on") fight(false) end)
  step("2 preset: Advanced previewed, then ended", function()
    NS.Presets.BeginPreview("advanced", "bars") settle() NS.Presets.EndPreview(false)
  end)
  step("2 preset: Advanced applied", function() NS.Presets.Apply("advanced", "bars", "replace") end)
  step("2 preset: Simple applied", function() NS.Presets.Apply("simple", "bars", "replace") end)
  step("2 preset: refused (combat, a wrong name, Empty added)", function()
    m.__lockdown = true slash("preset simple") slash("preset") m.__lockdown = false
    slash("preset banana") NS.Presets.Apply("empty", "bars", "add")
  end)
  step("2 preset: a preview up when secret combat starts, restored after", function()
    NS.Presets.BeginPreview("healer", "bars") settle() m.__aurasSecret = true fight(true) m.__aurasSecret = false fight(false)
  end)
  step("2 picker: due in combat, then shown", function()
    set("presets.pickerSeen", false) m.__lockdown = true NS.MaybeShowPresetPicker() settle()
    m.__lockdown = false m.__fireEvent("PLAYER_REGEN_ENABLED") NS.HidePresetPicker() NS.Presets.MarkPickerSeen()
  end)

  -- own categories, learned spells, Blizzard's frames
  step("2 category: made, renamed, one with no name, deleted", function()
    local key = NS.Categories.CreateUserCategory("Mine", "HELPFUL") NS.Categories.RenameUserCategory(key, "Ours")
    NS.Categories.CreateUserCategory(" ", "HELPFUL") NS.Categories.DeleteUserCategory(key)
  end)
  step("2 timed: a spell learned, then forgotten", function()
    m.C_UnitAuras = m.C_UnitAuras or {}
    local real = m.C_UnitAuras.GetAuraDataByIndex
    m.C_UnitAuras.GetAuraDataByIndex = function(u, i) if u == "player" and i == 1 then return { spellId = 774, duration = 12, name = "Rejuvenation" } end end
    NS.TimedSpells.Scan() slash("forgettimed") m.C_UnitAuras.GetAuraDataByIndex = real
  end)
  step("2 Blizzard frames: hidden in combat, landed after", function()
    fight(true) set("hideBlizzardBuffs", true) fight(false) set("hideBlizzardBuffs", false)
  end)

  -- the profile
  step("2 profile: switched, copied, back", function()
    NS.db:SetProfile("Alt") settle() NS.db:CopyProfile("Default") settle() NS.db:SetProfile("Default")
  end)
  step("2 profile: reset all", function() slash("resetall") end)
  NS.HidePresetPicker() NS.Presets.MarkPickerSeen() settle()

  -- settings, a border, combat, the stand-down
  step("3 settings: opened, each container section once", function()
    slash("config")
    for _, page in ipairs({ "general", "containers", "profiles" }) do NS.OpenOptionsPage(page) end
  end)
  step("3 settings: refused in combat", function() m.__lockdown = true slash("config") m.__lockdown = false end)
  step("3 a setting", function() slash("set alpha 0.9") end)
  step("3 a fight, nothing waiting", function() fight(true) fight(false) end)
  step("3 a loading screen", function() world(false) end)
  step("3 off, a verb refused, on", function() slash("disable") slash("unlock") slash("enable") end)
  step("3 off in combat, on after it", function() fight(true) slash("disable") m.__pull = false m.__lockdown = false
    m.__fireEvent("PLAYER_REGEN_ENABLED") slash("enable") end)

  -- the steady state
  local function warm(name, fn)
    step("(first) " .. name, fn)
    step("4 " .. name .. " x100", function() for _ = 1, 100 do fn() m.__fireTimers() end end, true)
  end
  warm("target swaps, one enemy to the next", function() target(false, 2) end)
  warm("a zone border, nothing gated", function() NS.addon:OnZoneChanged() end)
  warm("ADDON_LOADED", function() NS.addon:OnAddonLoaded() end)
  warm("item data", function() NS.addon:OnItemDataLoaded(nil, 1, true) end)
  warm("a timed-spell scan that learns nothing", function() NS.TimedSpells.Scan() end)
  warm("a visibility pass", function() CM.ApplyVisibility() end)
  warm("a combat end while auras stay secret", function()
    m.__aurasSecret = true CM.RequestApply(1) CM.FlushPending("regen")
  end)
  m.__aurasSecret = false CM.FlushPending() settle()
  local first = NS.Database.GetContainers()[1].id
  set("container.attach.frame", "AMNever", first) set("container.attach.mode", "frame", first) settle()
  warm("a frame that never comes", function() NS.addon:OnAddonLoaded() end)
  set("container.attach.mode", "screen", first)

  -- edges, not a steady state: each one is something that happened, counted apart
  step("(edges) 100 fights", function() for _ = 1, 100 do fight(true) fight(false) end end)

  local reports = {}
  if logging then
    local function report(label)
      local r, per, order = D:BuildDiagnostics(), {}, {}
      if VERBOSE then for _, l in ipairs(r.lines) do
        print("   | " .. tostring(type(l) == "table" and (l.text or l.msg or l[2]) or l)) end end
      local real = NS.Diagnostics.Sections
      NS.Diagnostics.Sections = function() return {} end
      local bare = #D:BuildDiagnostics().lines
      for _, sec in ipairs(real()) do
        NS.Diagnostics.Sections = function() return { sec } end
        per[sec[1]], order[#order + 1] = #D:BuildDiagnostics().lines - bare, sec[1]
      end
      NS.Diagnostics.Sections = real
      per["(library)"], order[#order + 1] = bare, "(library)"
      reports[#reports + 1] = { label = label, n = #r.lines, capped = r.capped, per = per, order = order }
    end
    set("container.filter.zones.none", false, first) settle()
    m.C_UnitAuras = m.C_UnitAuras or {}
    m.C_UnitAuras.GetAuraDataByIndex = function(u, i, f)
      if u == "player" and i <= 10 then return { auraInstanceID = i, spellId = 774, name = "Rejuvenation", duration = 12,
        expirationTime = 100, applications = 0, sourceUnit = "player", isFromPlayerOrPlayerPet = true } end
    end
    report(#NS.Database.GetContainers() .. " containers, 20 auras on the player, running")
    slash("disable") report("the same, stood down") slash("enable") settle()
    NS.Presets.Apply("advanced", "bars", "replace") settle()
    report("the Advanced preset, 20 containers, running")
    print("cap: " .. tostring(m.LibStub("LibKa0s-DebugLog-1.0").DIAG_MAX_LINES))
  end
  return rows, reports, #buffer
end

local rows, reports = session(true)
local normal, steady = 0, 0
print("Lines per step, logging on:")
for _, r in ipairs(rows) do
  print(("%4d  %s"):format(r.n, r.name))
  if r.quiet then steady = steady + r.n elseif not r.name:find("^%(") then normal = normal + r.n end
end
print(("normal session (steps 1 to 3): %d lines"):format(normal))
print(("steady state (step 4, 100 passes): %d lines"):format(steady))
for _, r in ipairs(reports) do
  print(("report, %s: %d lines, capped=%s"):format(r.label, r.n, tostring(r.capped)))
  for _, s in ipairs(r.order) do print(("      %-14s %d lines"):format(s, r.per[s])) end
end

-- Logging off: the buffer stays empty, and what is called on a debug call's own lines is counted.
local calls, total = {}, 0
local names = { [tostring] = "tostring", [string.format] = "string.format", [table.concat] = "table.concat" }
local function hook()
  local caller = debug.getinfo(3, "Sl")
  if not caller then return end
  local file = caller.source:gsub("^@", ""):gsub("^%./", "")
  if not (spans[file] and spans[file][caller.currentline]) then return end
  local callee = debug.getinfo(2, "fSn")
  if (callee.source or ""):find("DebugLog", 1, true) then return end
  local id = file .. ":" .. caller.currentline .. " " .. (names[callee.func] or callee.name or "?")
  calls[id], total = (calls[id] or 0) + 1, total + 1
end
debug.sethook(hook, "c")
local _, _, off = session(false)
debug.sethook()
print(("logging off: %d lines in the buffer, %d calls made on the way to a debug call"):format(off, total))
local list = {}
for id, n in pairs(calls) do list[#list + 1] = ("%6d  %s"):format(n, id) end
table.sort(list)
for _, l in ipairs(list) do print(l) end
```
