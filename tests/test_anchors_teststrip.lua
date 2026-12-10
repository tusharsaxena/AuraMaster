-- tests/test_anchors_teststrip.lua - the test-mode strip on each container (AD-88-AM, LibKa0s#88;
-- WowAddonStandards v2.110.0, preview-mode's *Where the strip sits*). While test mode fills a
-- container with placeholder auras, LibKa0s-Widgets-1.0's amber mode strip docks on the container's
-- drag strip (`dock = "anchor"`, Widgets minor 31, PS-AM, LibKa0s#120): beyond it, as wide as it,
-- in its slot while it is hidden (locked), so outside the name label and the placeholder block, and
-- the library places it. A container whose top edge another joins carries none (modules/Anchors.lua,
-- WHICH CONTAINERS), and the seam does not move (SS-3, tests/test_anchors_strip.lua).

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse
local fresh = dofile("tests/fresh_env.lua")
local ROW = 20   -- one furniture row: the strip's 18 and its 2 px gap (Anchors.STRIP_ROW)

--- Every container grows `growV`, one aura wide, so a chain is one column.
local function flow(NS, growV)
    for id = 1, 4 do
        local L = NS.Database.FindContainer(id).layout
        L.axis, L.perLine, L.growH, L.growV = "vertical", 0, "right", growV
    end
end

--- Container `id` joined to container `to` on its after side, straight into the store.
local function join(NS, id, to)
    local c = NS.Database.FindContainer(id)
    c.attach.mode, c.attach.container, c.attach.x, c.attach.y = "container", to, 0, 0
    c.attach.childPoint, c.attach.relPoint = nil, nil
end

local function inst(NS, id) return NS.ContainerManager.instances[id] end

--- Test mode on, the timers run: every container previews.
local function testMode(NS, mocks, on)
    NS.Preview.SetTestMode(on ~= false)
    mocks.__fireTimers()
end

--- The points the library gives the strip when it places it again, as "POINT target|other REL x y".
local function points(strip, relTo)
    local out = {}
    local set = strip.SetPoint
    rawset(strip, "SetPoint", function(self, p, rel, rp, x, y)
        out[#out + 1] = table.concat({ tostring(p), rel == relTo and "target" or "other", tostring(rp),
            tostring(x), tostring(y) }, " ")
        return set(self, p, rel, rp, x, y)
    end)
    strip:Place()
    rawset(strip, "SetPoint", nil)
    if strip.SetPoint ~= set then rawset(strip, "SetPoint", set) end
    return out
end

test("test strip: a locked test mode docks the library's amber strip on each root's placeholder block", function()
    local NS, mocks = fresh()
    -- The paint recorder, so the strip's font string keeps its text (tests/_kit/mock_paint.lua).
    local restore = dofile("tests/_kit/mock_paint.lua")(mocks)
    flow(NS, "down")
    testMode(NS, mocks)
    for id = 1, 4 do
        local i = inst(NS, id)
        if i and i.previewShown then
            local s = i.testStrip
            -- red under: no strip at all (the containers were unmarked, anti-pattern #97)
            assertTrue(s ~= nil, "container " .. id .. " carries a strip")
            assertTrue(s:IsShown(), "shown while it previews")
            assertEqual(s.kind, "test", "the amber flavor: no simulator here")
            assertTrue(type(s.Place) == "function" and type(s.IsFlipped) == "function", "docked by the library")
            -- PS-AM re-pin: docked on the drag strip (it was `dock = "hud"` on the preview block)
            assertEqual(s.__dock.dock, "anchor", "docked on the drag strip")
            assertTrue(s.__dock.handle == i.handle, "this container's own")
            assertTrue(s:IsIgnoringParentAlpha(), "a faded container still reads as a test")
            assertEqual(s.text:GetText(), NS.L["Test mode - /am test ends it."])
            local pts = points(s, i.stripExtent)
            assertEqual(#pts, 1, "one point: the library sets its width to the drag strip's")
            -- locked, the drag strip is hidden and the test strip takes its slot, GAP out
            assertEqual(pts[1], "BOTTOM target TOP 0 2", "on the extent's top edge, in the drag strip's slot")
        end
    end
    restore()
end)

test("test strip: test mode off hides it, and a container never previewed builds none", function()
    local NS, mocks = fresh()
    for id = 1, 4 do
        assertTrue(inst(NS, id) == nil or inst(NS, id).testStrip == nil, "no strip before a test mode")
    end
    testMode(NS, mocks)
    local i = inst(NS, 1)
    assertTrue(i.testStrip:IsShown())
    testMode(NS, mocks, false)
    -- red under: the strip left up over live auras
    assertFalse(i.testStrip:IsShown(), "hidden with the placeholders")
    assertFalse(i.testStripShown)
end)

test("test strip: growing down, an after follower carries none and the chain's root carries it", function()
    local NS, mocks = fresh()
    flow(NS, "down")
    join(NS, 2, 1)
    NS.ContainerManager.RequestApply()
    testMode(NS, mocks)
    assertTrue(NS.Anchors.CarriesTestStrip(inst(NS, 1)), "the root, on the chain's top")
    -- red under: a strip on the seam, over the parent's last row (D-14's complaint)
    assertFalse(NS.Anchors.CarriesTestStrip(inst(NS, 2)), "its top edge is its parent's seam")
    assertTrue(inst(NS, 1).testStrip:IsShown())
    assertFalse(inst(NS, 2).testStrip ~= nil and inst(NS, 2).testStrip:IsShown(), "no strip shown on the follower")
end)

-- AuraMaster#29: growing up, the strip sits BELOW the block (its drag strip's slot, the before side),
-- so the chain's root at the bottom carries it, and an after follower above, whose before side is
-- its parent's seam, carries none. Before #29 the top follower carried it and its strip drew on the
-- seam, under the next container's first row (the presets' side stacks, which grow up).
test("test strip: growing up, the chain's root carries it below the block and an after follower carries none", function()
    local NS, mocks = fresh()
    flow(NS, "up")
    join(NS, 2, 1)
    NS.ContainerManager.RequestApply()
    testMode(NS, mocks)
    assertTrue(NS.Anchors.CarriesTestStrip(inst(NS, 1)), "the root: nothing joins its bottom edge")
    -- red under: the follower's strip on the seam, over the root's top row (AuraMaster#29)
    assertFalse(NS.Anchors.CarriesTestStrip(inst(NS, 2)), "its bottom edge is its parent's seam")
    local root = inst(NS, 1)
    assertTrue(root.testStrip ~= nil and root.testStrip:IsShown(), "the root's strip shows")
    assertFalse(inst(NS, 2).testStrip ~= nil and inst(NS, 2).testStrip:IsShown(), "no strip shown on the follower")
    assertEqual(points(root.testStrip, root.stripExtent)[1], "TOP target BOTTOM 0 -2",
        "on the extent's bottom edge, the side the auras start from")
    NS.Database.FindContainer(2).enabled = false
    assertTrue(NS.Anchors.CarriesTestStrip(inst(NS, 1)), "a disabled follower changes nothing for the root")
end)

--- The point container `i`'s strip extent is placed at by one PlaceStrips pass.
local function extentPoint(NS, i)
    local at
    rawset(i.stripExtent, "SetPoint", function(_, ...) at = { ... } end)
    NS.Anchors.PlaceStrips(i)
    rawset(i.stripExtent, "SetPoint", nil)
    return at
end

-- PS-AM re-pin: the strip stacks beyond whatever the library stacks on the extent's edge (the drag
-- strip while it shows), and the extent itself sits past a shown label (modules/Anchors.lua,
-- placeExtent); the hud dock's `clear` frame is gone.
test("test strip: it stacks beyond the drag strip unlocked and beyond the name label locked", function()
    local NS, mocks = fresh()
    flow(NS, "down")
    NS.Database.FindContainer(1).label.show = true
    NS.ContainerManager.RequestApply()
    testMode(NS, mocks)
    local i = inst(NS, 1)
    -- red under: the strip docked with no clear frame, over the label
    assertEqual(extentPoint(NS, i)[5], ROW, "locked: the extent reaches past the label")
    assertEqual(points(i.testStrip, i.stripExtent)[1], "BOTTOM target TOP 0 2", "and the strip sits GAP past it")
    NS.SetByPath("locked", false)
    mocks.__fireTimers()
    assertEqual(points(i.testStrip, i.stripExtent)[1], "BOTTOM target TOP 0 " .. (2 + ROW),
        "unlocked: beyond the drag strip, outside the label")
    NS.Database.FindContainer(1).label.show = false
    NS.SetByPath("locked", true)
    mocks.__fireTimers()
    assertEqual(extentPoint(NS, i)[5], 0, "locked with no label: the extent on the block")
end)

test("test strip: a pass that moves nothing re-places it and docks nothing", function()
    local NS, mocks = fresh()
    testMode(NS, mocks)
    local i = inst(NS, 1)
    local docks, places = 0, 0
    local W = mocks.LibStub("LibKa0s-Widgets-1.0")
    local dock = W.DockTestStrip
    W.DockTestStrip = function(...) docks = docks + 1; return dock(...) end
    -- PS-AM re-pin: the stack is placed through the drag strip, which places every strip docked on it
    local place = i.handle.Place
    rawset(i.handle, "Place", function(h) places = places + 1; return place(h) end)
    i:ApplyVisibility()
    W.DockTestStrip = dock
    -- red under: a re-dock (a spec table) on every visibility pass
    assertEqual(docks, 0, "no re-dock")
    assertEqual(places, 1, "placed again, as a move needs")
end)

test("test strip: the drop of a drag places it again, and a parked container hides it", function()
    local NS, mocks = fresh()
    testMode(NS, mocks)
    local i = inst(NS, 1)
    local places = 0
    local place = i.handle.Place
    rawset(i.handle, "Place", function(h) places = places + 1; return place(h) end)
    i.dragging = true
    NS.Anchors.Snap.Drop(i)
    -- red under: the flip never read again after a move, which fires no script
    assertEqual(places, 1, "re-placed after the drop")
    i:Park()
    assertFalse(i.testStrip:IsShown(), "parked: hidden")
    assertFalse(i.testStripShown)
end)

-- A block anchored to secret geometry (a container on a frame that holds an aura engine) answers its
-- edges as secret numbers, even out of combat. AD-88-AM hid the strip there, because the hud dock's
-- reads let a secret through to arithmetic. PS-AM retires that guard: the anchor dock reads every
-- edge through its guarded measure (WidgetsDragPlace minor 1: a read under pcall, a secret or refused
-- value answering nil, read as "no flip"). A strip the library could not size would draw zero wide,
-- so the WIDTH is pinned too (PS-AM review, finding 2): the drag strip's own width reads refused here,
-- and the strip takes the place spec's `width`, the block's span from configuration
-- (modules/Anchors.lua, placeExtent; WidgetsDragPlace minor 3, LibKa0s#131). The harness cannot make a number raise, so the edges raise
-- outright, as a refused read does, and a secret sentinel stands for the rest.
-- tests/test_anchors_place.lua runs the same through tests/wow_mock.lua's __layOut.
local SECRET = 41.5

test("test strip: a block whose edges read secret still carries its strip, unflipped, as wide as its block", function()
    local NS, mocks = fresh()
    mocks.issecretvalue = function(v) return v == SECRET end
    testMode(NS, mocks)
    local i = inst(NS, 1)
    assertTrue(i.testStrip:IsShown(), "plain edges: the strip is up")
    local refused = function() error("attempt to perform arithmetic on a secret number value") end
    rawset(i.stripExtent, "GetTop", refused)
    rawset(i.stripExtent, "GetBottom", refused)
    rawset(i.handle, "GetWidth", function() return SECRET end)
    rawset(i.previewExtent, "GetTop", function() return SECRET end)
    local width
    local setWidth = i.testStrip.SetWidth
    rawset(i.testStrip, "SetWidth", function(self, v) width = v; return setWidth(self, v) end)
    -- red under: an unguarded read of the extent's edges (the hud dock's raise in the client)
    local ok, err = pcall(i.ApplyVisibility, i)
    assertTrue(ok, tostring(err))
    assertTrue(i.testStrip:IsShown(), "the strip still marks the test")
    assertTrue(i.testStripShown)
    assertFalse(i.testStrip:IsFlipped(), "an unreadable edge means no flip")
    -- red under: the extent's width read back from the engine (no width at all: a strip drawn zero wide)
    assertEqual(width, i.stripExtent.span, "the block's span, from configuration")
    assertTrue((width or 0) > 0, "a strip the player can see")
end)

-- ── the TEST badge when LibKa0s is absent (TS-2 of docs/test-sim/2026-12-09) ────────────────────
--
-- Without LibKa0s-Widgets-1.0 there is no strip, yet `/am test` still runs through the slash stub and
-- the placeholders draw. preview-mode: in a load with no Widgets library the header word, or a badge,
-- remains the marker (anti-pattern #97). The host's badge is that marker, and only then.

--- Every container drawing placeholders in `NS2`, at least one, or the case proves nothing.
local function previewingIn(NS2)
    local out = {}
    for _, i in pairs(NS2.ContainerManager.instances) do
        if i.previewShown then out[#out + 1] = i end
    end
    assertTrue(#out > 0, "some container previews")
    return out
end

test("test strip: with LibKa0s absent, test mode marks each previewing root with a TEST badge, gone when it ends", function()
    local saved = rawget(_G, "AuraMasterDB")
    local NS2, mocks2 = dofile("tests/degraded_env.lua")()
    local restore = dofile("tests/_kit/mock_paint.lua")(mocks2)
    rawset(_G, "AuraMasterDB", nil)
    NS2.addon:OnInitialize()
    NS2.addon:OnEnable()
    mocks2.__fireTimers()
    NS2.Preview.SetTestMode(true)
    mocks2.__fireTimers()
    local marked = 0
    for _, i in ipairs(previewingIn(NS2)) do
        local where = "container " .. tostring(i.id)
        assertTrue(i.testStrip == nil, where .. ": no library, no strip")
        if NS2.Anchors.CarriesTestStrip(i) then
            marked = marked + 1
            local b = i.testBadge
            -- red under: no badge in the library-absent branch (buildTestStrip's `return nil` left
            -- the placeholders unmarked)
            assertTrue(b ~= nil and b:IsShown(), where .. ": a TEST badge is shown")
            assertTrue((b.text:GetText() or ""):find(NS2.L["TEST"], 1, true) ~= nil, where .. ": it reads TEST")
            assertTrue(b:IsIgnoringParentAlpha(), where .. ": a faded container still reads as a test")
        end
    end
    assertTrue(marked > 0, "some previewing container is a root that carries the marker")
    NS2.Preview.SetTestMode(false)
    mocks2.__fireTimers()
    for _, i in pairs(NS2.ContainerManager.instances) do
        -- red under: a badge left up once the mode ends
        assertFalse(i.testBadge ~= nil and i.testBadge:IsShown(), "container " .. tostring(i.id) .. ": hidden again")
    end
    restore()
    rawset(_G, "AuraMasterDB", saved)
end)

test("test strip: with the library present no badge is built, the strip is the marker", function()
    local NS, mocks = fresh()
    testMode(NS, mocks)
    local seen = 0
    for _, i in pairs(NS.ContainerManager.instances) do
        if i.previewShown and i.testStripShown then
            seen = seen + 1
            -- red under: the badge built beside the strip (two markers for one mode, anti-pattern #118)
            assertTrue(i.testBadge == nil, "container " .. tostring(i.id) .. " builds no badge")
        end
    end
    assertTrue(seen > 0, "some container carries the strip")
end)
