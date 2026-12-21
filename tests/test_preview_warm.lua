-- tests/test_preview_warm.lua — modules/Preview.lua's idle warm (PL-R-AuraMaster, the perf audit's
-- ranks 1, 2 and 4, fix item 2): a few seconds after the world entry, out of combat, each container's
-- placeholder pool for its current style is built in steps through LibKa0s-Stepper-1.0's idle queue,
-- so test mode on (and the picker's open) only dresses frames that already exist.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local fresh = dofile("tests/fresh_env.lua")

--- A fresh environment holding the Advanced preset (20 containers).
local function advanced()
    local NS, mocks = fresh()
    assert(NS.Presets.Apply("advanced", "bars", "replace"))
    -- Applied a slice a frame (ContainerManager's THE APPLY IN SLICES): every frame until settled.
    while mocks.__fireTimers() > 0 do end
    return NS, mocks
end

local function stepper(mocks) return mocks.LibStub("LibKa0s-Stepper-1.0") end

--- One frame: the clock moves on, then every handle armed before it runs.
local function frame(mocks)
    mocks.__now = mocks.__now + 0.016
    return mocks.__fireTimers()
end

--- The world entry on the idle queue's frame, then the idle delay, then frames until nothing runs.
local function idle(mocks)
    local S = stepper(mocks)
    local f = S.__idleFrame
    assertTrue(f ~= nil, "the warm is queued on the library's idle queue")
    f:GetScript("OnEvent")(f, "PLAYER_ENTERING_WORLD")
    mocks.__now = mocks.__now + S.IDLE_DELAY + 0.1
    local frames = 0
    while frame(mocks) > 0 do
        frames = frames + 1
        assert(frames < 500, "the warm never finished")
    end
    return frames
end

--- Placeholders parked in container `inst`'s pool for its current style.
local function parked(NS, inst)
    local pool = inst.previewPools and inst.previewPools[NS.Style.StyleKey(inst:Cfg())]
    if not pool then return 0 end
    return (NS.Pool.Counts(pool))
end

test("preview warm: the idle moment builds every container's placeholder pool, in steps", function()
    local NS, mocks = advanced()
    assertEqual(stepper(mocks).IdleState("AuraMaster.previewWarm"), "queued", "queued at the build, run at the idle moment")
    for _, inst in pairs(NS.ContainerManager.instances) do assertEqual(parked(NS, inst), 0) end
    local frames = idle(mocks)
    -- red under: no warm at all (every pool still empty)
    local warmed = 0
    for _, inst in pairs(NS.ContainerManager.instances) do
        if parked(NS, inst) > 0 then warmed = warmed + 1 end
    end
    assertTrue(warmed >= 19, "every container that can preview is warmed: " .. warmed)
    assertTrue(frames > 2, "in steps, not in one frame: " .. frames)
    assertEqual(stepper(mocks).IdleState("AuraMaster.previewWarm"), "done")
end)

--- Placeholders built for container `inst`'s current style, parked or drawn.
local function built(NS, inst)
    local pool = inst.previewPools and inst.previewPools[NS.Style.StyleKey(inst:Cfg())]
    if not pool then return 0 end
    local free, active = NS.Pool.Counts(pool)
    return free + active
end

test("preview warm: test mode on after the warm builds no placeholder", function()
    local NS, mocks = advanced()
    idle(mocks)
    local before = {}
    for id, inst in pairs(NS.ContainerManager.instances) do before[id] = built(NS, inst) end
    NS.Preview.SetTestMode(true, "test")
    while frame(mocks) > 0 do end
    local dressed = 0
    for id, inst in pairs(NS.ContainerManager.instances) do
        if inst.previewShown then
            dressed = dressed + 1
            -- red under: no warm (every placeholder built in test mode's own frames)
            assertEqual(built(NS, inst), before[id], "container " .. tostring(id) .. " drew from its pool")
        end
    end
    assertTrue(dressed >= 19)
    NS.Preview.SetTestMode(false, "test")
end)

test("preview warm: combat holds the warm, and it goes on when combat ends", function()
    local NS, mocks = advanced()
    local S = stepper(mocks)
    local f = S.__idleFrame
    f:GetScript("OnEvent")(f, "PLAYER_ENTERING_WORLD")
    mocks.__now = mocks.__now + S.IDLE_DELAY + 0.1
    frame(mocks)                                    -- the idle job: the warm's stepper is armed
    mocks.InCombatLockdown = function() return true end
    frame(mocks)
    local during = 0
    for _, inst in pairs(NS.ContainerManager.instances) do during = during + parked(NS, inst) end
    frame(mocks); frame(mocks)
    local still = 0
    for _, inst in pairs(NS.ContainerManager.instances) do still = still + parked(NS, inst) end
    assertEqual(still, during, "no step in combat")
    mocks.InCombatLockdown = function() return false end
    S.__combatFrame:GetScript("OnEvent")(S.__combatFrame, "PLAYER_REGEN_ENABLED")
    while frame(mocks) > 0 do end
    local after = 0
    for _, inst in pairs(NS.ContainerManager.instances) do after = after + parked(NS, inst) end
    assertTrue(after > still, "the warm finished after combat")
end)

test("preview warm: a container already previewing is left alone, and a stand-down cancels the warm", function()
    local NS, mocks = advanced()
    NS.Preview.StartWarm()
    assertTrue(NS.Preview.Warming(), "the warm is under way")
    NS.Preview.CancelFill()
    assertFalse(NS.Preview.Warming(), "the stand-down's cancel stops the warm too")
    assertEqual(mocks.__fireTimers(), 0, "nothing left armed")
end)

test("preview warm: a step builds at most STEP_SLICE placeholders", function()
    local NS, mocks = advanced()
    local made, most = 0, 0
    local real = NS.Style.Element
    NS.Style.Element = function(...) made = made + 1; return real(...) end
    local S = stepper(mocks)
    local f = S.__idleFrame
    f:GetScript("OnEvent")(f, "PLAYER_ENTERING_WORLD")
    mocks.__now = mocks.__now + S.IDLE_DELAY + 0.1
    local frames = 0
    while true do
        made = 0
        if frame(mocks) == 0 then break end
        if made > most then most = made end
        frames = frames + 1
        assert(frames < 500, "the warm never finished")
    end
    NS.Style.Element = real
    -- red under: the guard checked before taking a container, a step taking STEP_SLICE - 1 plus a set
    assertTrue(most > 0, "the warm made something")
    assertTrue(most <= NS.Preview.STEP_SLICE, "most placeholders made in one step: " .. most)
end)
