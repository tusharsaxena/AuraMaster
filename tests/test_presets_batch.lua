-- tests/test_presets_batch.lua -- modules/Presets.lua's write as ONE registry change
-- (PL-R-AuraMaster, the perf audit's ranks 3 and 6, fix item 3). A preset's write deletes and creates
-- up to 20 containers through the registry writers; each used to announce on its own, so every
-- create re-synced the whole registry and primed the fonts again (O(n^2): 31-35 ms and 10,585 client
-- calls in one frame for the Advanced preset, headless). The write now runs inside
-- ContainerManager.Batch, which holds the announcements and makes one at its end.

local freshEnv = dofile("tests/fresh_env.lua")

local T = _G.AM_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

--- A fresh environment, the skin picker kept out, with CM.Sync, the font primer and the
--- CONTAINERS_CHANGED message counted.
local function fresh()
    local NS, mocks = freshEnv()
    NS.Helpers.SkinPicker = function() return nil end
    local n = { sync = 0, prime = 0, changed = 0 }
    local CM = NS.ContainerManager
    local sync = CM.Sync
    CM.Sync = function(...) n.sync = n.sync + 1; return sync(...) end
    local prime = NS.FontPrimer.PrimeAll
    NS.FontPrimer.PrimeAll = function(...) n.prime = n.prime + 1; return prime(...) end
    local ev = NS.NewBusTarget()
    ev:RegisterMessage(NS.MSG.CONTAINERS_CHANGED, function() n.changed = n.changed + 1 end)
    return NS, mocks, n
end

local function reset(n) n.sync, n.prime, n.changed = 0, 0, 0 end

test("presets batch: Apply of the Advanced preset syncs, primes and announces once", function()
    local NS, mocks, n = fresh()
    reset(n)
    assert(NS.Presets.Apply("advanced", "bars", "replace"))
    -- red under: one announcement per delete and per create (4 + 20)
    assertEqual(n.sync, 1, "one sync for the whole write")
    assertEqual(n.prime, 1, "one font prime")
    assertEqual(n.changed, 1, "one CONTAINERS_CHANGED")
    assertEqual(#NS.Database.GetContainers(), 20)
    for _, c in ipairs(NS.Database.GetContainers()) do
        assertTrue(NS.ContainerManager.instances[c.id] ~= nil, "container " .. c.id .. " has its instance")
    end
    mocks.__fireTimers()
end)

test("presets batch: a preview's swap restores and writes as one change each", function()
    local NS, mocks, n = fresh()
    assert(NS.Presets.BeginPreview("advanced", "bars"))
    mocks.__fireTimers()
    reset(n)
    assert(NS.Presets.BeginPreview("healer", "icons"))
    -- The restore of the snapshot is one announcement (RestoreSnapshot's own), the write one more.
    assertTrue(n.sync <= 2, "at most two syncs, not one per container: " .. n.sync)
    assertTrue(n.changed <= 2, "at most two CONTAINERS_CHANGED: " .. n.changed)
    assertEqual(#NS.Database.GetContainers(), NS.PresetData.Count("healer"))
    NS.Presets.EndPreview(false)
    mocks.__fireTimers()
end)

test("presets batch: a write that fails part-way still announces what it did", function()
    local NS, mocks, n = fresh()
    local CM = NS.ContainerManager
    local create = CM.Create
    local made = 0
    CM.Create = function(o)
        made = made + 1
        if made == 3 then return nil, "refused" end
        return create(o)
    end
    reset(n)
    local ok = NS.Presets.Apply("advanced", "bars", "replace")
    CM.Create = create
    assertTrue(not ok, "the write reports the refusal")
    assertEqual(n.changed, 1, "the containers it did write are announced once")
    for _, c in ipairs(NS.Database.GetContainers()) do
        assertTrue(CM.instances[c.id] ~= nil, "container " .. c.id .. " has its instance")
    end
    mocks.__fireTimers()
end)

test("presets batch: ContainerManager.Batch nests, raises through, and announces at the outer end", function()
    local NS, _, n = fresh()
    local CM = NS.ContainerManager
    reset(n)
    CM.Batch(function()
        CM.Batch(function() CM.Announce() end)
        assertEqual(n.changed, 0, "held until the outer batch ends")
        CM.Announce()
    end)
    assertEqual(n.changed, 1)
    reset(n)
    local ok = pcall(CM.Batch, function() CM.Announce(); error("boom") end)
    assertTrue(not ok, "an error inside a batch raises through it")
    assertEqual(n.changed, 1, "and what it announced is still announced")
end)
