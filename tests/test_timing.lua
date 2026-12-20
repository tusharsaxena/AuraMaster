-- tests/test_timing.lua — the in-game open timers (performance-§13, *Measured in game*; LibKa0s
-- DebugLogTiming 1; the perf run's baseline step 4, PL-R-AuraMaster review). The preset picker's
-- open, a preset pick, test mode on, FULL and off, and a preset Apply each write one [TIMING] line
-- through NS.OpenTimer, so `/am debug` reads the in-client cost the headless figures understate;
-- the long-frame watch is wanted from setup, and `/am diagnostics` carries a `timing` section.

local T = _G.AM_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local fresh = dofile("tests/fresh_env.lua")

--- A fresh environment whose timers are recorded: every label and kind NS.OpenTimer opened, and
--- every one that was closed.
local function recorded()
    local NS, mocks = fresh()
    rawset(mocks.DEFAULT_CHAT_FRAME, "AddMessage", function() end)
    local D = NS.DebugLog
    local seen = {}
    local real = D.OpenTimer
    D.OpenTimer = function(self, label, kind)
        local t = real(self, label, kind)
        local rec = { label = label, kind = kind }
        seen[#seen + 1] = rec
        local done = t.Done
        t.Done = function(...) rec.done = true; return done(...) end
        return t
    end
    return NS, mocks, seen
end

local function find(seen, label)
    for _, r in ipairs(seen) do
        if r.label == label then return r end
    end
end

test("timing: NS.OpenTimer judges a label's first time as an open, later ones as transitions", function()
    local NS, _, seen = recorded()
    NS.OpenTimer("Probe"):Done()
    NS.OpenTimer("Probe"):Done()
    NS.OpenTimer("Probe pick", "transition"):Done()
    assertEqual(seen[1].kind, "open")
    assertEqual(seen[2].kind, "transition")
    assertEqual(seen[3].kind, "transition")
end)

test("timing: the picker's open and a pick each write a timing line", function()
    local NS, mocks, seen = recorded()
    NS.ShowPresetPicker()
    local open = find(seen, "Preset picker")
    -- red under: no timer on the picker's open
    assertTrue(open ~= nil and open.done, "the picker's open is timed")
    NS.PresetPicker.frame.dd.onSelect("intermediate")
    local pick = find(seen, "Preset pick")
    assertTrue(pick ~= nil and pick.done, "a pick's preview is timed")
    assertEqual(pick.kind, "transition")
    NS.HidePresetPicker()
    while mocks.__fireTimers() > 0 do end
end)

test("timing: test mode on, FULL and off, and a preset Apply each write a timing line", function()
    local NS, mocks, seen = recorded()
    NS.Preview.SetTestMode(true, "test")
    NS.Preview.SetTestMode(true, "test", true)
    NS.Preview.SetTestMode(false, "test")
    for _, label in ipairs({ "Test mode on", "Test mode full", "Test mode off" }) do
        local r = find(seen, label)
        assertTrue(r ~= nil and r.done, label .. " is timed")
        assertEqual(r.kind, "transition")
    end
    assert(NS.Presets.Apply("simple", "bars", "replace"))
    local apply = find(seen, "Preset apply")
    assertTrue(apply ~= nil and apply.done, "an Apply is timed")
    while mocks.__fireTimers() > 0 do end
end)

test("timing: a test-mode call that switches nothing writes no line", function()
    local NS, _, seen = recorded()
    NS.Preview.SetTestMode(false, "test")
    assertEqual(#seen, 0)
end)

test("timing: the long-frame watch is wanted and the diagnostics report carries a timing section", function()
    local NS = recorded()
    local D = NS.DebugLog
    D:SetEnabled(true)
    assertTrue(D:__longFrameWatcher() ~= nil, "the watch's frame exists once logging is on")
    local names = {}
    for _, s in ipairs(NS.Diagnostics.Sections()) do names[s[1]] = s[2] end
    assertTrue(names.timing == D.TimingSection, "the report's timing section is the library's")
    D:SetEnabled(false)
end)
