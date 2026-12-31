local _, NS = ...

-- settings/Bars.lua — how a container drawn as BARS looks (modules/Style_Bars.lua draws it).
--
--     band   [Container ▾]
--     [ Bar ][ Name text ][ Time text ][ Stack text ][ Icon ][ Pandemic ]
--
-- A section of the Containers page (#6): its nav rail lists Bars only for a container drawn as bars,
-- so these rows are never drawn for a container whose style leaves them unused.
--
-- The font, border, bar and background blocks are COMPOSED (options-ui-§16) — contiguous, in canonical order,
-- with anything extra appended after the block — and every color row has its class-color companion
-- (options-ui-§17), declared `source = "unit"`: the class is that of the unit the container tracks,
-- snapshotted once per apply (modules/Container.lua's SnapshotClass, modules/Style.lua's
-- Style.Color), so a player container reads the player's. The two pandemic-window swatches are PALETTE
-- definitions — one color per state — and carry no companion, the one exemption options-ui-§17 makes. The
-- dispel type colors are the profile's, on General → Dispel colors (settings/GeneralSpells.lua).

local L = NS.L
local H = NS.Helpers
local C = NS.Constants

local PAGE = "bars"
local P = "container.bars."
local UNIT = { source = "unit" }

local G_BAR, G_ICON = L["Bar"], L["Icon"]
local G_NAME, G_TIME, G_STACK, G_PANDEMIC = L["Name text"], L["Time text"], L["Stack text"], L["Pandemic"]
local S_TIME, S_HIGHLIGHT = L["Time color"], L["Highlight"]

local POINTS = NS.Choices(C.POINTS, C.POINT_LABELS)
local JUSTIFY = NS.Choices(C.JUSTIFY, C.JUSTIFY_LABELS)

-- ── Bar ───────────────────────────────────────────────────────────────────────────────────────
-- The bar's whole look on one tab, in options-ui-§16's block order: Size, Fill, Background, Border,
-- then the Spark effect (settings rework 2026-12-09, D-1). S-1 had already folded a two-slider Size tab
-- in here; the rework folds the old Background and border tab in too, which takes the strip to six
-- tabs, the most a rail entry may carry (options-ui-§13), and names the tab Bar (options-ui-§16, Q3).
-- The entry is itself the styled surface, with no switch, identity or acts of its own, so its first
-- tab is Bar and not General (options-ui-§13, "The first tab is General where it holds the basics").

NS.RegisterSchemaRows({
    { path = P .. "width", page = PAGE, group = G_BAR, subgroup = L["Size"], type = "number", min = 40, max = 600, step = 1,
      label = L["Width (px)"], desc = L["The width of one bar, icon included."] },
    { path = P .. "height", page = PAGE, group = G_BAR, subgroup = L["Size"], type = "number", min = 6, max = 80, step = 1,
      label = L["Height (px)"], desc = L["The height of one bar."] },
})

-- `fromSkin`: the composer's "Use the skin's texture" companion (bars.barTextureFromSkin, default on
-- from the template, X3), which draws the fill in the skin's `bar.texture` and dims the picker.
NS.RegisterSchemaRows(H.BarGroup({
    prefix = P, page = PAGE, group = G_BAR, subgroup = L["Fill"], classColor = UNIT, fromSkin = true,
    extra = {
        { path = P .. "colorMode", type = "string", values = NS.Choices(C.BAR_COLOR_MODES, C.BAR_COLOR_MODE_LABELS),
          label = L["Color by"], desc = L["One color, or each debuff's dispel type (colors on the General page > Dispel colors). Buffs and many debuffs have no dispel type, class debuffs such as Judgment or Consecration included: those keep the bar color."] },
        { path = P .. "drain", type = "string", values = NS.Choices(C.DRAIN_DIRECTIONS, C.DRAIN_DIRECTION_LABELS),
          label = L["Drains toward"], desc = L["Which end the bar empties toward as the aura runs out. A permanent aura draws a full bar."] },
        -- engine-only: it eases the engine's timer between its updates; a placeholder's fill is drawn
        -- once, at a fixed fraction, and never moves (tests/test_render_coverage.lua).
        { path = P .. "smooth", type = "bool", label = L["Smooth animation"], coverage = "engine-only",
          desc = L["Ease the bar between updates instead of stepping."] },
        NS.FollowRow(P .. "barColorFromSkin", L["Draw this bar's fill in the skin's bar color. The Bar color swatch is not read while this is on, and Use class color comes first."]),
    },
}))

