local _, NS = ...

-- settings/Icons.lua — how a container drawn as ICONS looks (modules/Style_Icons.lua draws it).
--
--     band   [Container ▾]
--     [ General ][ Border ][ Time text ][ Stack text ][ Pandemic ]
--
-- Same rules as settings/Bars.lua: composed font and border blocks, a class-color companion on every
-- color, resolved to the class of the container's unit and snapshotted per apply, and palette
-- swatches (the pandemic window's time and highlight colors) exempt.
--
-- S-1: Bars folded its Size tab (two sliders) into a renamed General tab. This page kept a Size tab of
-- its own (width, height, zoom), because folded into Border or Cooldown it would have landed
-- arbitrarily. Item 020 (AUR-L15) answers that worry with a subsection instead: the first tab is
-- General, as on Bar style and Text style, holding Size and then Cooldown, each under its own heading,
-- so the icon's box and its swipe, the icon's core look, are one tab. It is a GROUP change only: the
-- library partitions a section's strip by group, so the Cooldown rows keep their declaration place
-- after Border and still draw under Size.
--
--     Border   [Show border] / [Border style] [Border thickness (px)] / ... / [Color the border by
--              dispel type], under no heading of its own (the tab names it)

local L = NS.L
local H = NS.Helpers
local C = NS.Constants

local PAGE = "icons"
local P = "container.icons."
local UNIT = { source = "unit" }

local G_GENERAL, G_BORDER = L["General"], L["Border"]
local S_SIZE, S_CD = L["Size"], L["Cooldown"]
local G_TIME, G_STACK, G_PANDEMIC = L["Time text"], L["Stack text"], L["Pandemic"]
local S_TIME, S_HIGHLIGHT = L["Time color"], L["Highlight"]

local POINTS = NS.Choices(C.POINTS, C.POINT_LABELS)
local JUSTIFY = NS.Choices(C.JUSTIFY, C.JUSTIFY_LABELS)

NS.RegisterSchemaRows({
    { path = P .. "width", page = PAGE, group = G_GENERAL, subgroup = S_SIZE, type = "number", min = 8, max = 128, step = 1,
      label = L["Width (px)"], desc = L["The width of one icon."] },
    { path = P .. "height", page = PAGE, group = G_GENERAL, subgroup = S_SIZE, type = "number", min = 8, max = 128, step = 1,
      label = L["Height (px)"], desc = L["The height of one icon. A non-square icon is cropped, never squashed."] },
    { path = P .. "zoom", page = PAGE, group = G_GENERAL, subgroup = S_SIZE, type = "number", min = NS.ICON_CROP, max = 0.3, step = 0.01,
      label = L["Icon zoom"],
      desc = L["How much is cut off each edge of the icon: 0.10 is a tenth. The lowest value already hides the art's own border."] },
})

-- No `subgroup`: the tab holds one subject, the icon's border, and a heading would only restate the
-- tab's name (options-ui-§7; settings rework 2026-12-09, D-2). The composer copies the spec's subgroup,
-- so a spec with none draws its rows unheaded.
local border = H.BorderGroup({
    prefix = P, page = PAGE, group = G_BORDER, show = true, classColor = UNIT, fromSkin = "icon",
    extra = {
        NS.FollowRow(P .. "borderColorFromSkin", L["Draw this border in the skin's border color. The Border color swatch is not read while this is on, and Use class color comes first."]),
        { path = P .. "dispelBorder", type = "bool", label = L["Color the border by dispel type"],
          desc = L["Where a debuff has a dispel type, this border replaces yours in the dispel color."] },
    },
})
-- A style other than Solid is a backdrop, which a live button's secret size keeps from redrawing
-- (modules/Style_Border.lua's ApplyBorder, B2-3): the tooltip says when it shows.
for _, row in ipairs(border) do
    if row.path == P .. "borderSize" then NS.IconBorderSizeRow(row) end
    if row.path == P .. "borderStyle" then NS.RowWords(row, L["The border texture. Solid redraws at once; any other texture, and a new thickness for one, reaches the aura buttons already on screen after a /reload."]) end
end
NS.RegisterSchemaRows(border)

-- All four rows are drawn by the swipe's own Cooldown frame, which Show cooldown swipe hides
-- (modules/Style_Icons.lua): each says so (AUR-L16) and grays (settings review 2026-12-30, D-11).
local swipeOff, NEEDS_SWIPE = NS.UnlessOn(P .. "cooldown"), L["Needs Show cooldown swipe."]
NS.RegisterSchemaRows({
    { path = P .. "cooldown", page = PAGE, group = G_GENERAL, subgroup = S_CD, type = "bool",
      label = L["Show cooldown swipe"], desc = L["Shade the icon as the aura runs out."] },
    { path = P .. "cooldownReverse", page = PAGE, group = G_GENERAL, subgroup = S_CD, type = "bool",
      disabledIf = swipeOff, tail = NEEDS_SWIPE,
      label = L["Reverse the swipe"], desc = L["Shade what has elapsed rather than what remains."] },
    { path = P .. "cooldownEdge", page = PAGE, group = G_GENERAL, subgroup = S_CD, type = "bool",
      disabledIf = swipeOff, tail = NEEDS_SWIPE,
      label = L["Draw the swipe's edge"], desc = L["A bright line along the swipe's edge."] },
    { path = P .. "swipeAlpha", page = PAGE, group = G_GENERAL, subgroup = S_CD, type = "number", min = 0, max = 1, step = 0.05,
      disabledIf = swipeOff, tail = NEEDS_SWIPE,
      isPercent = true, label = L["Swipe opacity"], desc = L["Opacity of the shaded part of the icon."] },
    { path = P .. "blizzardNumbers", page = PAGE, group = G_GENERAL, subgroup = S_CD, type = "bool",
      disabledIf = swipeOff, tail = NEEDS_SWIPE, label = L["Blizzard countdown numbers"],
      desc = L["Also show the game's own countdown on the icon, as well as the time text."] },
})

local function textRows(leaf, group, extras)
    local prefix = P .. leaf .. "."
    local off, tail = NS.UnlessOn(prefix .. "show"), L["Needs Show."]
    -- The Show switch first, alone on its line and unheaded, above the rows it governs (item 020,
    -- AUR-L12; Layout > Label already led with Show name label). Declared ahead of the composed Font
    -- block, which stays contiguous (options-ui-§16).
    NS.RegisterSchemaRows({
        { path = prefix .. "show", page = PAGE, group = group, type = "bool", solo = true,
          label = L["Show"], desc = L["Draw this text."] },
    })
    -- Every row below does nothing while Show is off, so each tooltip ends "Needs Show." (options-ui-§21;
    -- the composer writes it on its own rows) and each grays but the swatch (settings review
    -- 2026-12-30, D-6).
    local font = H.FontGroup({
        prefix = prefix, page = PAGE, group = group, subgroup = L["Font"], classColor = UNIT, fromSkin = true,
        flagsFromSkin = true, extra = NS.FontFollowRows(prefix, tail), needs = L["Show"],
    })
    NS.GrayRows(font, off)
    NS.RegisterSchemaRows(font)
    local rows = {
        { path = prefix .. "justify", page = PAGE, group = group, subgroup = L["Placement"], type = "string",
          values = JUSTIFY, label = L["Justify"], desc = L["How the text lines up within its space."] },
        { path = prefix .. "point", page = PAGE, group = group, subgroup = L["Placement"], type = "string",
          values = POINTS, label = L["Anchor point"], desc = L["Where on the icon the text is anchored."] },
        { path = prefix .. "x", page = PAGE, group = group, subgroup = L["Placement"], type = "number",
          min = -100, max = 100, step = 1, startsLine = true, label = L["X offset"], desc = L["Horizontal nudge, in pixels."] },
        { path = prefix .. "y", page = PAGE, group = group, subgroup = L["Placement"], type = "number",
          min = -100, max = 100, step = 1, label = L["Y offset"], desc = L["Vertical nudge, in pixels."] },
    }
    for _, r in ipairs(extras or {}) do
        r.page, r.group = PAGE, group
        rows[#rows + 1] = r
    end
    for _, row in ipairs(rows) do row.tail = tail end
    NS.GrayRows(rows, off)
    NS.RegisterSchemaRows(rows)
end

textRows("time", G_TIME, {
    { path = P .. "timeFormat", subgroup = L["Countdown"], type = "string",
      values = NS.Choices(C.TIME_FORMATS, C.TIME_FORMAT_LABELS), label = L["Time format"],
      desc = L["How the remaining time is written."] },
})
textRows("stacks", G_STACK)

-- The Pandemic tab (smoke batch 2, B2-1): the same two subsections as settings/Bars.lua's, which
-- replaced the Highlights tab. Labels only: paths and stored values unchanged.
NS.RegisterSchemaRows({
    { path = P .. "expiringColorOn", page = PAGE, group = G_PANDEMIC, subgroup = S_TIME, type = "bool",
      label = L["Recolor the time in the pandemic window"],
      desc = L["Turn the time text another color in the pandemic window: the last seconds, set below."] },
    { path = P .. "expiringThreshold", page = PAGE, group = G_PANDEMIC, subgroup = S_TIME, type = "number",
      min = 1, max = 60, step = 1, disabledIf = NS.UnlessOn(P .. "expiringColorOn"),
      label = L["Pandemic window (seconds left)"],
      desc = L["The pandemic window starts this many seconds before the aura ends."],
      tail = L["Needs Recolor the time in the pandemic window."] },
    -- Palette definitions (options-ui-§17 exemption): each identifies a state, not a player.
    { path = P .. "expiringColor", page = PAGE, group = G_PANDEMIC, subgroup = S_TIME, type = "color",
      startsLine = true, label = L["Pandemic-window time color"], desc = L["The time text's color in the pandemic window."],
      tail = L["Needs Recolor the time in the pandemic window."] },
    -- The window is the engine's to find (CustomAuraButton's pandemic window, a per-spell rule Lua
    -- cannot read); a placeholder flagged `pandemic` stands inside an invented one, so the wash and
    -- its color show in test mode (core/Constants.lua, TS-3).
    { path = P .. "pandemic", page = PAGE, group = G_PANDEMIC, subgroup = S_HIGHLIGHT, type = "bool",
      startsLine = true, label = L["Highlight the pandemic window"],
      desc = L["Wash the icon while the aura can be refreshed without losing any of its duration. The game finds this window for each spell; the seconds set above do not change it."] },
    { path = P .. "pandemicColor", page = PAGE, group = G_PANDEMIC, subgroup = S_HIGHLIGHT, type = "color",
      label = L["Pandemic-window highlight color"], desc = L["The highlight's color."],
      tail = L["Needs Highlight the pandemic window."] },
})

NS.RegisterContainerSection(PAGE, L["Icon style"], {
    style   = "icons",
    tooltip = L["How this container's icons look."],
})
