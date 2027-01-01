-- tests/test_container_visibility.lua — a container's own combat rule (settings review 2026-12-30,
-- D-2 of docs/settings/2026-12-30/): `filter.visibility`, Containers > Filters > Situations >
-- Container visibility. It sits beside General visibility in ContainerClass:ShouldShow (both must
-- allow), takes the combat-legal visibility pass, and starts at Always, which draws as before it.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse
local fresh = dofile("tests/fresh_env.lua")

local PATH = "container.filter.visibility"

--- What rule `rule` answers on its own, in or out of combat.
local function allows(rule, inCombat)
    if rule == "never" then return false end
    return rule == "always" or (rule == "inCombat") == inCombat
end

test("container visibility: the template holds Always, and one row offers the three choices", function()
    local NS = fresh()
    assertEqual(NS.CONTAINER_TEMPLATE.filter.visibility, "always")
    local row = NS.FindSchemaRow(PATH)
    assertTrue(row ~= nil, "the row")
    local shown = {}
    for i, v in ipairs(row.values) do shown[i] = v.value .. "=" .. v.text end
    assertEqual(table.concat(shown, "|"), "always=Always|inCombat=Only in combat|outOfCombat=Only out of combat")
    assertEqual(row.default, "always")
    assertEqual(row.group .. " > " .. row.subgroup, "Situations > Combat")
    -- red under: a row without effect = "visibility" (a full re-apply, held in combat)
    assertEqual(row.effect, "visibility")
    -- red under: a row with no validate (any string stored, and read as Always)
    assertFalse((NS.SetByPath(PATH, "never", 1)), "never is Enable this container's to say")
    assertFalse((NS.SetByPath(PATH, true, 1)), "nor a boolean")
    assertEqual(NS.Database.FindContainer(1).filter.visibility, "always", "nothing stored")
end)

test("container visibility: it and General visibility must both allow, in and out of combat", function()
    local NS, mocks = fresh()
    local inst, other = NS.ContainerManager.instances[1], NS.ContainerManager.instances[2]
    for _, general in ipairs({ "always", "inCombat", "outOfCombat", "never" }) do
        NS.db.profile.visibility = general
        for _, own in ipairs({ "always", "inCombat", "outOfCombat" }) do
            assertTrue(NS.SetByPath(PATH, own, 1))
            for _, inCombat in ipairs({ false, true }) do
                mocks.__inCombat = inCombat
                local what = ("general %s, own %s, in combat %s"):format(general, own, tostring(inCombat))
                -- red under: ShouldShow reading the profile's rule alone, or either rule re-showing
                -- what the other hides
                assertEqual((inst:ShouldShow()), allows(general, inCombat) and allows(own, inCombat), what)
                assertEqual((other:ShouldShow()), allows(general, inCombat), what .. ": another container")
            end
        end
    end
end)

test("container visibility: combat starting and ending hides and shows it, under lockdown", function()
    local NS, mocks = fresh()
    local inst = NS.ContainerManager.instances[1]
    assertTrue(NS.SetByPath(PATH, "outOfCombat", 1))
    assertTrue(inst.engine.__enabled, "out of combat: shown")
    mocks.__lockdown, mocks.__inCombat = true, true
    mocks.__fireEvent("PLAYER_REGEN_DISABLED")
    -- red under: the rule read once at apply, or hiding through the anchor (blocked under lockdown)
    assertFalse(inst.engine.__enabled, "in combat: the engine is off")
    assertTrue(inst.anchor:IsShown(), "the anchor stays shown")
    -- A write in combat takes effect at once.
    assertTrue(NS.SetByPath(PATH, "inCombat", 1))
    assertTrue(inst.engine.__enabled, "Only in combat, set in combat: shown at once")
    mocks.__lockdown, mocks.__inCombat = false, false
    mocks.__fireEvent("PLAYER_REGEN_ENABLED")
    assertFalse(inst.engine.__enabled, "out of combat: hidden")
end)

test("container visibility: unlocked or in test mode, a container it hides still shows", function()
    local NS, mocks = fresh()
    local inst = NS.ContainerManager.instances[1]
    assertTrue(NS.SetByPath(PATH, "inCombat", 1))
    assertFalse((inst:ShouldShow()), "locked, out of combat: hidden")
    NS.SetByPath("locked", false)
    -- red under: the rule ANDed outside the lock (a combat-only container could not be placed)
    assertTrue((inst:ShouldShow()), "unlocked: shown")
    NS.SetByPath("locked", true)
    NS.Preview.SetTestMode(true)
    mocks.__fireTimers()
    assertTrue((inst:ShouldShow()), "test mode: shown")
end)

test("container visibility: an older profile loads as Always, and Copy, Duplicate and Defaults carry it", function()
    local NS, mocks = fresh()
    NS.Database.FindContainer(2).filter.visibility = nil   -- a container stored before the key
    mocks.__fireTimers()
    local NS2 = fresh({ savedVariables = _G.AuraMasterDB })
    -- red under: a key the load backfill misses
    assertEqual(NS2.Database.FindContainer(2).filter.visibility, "always", "backfilled")
    local CM = NS2.ContainerManager
    assertTrue(NS2.SetByPath(PATH, "inCombat", 1))
    assertTrue(CM.CopyFrom(1, 2, "filter"))
    -- red under: the key declared outside `filter`
    assertEqual(NS2.Database.FindContainer(2).filter.visibility, "inCombat", "copied")
    assertEqual(NS2.Database.FindContainer(CM.Duplicate(1)).filter.visibility, "inCombat", "duplicated")
    NS2.State.SetActiveContainer(2)
    NS2.Helpers.RestoreDefaults("filters")
    assertEqual(NS2.Database.FindContainer(2).filter.visibility, "always", "after Defaults")
end)

test("container visibility: the diagnostic report names it", function()
    local NS = fresh()
    assertTrue(NS.SetByPath(PATH, "outOfCombat", 1))
    local found
    for _, line in ipairs(NS.DebugLog:BuildDiagnostics().lines) do
        if line[1] == "Filt" and line[2]:find("#1 castBy=", 1, true) then found = line[2] end
    end
    -- red under: filtLines without the key
    assertTrue(found ~= nil and found:find(" visibility=outOfCombat", 1, true) ~= nil, tostring(found))
end)