-- The background is a bar group, not options-ui-§16's "group over a background": that clause is for
-- a surface with no texture, and this one has a live texture (modules/Style_Bars.lua paints it). The
-- composer's own tooltips describe a fill, so each row's is replaced, found by path.
-- Its own "Use the skin's texture" companion (bars.bgTextureFromSkin): the background follows the
-- skin's `bar.texture` apart from the fill.
local bg = H.BarGroup({
    prefix = P, page = PAGE, group = G_BAR, subgroup = L["Background"], classColor = UNIT, fromSkin = true,
    keys = { barTexture = "bgTexture", barAlpha = "bgAlpha", barColor = "bgColor", useClassColorBar = "useClassColorBg" },
    labels = { barTexture = L["Background texture"], barAlpha = L["Background opacity"], barColor = L["Background color"] },
    -- feedback #7: the background colors by dispel type as the fill does, from the same palette.
    extra = {
        NS.FollowRow(P .. "bgColorFromSkin", L["Draw this bar's background in the skin's background color. The Background color swatch is not read while this is on, and Use class color comes first."]),
        { path = P .. "bgColorMode", type = "string", values = NS.Choices(C.BAR_COLOR_MODES, C.BAR_COLOR_MODE_LABELS),
          label = L["Color by"] },
    },
})
local BG_TOOLTIPS = {
    [P .. "bgTexture"] = L["The texture drawn behind the fill."],
    [P .. "bgAlpha"] = L["How opaque the background texture is."],
    [P .. "bgColor"] = L["The background color."] .. (H.CLASS_COLOR_NOTE and (" " .. H.CLASS_COLOR_NOTE) or ""),
    [P .. "useClassColorBg"] = L["Draw the background in the class color instead of the swatch beside it."],
    [P .. "bgColorMode"] = L["One color, or each debuff's dispel type (colors on the General page > Dispel colors). Buffs and many debuffs have no dispel type, class debuffs such as Judgment or Consecration included: those keep the background color."],
}
for _, row in ipairs(bg) do
    local words = BG_TOOLTIPS[row.path]
    if words then NS.RowWords(row, words) end
end
NS.RegisterSchemaRows(bg)
local border = H.BorderGroup({
    prefix = P, page = PAGE, group = G_BAR, subgroup = L["Border"], show = true, classColor = UNIT, fromSkin = "bar",
    extra = { NS.FollowRow(P .. "borderColorFromSkin", L["Draw this border in the skin's border color. The Border color swatch is not read while this is on, and Use class color comes first."]) },
})
for _, row in ipairs(border) do
    if row.path == P .. "borderStyle" then NS.RowWords(row, L["The border texture. Solid redraws at once; any other texture, and a new thickness for one, reaches the aura buttons already on screen after a /reload."]) end
end
NS.RegisterSchemaRows(border)

