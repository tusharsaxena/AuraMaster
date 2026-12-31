-- tests/test_settings_words.lua — what the panel's rows say (the settings review of 2026-12-30,
-- docs/settings/2026-12-30/): the default sentence on every row this addon writes, the fixed tails
-- after it, and the wording, graying and row names its decisions D-5 to D-11 fixed. Read as a hover
-- reads them: the row's words with the library's default sentence put in (options-ui-§32).

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local fresh = dofile("tests/fresh_env.lua")

--- What a hover on the row at `path` shows.
local function tip(NS, mocks, path)
    local row = NS.FindSchemaRow(path)
    assertTrue(row ~= nil, "no row at " .. path)
    return mocks.LibStub("LibKa0s-Options-1.0").__withDefault(row, row.tooltip or row.desc)
end

--- Whether the row at `path` is drawn gray now, as the library reads `disabledIf`.
local function grays(NS, path)
    local row = NS.FindSchemaRow(path)
    local cond = row.disabledIf
    if type(cond) == "function" then return cond(row) and true or false end
    return type(cond) == "string" and NS.GetSetting(cond) == true
end

--- Every path of `want` reads as its words say, whole.
local function reads(NS, mocks, want)
    for path, words in pairs(want) do assertEqual(tip(NS, mocks, path), words, path) end
end

--- A container drawn as `style`, selected.
local function selected(NS, style)
    assertTrue(NS.SetByPath("container.style", style, 1))
    NS.State.SetActiveContainer(1)
end

-- ── the default sentence (D-4) ──────────────────────────────────────────────────────────────

-- Rows with no default a sentence could carry: a name is the container's own, an unset frame name and
-- an unset skin override are empty boxes.
local NO_DEFAULT = {
    ["container.name"] = true, ["container.attach.frame"] = true,
    ["skin.font"] = true, ["skin.texture"] = true,
}

