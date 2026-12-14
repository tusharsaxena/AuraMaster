-- tests/test_framepicker.lua — modules/FramePicker.lua: pointing at a frame on screen to attach a
-- container to it. The picker is LibKa0s-Widgets' FramePick since the v1.132.0 re-vendor (LK-FP); these
-- cases drive the library's overlay (W.__framePick.overlay) through this addon's adapter, so they pin
-- what a player sees here: the named-ancestor walk that skips this addon's frames, the outline in
-- `am.pick` and the label in this addon's words, and every way a pick ends.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local fresh = dofile("tests/fresh_env.lua")
local BS = dofile("tests/border_strips.lua")

--- A frame another addon would have created, planted under a global name.
local function plant(mocks, name, parent)
    local f = mocks.__stubFrame()
    f.GetName = function() return name end
    f.IsForbidden = function() return false end
    f.GetParent = function() return parent end
    if name then mocks.__globals[name] = f end
    return f
end

--- Start a pick in a fresh environment, and hand back the overlay and the outline it built. The
--- label is a font string of the overlay's, which the kit hands back as the overlay itself, so its
--- text and point are recorded on the overlay.
local function picking(opts)
    opts = opts or {}
    local NS, mocks = fresh()
    local made = {}
    local real = mocks.CreateFrame
    mocks.CreateFrame = function(...)
        local f = real(...)
        made[#made + 1] = f
        if opts.textures then BS.recorderTextures(f) end
        return f
    end
    local state = { picked = nil, canceled = 0 }
    NS.FramePicker.Start(function(name) state.picked = name end, function() state.canceled = state.canceled + 1 end)
    mocks.CreateFrame = real
    local overlay = mocks.LibStub("LibKa0s-Widgets-1.0").__framePick.overlay
    for _, f in ipairs(made) do
        if f.__parent == overlay then state.outline = f end
    end
    local log = { text = {}, points = {}, propagate = {}, covers = {} }
    --- Append one entry to one of the logs above.
    local function push(list, v)
        local n = #list
        list[n + 1] = v
    end
    rawset(overlay, "SetText", function(_, s) push(log.text, s) end)
    rawset(overlay, "SetPoint", function(_, ...) push(log.points, { ... }) end)
    rawset(overlay, "SetPropagateKeyboardInput", function(_, v) push(log.propagate, v) end)
    rawset(state.outline, "SetAllPoints", function(_, target)
        if opts.refuse then error("Anchoring disallowed") end
        log.covers[#log.covers + 1] = target
    end)
    state.overlay, state.log = overlay, log
    if opts.armed ~= false then overlay:__fire("OnUpdate") end   -- both buttons up: armed
    return NS, mocks, state
end

-- ── the walk ──────────────────────────────────────────────────────────────────────────────────

test("picker: the screen and the world are never a target, and the walk ends there", function()
    local NS, mocks = fresh()
    local screen = plant(mocks, "UIParent")
    local world = plant(mocks, "WorldFrame")
    -- red under: an empty REJECT list (a container attached to UIParent is just a screen container)
    assertNil(NS.FramePicker.NamedAncestor(plant(mocks, nil, screen)), "a child of the screen")
    assertNil(NS.FramePicker.NamedAncestor(world), "the world frame")
    assertNil(NS.FramePicker.NamedAncestor(nil), "nothing under the cursor")
end)

test("picker: the walk climbs past one of this addon's own frames to a named frame above it", function()
    local NS, mocks = fresh()
    local bar = plant(mocks, "SomeAddonBar")
    local ours = plant(mocks, "AuraMasterAnchor3", bar)
    local f, name = NS.FramePicker.NamedAncestor(ours)
    -- red under: the walk ending at the first own frame instead of skipping it
    assertTrue(f == bar)
    assertEqual(name, "SomeAddonBar")
end)

test("picker: the walk gives up after thirty-two unnamed frames", function()
    local NS, mocks = fresh()
    local top = plant(mocks, "FarAway")
    local f = top
    for _ = 1, 40 do f = plant(mocks, nil, f) end
    -- red under: the walk without its hop limit (a looping parent chain would never end)
    assertNil(NS.FramePicker.NamedAncestor(f))
    local near = top
    for _ = 1, 5 do near = plant(mocks, nil, near) end
    assertTrue(NS.FramePicker.NamedAncestor(near) == top, "a short chain still reaches it")
end)

-- ── tracking ──────────────────────────────────────────────────────────────────────────────────

test("picker: hovering a named frame outlines it and names it beside the cursor", function()
    local NS, mocks, s = picking()
    local target = plant(mocks, "TargetFrame")
    mocks.__foci = { plant(mocks, nil, target) }
    s.overlay:__fire("OnUpdate")
    -- red under: onUpdate outlining the unnamed frame under the cursor instead of its named ancestor
    assertTrue(s.log.covers[1] == target, "the outline covers the named frame")
    assertTrue(s.outline:IsShown())
    local text = s.log.text[#s.log.text]
    assertEqual(text:sub(1, #"TargetFrame\n"), "TargetFrame\n", text)
    assertTrue(text:find(NS.L["Left-click to attach, right-click to cancel"], 1, true) ~= nil, text)
    local p = s.log.points[#s.log.points]
    -- red under: the label placed without dividing the cursor by the UI scale, or without its offset
    assertEqual(p[1], "BOTTOMLEFT"); assertTrue(p[2] == mocks.UIParent); assertEqual(p[3], "BOTTOMLEFT")
    assertEqual(p[4], 100 + 16); assertEqual(p[5], 100 + 16)
    assertEqual(s.picked, nil, "hovering picks nothing")
end)

test("picker: the label follows the cursor at the UI's scale", function()
    local _, mocks, s = picking()
    mocks.UIParent.GetEffectiveScale = function() return 2 end
    s.overlay:__fire("OnUpdate")
    local p = s.log.points[#s.log.points]
    -- red under: the label placed at raw cursor coordinates
    assertEqual(p[4], 100 / 2 + 16); assertEqual(p[5], 100 / 2 + 16)
end)

test("picker: over nothing named the outline hides and the label says what to do", function()
    local NS, mocks, s = picking()
    mocks.__foci = { plant(mocks, "TargetFrame") }
    s.overlay:__fire("OnUpdate")
    mocks.__foci = {}
    s.overlay:__fire("OnUpdate")
    -- red under: the outline left on the last frame when the cursor moves off it
    assertFalse(s.outline:IsShown())
    assertEqual(s.log.text[#s.log.text], "|cffaaaaaa" .. NS.L["Point at a named frame. Right-click to cancel."] .. "|r")
end)

test("picker: a frame the outline may not anchor to hides the outline instead of raising", function()
    local _, mocks, s = picking({ refuse = true })
    mocks.__foci = { plant(mocks, "RestrictedFrame") }
    local ok, err = pcall(s.overlay.__fire, s.overlay, "OnUpdate")
    -- red under: SetAllPoints called unguarded (an error every frame, for as long as the cursor stays)
    assertTrue(ok, tostring(err))
    assertFalse(s.outline:IsShown())
end)

test("picker: the outline over a frame of secret size draws strips and never raises", function()
    local _, mocks, s = picking({ textures = true })
    local o = s.outline
    -- red under: a BackdropTemplate outline (2px WHITE8X8 edge, SetBackdropBorderColor 0.2,0.8,1,1)
    assertNil(o.backdropInfo, "no backdrop")
    assertTrue(o.__template:find("BackdropTemplate,", 1, true) == nil, o.__template)
    assertFalse(o:IsShown(), "built hidden")
    -- Covering a frame whose size reads secret (an aura container, a laid-out button) makes the
    -- outline's own size secret; the client then runs its OnSizeChanged.
    local target = plant(mocks, "SomeAddonAuraFrame")
    mocks.__layOut(target)
    mocks.__layOut(o)
    mocks.__foci = { target }
    local ok, err = pcall(s.overlay.__fire, s.overlay, "OnUpdate")
    assertTrue(ok, tostring(err))
    assertTrue(o:IsShown(), "it outlines the frame")
    -- The library's four strips (W.__framePick.strips: top, bottom, left, right), 2px, in this
    -- addon's `am.pick` (0.2, 0.8, 1), not the library's `sem.info` default (0.3, 0.8, 1).
    local strips = mocks.LibStub("LibKa0s-Widgets-1.0").__framePick.strips
    assertEqual(#strips, 4, "four strips")
    for i, strip in ipairs(strips) do
        -- red under: FramePick started without `edge = "am.pick"`
        assertEqual(strip:__joined("SetColorTexture"), "0.2,0.8,1,1", "strip " .. i .. " color")
    end
    assertEqual(strips[1]:__last("SetHeight")[1], 2, "top thickness")
    assertEqual(strips[3]:__last("SetWidth")[1], 2, "left thickness")
    -- red under: BackdropTemplate's size script (Backdrop.lua:226 on the secret size)
    assertNil(o:GetScript("OnSizeChanged"), "no size script on the outline")
    local fired, ferr = pcall(o.__fire, o, "OnSizeChanged")
    assertTrue(fired, tostring(ferr))
end)

test("picker: the outline carries the template that lets it outline an aura container", function()
    local _, _, s = picking()
    -- red under: a plain BackdropTemplate outline (anchoring to another addon's aura container raises)
    assertTrue(s.outline.__template:find("DisableUntrustedLayoutScriptsTemplate", 1, true) ~= nil, s.outline.__template)
end)

-- ── how a pick ends ───────────────────────────────────────────────────────────────────────────

test("picker: a right-click cancels, and nothing is picked", function()
    local NS, mocks, s = picking()
    mocks.__foci = { plant(mocks, "TargetFrame") }
    mocks.__mouseDown.RightButton = true
    s.overlay:__fire("OnUpdate")
    -- red under: onUpdate never reading the right button
    assertEqual(s.canceled, 1)
    assertNil(s.picked)
    assertFalse(NS.FramePicker.IsActive())
end)

test("picker: a left-click over nothing named keeps the pick going", function()
    local NS, mocks, s = picking()
    mocks.__foci = {}
    mocks.__mouseDown.LeftButton = true
    s.overlay:__fire("OnUpdate")
    -- red under: onUpdate picking on any left-click, named frame or not
    assertNil(s.picked)
    assertEqual(s.canceled, 0)
    assertTrue(NS.FramePicker.IsActive())
end)

test("picker: Escape keeps its key from the game for that press only, and cancels", function()
    local NS, mocks, s = picking()
    s.overlay:__fire("OnKeyDown", "ESCAPE")
    assertEqual(s.canceled, 1)
    assertFalse(NS.FramePicker.IsActive())
    -- red under: Escape propagating (it would also open the game menu)
    assertEqual(s.log.propagate[1], false)
    mocks.__fireTimers()
    -- red under: propagation left off after the pick (every key afterwards is swallowed)
    assertEqual(s.log.propagate[#s.log.propagate], true)
end)

test("picker: any other key passes through and the pick continues", function()
    local NS, _, s = picking()
    s.overlay:__fire("OnKeyDown", "W")
    -- red under: OnKeyDown canceling on any key
    assertEqual(s.canceled, 0)
    assertTrue(NS.FramePicker.IsActive())
    assertEqual(#s.log.propagate, 0, "the key reached the game")
end)

test("picker: a new pick waits for the buttons to be released again before it can pick", function()
    local NS, mocks, s = picking()
    mocks.__foci = { plant(mocks, "TargetFrame") }
    mocks.__mouseDown.LeftButton = true
    s.overlay:__fire("OnUpdate")
    assertEqual(s.picked, "TargetFrame")
    local second
    NS.FramePicker.Start(function(name) second = name end, function() end)
    s.overlay:__fire("OnUpdate")   -- the same left button is still held
    -- red under: Start without resetting `armed` (the click that started it picks the frame behind it)
    assertNil(second)
    assertTrue(NS.FramePicker.IsActive())
end)

-- ── the one pick flow ─────────────────────────────────────────────────────────────────────────

test("framepicker: PickFor refuses in combat, refuses with no container, and makes exactly the two attach writes", function()
    -- red under: PickFor absent
    local NS, mocks = fresh()
    --- Append `v` to `list`.
    local function push(list, v)
        local n = #list
        list[n + 1] = v
    end
    local lines = {}
    rawset(mocks.DEFAULT_CHAT_FRAME, "AddMessage", function(_, msg) push(lines, tostring(msg)) end)
    local writes = {}
    local realSet = NS.SetByPath
    NS.SetByPath = function(path, value, id)
        push(writes, { path, value, id })
        return realSet(path, value, id)
    end
    local done, canceled = {}, 0
    local function onDone(c, name) push(done, { c, name }) end
    local function onCancel() canceled = canceled + 1 end

    mocks.__lockdown = true
    assertFalse(NS.FramePicker.PickFor(onDone, onCancel), "combat: answers false")
    assertFalse(NS.FramePicker.IsActive(), "combat: nothing started")
    assertEqual(#lines, 1, "combat: one line")
    assertTrue(lines[1]:find("|cff808080cannot pick a frame during combat", 1, true) ~= nil, lines[1])
    mocks.__lockdown = false

    NS.State.SetActiveContainer(2)
    local c, id = NS.ActiveContainer()
    assertTrue(NS.FramePicker.PickFor(onDone, onCancel), "a container and no combat: answers true")
    assertTrue(NS.FramePicker.IsActive())
    NS.State.SetActiveContainer(3)   -- the selection moves while the player is picking
    local target = plant(mocks, "FocusFrame")
    mocks.__foci = { target }
    local overlay = mocks.LibStub("LibKa0s-Widgets-1.0").__framePick.overlay
    overlay:__fire("OnUpdate")       -- arms
    mocks.__mouseDown.LeftButton = true
    overlay:__fire("OnUpdate")
    assertEqual(#writes, 2, "exactly two writes")
    assertEqual(writes[1][1], "container.attach.frame")
    assertEqual(writes[1][2], "FocusFrame")
    assertEqual(writes[1][3], id)
    assertEqual(writes[2][1], "container.attach.mode")
    assertEqual(writes[2][2], "frame")
    assertEqual(writes[2][3], id)
    assertEqual(#done, 1)
    assertEqual(done[1][1], c)
    assertEqual(done[1][2], "FocusFrame")
    assertEqual(canceled, 0)
    mocks.__mouseDown.LeftButton = false

    for _, row in ipairs(NS.Database.GetContainers()) do NS.ContainerManager.Delete(row.id) end
    for k in pairs(lines) do lines[k] = nil end
    assertFalse(NS.FramePicker.PickFor(onDone, onCancel), "no container: answers false")
    assertFalse(NS.FramePicker.IsActive())
    assertEqual(#lines, 1)
    assertTrue(lines[1]:find(NS.L["No containers yet — /am new creates one"], 1, true) ~= nil, lines[1])
    assertEqual(#writes, 2, "no further writes")
end)

test("framepicker: the stand-down stops only this addon's pick, never another addon's on the shared picker", function()
    -- LibKa0s-Widgets' FramePick is one overlay shared by every Ka0s addon on the newest minor, so
    -- FP.Stop and FP.IsActive answer for this addon's pick alone.
    local NS, mocks, s = picking()
    local W = mocks.LibStub("LibKa0s-Widgets-1.0")
    assertTrue(NS.FramePicker.IsActive(), "this addon's pick")
    local other = { canceled = 0 }
    W.FramePick({ owner = "OtherAddon", onPick = function() end,
        onCancel = function() other.canceled = other.canceled + 1 end })
    assertEqual(s.canceled, 1, "the other addon's start cancels this addon's pick")
    -- red under: FP.IsActive answering W.FramePickActive() for any owner
    assertFalse(NS.FramePicker.IsActive(), "the pick in progress is not this addon's")
    NS.FramePicker.Stop()   -- this addon stands down
    -- red under: FP.Stop calling W.FramePickStop() whoever's pick it is
    assertTrue(W.FramePickActive(), "the other addon's pick goes on")
    assertEqual(other.canceled, 0)
    W.FramePickStop()
    -- This addon's own pick still stops on its stand-down.
    NS.FramePicker.Start(function() end, function() end)
    assertTrue(NS.FramePicker.IsActive())
    NS.FramePicker.Stop()
    assertFalse(W.FramePickActive(), "this addon's pick stopped")
    assertFalse(NS.FramePicker.IsActive())
end)
