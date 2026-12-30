local _, NS = ...

-- settings/Containers.lua — the Containers page: which containers exist, and what each is.
--
--     band      [Container v picker ][ New container ]         <- above the rail AND the strip (options-ui-§14)
--     rail      | General |  [ General ]                        <- the rail's first entry, and its one tab
--               | Filters |  [Enable this container]            <- leads alone, unheaded (solo)
--               | Layout  |  -- Name and what it shows --       <- subsection (options-ui-§7)
--               | <style> |  [Name] [Unit] / [Aura type] [Style]
--                            [Duplicate container] [Delete container…]  <- acts on the selected container
--                            -- Copy settings from --  [Source v] [What v] [Copy]
--
-- A TOP-LEVEL PAGE (N-1, batch 7), and since #6 the one page per container: the band on top, a
-- nav rail (General, Filters, Layout and the container's own style) and the selected section's
-- tabs. This file's rows are the General section; settings/OptionsSetup.lua draws the page.
--
-- THE PICKER AND NEW CONTAINER SIT IN THE BAND ABOVE THE RAIL AND THE STRIP (feedback #2,
-- 2026-09-19; #6), in the library's page banner with its create action (O.PageBanner's `action`,
-- through Helpers.ContainerBanner in settings/OptionsSetup.lua): the identity controls
-- options-ui-§14 puts there, on one row, and the page's ONLY picker. The rail beside it chooses
-- which part of the container is shown, never which container. The acts on the selected container
-- — Name, Enable this container, Duplicate container, Delete container…, Copy settings from — are the rail's General section, whose one
-- tab options-ui-§14 names General. This retired the page's options-ui-§14 deviation
-- (docs/ARCHITECTURE.md). The band is drawn anew on every render, so a Delete's two refreshes cannot
-- lose it; the library gives the widgets of the band before back to AceGUI once the new band
-- exists, never during a render.
--
-- This file registers its own rows and the page's General section, and builds the page (`build`, at
-- the bottom); Helpers.RenderContainerPage in settings/OptionsSetup.lua draws it.

local L = NS.L
local H = NS.Helpers
local C = NS.Constants
local CM = NS.ContainerManager
local print = NS.Print
local printf = NS.Printf

local PAGE = "containers"
-- options-ui-§14: the tab holding a page's acts, under a band carrying its picker, is named General.
local GROUP = L["General"]

-- options-ui-§7: the tab is the GROUP's heading, and a subgroup is what breaks a tab up inside
-- itself. Only one setting row may lead a tab unheaded, the governing row (U-05b), which here is the
-- master switch, so Enable this container leads alone (`solo`) and Name joins Unit, Aura type and
-- Style under one subsection (settings rework 2026-12-09, D-5, Q2). The subsection had carried Unit,
-- Aura type and Style since batch 8 (owner, from a screenshot), worded the way a player would ask it
-- rather than after the field names, which would only repeat the labels immediately under it.
local S_SHOWS = L["Name and what it shows"]

-- Changing what a container IS changes which rows other pages offer (buff categories are not
-- debuff categories), so the panel is rebuilt — on the next frame, out of the dropdown's callback.
local function structural() if NS.RequestPanelRefresh then NS.RequestPanelRefresh() end end

