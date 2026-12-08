-- tests/test_anchors_place.lua - where the drag strip and the test-mode strip are DRAWN, resolved to
-- rectangles against the container's anchor (PS-AM, LibKa0s#120). The strip's placement and width
-- are the library's since PS-AM (`spec.place`, WidgetsDragHandle minor 18, WidgetsDragPlace minor 1;
-- the width stated as `place.width` since WidgetsDragPlace minor 3, LibKa0s#131):
-- centered on the edge the auras grow away from, `DRAG_HANDLE.GAP` out, as wide as
-- `max(width, Measure())`, the test strip docked beyond it (`dock = "anchor"`). The extent is
-- this addon's (modules/Anchors.lua, placeExtent): the block's span from its start corner, pushed out
-- past a shown name label, so the order still reads strip, label, block.
--
-- The CHARACTERIZATION cases were written before the adoption and pass on both sides of it: a strip
-- capped at its block's span covers exactly that span from the start corner, one gap past the block
-- (or past the label row), above it growing down and below it growing up. They assert the resolved
-- rectangle, not the calls, so the host SetPoint the library replaced and the library's own anchor
-- both answer them. The NEW-BEHAVIOR cases pin what the adoption changes: a strip wider than its
-- block is centered on it (it ran on along the growth before), the test strip stacks beyond the drag
-- strip and takes its slot while locked, and a stack that would leave the screen flips with the clamp
-- following it.

local T = _G.AM_TEST
local test, assertEqual, assertTrue =
    T.test, T.assertEqual, T.assertTrue
local fresh = dofile("tests/fresh_env.lua")

local PX = 6            -- what one character measures in the stand-in measurer
local AX, AY = 500, 500 -- where the anchor's BOTTOMLEFT is, in the resolver

-- ── a resolver: points and sizes recorded per frame, solved to a rectangle ──────────────────────

local FX = { LEFT = 0, RIGHT = 1, [""] = 0.5 }
local FY = { BOTTOM = 0, TOP = 1, [""] = 0.5 }

