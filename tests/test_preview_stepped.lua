-- tests/test_preview_stepped.lua — modules/Preview.lua's stepped fill (PL-R-AuraMaster, the perf
-- audit's ranks 1, 2 and 4; performance-§13 "test and sim mode starts are transitions"). An
-- all-container pass (ContainerManager.ApplyVisibility, the apply pass) dresses containers in its own
-- frame until Preview.SYNC_SLICE placeholders are drawn, and the rest through LibKa0s-Stepper-1.0,
-- Preview.STEP_SLICE placeholders' worth a frame, so test mode on a 20-container profile is no longer
-- one 30-70 ms frame.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local fresh = dofile("tests/fresh_env.lua")

--- A fresh environment holding the Advanced preset (20 containers), test mode off, settled.
local function advanced()
    local NS, mocks = fresh()
    assert(NS.Presets.Apply("advanced", "bars", "replace"))
    -- Applied a slice a frame (ContainerManager's THE APPLY IN SLICES): every frame until settled.
    while mocks.__fireTimers() > 0 do end
    return NS, mocks
end

--- How many containers that want a preview have their placeholders drawn, and how many want one.
local function shownCount(NS)
    local shown, want = 0, 0
    for _, inst in pairs(NS.ContainerManager.instances) do
        local show, previewing = inst:ShouldShow()
        if show and previewing and inst:Cfg() then
            want = want + 1
            if inst.previewShown then shown = shown + 1 end
        end
    end
    return shown, want
end

--- Run frames until nothing is queued (each `__fireTimers` is one frame); answers the frames run.
local function drain(mocks, cap)
    local frames = 0
    while mocks.__fireTimers() > 0 do
        frames = frames + 1
        assert(frames <= (cap or 100), "the stepped fill never finished")
    end
    return frames
end

test("preview stepped: test mode on dresses one slice in its frame and the rest a step a frame", function()
    local NS, mocks = advanced()
    local before = NS.Preview.dresses
    NS.Preview.SetTestMode(true, "test")
    local shown, want = shownCount(NS)
    -- red under: the whole pass dressed in one frame (shown == want)
    assertTrue(shown >= 1 and shown < want, "only the first slice in the switch's own frame: " .. shown .. " of " .. want)
    assertTrue(shown <= math.ceil(NS.Preview.SYNC_SLICE / 5), "a slice is about SYNC_SLICE placeholders")
    assertEqual(NS.Preview.dresses - before, shown, "each dressed container counted once")
    assertEqual(NS.Preview.Queued(), want - shown, "the rest wait for the stepper")
    mocks.__fireTimers()
    local after = shownCount(NS)
    assertTrue(after > shown and after - shown <= 2, "one step a frame, a STEP_SLICE's worth: " .. (after - shown))
    drain(mocks)
    shown, want = shownCount(NS)
    assertEqual(shown, want, "every container is dressed once the stepper is done")
    assertEqual(NS.Preview.Queued(), 0)
end)

test("preview stepped: a queued container already has its extent, so what hangs from it is placed at once", function()
    local NS, mocks = advanced()
    NS.Preview.SetTestMode(true, "test")
    local waiting = 0
    for _, inst in pairs(NS.ContainerManager.instances) do
        if NS.Preview.IsQueued(inst) then
            waiting = waiting + 1
            assertTrue(inst.previewExtent ~= nil and inst.previewExtent.placed, "queued container " .. tostring(inst.id) .. " has a placed extent")
        end
    end
    assertTrue(waiting > 0)
    drain(mocks)
end)

test("preview stepped: test mode off cancels what is still queued, and nothing is dressed after it", function()
    local NS, mocks = advanced()
    NS.Preview.SetTestMode(true, "test")
    assertTrue(NS.Preview.Queued() > 0)
    NS.Preview.SetTestMode(false, "test")
    -- red under: Preview.Hide leaving the container in the queue
    assertEqual(NS.Preview.Queued(), 0, "the queue is emptied by the pass that hides")
    drain(mocks)
    local shown = shownCount(NS)
    assertEqual(shown, 0)
    for _, inst in pairs(NS.ContainerManager.instances) do
        assertFalse(inst.previewShown == true, "nothing previews after test mode off")
    end
end)

test("preview stepped: FULL fills in the same steps, a FULL set over two", function()
    local NS, mocks = advanced()
    NS.Preview.SetTestMode(true, "test")
    drain(mocks)
    NS.Preview.SetTestMode(true, "test", true)
    local waitingNow = NS.Preview.Queued()
    assertTrue(waitingNow > 0, "the FULL switch re-dresses in steps too")
    local frames = drain(mocks)
    -- A FULL set (Preview.FULL_COUNT, 16) is more than a step (STEP_SLICE, 12) and at most two.
    assertTrue(NS.Preview.FULL_COUNT > NS.Preview.STEP_SLICE and NS.Preview.FULL_COUNT <= 2 * NS.Preview.STEP_SLICE)
    -- red under: a whole FULL container dressed in one step (frames == waitingNow)
    assertTrue(frames > waitingNow and frames <= 2 * waitingNow, frames .. " frames for " .. waitingNow .. " containers")
    assertEqual(NS.Preview.Queued(), 0)
end)

test("preview stepped: a part-dressed FULL container shows only once its last placeholder is placed", function()
    local NS, mocks = advanced()
    NS.Preview.SetTestMode(true, "test", true)
    local part
    for _ = 1, 40 do
        mocks.__fireTimers()
        for _, inst in pairs(NS.ContainerManager.instances) do
            if inst.previewFill then part = inst end
        end
        if part then break end
    end
    assertTrue(part ~= nil, "some FULL container is dressed over two steps")
    assertFalse(part.previewShown == true, "not shown while part-dressed")
    assertTrue(NS.Preview.IsQueued(part))
    mocks.__fireTimers()
    assertTrue(part.previewShown, "shown on the step that placed its last placeholder")
    assertTrue(part.previewFill == nil)
    NS.Preview.SetTestMode(false, "test")
    drain(mocks)
end)

test("preview stepped: the four starters still dress in the switch's own frame", function()
    local NS = fresh()
    NS.Preview.SetTestMode(true, "test")
    local shown, want = shownCount(NS)
    assertTrue(want > 0)
    assertEqual(shown, want, "a profile one slice can dress is dressed at once")
    assertEqual(NS.Preview.Queued(), 0)
end)

test("preview stepped: a stand-down cancels the stepper", function()
    local NS, mocks = advanced()
    NS.Preview.SetTestMode(true, "test")
    assertTrue(NS.Preview.Queued() > 0)
    NS.Preview.CancelFill()
    assertEqual(NS.Preview.Queued(), 0)
    assertEqual(mocks.__fireTimers(), 0, "no step is left armed")
end)

test("preview stepped: a queued container's strips span its placeholder block, in the pass and once dressed", function()
    local NS, mocks = advanced()
    NS.Preview.SetTestMode(true, "test")
    local checked = 0
    local function check(when)
        for _, inst in pairs(NS.ContainerManager.instances) do
            local ext, block = inst.stripExtent, inst.previewExtent
            if ext and ext.placed and block and block.placed and inst.testStripShown then
                if NS.Preview.IsQueued(inst) then checked = checked + 1 end
                -- red under: a queued container measured against Anchors.RowSpan (no block yet)
                assertEqual(ext.span, block.width, when .. ": container " .. tostring(inst.id) .. " strip spans its block")
            end
        end
    end
    local queued = NS.Preview.Queued()
    assertTrue(queued > 0)
    check("in the pass")
    drain(mocks)
    check("once dressed")
    assertTrue(checked > 0, "some queued container's strips were checked")
end)

test("preview stepped: a container that raises in a visibility pass still closes the pass", function()
    local NS, mocks = advanced()
    local _, victim = next(NS.ContainerManager.instances)
    local real = victim.ApplyVisibility
    victim.ApplyVisibility = function() error("boom", 0) end
    local ok, err = pcall(NS.Preview.SetTestMode, true, "test")
    victim.ApplyVisibility = real
    assertFalse(ok, "the error still reaches the caller")
    assertEqual(err, "boom")
    NS.Preview.SetTestMode(false, "test")
    drain(mocks)
    NS.Preview.SetTestMode(true, "test")
    -- red under: the pass depth left above 0, so EndPass never arms the stepper again
    drain(mocks)
    local shown, want = shownCount(NS)
    assertEqual(shown, want, "the next test mode start dresses every container")
    assertEqual(NS.Preview.Queued(), 0)
end)

test("preview stepped: the switch's own frame dresses at most SYNC_CONTAINERS containers", function()
    local NS, mocks = advanced()
    local before = NS.Preview.dresses
    NS.Preview.SetTestMode(true, "test")
    local cap = NS.Preview.SYNC_CONTAINERS
    -- red under: no container cap, the 20-container switch frame dressing 7 (21-26 ms headless)
    assertTrue(type(cap) == "number" and cap >= 1, "a container cap on the inline slice")
    assertTrue(NS.Preview.dresses - before <= cap, "dressed in the frame: " .. (NS.Preview.dresses - before))
    drain(mocks)
    local shown, want = shownCount(NS)
    assertEqual(shown, want)
end)