-- The Spark, after the Border block: an effect closes the tab's block order (options-ui-§16). The
-- rows under Show spark do nothing while it is off, so each tooltip ends "Needs Show spark."
-- (options-ui-§21, LibKa0s#135 AuraMaster S-4): by hand on the width and the last switch, through the
-- composer's `needs` on the color pair. Those two dim with it; the swatch never does (anti-pattern #74).
local sparkOff = NS.UnlessOn(P .. "spark")
NS.RegisterSchemaRows({
    { path = P .. "spark", page = PAGE, group = G_BAR, subgroup = L["Spark"], type = "bool",
      label = L["Show spark"], desc = L["A bright line at the bar's moving edge."] },
    { path = P .. "sparkWidth", page = PAGE, group = G_BAR, subgroup = L["Spark"], type = "number", min = 1, max = 32, step = 1,
      disabledIf = sparkOff,
      label = L["Spark width (px)"], desc = L["How wide the spark is."],
      tail = L["Needs Show spark."] },
})
-- `colorFromSkin = false`: no "Use the skin's color" companion (OptionsCompose minor 20 emits one by
-- default). The spark is a desaturated additive highlight on game art, under the A6 Leave, and no skin
-- token describes it (owner U-11, 2026-11-20).
NS.RegisterSchemaRows(H.ColorPair({
    prefix = P, page = PAGE, group = G_BAR, subgroup = L["Spark"], key = "sparkColor",
    companionKey = "useClassColorSpark", label = L["Spark color"], classColor = UNIT, colorFromSkin = false,
    needs = L["Show spark"],
}))
-- Off: a live bar's spark rides a clip frame bounded by the elapsed region, which a timeless aura
-- leaves empty (modules/Style_Bars.lua's wireSpark).
NS.RegisterSchemaRows({
    { path = P .. "sparkTimeless", page = PAGE, group = G_BAR, subgroup = L["Spark"], type = "bool", startsLine = true,
      disabledIf = sparkOff, label = L["Show spark on permanent auras"],
      desc = L["A permanent aura's bar is full and never moves. Turn this off to hide its spark; a timed bar's spark then sits just inside its moving edge."],
      tail = L["Needs Show spark."] },
})

-- ── Text ──────────────────────────────────────────────────────────────────────────────────────

--- One text element's tab: its Show switch, the composed font block, then where the text sits.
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
          values = POINTS, label = L["Anchor point"], desc = L["Where on the bar the text is anchored."] },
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

textRows("name", G_NAME)
textRows("time", G_TIME, {
    { path = P .. "timeFormat", subgroup = L["Countdown"], type = "string",
      values = NS.Choices(C.TIME_FORMATS, C.TIME_FORMAT_LABELS), label = L["Time format"],
      desc = L["How the remaining time is written."] },
})
textRows("stacks", G_STACK)

-- ── Icon ──────────────────────────────────────────────────────────────────────────────────────
-- Second-last in the strip, ahead of Pandemic (owner, 2026-09-20): the icon is an ornament beside
-- the bar rather than part of the bar itself, so it follows the bar's own look and its three text
-- elements. A tab's place is where its group is FIRST DECLARED — the library's
-- O.RenderTabbedSchema walks NS.SchemaForPage(pageKey) in declaration order and opens a tab the
-- first time it meets a group — so this block sits here, between the text rows and Pandemic, rather than
-- carrying an index of its own.

-- The rows a Hidden icon does not use are dropped (options-ui-§22, LibKa0s#67); the library watches
-- the position and re-renders the page.
local ICON_SHOWN = { path = P .. "icon", equals = { "LEFT", "RIGHT" } }

NS.RegisterSchemaRows({
    { path = P .. "icon", page = PAGE, group = G_ICON, subgroup = L["Size and position"], type = "string",
      values = NS.Choices(C.ICON_POSITIONS, C.ICON_POSITION_LABELS), label = L["Icon position"],
      desc = L["Where the aura's icon sits, or hide it."] },
    { path = P .. "iconSize", page = PAGE, group = G_ICON, subgroup = L["Size and position"], type = "number", min = 0, max = 80, step = 1,
      shownWhen = ICON_SHOWN, label = L["Icon size (px, 0 = bar height)"],
      desc = L["Width and height of the icon, in pixels. 0 makes it as tall as the bar."] },
    { path = P .. "iconGap", page = PAGE, group = G_ICON, subgroup = L["Size and position"], type = "number", min = 0, max = 20, step = 1,
      shownWhen = ICON_SHOWN, label = L["Icon spacing (px)"], desc = L["Gap between the icon and the bar, in pixels."] },
    { path = P .. "iconZoom", page = PAGE, group = G_ICON, subgroup = L["Size and position"], type = "number", min = NS.ICON_CROP, max = 0.3, step = 0.01,
      shownWhen = ICON_SHOWN, label = L["Icon zoom"],
      desc = L["How much is cut off each edge of the icon: 0.10 is a tenth. The lowest value already hides the art's own border."] },
})
-- The composed border block (options-ui-§16) on the icon's own leaves; modules/Style_Bars.lua draws
-- it around the icon's box and insets the art inside it.
local iconBorder = H.BorderGroup({
    prefix = P, page = PAGE, group = G_ICON, subgroup = L["Border"], show = true, classColor = UNIT, fromSkin = "icon",
    keys = { borderShow = "iconBorderShow", borderStyle = "iconBorderStyle", borderSize = "iconBorderSize",
             borderColor = "iconBorderColor", useClassColorBorder = "useClassColorIconBorder" },
    extra = { NS.FollowRow(P .. "iconBorderColorFromSkin", L["Draw this border in the skin's border color. The Border color swatch is not read while this is on, and Use class color comes first."]) },
})
-- A style other than Solid is a backdrop, which a live button's secret size keeps from redrawing
-- (modules/Style_Border.lua's ApplyBorder, B2-3): the Border style tooltips say when it shows.
for _, row in ipairs(iconBorder) do
    row.shownWhen = ICON_SHOWN
    if row.path == P .. "iconBorderSize" then NS.IconBorderSizeRow(row) end
    if row.path == P .. "iconBorderShow" then
        NS.RowWords(row, L["Draw a border around the icon; its art sits inside it."])
    end
    if row.path == P .. "iconBorderStyle" then NS.RowWords(row, L["The border texture. Solid redraws at once; any other texture, and a new thickness for one, reaches the aura buttons already on screen after a /reload."]) end
end
NS.RegisterSchemaRows(iconBorder)

-- ── Pandemic ──────────────────────────────────────────────────────────────────────────────────
-- Smoke batch 2, B2-1 (the owner's call): the seconds-left time color (once "Running out") and the
-- engine's refresh-window wash (once "Refresh window", on a Highlights tab) are both named for the
-- pandemic window, on this tab. Two subsections keep them apart: Time color is the player's own
-- seconds threshold; Highlight is the window the game finds per spell. Labels only: the paths and
-- stored values are unchanged.

NS.RegisterSchemaRows({
    { path = P .. "expiringColorOn", page = PAGE, group = G_PANDEMIC, subgroup = S_TIME, type = "bool",
      label = L["Recolor the time in the pandemic window"],
      desc = L["Turn the time text another color in the pandemic window: the last seconds, set below."] },
    { path = P .. "expiringThreshold", page = PAGE, group = G_PANDEMIC, subgroup = S_TIME, type = "number",
      min = 1, max = 60, step = 1, disabledIf = NS.UnlessOn(P .. "expiringColorOn"),
      label = L["Pandemic window (seconds left)"],
      desc = L["The pandemic window starts this many seconds before the aura ends."],
      tail = L["Needs Recolor the time in the pandemic window."] },
    -- Palette definition (options-ui-§17 exemption): identifies a state, not a player.
    { path = P .. "expiringColor", page = PAGE, group = G_PANDEMIC, subgroup = S_TIME, type = "color",
      startsLine = true, label = L["Pandemic-window time color"], desc = L["The time text's color in the pandemic window."],
      tail = L["Needs Recolor the time in the pandemic window."] },
    -- The window is the engine's to find (CustomAuraButton's pandemic window, a per-spell rule Lua
    -- cannot read); a placeholder flagged `pandemic` stands inside an invented one, so the wash and
    -- its color show in test mode (core/Constants.lua, TS-3).
    { path = P .. "pandemic", page = PAGE, group = G_PANDEMIC, subgroup = S_HIGHLIGHT, type = "bool",
      startsLine = true, label = L["Highlight the pandemic window"],
      desc = L["Wash the bar while the aura can be refreshed without losing any of its duration. The game finds this window for each spell; the seconds set above do not change it."] },
    { path = P .. "pandemicColor", page = PAGE, group = G_PANDEMIC, subgroup = S_HIGHLIGHT, type = "color",
      label = L["Pandemic-window highlight color"], desc = L["The highlight's color."],
      tail = L["Needs Highlight the pandemic window."] },
})

NS.RegisterContainerSection(PAGE, L["Bar style"], {
    style   = "bars",
    tooltip = L["How this container's bars look."],
})
