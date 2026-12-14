-- tests/test_skin_surfaces.lua — the unlock furniture follows the skin (AM-02; skinning-§1, §7).
--
-- AuraMaster has no window of its own; what it draws outside the HUD is the unlock furniture: the
-- drag strip's own edge (the host painter's, which the widget never repaints), its label's markup
-- (an attached container's gray name, the TEST tag), the strip and close-mark tooltip lines, the
-- unlocked outline, the drag-to-attach mark and the frame picker. Each reads its
-- color from the skin when it paints, and each is repainted by an OnLooksChanged listener when the
-- skin changes, except the frame picker, which is LibKa0s-Widgets' and paints at each pick's start. Ka0s Default's pixels are pinned by the suites that own each surface
-- (tests/test_anchors_*.lua, tests/test_container.lua, tests/test_framepicker.lua,
-- tests/test_preview.lua); this suite switches to another skin and proves each one moved to it.

local T = _G.AM_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local fresh = dofile("tests/fresh_env.lua")
local BS = dofile("tests/border_strips.lua")
local HR = dofile("tests/handle_recorder.lua")

local function joined(r, g, b, a) return table.concat({ r, g, b, a }, ",") end

--- A fresh environment with two shown screen containers, each strip rebuilt under the recorder,
--- and `switch()`: a skin switch after which each token in `tokens` answers a color no skin draws.
---
--- WHY A SENTINEL. Several furniture tokens (sem.warn, chart.crosshair, ...) hold the same value in
--- every registered skin, so a real switch alone could not tell a surface that follows from one that
--- never did. `switch` lays a distinct color over each named token in this owner's facade (every
--- surface reads NS.Skin.Color or NS.SkinEscape, which reads it, at paint time) and then switches to
--- another registered skin, which fires the OnLooksChanged listeners. Ka0s Default's real pixels are
--- the owning suites' to pin.
local function env(tokens)
    local NS, mocks = fresh()
    while #NS.Database.GetContainers() < 2 do NS.ContainerManager.Create({}) end
    mocks.__fireTimers()
    for _, c in ipairs(NS.Database.GetContainers()) do
        c.enabled, c.attach.mode = true, "screen"
        local inst = NS.ContainerManager.instances[c.id]
        inst.anchor:Show()
        HR.recordedHandle(mocks, NS, inst):Show()
    end
    local other
    for _, def in ipairs(mocks.LibStub("LibKa0s-Skin-1.0"):Skins()) do
        if def.key ~= "ka0s" then other = other or def.key end
    end
    local function switch()
        local color, sentinel = NS.Skin.Color, {}
        for i, name in ipairs(tokens) do sentinel[name] = { 0.04 * i, 0.5, 0.25, 0.75 } end
        rawset(NS.Skin, "Color", function(name)
            local c = sentinel[name]
            if c then return c[1], c[2], c[3], c[4] end
            return color(name)
        end)
        NS.ApplySkinChoice("ka0s", other)
        return color
    end
    return NS, mocks, switch
end

--- How `strip`'s own four edge strips were last painted, "size r,g,b,a" (tests/drag_helpers.lua).
local function stripEdge(strip)
    local s = BS.strips(strip)
    if #s ~= 4 then return #s .. " strips" end
    local seen = {}
    for i, setter in ipairs({ "SetHeight", "SetHeight", "SetWidth", "SetWidth" }) do
        local last = s[i]:__last(setter)
        seen[i] = (last and last[1] or "?") .. " " .. (s[i]:__joined("SetColorTexture") or "?")
    end
    for i = 2, 4 do
        if seen[i] ~= seen[1] then return table.concat(seen, " | ") end
    end
    return seen[1]
end

test("skin surfaces: a skin switch repaints each strip's own edge in the new skin's handle.edge", function()
    local NS, _, switch = env({ "handle.edge" })
    local strip = NS.ContainerManager.instances[1].handle
    local built = "1 " .. joined(NS.Skin.Color("handle.edge"))
    assertEqual(stripEdge(strip), built, "built: Ka0s Default's gold")
    local real = switch()
    -- From LibKa0s v1.108.0 (WidgetsDragHandle minor 16, SD-LK-97.5) the widget calls this addon's
    -- `spec.edge` painter again on a switch with the new skin's `handle.edge`, after Anchors.Reskin's
    -- own repaint, so the strip ends on the skin's real token rather than the facade's sentinel.
    -- red under: neither the library nor Anchors.Reskin repainting the host edge (the built gold stays)
    local switched = "1 " .. joined(real("handle.edge"))
    assertTrue(switched ~= built, "the probe skin's edge differs from Ka0s Default's: " .. switched)
    assertEqual(stripEdge(strip), switched, "switched: the new skin's edge")
end)

