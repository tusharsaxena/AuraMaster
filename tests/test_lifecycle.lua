-- tests/test_lifecycle.lua — core/AuraMaster.lua: the lifecycle events and the three AceDB profile
-- handlers. Events are fired through the kit's AceEvent dispatch (mocks.__fireEvent), so a case sees
-- the registration and the handler together, the way the client runs them.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local fresh = dofile("tests/fresh_env.lua")

--- Keep the first-run skin picker out of a case about something else: a profile event on a profile
--- that has not closed it shows it, and since R6-PV (spec.preview) a picker over a hidden HUD turns
--- test mode on, which disables every engine while it is up. tests/test_skin_picker.lua owns that.
local function withoutPicker(NS)
    NS.Helpers.SkinPicker = function() return nil end
    return NS
end

-- Every lifecycle event and the method it is registered to (core/AuraMaster.lua).
local LIFECYCLE = {
    PLAYER_ENTERING_WORLD = "OnEnterWorld",
    LOADING_SCREEN_DISABLED = "OnLoadingScreenEnd",
    PLAYER_REGEN_DISABLED = "OnCombatChanged",
    PLAYER_REGEN_ENABLED = "OnCombatChanged",
    PLAYER_TARGET_CHANGED = "OnUnitSwap",
    PLAYER_FOCUS_CHANGED = "OnUnitSwap",
    UNIT_PET = "OnUnitPet",
    ADDON_LOADED = "OnAddonLoaded",
    ADDON_RESTRICTION_STATE_CHANGED = "OnRestrictionChanged",
    ITEM_DATA_LOAD_RESULT = "OnItemDataLoaded",
    GET_ITEM_INFO_RECEIVED = "OnItemDataLoaded",
    -- red under: ZONE_CHANGED_NEW_AREA left out (a border crossing never re-runs the zone gate, S3)
    ZONE_CHANGED_NEW_AREA = "OnZoneChanged",
}

--- Count Container:Apply per id, still calling through. Returns the counts table.
local function countApplies(NS)
    local by = {}
    for id, inst in pairs(NS.ContainerManager.instances) do
        local apply = inst.Apply
        rawset(inst, "Apply", function(self)
            by[id] = (by[id] or 0) + 1
            return apply(self)
        end)
    end
    return by
end

--- How many UpdateAllAuras container `id`'s engine has been sent.
local function refreshes(NS, id)
    return #NS.ContainerManager.instances[id].engine:__callsTo("UpdateAllAuras")
end

local function layouts(e)
    local calls = e:__callsTo("SetAuraGroupLayout")
    return #calls
end

--- Hold a player's change to container 1 while auras are secret, then let secrecy lapse without the
--- event that would announce it. Returns container 1's engine.
local function heldChange(NS, mocks)
    mocks.__aurasSecret = true
    assertTrue(NS.SetByPath("container.bars.width", 260, 1))
    mocks.__fireTimers()
    mocks.__aurasSecret = false
    return NS.ContainerManager.instances[1].engine
end

-- ── events ───────────────────────────────────────────────────────────────────────────────────

test("lifecycle: the twelve lifecycle events are registered to their handlers, and nothing else is", function()
    local NS = fresh()
    local events = NS.addon.__events
    for event in pairs(events) do
        -- red under: an event registered outside RegisterLifecycleEvents, which suspend could not remove
        assertTrue(LIFECYCLE[event] ~= nil, "unexpected registration " .. tostring(event))
    end
    for event, handler in pairs(LIFECYCLE) do
        -- red under: dropping ADDON_RESTRICTION_STATE_CHANGED (a hold secrecy alone caused would never flush)
        assertEqual(events[event], handler, event)
    end
end)

test("lifecycle: a focus change refreshes the focus containers, a target change the target ones", function()
    local NS, mocks = fresh()
    local focus = NS.ContainerManager.Create({ unit = "focus" })
    mocks.__fireTimers()
    mocks.__fireEvent("PLAYER_FOCUS_CHANGED")
    -- red under: OnUnitSwap taking every swap for the target
    assertEqual(refreshes(NS, focus), 1)
    assertEqual(refreshes(NS, 3), 0, "the target container is untouched")
    mocks.__fireEvent("PLAYER_TARGET_CHANGED")
    assertEqual(refreshes(NS, 3), 1)
    assertEqual(refreshes(NS, focus), 1)
end)