local function frac(point)
    if point == "CENTER" then return 0.5, 0.5 end
    local v = point:match("^TOP") or point:match("^BOTTOM") or ""
    return FX[point:sub(#v + 1)], FY[v]
end

--- Record `f`'s points and size (and arm its geometry, so the library's guarded measure reads the
--- width it was given, as the client's GetWidth does).
local function record(f, w, h)
    f.__pts, f.__w, f.__h = {}, w, h
    rawset(f, "ClearAllPoints", function(self) self.__pts = {} end)
    rawset(f, "SetPoint", function(self, p, rel, rp, x, y)
        table.insert(self.__pts, { p, rel, rp or p, x or 0, y or 0 })
    end)
    rawset(f, "SetAllPoints", function(self, rel)
        self.__pts = { { "BOTTOMLEFT", rel, "BOTTOMLEFT", 0, 0 }, { "TOPRIGHT", rel, "TOPRIGHT", 0, 0 } }
    end)
    rawset(f, "SetWidth", function(self, v) self.__w = v; self:__setGeom(v, self.__h or 0) end)
    rawset(f, "SetHeight", function(self, v) self.__h = v; self:__setGeom(self.__w or 0, v) end)
    rawset(f, "SetSize", function(self, a, b) self.__w, self.__h = a, b; self:__setGeom(a, b) end)
    return f
end

--- One axis from its constraints { fraction, position }: two distinct fractions fix both edges,
--- one fixes an edge given the size.
local function solve(list, size)
    for i = 1, #list do
        for j = i + 1, #list do
            if list[i][1] ~= list[j][1] then
                local s = (list[j][2] - list[i][2]) / (list[j][1] - list[i][1])
                local lo = list[i][2] - list[i][1] * s
                return lo, lo + s
            end
        end
    end
    local c = assert(list[1], "an unplaced frame")
    local lo = c[2] - c[1] * (size or 0)
    return lo, lo + (size or 0)
end

--- `f`'s rectangle { l, b, r, t }, the anchor's fixed at AX, AY and `aw` x `ah`.
local function rectOf(f, env)
    if f == env.anchor then return { l = AX, b = AY, r = AX + env.aw, t = AY + env.ah } end
    local hx, vy = {}, {}
    for _, pt in ipairs(assert(f.__pts, "a frame the resolver does not record")) do
        local rel = rectOf(pt[2], env)
        local rfx, rfy = frac(pt[3])
        local ffx, ffy = frac(pt[1])
        hx[#hx + 1] = { ffx, rel.l + rfx * (rel.r - rel.l) + pt[4] }
        vy[#vy + 1] = { ffy, rel.b + rfy * (rel.t - rel.b) + pt[5] }
    end
    local l, r = solve(hx, f.__w)
    local b, t = solve(vy, f.__h)
    return { l = l, b = b, r = r, t = t }
end

--- Every label measures PX per character it draws, its color escapes removed.
local function measurePerChar(mocks)
    mocks.LibStub("LibKa0s-Widgets-1.0").__DragHandleMeasurer = function()
        local text = ""
        return {
            SetText = function(_, s) text = s end,
            GetStringWidth = function()
                return #(tostring(text):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) * PX
            end,
        }
    end
end

--- Container `id` unlocked, its strip and every frame built from here recorded, placed once.
--- @return table env  { anchor, aw, ah, inst, cfg, H }
local function placed(NS, mocks, id, name)
    measurePerChar(mocks)
    local inst = NS.ContainerManager.instances[id]
    local cfg = NS.Database.FindContainer(id)
    cfg.name = name or cfg.name
    local H = mocks.LibStub("LibKa0s-Widgets-1.0").DRAG_HANDLE.HEIGHT
    record(inst.handle, nil, H)
    if inst.stripExtent then record(inst.stripExtent) end
    local real = mocks.CreateFrame
    mocks.CreateFrame = function(...) return record(real(...)) end
    NS.SetByPath("locked", false)
    mocks.__fireTimers()
    NS.Anchors.UpdateHandle(inst, true)
    mocks.CreateFrame = real
    local aw, ah = NS.Style.ElementSize(cfg)
    return { anchor = inst.anchor, aw = aw, ah = ah, inst = inst, cfg = cfg, H = H }
end

local LONG = "Target Defensive (All) and a long tail"

-- ── characterization: written before PS-AM, green on both sides of it ────────────────────────

test("place: a capped strip covers its bar exactly, one gap above it growing down", function()
    local NS, mocks = fresh()
    local env = placed(NS, mocks, 1, LONG)
    local r = rectOf(env.inst.handle, env)
    assertEqual(env.cfg.style, "bars")
    assertEqual(r.l, AX, "from the start corner")
    assertEqual(r.r, AX + env.aw, "to the bar's far end")
    assertEqual(r.b, AY + env.ah + 2, "one gap above the block")
    assertEqual(r.t, AY + env.ah + 2 + env.H)
end)

test("place: a shown name label pushes the strip out one row: strip, label, block", function()
    local NS, mocks = fresh()
    NS.Database.FindContainer(1).label.show = true
    NS.ContainerManager.RequestApply()
    local env = placed(NS, mocks, 1, LONG)
    assertTrue(env.inst.labelShown, "the label shows")
    local r = rectOf(env.inst.handle, env)
    assertEqual(r.l, AX); assertEqual(r.r, AX + env.aw)
    assertEqual(r.b, AY + env.ah + 2 + env.H + 2, "past the label's row")
end)

test("place: growing up, the capped strip sits one gap under the block", function()
    local NS, mocks = fresh()
    NS.Database.FindContainer(1).layout.growV = "up"
    local env = placed(NS, mocks, 1, LONG)
    local r = rectOf(env.inst.handle, env)
    assertEqual(r.l, AX); assertEqual(r.r, AX + env.aw)
    assertEqual(r.t, AY - 2, "one gap under the block")
    assertEqual(r.b, AY - 2 - env.H)
end)

test("place: growing left, the capped strip still covers its bar from the start corner", function()
    local NS, mocks = fresh()
    NS.Database.FindContainer(1).layout.growH = "left"
    local env = placed(NS, mocks, 1, LONG)
    local r = rectOf(env.inst.handle, env)
    assertEqual(r.r, AX + env.aw, "the bar's right edge, where it starts")
    assertEqual(r.l, AX, "to its left end")
end)

-- ── the new behavior (PS-AM) ─────────────────────────────────────────────────────────────────

test("place: BuildHandle hands the library a place spec, extent and grow, with no onDrop and no snap", function()
    local NS, mocks = fresh()
    local inst = NS.ContainerManager.instances[1]
    local W = mocks.LibStub("LibKa0s-Widgets-1.0")
    local real, spec = W.DragHandle, nil
    W.DragHandle = function(parent, s) spec = s; return real(parent, s) end
    local h = NS.Anchors.BuildHandle(inst)
    W.DragHandle = real
    -- red under: a strip built with no place spec (this addon's own SetPoint and width code)
    assertTrue(type(spec.place) == "table", "a place spec")
    assertEqual(spec.place.onDrop, nil, "no free drop: Snap.Drop keeps saving the point")
    assertEqual(spec.place.snap, nil, "no library snap: the nine container points stay this addon's")
    assertTrue(type(spec.onDragStop) == "function", "the host's drop is still the drag stop")
    assertEqual(spec.place.grow(), "DOWN", "the auras grow down: the strip on top")
    NS.Database.FindContainer(1).layout.growV = "up"
    assertEqual(spec.place.grow(), "UP", "growing up: under the block")
    NS.Anchors.UpdateHandle(inst, true)
    assertTrue(spec.place.extent() == inst.stripExtent, "the extent placeExtent made")
    assertTrue(type(h.Place) == "function" and type(h.Side) == "function", "the library places it")
    -- the three strip marks stay (AF-STRIP-AT): the help, the settings and the close mark
    assertTrue(h.help ~= nil and h.settings ~= nil and h.close ~= nil, "?, gear and X")
end)

test("place: a strip wider than its element is centered on it, half its overhang past each end", function()
    local NS, mocks = fresh()
    local env = placed(NS, mocks, 2, LONG)
    local r = rectOf(env.inst.handle, env)
    local natural = #LONG * PX + 2 + env.inst.handle:Reserve() * 2
    assertEqual(env.cfg.style, "icons")
    assertEqual(r.r - r.l, natural, "its natural width: the name and the marks")
    -- red under: the strip from the start corner, running on along the growth (r.l == AX)
    assertEqual(r.l + r.r, 2 * AX + env.aw, "centered on the icon")
    assertEqual(env.inst.stripOverhang, natural - env.aw, "the overhang a side follower clears")
end)

test("place: in test mode the test strip takes the hidden drag strip's slot locked, and stacks beyond it unlocked", function()
    local NS, mocks = fresh()
    measurePerChar(mocks)
    local inst = NS.ContainerManager.instances[1]
    local cfg = NS.Database.FindContainer(1)
    cfg.name = LONG
    local H = mocks.LibStub("LibKa0s-Widgets-1.0").DRAG_HANDLE.HEIGHT
    record(inst.handle, nil, H)
    local real = mocks.CreateFrame
    mocks.CreateFrame = function(...) return record(real(...)) end
    NS.Preview.SetTestMode(true)
    mocks.__fireTimers()
    local aw, ah = NS.Style.ElementSize(cfg)
    local env = { anchor = inst.anchor, aw = aw, ah = ah }
    local ts = rectOf(inst.testStrip, env)
    -- red under: the hud dock on the block with a clear frame (two points spanning the block)
    assertEqual(ts.b, AY + ah + 2, "locked: GAP above the block, in the drag strip's slot")
    assertEqual(ts.l, AX); assertEqual(ts.r, AX + aw, "as wide as the drag strip, the block's span")
    NS.SetByPath("locked", false)
    mocks.__fireTimers()
    mocks.CreateFrame = real
    local hr = rectOf(inst.handle, env)
    ts = rectOf(inst.testStrip, env)
    assertEqual(hr.b, AY + ah + 2, "unlocked: the drag strip GAP above the block")
    assertEqual(ts.b, hr.t + 2, "and the test strip GAP beyond it")
    assertEqual(ts.l, hr.l); assertEqual(ts.r, hr.r)
end)

test("place: a stack that would leave the screen's top flips under the block, and the clamp follows it", function()
    local NS, mocks = fresh()
    local env = placed(NS, mocks, 1, LONG)
    local inst = env.inst
    local insets
    rawset(inst.anchor, "SetClampRectInsets", function(_, l, r, t, b) insets = { l, r, t, b } end)
    inst.clampInsets = nil
    local ui = mocks.UIParent
    local saved = { rawget(ui, "GetTop"), rawget(ui, "GetEffectiveScale") }
    rawset(ui, "GetTop", function() return 1080 end)
    rawset(ui, "GetEffectiveScale", function() return 1 end)
    rawset(inst.stripExtent, "GetTop", function() return 1075 end)
    rawset(inst.stripExtent, "GetEffectiveScale", function() return 1 end)
    NS.Anchors.UpdateHandle(inst, true)
    rawset(ui, "GetTop", saved[1]); rawset(ui, "GetEffectiveScale", saved[2])
    -- red under: a clamp that always reaches over the before side (the strip is no longer there)
    assertTrue(inst.handle:IsFlipped(), "flipped: the strip would have left the screen")
    assertEqual(inst.handle:Side(), "BOTTOM")
    local r = rectOf(inst.handle, env)
    assertEqual(r.t, AY - 2, "GAP under the block")
    assertEqual(insets[3], 0, "the clamp no longer reaches up")
    -- the stacking constant holds for a flipped strip too: one furniture row, the strip and its gap
    assertEqual(insets[4], -NS.Anchors.STRIP_ROW, "it reaches down by one strip row")
end)

test("place: a drop places the strip again through the library and re-clamps the anchor", function()
    local NS, mocks = fresh()
    local env = placed(NS, mocks, 1, LONG)
    local inst = env.inst
    local places, clamps = 0, 0
    local place = inst.handle.Place
    rawset(inst.handle, "Place", function(h) places = places + 1; return place(h) end)
    rawset(inst.anchor, "SetClampRectInsets", function() clamps = clamps + 1 end)
    inst.clampInsets = nil
    inst.dragging = true
    NS.Anchors.Snap.Drop(inst)
    -- red under: a drop that leaves the strip where the library last put it (a move fires no script)
    assertEqual(places, 1, "placed once more")
    assertEqual(clamps, 1, "and the clamp set to match")
end)

-- ── the width on secret geometry (PS-AM review, findings 1 and 2) ────────────────────────────
--
-- A container attached to another container's engine frame, or to a frame whose geometry reads
-- secret, answers its rect as secret, and so does every frame built under its anchor
-- (docs/midnight-quirks.md; tests/wow_mock.lua's __layOut). Every engine width read there is secret,
-- so the place spec states the width from configuration: `place.width` answers the span placeExtent
-- set (WidgetsDragPlace minor 3, LibKa0s#131). The library floors the strip's ApplyWidth at it and
-- sizes the docked test strip to the width it gave the strip, so neither width is read back from the
-- engine: the strip spans its block, the test strip is drawn as wide as the strip, never at zero, and
-- the extent carries no GetWidth override of its own.

--- The last width `f` was given, recorded through its own SetWidth (the library's shadow kept).
local function lastWidth(f)
    local box, prev = {}, f.SetWidth
    rawset(f, "SetWidth", function(self, v) box.w = v; return prev(self, v) end)
    return box
end

--- Container `id` on a laid-out (secret) anchor, its drag strip rebuilt under it, the bar `width`
--- wide and every label measuring `measure`.
local function secretContainer(NS, mocks, id, width, measure)
    mocks.LibStub("LibKa0s-Widgets-1.0").__DragHandleMeasurer = function()
        return { SetText = function() end, GetStringWidth = function() return measure end }
    end
    local inst = NS.ContainerManager.instances[id]
    local cfg = NS.Database.FindContainer(id)
    cfg.bars.width = width
    mocks.__layOut(inst.anchor)
    inst.handle = NS.Anchors.BuildHandle(inst)
    return inst, cfg
end

test("place: on a secret anchor the drag strip spans its bar through place.width", function()
    local NS, mocks = fresh()
    local inst, cfg = secretContainer(NS, mocks, 1, 300, 40)
    assertEqual(cfg.style, "bars")
    local w = lastWidth(inst.handle)
    NS.Anchors.UpdateHandle(inst, true)
    assertTrue(inst.handle.__secretRect and inst.stripExtent.__secretRect, "both read secret")
    -- red under: the extent's width read back from the engine (secret, so the label's natural 156)
    assertEqual(w.w, 300, "the bar's span, as with plain geometry")
    assertEqual(inst.stripExtent.span, 300, "the span the place spec's width answers")
    -- and again on a show, which the library places through its own OnShow
    inst.handle:Hide(); inst.handle:Show()
    assertEqual(w.w, 300, "a show re-fits to the same span")
end)

test("place: on a secret anchor the test strip is drawn as wide as its block, never at zero", function()
    local NS, mocks = fresh()
    local inst = secretContainer(NS, mocks, 1, 300, 40)
    local real = mocks.CreateFrame
    local box = {}
    mocks.CreateFrame = function(...)
        local f = real(...)
        if select(3, ...) == inst.anchor then
            local prev = f.SetWidth
            rawset(f, "SetWidth", function(self, v) box[self] = v; return prev(self, v) end)
        end
        return f
    end
    NS.Preview.SetTestMode(true)
    mocks.__fireTimers()
    mocks.CreateFrame = real
    local ts = inst.testStrip
    assertTrue(ts and ts:IsShown(), "test mode: the strip is up")
    assertTrue(ts.__secretRect, "its own size reads secret")
    -- red under: both reads secret, so the library never sizes it and it draws zero wide
    assertEqual(box[ts], NS.Anchors.RowSpan(NS.Database.FindContainer(1)), "locked: the block's span")
    NS.SetByPath("locked", false)
    mocks.__fireTimers()
    assertEqual(box[ts], 300, "unlocked, beyond the drag strip: still the span")
end)

test("place: the strip extent carries no GetWidth override, so it answers the engine's read", function()
    local NS, mocks = fresh()
    local inst = secretContainer(NS, mocks, 1, 300, 40)
    NS.Anchors.UpdateHandle(inst, true)
    assertTrue(inst.stripExtent ~= nil, "the extent is made on the first placement")
    -- The mock's laid-out frames answer GetWidth through a rawset reader, so the override shows as
    -- the read's answer: the engine's (secret), not the span a host function hands back.
    -- red under: the PS-AM override (extentWidth), which place.width retires
    assertTrue(inst.stripExtent:GetWidth() == mocks.__SECRET, "the engine's read, not the span")
end)

test("place: on a secret anchor a one-icon container's test strip matches its overhanging drag strip", function()
    -- The one limit docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md left open: a bar narrower than
    -- its label overhangs it, and the test strip docked beyond it took the extent's span, not the
    -- drag strip's width, because the handle's own width read secret.
    local NS, mocks = fresh()
    local inst = secretContainer(NS, mocks, 1, 30, 200)
    local real = mocks.CreateFrame
    local box = {}
    mocks.CreateFrame = function(...)
        local f = real(...)
        if select(3, ...) == inst.anchor then
            local prev = f.SetWidth
            rawset(f, "SetWidth", function(self, v) box[self] = v; return prev(self, v) end)
        end
        return f
    end
    local w = lastWidth(inst.handle)
    NS.Preview.SetTestMode(true)
    NS.SetByPath("locked", false)
    mocks.__fireTimers()
    mocks.CreateFrame = real
    local ts = inst.testStrip
    assertTrue(ts and ts:IsShown(), "test mode: the strip is up")
    assertTrue(w.w ~= nil and w.w > 30, "the drag strip overhangs its 30-wide bar")
    -- red under: the extent's span (30) for the test strip
    assertEqual(box[ts], w.w, "the test strip takes the drag strip's width")
end)
