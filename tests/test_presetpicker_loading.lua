-- tests/test_presetpicker_loading.lua -- the preset picker while a preview is still being built
-- (PL-R-AuraMaster, the perf audit's ranks 3 and 6, fix item 3; performance-§13). A pick writes the
-- preset at once (one registry change, ContainerManager.Batch), and the containers' applies and
-- placeholders land over the next frames. Meanwhile the window shows LibKa0s-Widgets-1.0's
-- LoadingState in its status row (Apply stays live: keeping a landing preview is safe); picks that
-- come faster than PICK_DEBOUNCE apart are folded into one trailing preview of the last, so stepping
-- through the dropdown does not build each.

local freshEnv = dofile("tests/fresh_env.lua")

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

--- A fresh environment with the picker shown, chat quiet, and BeginPreview counted.
local function shown(opts)
    local NS, m = freshEnv(opts)
    NS.Helpers.SkinPicker = function() return { spy = true } end
    rawset(m.DEFAULT_CHAT_FRAME, "AddMessage", function() end)
    local n = { begin = 0, last = nil }
    local begin = NS.Presets.BeginPreview
    NS.Presets.BeginPreview = function(name, look)
        n.begin, n.last = n.begin + 1, name
        return begin(name, look)
    end
    local f = NS.MaybeShowPresetPicker()
    assertTrue(f ~= nil and f:IsShown(), "the picker shows")
    return NS, m, f, n
end

local function drain(m)
    local frames = 0
    while m.__fireTimers() > 0 do
        frames = frames + 1
        assert(frames < 500, "something re-arms for ever")
    end
    return frames
end

test("picker loading: a pick shows the loading state until the preview has landed", function()
    local NS, m, f = shown()
    f.dd.onSelect("advanced")
    assertTrue(NS.Presets.IsPreviewing(), "the pick previews at once")
    -- red under: no loading state (the window claims a finished preview while it is still building)
    assertTrue(f.loading ~= nil and f.loading:IsShown(), "the status row shows the loading state")
    drain(m)
    assertFalse(f.loading:IsShown(), "gone once every container is applied and dressed")
    assertTrue(f.status:IsShown(), "the preview line shows")
end)

test("picker loading: Apply while the preview lands keeps it, and the containers still finish", function()
    -- The untouched first-run seed: Apply keeps without a confirm.
    local NS, m, f = shown({ simple = true })
    f.dd.onSelect("advanced")
    assertTrue(f.loading:IsShown())
    f.apply:__fire("OnClick")
    assertFalse(NS.Presets.IsPreviewing(), "kept")
    assertFalse(f:IsShown(), "the window closed")
    drain(m)
    assertEqual(#NS.Database.GetContainers(), NS.PresetData.Count("advanced"))
    for _, c in ipairs(NS.Database.GetContainers()) do
        local inst = NS.ContainerManager.instances[c.id]
        assertTrue(inst ~= nil and inst.engine ~= nil, "container " .. c.id .. " was applied")
    end
end)

test("picker loading: picks faster than the debounce fold into one trailing preview of the last", function()
    local NS, m, f, n = shown()
    f.dd.onSelect("intermediate")
    assertEqual(n.begin, 1, "the first pick previews at once")
    f.dd.onSelect("healer")
    f.dd.onSelect("advanced")
    -- red under: every pick previewed (3 BeginPreview calls)
    assertEqual(n.begin, 1, "the quick picks wait")
    assertEqual(f.dd.value or f.dd.__value or "advanced", "advanced")
    drain(m)
    assertEqual(n.begin, 2, "one trailing preview")
    assertEqual(n.last, "advanced", "of the last pick")
    assertEqual(#NS.Database.GetContainers(), NS.PresetData.Count("advanced"))
end)

test("picker loading: a pick after the debounce window previews at once", function()
    local _, m, f, n = shown()
    f.dd.onSelect("intermediate")
    drain(m)
    m.__now = m.__now + 1
    f.dd.onSelect("healer")
    assertEqual(n.begin, 2, "no wait once the window has passed")
    drain(m)
end)

test("picker loading: closing the window drops a pending pick", function()
    local NS, m, f, n = shown()
    f.dd.onSelect("intermediate")
    f.dd.onSelect("healer")
    f.notNow:__fire("OnClick")
    drain(m)
    assertEqual(n.begin, 1, "the pending pick never previewed")
    assertFalse(NS.Presets.IsPreviewing())
end)

--- A clock the timers follow: C_Timer.NewTimer handles fire once their delay has passed on
--- `m.__now` (the mock's queue fires whatever is armed, whenever asked).
local function clocked(m)
    local armed = {}
    local real = m.C_Timer.NewTimer
    m.C_Timer.NewTimer = function(delay, fn)
        local t = real(delay, function() end)
        local a = { at = m.__now + delay, fn = fn }
        local stop = t.Cancel
        t.Cancel = function(...) a.off = true; return stop(...) end
        armed[#armed + 1] = a
        return t
    end
    return function(dt)
        m.__now = m.__now + dt
        for _, a in ipairs(armed) do
            if not a.done and not a.off and a.at <= m.__now then
                a.done = true
                a.fn()
            end
        end
    end, function() m.C_Timer.NewTimer = real end
end

for _, gap in ipairs({ 0.1, 0.25 }) do
    test("picker loading: four picks " .. gap .. " s apart build the first and the last only", function()
        local _, m, f, n = shown()
        local advance, restore = clocked(m)
        drain(m)
        advance(1)
        for i, name in ipairs({ "simple", "intermediate", "healer", "advanced" }) do
            if i > 1 then advance(gap) end
            f.dd.onSelect(name)
        end
        advance(1)
        restore()
        drain(m)
        -- red under: the window measured from the last preview, so a pick past it previewed at once
        assertEqual(n.begin, 2, "the first pick, then one trailing preview")
        assertEqual(n.last, "advanced", "of the last pick")
    end)
end