test("settings words: every row but a color swatch and an empty box says its default, once", function()
    local NS, mocks = fresh()
    local silent, n = {}, 0
    for _, row in ipairs(NS.Schema) do
        if row.type ~= "color" and not NO_DEFAULT[row.path] then
            local _, said = tip(NS, mocks, row.path):gsub("Default: ", "")
            if said ~= 1 then silent[#silent + 1] = row.path .. " x" .. said end
            n = n + 1
        end
    end
    assertTrue(n > 250, "read only " .. n .. " rows")
    -- red under: RegisterSchemaRows without the stamp, or a composed row given words that are not restamped
    assertEqual(table.concat(silent, ", "), "")
end)

test("settings words: the default comes after a row's words and before its fixed tail", function()
    local NS, mocks = fresh()
    local want = {
        ["container.bars.height"] = "The height of one bar. Default: 18 px.",
        ["container.filter.castBy"] = "Default: Anyone.",
        ["container.filter.maxDuration"] = "Default: 0 seconds.",
        ["container.layout.strata"] = "Default: Medium.",
        ["container.attach.container"] = "Default: None.",
        ["container.icons.swipeAlpha"] = "Default: 60%. Needs Show cooldown swipe.",
        ["container.label.justifyH"] = "Default: centered on bars and text, left on icons. Needs Show name label.",
        -- red under: a tail typed into the row's words (the default would follow it, options-ui-§32)
        ["container.bars.sparkWidth"] = "How wide the spark is. Default: 8 px. Needs Show spark.",
        ["container.layout.scale"] = "This container's scale. Default: 1. Multiplied by Master scale on the General page > Master controls.",
    }
    for path, words in pairs(want) do
        local got = tip(NS, mocks, path)
        assertEqual(got:sub(-#words), words, path)
    end
end)

-- ── Use the skin's color and shadow (D-5) ───────────────────────────────────────────────────

test("settings words: each Use the skin's color names its surface, its swatch and the class color", function()
    local NS, mocks = fresh()
    local AFTER = " swatch is not read while this is on, and Use class color comes first. Default: off."
    reads(NS, mocks, {
        -- red under: one sentence for every surface, or one that leaves the class color out
        ["container.bars.barColorFromSkin"] = "Draw this bar's fill in the skin's bar color. The Bar color" .. AFTER,
        ["container.bars.bgColorFromSkin"] = "Draw this bar's background in the skin's background color. The Background color" .. AFTER,
        ["container.bars.borderColorFromSkin"] = "Draw this border in the skin's border color. The Border color" .. AFTER,
        ["container.icons.borderColorFromSkin"] = "Draw this border in the skin's border color. The Border color" .. AFTER,
        ["container.text.glowColorFromSkin"] = "Draw this glow in the skin's glow color. The Glow color" .. AFTER .. " Needs Glow behind the text.",
        ["container.text.font.fontColorFromSkin"] = "Draw this text in the skin's HUD text color. The Font color" .. AFTER,
        ["container.text.font.fontShadowFromSkin"] =
            "Draw this text with the skin's shadow. Font shadow is not read while this is on. Default: on.",
    })
end)

-- ── the text tabs under Show (D-6) ──────────────────────────────────────────────────────────

test("settings words: every row under a text's Show grays while it is off, but for the swatch", function()
    local NS, mocks = fresh()
    for _, style in ipairs({ "bars", "icons" }) do
        selected(NS, style)
        for _, leaf in ipairs(style == "bars" and { "name", "time", "stacks" } or { "time", "stacks" }) do
            local prefix = "container." .. style .. "." .. leaf .. "."
            local group, n = NS.FindSchemaRow(prefix .. "show").group, 0
            assertTrue(NS.SetByPath(prefix .. "fontFromSkin", false, 1))
            for _, on in ipairs({ true, false }) do
                assertTrue(NS.SetByPath(prefix .. "show", on, 1))
                for _, row in ipairs(NS.Schema) do
                    if row.page == style and row.group == group and row.path ~= prefix .. "show" then
                        n = n + 1
                        if row.type == "color" then
                            assertFalse(grays(NS, row.path), row.path .. ": a swatch is never grayed")
                        elseif not on then
                            -- red under: the composed block or the rows after it left live
                            assertTrue(grays(NS, row.path), row.path .. " with Show off")
                        end
                        local said = tip(NS, mocks, row.path)
                        -- red under: a row that does not say what it needs
                        assertEqual(said:sub(-12), " Needs Show.", row.path)
                    end
                end
            end
            assertTrue(n > 24, prefix .. ": read only " .. n)
            assertTrue(NS.SetByPath(prefix .. "show", true, 1))
            assertFalse(grays(NS, prefix .. "font"), "Show on: the face is live")
            assertTrue(NS.SetByPath(prefix .. "fontFromSkin", true, 1))
            -- red under: the helper replacing the reason a row already grays for
            assertTrue(grays(NS, prefix .. "font"), "Show on: the face still follows the skin")
        end
    end
end)

-- ── Layout (D-7) ────────────────────────────────────────────────────────────────────────────

test("settings words: Mouse says in plain words what each row does", function()
    local NS, mocks = fresh()
    local B = "container.behavior."
    reads(NS, mocks, {
        [B .. "clickThrough"] = "Let the mouse pass through this container: no tooltips and no clicks. Use it where a container lies over a unit frame or open ground you point at. Default: off.",
        [B .. "tooltips"] = "Show an aura's tooltip when you point at it. While this is on, the container's whole area takes the mouse, so mouseover targeting and mouseover macros do not reach what is under it. Does nothing while Click-through is on. Default: on.",
        [B .. "tooltipInCombat"] = "Keep showing tooltips while you are in combat. Default: on. Needs Show tooltips.",
        [B .. "cancelOnRightClick"] = "Right-click one of your own buffs or weapon enchants to cancel it. Does nothing while Click-through is on. Default: on.",
        ["container.layout.spacing"] = "Gap between the auras in a line, in pixels. Default: 2 px.",
        ["container.layout.lineSpacing"] = "Gap between two rows or columns, in pixels. Also the gap to a container attached where a new row or column would start. Default: 2 px.",
    })
    assertEqual(tip(NS, mocks, B .. "tooltipAnchor"):sub(-21), " Needs Show tooltips.")
end)

test("settings words: Click-through and Show tooltips gray the rows they switch off", function()
    local NS = fresh()
    NS.State.SetActiveContainer(1)
    local B = "container.behavior."
    local function state(through, tips)
        assertTrue(NS.SetByPath(B .. "clickThrough", through, 1))
        assertTrue(NS.SetByPath(B .. "tooltips", tips, 1))
        local out = {}
        for i, key in ipairs({ "clickThrough", "tooltips", "tooltipInCombat", "tooltipAnchor", "cancelOnRightClick" }) do
            out[i] = grays(NS, B .. key) and "gray" or "live"
        end
        return table.concat(out, " ")
    end
    -- red under: a row with no disabledIf, or one that reads a single switch
    assertEqual(state(false, true), "live live live live live")
    assertEqual(state(false, false), "live live gray gray live")
    assertEqual(state(true, true), "live gray gray gray gray")
end)

test("settings words: every row under Show name label says it needs it, and grays but for the swatch", function()
    local NS, mocks = fresh()
    NS.State.SetActiveContainer(1)
    local SHOW, n = "container.label.show", 0
    assertTrue(NS.SetByPath(SHOW, false, 1))
    for _, row in ipairs(NS.Schema) do
        if row.path ~= SHOW and tostring(row.path):sub(1, 16) == "container.label." then
            n = n + 1
            -- red under: the composed font block without `needs` (the settings review of 2026-12-31, D-1)
            assertEqual(tip(NS, mocks, row.path):sub(-23), " Needs Show name label.", row.path)
            assertEqual(grays(NS, row.path), row.type ~= "color", row.path)
        end
    end
    assertEqual(n, 12, "nine font rows and three placement rows")
end)

test("settings words: every row under Glow behind the text says it needs it, and the skin's color grays", function()
    local NS, mocks = fresh()
    selected(NS, "text")
    local P, NEEDS, n = "container.text.", " Needs Glow behind the text.", 0
    local glow = NS.FindSchemaRow(P .. "glow")
    for _, row in ipairs(NS.Schema) do
        if row.page == glow.page and row.group == glow.group and row.subgroup == glow.subgroup and row ~= glow then
            n = n + 1
            -- red under: the companion row without its tail (the settings review of 2026-12-31, D-1)
            assertEqual(tip(NS, mocks, row.path):sub(-#NEEDS), NEEDS, row.path)
        end
    end
    assertEqual(n, 7, "the color, its two companions and the four sliders")
    for _, on in ipairs({ true, false }) do
        assertTrue(NS.SetByPath(P .. "glow", on, 1))
        for _, leaf in ipairs({ "glowColorFromSkin", "glowIntensity", "glowThickness", "glowX", "glowY" }) do
            -- red under: the companion row left live while no glow draws
            assertEqual(grays(NS, P .. leaf), not on, leaf .. ", glow " .. tostring(on))
        end
        assertFalse(grays(NS, P .. "glowColor"), "a swatch is never grayed")
    end
end)

-- ── Bar, Icon and Text style (D-8 to D-11) ──────────────────────────────────────────────────

test("settings words: the renamed rows read as the review ruled", function()
    local NS, mocks = fresh()
    local ZOOM = "How much is cut off each edge of the icon: 0.10 is a tenth. The lowest value already hides the art's own border."
    local want = {
        ["bars.sparkTimeless"] = { "Show spark on permanent auras", "A permanent aura's bar is full and never moves. Turn this off to hide its spark; a timed bar's spark then sits just inside its moving edge.", "Needs Show spark." },
        ["bars.iconSize"] = { "Icon size (px, 0 = bar height)", "Width and height of the icon, in pixels. 0 makes it as tall as the bar." },
        ["text.iconSize"] = { "Icon size (px, 0 = line height)", "Width and height of the icon, in pixels. 0 makes it as tall as the line." },
        ["bars.iconGap"] = { "Icon spacing (px)", "Gap between the icon and the bar, in pixels." },
        ["text.iconGap"] = { "Icon spacing (px)", "Gap between the icon and the text, in pixels." },
        ["bars.iconZoom"] = { "Icon zoom", ZOOM }, ["text.iconZoom"] = { "Icon zoom", ZOOM }, ["icons.zoom"] = { "Icon zoom", ZOOM },
        ["icons.swipeAlpha"] = { "Swipe opacity", "Opacity of the shaded part of the icon.", "Needs Show cooldown swipe." },
        ["icons.cooldownReverse"] = { "Reverse the swipe", "Shade what has elapsed rather than what remains.", "Needs Show cooldown swipe." },
        ["icons.cooldownEdge"] = { "Draw the swipe's edge", "A bright line along the swipe's edge.", "Needs Show cooldown swipe." },
        ["text.animSpeed"] = { "Cycle duration (seconds)", "How long one pulse, blink or bounce lasts." },
        ["text.animIntensity"] = { "Faded opacity", "Opacity of the line at the low point of a pulse or blink." },
        ["text.dispelBackdropAlpha"] = { "Backdrop opacity", "Opacity of the backdrop behind the text.", "Needs Backdrop in the dispel color." },
        ["text.dispelEdgeSize"] = { "Edge thickness (px)", "How thick the edge is, in pixels.", "Needs Edge in the dispel color." },
    }
    for leaf, w in pairs(want) do
        local path = "container." .. leaf
        local row, said = NS.FindSchemaRow(path), tip(NS, mocks, path)
        assertEqual(row.label, w[1], leaf)
        assertEqual(said:sub(1, #w[2] + 10), w[2] .. " Default: ", leaf)
        if w[3] then assertEqual(said:sub(-#w[3]), w[3], leaf) end
    end
end)

test("settings words: the spark and swipe rows gray with their switch", function()
    local NS = fresh()
    selected(NS, "bars")
    assertFalse(grays(NS, "container.bars.sparkTimeless"), "Show spark on")
    assertTrue(NS.SetByPath("container.bars.spark", false, 1))
    assertTrue(grays(NS, "container.bars.sparkTimeless"), "Show spark off")
    selected(NS, "icons")
    for _, on in ipairs({ true, false }) do
        assertTrue(NS.SetByPath("container.icons.cooldown", on, 1))
        for _, leaf in ipairs({ "cooldownReverse", "cooldownEdge", "swipeAlpha", "blizzardNumbers" }) do
            assertEqual(grays(NS, "container.icons." .. leaf), not on, leaf .. ", swipe " .. tostring(on))
        end
    end
end)

test("settings words: the Pandemic tabs say what each row needs, and gray the window nothing uses", function()
    local NS, mocks = fresh()
    local RECOLOR = "Needs Recolor the time in the pandemic window"
    for _, style in ipairs({ "bars", "icons", "text" }) do
        selected(NS, style)
        local P = "container." .. style .. "."
        local function ends(leaf, words) assertEqual(tip(NS, mocks, P .. leaf):sub(-#words), words, P .. leaf) end
        ends("expiringThreshold", style == "text" and RECOLOR .. " or Blink in the pandemic window." or RECOLOR .. ".")
        ends("expiringColor", " " .. RECOLOR .. ".")
        assertTrue(NS.SetByPath(P .. "expiringColorOn", false, 1))
        assertTrue(grays(NS, P .. "expiringThreshold"), P .. " nothing uses the window")
        assertFalse(grays(NS, P .. "expiringColor"), "a swatch is never grayed")
        if style == "text" then
            ends("expiringColorOn", " Needs a duration field in the template.")
            ends("expiringBlink", " Needs a duration field in the template.")
            assertTrue(NS.SetByPath(P .. "expiringBlink", true, 1))
            assertFalse(grays(NS, P .. "expiringThreshold"), "the blink uses it")
            assertTrue(NS.SetByPath(P .. "expiringBlink", false, 1))
        else
            ends("pandemicColor", " Needs Highlight the pandemic window.")
            assertFalse(grays(NS, P .. "pandemicColor"), "a swatch is never grayed")
        end
        assertTrue(NS.SetByPath(P .. "expiringColorOn", true, 1))
        assertFalse(grays(NS, P .. "expiringThreshold"), P .. " the color uses it")
    end
end)
