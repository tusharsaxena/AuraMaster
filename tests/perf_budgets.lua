-- tests/perf_budgets.lua -- the frame-budget scenarios of tests/perf.lua (performance-§13,
-- LibKa0s#149), on an environment of their own.
--
-- Not a suite (tests/run.lua does not list it): tests/perf.lua calls it after its combat scenarios
-- and before its record, and folds the breach count into its exit code. It builds a FRESH
-- environment through perf.lua's one Loader and mock builder (the combat scenarios leave the text
-- glow on, a duration mode changed and the containers unlocked), on the harness's four starters
-- (tests/starters_fixture.lua), the first-run picker already seen and Ka0s Default worn, as
-- tests/fresh_env.lua builds one.
--
-- Every check goes through the kit's tests/_kit/perf_budget.lua and prints one `budget:` line. Wall
-- clock (`ms`, the largest iteration) is held to the owner's budgets times the kit's machine factor:
-- first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms. The deterministic figures
-- are held strictly to CEIL: bytes allocated (gross, the collector stopped), client API calls,
-- AceGUI widgets acquired, frames created, and per scenario the placeholders dressed, the
-- containers or the report lines it wrote. The AceGUI is the kit's MOCK and Blizzard's aura engine a
-- recorder, so the ms is this addon's Lua alone; the widget and placeholder counts carry the
-- in-client cost (01_AUDIT's estimates rest on them), and a count that grows is the regression this
-- file exists to catch. Each check's timed body ends with the mock's timer flush, so the work a
-- message or a coalesced pass defers to the next frame is charged to the check that caused it.
--
-- WHAT IS COVERED, by the audit's rows (inputs/audit/AuraMaster.md, 2026-12-19):
--   W1/W4  the first-run Preset picker: first open (which turns test mode on), hide, re-open;
--   W2     the picker's previews at four containers' worth: Simple, Intermediate and Healer in each
--          style, and Empty;
--   W3     Apply of the Simple preset;
--   W5-W7  test mode on, FULL and off, on the four starters (`/am test`, `/am test full`);
--   S1-S8  the General page (first draw, each tab, a pick of the longest spell category), the
--          Containers page (first draw, the rail to Filters, Layout, Icons and Text, and each tab of
--          those sections and of Bars), the About page, the Filters Overrides and Situations tabs;
--   the report verbs that walk SavedVariables: `/am diagnostics`, `/am containers`, `/am list` and
--   `/am profile` (bare: the profile list); and `/am redraw full`, the all-container pass, at four.
-- and on the Advanced preset's 20 containers (the audit's ranks 1-6), each landing with its fix
-- (PL-R-AuraMaster step 3): the idle warm of the placeholders (B:stepped), test mode on, FULL and
-- off, the stepped fill to its end (B:stepped, each step held to the 5 ms step budget), the
-- picker opened over them, the preset write alone (a preview and an Apply of Advanced, one
-- registry change), and the apply pass in slices (`/am redraw full`, a preview of Advanced landing).
-- Filters -> Categories and the rail to Bars, which the audit estimates over budget in the client,
-- are measured last, pinned at today's figures: their fixes are library work (see that block).
--
-- THE CEILINGS: measured 2026-12-20 on both kit profiles, the larger of the two, plus about 2%,
-- rounded up (a byte ceiling never below 200). A count that has to grow moves its row in the same
-- commit, and the commit says why.
--
-- BYTES MOVE WITH THE RUN BEFORE THEM. A bytes figure is gross, and a mock registry's rehash (the
-- frame and widget lists) lands in whichever check crosses its size: a change that creates fewer
-- frames early can move a rehash into a later, unrelated settings tab. Such a row is re-pinned to
-- the new figure in the commit that moved it, which says so (2026-12-20: aboutFirstOpen,
-- generalTabWindow, generalTabDispelcolors, railFilters, layoutTabLabel and iconsTabBorder, when
-- the stepped fill moved the picker scenarios' frame creation; generalTabPresets, and
-- previewWarm20's frames 590 -> 608 with its client calls, when the apply pass went to slices).
--
-- RE-PINNED 2026-12-20 (PL-R-AuraMaster review fixes). The picker-pick rows still held the figures
-- from before ContainerManager.Batch and the apply slices, 2-3x what they measure, so they caught
-- nothing: every count re-pinned to today's figure. The pick rows time the pick's own frame only;
-- a 9- or 10-container preview lands over the frames after it, now measured by pickIntermediateLand
-- and pickHealerLand (appended last). Preview.SYNC_CONTAINERS (4 dressed in a pass's own frame)
-- moved testModeOn20's dresses to testModeFill20 (its client calls 4,419 -> 5,043) and the warm's
-- smaller steps moved previewWarm20's steps 7 -> 10. The diagnostics report's timing section moved
-- reportDiagnostics' lines and calls; filtersTabOverrides', iconsTabTimetext's and pickerReopen's
-- bytes moved with a rehash.
--
-- RE-PINNED 2026-12-22 (IR-RV-AuraMaster, the LibKa0s v1.138.0 re-vendor): railLayout's bytes
-- 134,700 -> 137,500 (measured 134,737 on both kit profiles, plus about 2%): the figure moved
-- with the v1.138.0 payload alone, no host change in the same commit.
--
-- RE-PINNED 2026-12-22 (IR-R-AuraMaster, LibKa0s#160): the Filters section keeps its tabs' bodies
-- (docs/performance.md, Kept tabs), and a rail click is a view switch, so the ~140 Filters widgets
-- this run drew stay held out of AceGUI's pool while the Bars and Text sections are measured; their
-- tabs build those widgets fresh instead of reusing pooled ones. Widgets and API counts are
-- unchanged; bytes, measured on both kit profiles, plus about 2%: barsTabTimetext 439,300 ->
-- 524,000 (513,738), barsTabStacktext 384,100 -> 720,000 (705,395), railText 645,100 -> 1,316,000
-- (1,290,153), textTabText 573,200 -> 1,243,000 (1,218,437).
--
-- RE-PINNED 2026-12-31 (AM-58), measured on both kit profiles, plus about 2%. No time budget moved.
--   pickerHide           bytes 200 -> 300 (232, was 168). The hide drops the picker's two
--                        subscriptions (AM-52). The 64 bytes are the kit's: mock_ace.lua's unregisterAll
--                        makes a throwaway table (`self.queue or {}`), and with that one taken out the
--                        check reads 168 again. The addon's own code allocates nothing there.
--   filtersTabSituations widgets 20 -> 26 (25, was 19). The Combat section (settings review
--                        2026-12-30, D-2): a heading and one dropdown, each in the library's usual two
--                        layout groups, as every other section's are. Kept tabs draw it once a panel.
--   railLayout, layoutTabPositionandgrowth, layoutTabScaleandstrata: bytes 137,500 -> 140,500
--                        (137,745), 310,700 -> 317,400 (311,126), 105,200 -> 107,400 (105,211). Every
--                        row's tooltip now ends in its default (D-4), text built with the row.

local CEIL = {
    pickerFirstOpen            = { bytes = 1809300, api = 1894, widgets = 0, frames = 169, engines = 0, dressed = 5 },
    pickerHide                 = { bytes = 300, api = 0, widgets = 0, frames = 0, engines = 0, dressed = 0 },
    pickerReopen               = { bytes = 53200, api = 218, widgets = 0, frames = 0, engines = 0, dressed = 0 },
    pickSimpleBars             = { bytes = 1380000, api = 1565, widgets = 0, frames = 136, engines = 4, dressed = 4, containers = 4 },
    pickIntermediateBars       = { bytes = 2455700, api = 2138, widgets = 0, frames = 94, engines = 9, dressed = 5, containers = 9 },
    pickHealerBars             = { bytes = 1277900, api = 1541, widgets = 0, frames = 18, engines = 9, dressed = 0, containers = 10 },
    pickSimpleIcons            = { bytes = 908200, api = 1098, widgets = 0, frames = 75, engines = 4, dressed = 4, containers = 4 },
    pickIntermediateIcons      = { bytes = 1879900, api = 1515, widgets = 0, frames = 34, engines = 9, dressed = 5, containers = 9 },
    pickHealerIcons            = { bytes = 1190900, api = 1512, widgets = 0, frames = 9, engines = 9, dressed = 0, containers = 10 },
    pickEmpty                  = { bytes = 115800, api = 380, widgets = 0, frames = 0, engines = 0, dressed = 0, containers = 0 },
    applySimple                = { bytes = 244500, api = 193, widgets = 0, frames = 4, engines = 4, dressed = 0 },
    testModeOn                 = { bytes = 511900, api = 1315, widgets = 0, frames = 0, engines = 0, dressed = 5 },
    testModeOff                = { bytes = 103600, api = 179, widgets = 0, frames = 0, engines = 0, dressed = 0 },
    testModeFull               = { bytes = 1242400, api = 1954, widgets = 0, frames = 110, engines = 0, dressed = 3 },
    aboutFirstOpen             = { bytes = 357200, api = 8, widgets = 33, frames = 0, engines = 0, dressed = 0 },
    generalFirstOpen           = { bytes = 378600, api = 16, widgets = 27, frames = 9, engines = 0, dressed = 0 },
    generalReshow              = { bytes = 1000, api = 7, widgets = 0, frames = 0, engines = 0, dressed = 0 },
    generalTabPresets          = { bytes = 319500, api = 2, widgets = 24, frames = 0, engines = 0, dressed = 0 },
    generalTabDispelcolors     = { bytes = 327600, api = 2, widgets = 22, frames = 0, engines = 0, dressed = 0 },
    generalTabWindow           = { bytes = 187700, api = 2, widgets = 8, frames = 0, engines = 0, dressed = 0 },
    generalTabAppearance       = { bytes = 510000, api = 2, widgets = 49, frames = 0, engines = 0, dressed = 0 },
    generalTabMastercontrols   = { bytes = 287700, api = 2, widgets = 25, frames = 0, engines = 0, dressed = 0 },
    containersFirstOpen        = { bytes = 407300, api = 17, widgets = 33, frames = 9, engines = 0, dressed = 0 },
    containersReshow           = { bytes = 1000, api = 7, widgets = 0, frames = 0, engines = 0, dressed = 0 },
    railFilters                = { bytes = 575000, api = 12, widgets = 40, frames = 4, engines = 0, dressed = 0 },
    filtersTabOverrides        = { bytes = 370900, api = 2, widgets = 19, frames = 0, engines = 0, dressed = 0 },
    filtersTabSituations       = { bytes = 379400, api = 2, widgets = 26, frames = 0, engines = 0, dressed = 0 },
    filtersTabGeneral          = { bytes = 380000, api = 2, widgets = 38, frames = 0, engines = 0, dressed = 0 },
    railLayout                 = { bytes = 140500, api = 9, widgets = 11, frames = 0, engines = 0, dressed = 0 },
    layoutTabPositionandgrowth = { bytes = 317400, api = 2, widgets = 30, frames = 0, engines = 0, dressed = 0 },
    layoutTabMouse             = { bytes = 540600, api = 2, widgets = 20, frames = 0, engines = 0, dressed = 0 },
    layoutTabLabel             = { bytes = 696100, api = 6, widgets = 36, frames = 0, engines = 0, dressed = 0 },
    layoutTabScaleandstrata    = { bytes = 107400, api = 2, widgets = 9, frames = 0, engines = 0, dressed = 0 },
    barsTabNametext            = { bytes = 384200, api = 6, widgets = 37, frames = 0, engines = 0, dressed = 0 },
    barsTabTimetext            = { bytes = 524000, api = 6, widgets = 43, frames = 0, engines = 0, dressed = 0 },
    barsTabStacktext           = { bytes = 720000, api = 6, widgets = 37, frames = 0, engines = 0, dressed = 0 },
    barsTabIcon                = { bytes = 315000, api = 8, widgets = 30, frames = 0, engines = 0, dressed = 0 },
    barsTabPandemic            = { bytes = 198900, api = 2, widgets = 18, frames = 0, engines = 0, dressed = 0 },
    barsTabBar                 = { bytes = 785900, api = 20, widgets = 81, frames = 0, engines = 0, dressed = 0 },
    railIcons                  = { bytes = 954200, api = 9, widgets = 27, frames = 0, engines = 0, dressed = 0 },
    iconsTabBorder             = { bytes = 874200, api = 8, widgets = 19, frames = 0, engines = 0, dressed = 0 },
    iconsTabTimetext           = { bytes = 1101400, api = 6, widgets = 43, frames = 0, engines = 0, dressed = 0 },
    iconsTabStacktext          = { bytes = 1046200, api = 6, widgets = 37, frames = 0, engines = 0, dressed = 0 },
    iconsTabPandemic           = { bytes = 192600, api = 2, widgets = 18, frames = 0, engines = 0, dressed = 0 },
    iconsTabGeneral            = { bytes = 257100, api = 2, widgets = 25, frames = 0, engines = 0, dressed = 0 },
    railText                   = { bytes = 1316000, api = 9, widgets = 66, frames = 0, engines = 0, dressed = 0 },
    textTabText                = { bytes = 1243000, api = 6, widgets = 59, frames = 0, engines = 0, dressed = 0 },
    textTabIcon                = { bytes = 100400, api = 2, widgets = 8, frames = 0, engines = 0, dressed = 0 },
    textTabPandemic            = { bytes = 138300, api = 2, widgets = 12, frames = 0, engines = 0, dressed = 0 },
    textTabAnimation           = { bytes = 90800, api = 2, widgets = 7, frames = 0, engines = 0, dressed = 0 },
    textTabGeneral             = { bytes = 610100, api = 2, widgets = 64, frames = 0, engines = 0, dressed = 0 },
    reportDiagnostics          = { bytes = 633400, api = 191, widgets = 0, frames = 18, engines = 0, dressed = 0, lines = 74 },
    reportContainers           = { bytes = 7100, api = 6, widgets = 0, frames = 0, engines = 0, dressed = 0, lines = 5 },
    reportList                 = { bytes = 254400, api = 0, widgets = 0, frames = 0, engines = 0, dressed = 0, lines = 338 },
    reportProfiles             = { bytes = 2100, api = 0, widgets = 0, frames = 0, engines = 0, dressed = 0, lines = 4 },
    redrawFull                 = { bytes = 437200, api = 630, widgets = 0, frames = 19, engines = 0, dressed = 0 },
    -- The Advanced preset, 20 containers (PL-R-AuraMaster step 3). Bytes carry 10% here, not 2%:
    -- the pools and the mock's frame registry grow through this section, and a table's rehash lands
    -- in whichever check crosses the size.
    testModeOn20               = { bytes = 2487900, api = 3378, widgets = 0, frames = 15, engines = 0, dressed = 7 },
    testModeFill20             = { bytes = 1896700, api = 5043, widgets = 0, frames = 0, engines = 0, dressed = 15, steps = 8 },
    testModeFull20             = { bytes = 3290000, api = 3630, widgets = 0, frames = 122, engines = 0, dressed = 4 },
    testModeFullFill20         = { bytes = 13845100, api = 19168, widgets = 0, frames = 1173, engines = 0, dressed = 18, steps = 35 },
    testModeOff20              = { bytes = 489000, api = 759, widgets = 0, frames = 0, engines = 0, dressed = 0 },
    previewWarm20              = { bytes = 5344200, api = 5645, widgets = 0, frames = 621, engines = 0, dressed = 0, steps = 10 },
    pickAdvancedBarsWrite      = { bytes = 2762900, api = 4820, widgets = 0, frames = 102, engines = 0, dressed = 0, containers = 21 },
    pickAdvancedIconsWrite     = { bytes = 1685300, api = 4142, widgets = 0, frames = 0, engines = 0, dressed = 0, containers = 21 },
    applyAdvancedWrite         = { bytes = 2147400, api = 2733, widgets = 0, frames = 102, engines = 0, dressed = 0 },
    redrawFull20               = { bytes = 722100, api = 1663, widgets = 0, frames = 19, engines = 0, dressed = 0 },
    redrawFull20Slices         = { bytes = 2406100, api = 2647, widgets = 0, frames = 0, engines = 0, dressed = 0, steps = 6 },
    pickAdvancedLand20         = { bytes = 11341100, api = 10204, widgets = 0, frames = 820, engines = 33, dressed = 20, steps = 12 },
    generalTabSpellcategories  = { bytes = 1542300, api = 99, widgets = 150, frames = 0, engines = 0, dressed = 0 },
    spellCategoryPickLongest   = { bytes = 1860800, api = 132, widgets = 191, frames = 0, engines = 0, dressed = 0 },
    filtersTabCategories       = { bytes = 2692000, api = 2, widgets = 141, frames = 0, engines = 0, dressed = 0 },
    filtersTabHarmfulCategories = { bytes = 1942000, api = 2, widgets = 170, frames = 0, engines = 0, dressed = 0 },
    railBars                   = { bytes = 2156200, api = 27, widgets = 83, frames = 0, engines = 0, dressed = 0 },
    pickerOpen20               = { bytes = 156000, api = 1038, widgets = 0, frames = 0, engines = 0, dressed = 0 },
    pickIntermediateLand       = { bytes = 2565500, api = 2578, widgets = 0, frames = 132, engines = 9, dressed = 9, steps = 4 },
    pickHealerLand             = { bytes = 2445100, api = 3603, widgets = 0, frames = 22, engines = 14, dressed = 10, steps = 7 },
}

-- Bytes the WoW Forever profile alone needs more of, so Retail's ceiling stays tight. railLayout: the
-- Combat section's widgets moved a rehash (4,096 nodes, 163,840 bytes) into it there, 301,585.
local FOREVER_BYTES = { railLayout = 307700 }
if dofile("tests/_kit/mock_client.lua").current() == "forever" then
    for name, bytes in pairs(FOREVER_BYTES) do CEIL[name].bytes = bytes end
end

return function(Loader, buildMocks)
    local PB = dofile("tests/_kit/perf_budget.lua")
    local wearKa0s = dofile("tests/wear_ka0s.lua")
    local pages = dofile("tests/page_helpers.lua")

    local mocks, NS = buildMocks(), {}
    rawset(_G, "AuraMasterDB", nil)
    -- Frames created: CreateFrame wrapped before the files load, so a file that captures it at load
    -- time captures the counting one. The wrapper allocates nothing per call.
    local framesMade = 0
    do
        local real = mocks.CreateFrame
        mocks.CreateFrame = function(...) framesMade = framesMade + 1; return real(...) end
    end
    Loader.loadAll(Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml"), NS, mocks)
    Loader.loadAll(Loader.tocFiles("AuraMaster.toc"), NS, mocks)
    dofile("tests/starters_fixture.lua").install(NS)
    NS.addon:OnInitialize()
    -- The picker is measured below on its own open, not on the first-run showing at login.
    NS.Presets.MarkPickerSeen()
    if NS.db.profile.skin then NS.db.profile.skin.pickerSeen = true end
    NS.addon:OnEnable()
    mocks.__fireTimers()
    wearKa0s(NS, mocks)

    local AceGUI = mocks.LibStub("AceGUI-3.0", true)
    local P = pages(NS, mocks)
    local H = NS.Helpers

    -- Report lines: every line a `D:Report` body writes, counted on the way to the real writer.
    local reportLines = 0
    do
        local D = NS.DebugLog
        local real = D.Report
        D.Report = function(self, cat, title, fn, ...)
            return real(self, cat, title, function(out, ...)
                return fn(function(line, ...) reportLines = reportLines + 1; return out(line, ...) end, ...)
            end, ...)
        end
    end
    -- Chat lines (the schema CLI prints `/am list` to chat), and the slash verbs kept quiet.
    local chatLines = 0
    rawset(mocks.DEFAULT_CHAT_FRAME, "AddMessage", function() chatLines = chatLines + 1 end)

    -- Containers dressed: every dress of a container's placeholders that ran, in the pass's own frame
    -- or on a step of the stepped fill (modules/Preview.lua's own count, Preview.dresses).
    local function dressed() return NS.Preview.dresses end

    local api = PB.countCalls(mocks)
    local B = PB.new{ counters = {
        api     = api.count,
        widgets = function() return #AceGUI.__created end,
        frames  = function() return framesMade end,
        dressed = dressed,
        engines = function() return #mocks.__engines end,
    } }
    local flush = mocks.__fireTimers
    local function spec(name, t)
        t = t or {}
        t.ceilings = CEIL[name]
        return t
    end
    local function slash(line) NS.Slash:OnSlash(line) end
    local function count() return #NS.Database.GetContainers() end

    -- ── the first-run Preset picker (W1-W4) ──
    B:open("pickerFirstOpen", function() NS.ShowPresetPicker(); flush() end, spec("pickerFirstOpen"))
    B:frame("pickerHide", function() NS.HidePresetPicker(); flush() end, spec("pickerHide"))
    B:frame("pickerReopen", function() NS.ShowPresetPicker(); flush() end, spec("pickerReopen", {
        iters = 5, setup = function() NS.HidePresetPicker(); flush() end }))
    -- Each pick is the picker's own preview(): Presets.BeginPreview, a restore of the snapshot and
    -- the preset written in its place. From a preview of Empty, so every pick builds its containers.
    local Presets = NS.Presets
    local function pick(name, look)
        local key = "pick" .. name:gsub("^%l", string.upper) .. (name == "empty" and "" or look:gsub("^%l", string.upper))
        B:transition(key, function() Presets.BeginPreview(name, look); flush() end, spec(key, {
            iters = 5, setup = function() Presets.BeginPreview("empty", "bars"); flush() end,
            counters = { containers = count } }))
    end
    for _, look in ipairs({ "bars", "icons" }) do
        for _, name in ipairs({ "simple", "intermediate", "healer" }) do pick(name, look) end
    end
    pick("empty", "bars")
    Presets.EndPreview(false); flush()
    NS.HidePresetPicker(); flush()
    -- Apply of Simple over the starters, restored each iteration from a snapshot of them.
    do
        local snap = NS.ContainerManager.Snapshot()
        B:frame("applySimple", function() Presets.Apply("simple", "bars", "replace"); flush() end, spec("applySimple", {
            iters = 5, setup = function() NS.ContainerManager.RestoreSnapshot(snap, NS.db.profile); flush() end }))
        NS.ContainerManager.RestoreSnapshot(snap, NS.db.profile); flush()
    end
    assert(count() == 4, "the starters are back after the picker scenarios")

    -- ── test mode on the four starters (W5-W7) ──
    B:transition("testModeOn", function() slash("test on"); flush() end, spec("testModeOn", {
        iters = 10, setup = function() slash("test off"); flush() end }))
    B:transition("testModeOff", function() slash("test off"); flush() end, spec("testModeOff", {
        iters = 10, setup = function() slash("test on"); flush() end }))
    B:transition("testModeFull", function() slash("test full"); flush() end, spec("testModeFull", {
        iters = 10, setup = function() slash("test off"); flush() end }))
    slash("test off"); flush()

    -- ── the settings pages (S1-S8) ──
    local function show(page) mocks.__subcategories[page]:__fire("OnShow"); flush() end
    B:open("aboutFirstOpen", function() mocks.__mainPanel:__fire("OnShow"); flush() end, spec("aboutFirstOpen"))
    B:open("generalFirstOpen", function() show("General") end, spec("generalFirstOpen"))
    B:repaint("generalReshow", function() show("General") end, spec("generalReshow", { iters = 10 }))
    -- A tab of a page, reached from tab `from`; the strip's own OnClick, the library's selectTab.
    local function tabCheck(prefix, pageKey, key, from)
        local name = prefix .. key:gsub("%W", ""):gsub("^%l", string.upper)
        B:transition(name, function() P.tab(pageKey, key); flush() end, spec(name, {
            iters = 10, setup = function() P.tab(pageKey, from); flush() end }))
    end
    -- Every tab of a page or section but `skip`, each from the first tab; the first from the second.
    local function eachTab(prefix, pageKey, skip)
        local keys = P.tabKeys(pageKey)
        for i = 2, #keys do
            if keys[i] ~= skip then tabCheck(prefix, pageKey, keys[i], keys[1]) end
        end
        tabCheck(prefix, pageKey, keys[1], keys[2])
        P.tab(pageKey, keys[1]); flush()
    end
    -- Spell categories is the audit's row 7: its checks are appended last (fix item 5), so the
    -- rows before them keep the byte figures their registries gave them.
    eachTab("generalTab", "general", "Spell categories")

    H.SelectContainer(1)                                   -- Player buffs, drawn as bars
    B:open("containersFirstOpen", function() show("Containers") end, spec("containersFirstOpen"))
    B:repaint("containersReshow", function() show("Containers") end, spec("containersReshow", { iters = 10 }))
    -- The rail from General to section `key`, for container `id` (the rail lists its own style).
    local function railCheck(key, id)
        local name = "rail" .. key:gsub("^%l", string.upper)
        H.SelectContainer(id)
        B:transition(name, function() P.rail(key); flush() end, spec(name, {
            iters = 10, setup = function() P.rail("containers"); flush() end }))
    end
    -- Filters -> Categories is the audit's row 8: measured last, with the rail to Bars.
    railCheck("filters", 1)
    eachTab("filtersTab", "filters", "Categories")
    railCheck("layout", 1)
    eachTab("layoutTab", "layout")
    -- The rail to Bars is the audit's row 9: measured last (it waits on X-1). Its tabs are here.
    H.SelectContainer(1); P.rail("bars"); flush()
    eachTab("barsTab", "bars")
    railCheck("icons", 2)
    eachTab("iconsTab", "icons")
    railCheck("text", 4)
    eachTab("textTab", "text")
    P.rail("containers"); flush()
    H.SelectContainer(1)

    -- ── report verbs that walk SavedVariables ──
    -- Each into an emptied console, so every iteration is the same report.
    local diagLines = 0
    local D = NS.DebugLog
    B:frame("reportDiagnostics", function() diagLines = diagLines + (D:RunDiagnostics() or 0); flush() end,
        spec("reportDiagnostics", { iters = 10, setup = function() D:Clear() end,
            counters = { lines = function() return diagLines end } }))
    B:frame("reportContainers", function() slash("containers"); flush() end, spec("reportContainers", {
        iters = 10, setup = function() D:Clear() end, counters = { lines = function() return reportLines end } }))
    B:frame("reportList", function() slash("list"); flush() end, spec("reportList", {
        iters = 10, setup = function() D:Clear() end,
        counters = { lines = function() return chatLines + reportLines end } }))
    B:frame("reportProfiles", function() slash("profile"); flush() end, spec("reportProfiles", {
        iters = 10, setup = function() D:Clear() end,
        counters = { lines = function() return chatLines + reportLines end } }))
    D:Hide()

    -- ── the all-container pass (`/am redraw full`; a skin change runs the same) at four ──
    B:frame("redrawFull", function() slash("redraw full"); flush() end, spec("redrawFull", { iters = 10 }))

    -- ── the Advanced preset: 20 containers (the audit's ranks 1-6) ──
    -- Every frame until nothing is armed: the stepped fill and anything a pass deferred.
    local function drain()
        local n = 0
        while flush() > 0 do
            n = n + 1
            assert(n < 500, "something re-arms for ever")
        end
    end
    assert(Presets.Apply("advanced", "bars", "replace")); drain()
    assert(count() == 20, "the Advanced preset makes 20 containers")
    -- The idle warm (fix item 2): every container's placeholders built, STEP_SLICE a step, as the
    -- library's idle queue runs it a few seconds after the world entry. Test mode below draws from it.
    B:stepped("previewWarm20", function() flush(); return not NS.Preview.Warming() end, spec("previewWarm20", {
        start = function() NS.Preview.StartWarm() end }))
    -- Test mode at 20 (ranks 1 and 4): the switch's frame dresses up to Preview.SYNC_CONTAINERS
    -- containers (Preview.SYNC_SLICE placeholders at most) and the stepped fill the rest,
    -- Preview.STEP_SLICE placeholders a frame; each step is held to the step budget.
    B:transition("testModeOn20", function() slash("test on"); flush() end, spec("testModeOn20", {
        iters = 5, setup = function() slash("test off"); drain() end }))
    B:stepped("testModeFill20", function() flush(); return NS.Preview.Queued() == 0 end, spec("testModeFill20", {
        start = function() slash("test off"); drain(); slash("test on") end }))
    B:transition("testModeFull20", function() slash("test full"); flush() end, spec("testModeFull20", {
        iters = 5, setup = function() slash("test off"); drain() end }))
    B:stepped("testModeFullFill20", function() flush(); return NS.Preview.Queued() == 0 end, spec("testModeFullFill20", {
        start = function() slash("test off"); drain(); slash("test full") end }))
    B:transition("testModeOff20", function() slash("test off"); flush() end, spec("testModeOff20", {
        iters = 5, setup = function() slash("test on"); drain() end }))
    slash("test off"); drain()
    -- The picker opened on a 20-container profile (rank 2): it turns test mode on.
    NS.ShowPresetPicker(); drain(); NS.HidePresetPicker(); drain()
    B:open("pickerOpen20", function() NS.ShowPresetPicker(); flush() end, spec("pickerOpen20", {
        iters = 5, setup = function() NS.HidePresetPicker(); drain() end }))
    NS.HidePresetPicker(); drain()
    -- The preset write itself, one registry change (fix item 3, ContainerManager.Batch): a preview
    -- of Advanced from Empty and an Apply of it over itself, each without the frames after it.
    for _, look in ipairs({ "bars", "icons" }) do
        local key = "pickAdvanced" .. look:gsub("^%l", string.upper) .. "Write"
        B:transition(key, function() Presets.BeginPreview("advanced", look) end, spec(key, {
            iters = 3, setup = function() Presets.BeginPreview("empty", "bars"); drain() end,
            counters = { containers = count } }))
    end
    Presets.EndPreview(false); drain()
    B:frame("applyAdvancedWrite", function() Presets.Apply("advanced", "bars", "replace") end,
        spec("applyAdvancedWrite", { iters = 3, setup = drain }))
    drain()
    -- The apply pass at 20 (rank 5, fix item 4): a slice of ContainerManager.APPLY_SLICE a frame,
    -- the queue's own frames judged as frames (16 ms), not as Stepper steps. `/am redraw full` (a
    -- skin change runs the same pass), and the frames a preview of Advanced takes to land, applies
    -- and placeholders both.
    B:frame("redrawFull20", function() slash("redraw full"); flush() end, spec("redrawFull20", {
        iters = 3, setup = drain }))
    local function settled() return not (NS.ContainerManager.Busy() or NS.Preview.Filling()) end
    B:stepped("redrawFull20Slices", function() flush(); return settled() end, spec("redrawFull20Slices", {
        budget = 16, start = function() drain(); slash("redraw full") end }))
    B:stepped("pickAdvancedLand20", function() flush(); return settled() end, spec("pickAdvancedLand20", {
        budget = 16, start = function()
            Presets.BeginPreview("empty", "bars"); drain()
            Presets.BeginPreview("advanced", "bars")       -- its own frame: pickAdvancedBarsWrite
        end }))
    Presets.EndPreview(false); drain()

    -- ── General -> Spell categories (the audit's row 7, fix item 5) ──
    -- The tab on its default Defensive cooldowns, from Presets; then a pick of the longest category
    -- (Hard crowd control), the tab re-rendered.
    show("General")
    tabCheck("generalTab", "general", "Spell categories", "Presets")
    P.tab("general", "Spell categories"); flush()
    -- The dropdown stores the pick and asks for a panel refresh; the harness's page is never "shown",
    -- so the refresh is drawn by showing it, as tests/page_helpers.lua's rerender does.
    local function pickCategory(key)
        NS.GeneralUserCategories.SetSelected(key); P.rerender("General"); flush()
    end
    B:transition("spellCategoryPickLongest", function() pickCategory("hardCC") end,
        spec("spellCategoryPickLongest", { iters = 10, setup = function() pickCategory("defensives") end }))
    pickCategory("defensives")

    -- ── MEASURED, the fix elsewhere (fix items 6 and 8) ──
    -- Filters -> Categories (the audit's row 8) already draws only the container's aura type's
    -- categories (settings/Schema.lua's rowApplies over each row's `auraTypes`), and a value write
    -- refreshes its grid in place; what was left was a tab switch drawing ~7 ChoiceGrid widgets a
    -- category, which the Filters section's kept tabs (LibKa0s#160, docs/performance.md) cut: the
    -- first iteration builds the tab, the rest re-show it.
    -- The rail to Bars (row 9) waits on X-1. Both pinned at today's figures, so the library work has
    -- a number to beat and a regression here shows.
    -- The registry is Advanced's 20 here: the first buff and the first debuff container of it.
    local function firstOf(auraType, style)
        for _, c in ipairs(NS.Database.GetContainers()) do
            if c.auraType == auraType and (not style or c.style == style) then return c.id end
        end
    end
    show("Containers")
    H.SelectContainer(firstOf("HELPFUL")); P.rail("filters"); flush()
    tabCheck("filtersTab", "filters", "Categories", "General")
    H.SelectContainer(firstOf("HARMFUL")); P.rail("filters"); flush()
    tabCheck("filtersTabHarmful", "filters", "Categories", "General")
    railCheck("bars", firstOf("HELPFUL", "bars"))

    -- ── every frame a Healer or Intermediate preview takes to land (PL-R-AuraMaster review) ──
    -- Healer's 10 containers are more than ContainerManager.APPLY_WHOLE, so its pick's own frame
    -- (pickHealer<Style> above) holds only the first apply slice: the rest, and every dress, land on
    -- the frames after it, measured here. Intermediate (9) is sliced the same. Appended last, so the
    -- rows above keep their byte figures.
    for _, name in ipairs({ "intermediate", "healer" }) do
        local key = "pick" .. name:gsub("^%l", string.upper) .. "Land"
        B:stepped(key, function() flush(); return settled() end, spec(key, {
            budget = 16, start = function()
                Presets.BeginPreview("empty", "bars"); drain()
                Presets.BeginPreview(name, "bars")
            end }))
    end
    Presets.EndPreview(false); drain()

    return B, function()
        api.restore()
        return B:finish(true)
    end
end