test("lifecycle: UNIT_PET refreshes the pet containers only for the player's own pet", function()
    local NS, mocks = fresh()
    local pet = NS.ContainerManager.Create({ unit = "pet" })
    mocks.__fireTimers()
    mocks.__fireEvent("UNIT_PET", "party1")
    -- red under: OnUnitPet without its unit == "player" guard
    assertEqual(refreshes(NS, pet), 0, "a party member's pet is not ours")
    mocks.__fireEvent("UNIT_PET", "player")
    assertEqual(refreshes(NS, pet), 1)
end)

test("lifecycle: entering the world runs an apply held while auras were secret", function()
    local NS, mocks = fresh()
    local e = heldChange(NS, mocks)
    local before = layouts(e)
    mocks.__fireEvent("PLAYER_ENTERING_WORLD")
    -- red under: OnEnterWorld without its FlushPending
    assertTrue(layouts(e) > before, "the held change reached the engine")
end)

test("lifecycle: combat starting runs no held apply; combat ending does", function()
    local NS, mocks = fresh()
    local e = heldChange(NS, mocks)
    local before = layouts(e)
    mocks.__fireEvent("PLAYER_REGEN_DISABLED")
    -- red under: OnCombatChanged flushing on PLAYER_REGEN_DISABLED, the edge lockdown begins right after
    assertEqual(layouts(e), before, "nothing is rebuilt as a fight begins")
    mocks.__fireEvent("PLAYER_REGEN_ENABLED")
    assertTrue(layouts(e) > before)
end)

-- ── the profile handlers ─────────────────────────────────────────────────────────────────────

test("lifecycle: a profile switch out of combat rebuilds every container for the new profile at once", function()
    local NS, mocks = fresh()
    withoutPicker(NS)
    local CM = NS.ContainerManager
    local id = CM.Create({})
    assertTrue(NS.SetByPath("container.unit", "focus", 1))
    mocks.__fireTimers()
    local inst1, gone = CM.instances[1], CM.instances[id]
    gone.anchor:Show()
    local by = countApplies(NS)
    NS.db:SetProfile("Raid")
    -- red under: CM.Sync parking departing containers out of combat
    assertNil(next(CM.__retiring()), "nothing is parked out of combat")
    assertFalse(gone.anchor:IsShown(), "the container Raid lacks is torn down at once")
    assertNil(CM.instances[id])
    mocks.__fireTimers()
    for i = 1, 3 do assertEqual(by[i], 1, "container " .. i .. " applied once") end
    assertNil(by[id])
    assertNil(inst1.parked)
    assertEqual(inst1.unit, "player", "rebuilt for Raid's container 1")
    assertTrue(inst1.engine.__enabled)
end)

test("lifecycle: every profile event clears the container selection and re-renders the panel once", function()
    local NS = fresh()
    local renders, refresh = 0, NS.RefreshOptionsPanel
    NS.RefreshOptionsPanel = function(...)
        renders = renders + 1
        if refresh then return refresh(...) end
    end
    local acts = {
        { "switch", function() NS.db:SetProfile("Raid") end },
        { "copy",   function() NS.db:CopyProfile("Default") end },
        { "reset",  function() NS.db:ResetProfile() end },
    }
    for _, a in ipairs(acts) do
        NS.State.SetActiveContainer(2)
        local before = renders
        a[2]()
        -- red under: prepareProfile without its SetActiveContainer(nil)
        assertNil(NS.State.activeContainerId, a[1] .. ": the selection may name another profile's container")
        -- red under: rebuildProfile without RefreshOptionsPanel
        assertEqual(renders - before, 1, a[1])
    end
end)