test("skin surfaces: the strip label's attached gray and TEST tag are the new skin's", function()
    local NS, mocks, switch = env({ "am.attachedName", "sem.warn" })
    local inst = NS.ContainerManager.instances[2]
    local labels = {}
    local set = inst.handle.SetLabel
    rawset(inst.handle, "SetLabel", function(self, text)
        labels[#labels + 1] = text
        return set(self, text)
    end)
    NS.SetByPath("container.attach.container", 1, 2)
    NS.SetByPath("container.attach.mode", "container", 2)
    NS.Preview.SetTestMode(true)
    mocks.__fireTimers()
    switch()
    local text = labels[#labels]
    -- red under: handleParts reading C.ATTACHED_NAME_COLOR / C.TEST_TAG_COLOR, or no relabel on the switch
    assertTrue(text:find(NS.SkinEscape("am.attachedName"), 1, true) == 1, "the attached gray: " .. text)
    assertTrue(text:find(NS.SkinEscape("sem.warn") .. NS.L["TEST"], 1, true) ~= nil, "the TEST tag: " .. text)
    NS.Preview.SetTestMode(false)
end)

test("skin surfaces: the strip and close-mark tooltips draw the skin's gtip colors on each hover", function()
    local NS, mocks = env({})
    local lib = mocks.LibStub("LibKa0s-Widgets-1.0")
    local build, specs = lib.DragHandle, {}
    lib.DragHandle = function(parent, s)
        specs[#specs + 1] = s
        return build(parent, s)
    end
    local inst = NS.ContainerManager.instances[1]
    NS.Anchors.BuildHandle(inst)
    lib.DragHandle = build
    local spec = specs[#specs]
    -- The title and the how-to line are the widget's title and body bands, which take gtip.title
    -- and gtip.value themselves since LibKa0s v1.81.0 (WidgetsDragHandle minor 7, LK-08). red under:
    -- the host still coloring them itself (tokenLine), a copy of what the band already draws.
    assertTrue(type(spec.tooltip.title) ~= "table", "the strip title takes its band's color")
    assertTrue(type(spec.tooltip.body[1]) ~= "table", "the how-to line takes its band's color")
    assertTrue(type(spec.closeTooltip.title) ~= "table", "the close-mark title takes its band's color")
    assertTrue(type(spec.closeTooltip.body[1]) ~= "table", "the close-mark line takes its band's color")
    -- The attached line is gold inside the white body band: the one color of its own that stays.
    assertTrue(type(spec.tooltip.body[2]) == "table", "the attached line keeps a color of its own")
    NS.SetByPath("container.attach.mode", "container", inst.id)
    local drawn = {}
    local function add(_, s, r, g, b) drawn[#drawn + 1] = { s, joined(r, g, b) } end
    rawset(mocks.GameTooltip, "SetText", add)
    rawset(mocks.GameTooltip, "AddLine", add)
    rawset(mocks.GameTooltip, "SetOwner", function() drawn = {} end)
    local function want(name)
        local r, g, b = NS.Skin.Color(name)
        return joined(r, g, b)
    end
    -- Every skin, so one whose gtip colors are not the widget's literal gold and white tells a band
    -- that follows the skin from one that never did.
    for _, def in ipairs(mocks.LibStub("LibKa0s-Skin-1.0"):Skins()) do
        local skin = def.key
        NS.ApplySkinChoice("ka0s", skin)
        inst.handle:__fire("OnEnter")
        -- red under: a band drawing the widget's literal gold and white, or a line in another token
        assertEqual(#drawn, 3, skin .. ": the strip's title, how-to and attached lines")
        assertEqual(drawn[1][2], want("gtip.title"), skin .. ": the strip title")
        assertEqual(drawn[2][2], want("gtip.value"), skin .. ": the how-to line")
        assertEqual(drawn[3][2], want("gtip.title"), skin .. ": the attached line")
        inst.handle.close:__fire("OnEnter")
        assertEqual(drawn[1][2], want("gtip.title"), skin .. ": the close-mark title")
        assertEqual(drawn[2][2], want("gtip.value"), skin .. ": the close-mark line")
    end
end)

test("skin surfaces: the unlocked outline is repainted in the new skin's guide color", function()
    local NS, mocks, switch = env({ "chart.crosshair" })
    local inst = NS.ContainerManager.instances[1]
    local real = mocks.CreateFrame
    mocks.CreateFrame = function(...)
        local f = real(...)
        if select(3, ...) == inst.anchor then BS.recorderTextures(f) end
        return f
    end
    NS.SetByPath("locked", false)
    mocks.CreateFrame = real
    mocks.__fireTimers()
    local o = inst.outline
    assertTrue(o ~= nil, "unlocked: the outline is built")
    switch()
    -- red under: the outline drawn once in the literal white at OUTLINE_ALPHA and never repainted
    BS.assertSolid(o, 1, joined(NS.Skin.Color("chart.crosshair")), "switched: the outline")
    NS.SetByPath("locked", true)
end)

test("skin surfaces: the drag-to-attach mark's colors are the skin's, refreshed in place on a switch", function()
    local NS, _, switch = env({ "am.attach", "am.detach" })
    local COLOR = NS.Anchors.Snap.COLOR
    local attach, detach = COLOR.attach, COLOR.detach
    switch()
    -- the same tables, so the highlight's identity check still skips a repaint within one state
    assertTrue(COLOR.attach == attach and COLOR.detach == detach, "refreshed in place")
    -- red under: Snap reading C.SNAP_COLOR / C.DETACH_COLOR, or no refresh on the switch
    assertEqual(joined(attach.r, attach.g, attach.b, attach.a), joined(NS.Skin.Color("am.attach")), "attach")
    assertEqual(joined(detach.r, detach.g, detach.b, detach.a), joined(NS.Skin.Color("am.detach")), "detach")
end)

test("skin surfaces: the frame picker paints its outline, name and hint from this addon's skin at each start", function()
    -- The picker is LibKa0s-Widgets' FramePick (LK-FP): it reads this owner's skin when a pick starts,
    -- not on a switch, so the switch comes first. It reads the skin library's tokens, not this
    -- addon's facade, so the expected colors are the skin's own (no sentinel).
    local NS, mocks, switch = env({})
    switch()
    local made = {}
    local real = mocks.CreateFrame
    mocks.CreateFrame = function(...)
        local f = real(...)
        made[#made + 1] = f
        BS.recorderTextures(f)
        return f
    end
    local W = mocks.LibStub("LibKa0s-Widgets-1.0")
    local Skin = mocks.LibStub("LibKa0s-Skin-1.0")
    local function token(name)
        local c = Skin:Token("AuraMaster", name)
        return joined(c[1], c[2], c[3], c[4] or 1)
    end
    -- The overlay is built at the first start, so the text and color recorders go on after it and
    -- a second start paints again under them.
    NS.FramePicker.Start(function() end, function() end)
    mocks.CreateFrame = real
    local P = W.__framePick
    local overlay = P.overlay
    local colors = {}
    rawset(overlay, "SetTextColor", function(_, r, g, b, a) colors[#colors + 1] = joined(r, g, b, a) end)
    local texts = {}
    rawset(overlay, "SetText", function(_, s) texts[#texts + 1] = s end)
    NS.FramePicker.Start(function() end, function() end)
    -- red under: FramePick started without `owner = "AuraMaster"` or `edge = "am.pick"`
    assertEqual(#P.strips, 4, "four strips")
    for i, s in ipairs(P.strips) do
        assertEqual(s:__joined("SetColorTexture"), token("am.pick"), "strip " .. i .. ": this skin's am.pick")
    end
    assertEqual(colors[#colors], token("text.accent"), "the frame name in this skin's text.accent")
    overlay:__fire("OnUpdate")
    overlay:__fire("OnUpdate")
    local c = Skin:Token("AuraMaster", "cover.text")
    local hex = ("|cff%02x%02x%02x"):format(math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5),
        math.floor(c[3] * 255 + 0.5))
    assertTrue(texts[#texts]:find(hex .. NS.L["Point at a named frame. Right-click to cancel."], 1, true) == 1,
        "the hint, in this skin's cover.text and this addon's words: " .. tostring(texts[#texts]))
    overlay:__fire("OnKeyDown", "ESCAPE")
end)