local ROWS = {
    {
        path = "container.enabled", page = PAGE, group = GROUP, type = "bool", solo = true,
        label = L["Enable this container"], desc = L["Draw this container. A disabled container keeps its settings."], effect = "visibility",
    },
    {
        path = "container.name", page = PAGE, group = GROUP, subgroup = S_SHOWS, type = "string", dialogControl = "EditBox",
        maxLetters = 40, label = L["Name"],
        -- Unsaved text is kept for the container it was typed for (options-ui-§36). The library reads
        -- that off the path's parent table, and `container` alone resolves to nothing here, so the row
        -- names it. The container's own table, not its id: another profile reuses the ids.
        draftKey = function() return (NS.ActiveContainer()) end,
        desc = L["What this container is called in the picker, on its drag handle and in /am containers. Press Enter or click Save to apply."],
        validate = function(v) return type(v) == "string" and v:match("%S") ~= nil end,
        -- Every write — the panel, `/am set`, Rename — stores the trimmed name made unique
        -- case-insensitively, so `/am select|delete <name>` can never match two containers.
        normalize = function(v, id) return CM.UniqueName(v:match("^%s*(.-)%s*$"), id) end,
        -- NotifyRenamed is the whole effect (handles and pickers); Container:Apply never reads the
        -- name, so a rename queues no apply and, in combat, announces no deferral.
        onChange = function() CM.NotifyRenamed() end, effect = "none",
        -- A name has no meaningful default (owner, 2026-09-13): neither this page's Defaults nor
        -- `/am reset` restores it, and `/am reset` prints the library's no-default line. The
        -- template's name still backfills.
        noReset = true,
    },
    {
        path = "container.unit", page = PAGE, group = GROUP, subgroup = S_SHOWS, type = "string",
        values = NS.Choices(C.UNITS, C.UNIT_LABELS, C.UNIT_TOKENS), label = L["Unit"],
        desc = L["Whose auras this container shows."],
        onChange = structural,
    },
    {
        path = "container.auraType", page = PAGE, group = GROUP, subgroup = S_SHOWS, type = "string",
        values = NS.Choices(C.AURA_TYPES, C.AURA_TYPE_LABELS, C.AURA_TYPE_TOKENS), label = L["Aura type"],
        desc = L["Buffs or debuffs. The Filters section offers the categories of whichever you choose; your temporary weapon enchants are a buff category there."],
        onChange = structural,
    },
    {
        path = "container.style", page = PAGE, group = GROUP, subgroup = S_SHOWS, type = "string",
        values = NS.Choices(C.STYLES, C.STYLE_LABELS, C.STYLE_TOKENS), label = L["Style"],
        desc = L["Draw each aura as a bar, an icon or a line of text. Each has its own style section on this page's rail."],
        -- B5: a new style resets Fill (Layout -> Growth) to the one it suits, through the one write
        -- seam and for the same container, then the panel rebuilds once. Only on a real change: the
        -- seam hands onChange the value it replaced. A duplicate, a copy-from's own layout, a profile
        -- switch and the starter seeding never come through here, so their stored Fill stands. A new
        -- container takes the same rule at creation (modules/ContainerManager.lua's newContainerData).
        onChange = function(v, id, old)
            local axis = C.STYLE_FILL_AXIS[v]
            if axis and old ~= v then NS.SetByPath("container.layout.axis", axis, id) end
            structural()
        end,
    },
}

NS.RegisterSchemaRows(ROWS)

-- ---------------------------------------------------------------------------
-- Acts on the selected container
-- ---------------------------------------------------------------------------

-- A refusal (CM.Create's third return) is the gray combat line; any other error prints plain.
local function sayError(err, refused)
    if refused then return printf("|cff808080%s|r", err) end
    print(err)
end

local function doNew()
    local id, err, refused = CM.Create({})
    if not id then return sayError(err, refused) end
    -- A new container is set up on General/General, whichever section and tab were on screen.
    H.LandOnGeneral()
    H.SelectContainer(id)
end

local function doDuplicate()
    local _, id = NS.ActiveContainer()
    if not id then return end
    local newId, err, refused = CM.Duplicate(id)
    if not newId then return sayError(err, refused) end
    H.SelectContainer(newId)
end

StaticPopupDialogs["AURAMASTER_DELETE_CONTAINER"] = {
    text         = L["Delete the container '%s'? Its settings are discarded."],
    button1      = L["Yes"],
    button2      = L["No"],
    timeout      = 0,
    whileDead    = true,
    hideOnEscape = true,
    OnAccept     = function(_, data)
        -- A popup accepted after combat started must not tear down. The settings page's refusal is
        -- the library's (options-ui-§2): its one gray notice per combat and its Cfg line. `/am delete`
        -- is a slash verb and keeps this addon's own sentence (settings/Slash.lua).
        if H.RefuseInCombat("delete", "container") then return end
        if data and CM.Delete(data) then H.RefreshAllPanels() end
    end,
}

local function doDelete()
    local cfg, id = NS.ActiveContainer()
    if not id then return end
    -- Refused on the press too, so no confirmation opens in combat (options-ui-§2).
    if H.RefuseInCombat("delete", "container") then return end
    local popup = StaticPopup_Show("AURAMASTER_DELETE_CONTAINER", tostring(cfg.name))
    if popup then popup.data = id end
end

-- The copy control's selection. Page state, not a setting: it means nothing outside an open panel.
local copySource, copySection = nil, "all"

local SECTION_KEYS = { "all", "filter", "layout", "behavior", "label", "bars", "icons", "text" }
-- "layout" copies `container.layout` alone: the Scale and strata rows and the Growth subsection,
-- never where the container sits or what it attaches to, so its label says which half (AUR-L30).
local SECTION_LABELS = {
    all = "Everything (what it shows and how it looks)", filter = "Filters", layout = "Layout: scale, strata and growth",
    behavior = "Mouse", label = "Label", bars = "Bar style", icons = "Icon style", text = "Text style",
}

local function sourceCell(_, parent, rel)
    local _, activeId = NS.ActiveContainer()
    local list, order = {}, {}
    for _, c in ipairs(NS.Database.GetContainersByName()) do   -- by name, as every picker (B2-2)
        if c.id ~= activeId then
            list[c.id] = tostring(c.name)
            order[#order + 1] = c.id
        end
    end
    if not list[copySource] then copySource = order[1] end
    local dd = NS.CreateDropdown()
    dd:SetLabel(L["Source container"])
    dd:SetList(list, order)
    dd:SetValue(copySource)
    dd:SetRelativeWidth(rel or 0.5)
    dd:SetCallback("OnValueChanged", function(_, _, v) copySource = v end)
    parent:AddChild(dd)
    return dd
end

local function sectionCell(_, parent, rel)
    local list, order = {}, {}
    for i, k in ipairs(SECTION_KEYS) do list[k] = L[SECTION_LABELS[k]]; order[i] = k end
    local dd = NS.CreateDropdown()
    dd:SetLabel(L["What to copy"])
    dd:SetList(list, order)
    dd:SetValue(copySection)
    dd:SetRelativeWidth(rel or 0.5)
    dd:SetCallback("OnValueChanged", function(_, _, v) copySection = v end)
    parent:AddChild(dd)
    return dd
end

local function renderCopy(ctx)
    local _, activeId = NS.ActiveContainer()
    H.Section(ctx, L["Copy settings from"])
    H.RenderGrid(ctx, { { make = sourceCell }, { make = sectionCell } })
    H.InlineButtonPair(ctx, {
        text = L["Copy onto this container"],
        tooltip = L["Replace the chosen settings of the selected container with the source's. Name and position are never copied."],
        onClick = function()
            if not (copySource and activeId) then return end
            local ok, err = CM.CopyFrom(copySource, activeId, copySection ~= "all" and copySection or nil)
            -- A copy can change what the selected container IS (its aura type, its style), and so
            -- which rows every page offers: re-render, as the Delete popup does.
            if ok then H.RefreshAllPanels() else print(err) end
        end,
    }, nil)
end

local function afterRows(ctx)
    H.InlineButtonPair(ctx,
        { text = L["Duplicate container"], tooltip = L["Make a copy of this container with every setting."], onClick = doDuplicate },
        { text = L["Delete container…"], tooltip = L["Delete this container. Asks first."], onClick = doDelete })
    local count = #NS.Database.GetContainers()
    if count > 1 then renderCopy(ctx) end
end

-- ---------------------------------------------------------------------------
-- The tab
-- ---------------------------------------------------------------------------

--- The General tab: the selected container's identity rows and the acts on it. With no container
--- there is nothing to edit: the one sentence saying how to make one (the band still offers New).
local function render(ctx, cfg, rows)
    if not cfg then
        H.TextRow(ctx, L["No containers yet. Click New container, or type /am new."])
        return
    end
    H.RenderRows(ctx, rows or {}, { [GROUP] = afterRows }, nil, { noHeadings = true })
end

NS.Containers = { GROUP = GROUP, rows = ROWS, render = render }

-- ---------------------------------------------------------------------------
-- The page
-- ---------------------------------------------------------------------------

-- The page's General section (#6): this file's one tab, now the first entry on the Containers
-- page's nav rail. Every tab draws whether or not a container exists (the render above handles the
-- empty case itself), which is why it is the rail's one entry when there is none.
NS.RegisterContainerSection(PAGE, L["General"], {
    addonWide = true,
    tooltip   = L["Name this container, choose what it shows and how it is drawn, and duplicate, delete or copy settings onto it."],
    -- The Presets tab that followed General here moved to the General page (settings/GeneralPresets.lua,
    -- presets spec section 16.4, AM-PR14).
    tabs      = {
        { key = GROUP, label = GROUP, render = render },
    },
})

-- The band above the strip (options-ui-§14): the container picker every per-container page shares,
-- with this page's own tooltip, and New container beside it as O.PageBanner's `action` -- the
-- picker+create band, drawn and released by the library (LibKa0s OptionsTabs minor 4). A create act
-- re-renders the page from inside the button's own OnClick; the library holds the old Button aside
-- until the new band exists, so it is never handed back under its own callback.
local BAND = {
    tooltip = L["Which container every section of this page edits."],
    action  = {
        text    = L["New container"],
        tooltip = L["Create a container showing the player's buffs as bars. Change what it shows below."],
        onClick = doNew,
    },
}

local function build(mainCategory)
    if not (Settings and Settings.RegisterCanvasLayoutSubcategory) then return nil end
    local ctx = H.CreatePanel("AuraMasterContainersPanel", L["Containers"], {
        pageKey         = PAGE,
        defaultsButton  = true,
        defaultsTooltip = L["Restore every tab of the entry selected on the left, for the container in the band, to its defaults. On General: Enable this container, Unit, Aura type and Style; its name is kept."],
    })
    -- The ACTIVE section's rows, read at click time: the button is built once, on the first show
    -- (O.EnsureDefaultsButton), so a section captured here would be General's for good (#6, spec §3).
    ctx.panel.defaultsOnClick = function() H.RestoreDefaults(ctx.activeSection or PAGE, ctx) end
    H.__bindContainersPage(ctx)
    -- Through SetRenderer, which owns WHEN the page draws and refuses under combat (options-ui-§11).
    H.SetRenderer(ctx, function(c) H.RenderContainerPage(c, BAND) end)
    return Settings.RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, L["Containers"])
end

NS.RegisterOptionsPage(PAGE, L["Containers"], build)
