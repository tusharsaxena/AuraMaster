-- tests/test_optionssetup.lua — settings/OptionsSetup.lua and the pages: the library instance, the
-- page registry, the container banner, the global reset's blast radius, and the load-completing
-- degradation stub.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local NS, mocks = T.NS, T.mocks
local fresh = dofile("tests/fresh_env.lua")
local pages = dofile("tests/page_helpers.lua")
local loadDegraded = dofile("tests/degraded_env.lua")

-- The Settings tree (#6): General, Containers, Profiles. Filters, Layout, Bars, Icons and Text are
-- sections of Containers, reached through its nav rail, and have no tree entry of their own.
local PAGES = {
    { key = "general",    label = "General" },
    { key = "containers", label = "Containers" },
}
-- The Containers page's sections the rail lists for container 1, drawn as bars.
local SECTIONS = { "filters", "layout", "bars" }

test("options: NS.Helpers IS the library instance", function()
    assertEqual(type(NS.Helpers.RenderTabbedSchema), "function")
    assertEqual(type(NS.Helpers.PageBanner), "function")
end)

test("options: General and Containers register, in TOC order; the former sub-pages do not, and Profiles opts out without AceDBOptions", function()
    for _, p in ipairs(PAGES) do
        assertTrue(mocks.__subcategories[p.label] ~= nil, "page " .. p.label)
    end
    for _, gone in ipairs({ "Filters", "Layout", "Bars", "Icons", "Text" }) do
        -- red under: a page file still registering a Blizzard subcategory (smoke PANEL-1)
        assertNil(mocks.__subcategories[gone], gone .. " has no tree entry")
        assertNil(mocks.__subcategories["  - " .. gone], gone .. " has no D6-marked tree entry")
    end
    assertNil(NS.SubPageLabel, "the D6 nesting mark has no caller left")
    assertNil(mocks.__subcategories.Profiles, "the harness has no AceDBOptions; the page returns nil")
end)

test("options: the Profiles page SHOWS the container AceConfigDialog fills, even a pooled (hidden) one", function()
    -- AceGUI:Release hides a widget's frame before pooling it, and neither AceGUI:Create nor
    -- AceConfigDialog:Open shows it again. The container is created on first show, when the pool
    -- is rarely empty, so AceConfigDialog filled a hidden frame and the page read as blank. The kit's
    -- frames start hidden, which is exactly the pooled case.
    -- red under: the renderer not calling container.frame:Show().
    local opened = {}
    local _, m = fresh({ before = function(mk)
        mk.__libs["AceDBOptions-3.0"] = { GetOptionsTable = function() return { type = "group", args = {} } end }
        mk.__libs["AceConfig-3.0"] = { RegisterOptionsTable = function() end }
        mk.__libs["AceConfigDialog-3.0"] = { Open = function(_, app, container)
            opened[#opened + 1] = { app = app, container = container }
        end }
    end })
    local panel = m.__subcategories.Profiles
    assertTrue(panel ~= nil, "with AceDBOptions present the Profiles page registers")
    panel:__fire("OnShow")
    assertEqual(#opened, 1, "the first show opens the AceDBOptions table once")
    assertEqual(opened[1].app, "AuraMaster-Profiles")
    local frame = opened[1].container and opened[1].container.frame
    assertTrue(frame ~= nil, "AceConfigDialog is handed an AceGUI container")
    assertTrue(frame:IsShown(), "the container AceConfigDialog fills is shown")
end)

test("options: every page renders without a reported error", function()
    local NS2, m = fresh()
    local lines = {}
    rawset(m.DEFAULT_CHAT_FRAME, "AddMessage", function(_, msg)
        lines[#lines + 1] = tostring(msg)
    end)
    local aceGUI = m.LibStub("AceGUI-3.0")
    for _, p in ipairs(PAGES) do
        local before = #aceGUI.__created
        NS2.Helpers.__pageCtx[p.key].panel:__fire("OnShow")
        assertTrue(#aceGUI.__created > before, p.key .. " drew widgets")
    end
    NS2.State.SetActiveContainer(1)
    for _, key in ipairs(SECTIONS) do
        local before = #aceGUI.__created
        assertTrue(NS2.Helpers.SelectSection(key), key .. " is on the rail")
        NS2.Helpers.__pageCtx.containers.panel:__fire("OnShow")
        assertTrue(#aceGUI.__created > before, key .. " drew widgets")
    end
    for _, l in ipairs(lines) do
        assertFalse(l:lower():find("error") or l:lower():find("failed"), "reported: " .. l)
    end
    assertTrue(NS2.Helpers ~= nil)
end)

test("options: the General page leads with Master controls, in canonical order, then its two extras", function()
    local rows = NS.SchemaForPage("general")
    -- The canonical eight, then the host's two extras (options-ui-§15's `extra` slot; settings rework
    -- 2026-12-09, Q1): the Blizzard-frame switches, after Test mode.
    local want = { "enabled", "visibility", "scale", "alpha", "locked", "state.debugConsole",
                   "global.minimap.shown", "state.testMode", "hideBlizzardBuffs", "hideBlizzardDebuffs" }
    for i, path in ipairs(want) do
        assertEqual(rows[i].path, path)
        assertEqual(rows[i].group, NS.Helpers.MASTER_GROUP)
    end
    -- red under: settings/General.lua without its testModePath (B1: unlocking no longer previews,
    -- so the test mode has a row of its own, beside Minimap button: options-ui-§15, anti-pattern #80)
    -- red under: a third extra, or the Blizzard-frame rows left in a group of their own
    assertTrue(rows[11] == nil or rows[11].group ~= NS.Helpers.MASTER_GROUP, "Master controls has ten rows")
    assertTrue(rows[8].sessionOnly, "Test mode is session state")
    assertNil(rows[8].startsLine, "it pairs beside Minimap button")
    -- red under: the first extra without `startsLine` (it would pair beside Test mode, which already
    -- sits in the second column, and push Hide Blizzard debuffs onto a line alone)
    assertTrue(rows[9].startsLine, "Hide Blizzard buffs opens its own line")
    assertNil(rows[10].startsLine, "Hide Blizzard debuffs pairs beside it")
    assertEqual(NS.Helpers.MASTER_GROUP, "Master controls")
end)

test("options: the Filters page offers the Overrides tab only for a buff or debuff container, never an unknown type", function()
    local NS2, m2 = fresh()
    local P = pages(NS2, m2)
    local ctx = NS2.Helpers.__pageCtx.filters
    local function tabs()
        local keys = {}
        for _, t in ipairs(P.drawnTabs(ctx)) do keys[t.key] = true end
        return keys
    end
    NS2.State.SetActiveContainer(1)
    assertTrue(NS2.Helpers.SelectSection("filters"), "filters is on the rail"); NS2.Helpers.__pageCtx.containers.panel:__fire("OnShow")
    assertTrue(tabs().overrides)
    -- A stored aura type this build does not know (a hand-edited file; the retired ENCHANT, before
    -- schema v5 runs): no write can store one, so it is planted.
    NS2.Database.FindContainer(1).auraType = "BOGUS"
    -- Redrawn through the page's own registered spec, whose Overrides tab names its aura types.
    NS2.Helpers.RefreshAllPanels()
    assertTrue(NS2.Helpers.SelectSection("filters"), "filters is on the rail"); NS2.Helpers.__pageCtx.containers.panel:__fire("OnShow")
    -- red under: the page's tabs handed to the library without their auraTypes filter
    assertNil(tabs().overrides)
end)

-- Characterization (testing-§13): pinned on RenderContainerPage as one function, before its tab
-- collection and tab validation moved into local helpers.

test("options: a container page's tabs are its schema groups, with a bespoke tab placed where it asks; a stale tab falls back", function()
    local NS2, m2 = fresh()
    local P = pages(NS2, m2)
    local ctx = NS2.Helpers.__pageCtx.filters
    NS2.State.SetActiveContainer(1)
    assertTrue(NS2.Helpers.SelectSection("filters"), "filters is on the rail"); NS2.Helpers.__pageCtx.containers.panel:__fire("OnShow")
    -- Batch 8: the Filters page's `overrides` tab carries `before` (Situations since item 020's AUR-L02
    -- folded Sorting into General), so it is INSERTED
    -- ahead of that group rather than appended after every group (the library places it). A bespoke tab with no
    -- `before` still lands last; this page no longer has one to prove it with, so the expectation
    -- below is the insertion, derived from the schema rather than written out.
    local want, seen = {}, {}
    for _, row in ipairs(NS2.SchemaForPage("filters")) do
        if not seen[row.group] then
            seen[row.group] = true
            if row.group == NS2.L["Situations"] then
                want[#want + 1] = "overrides"
            end
            want[#want + 1] = row.group
        end
    end
    local got = {}
    for i, t in ipairs(P.drawnTabs(ctx)) do got[i] = t.key end
    assertEqual(table.concat(got, ","), table.concat(want, ","), "schema groups, the bespoke tab where it asked")
    ctx.activeTab = "no such tab"
    NS2.Helpers.RefreshAllPanels()   -- a hidden panel is marked dirty, and re-renders on its next show
    assertTrue(NS2.Helpers.SelectSection("filters"), "filters is on the rail"); NS2.Helpers.__pageCtx.containers.panel:__fire("OnShow")
    assertEqual(ctx.activeTab, want[1], "a tab the page does not draw falls back to the first")
end)

test("options: the banner is the picker — choosing a container retargets every page", function()
    local NS2, m2 = fresh()
    local P = pages(NS2, m2)
    assertTrue(NS2.Helpers.SelectSection("bars"), "bars is on the rail"); NS2.Helpers.__pageCtx.containers.panel:__fire("OnShow")
    local banner = P.banner(NS2.Helpers.__pageCtx.bars)
    assertTrue(banner ~= nil, "the page drew its banner")
    banner:__fire("OnValueChanged", 3)
    assertEqual(NS2.State.activeContainerId, 3)
    assertEqual(NS2.GetSetting("container.unit"), "target")
end)

test("options: the Containers page's New button creates and selects a container", function()
    local NS2, m = fresh()
    NS2.Helpers.__pageCtx.containers.panel:__fire("OnShow")
    local newButton
    local created = m.LibStub("AceGUI-3.0").__created
    for _, w in ipairs(created) do
        if w.type == "Button" and w.text == "New container" and not w.__released then newButton = w end
    end
    -- red under: the Containers page not drawing its create control
    assertTrue(newButton ~= nil, "the band carries the create control")
    newButton:__fire("OnClick")
    assertEqual(#NS2.Database.GetContainers(), #AM_TEST.STARTERS + 1)
    local _, id = NS2.ActiveContainer()
    assertEqual(id, NS2.db.profile.containerOrder[#AM_TEST.STARTERS + 1])
end)

test("options: a page's Defaults button restores only the selected container", function()
    local NS2 = fresh()
    assertTrue(NS2.Helpers.SelectSection("bars"), "bars is on the rail"); NS2.Helpers.__pageCtx.containers.panel:__fire("OnShow")
    local ctx = NS2.Helpers.__pageCtx.bars
    NS2.SetByPath("container.bars.width", 300, 1)
    NS2.SetByPath("container.bars.width", 300, 2)
    NS2.State.SetActiveContainer(1)
    NS2.Helpers.RestoreDefaults("bars", ctx)
    assertEqual(NS2.Database.FindContainer(1).bars.width, NS2.CONTAINER_TEMPLATE.bars.width)
    assertEqual(NS2.Database.FindContainer(2).bars.width, 300)
end)

test("options: Reset all settings resets the active profile whole, and nothing else (options-ui-§12)", function()
    local NS2 = fresh()
    local CM = NS2.ContainerManager
    CM.Create({ name = "Extra one" })
    CM.Create({ name = "Extra two" })
    NS2.SetByPath("state.debugConsole", true)
    NS2.db:SetProfile("Raid")
    NS2.db:SetProfile("Default")
    local profilesBefore = table.concat(NS2.db:GetProfiles(), ",")
    local changed = { 0 }
    NS2.NewBusTarget():RegisterMessage(NS2.MSG.CONTAINERS_CHANGED, function() changed[1] = changed[1] + 1 end)

    NS2.Helpers.RestoreAllDefaults()

    local names = {}
    for _, c in ipairs(NS2.Database.GetContainers()) do
        names[#names + 1] = c.name
    end
    assertEqual(table.concat(names, "|"), "[01] Player buffs (all)|[02] Weapon enchants|[03] Player debuffs (all)",
        "exactly the shipped set, the Simple preset, survives")
    assertEqual(table.concat(NS2.db:GetProfiles(), ","), profilesBefore, "the profile list is untouched")
    assertEqual(NS2.db:GetCurrentProfile(), "Default")
    assertFalse(NS2.DebugLog:IsShown(), "session rows are swept too")
    assertTrue(changed[1] >= 1, "the registry change was announced")
end)

test("options: opening a page in combat refuses with the canonical gray line", function()
    -- A subcategory that answers GetID, as the client's does, so an ungated open would reach
    -- Settings.OpenToCategory rather than the library's own (also refusing) panel open.
    local opened = 0
    local NS2, m = fresh({ before = function(mk)
        local register = mk.Settings.RegisterCanvasLayoutSubcategory
        mk.Settings.RegisterCanvasLayoutSubcategory = function(...)
            local cat = register(...)
            cat.GetID = function() return 7 end
            return cat
        end
        mk.Settings.OpenToCategory = function() opened = opened + 1 end
    end })
    local lines = {}
    rawset(m.DEFAULT_CHAT_FRAME, "AddMessage", function(_, msg)
        lines[#lines + 1] = tostring(msg)
    end)
    m.__lockdown = true
    NS2.OpenOptionsPage("layout")
    -- red under: OpenOptionsPage without its InCombatLockdown gate
    assertEqual(opened, 0, "no protected category switch in combat")
    assertEqual(#lines, 1, "exactly one refusal line")
    assertTrue(lines[1]:find("|cff808080", 1, true) ~= nil, "gray: " .. lines[1])
    assertTrue(lines[1]:find("cannot open settings during combat — Blizzard's category-switch is protected",
        1, true) ~= nil, "canonical: " .. lines[1])
end)

-- Every settings-page confirmation refuses in combat through the library (options-ui-§2, LibKa0s
-- v1.130.0's O.RefuseInCombat); tests/test_settings_refuse_combat.lua covers each one.
test("options: the Delete popup refuses in combat", function()
    local NS2, m = fresh()
    local lines = {}
    rawset(m.DEFAULT_CHAT_FRAME, "AddMessage", function(_, msg)
        lines[#lines + 1] = tostring(msg)
    end)
    m.__lockdown = true
    m.StaticPopupDialogs.AURAMASTER_DELETE_CONTAINER.OnAccept(nil, 2)
    -- red under: the Delete popup's OnAccept without its combat refusal
    assertTrue(NS2.Database.FindContainer(2) ~= nil, "the registry is intact")
    assertEqual(#NS2.Database.GetContainers(), #AM_TEST.STARTERS)
    assertEqual(#lines, 1, "one refusal")
    assertTrue(lines[1]:find("settings are locked during combat", 1, true) ~= nil, lines[1] or "")
end)

test("options: the Background block is composed in canonical order, and its tooltips name the background", function()
    local L, P = NS.L, "container.bars."
    local byPath, order = {}, {}
    for i, row in ipairs(NS.Schema) do byPath[row.path], order[row.path] = row, i end
    local want = {
        { "bgTexture", L["The texture drawn behind the fill."] },
        { "bgAlpha", L["How opaque the background texture is."] },
        { "bgColor", L["The background color."] },
        { "useClassColorBg", L["Draw the background in the class color instead of the swatch beside it."] },
    }
    local first = order[P .. want[1][1]]
    for i, w in ipairs(want) do
        local row = byPath[P .. w[1]]
        assertTrue(row ~= nil, "no row " .. w[1])
        assertEqual(order[row.path], first + i - 1, w[1] .. " in canonical order")
        assertEqual(row.subgroup, L["Background"], w[1] .. " subgroup")
        local tip = row.tooltip or ""
        assertEqual(tip:sub(1, #w[2]), w[2], w[1] .. " tooltip")
        -- red under: dropping the tooltip post-set
        assertFalse(tip:find("fill is drawn", 1, true), w[1] .. " kept the fill's tooltip: " .. tip)
        assertFalse(tip:find("this bar in the class color", 1, true), w[1] .. " kept the bar's companion tooltip")
        assertFalse(tip:find("bar's fill", 1, true), w[1] .. " describes the fill: " .. tip)
    end
    assertEqual(byPath[P .. "bgAlpha"].label, L["Background opacity"])
    -- The swatch keeps the composer's class-color note (options-ui-§17).
    local note = NS.Helpers.CLASS_COLOR_NOTE
    assertTrue(note ~= nil and byPath[P .. "bgColor"].tooltip:find(note, 1, true) ~= nil, "the class-color note")
end)

test("options: a wrapped tab strip reserves the same band and places every tab at the same y for every selection", function()
    -- options-ui-§13: nothing about the strip's geometry may depend on which tab is selected. The
    -- Bars page has seven tabs; a narrow chrome wraps them. Geometry is armed so the pitch probe
    -- measures the kit's atlas fixture, where the selected tab's art is taller than the rest.
    local buttons = {}
    local NS2, m = fresh({ before = function(mk)
        mk.__armGeometry = true
        local create = mk.CreateFrame
        mk.CreateFrame = function(frameType, ...)
            local f = create(frameType, ...)
            if frameType == "Button" then
                buttons[#buttons + 1] = f
                -- Only the strip's own placement anchors TOPLEFT to TOPLEFT of another frame.
                rawset(f, "SetPoint", function(self, point, rel, relPoint, _, y)
                    if point == "TOPLEFT" and relPoint == "TOPLEFT" and type(rel) == "table" then
                        self.__stripRel, self.__stripY = rel, y
                    end
                    return self
                end)
            end
            return f
        end
    end })
    local P = pages(NS2, m)
    local H = NS2.Helpers
    local ctx = H.__pageCtx.bars
    ctx.chrome:__setGeom(200, 0)
    H.__resetTabArtHeight()

    local function snapshot()
        local ys = {}
        for i in ipairs(P.drawnTabs(ctx)) do
            local b = ctx.__tabKids[i]
            assertEqual(b.__stripRel, ctx.chrome, "tab " .. i .. " anchors to the chrome")
            ys[i] = b.__stripY
        end
        return { band = ctx.chromeHeight, ys = ys }
    end
    local function clear() for _, b in ipairs(buttons) do b.__stripRel, b.__stripY = nil, nil end end

    clear()
    assertTrue(NS2.Helpers.SelectSection("bars"), "bars is on the rail"); NS2.Helpers.__pageCtx.containers.panel:__fire("OnShow")
    local keys = {}
    for i, t in ipairs(P.drawnTabs(ctx)) do keys[i] = t.key end
    assertTrue(#keys >= 2, "the page draws several tabs")
    assertEqual(ctx.activeTab, keys[1])
    assertEqual(H.__tabArtHeight(), m.__atlasSizes["Options_Tab_Left"][2], "the probe measured the inactive art")
    local ref = snapshot()
    local rows = {}
    for _, y in ipairs(ref.ys) do rows[y] = true end
    local rowCount = 0
    for _ in pairs(rows) do rowCount = rowCount + 1 end
    assertTrue(rowCount >= 2, "the strip wrapped (" .. rowCount .. " row)")

    local keyCount = #keys
    for i = 2, keyCount do
        clear()
        ctx.__tabKids[i]:__fire("OnClick")
        assertEqual(ctx.activeTab, keys[i], "selected " .. keys[i])
        local got = snapshot()
        -- red under: placeTabs taking its pitch from the first button's art as drawn (active when tab 1 is selected) — the pre-minor-13 bug
        assertEqual(got.band, ref.band, "band with " .. keys[i] .. " selected")
        for j = 1, keyCount do
            assertEqual(got.ys[j], ref.ys[j], "tab " .. j .. " y with " .. keys[i] .. " selected")
        end
    end
end)

test("options: the degraded stub completes the load — every page's rows still register", function()
    local NS2, m2 = loadDegraded()
    for _, member in ipairs({ "ColorPair", "FontGroup", "BorderGroup", "BarGroup",
            "MasterControls", "RestoreAllDefaults" }) do
        assertEqual(type(NS2.Helpers[member]), "function", member)
    end
    assertEqual(NS2.Helpers.MASTER_GROUP, "Master controls")
    local lines = {}
    rawset(m2.DEFAULT_CHAT_FRAME, "AddMessage", function(_, msg)
        lines[#lines + 1] = tostring(msg)
    end)
    NS2.CreateOptionsPanel()
    -- The degraded printer names the missing library once, on the first line it ever prints
    -- (core/CoreSetup.lua); the panel's own refusal is the line after it.
    local count = #lines
    assertTrue(count >= 1 and count <= 2, "at most the one-time notice and the refusal")
    local last = lines[count] or ""
    assertTrue(last:find("settings panel is unavailable", 1, true) ~= nil, last)
end)

--- A full load whose Options instance records every row its five composers answer, so the rows the
--- library-absent build lacks are DERIVED from what the live composers emitted, never typed. Extras
--- included: a row the host hands a composer's `extra` slot (settings/General.lua's two Blizzard-frame
--- switches, MasterControls' extras) is a composed row and leaves with the hollow composer, never
--- re-registered by hand (options-ui-§1, v2.129.0), like every other composer's extras.
--- FadeRows (LibKa0s v1.134.0, the General > Window tab's three rows) is a composer too: the stub's
--- answers no rows, so the library-absent build has no fade rows (and no fader to read them).
local COMPOSERS = { "ColorPair", "FontGroup", "BorderGroup", "BarGroup", "MasterControls", "FadeRows" }
local function loadRecordingComposers()
    local Loader     = dofile("tests/_kit/loader.lua")
    local buildMocks = dofile("tests/wow_mock.lua")
    Loader.addonName = "AuraMaster"
    local m, NS3, composed = buildMocks(), {}, {}
    Loader.loadAll(Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml"), NS3, m)
    local lib = m.LibStub("LibKa0s-Options-1.0")
    local new = lib.New
    lib.New = function(self, d)
        local inst = new(self, d)
        for _, name in ipairs(COMPOSERS) do
            local compose = inst[name]
            inst[name] = function(...)
                local rows, tail = compose(...)
                for _, row in ipairs(rows) do composed[row.path] = name end
                return rows, tail
            end
        end
        return inst
    end
    Loader.loadAll(Loader.tocFiles("AuraMaster.toc"), NS3, m)
    lib.New = new
    return NS3, composed
end

test("options: the library-absent schema is the full one minus exactly the composed rows (options-ui-§1)", function()
    local NS2 = loadDegraded()
    local NS3, composed = loadRecordingComposers()
    local nComposed = 0
    for _ in pairs(composed) do nComposed = nComposed + 1 end
    assertTrue(nComposed > 0, "the recording load saw the composers emit rows")
    local full, degraded = #NS3.Schema, #NS2.Schema
    -- The full-load count: the recording load registers what the shared suite's load registers.
    assertEqual(full, #NS.Schema, "the full-load row count")
    -- red under: a non-empty stub composer
    assertEqual(degraded, full - nComposed, "the library-absent row count")
    local have = {}
    for _, row in ipairs(NS2.Schema) do have[row.path] = true end
    for _, row in ipairs(NS3.Schema) do
        -- The delta, by name: every row the library-absent build lacks is a composed one, and no
        -- composed row survived into it.
        assertEqual(not have[row.path], composed[row.path] ~= nil, "row " .. tostring(row.path))
    end
    assertEqual(NS2.ValidateSchema(), 0, "the smaller schema still validates")
    -- red under: settings/General.lua re-registering the Master controls extras when the hollow
    -- composer emitted none (options-ui-§1's MUST NOT, v2.129.0)
    assertEqual(composed.hideBlizzardBuffs, "MasterControls", "the extra counts as composed")
    assertFalse(have.hideBlizzardBuffs or have.hideBlizzardDebuffs, "and leaves with the hollow composer")
    -- red under: the stub's FadeRows answering rows of its own (a host copy of the library's block)
    assertEqual(composed["general.fade"], "FadeRows", "the Window tab's rows are composed")
    assertFalse(have["general.fade"] or false, "and leave with the hollow composer")
end)

-- ── the help-mark art (LibKa0s#42) ──────────────────────────────────────────────────────────────
-- The Options descriptor's `addonName` is the folder name LibKa0s-Options-1.0's IdList hands
-- LibKa0s-Media-1.0 for its `info` art (libs/LibKa0s/OptionsIdList.lua, idHelpIcon). Without it
-- every help mark falls to the client's blue information disc. AuraMaster is the one host whose
-- IdList entries carry help (Filters → Overrides, General → Spell categories), so it is the one
-- host where the change is visible. The headless kit stubs no IsAddOnLoaded, so the name is trusted
-- here; in the client the library checks it against the loaded-addon list.

local INFO_ART = [[Interface\AddOns\AuraMaster\libs\LibKa0s\media\icons\info]]

--- The first help mark (the Icon recording `__helpTint`) anywhere under the widgets `ws`.
local function firstMark(ws)
    for _, w in ipairs(ws) do
        if w.type == "Icon" and w.__helpTint then return w end
        local found = firstMark(w.children or {})
        if found then return found end
    end
end

test("options: the descriptor names the addon's folder as addonName, from the file's first vararg", function()
    local fh = assert(io.open("settings/OptionsSetup.lua", "r"))
    local src = fh:read("*a")
    fh:close()
    -- red under: the vararg thrown away as `_`, or the descriptor without the field (LibKa0s#42)
    assertTrue(src:find("^local addonName, NS = %.%.%.") ~= nil, "the first vararg is kept as addonName")
    local body = src:match("local descriptor = (%b{})")
    assertTrue(body ~= nil, "the descriptor table literal is found")
    assertTrue(body:find("\n%s*addonName%s*=%s*addonName,") ~= nil, "the descriptor passes addonName = addonName")
end)

test("options: the info art the descriptor routes to is declared on the LibKa0s icons line and vendored on disk", function()
    -- The library's loaded-addon guard cannot catch a host whose vendored copy lacks the file, and
    -- since kit revision 40 the copy ships only what CLAUDE.md's `LibKa0s icons:` line declares: the
    -- prune deletes an undeclared `info`, and every IdList help mark then draws blank with nothing
    -- raised. The kit's own parser reads the line; this addon writes no second one.
    -- red under: `info` dropped from the `LibKa0s icons:` line.
    local cf = assert(io.open("CLAUDE.md", "rb"))
    local doc = cf:read("*a")
    cf:close()
    local decl, why = dofile("tests/_kit/vendor_sync.lua").iconDeclaration(doc)
    assertTrue(decl ~= nil, "CLAUDE.md carries a well-formed LibKa0s icons line: " .. tostring(why))
    assertEqual(decl and decl.mode, "list", "the line is a list of names")
    local declared = false
    for _, name in ipairs(decl and decl.names or {}) do
        if name == "info" then declared = true end
    end
    assertTrue(declared, "`info` is declared on the LibKa0s icons line")
    local fh = io.open("libs/LibKa0s/media/icons/info.tga", "rb")
    assertTrue(fh ~= nil, "libs/LibKa0s/media/icons/info.tga exists")
    if fh then fh:close() end
end)

test("options: a Filters Overrides help mark draws the library's info art, not the client glyph", function()
    local NS2, m2 = fresh()
    local P = pages(NS2, m2)
    P.show("Filters")
    NS2.SetByPath("container.filter.blacklist", { [900001] = true }, 1)
    NS2.SetByPath("categorySpells", { defensives = { [900001] = true } })
    local mark = firstMark(P.tab("filters", "overrides"))
    assertTrue(mark ~= nil and mark.__helpLines ~= nil, "the overridden entry draws a helped mark")
    -- red under: the descriptor without addonName (the client's InformationIcon)
    assertEqual(mark.__helpIcon, INFO_ART)
end)

test("options: a General spell-categories help mark draws the library's info art, not the client glyph", function()
    local H = dofile("tests/general_page_helpers.lua")
    local NS2, _, P = H.spells()
    local claimed = H.starterIds(NS2, "defensives")[1]
    local key = NS2.Categories.CreateUserCategory("Immunities", "HELPFUL")
    NS2.GeneralSpells.Select(key)
    P.find(P.rerender("General"), "EditBox", NS2.L["Add a spell"]):__fire("OnEnterPressed", tostring(claimed))
    local mark = H.entryMark(P.rerender("General"), claimed)
    assertTrue(mark ~= nil and mark.__helpLines ~= nil, "the claimed entry draws a helped mark")
    -- red under: the descriptor without addonName (the client's InformationIcon)
    assertEqual(mark.__helpIcon, INFO_ART)
end)

-- LibKa0s#168 (v1.148.0): a composed row's tooltip says its default, worked out at the hover. The
-- library adds nothing to words that already hold "Default: ", so this addon's own must not.
test("options: a composed row's tooltip says its default once", function()
    -- red under: a default typed into a composed row's words, or a schema that rebuilds rows without defaultAfter
    local NS2, m = fresh()
    local H = NS2.Helpers
    local ctx = H.CreatePanel("AMDefaultLinePanel", "Default line", {})
    local function hover(path)
        local w = H.RenderField(ctx, NS2.FindSchemaRow(path), m.LibStub("AceGUI-3.0"):Create("SimpleGroup"), 0.5)
        local tip, said = m.GameTooltip, nil
        local saved = rawget(tip, "AddLine")
        rawset(tip, "AddLine", function(_, text) said = said or text end)
        w:__fire("OnEnter")
        rawset(tip, "AddLine", saved)
        return tostring(said)
    end
    for path, want in pairs({
        ["scale"] = "Default: 1.",
        ["container.icons.time.fontSize"] = "Default: 11.",
        ["general.fadeIn"] = "Default: 0.2 seconds.",
        ["general.toolScale"] = "Default: 1.",
        ["container.bars.bgAlpha"] = "Default: 100%.",
        ["container.bars.iconBorderShow"] = "Default: off.",
        ["container.text.iconBorderShow"] = "Default: off.",
    }) do
        local said = hover(path)
        local _, n = said:gsub("Default: ", "")
        assertEqual(n, 1, path .. ": " .. said)
        assertTrue(said:find(want, 1, true) ~= nil, path .. ": " .. said)
    end
end)
