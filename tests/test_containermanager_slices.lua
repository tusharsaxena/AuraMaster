-- tests/test_containermanager_slices.lua -- modules/ContainerManager.lua's apply pass in slices
-- (PL-R-AuraMaster, the perf audit's rank 5, fix item 4; performance-§13 "any frame <= 16 ms"). An
-- apply of every container (a skin change, the font primer's refresh after a loading screen, a timed
-- spell learned, `/am redraw full`, a preset written) ran every container's apply in one frame: 21-33
-- ms headless at 20 containers. A pass that starts owing more than APPLY_WHOLE containers now
-- applies APPLY_SLICE a frame in registry order, the rest pending for the queue's next frame. The
-- startup build stays whole: it runs under the loading screen, and it is the one build allowed while
-- auras are secret.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local fresh = dofile("tests/fresh_env.lua")

--- A fresh environment holding the Advanced preset (20 containers), settled, with every container
--- apply counted (by id, in order).
local function advanced()
    local NS, mocks = fresh()
    assert(NS.Presets.Apply("advanced", "bars", "replace"))
    while mocks.__fireTimers() > 0 do end
    local applied = {}
    for _, inst in pairs(NS.ContainerManager.instances) do
        local real = inst.Apply
        inst.Apply = function(self, ...)
            applied[#applied + 1] = self.id
            return real(self, ...)
        end
    end
    return NS, mocks, applied
end

local function clear(t) for i = #t, 1, -1 do t[i] = nil end end

test("apply slices: an all-container pass applies APPLY_SLICE containers a frame, in registry order", function()
    local NS, mocks, applied = advanced()
    local CM = NS.ContainerManager
    clear(applied)
    CM.RequestApply(nil, true)
    mocks.__fireTimers()
    -- red under: the whole pass in one frame (20)
    assertEqual(#applied, CM.APPLY_SLICE, "one slice in the first frame")
    local order = NS.Database.GetContainers()
    for i = 1, CM.APPLY_SLICE do assertEqual(applied[i], order[i].id, "registry order") end
    assertTrue(CM.Busy(), "the rest are still owed")
    local frames = 1
    while mocks.__fireTimers() > 0 do frames = frames + 1 end
    assertEqual(#applied, 20, "every container applied once")
    -- A pass that started owing more than APPLY_WHOLE stays sliced to its end.
    assertEqual(frames, math.ceil(20 / CM.APPLY_SLICE), "one slice a frame")
    assertFalse(CM.Busy())
end)

test("apply slices: the structure key's corner agrees with FlowSettings and allocates nothing", function()
    local NS = advanced()
    local C = NS.Container
    local n = 0
    for _, c in ipairs(NS.Database.GetContainers()) do
        -- red under: a corner other than the engine's (a follower reading its own growth, not its root's)
        assertEqual(C.FlowAnchorPoint(c), C.FlowSettings(c).anchorPoint, "container " .. c.id)
        n = n + 1
    end
    assertTrue(n == 20)
    local list = NS.Database.GetContainers()
    collectgarbage("collect")
    collectgarbage("stop")
    local k0 = collectgarbage("count")
    for _ = 1, 50 do
        for i = 1, #list do C.FlowAnchorPoint(list[i]) end
    end
    local kb = collectgarbage("count") - k0
    collectgarbage("restart")
    assertTrue(kb < 1, "1,000 reads allocate nothing: " .. kb .. " KB")
end)

test("apply slices: the startup build is whole", function()
    local NS, _, applied = advanced()
    local CM = NS.ContainerManager
    clear(applied)
    CM.RequestApply(nil, true)
    assertEqual(CM.FlushPending("startup"), 20, "every container in the startup frame")
    assertEqual(#applied, 20)
end)

test("apply slices: combat between slices holds the rest, and combat's end goes on", function()
    local NS, mocks, applied = advanced()
    local CM = NS.ContainerManager
    clear(applied)
    CM.RequestApply(nil, true)
    mocks.__fireTimers()
    assertEqual(#applied, CM.APPLY_SLICE)
    mocks.__lockdown = true
    mocks.__fireTimers()
    assertEqual(#applied, CM.APPLY_SLICE, "nothing applied under lockdown")
    assertTrue(CM.Busy(), "still owed")
    mocks.__lockdown = false
    CM.FlushPending("regen")
    while mocks.__fireTimers() > 0 do end
    assertEqual(#applied, 20, "the rest landed after combat")
end)

test("apply slices: a request for one container during a sliced pass is kept", function()
    local NS, mocks, applied = advanced()
    local CM = NS.ContainerManager
    clear(applied)
    CM.RequestApply(nil, true)
    mocks.__fireTimers()
    local first = NS.Database.GetContainers()[1].id
    CM.RequestApply(first)
    while mocks.__fireTimers() > 0 do end
    local n = 0
    for _, id in ipairs(applied) do if id == first then n = n + 1 end end
    assertEqual(n, 2, "applied in the first slice and again for its own request")
    assertEqual(#applied, 21)
end)
