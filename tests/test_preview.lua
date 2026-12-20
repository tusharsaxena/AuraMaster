-- tests/test_preview.lua — modules/Preview.lua: the placeholder auras shown in test mode. How many
-- are drawn and where, the pool that keeps them, and when they are dressed again.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local NS = T.NS
local R = dofile("tests/region_recorder.lua")
local fresh = dofile("tests/fresh_env.lua")
local D = NS.CONTAINER_TEMPLATE

local function cfg(over, ns)
    ns = ns or NS
    return dofile("tests/own_look.lua")(ns.Database.Merge(ns.Database.DeepCopy(ns.CONTAINER_TEMPLATE), over or {}))
end

--- A container as Preview.Show sees one: its settings, its anchor, and a factory that counts the
--- placeholder frames it builds (Preview keeps a factory it is handed).
local function container(c)
    local k = { anchor = R(), built = 0, frames = {} }
    k.Cfg = function() return c end
    k.previewFactory = function()
        k.built = k.built + 1
        local f = R()
        k.frames[#k.frames + 1] = f
        return f
    end
    return k
end

local function active(k)
    local _, n = NS.Pool.Counts(k.previewPools.bars)
    return n
end

test("preview: every placeholder aura is drawn, each where Preview.Offset puts it against the anchor", function()
    local c = cfg({ style = "bars", layout = { axis = "vertical", spacing = 3 } })
    local k = container(c)
    NS.Preview.Show(k)
    local count = #NS.Constants.PREVIEW_AURAS.HELPFUL
    assertEqual(active(k), count)
    for i = 1, count do
        local f = k.previewPools.bars.active[i]
        local p = f:__last("SetPoint")
        local point, x, y = NS.Preview.Offset(c, i)
        -- red under: Preview.Show placing every element at the anchor's corner
        assertEqual(p[1], point, "element " .. i)
        assertTrue(p[2] == k.anchor, "element " .. i .. " hangs from the anchor")
        assertEqual(p[3], point); assertEqual(p[4], x); assertEqual(p[5], y)
        assertTrue(f:IsShown(), "element " .. i .. " is shown")
        assertTrue(f.__am ~= nil, "element " .. i .. " is dressed")
    end
end)

test("preview: the per-group cap limits the placeholders", function()
    local k = container(cfg({ filter = { maxAuras = 2 } }))
    NS.Preview.Show(k)
    -- red under: Preview.Show ignoring filter.maxAuras
    assertEqual(active(k), 2, "capped")
    k = container(cfg({ filter = { maxAuras = 0 } }))
    NS.Preview.Show(k)
    assertEqual(active(k), #NS.Constants.PREVIEW_AURAS.HELPFUL, "0 means no cap")
end)

test("preview: a container showing only Weapon enchants previews one placeholder per enchant slot, and its extent agrees (feedback #6)", function()
    local enchantsOnly = { style = "bars", layout = { axis = "vertical", spacing = 3 },
        filter = { categories = NS.Categories.EnchantOnlyStates() } }
    local k = container(cfg(enchantsOnly))
    k.previewExtent = R()   -- Preview keeps an extent it is handed, so its size can be read
    NS.Preview.Show(k)
    -- red under: placeholderCount ignoring the plan (five buff placeholders for three weapon slots)
    assertEqual(active(k), 3, "main hand, off hand, ranged")
    local want = container(cfg(enchantsOnly))
    want.previewExtent = R()
    NS.Preview.Extent(want, 3)
    local got, expected = k.previewExtent:__last("SetSize"), want.previewExtent:__last("SetSize")
    -- red under: Preview.Extent sized for every placeholder aura rather than the slots drawn
    assertEqual(got[1], expected[1]); assertEqual(got[2], expected[2])
    k = container(cfg({ filter = { maxAuras = 2, categories = NS.Categories.EnchantOnlyStates() } }))
    NS.Preview.Show(k)
    assertEqual(active(k), 2, "the per-group cap still applies")
    k = container(cfg({ unit = "player", filter = { categories = { weaponEnchants = "show" } } }))
    NS.Preview.Show(k)
    assertEqual(active(k), #NS.Constants.PREVIEW_AURAS.HELPFUL, "a buff container that also has enchants keeps every placeholder")
end)

test("preview: a shown preview with nothing applied is left alone; an applied one is dressed again in the same frames", function()
    local k = container(cfg())
    NS.Preview.Show(k)
    local count = #NS.Constants.PREVIEW_AURAS.HELPFUL
    assertEqual(k.built, count)
    local first = k.frames[1]
    local sizes = first:__count("SetSize")
    NS.Preview.Show(k)
    assertEqual(first:__count("SetSize"), sizes, "not dressed again: nothing changed")
    k.previewDirty = true
    NS.Preview.Show(k)
    -- red under: Preview.Show building fresh frames on every dress (WoW never frees a frame)
    assertEqual(k.built, count, "the same frames, re-dressed")
    assertTrue(first:__count("SetSize") > sizes, "dressed again")
    assertFalse(k.previewDirty, "and marked clean")
end)

test("preview: a lower cap hides the extra placeholders rather than leaving them drawn", function()
    local c = cfg()
    local k = container(c)
    NS.Preview.Show(k)
    c.filter.maxAuras = 2
    k.previewDirty = true
    NS.Preview.Show(k)
    local free, used = NS.Pool.Counts(k.previewPools.bars)
    assertEqual(used, 2)
    assertEqual(free, #NS.Constants.PREVIEW_AURAS.HELPFUL - 2)
    -- red under: Preview.Show acquiring without releasing the last dress's elements first
    for _, f in ipairs(k.previewPools.bars.free) do assertFalse(f:IsShown(), "a released placeholder still draws") end
end)

test("preview: Hide releases every placeholder, and the next Show dresses them again", function()
    local k = container(cfg())
    NS.Preview.Show(k)
    NS.Preview.Hide(k)
    assertEqual(active(k), 0)
    for _, f in ipairs(k.frames) do assertFalse(f:IsShown(), "a hidden preview still draws") end
    local sizes = k.frames[1]:__count("SetSize")
    NS.Preview.Show(k)
    -- red under: Preview.Hide leaving previewShown set, so the next Show returns early
    assertEqual(active(k), #NS.Constants.PREVIEW_AURAS.HELPFUL)
    assertTrue(k.frames[1]:__count("SetSize") > sizes, "dressed again after being hidden")
    assertEqual(k.built, #NS.Constants.PREVIEW_AURAS.HELPFUL, "from the pool, not new frames")
end)

test("preview: a container whose settings are gone draws nothing and raises nothing", function()
    local k = container(nil)
    local ok, err = pcall(NS.Preview.Show, k)
    -- red under: Preview.Show without its missing-settings guard
    assertTrue(ok, tostring(err))
    assertEqual(k.built, 0)
    assertTrue(k.previewShown == nil)
    ok = pcall(NS.Preview.Hide, k)
    assertTrue(ok, "hiding a preview never shown")
end)

test("preview: placeholders paint with the container's class snapshot, as its real buttons do", function()
    local NS2 = fresh()
    local seen = {}
    local element = NS2.Style.Element
    NS2.Style.Element = function(f, c, engine, classColor)
        seen[#seen + 1] = classColor
        return element(f, c, engine, classColor)
    end
    local k = container(cfg(nil, NS2))
    k.classColor = { r = 0.1, g = 0.2, b = 0.3 }
    NS2.Preview.Show(k)
    NS2.Style.Element = element
    assertEqual(#seen, #NS2.Constants.PREVIEW_AURAS.HELPFUL)
    -- red under: Preview.Show dressing without container.classColor (a target container previews in the player's class)
    for i, cc in ipairs(seen) do assertTrue(cc == k.classColor, "element " .. i) end
end)


test("preview: a vertical layout wraps into a new column one element's width plus the line spacing across", function()
    local c = cfg({ style = "bars", bars = { width = 100, height = 10 },
        layout = { axis = "vertical", perLine = 2, spacing = 1, lineSpacing = 5, growH = "right", growV = "down" } })
    local _, x2, y2 = NS.Preview.Offset(c, 2)
    assertEqual(x2, 0); assertEqual(y2, -(10 + 1))
    local _, x3, y3 = NS.Preview.Offset(c, 3)
    -- red under: Offset stepping a vertical wrap by the element's height instead of its width
    assertEqual(x3, 100 + 5); assertEqual(y3, 0)
    c.layout.perLine = 0
    local _, x9, y9 = NS.Preview.Offset(c, 9)
    assertEqual(x9, 0, "perLine 0 never wraps")
    assertEqual(y9, -8 * (10 + 1))
end)

test("preview: a missing layout block grows down and right from the top left with no spacing", function()
    local c = cfg({ style = "icons" })
    c.layout = nil
    local point, x, y = NS.Preview.Offset(c, 2)
    -- red under: Offset indexing cfg.layout without its `or {}`
    assertEqual(point, "TOPLEFT")
    assertEqual(x, D.icons.width); assertEqual(y, 0)
end)

test("preview: switching Color by from dispel type back to static leaves no dispel tint on a placeholder (B-4)", function()
    local c = cfg({ style = "bars", bars = { colorMode = "dispel", useClassColorBar = false,
        barColor = { r = 0.9, g = 0.5, b = 0.1, a = 1 } } })
    local k = container(c)
    NS.Preview.Show(k)
    for _, f in ipairs(k.frames) do
        for key in pairs(f.__am) do f.__am[key] = R() end
    end
    local function fills()
        local out = {}
        for i, f in ipairs(k.previewPools.bars.active) do out[i] = f.__am.fill:__joined("SetVertexColor") end
        return out
    end
    k.previewDirty = true
    NS.Preview.Show(k)
    local m = NS.db.profile.dispelColors.Magic
    local magic = table.concat({ m.r, m.g, m.b, 1 }, ",")
    local own = table.concat({ NS.Style.Color(c.bars.barColor, false) }, ",")
    for i, got in ipairs(fills()) do
        local a = NS.Constants.PREVIEW_AURAS.HELPFUL[i]
        -- red under: every placeholder standing in with Magic (a live untyped buff keeps the bar color)
        assertEqual(got, a.dispel and magic or own, "dispel: placeholder " .. i .. " paints its own type's color")
    end
    c.bars.colorMode = "static"
    k.previewDirty = true
    NS.Preview.Show(k)
    -- red under: the dress painting the Magic stand-in whatever the colorMode
    for i, got in ipairs(fills()) do assertEqual(got, own, "static: placeholder " .. i .. " paints the bar color") end
end)

test("preview: a background colored by dispel type paints each placeholder's own type, its alpha on the region (feedback #7, item 4; TD-4)", function()
    local c = cfg({ style = "bars", bars = { bgColorMode = "dispel", useClassColorBg = false,
        bgColor = { r = 0, g = 0, b = 0, a = 0.5 } } })
    local k = container(c)
    NS.Preview.Show(k)
    for _, f in ipairs(k.frames) do
        for key in pairs(f.__am) do f.__am[key] = R() end
    end
    k.previewDirty = true
    NS.Preview.Show(k)
    local m = NS.db.profile.dispelColors.Magic
    for i, f in ipairs(k.previewPools.bars.active) do
        local want = NS.Constants.PREVIEW_AURAS.HELPFUL[i].dispel and { m.r, m.g, m.b, 1 } or { 0, 0, 0, 1 }
        -- red under: the preview painting the background its static color whatever its Color by
        assertEqual(f.__am.bg:__joined("SetVertexColor"), table.concat(want, ","), "placeholder " .. i)
        -- red under: the color's alpha dropped in dispel mode (it rides the region: item 4)
        assertEqual(f.__am.bg:__last("SetAlpha")[1], NS.CONTAINER_TEMPLATE.bars.bgAlpha * 0.5, "placeholder " .. i .. " alpha")
    end
end)

-- ── a style switch while previewing (C-4) ───────────────────────────────────────────────────────

--- Switch container `id`'s style while previewing and flush the apply, returning whether it raised.
local function switchStyle(NS2, mocks, id, style)
    NS2.SetByPath("container.style", style, id)
    return pcall(mocks.__fireTimers)
end

test("preview: switching a previewed container from bars to icons re-dresses without error", function()
    local NS2, mocks = fresh()
    NS2.Preview.SetTestMode(true)
    mocks.__fireTimers()
    local inst = NS2.ContainerManager.instances[1]       -- Player buffs, bars
    assertTrue(inst.previewShown)
    local ok, err = switchStyle(NS2, mocks, 1, "icons")
    -- red under: reusing a bars-built __am for icons (Style_Icons.lua 'attempt to index cd')
    assertTrue(ok, tostring(err))
    assertTrue(inst.previewShown, "the preview re-drew as icons")
    local _, n = NS2.Pool.Counts(inst.previewPools.icons)
    assertEqual(n, #NS2.Constants.PREVIEW_AURAS.HELPFUL, "every placeholder drawn as an icon")
end)

test("preview: switching a previewed container from icons to bars re-dresses without error", function()
    local NS2, mocks = fresh()
    NS2.Preview.SetTestMode(true)
    mocks.__fireTimers()
    local inst = NS2.ContainerManager.instances[2]       -- Player debuffs, icons
    assertTrue(inst.previewShown)
    local ok, err = switchStyle(NS2, mocks, 2, "bars")
    -- red under: reusing an icons-built __am for bars (no bar, fill or spark on it)
    assertTrue(ok, tostring(err))
    assertTrue(inst.previewShown, "the preview re-drew as bars")
    local _, n = NS2.Pool.Counts(inst.previewPools.bars)
    assertEqual(n, #NS2.Constants.PREVIEW_AURAS.HARMFUL, "a debuff container previews the debuff set")
end)

test("preview: a bar container duplicated in test mode, then switched to icons, re-dresses (the owner's steps)", function()
    local NS2, mocks = fresh()
    local CM = NS2.ContainerManager
    NS2.Preview.SetTestMode(true)
    mocks.__fireTimers()
    local id = CM.Duplicate(1)
    -- The duplicate re-applies every container, so the fifth is dressed on the stepped fill's first
    -- step (modules/Preview.lua, THE STEPPED FILL): run frames until nothing is left armed.
    while mocks.__fireTimers() > 0 do end
    local copy
    for _, inst in ipairs(CM.instances) do
        if inst.id == id then copy = inst end
    end
    assertTrue(copy ~= nil and copy.previewShown, "the copy previews as bars")
    local ok, err = switchStyle(NS2, mocks, id, "icons")
    -- red under: a pooled bar placeholder re-dressed as an icon with the bar's regions
    assertTrue(ok, tostring(err))
    assertTrue(copy.previewShown, "the copy re-drew as icons")
end)

test("preview: each style keeps its own pool, and a switch parks the other style's placeholders", function()
    local c = cfg({ style = "bars" })
    local k = container(c)
    NS.Preview.Show(k)
    local count = #NS.Constants.PREVIEW_AURAS.HELPFUL
    local bars = {}
    for i, f in ipairs(k.previewPools.bars.active) do bars[i] = f end
    c.style = "icons"
    k.previewDirty = true
    NS.Preview.Show(k)
    local free, used = NS.Pool.Counts(k.previewPools.bars)
    -- red under: one pool shared by both styles (a bar placeholder re-dressed as an icon)
    assertEqual(used, 0, "no bar placeholder is still drawn")
    assertEqual(free, count)
    for i, f in ipairs(k.previewPools.icons.active) do
        for _, b in ipairs(bars) do assertFalse(f == b, "icon " .. i .. " is not a bar's frame") end
    end
    assertEqual(k.built, 2 * count, "one set of frames per style")
    NS.Preview.Hide(k)
    local _, iconsUsed = NS.Pool.Counts(k.previewPools.icons)
    -- red under: Preview.Hide releasing only the current style's pool
    assertEqual(iconsUsed, 0)
end)

test("preview: a placeholder holds the mouse's hover as its container's buttons do, so no world tooltip shows through (L-3)", function()
    --- The last hover and click settings the first placeholder was given, for container settings `over`.
    local function mouseOf(over)
        local k = container(cfg(over))
        NS.Preview.Show(k)
        local f = k.previewPools.bars.active[1]
        return f:__joined("SetMouseMotionEnabled"), f:__joined("SetMouseClickEnabled")
    end
    local motion, click = mouseOf({ style = "bars" })
    -- red under: a placeholder left transparent to the mouse (the world unit under it is moused
    -- over and its GameTooltip shows beside the placeholder)
    assertEqual(motion, "true", "hover stops at the placeholder")
    -- red under: a placeholder that swallows clicks meant for the world under it
    assertEqual(click, "false", "clicks pass through")
    -- red under: a placeholder that ignores Click-through or Show tooltips (it must behave as the
    -- container's real buttons do: Style.TakesHover)
    assertEqual((mouseOf({ style = "bars", behavior = { clickThrough = true } })), "false", "click-through")
    assertEqual((mouseOf({ style = "bars", behavior = { tooltips = false } })), "false", "tooltips off")
end)

-- ── the preview extent (L-4) ────────────────────────────────────────────────────────────────────
-- A container attached to a previewing one hangs from this frame rather than the disabled engine,
-- so it sits where it would beside real auras (tests/test_anchors.lua has the attach side).

test("preview: the extent covers the placeholder block from the corner it starts at, sized by Preview.Offset (L-4)", function()
    local c = cfg({ style = "bars", bars = { width = 100, height = 10 },
        layout = { axis = "vertical", perLine = 2, spacing = 1, lineSpacing = 5, growH = "left", growV = "up" } })
    local k = container(c)
    k.previewExtent = R()
    assertEqual(#NS.Constants.PREVIEW_AURAS.HELPFUL, 5, "five placeholders")
    NS.Preview.Show(k)
    local p = k.previewExtent:__last("SetPoint")
    -- red under: the extent hung from a corner other than the one the placeholders start from
    assertEqual(p[1], "BOTTOMRIGHT"); assertTrue(p[2] == k.anchor); assertEqual(p[3], "BOTTOMRIGHT")
    assertEqual(p[4], 0); assertEqual(p[5], 0)
    local s = k.previewExtent:__last("SetSize")
    -- Five in columns of two: three columns across, two elements up.
    -- red under: an extent one element in size (a child would sit on the parent's second column)
    assertEqual(s[1], 3 * 100 + 2 * 5); assertEqual(s[2], 2 * 10 + 1)
    c.filter.maxAuras = 1
    k.previewDirty = true
    NS.Preview.Show(k)
    s = k.previewExtent:__last("SetSize")
    -- red under: an extent sized once and never again (a lower cap would leave a gap before the child)
    assertEqual(s[1], 100); assertEqual(s[2], 10)
end)

test("preview: a real container's extent is a frame of ours under its anchor, kept when the preview hides (L-4)", function()
    local NS2 = fresh()
    local inst = NS2.ContainerManager.instances[1]
    NS2.Preview.SetTestMode(true)
    local extent = inst.previewExtent
    -- red under: Preview.Show without its Preview.Extent call
    assertTrue(extent ~= nil, "built on the first preview")
    assertEqual(extent.__frameType, "Frame"); assertTrue(extent.__parent == inst.anchor)
    NS2.Preview.SetTestMode(false)
    NS2.Preview.SetTestMode(true)
    -- red under: a new extent per preview (WoW never frees a frame)
    assertTrue(inst.previewExtent == extent, "the same frame")
end)

test("preview: under lockdown a placed extent stands, and one never placed is placed once (L-4)", function()
    local NS2, mocks = fresh()
    local c = cfg({ style = "bars" }, NS2)
    local k = container(c)
    k.previewExtent = R()
    mocks.__lockdown = true
    NS2.Preview.Show(k)
    -- red under: an extent first drawn in combat left without points (a container re-placed onto it
    -- once combat ends would hang from nothing)
    assertEqual(k.previewExtent:__count("SetPoint"), 1, "placed once: nothing hangs from it yet")
    c.filter.maxAuras = 1
    k.previewDirty = true
    NS2.Preview.Show(k)
    -- red under: re-sizing the extent under lockdown (an attached container's anchor, which parents an
    -- aura engine, would move with it: events-frames-taint-§2)
    assertEqual(k.previewExtent:__count("SetPoint"), 1)
    assertEqual(k.previewExtent:__count("SetSize"), 1)
    mocks.__lockdown = false
    k.previewDirty = true
    NS2.Preview.Show(k)
    assertEqual(k.previewExtent:__count("SetSize"), 2, "out of combat it follows the block again")
end)

test("preview: a text container's placeholders read its template, each bracket's text hidden with its value", function()
    local B = dofile("tests/region_builder.lua")
    local NS2, m2 = fresh({ before = dofile("tests/text_apis.lua") })
    local c = cfg({ style = "text", text = { template = "$spellname$[ x$stacks$][ - $remainingduration$]" } }, NS2)
    local made = {}
    local k = container(c)
    k.previewFactory = function() return B.new(made) end
    B.during(m2, made, function() NS2.Preview.Show(k) end)
    local lines = {}
    -- red under: Preview.Show handing a text container the bars styler and pool
    for i, f in ipairs(k.previewPools.text.active) do
        local am = f.__am
        local parts = {}
        for j = 1, am.pieceCount do parts[j] = (am["piece" .. j]:__last("SetText") or {})[1] or "" end
        lines[i] = table.concat(parts)
    end
    -- tests/text_apis.lua's formatter writes whole seconds as "<n>s"
    assertEqual(lines[1], "Power Word: Fortitude - 3540s")
    assertEqual(lines[4], NS.Constants.PREVIEW_AURAS.HELPFUL[4].name .. " x3 - 11s", "stacks from two up, with their bracket text")
    -- red under: the duration piece writing " - " for a timeless placeholder
    assertEqual(lines[5], "Well Fed", "a timeless aura: the name alone")
end)

test("preview: a glowing text container's placeholders carry shown copies, and a non-glowing one's carry none (TG-10)", function()
    local B = dofile("tests/region_builder.lua")
    local NS2, m2 = fresh({ before = dofile("tests/text_apis.lua") })
    local twins = NS2.Constants.TEXT_GLOW_TWINS
    local function show(c)
        local made, k = {}, container(c)
        k.previewFactory = function() return B.new(made) end
        B.during(m2, made, function() NS2.Preview.Show(k) end)
        return k, made
    end
    local c = cfg({ style = "text", text = { template = "$spellname$[ x$stacks$]", glow = true } }, NS2)
    local k, made = show(c)
    for i, f in ipairs(k.previewPools.text.active) do
        local am = f.__am
        for p = 1, am.pieceCount do
            local set = am["glow" .. p]
            -- red under: Text.GlowCopies never reached from Preview.Show's dress (the test-mode look
            -- would carry no glow)
            assertTrue(type(set) == "table", ("placeholder %d piece %d has copies"):format(i, p))
            assertEqual(#set, twins)
            for j, copy in ipairs(set) do
                assertTrue(copy:IsShown(), ("placeholder %d piece %d copy %d shown"):format(i, p, j))
            end
        end
    end
    c.text.glow = false
    k.previewDirty = true
    B.during(m2, made, function() NS2.Preview.Show(k) end)
    for i, f in ipairs(k.previewPools.text.active) do
        for p = 1, f.__am.glowCount or 0 do
            for j, copy in ipairs(f.__am["glow" .. p]) do
                -- red under: a placeholder dressed again with glow off left with its copies drawn
                assertFalse(copy:IsShown(), ("placeholder %d piece %d copy %d hidden"):format(i, p, j))
            end
        end
    end
    k = show(cfg({ style = "text", text = { template = "$spellname$[ x$stacks$]" } }, NS2))
    for i, f in ipairs(k.previewPools.text.active) do
        -- red under: copies built on a placeholder whose container has the glow off
        assertTrue(f.__am.glow1 == nil, "placeholder " .. i .. " has no copies")
    end
end)

-- ── the placeholder set per aura type (batch 8 TD-1..TD-3) ───────────────────────────────────────

--- The icons pool's drawn placeholders' textures, in order.
local function iconTextures(k)
    local out = {}
    for i, f in ipairs(k.previewPools.icons.active) do out[i] = f.__am.icon:__last("SetTexture")[1] end
    return out
end

test("preview: a HARMFUL container draws the debuff placeholders, a HELPFUL one the buffs (TD-1)", function()
    local P = NS.Constants.PREVIEW_AURAS
    local k = container(cfg({ style = "icons", auraType = "HARMFUL" }))
    NS.Preview.Show(k)
    local _, n = NS.Pool.Counts(k.previewPools.icons)
    -- red under: Preview.Show reading one list of buffs whatever the container shows
    assertEqual(n, #P.HARMFUL, "every debuff placeholder")
    local got = iconTextures(k)
    for i, a in ipairs(P.HARMFUL) do assertEqual(got[i], a.icon, "debuff " .. i) end
    k = container(cfg({ style = "icons", auraType = "HELPFUL" }))
    NS.Preview.Show(k)
    got = iconTextures(k)
    assertEqual(#got, #P.HELPFUL)
    for i, a in ipairs(P.HELPFUL) do assertEqual(got[i], a.icon, "buff " .. i) end
end)

test("preview: Preview.AurasFor answers the set for the aura type, and the buffs for anything else (TD-1)", function()
    local P = NS.Constants.PREVIEW_AURAS
    -- red under: no per-type lookup
    assertTrue(NS.Preview.AurasFor({ auraType = "HARMFUL" }) == P.HARMFUL)
    assertTrue(NS.Preview.AurasFor({ auraType = "HELPFUL" }) == P.HELPFUL)
    assertTrue(NS.Preview.AurasFor({}) == P.HELPFUL, "no aura type")
    assertTrue(NS.Preview.AurasFor({ auraType = "BOGUS" }) == P.HELPFUL, "an unknown aura type")
    assertTrue(NS.Preview.AurasFor(nil) == P.HELPFUL, "no settings")
end)

test("preview: switching a previewed container's aura type re-dresses it with the other set (TD-1)", function()
    local P = NS.Constants.PREVIEW_AURAS
    local c = cfg({ style = "icons" })
    local k = container(c)
    NS.Preview.Show(k)
    assertEqual(#iconTextures(k), #P.HELPFUL)
    c.auraType = "HARMFUL"
    k.previewDirty = true   -- as ContainerClass:Apply marks it
    NS.Preview.Show(k)
    local got = iconTextures(k)
    -- red under: the placeholder set chosen once, not per dress
    assertEqual(#got, #P.HARMFUL)
    for i, a in ipairs(P.HARMFUL) do assertEqual(got[i], a.icon, "debuff " .. i) end
end)

test("preview: a placeholder's name and icon come from its spell id when the client answers, the literals when not (TD-3)", function()
    local NS2 = fresh()
    local P = NS2.Constants.PREVIEW_AURAS
    local before = NS2.Database.DeepCopy(P)
    local seen = {}
    NS2.Style.Bars.FillPreview = function(_, aura)
        local n = #seen
        seen[n + 1] = aura
    end
    NS2.Compat.GetSpellInfo = function(id)
        if id == P.HELPFUL[1].spellId then return "Localized", 999 end
        if id == P.HELPFUL[2].spellId then return "", nil end
        return nil
    end
    local k = container(cfg({ style = "bars" }, NS2))
    NS2.Preview.Show(k)
    -- red under: the fixed English literals handed over whatever the client knows
    assertEqual(seen[1].name, "Localized"); assertEqual(seen[1].icon, 999)
    assertEqual(seen[2].name, P.HELPFUL[2].name, "an empty name falls back")
    assertEqual(seen[2].icon, P.HELPFUL[2].icon, "no icon falls back")
    assertEqual(seen[3].name, P.HELPFUL[3].name, "an unknown spell falls back")
    assertEqual(seen[2].dispel, P.HELPFUL[2].dispel); assertEqual(seen[4].stacks, P.HELPFUL[4].stacks)
    -- red under: the resolved copy written back into the constant
    assertEqual(P.HELPFUL[1].name, before.HELPFUL[1].name, "the constant is untouched")
    assertEqual(P.HELPFUL[1].icon, before.HELPFUL[1].icon)
    local calls = 0
    NS2.Compat.GetSpellInfo = function() calls = calls + 1 end
    k.previewDirty = true
    NS2.Preview.Show(k)
    -- red under: asking the client on every dress rather than once per session
    assertEqual(calls, 0, "resolved once per session")
    local firstOfRedress = #seen - #P.HELPFUL + 1
    assertEqual(seen[firstOfRedress].name, "Localized")
end)

test("preview: the debuff set covers every dispel type plus one with none, and runs out, stacks and lasts forever (TD-2)", function()
    local C, P = NS.Constants, NS.Constants.PREVIEW_AURAS
    local types, typeless, running, stacked, timeless = {}, 0, 0, 0, 0
    for _, a in ipairs(P.HARMFUL) do
        if a.dispel then types[a.dispel] = true else typeless = typeless + 1 end
        if a.duration > 0 and a.remaining > 0 and a.remaining < D.bars.expiringThreshold then running = running + 1 end
        if a.stacks >= 2 then stacked = stacked + 1 end
        if a.duration == 0 then timeless = timeless + 1 end
    end
    -- red under: a buff list standing in for debuffs (the dispel border and colors cannot be checked)
    for _, t in ipairs(C.DISPEL_TYPES) do assertTrue(types[t], "a " .. t .. " debuff") end
    assertEqual(typeless, 1, "one debuff with no type")
    assertFalse(types.Enrage, "Enrage stays out")
    assertTrue(running >= 1, "one running out"); assertTrue(stacked >= 1, "one with stacks")
    assertTrue(timeless >= 1, "one with no timer")
    for kind, set in pairs(P) do
        for i, a in ipairs(set) do
            local where = kind .. " " .. i
            assertEqual(type(a.spellId), "number", where .. " spellId")
            assertEqual(type(a.name), "string", where .. " name")
            for _, f in ipairs({ "icon", "remaining", "duration", "stacks" }) do
                assertEqual(type(a[f]), "number", where .. " " .. f)
            end
        end
    end
end)

test("preview: a container showing only Weapon enchants previews the enchant set, one per slot (SEP-4)", function()
    local P = NS.Constants.PREVIEW_AURAS
    local enchantsOnly = { style = "icons", unit = "player", auraType = "HELPFUL",
        filter = { categories = NS.Categories.EnchantOnlyStates() } }
    -- red under: no enchant set (a Weapon Enchants container previewed Power Word: Fortitude)
    assertTrue(P.ENCHANT ~= nil and #P.ENCHANT >= 3, "one per weapon slot")
    assertTrue(NS.Preview.AurasFor(cfg(enchantsOnly)) == P.ENCHANT)
    local k = container(cfg(enchantsOnly))
    NS.Preview.Show(k)
    local got = iconTextures(k)
    assertEqual(#got, 3, "capped to the enchant slots")
    for i = 1, 3 do assertEqual(got[i], P.ENCHANT[i].icon, "enchant " .. i) end
    local both = cfg({ unit = "player", filter = { categories = { weaponEnchants = "show" } } })
    assertTrue(NS.Preview.AurasFor(both) == P.HELPFUL, "a buff container that also has enchants keeps the buffs")
    assertTrue(NS.Preview.AurasFor(cfg({ auraType = "HARMFUL" })) == P.HARMFUL)
end)

test("preview: a Text container's Size to fit measures the enchant names too, so an enchant placeholder fits its box", function()
    local NS2 = fresh()
    local P = NS2.Constants.PREVIEW_AURAS
    local seen = {}
    local widest = NS2.Style.WidestLine
    NS2.Style.WidestLine = function(font, def, lines)
        for _, l in ipairs(lines) do seen[l] = true end
        return widest(font, def, lines)
    end
    NS2.Style.Text.AutoSize({ template = "$spellname$ (fit probe)" }, "HELPFUL")
    -- red under: fitAuras reading the buff set alone
    local found = false
    for l in pairs(seen) do
        if l:find(P.ENCHANT[1].name, 1, true) then found = true end
    end
    assertTrue(found, "measured: " .. P.ENCHANT[1].name)
end)

-- ── the pandemic wash on a placeholder (TS-3 of docs/test-sim/2026-12-09) ────────────────────────
--
-- *Highlight the pandemic window* washes a live aura only while the engine finds the window. A
-- placeholder has no engine, so its set flags one placeholder (the running-out one) as inside an
-- invented window, and FillPreview shows that placeholder's wash while the option is on.

test("preview: every placeholder set flags exactly one placeholder in the pandemic window, the running-out one (TS-3)", function()
    for client, sets in pairs(NS.Constants.PREVIEW_AURAS_BY_CLIENT) do
        for kind, set in pairs(sets) do
            local flagged = {}
            for i, a in ipairs(set) do
                if a.pandemic then flagged[#flagged + 1] = i end
            end
            local where = client .. " " .. kind
            -- red under: no placeholder in the window, so the wash has nothing to show on
            assertEqual(#flagged, 1, where .. ": one placeholder in the window")
            local a = set[flagged[1]]
            assertTrue(a.duration > 0 and a.remaining > 0 and a.remaining < D.bars.expiringThreshold,
                where .. ": the running-out one")
        end
    end
end)

--- Each drawn placeholder's wash, in order, as "shown" or "hidden".
local function washes(k, style)
    local out = {}
    for i, f in ipairs(k.previewPools[style].active) do
        out[i] = f.__am.pandemic:IsShown() and "shown" or "hidden"
    end
    return out
end

for _, style in ipairs({ "bars", "icons" }) do
    test("preview: the " .. style .. " placeholder in the window shows the pandemic wash in its color while the option is on, and none while off (TS-3)", function()
        local color = { r = 0.2, g = 0.4, b = 0.6, a = 1 }
        local c = cfg({ style = style, auraType = "HARMFUL", [style] = { pandemic = true, pandemicColor = color } })
        local k = container(c)
        NS.Preview.Show(k)
        -- Recorders for the regions, so a wash's Show and Hide are read back (tests/region_recorder.lua).
        for _, f in ipairs(k.frames) do
            for key in pairs(f.__am) do f.__am[key] = R() end
        end
        k.previewDirty = true
        NS.Preview.Show(k)
        local set = NS.Constants.PREVIEW_AURAS.HARMFUL
        local got = washes(k, style)
        assertEqual(#got, #set, "every placeholder drawn")
        for i, a in ipairs(set) do
            -- red under: FillPreview leaving the wash to the engine (hidden on every placeholder)
            assertEqual(got[i], a.pandemic and "shown" or "hidden", "on: placeholder " .. i)
            if a.pandemic then
                local want = table.concat({ NS.Style.Color(color, false) }, ",")
                assertEqual(k.previewPools[style].active[i].__am.pandemic:__joined("SetVertexColor"), want,
                    "the wash in the picked color")
            end
        end
        local shown = 0
        for _, w in ipairs(got) do
            if w == "shown" then shown = shown + 1 end
        end
        -- red under: no placeholder in the window, so the option shows nothing in test mode
        assertEqual(shown, 1, "on: one placeholder carries the wash")
        c[style].pandemic = false
        k.previewDirty = true
        NS.Preview.Show(k)
        -- red under: a wash left up once the option is off
        for i, w in ipairs(washes(k, style)) do assertEqual(w, "hidden", "off: placeholder " .. i) end
    end)
end

test("preview: the full set is the default set repeated in order to 16, the same table on every ask (TS-4)", function()
    for kind, set in pairs(NS.Constants.PREVIEW_AURAS) do
        local full = NS.Preview.FullSet(set)
        -- red under: no full set (the held state has nothing to draw)
        assertEqual(#full, NS.Preview.FULL_COUNT, kind)
        assertEqual(NS.Preview.FULL_COUNT, 16)
        for i = 1, #set do assertTrue(full[i] == set[i], kind .. " " .. i .. ": the default set first, unchanged") end
        for i = #set + 1, #full do
            assertEqual(full[i].spellId, set[(i - 1) % #set + 1].spellId, kind .. " " .. i .. ": repeated in order")
        end
        -- red under: a set rebuilt on each toggle (screenshots and smoke rows could not be compared)
        assertTrue(NS.Preview.FullSet(set) == full, kind .. ": built once")
    end
end)

test("preview: the full set past the default set carries two-digit stacks and a two-hour timer, and an icon draws the 12 (TS-5)", function()
    for kind, set in pairs(NS.Constants.PREVIEW_AURAS) do
        local stacked, long = 0, 0
        for _, a in ipairs(NS.Preview.FullSet(set)) do
            if a.stacks >= 10 then stacked = stacked + 1 end
            if a.remaining >= 3600 and a.duration >= a.remaining then long = long + 1 end
        end
        -- red under: a full set that only repeats (3 stacks and 59 minutes at most)
        assertTrue(stacked >= 1, kind .. ": a row with ten stacks or more")
        assertTrue(long >= 1, kind .. ": a row with an hour or more left")
    end
    local NS2 = fresh()
    NS2.State.testFull = true
    local k = container(cfg({ style = "icons", auraType = "HARMFUL" }, NS2))
    NS2.Preview.Show(k)
    for _, f in ipairs(k.frames) do
        for key in pairs(f.__am) do f.__am[key] = R() end
    end
    k.previewDirty = true
    NS2.Preview.Show(k)
    local texts = {}
    for i, f in ipairs(k.previewPools.icons.active) do texts[i] = (f.__am.stacks:__last("SetText") or {})[1] end
    assertEqual(#texts, NS2.Preview.FULL_COUNT, "the full set drawn")
    local found = false
    for _, t in ipairs(texts) do found = found or t == "12" end
    assertTrue(found, "an icon placeholder's stack text reads 12: " .. table.concat(texts, ","))
end)

-- ── no TEST marker on the display (D-14 of the 2026-10-30 skin fonts run) ────────────────────────
--
-- The owner removed the small TEST text a locked test mode drew over every container's placeholders
-- (image-35: it covered the first letters of a bar's name). The standard's test-mode marker is a MAY
-- for a HUD display such as an aura container (WS-01, preview-mode); the unlocked drag strip keeps
-- its TEST tag after the name.

--- Every container drawing placeholders, with how many there are (at least one, or the case proves nothing).
local function previewing(NS2)
    local out = {}
    for _, inst in ipairs(NS2.ContainerManager.instances) do
        if inst.previewShown then out[#out + 1] = inst end
    end
    assertTrue(#out > 0, "some container previews")
    return out
end

--- Whether `inst` carries the TEST marker the locked test mode drew (its frame or its text).
local function drawsTest(inst)
    return inst.testMarker ~= nil or inst.testMarkerText ~= nil
end

test("preview: a LOCKED test mode draws its placeholders with no TEST marker over them", function()
    local NS2, mocks = fresh()
    assertTrue(NS2.db.profile.locked, "locked, the default")
    NS2.Preview.SetTestMode(true)
    mocks.__fireTimers()
    for _, inst in ipairs(previewing(NS2)) do
        assertFalse(inst.handle ~= nil and inst.handle:IsShown(), "a locked container shows no strip")
        -- red under: Preview.ApplyMarker still called from Container:ApplyVisibility (image-35)
        assertFalse(drawsTest(inst), "container " .. inst.id .. " draws no TEST marker")
        assertTrue(inst.previewShown, "its placeholders still show")
    end
    assertTrue(NS2.Preview.ApplyMarker == nil, "the marker is gone, not just hidden")
    NS2.Preview.SetTestMode(false)
    mocks.__fireTimers()
    for _, inst in ipairs(NS2.ContainerManager.instances) do
        assertFalse(inst.previewShown, "test mode off takes the placeholders")
    end
end)

test("preview: an UNLOCKED test mode keeps the TEST tag on the strip, and locking again adds no marker", function()
    local NS2, mocks = fresh()
    NS2.Preview.SetTestMode(true)
    NS2.SetByPath("locked", false)
    mocks.__fireTimers()
    for _, inst in ipairs(previewing(NS2)) do
        assertTrue(inst.handle ~= nil and inst.handle:IsShown(), "the strip is up")
        -- red under: the strip's TEST tag dropped with the marker (D-14 keeps it)
        local label = tostring(inst.handle.__label)
        assertTrue(label:find(NS2.L["TEST"], 1, true) ~= nil, "the strip carries TEST: " .. label)
    end
    NS2.SetByPath("locked", true)
    mocks.__fireTimers()
    for _, inst in ipairs(previewing(NS2)) do
        assertFalse(drawsTest(inst), "no marker once locked")
    end
end)

test("preview: a parked container hides its placeholders", function()
    local NS2, mocks = fresh()
    NS2.Preview.SetTestMode(true)
    mocks.__fireTimers()
    local inst = previewing(NS2)[1]
    inst:Park()
    -- red under: Preview.Hide leaving the placeholders on screen
    assertFalse(inst.previewShown)
end)

-- ── LibKa0s#138: test mode never names the player ───────────────────────────────────────────────

test("preview: test mode and the unlocked strips never draw the player's real name or realm (LibKa0s#138)", function()
    -- This addon's test mode draws spell placeholders and the unlock furniture, never a unit name, so
    -- it has no Sim.SampleYou to adopt (docs/revendor/2026-12-13-v1.132.0/03_DECISIONS.md, B2). The
    -- kit's guard goes in before the addon loads, so a reader cached at file load is the sentinel too.
    local guard
    local NS2, mocks = fresh({ before = function(m) guard = T.guardRealName(m) end })
    local ok, err = pcall(function()
        NS2.Preview.SetTestMode(true, "/am test")
        mocks.__fireTimers()
        NS2.SetByPath("locked", false)
        mocks.__fireTimers()
        assertTrue(NS2.ContainerManager.instances[1].previewShown, "test mode drew its placeholders")
        -- the check is falsifiable: a planted draw of the player's name is a leak
        local probe = mocks.CreateFrame("Frame")
        probe:SetText((mocks.UnitName("player")))   -- the name alone (Forever answers a surname too)
    end)
    local leaks = guard:leaks()
    guard:restore()
    assertTrue(ok, tostring(err))
    -- red under: a placeholder, a strip label or a tooltip line drawn from UnitName("player")
    local said = {}
    for _, l in ipairs(leaks) do said[#said + 1] = tostring(l.where) .. ": " .. tostring(l.text) end
    assertEqual(#leaks, 1, "only the planted probe leaks: " .. table.concat(said, " | "))
    assertEqual(leaks[1].found, "name")
end)