-- Text typed into a settings box and not saved was typed under the profile that is gone
-- (options-ui-§36, LibKa0s v1.151.0): O.DropSaveDrafts is the handler's first act.
test("lifecycle: a profile switch, copy and reset each drop unsaved settings text before anything else", function()
    local NS = fresh()
    local H, order = NS.Helpers, {}
    local drop, sync = H.DropSaveDrafts, NS.Categories.SyncUserCategories
    H.DropSaveDrafts = function(rows)
        order[#order + 1] = rows == nil and "drop" or "some"
        return drop(rows)
    end
    NS.Categories.SyncUserCategories = function(...)
        if order[#order] ~= "prepare" then order[#order + 1] = "prepare" end
        return sync(...)
    end
    NS.db:SetProfile("Raid")
    NS.db:CopyProfile("Default")
    NS.db:ResetProfile()
    -- red under: prepareProfile without H.DropSaveDrafts, or with it after the new profile is prepared
    assertEqual(table.concat(order, ","), "drop,prepare,drop,prepare,drop,prepare")
end)

test("lifecycle: a copied profile is prepared before its containers are built", function()
    local sv = { profiles = { Legacy = {
        seeded = true,
        containers = { ["7"] = { name = "Old focus", unit = "focus", auraType = "HARMFUL", style = "icons" } },
        containerOrder = { "7" },
    } } }
    local NS, mocks = fresh({ savedVariables = sv })
    NS.db:CopyProfile("Legacy")
    local c = NS.Database.FindContainer(7)
    -- red under: OnProfileCopied skipping prepareProfile (the string key reaches CM.Sync with no id)
    assertTrue(c ~= nil, "the string key is normalized")
    assertEqual(c.id, 7)
    assertEqual(c.bars.width, NS.CONTAINER_TEMPLATE.bars.width, "backfilled from the template")
    assertEqual(NS.db.profile.nextContainerId, 8, "the counter moves past the copied id")
    mocks.__fireTimers()
    local inst = NS.ContainerManager.instances[7]
    assertTrue(inst ~= nil and inst.engine ~= nil, "built for the copied container")
    assertEqual(inst.unit, "focus")
    assertNil(NS.ContainerManager.instances[1], "the old profile's containers are gone")
end)

test("lifecycle: a reset profile is seeded with the Simple preset again, numbered from 1", function()
    local NS, mocks = fresh()
    local CM = NS.ContainerManager
    CM.Create({})
    mocks.__fireTimers()
    for _, c in ipairs(NS.Database.GetContainers()) do CM.Delete(c.id) end
    mocks.__fireTimers()
    assertEqual(CM.Count(), 0)
    NS.db:ResetProfile()
    -- red under: OnProfileReset skipping prepareProfile (the reset profile would stay empty)
    assertEqual(CM.Count(), NS.PresetData.Count("simple"))
    assertEqual(NS.db.profile.nextContainerId, NS.PresetData.Count("simple") + 1)
    mocks.__fireTimers()
    local starters = NS.PresetData.Count("simple")
    for id = 1, starters do
        local inst = CM.instances[id]
        assertTrue(inst ~= nil and inst.engine ~= nil, "container " .. id .. " built")
    end
end)

test("lifecycle: a profile switch applies the new profile's Blizzard-frame settings", function()
    local NS = fresh({
        savedVariables = { profiles = { Raid = { hideBlizzardBuffs = true } } },
        before = function(m) m.BuffFrame, m.DebuffFrame = m.__stubFrame(), m.__stubFrame() end,
    })
    assertFalse(NS.BlizzardFrames.IsHidden("BuffFrame"))
    NS.db:SetProfile("Raid")
    -- red under: rebuildProfile without BlizzardFrames.Apply
    assertTrue(NS.BlizzardFrames.IsHidden("BuffFrame"))
end)

-- ── the degraded latch ───────────────────────────────────────────────────────────────────────

--- The lifecycle events `NS.addon` holds right now, from the mock's registration survey.
local function lifecycleRegs(NS, mocks)
    local out = {}
    for _, r in ipairs(mocks.__registrations()) do
        if r.target == NS.addon and LIFECYCLE[r.event] then
            local n = #out
            out[n + 1] = r.event
        end
    end
    return out
end

test("lifecycle: the degraded latch stands up and down only on an edge", function()
    local NS2, mocks2 = dofile("tests/degraded_env.lua")()
    rawset(_G, "AuraMasterDB", nil)
    NS2.addon:OnInitialize()
    NS2.addon:OnEnable()
    mocks2.__fireTimers()
    local calls = {}
    local register = NS2.addon.RegisterEvent
    rawset(NS2.addon, "RegisterEvent", function(self, event, ...)
        calls[event] = (calls[event] or 0) + 1
        return register(self, event, ...)
    end)
    local timers = #mocks2.__timers
    NS2.SyncEnabled()
    NS2.SyncEnabled()
    -- red under: the level-triggered stub (every SyncEnabled ran the whole standUp)
    assertEqual(#mocks2.__timers, timers, "an unchanged SyncEnabled armed an apply timer")
    assertNil(calls.PLAYER_ENTERING_WORLD, "an unchanged SyncEnabled re-registered the lifecycle events")
    assertFalse(NS2.IsStoodDown())

    NS2.db.profile.enabled = false
    NS2.SyncEnabled()
    assertTrue(NS2.IsStoodDown())
    assertTrue(NS2.IsDisabled())
    assertEqual(#lifecycleRegs(NS2, mocks2), 0, "a stood-down addon holds no lifecycle event")

    NS2.db.profile.enabled = true
    NS2.SyncEnabled()
    NS2.SyncEnabled()
    assertFalse(NS2.IsStoodDown())
    assertEqual(calls.PLAYER_ENTERING_WORLD, 1, "the stand-up registered once")
    assertEqual(#lifecycleRegs(NS2, mocks2), 12, "every lifecycle event is back")
end)

-- ── one bad event name (events-frames-taint-§1) ──────────────────────────────────────────────

local BAD = "ADDON_RESTRICTION_STATE_CHANGED"

--- How many times `name` appears in `list`.
local function occurrences(list, name)
    local n = 0
    for _, v in ipairs(list or {}) do
        if v == name then n = n + 1 end
    end
    return n
end

--- A fresh environment whose client refuses BAD. `noEventUtils` models a client without
--- C_EventUtils, so the library falls to its probe-frame rung.
local function badEventEnv(noEventUtils)
    return fresh({ before = function(m)
        m.__badEvents = { [BAD] = true }
        if noEventUtils then m.C_EventUtils = nil end
    end })
end

--- Assert the other eleven lifecycle events are held by NS.addon, BAD is recorded exactly once
--- across a disable/enable cycle, and the [Init] summary names it.
local function assertOneBadName(NS, mocks)
    local held = {}
    for _, event in ipairs(lifecycleRegs(NS, mocks)) do held[event] = true end
    for event in pairs(LIFECYCLE) do
        if event ~= BAD then assertTrue(held[event], event .. " was lost to the bad name") end
    end
    NS.db.profile.enabled = false
    NS.SyncEnabled()
    NS.db.profile.enabled = true
    NS.SyncEnabled()
    assertEqual(occurrences(NS.RejectedEvents, BAD), 1, "the rejected name is recorded once")
    NS.DebugLog:SetEnabled(true)
    local line = tostring(NS.DebugLog:FindLine("[Init]"))
    assertTrue(line:find("rejected events: " .. BAD, 1, true) ~= nil, "the [Init] line: " .. line)
    NS.DebugLog:SetEnabled(false)
end

test("lifecycle: one bad event name leaves the other eleven registered and is recorded", function()
    -- red under: bare self:RegisterEvent
    local NS, mocks = badEventEnv(false)
    assertOneBadName(NS, mocks)
end)

test("lifecycle: one bad event name, on a client without C_EventUtils, is caught by the probe rung", function()
    -- red under: bare self:RegisterEvent
    local NS, mocks = badEventEnv(true)
    assertOneBadName(NS, mocks)
end)

test("lifecycle: a rejection while logging is on is traced at the moment it happens", function()
    local NS, mocks = fresh()
    NS.DebugLog:SetEnabled(true)
    mocks.__badEvents = { [BAD] = true }
    NS.db.profile.enabled = false
    NS.SyncEnabled()
    NS.db.profile.enabled = true
    NS.SyncEnabled()
    -- red under: rejects recorded silently, visible only at the next [Init]
    assertTrue(NS.DebugLog:FindLine("event " .. BAD .. " rejected by this client") ~= nil)
    NS.DebugLog:SetEnabled(false)
end)

test("lifecycle: the degraded Core stub's SafeRegisterEvent records a bad name and keeps the rest", function()
    local NS2, mocks2 = dofile("tests/degraded_env.lua")()
    rawset(_G, "AuraMasterDB", nil)
    mocks2.__badEvents = { [BAD] = true }
    NS2.addon:OnInitialize()
    NS2.addon:OnEnable()
    mocks2.__fireTimers()
    -- red under: a stub without the pcall rung (OnEnable raises before this line)
    assertEqual(occurrences(NS2.RejectedEvents, BAD), 1)
    local held = {}
    for _, event in ipairs(lifecycleRegs(NS2, mocks2)) do held[event] = true end
    assertTrue(held.PLAYER_ENTERING_WORLD and held.UNIT_PET and held.ADDON_LOADED, "the rest registered")
end)

-- ── the [Event] trace (debug-logging) ───────────────────────────────────────────────────────────

--- Capture every NS.Debug line under `tag` as its formatted text.
local function traceOf(NS, tag)
    local lines = {}
    NS.Debug = function(t, fmt, ...)
        if t ~= tag then return end
        local args = { ... }
        for i = 1, select("#", ...) do args[i] = tostring(args[i]) end
        local n = #lines
        lines[n + 1] = fmt:format(unpack(args, 1, select("#", ...)))
    end
    return lines
end

local function anyLine(lines, needle)
    for _, l in ipairs(lines) do
        if l:find(needle, 1, true) then return l end
    end
    return nil
end

test("lifecycle: the state-changing events each leave one [Event] line while logging is on", function()
    local NS, mocks = fresh()
    NS.State.debug = true
    local lines = traceOf(NS, "Event")
    mocks.__aurasSecret = true
    mocks.__fireEvent("ADDON_RESTRICTION_STATE_CHANGED", 4, true)
    mocks.__fireEvent("PLAYER_ENTERING_WORLD", false, true)
    mocks.__fireEvent("LOADING_SCREEN_DISABLED")
    mocks.__fireEvent("PLAYER_REGEN_DISABLED")
    mocks.__fireEvent("PLAYER_REGEN_ENABLED")
    -- red under: an event handler with no trace line
    local r = anyLine(lines, "type=4 active=true")
    assertTrue(r ~= nil, "the restriction line names its type and edge")
    assertTrue(r:find("secret=true", 1, true) ~= nil, "and whether auras are secret after it")
    assertTrue(anyLine(lines, "login=false reload=true") ~= nil)
    assertTrue(anyLine(lines, "LOADING_SCREEN_DISABLED") ~= nil)
    assertTrue(anyLine(lines, "PLAYER_REGEN_DISABLED") ~= nil)
    assertTrue(anyLine(lines, "PLAYER_REGEN_ENABLED") ~= nil)
end)

test("lifecycle: target, focus and pet swaps and ADDON_LOADED leave no [Event] line", function()
    local NS, mocks = fresh()
    NS.State.debug = true
    local lines = traceOf(NS, "Event")
    mocks.__fireEvent("PLAYER_TARGET_CHANGED")
    mocks.__fireEvent("PLAYER_FOCUS_CHANGED")
    mocks.__fireEvent("UNIT_PET", "player")
    mocks.__fireEvent("ADDON_LOADED", "Other")
    assertEqual(#lines, 0, "the owner ruled these out (2026-09-29)")
end)

test("lifecycle: with logging off no [Event] line is written", function()
    local NS, mocks = fresh()
    NS.State.debug = false
    local lines = traceOf(NS, "Event")
    mocks.__fireEvent("ADDON_RESTRICTION_STATE_CHANGED", 1, false)
    mocks.__fireEvent("PLAYER_REGEN_DISABLED")
    assertEqual(#lines, 0)
end)
