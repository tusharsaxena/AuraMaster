-- tests/test_pages_bars.lua — settings/Bars.lua, driven through its widgets: the section's tabs,
-- what its sliders and swatches write, and its Defaults. How the stored look is painted is tests/test_style.lua's.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse, assertNear =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNear
local fresh = dofile("tests/fresh_env.lua")
local pages = dofile("tests/page_helpers.lua")

local function bars(opts)
    local NS, m = fresh(opts)
    local P = pages(NS, m)
    return NS, m, P, P.show("Bars")
end

test("bars: the Icon tab holds the icon's four rows, then the composed icon-border block (B-1)", function()
    local NS, _, P = bars()
    local L = NS.L
    local pre = "container.bars."
    local paths = {}
    for _, row in ipairs(NS.SchemaForPage("bars")) do
        if row.group == L["Icon"] then
            paths[#paths + 1] = row.path
        end
    end
    -- red under: the icon rows left on Size, or H.BorderGroup without its keys map (it would claim
    -- the bar border's own leaves)
    assertEqual(table.concat(paths, ","), table.concat({ pre .. "icon", pre .. "iconSize", pre .. "iconGap",
        pre .. "iconZoom", pre .. "iconBorderShow", pre .. "iconBorderStyle", pre .. "iconBorderSize",
        pre .. "iconBorderColor", pre .. "useClassColorIconBorder", pre .. "iconBorderStyleFromSkin",
        pre .. "iconBorderColorFromSkin" }, ","))
    -- red under: the subsections still restating the tab, Icon > Icon and Icon border (options-ui-§7;
    -- settings rework 2026-12-09, D-2)
    assertEqual(NS.FindSchemaRow(pre .. "icon").subgroup, L["Size and position"])
    assertEqual(NS.FindSchemaRow(pre .. "iconBorderShow").subgroup, L["Border"])
    assertEqual(NS.FindSchemaRow(pre .. "iconBorderColor").classColorSource, "unit", "the tracked unit's class")
    local ws = P.tab("bars", L["Icon"])
    P.find(ws, "Slider", NS.FindSchemaRow(pre .. "iconBorderSize").label):__fire("OnMouseUp", 4)
    local b = NS.Database.FindContainer(1).bars
    -- red under: the thickness slider writing the bar border's borderSize
    assertEqual(b.iconBorderSize, 4)
    assertEqual(b.borderSize, NS.CONTAINER_TEMPLATE.bars.borderSize)
end)

test("bars: with Icon position Hidden every Icon row but the position is dropped, and comes back (options-ui-§22)", function()
    local NS, _, P = bars()
    local L = NS.L
    local pre = "container.bars."
    local rows = { "iconSize", "iconGap", "iconZoom", "iconBorderShow", "iconBorderStyle", "iconBorderSize",
        "iconBorderColor", "useClassColorIconBorder" }
    local function tab(position)
        NS.SetByPath(pre .. "icon", position, 1)
        local ws = P.rerender("Bars")
        if NS.Helpers.__pageCtx.bars.activeTab == L["Icon"] then return ws end
        return P.tab("bars", L["Icon"])
    end
    local ws = tab("NONE")
    assertTrue(P.row(ws, pre .. "icon") ~= nil, "the position stays")
    for _, key in ipairs(rows) do
        -- red under: an Icon row with no shownWhen (it draws live and does nothing)
        assertEqual(P.row(ws, pre .. key), nil, key)
    end
    assertEqual(P.find(ws, "Heading", L["Border"]), nil, "no heading over nothing")
    for _, position in ipairs({ "LEFT", "RIGHT" }) do
        ws = tab(position)
        for _, key in ipairs(rows) do assertTrue(P.row(ws, pre .. key) ~= nil, key .. " on " .. position) end
    end
    assertEqual(P.row(tab("NONE"), pre .. "iconSize"), nil, "dropped again")
end)

test("bars: the Bar tab's Spark subsection turns the spark off on auras without a duration (B-3)", function()
    local NS, _, P, ws = bars()
    local row = NS.FindSchemaRow("container.bars.sparkTimeless")
    -- red under: the row missing, or declared on another tab
    assertTrue(row ~= nil, "the row exists")
    assertEqual(row.group, NS.L["Bar"])
    assertEqual(row.subgroup, NS.L["Spark"])
    assertTrue(NS.CONTAINER_TEMPLATE.bars.sparkTimeless == true, "on by default: today's look")
    -- Bar is the first (and default-active) tab, so it is drawn by bars()'s own show.
    P.row(ws, "container.bars.sparkTimeless"):__fire("OnValueChanged", false)
    assertFalse(NS.Database.FindContainer(1).bars.sparkTimeless)
end)

test("bars: the six tabs are drawn in order, whatever the container shows (settings rework: Background and border folded into Bar)", function()
    local NS, _, P = bars()
    local L = NS.L
    -- red under: Size or Background and border still a tab of its own (seven tabs, over options-ui-§13's
    -- six with a rail), or Icon back among the bar's own look (it moved to second-last, ahead of
    -- Pandemic, on 2026-09-20 -- a tab's place is where its group is FIRST declared, the library's
    -- O.RenderTabbedSchema)
    local want = table.concat({ L["Bar"], L["Name text"],
        L["Time text"], L["Stack text"], L["Icon"], L["Pandemic"] }, ",")
    assertEqual(table.concat(P.tabKeys("bars"), ","), want)
    NS.SetByPath("container.auraType", "HARMFUL", 1)
    P.rerender("Bars")
    -- red under: a Bars row declaring `auraTypes` (a debuff container drawn as bars loses it)
    assertEqual(table.concat(P.tabKeys("bars"), ","), want)
end)

-- The settings rework's strip-order case for Bar style (2026-12-09, amendment 4): the bar's whole look
-- on one tab, in options-ui-§16's block order, the Spark effect last.
-- red under: the Spark rows declared ahead of the Background and Border blocks again (their place
-- before the rework), or the Background and Border rows left on a group of their own
test("bars: the Bar tab reads Size, Fill, Background, Border, then Spark, its Spark rows after the Border block", function()
    local NS, _, _, ws = bars()
    local L = NS.L
    local heads = {}
    for _, w in ipairs(ws) do
        if w.type == "Heading" then heads[#heads + 1] = w.text end
    end
    assertEqual(table.concat(heads, ","), table.concat({ L["Size"], L["Fill"], L["Background"], L["Border"], L["Spark"] }, ","))
    local order, lastBorder, firstSpark = {}, 0, nil
    for i, row in ipairs(NS.SchemaForPage("bars")) do
        if row.group == L["Bar"] then
            order[#order + 1] = row.path
            if row.subgroup == L["Border"] then lastBorder = i end
            if row.subgroup == L["Spark"] and not firstSpark then firstSpark = i end
        end
    end
    assertTrue(firstSpark ~= nil and lastBorder > 0, "both blocks are on the Bar tab")
    assertTrue(firstSpark > lastBorder, "every Spark row is declared after the Border block")
    assertEqual(order[#order], "container.bars.sparkTimeless", "the tab closes on the Spark rows")
end)

test("bars: Bar opens on Size (Width, Height) ahead of Fill, with paths unchanged (S-1)", function()
    local NS, _, P, ws = bars()
    local L = NS.L
    local pre = "container.bars."
    -- Bar is the first (and default-active) tab, so it is drawn by bars()'s own show.
    local rows = P.rowWidgets(ws, "bars", L["Bar"])
    assertTrue(rows[1] ~= nil, "the Bar tab drew rows")
    -- Width and Height render first, ahead of Fill's first control.
    assertEqual(rows[1].labelText, NS.FindSchemaRow(pre .. "width").label)
    assertEqual(rows[2].labelText, NS.FindSchemaRow(pre .. "height").label)
    -- red under: the row moved and its stored path changed with it
    assertEqual(NS.FindSchemaRow(pre .. "width").subgroup, L["Size"])
    assertEqual(NS.FindSchemaRow(pre .. "height").subgroup, L["Size"])
    local slider = P.row(ws, pre .. "width")
    slider:__fire("OnMouseUp", 250)
    assertEqual(NS.Database.FindContainer(1).bars.width, 250)
end)

test("bars: Width writes the selected container, and the page re-reads after the banner moves", function()
    local NS, _, P, ws = bars()
    local slider = P.row(ws, "container.bars.width")
    assertEqual(slider.type, "Slider")
    slider:__fire("OnMouseUp", 300)
    -- red under: the row resolving against anything but the selection
    assertEqual(NS.Database.FindContainer(1).bars.width, 300)
    assertEqual(NS.Database.FindContainer(2).bars.width, NS.CONTAINER_TEMPLATE.bars.width)
    -- #6: container 2 is drawn as icons, so its rail offers no Bars. Move the band to a bars container.
    NS.SetByPath("container.style", "bars", 3)
    P.banner(NS.Helpers.__pageCtx.bars):__fire("OnValueChanged", 3)
    ws = P.show("Bars")
    assertEqual(P.row(ws, "container.bars.width").value, NS.CONTAINER_TEMPLATE.bars.width, "container 3's width")
end)

test("bars: a confirmed fill color is stored on the selected container, as a table of its own", function()
    -- General is the first (and default-active) tab, so it is drawn by bars()'s own show.
    local NS, _, P, ws = bars()
    local cp = P.row(ws, "container.bars.barColor")
    assertEqual(cp.type, "ColorPicker")
    cp:__fire("OnValueConfirmed", 0.1, 0.2, 0.3, 0.4)
    local c = NS.Database.FindContainer(1).bars.barColor
    -- red under: the swatch writing another path, or the stored color aliasing the template's
    assertNear(c.r, 0.1)
    assertNear(c.g, 0.2)
    assertNear(c.b, 0.3)
    assertNear(c.a, 0.4)
    assertTrue(c ~= NS.CONTAINER_TEMPLATE.bars.barColor)
    assertEqual(NS.Database.FindContainer(2).bars.barColor.r, NS.CONTAINER_TEMPLATE.bars.barColor.r)
end)

test("bars: Pandemic carries no dispel swatches, and Color by points at the General page > Dispel colors (B-6)", function()
    local NS, _, P = bars()
    P.show("Bars")
    local ws = P.tab("bars", NS.L["Pandemic"])
    -- red under: the dispel rows still registered on the Bars page (they are profile-wide, G-3)
    for _, name in ipairs(NS.Constants.DISPEL_TYPES) do
        assertEqual(NS.FindSchemaRow("dispelColors." .. name).page, "general", name)
    end
    assertEqual(#P.all(ws, "ColorPicker"), 2, "the pandemic-window time and highlight colors only")
    -- red under: the tooltip sending the player to a tab rather than the General page > Dispel colors
    local desc = NS.FindSchemaRow("container.bars.colorMode").desc
    assertTrue(desc:find("the General page > Dispel colors", 1, true) ~= nil, desc)
    -- red under: the tooltip implying a typeless debuff is rare, citing Mystic Touch alone (feedback #7,
    -- smoke batch 2 item 2: many class debuffs have no dispel type)
    assertTrue(desc:find("many debuffs have no dispel type", 1, true) ~= nil, desc)
    assertTrue(desc:find("Judgment or Consecration", 1, true) ~= nil, desc)
end)

-- ── Pandemic (smoke batch 2, B2-1) ────────────────────────────────────────────────────────────
-- The owner's call: "Running out" (the seconds-left time color) and "Refresh window" (the engine's
-- wash) are both named for the pandemic window, on a tab of their own. Labels only: the paths and
-- stored values are unchanged, so no migration.
local PANDEMIC = {
    { "expiringColorOn", "Time color", "Recolor the time in the pandemic window" },
    { "expiringThreshold", "Time color", "Pandemic window (seconds left)" },
    { "expiringColor", "Time color", "Pandemic-window time color" },
    { "pandemic", "Highlight", "Highlight the pandemic window" },
    { "pandemicColor", "Highlight", "Pandemic-window highlight color" },
}

test("bars: the Pandemic tab holds the time color and the highlight, in pandemic-window words, paths unchanged (B2-1)", function()
    local NS, _, P = bars()
    local want, keys = {}, P.tabKeys("bars")
    for _, k in ipairs(keys) do
        -- red under: the old tab still drawn beside the new one
        assertTrue(k ~= "Highlights", "no Highlights tab")
    end
    local ws = P.tab("bars", "Pandemic")
    for i, spec in ipairs(PANDEMIC) do
        local row = NS.FindSchemaRow("container.bars." .. spec[1])
        -- red under: the row still on Highlights, under Running out / Refresh window, or its old label
        assertEqual(row.group, "Pandemic", spec[1])
        assertEqual(row.subgroup, spec[2], spec[1])
        assertEqual(row.label, spec[3], spec[1])
        local text = (row.label .. " " .. (row.desc or row.tooltip or "")):lower()
        assertTrue(not text:find("running out", 1, true) and not text:find("refresh window", 1, true)
            and not text:find("running-out", 1, true) and not text:find("refresh-window", 1, true), spec[1])
        want[i] = spec[3]
    end
    local got = {}
    for i, w in ipairs(P.rowWidgets(ws, "bars", "Pandemic")) do got[i] = w.labelText end
    assertEqual(table.concat(got, "|"), table.concat(want, "|"), "drawn in order on the Pandemic tab")
    assertTrue(P.find(ws, "Heading", "Time color") ~= nil, "the time color subsection")
    assertTrue(P.find(ws, "Heading", "Highlight") ~= nil, "the highlight subsection")
    -- red under: a moved row writing a renamed path
    P.row(ws, "container.bars.expiringThreshold"):__fire("OnMouseUp", 7)
    assertEqual(NS.Database.FindContainer(1).bars.expiringThreshold, 7)
end)

test("bars: the Bar tab's Background offers Color by beside the background, writing bgColorMode (feedback #7)", function()
    -- Bar is the first (and default-active) tab, so it is drawn by bars()'s own show.
    local NS, _, P, ws = bars()
    local row = NS.FindSchemaRow("container.bars.bgColorMode")
    -- red under: no bgColorMode row
    assertTrue(row ~= nil and row.subgroup == NS.L["Background"], "a Background row")
    -- Fill's Color by and Background's share the label on one tab now; Background's is drawn second.
    local found = {}
    for _, w in ipairs(P.rowWidgets(ws, "bars", NS.L["Bar"])) do
        if w.type == "Dropdown" and w.labelText == row.label then found[#found + 1] = w end
    end
    assertEqual(#found, 2, "Fill's Color by, then Background's")
    local dd = found[2]
    assertEqual(table.concat(dd.order, ","), "static,dispel")
    dd:__fire("OnValueChanged", "dispel")
    assertEqual(NS.Database.FindContainer(1).bars.bgColorMode, "dispel")
    local tip = row.tooltip or row.desc
    assertTrue(tip:find("many debuffs have no dispel type", 1, true) ~= nil, "the tooltip says typeless debuffs are common")
    assertTrue(tip:find("Judgment or Consecration", 1, true) ~= nil, tip)
    assertEqual(NS.CONTAINER_TEMPLATE.bars.bgColorMode, "static", "one color by default")
end)

test("pages: every Border style row says Solid redraws at once and another texture after a /reload (B2-3)", function()
    local NS = T.NS
    local tip = NS.L["The border texture. Solid redraws at once; any other texture, and a new thickness for one, reaches the aura buttons already on screen after a /reload."]
    for _, path in ipairs({ "container.bars.borderStyle", "container.bars.iconBorderStyle",
        "container.icons.borderStyle", "container.text.iconBorderStyle" }) do
        local row = NS.FindSchemaRow(path)
        -- red under: the library's own "The border texture." (a live button keeps its old backdrop
        -- until a rebuild, modules/Style_Border.lua's ApplyBorder, and nothing said so)
        assertEqual(row and (row.tooltip or row.desc), tip, path)
    end
end)

test("bars: Defaults restores the selected container's bar look and leaves its icon look alone", function()
    local NS, _ = bars()
    NS.SetByPath("container.bars.width", 300, 1)
    NS.SetByPath("container.bars.name.fontSize", 20, 1)
    NS.SetByPath("container.icons.width", 50, 1)
    NS.Helpers.__pageCtx.bars.panel.defaultsOnClick()
    local c1 = NS.Database.FindContainer(1)
    -- red under: the Bars Defaults reaching the Icons page's rows (or missing its own nested ones)
    assertEqual(c1.bars.width, NS.CONTAINER_TEMPLATE.bars.width)
    assertEqual(c1.bars.name.fontSize, NS.CONTAINER_TEMPLATE.bars.name.fontSize)
    assertEqual(c1.icons.width, 50)
end)

-- ── item 020 (settings layout) ───────────────────────────────────────────────────────────────

test("pages: every text-element tab opens on its Show switch, alone and unheaded, ahead of the Font block (AUR-L12, AUR-L13)", function()
    local NS = fresh()
    local L = NS.L
    local TABS = {
        bars  = { ["name"] = L["Name text"], ["time"] = L["Time text"], ["stacks"] = L["Stack text"] },
        icons = { ["time"] = L["Time text"], ["stacks"] = L["Stack text"] },
    }
    for page, leaves in pairs(TABS) do
        for leaf, group in pairs(leaves) do
            local first
            for _, row in ipairs(NS.Schema) do
                if row.page == page and row.group == group then first = first or row end
            end
            local where = page .. " " .. leaf
            -- red under: Show left as the seventh row, under the font rows it governs
            assertEqual(first.path, ("container.%s.%s.show"):format(page, leaf), where .. ": Show first")
            assertTrue(first.subgroup == nil and first.solo == true, where .. ": alone on its line, unheaded")
            -- red under: Placement's Anchor still sharing the Layout tab's old name
            assertEqual(NS.FindSchemaRow(("container.%s.%s.point"):format(page, leaf)).label, L["Anchor point"], where)
        end
    end
    -- AUR-L20: the glow's nudges read like every other offset in the addon
    assertEqual(NS.FindSchemaRow("container.text.glowX").label, L["X offset"])
    assertEqual(NS.FindSchemaRow("container.text.glowY").label, L["Y offset"])
end)

test("bars: the Name text tab draws Show above the Font heading, with no heading over it (AUR-L12)", function()
    local NS, m = fresh()
    local P = pages(NS, m)
    NS.Helpers.SelectContainer(1)
    P.show("Bars")
    local ws = P.tab("bars", NS.L["Name text"])
    local show, font, firstHeading
    for i, w in ipairs(ws) do
        if w == P.row(ws, "container.bars.name.show") then show = i end
        if w.type == "Heading" then
            firstHeading = firstHeading or i
            if w.text == NS.L["Font"] then font = i end
        end
    end
    assertTrue(show ~= nil and font ~= nil and show < font and show < firstHeading, "Show, then the Font heading")
end)

test("bars: the rows under Show spark, Show and Glow behind the text say what they need, and Spark width dims (LibKa0s#135 AuraMaster S-4)", function()
    local NS, _, P = bars()
    local L = NS.L
    local function tip(path)
        local row = NS.FindSchemaRow(path)
        return tostring(row and (row.tooltip or row.desc))
    end
    local function needs(path, label)
        local t = tip(path)
        -- red under: the row without options-ui-§21's dependent tail
        assertTrue(t:sub(-#(" Needs " .. label .. ".")) == " Needs " .. label .. ".", path .. ": " .. t)
    end
    needs("container.bars.sparkWidth", L["Show spark"])
    needs("container.bars.sparkColor", L["Show spark"])
    needs("container.bars.useClassColorSpark", L["Show spark"])
    -- The composed Font block's leaves (font, fontSize): Bars has three text tabs, Icons two.
    for _, leaf in ipairs({ "name", "time", "stacks" }) do
        needs("container.bars." .. leaf .. ".font", L["Show"])
        needs("container.bars." .. leaf .. ".fontSize", L["Show"])
    end
    for _, leaf in ipairs({ "time", "stacks" }) do
        needs("container.icons." .. leaf .. ".font", L["Show"])
        needs("container.icons." .. leaf .. ".fontSize", L["Show"])
    end
    for _, key in ipairs({ "glowColor", "useClassColorGlow", "glowIntensity", "glowThickness", "glowX", "glowY" }) do
        needs("container.text." .. key, L["Glow behind the text"])
    end
    -- Spark width dims with Show spark off and comes back with it on; the swatch never dims.
    NS.SetByPath("container.bars.spark", false, 1)
    local ws = P.show("Bars")
    -- red under: sparkWidth without its disabledIf
    assertTrue(P.row(ws, "container.bars.sparkWidth").disabled, "dimmed while the spark is off")
    NS.SetByPath("container.bars.spark", true, 1)
    ws = P.show("Bars")
    assertFalse(P.row(ws, "container.bars.sparkWidth").disabled and true or false, "live while it is on")
end)
