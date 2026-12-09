local _, NS = ...

-- modules/Style_Bars.lua — dressing one aura as a BAR.
--
--     [icon][ bar area ................................ ]
--            background texture across the whole area
--            fill: the remaining time, drains toward `drain`
--            spark at the fill's leading edge
--            name text · time text          stacks on the icon (or the bar)
--
-- THE FILL IS NOT THE STATUS BAR. The engine drives a StatusBar by ELAPSED time and we paint nothing
-- with it: its texture's edge only marks where the remaining time ends, and our own `fill` texture is
-- stretched from the bar's start to that edge. A timed aura therefore drains, and a timeless aura —
-- zero elapsed — draws a FULL bar, which is what a player expects of a permanent buff and what a bar
-- driven directly by remaining time cannot do (it would read zero and draw empty). The technique is
-- TinyBuffBars' (MIT), documented in docs/data-flow.md.
--
-- LOAD-BEARING POSITION: after modules/Style.lua, whose NS.Style this decorates at file scope.

local Style = NS.Style
local C = NS.Constants
local D = NS.CONTAINER_TEMPLATE

Style.Bars = Style.Bars or {}
local Bars = Style.Bars

--- Build the regions once. Every region is a DESCENDANT of the button — the engine rejects anything
--- else — and each lives on `frame.__am`, a table of ours on the button, tagged with the style that
--- built it (Style.RegionsFor).
local function build(frame)
    local am = {}
    frame.__am = am
    am.style = "bars"

    -- Plain frames, never BackdropTemplates: their sizes read secret once the engine lays the button
    -- out (Style.NewBorder, B2-3).
    am.border = Style.NewBorder(frame)
    am.border:SetAllPoints(frame)

    am.icon = frame:CreateTexture(nil, "ARTWORK")
    -- The icon's own border, around the icon's box; the art is inset inside it (layoutIcon).
    am.iconBorder = Style.NewBorder(frame)
    am.bg = frame:CreateTexture(nil, "BACKGROUND")

    -- The engine's StatusBar, invisible on purpose (see the file header).
    am.bar = CreateFrame("StatusBar", nil, frame)
    am.bar:SetStatusBarTexture(C.WHITE_TEXTURE)
    am.bar:SetStatusBarColor(1, 1, 1, 0)
    am.bar:SetMinMaxValues(0, 1)

    am.fill = am.bar:CreateTexture(nil, "ARTWORK")
    -- The gloss's bar (cause A3). S.BarGloss shines a status bar's own fill Texture, and am.bar's is
    -- the invisible elapsed part, so this second bar, full, lies exactly over am.fill: the part that
    -- draws. Its fill is clear too, and the library's gloss layer on it is the only thing it shows.
    -- Over the fill and under the borders and the text. Ours alone, so it is the one region here a
    -- skin registry may hold: S.BarGloss reads no geometry.
    am.sheen = CreateFrame("StatusBar", nil, am.bar)
    am.sheen:SetStatusBarTexture(C.WHITE_TEXTURE)
    am.sheen:SetStatusBarColor(1, 1, 1, 0)
    am.sheen:SetMinMaxValues(0, 1)
    am.sheen:SetValue(1)
    am.sheen:SetAllPoints(am.fill)
    -- The spark lives on a frame of its own, which clips it when a timeless aura must not show one
    -- (wireSpark).
    am.sparkClip = CreateFrame("Frame", nil, am.bar)
    am.spark = am.sparkClip:CreateTexture(nil, "OVERLAY")
    -- This art is a glow on a black field and must be drawn additively: BLEND paints its black matte
    -- as a box (feedback batch 8, a regression from batch 7 SP-1). applySurfaces pins the blend and
    -- the desaturation on every dress.
    am.spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")

    -- Text sits in its own frame above the bar, so it is never under the fill and never inherits an
    -- alpha set on the bar.
    am.text = CreateFrame("Frame", nil, frame)
    am.text:SetAllPoints(frame)

    -- Sibling frames made at one level stack in no promised order, so set it, bottom to top, each over
    -- the element root (core/Constants.lua's layers table, AUR-Z02): the bar, the spark's frame, the
    -- borders (their Solid strips lie inside the frame edge, over the bar's fill, which covers the
    -- whole bar area), the texts. Once, here, where every level is a fresh frame's own. The root's
    -- level is read off the fresh, unanchored bar (born at its parent + 1), never off the button,
    -- which the engine anchors and whose level can read secret (docs/midnight-quirks.md).
    local level, V = am.bar:GetFrameLevel() - 1, C.LAYERS.LEVEL
    am.bar:SetFrameLevel(level + V.FILL)
    am.sheen:SetFrameLevel(level + V.SPARK)
    am.sparkClip:SetFrameLevel(level + V.SPARK)
    am.border:SetFrameLevel(level + V.BORDER)
    am.iconBorder:SetFrameLevel(level + V.BORDER)
    am.text:SetFrameLevel(level + V.OVERLAY)
    am.name = am.text:CreateFontString(nil, "OVERLAY")
    am.time = am.text:CreateFontString(nil, "OVERLAY")
    am.stacks = am.text:CreateFontString(nil, "OVERLAY")

    -- The refresh-window ("pandemic") highlight: an additive wash the engine shows only while the aura
    -- can be refreshed without losing duration.
    am.pandemic = am.text:CreateTexture(nil, "BACKGROUND")
    am.pandemic:SetAllPoints(frame)
    am.pandemic:SetTexture(C.WHITE_TEXTURE)
    am.pandemic:SetBlendMode("ADD")
    am.pandemic:Hide()
    return am
end

--- The icon's side: its stored size, or the template's when that is missing; zero means the bar's
--- height (the shared helper in modules/Style.lua, on the bar's own leaves).
local function iconSizeFor(b, h)
    return Style.IconSizeFor(b, D.bars, h)
end

--- Lay the icon and the bar area out inside the element. The icon's box and its border are placed by
--- modules/Style.lua's Style.LayoutIcon, which the Text style shares.
local function layout(frame, am, b, h)
    local iconPos = b.icon or D.bars.icon
    local iconSize = iconSizeFor(b, h)
    local gap = tonumber(b.iconGap) or D.bars.iconGap

    am.icon:ClearAllPoints()
    am.bar:ClearAllPoints()
    am.bg:ClearAllPoints()

    if iconPos == "NONE" then
        am.icon:Hide()
        am.iconBorder:Hide()
        am.bar:SetAllPoints(frame)
    elseif iconPos == "RIGHT" then
        Style.LayoutIcon(frame, am, b, D.bars, "RIGHT", iconSize, "bar icon border")
        am.bar:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
        am.bar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(iconSize + gap), 0)
    else
        Style.LayoutIcon(frame, am, b, D.bars, "LEFT", iconSize, "bar icon border")
        am.bar:SetPoint("TOPLEFT", frame, "TOPLEFT", iconSize + gap, 0)
        am.bar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    end
    am.bg:SetAllPoints(am.bar)
end

--- Where the spark rides (B-3). By default: centered on the fill's moving edge, nothing clipped.
---
--- With `sparkTimeless` off on a LIVE bar it rides a clip frame bounded by the ELAPSED region — the
--- engine's status-bar texture — and sits wholly on that side of the edge. A timeless aura has zero
--- elapsed, so the clip frame has no width and the spark is clipped away; a timed bar's spark sits
--- just inside its moving edge. Geometry decides because nothing else can: no engine binding shows a
--- region by whether the aura has a duration, and Lua cannot read a secret one
--- (docs/superpowers/research/2026-09-13-aura-engine-notes.md Q5, whose in-game checks this rests
--- on). The clip frame reaches half the bar's height past each edge, so the double-height spark is
--- not cut. A preview has no timer driving that region; FillPreview hides a timeless spark itself.
---
--- The two modes differ only in position and clip; the spark is painted the same in both (feedback
--- batch 8 SP-1/SP-2). UI-CastingBar-Spark is additive art, a gold glow on a black field whose black
--- has alpha. Batch 7 SP-1 switched clip mode to normal (BLEND) blending to stop raw gold showing
--- over the half-transparent elapsed side, but BLEND paints that black field as a box taller than the
--- bar. So the blend is ADD in every mode, and the gold is taken out of the art instead: the texture
--- is desaturated, and its hue comes only from the player's `sparkColor`. Both are set per dress in
--- applySurfaces. Do not reintroduce BLEND.
local function wireSpark(am, b, edge, engine, h)
    local clip = am.sparkClip
    local right = b.drain == "right"
    clip:ClearAllPoints()
    am.spark:ClearAllPoints()
    if engine and not Style.OrTemplate(b.sparkTimeless, D.bars.sparkTimeless) then
        clip:SetPoint("TOPLEFT", edge, "TOPLEFT", 0, h / 2)
        clip:SetPoint("BOTTOMRIGHT", edge, "BOTTOMRIGHT", 0, -h / 2)
        clip:SetClipsChildren(true)
        local side = right and "RIGHT" or "LEFT"
        am.spark:SetPoint(side, edge, side, 0, 0)
    else
        clip:SetAllPoints(am.bar)
        clip:SetClipsChildren(false)
        am.spark:SetPoint("CENTER", am.fill, right and "LEFT" or "RIGHT", 0, 0)
    end
end

--- Point the fill and the spark at the status bar's moving edge, per drain direction.
local function wireFill(am, b, engine, h)
    local edge = am.bar:GetStatusBarTexture()
    am.fill:ClearAllPoints()
    if b.drain == "right" then
        -- Elapsed grows from the LEFT; remaining is the part right of the texture's right edge.
        am.bar:SetReverseFill(false)
        am.fill:SetPoint("TOPLEFT", edge, "TOPRIGHT", 0, 0)
        am.fill:SetPoint("BOTTOMRIGHT", am.bar, "BOTTOMRIGHT", 0, 0)
    else
        -- Elapsed grows from the RIGHT; remaining is the part left of the texture's left edge.
        am.bar:SetReverseFill(true)
        am.fill:SetPoint("TOPLEFT", am.bar, "TOPLEFT", 0, 0)
        am.fill:SetPoint("BOTTOMRIGHT", edge, "BOTTOMLEFT", 0, 0)
    end
    wireSpark(am, b, edge, engine, h)
end

--- Paint one surface (the fill or the background) its color and its `opacity`. A live surface colored
--- by dispel type takes its own color here and the engine's tint over it; a PREVIEW one stands in with
--- the profile's Magic color only until Bars.FillPreview repaints it in its placeholder's own type
--- (previewDispelPaint). The tint is part of the dress, so a later static dress is never left tinted.
--- A static surface keeps its color's alpha on the color and
--- the opacity on the region. A dispel-colored one paints its color opaque and carries the opacity
--- times the color's alpha on the region (smoke batch 2, item 4): the engine's tint paints the map's
--- RGB at alpha 1 (Style.DispelColorMap), so an alpha on the color would be lost. Both are plain
--- config numbers, never an engine value.
local function paintSurface(tex, mode, stored, useClass, preview, opacity)
    local r, g, bl, a = Style.Color(stored, useClass)
    a = a or 1
    if mode ~= "dispel" then
        tex:SetVertexColor(r, g, bl, a)
        tex:SetAlpha(opacity)
        return
    end
    local dc = preview and Style.ProfileDispelColors()
    local m = dc and dc.Magic
    if m then r, g, bl = m.r or 1, m.g or 1, m.b or 1 end
    tex:SetVertexColor(r, g, bl, 1)
    tex:SetAlpha(opacity * a)
end

--- The color the fill draws: the skin's `bar.fill` while "Use the skin's color" is on. A class color
--- comes first (Style.Followed), and a dispel tint goes over it on the engine's side.
local function fillColor(b)
    return Style.Followed(b.barColor, Style.OrTemplate(b.barColorFromSkin, D.bars.barColorFromSkin) == true,
        "bar.fill", b.useClassColorBar)
end

--- The color the background draws: the skin's `bar.bg`, by the same rules.
local function bgColor(b)
    return Style.Followed(b.bgColor, Style.OrTemplate(b.bgColorFromSkin, D.bars.bgColorFromSkin) == true,
        "bar.bg", b.useClassColorBg)
end

--- Paint the fill and show it. The fill is shown every dress: the engine's no-aura pass hides a
--- dispel texture, and clearing the binding does not show it again.
local function paintFill(am, b, preview)
    local fromSkin = Style.OrTemplate(b.barTextureFromSkin, D.bars.barTextureFromSkin) == true
    local key = Style.SkinKey("bar.texture", b.barTexture, fromSkin)
    am.fill:SetTexture(Style.Fetch("statusbar", key, C.FALLBACK_TEXTURE))
    paintSurface(am.fill, b.colorMode, fillColor(b), b.useClassColorBar, preview,
        tonumber(b.barAlpha) or D.bars.barAlpha)
    am.fill:Show()
    -- The gloss belongs to the skin's texture, so a player's own texture stays plain. Every dress:
    -- the companion may have moved; a skin change alone needs no call.
    NS.Skin.BarGloss(am.sheen, fromSkin)
end

--- Paint the surfaces: the fill, the background, the border and the spark. Each surface's opacity
--- multiplies onto its color's own alpha, so a color's alpha still applies (paintSurface). The background colors by
--- dispel type as the fill does (feedback #7) and is shown every dress for the same reason.
local function applySurfaces(am, b, preview)
    paintFill(am, b, preview)

    -- The background follows the skin's `bar.texture` too, under its own companion: the skin has no
    -- background-texture token, and the player's background color still tints it.
    local bgKey = Style.SkinKey("bar.texture", b.bgTexture, Style.OrTemplate(b.bgTextureFromSkin, D.bars.bgTextureFromSkin))
    am.bg:SetTexture(Style.Fetch("statusbar", bgKey, C.FALLBACK_TEXTURE))
    paintSurface(am.bg, b.bgColorMode, bgColor(b), b.useClassColorBg, preview,
        tonumber(b.bgAlpha) or D.bars.bgAlpha)
    am.bg:Show()
    -- The color an untyped placeholder keeps (previewDispelPaint), taken HERE, inside the dress, where
    -- the container's class snapshot is set: FillPreview runs after Style.Element has cleared it.
    if preview then
        am.fillNone = Style.CurveColor(fillColor(b), b.useClassColorBar)
        am.bgNone = Style.CurveColor(bgColor(b), b.useClassColorBg)
    end

    -- Guarded (B2-3): a refused border costs the border, never Bars.Bind after it.
    local style, size, color, show = Style.BorderLook(b, D.bars, Style.BORDER_BAR)
    Style.GuardedBorder("bar border", am.border, show, style, size, color, b.useClassColorBorder)

    am.spark:SetShown(b.spark ~= false)
    am.spark:SetVertexColor(Style.Color(b.sparkColor, b.useClassColorSpark))
    am.spark:SetDesaturated(true)   -- a neutral glow: the hue comes only from sparkColor
    am.spark:SetBlendMode("ADD")    -- one blend for every mode; never BLEND (see wireSpark)
end

--- The width of the bar area: the element (`w` x `h`) minus the icon and its gap.
local function barAreaWidth(b, w, h)
    if b.icon == "NONE" then return w end
    return w - iconSizeFor(b, h) - (tonumber(b.iconGap) or D.bars.iconGap)
end

--- Whether a text block leaves its text shown (a missing block does).
local function textShown(t)
    return t == nil or t.show ~= false
end

--- The box a time text takes beside the name: the measured width of the widest string its format
--- writes in its font (Style.TimeTextWidth, B4), or, where nothing can be measured, the ems budget
--- (C.TIME_TEXT_EMS; a format this build does not know gets the widest). Plus its offset, which
--- Style.ApplyText takes back off, so an offset moves the text and never narrows its box; never wider
--- than the bar area.
local function timeBoxWidth(b, area)
    local t = b.time or {}
    local width = Style.TimeTextWidth(t, D.bars.time, b.timeFormat)
    if not width then
        local size = select(2, Style.FontKey(t, D.bars.time))
        width = size * (C.TIME_TEXT_EMS[b.timeFormat] or C.TIME_TEXT_EMS.long)
    end
    return math.min(area, math.ceil(width) + math.abs(tonumber(t.x) or 0))
end

--- Dress the name, time and stack texts, each boxed to its host so its justification shows, and show
--- each one its settings leave on.
local function applyTexts(am, b, w, h)
    local area = barAreaWidth(b, w, h)
    local nameStops = b.name and b.time and textShown(b.name) and textShown(b.time)
    Style.ApplyText(am.name, b.name, am.bar, D.bars.name, area)
    -- While the name stops short of it, the time takes a box of its own format's width: one across
    -- the bar would put its left edge at the bar's start and leave the name no room.
    Style.ApplyText(am.time, b.time, am.bar, D.bars.time, nameStops and timeBoxWidth(b, area) or area)
    local onIcon = b.icon ~= "NONE"
    Style.ApplyText(am.stacks, b.stacks, onIcon and am.icon or am.bar, D.bars.stacks,
        onIcon and iconSizeFor(b, h) or area)
    -- The name stops short of the time's box rather than running under it; the second anchor
    -- overrides the name's own box.
    if nameStops then am.name:SetPoint("RIGHT", am.time, "LEFT", -4, 0) end
    am.name:SetShown(textShown(b.name))
    am.time:SetShown(textShown(b.time))
    am.stacks:SetShown(textShown(b.stacks))
end

function Bars.Apply(frame, cfg, engine)
    local b = cfg.bars or {}
    local w, h = Style.ElementSize(cfg)
    local am = Style.RegionsFor(frame, "bars", build)
    -- Before anything is painted or bound: a binding run with a stale dispel texture still listed
    -- would re-tint the fill after the static color (B-4).
    if engine then Style.ClearAdditiveBindings(frame) end

    frame:SetSize(w, h)
    layout(frame, am, b, h)
    applySurfaces(am, b, not engine)
    wireFill(am, b, engine, h)
    am.spark:SetSize(tonumber(b.sparkWidth) or D.bars.sparkWidth, h * 2)
    applyTexts(am, b, w, h)

    am.pandemic:SetVertexColor(Style.Color(b.pandemicColor, false))

    if engine then
        Bars.Bind(frame, am, cfg, b)
    end
end

--- AddDispelTypeTexture's options for a surface colored by dispel type: shown for every aura, our own
--- texture kept (PreserveAsset), tinted from the profile's palette, and an aura with no dispel type in
--- the surface's own `fallback` color (Style.DispelColorMap).
local function dispelTint(Compat, palette, fallback)
    return {
        showAlways = true, showWithoutDispelType = true,
        style = Compat.DispelStyle("PreserveAsset"),
        customDispelColorMap = Style.DispelColorMap(palette, fallback),
    }
end

--- Hand the regions to the engine. Every call is guarded (Style.Bind). The two ADDITIVE bindings only
--- add here: Bars.Apply has already cleared them, before any binding (Style.ClearAdditiveBindings).
function Bars.Bind(frame, am, cfg, b)
    local Compat = NS.Compat
    Style.Bind(frame, "SetDurationBar", am.bar, {
        direction = Compat.TimerDirection("elapsed"),
        interpolation = Compat.Interpolation(b.smooth),
    })
    if b.icon ~= "NONE" then Style.Bind(frame, "SetIcon", am.icon) end
    if b.name == nil or b.name.show ~= false then Style.Bind(frame, "SetSpellName", am.name) end
    if b.time == nil or b.time.show ~= false then Style.BindDurationText(frame, am.time, b, D.bars) end
    if b.stacks == nil or b.stacks.show ~= false then Style.Bind(frame, "SetApplicationCount", am.stacks, {}) end

    local palette = Style.ProfileDispelColors()
    if b.colorMode == "dispel" then
        Style.Bind(frame, "AddDispelTypeTexture", am.fill,
            dispelTint(Compat, palette, Style.CurveColor(fillColor(b), b.useClassColorBar)))
    end
    if b.bgColorMode == "dispel" then
        Style.Bind(frame, "AddDispelTypeTexture", am.bg,
            dispelTint(Compat, palette, Style.CurveColor(bgColor(b), b.useClassColorBg)))
    end
    if b.pandemic then Style.Bind(frame, "AddPandemicRegion", am.pandemic) end

    Style.ApplyBehavior(frame, cfg)
end

--- A placeholder's icon and texts, the time in the bar's own format (Style.PreviewTime).
local function previewText(am, aura, b)
    am.icon:SetTexture(aura.icon)
    am.name:SetText(aura.name)
    Style.PreviewTime(am.time, aura, b, D.bars)
    am.stacks:SetText(aura.stacks > 1 and tostring(aura.stacks) or "")
end

--- Repaint a PREVIEW surface colored by dispel type in its placeholder's own color, from the same map
--- the engine is handed (Bars.Bind's dispelTint), so the preview and a live bar cannot disagree: a
--- typed aura takes its palette color, an untyped one the surface's own `none` (TD-4), as the dress
--- resolved it in the container's class (applySurfaces). The region's alpha is left as paintSurface set it.
local function previewDispelPaint(tex, none, aura)
    local map = Style.DispelColorMap(Style.ProfileDispelColors(), none)
    local c = map[aura.dispel or "None"]
    if c then tex:SetVertexColor(c.r or 1, c.g or 1, c.b or 1, 1) end
end

--- Whether a placeholder's spark shows. Its duration is readable, so `sparkTimeless` is honored
--- directly: a timeless placeholder shows none when the option is off.
local function previewSparkShown(b, aura)
    if b.spark == false then return false end
    return aura.duration > 0 or Style.OrTemplate(b.sparkTimeless, D.bars.sparkTimeless) and true or false
end

--- Fill a PREVIEW element with placeholder values (modules/Preview.lua). The regions are ours, so
--- this is ordinary drawing; the fraction stands in for what the engine's timer would show.
function Bars.FillPreview(frame, aura, cfg)
    local am = frame.__am
    if not am then return end
    local b = cfg.bars or {}
    previewText(am, aura, b)
    if b.colorMode == "dispel" then previewDispelPaint(am.fill, am.fillNone, aura) end
    if b.bgColorMode == "dispel" then previewDispelPaint(am.bg, am.bgNone, aura) end

    -- Preview draws the fill directly, as the fraction of the bar area the engine's timer would.
    local frac = aura.duration > 0 and (aura.remaining / aura.duration) or 1
    local fromRight = (b.drain == "right")
    local side = fromRight and "RIGHT" or "LEFT"
    am.fill:ClearAllPoints()
    am.fill:SetPoint("TOP" .. side, am.bar, "TOP" .. side, 0, 0)
    am.fill:SetPoint("BOTTOM" .. side, am.bar, "BOTTOM" .. side, 0, 0)
    local w, h = Style.ElementSize(cfg)
    am.fill:SetWidth(math.max(1, barAreaWidth(b, w, h) * frac))
    am.spark:ClearAllPoints()
    am.spark:SetPoint("CENTER", am.fill, fromRight and "LEFT" or "RIGHT", 0, 0)
    am.spark:SetShown(previewSparkShown(b, aura))
    -- The wash the engine shows inside the window (TS-3): a placeholder flagged in an invented one.
    am.pandemic:SetShown((b.pandemic and aura.pandemic) and true or false)
end
