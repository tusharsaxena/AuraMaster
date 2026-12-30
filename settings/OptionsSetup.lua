local addonName, NS = ...

-- settings/OptionsSetup.lua — wires the addon into LibKa0s-Options-1.0 (options-ui-§1).
--
-- The canvas shell, the schema-row → AceGUI makers, the two-column flow engine, the chrome band and
-- the tabbed page itself -- the strip, the stale-tab heal, the tab switch, the nav rail and the page
-- banner with its create button -- are the library's (O.RenderTabbedSchema, O.NavRail, O.PageBanner).
-- This file is the part that is ours: where a value lives, which rows belong to which page, what a
-- color looks like on disk -- and the Containers page — its band, its nav rail and its sections (#6),
-- with Helpers.RenderPage, which maps this addon's page spec onto the library's tabbed page.
--
-- Loads after settings/Slash.lua and BEFORE every settings/<page>.lua, because those files call
-- the composers (NS.Helpers.FontGroup, …) at FILE LOAD.

local L = NS.L
local print = NS.Print

local PARENT_TITLE = "Ka0s Aura Master"

-- THE ONE ROW NO RESET THIS PANEL RUNS MAY TOUCH (launcher-§3, standard v2.54.0).
--
-- Whether the minimap button is shown is a PER-INSTALLATION DISPLAY PREFERENCE, the same class of
-- thing as the POSITION LibDBIcon keeps in the very same table and that no reset in the collection
-- touches. Nobody has ever wanted "reset my settings" to mean "and put the button back on my
-- minimap". That is a property of the setting, and it does NOT follow from the row living in the
-- global store: *Reset all settings* here is a profile reset and misses it for that reason, but this
-- page's own DEFAULTS button walks every General row carrying a `default` and reached it — the row
-- is on General, it declares `default = true` (shown), so one press un-hid a button the player had
-- deliberately hidden. Measured, not assumed: `Helpers.RestoreDefaults("general")` did exactly that
-- before this veto existed.
--
-- The veto is the descriptor's `applyDefault`, which is the library's SINGLE reset seam — both
-- O.RestoreDefaults (a page's Defaults) and O.RestoreAllDefaults call it and nothing else — so one
-- clause covers both resets and any reset walk added later. `/am reset global.minimap.shown` is NOT
-- vetoed and must not be: that is the player naming this one row, which is how they bring a hidden
-- button back, and settings/Slash.lua's descriptor carries its own applyDefault for exactly that.
local MINIMAP_PATH = NS.MINIMAP_PATH -- settings/Schema.lua spells it once; it loads first

-- The preset picker's ACCOUNT latch (presets spec section 18.5) is vetoed for the same kind of
-- reason: it is account-wide, and General's Defaults is a press on one profile's page, so it must
-- not offer the picker again on every other profile of the account. `/am reset` names it and is
-- not vetoed.
local ACCOUNT_PICKER_PATH = "global.presets.pickerSeen"

local function vetoedFromPanelReset(row)
    return row.path == MINIMAP_PATH or row.path == ACCOUNT_PICKER_PATH
end

-- The one rule about what a global reset must not touch, named once because it is enforced twice:
-- by the library through skipRestoreAll, and by the degradation stub's own reset loop. It vetoes
-- the minimap row (above), the Profiles page and every profile-backed row (options-ui-§12): the
-- global reset IS a profile reset, so what the walk keeps is only what a profile reset cannot
-- reach — the session rows.
local function vetoedFromResetAll(row)
    if vetoedFromPanelReset(row) then return true end
    if row.page == "profiles" then return true end
    return not row.sessionOnly
end

-- ---------------------------------------------------------------------------
-- The addon's dropdown
-- ---------------------------------------------------------------------------

-- WHY A TYPE OF ITS OWN. The stock Dropdown's closed box is the Blizzard UIDropDownMenuTemplate's
-- `$parentText`, which AceGUI adopts without ever justifying it, and AceGUI pools widgets by type
-- name across every addon loaded. So one caller that justifies a stock Dropdown LEFT hands that
-- justification to whichever panel is given the widget next: the Unit box read left on one opening
-- and right on the next (owner, 2026-09-30). A second type name is a second pool: every widget in
-- it is ours, justified LEFT on every acquire, and none ever returns to the stock pool.
local DROPDOWN_WIDGET = NS.Constants.DROPDOWN_WIDGET

--- Register the addon's left-justified Dropdown over the stock one `AceGUI` holds now. A no-op when
--- the stock constructor or its version cannot be read (the headless kit), in which case
--- NS.CreateDropdown and every schema row fall back to the stock type.
--- @param AceGUI table
function NS.RegisterDropdownWidget(AceGUI)
    local registry = type(AceGUI) == "table" and AceGUI.WidgetRegistry
    local base = type(registry) == "table" and registry.Dropdown
    local version = type(base) == "function" and AceGUI.GetWidgetVersion and AceGUI:GetWidgetVersion("Dropdown")
    if type(version) ~= "number" then return end
    AceGUI:RegisterWidgetType(DROPDOWN_WIDGET, function()
        local w = base()
        w.type = DROPDOWN_WIDGET              -- released into this type's pool, never the stock one
        local acquire = w.OnAcquire
        w.OnAcquire = function(self)
            if acquire then acquire(self) end
            local fs = self.text
            if type(fs) == "table" and fs.SetJustifyH then fs:SetJustifyH("LEFT") end
        end
        return w
    end, version)
    -- THE SKIN PAINTS IT AS A DROPDOWN (AM-G1, LibKa0s SkinAce minor 4): the library's painter
    -- dispatches on the widget's type name, so a type of our own would stay stock under every skin.
    -- Naming its base once lets PaintAce, the Options proxy (every schema row with `values`), the
    -- durability hooks and the release restore treat it as the stock Dropdown; the LEFT
    -- justification above is ours and the library never touches it.
    local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
    if Skin and type(Skin.AliasAceType) == "function" then Skin:AliasAceType(DROPDOWN_WIDGET, "Dropdown") end
end

--- A dropdown for the addon's own hand-built controls: the addon's type once registered, the stock
--- one otherwise, painted for this owner's skin (core/SkinSetup.lua; the alias above lets the
--- painter treat the addon's type as the stock Dropdown).
function NS.CreateDropdown()
    local AceGUI = NS.AceGUI
    local dd
    if AceGUI.GetWidgetVersion and AceGUI:GetWidgetVersion(DROPDOWN_WIDGET) then
        dd = AceGUI:Create(DROPDOWN_WIDGET)
    else
        dd = AceGUI:Create("Dropdown")
    end
    NS.SkinPaintAce(dd)
    return dd
end

local lib = LibStub and LibStub("LibKa0s-Options-1.0", true)

--- What the PANEL shows for `path`. A row may carry `panelGet()`, answering the value to show in
--- place of the stored one, or nil to show what is stored: Layout's Fill and growth rows show the
--- flow an attached container inherits (L-6). Only the panel reads through here — /am get
--- (settings/Slash.lua's own descriptor) and every module read the store — so what is written and
--- what a detach restores stay the container's own.
local function panelRead(path)
    local row = NS.FindSchemaRow(path)
    if row and row.panelGet then
        local shown = row.panelGet()
        if shown ~= nil then return shown end
    end
    return NS.GetSetting(path)
end

--- A write from the panel that must be confirmed first (batch 9 GC-1). A row may carry
--- `confirmWrite(value, id)`, handed the value and the selected container's id, answering nil to write
--- at once, or the StaticPopupDialogs key of the popup to ask with and its text. Then nothing is
--- written here: the popup carries { path, value, id } as its data and its OnAccept writes through the
--- seam, and the panel is redrawn on the next frame, so the widget shows the stored value again until
--- the player answers. Panel only: `/am set` and the resets write through NS.SetByPath unasked.
--- @return boolean  true when the write was handed to a popup
local function confirmFirst(path, value)
    local row = NS.FindSchemaRow(path)
    if not (row and row.confirmWrite) then return false end
    local _, id = NS.ActiveContainer()
    local which, text = row.confirmWrite(value, id)
    if not which then return false end
    -- No confirmation opens in combat: the press is refused through the library (options-ui-§2),
    -- and the panel redraws to the stored value.
    if NS.Helpers.RefuseInCombat("set", path) then
        NS.RequestPanelRefresh()
        return true
    end
    local popup = StaticPopup_Show(which, text)
    if popup then popup.data = { path = path, value = value, id = id } end
    NS.RequestPanelRefresh()
    return true
end

--- A text row's save asked for a redraw (a rename re-lists every picker, a template moves the
--- controls around it): run it now, inside the save, so the box is drawn again once and not a frame
--- after its text turned green. The green two seconds no longer depend on it: from OptionsSaveBox
--- minor 2 (LibKa0s v1.151.1) they reach a box drawn later too.
local function redrawTextRow(path)
    local row = NS.FindSchemaRow(path)
    if row and row.dialogControl == "EditBox" then NS.FlushPanelRefresh() end
end

local descriptor = {
    parentTitle   = PARENT_TITLE,
    mainPanelName = "AuraMasterMainPanel",
    -- The folder name (first vararg), not the MasterControls display label: LibKa0s-Options-1.0
    -- draws every IdList help mark with this addon's vendored `info` art through it (LibKa0s#42).
    addonName     = addonName,

    print = function(line) print(line) end,
    debug = function(tag, fmt, ...) NS.Debug(tag, fmt, ...) end,

    get          = panelRead,
    -- A refusal that carries its row's own reason (the Text template's parser) is printed, the same
    -- two lines `/am set` prints. A bare refusal stays silent, as it always has. A row's confirmWrite
    -- may hand the write to a popup instead (confirmFirst).
    -- IT ANSWERS WHETHER THE VALUE WAS STORED, for a text row's save box (options-ui-§36): a refused
    -- text stays in the box, not saved. Without an answer the library compares the stored value before
    -- and after, and reads a name made unique back to the one already stored as refused.
    set          = function(path, value)
        if confirmFirst(path, value) then return false end
        local ok, err, why = NS.SetByPath(path, value)
        if not ok and why then
            print(err)
            print("  " .. why)
        end
        if ok then redrawTextRow(path) end
        return ok and true or false
    end,
    -- THE PANEL'S ONE RESET SEAM, and therefore where the minimap veto lives (above).
    -- It answers false for a row it left alone (LibKa0s v1.151.1), so a page's Defaults keeps the
    -- unsaved text of a row it does not reset: the container's Name, whose row is `noReset`.
    applyDefault = function(row)
        if vetoedFromPanelReset(row) then return false end
        return (NS.ApplyDefault(row))
    end,
    allRows      = function() return NS.Schema end,
    rowsForPage  = function(pageKey, filter) return NS.SchemaForPage(pageKey, filter) end,

    skipRestoreAll = vetoedFromResetAll,
    -- RESET ALL SETTINGS IS A PROFILE RESET (options-ui-§12). AceDB empties the active profile —
    -- every container with it — the defaults merge back, and OnProfileReset reaches
    -- NS.OnProfileChanged (core/AuraMaster.lua), which re-seeds the starter containers and rebuilds
    -- everything. Positions live in the profile and come back with it.
    resetProfile = function()
        local db = NS.db
        if db and db.ResetProfile then db:ResetProfile() end
    end,
    -- This addon ships the AceDBOptions Profiles sub-page (settings/Profiles.lua), so the Reset-all
    -- tooltip names the equivalence options-ui-§12 asks for: "the same thing Profiles → Reset Profile does"
    -- (LibKa0s-Options minor 18). Read by MasterControls alone, with resetProfile supplied.
    profilesPage = true,
    -- The bulk bracket (LibKa0s-Options minor 16, debug-logging-§10), paired as the contract asks:
    -- RestoreDefaults and RestoreAllDefaults write through the seam muted, and settings/Schema.lua
    -- logs the act once. A Reset all is logged by NS.OnProfileReset alone.
    bulkBegin = function(...) NS.Bulk.Begin(...) end,
    bulkEnd   = function(...) NS.Bulk.End(...) end,

    scheduleTimer = function(fn, delay) return NS.addon:ScheduleTimer(fn, delay) end,
    getLSM        = function() return LibStub("LibSharedMedia-3.0", true) end,
    validate      = function() NS.ValidateSchema() end,
    onAceGUI      = function(AceGUI)
        NS.AceGUI = AceGUI
        NS.RegisterDropdownWidget(AceGUI)
    end,
    buildMain     = function(ctx)
        if NS.Helpers and NS.Helpers.BuildMainContent then NS.Helpers.BuildMainContent(ctx) end
    end,

    colorDecode = function(c)
        if type(c) ~= "table" then c = {} end
        return c.r or 1, c.g or 1, c.b or 1, c.a or 1
    end,
    colorEncode = function(r, g, b, a) return { r = r, g = g, b = b, a = a or 1 } end,
}

-- ---------------------------------------------------------------------------
-- The degradation stub — LOAD-COMPLETING, not member-answering (options-ui-§1)
-- ---------------------------------------------------------------------------
--
-- Every page file calls a composer inside NS.RegisterSchemaRows AT FILE LOAD. With any of those
-- nil the page file raises, its rows never register, and most of the schema — with /am list,
-- /am set and the profile defaults — silently vanishes. So this stub publishes, real enough to
-- finish the load, every member a page file touches at load (measured by deleting one and
-- re-running tests/degraded_env.lua), plus the recovery reset. Every other function member of the
-- live instance, the host's own decorations included, is carried too, as a no-op or one honest
-- line: load-completing narrows what a member does, never which members exist (testing-§8). What
-- it never carries is a copy of the library: no widget maker's body, no flow engine, no header, no
-- LAYOUT or composer constant, no AceGUI, no media lister.
--
-- The composers answer AN EMPTY ROW LIST (options-ui-§1, v2.64.0 of the standard): the page files
-- finish loading and register their own hand-written rows, and every composed block is simply absent
-- from this build's schema. A host copy of a composed block here is anti-pattern #73 -- the copy
-- that drifts from the library it stands in for. The two master paths the host verbs still write,
-- `enabled` and `locked`, reach the seam through settings/Schema.lua's NS.WRITE_THROUGH instead of
-- through a row (route (a)); `/am set` on any composed path answers the library-absent line.
-- tests/test_surface_parity.lua pins the member set against the live instance;
-- tests/test_optionssetup.lua pins the full count, the library-absent count and the named delta.

-- ---------------------------------------------------------------------------
-- The Containers page's sections (#6)
-- ---------------------------------------------------------------------------
--
-- One config page per container (docs/superpowers/specs/2026-09-26-settings-redesign-design.md): the
-- Containers page draws a nav rail whose entries are these sections, and a section renders its own
-- page key's rows through Helpers.RenderPage exactly as the sub-page it replaced did. A section IS a
-- former page key, so every row path, /am set and Defaults are unchanged. Each settings/<section>.lua
-- registers at FILE LOAD, and the registry lives on BOTH arms: a library-absent build still needs the
-- style gates below.
local sections = {}

-- The rail's order: General first (options-ui-§14: the page opens on it), then Filters, Layout and
-- the one style section the container is drawn in. Not the TOC's order: the page files load in any.
local GENERAL_SECTION = "containers"
local SECTION_ORDER = { GENERAL_SECTION, "filters", "layout", "bars", "icons", "text" }

-- Each style section's gate, by page key: modules/Diagnostics.lua reads it to tell a stored value the
-- container's style leaves unused from one in use (B9 DX-2). Derived from the section's `style` --
-- the same fact that decides whether the rail lists it -- so the two cannot disagree.
NS.ContainerPageDisabledFor = NS.ContainerPageDisabledFor or {}

--- Register one section of the Containers page.
--- @param key string    the section's page key: the `page` its schema rows carry
--- @param label string  the rail entry's label
--- @param spec table    Helpers.RenderPage's page spec, plus `style` (listed on the rail only for a
---                      container drawn in that style) and `tooltip` (the rail entry's)
function NS.RegisterContainerSection(key, label, spec)
    spec = spec or {}
    local style = spec.style
    sections[key] = { key = key, label = label, spec = spec, style = style, tooltip = spec.tooltip }
    NS.ContainerPageDisabledFor[key] = style and function(c) return c.style ~= style end or nil
end

if not lib then
    local function sayMissing() NS.Printf(L["%s, so the settings panel is unavailable."], NS.LIBKA0S_MISSING) end
    local Helpers = {}
    NS.Helpers = Helpers

    -- Every composer answers an empty row list: the composed block is the library's, and a build
    -- without the library has none (options-ui-§1; a copy here is anti-pattern #73).
    local function noRows() return {} end
    Helpers.ColorPair   = noRows
    Helpers.FontGroup   = noRows
    Helpers.BorderGroup = noRows
    Helpers.BarGroup    = noRows
    -- The General > Window tab's fade rows (LibKa0s v1.134.0, OptionsAppearance minor 9, LibKa0s#98):
    -- no library, no fader, so no rows.
    Helpers.FadeRows    = noRows

    -- The literal options-ui-§15 mandates; settings/General.lua reads it by name, so both builds
    -- answer it.
    Helpers.MASTER_GROUP = "Master controls"
    Helpers.MasterControls = function() return {}, function() end end

    -- Kept although it is reached at call time: `/am resetall` is a recovery path, and the player
    -- whose panel will not open is the one who needs it.
    -- One bulk act, like the library's: the session rows are written muted, and the profile reset
    -- is logged once, by NS.OnProfileReset (debug-logging-§10). The act says it reset the profile on
    -- `info`, the BulkRun contract (settings/Schema.lua's NS.Bulk).
    Helpers.RestoreAllDefaults = function()
        NS.Bulk.Run("reset", "all", function(info)
            for _, row in ipairs(NS.Schema or {}) do
                if not vetoedFromResetAll(row) then NS.ApplyDefault(row) end
            end
            local db = NS.db
            if not (db and db.ResetProfile) then return end
            db:ResetProfile()
            info.profileReset = true
        end)
    end

    -- Reached only from a builder, a render or a user action, and a library-less build draws no
    -- panel, so a no-op is the honest answer (options-ui-§1). Every function member of the live
    -- instance is here, the host decorations below the `return` included, so no call site finds a
    -- member missing (testing-§8, tests/test_surface_parity.lua).
    for _, name in ipairs({
        -- refreshers and resets
        "RefreshAllPanels", "RefreshScalars", "RefreshPanel", "RestoreDefaults",
        -- panel shell and registration
        "CreatePanel", "RegisterOptionsPage", "EnsureDefaultsButton", "EnsureScroll", "ClearScroll",
        "PatchAlwaysShowScrollbar", "SetChromeHeight", "SetRenderer", "BuildLandingPage",
        -- renderers and widget makers
        "RenderRows", "RenderGrid", "RenderField", "RenderSchema", "RenderTabbedSchema", "Section",
        "AddSpacer", "TextRow", "TabStrip", "SubTabStrip", "PageHeader", "PageBanner", "PositionBlock",
        -- A label's font (LibKa0s v1.85.0, OptionsWidgets minor 43): no library, no widget to set it on.
        "LabelFont",
        "InlineButtonPair", "SessionCheckbox", "AttachTooltip", "ChoiceGrid", "ResolveId", "IdInput",
        "IdList", "Drawer", "UnnamedCandidates", "SelectTab", "NavRail", "SelectSection",
        -- The rail's side tabs (LibKa0s v1.100.0, OptionsNav minor 7): no library, no rail.
        "SideTabs",
        -- Keybindings tab, strata and Reset-all tooltips (OptionsKeybinds 2, OptionsCompose 8 and 11)
        "KeybindingsTab", "KeybindRows", "StrataTooltip", "ResetAllTooltip",
        -- this addon's decorations on the live instance (defined below the `return`)
        "SelectContainer", "ContainerBanner", "RenderWarnings", "RenderPage", "RenderContainerPage",
        "LandOnGeneral",
        -- The icon chooser row and its shared lease (LibKa0s v1.123.0, OptionsIconChooser minor 1):
        -- no library, no row to draw.
        "IconChooser", "IconChooserLease", "IconChooserStandDown", "IconChooserStandUp",
        "IconChooserIsStoodDown",
        -- Kept tabs (LibKa0s v1.137.0, OptionsTabbed minor 4): no library, no tabbed body to keep.
        "ViewSwitch", "ForgetTabs",
        -- A kept body's probe (LibKa0s v1.138.0, OptionsTabbed minor 5): no library, nothing kept.
        "KeepProbe",
        -- A kept body's own objects and later fill (LibKa0s v1.139.0, OptionsTabbed minor 6).
        "KeepOwn", "KeepDefer",
        -- The save box (LibKa0s v1.151.0, OptionsSaveBox): no library, so no box made, no
        -- state to read and no unsaved text to drop.
        "SaveBox", "SaveBoxState", "DropSaveDrafts",
    }) do
        Helpers[name] = function() end
    end
    -- The one table member the ID widgets add: the hint strings a host tooltip may quote. The host
    -- keeps its own localized copy, so an empty table is the inert answer.
    Helpers.ID_NAME_HINT = {}
    -- The Defaults-tooltip line the Keybindings tab adds (OptionsKeybinds 2): empty, since a build
    -- without the library draws no tooltip to end with it.
    Helpers.KEYBINDS_UNCHANGED = ""
    -- The Skin tab (LibKa0s v1.78.0, OptionsAppearance minor 1; skinning-§3), owed by every Options
    -- stub, adopted or not. On this path RenderTabbedSchema draws no tabs and EnsureScroll answers
    -- nil, so the entry is inert and AppearanceRows answers nil, as the live one does when it cannot
    -- draw. Labeled "Skin" since OptionsAppearance minor 3 (v1.79.0); the key stays "Appearance".
    Helpers.AppearanceTab = function()
        return { key = "Appearance", label = "Skin", render = function() end }
    end
    Helpers.AppearanceRows = function() return nil end
    -- The first-run skin picker (LibKa0s v1.79.0, OptionsSkinPicker minor 1). Without the library
    -- there is no skin to pick: SkinPicker draws nothing and answers nil (never the live one's
    -- second value, "queued": there is no queue), and HideSkinPicker is a no-op.
    Helpers.SkinPicker = function() return nil end
    Helpers.HideSkinPicker = function() end
    -- `/am skin`'s act (LibKa0s v1.82.0, OptionsSkinPicker minor 3's O.SkinVerb, ruling D-16):
    -- without the library nothing opens, and the reason is "absent", which NS.RunSkinVerb words.
    Helpers.SkinVerb = function() return nil, "absent" end
    Helpers.SkinNotice = function() return nil, "unavailable" end
    -- The notice's combat retry (LibKa0s v1.129.0, OptionsSkinPickerQueue minor 2): an inert notice,
    -- since there is nothing to show and so nothing to retry or cancel.
    Helpers.SkinNoticeArm = function()
        return {
            Ask = function() return nil, "unavailable" end,
            Cancel = function() end,
            Pending = function() return false end,
        }
    end
    -- The combat refusal a host's own confirmation asks (LibKa0s v1.130.0, Options minor 41,
    -- options-ui-§2). Without the library no settings page is drawn, so no confirmation opens from
    -- one, and there is no lock to refuse under: false, "not refused".
    Helpers.RefuseInCombat = function() return false end
    Helpers.CreateOptionsPanel = sayMissing
    Helpers.OpenOptionsPanel = sayMissing

    NS.RegisterOptionsPage = function() end
    NS.RefreshOptionsPanel = function() end
    NS.CreateOptionsPanel  = function() sayMissing() end
    NS.OpenOptionsPanel    = function() sayMissing() end
    NS.OpenOptionsPage     = function() sayMissing() end
    return
end

-- ---------------------------------------------------------------------------
-- The live wiring
-- ---------------------------------------------------------------------------

-- NS.Helpers IS the library instance, decorated in place — never a copy — so a host helper added
-- below can call the library's members and a suite spying on one sees the one callers see.
NS.Helpers = lib:New(descriptor)
local Helpers = NS.Helpers

-- Every Blizzard subcategory a page registered, by page key, so NS.OpenOptionsPage can jump there
-- and the frame picker can bring the player back to the page it started from. Filled by EVERY
-- registered page, not only container pages (N-3): a builder that returns nothing (the
-- library-less stub path, or a build that bails before Settings.RegisterCanvasLayoutSubcategory
-- exists) simply leaves that key unset, and NS.OpenOptionsPage falls back to the main panel.
local categories = {}

NS.RegisterOptionsPage = function(key, name, builder)
    Helpers.RegisterOptionsPage(key, name, function(mainCategory)
        local cat = builder(mainCategory)
        if cat then categories[key] = cat end
        return cat
    end)
end
NS.CreateOptionsPanel  = function() Helpers.CreateOptionsPanel() end
NS.OpenOptionsPanel    = function() Helpers.OpenOptionsPanel() end
NS.RefreshOptionsPanel = function() Helpers.RefreshAllPanels() end

--- Open the settings window at one page. Refuses under combat lockdown exactly as the library's
--- own open does (options-ui-§2) — a category switch is protected, so it is refused, never deferred.
function NS.OpenOptionsPage(pageKey)
    if InCombatLockdown() then
        if NS.Debug then NS.Debug("Cfg", "open %s refused (in combat)", pageKey) end
        NS.Printf("|cff808080%s|r", L["cannot open settings during combat — Blizzard's category-switch is protected"])
        return
    end
    -- A former sub-page key is a section of Containers now (#6): select it, then open Containers.
    -- "containers" itself keeps the section the player left (an anchor's right-click means "this
    -- container", not "General"), and a style key the container is not drawn in selects nothing.
    if sections[pageKey] then
        if pageKey ~= GENERAL_SECTION then Helpers.SelectSection(pageKey) end
        pageKey = GENERAL_SECTION
    end
    local cat = categories[pageKey]
    if cat and cat.GetID and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(cat:GetID())
    else
        Helpers.OpenOptionsPanel()
    end
end

-- A structural refresh requested from inside a widget's own callback — a dropdown that changes
-- which rows exist — is run on the NEXT frame, so the render never releases the widget whose
-- callback is still on the stack. Coalesced: ten requests in one frame are one refresh.
local refreshQueued = false

--- Run a refresh already asked for now; nothing without one. For a save box, whose save is the one
--- callback the library lets a redraw release its own widget from (redrawTextRow above).
function NS.FlushPanelRefresh()
    if not refreshQueued then return end
    refreshQueued = false
    Helpers.RefreshAllPanels()
end

function NS.RequestPanelRefresh()
    if refreshQueued then return end
    refreshQueued = true
    C_Timer.After(0, NS.FlushPanelRefresh)
end

-- The registry changed (a container created, deleted, renamed, copied onto): every banner lists
-- containers and every per-container page may now be looking at a different one. Subscribed on
-- this file's own bus target (architecture-§4).
local ev = NS.NewBusTarget()
ev:RegisterMessage(NS.MSG.CONTAINERS_CHANGED, function() NS.RequestPanelRefresh() end)

-- ---------------------------------------------------------------------------
-- The container banner and the per-container page renderer
-- ---------------------------------------------------------------------------

local C = NS.Constants

--- The picker's entries: every container, labeled with what it shows, by name (B2-2). The type and
--- style labels are shown as translated: casing belongs to the translation, and a byte-wise
--- string.lower would miss non-ASCII capitals and decapitalize German nouns (AM-R-06).
local function containerList()
    local list, order = {}, {}
    for _, c in ipairs(NS.Database.GetContainersByName()) do
        list[c.id] = ("%s  %s(%s %s, %s)|r"):format(tostring(c.name), NS.PanelEscape("am.note") or "",
            L[C.UNIT_LABELS[c.unit] or tostring(c.unit)],
            L[C.AURA_TYPE_LABELS[c.auraType] or tostring(c.auraType)],
            L[C.STYLE_LABELS[c.style] or tostring(c.style)])
        order[#order + 1] = c.id
    end
    return list, order
end

--- Point every per-container page at container `id`: the ONE writer of the selection from the
--- panel. A structural refresh follows, because the other pages did not change VALUE, they
--- changed SUBJECT.
function Helpers.SelectContainer(id)
    if NS.State then NS.State.SetActiveContainer(id) end
    Helpers.RefreshAllPanels()
end

local BANNER_TOOLTIP = "Which container the settings on this page apply to. Every container is configured independently; the choice is shared by every page."

--- The banner every per-container page draws (options-ui-§14): the picker itself, the page's only
--- picker, re-read at render time so two pages can never disagree.
---
--- `opts` (optional) = { tooltip, action }. The Containers page passes its own tooltip and its create
--- act as `action`, which O.PageBanner draws in the band's right half, level with the picker: the
--- picker+create band options-ui-§14 describes, drawn by the library rather than by this file.
--- The library keeps the Dropdown and the Button and gives both back to AceGUI once the next band
--- is drawn (LibKa0s OptionsTabs minor 4), so this file holds neither.
function Helpers.ContainerBanner(ctx, opts)
    opts = opts or {}
    local list, order = containerList()
    local _, activeId = NS.ActiveContainer()
    return Helpers.PageBanner(ctx, {
        label    = L["Container"],
        tooltip  = opts.tooltip or L[BANNER_TOOLTIP],
        list     = list,
        order    = order,
        value    = activeId,
        onSelect = function(id)
            if id == nil or id == activeId then return end
            Helpers.SelectContainer(id)
        end,
        action   = opts.action,
    })
end

--- One orange line per thing the aura engine will silently not do for this container, above the
--- tab's rows (modules/FilterCompiler.lua's plan warnings). The last one carries the row gap under
--- it, so it does not run straight into the first section's heading (the owner's request,
--- 2026-10-02; `gapBelow`, OptionsWidgets minor 47, LibKa0s#127).
function Helpers.RenderWarnings(ctx, cfg)
    local plan = NS.FilterCompiler.Compile(cfg, NS.FilterCompiler.ProfileContext())
    local warnings = plan.warnings or {}
    local n = #warnings
    for i, w in ipairs(warnings) do
        Helpers.TextRow(ctx, (NS.PanelEscape("am.planWarn") or "") .. L[w] .. "|r",
            i == n and { gapBelow = true } or nil)
    end
end

-- ---------------------------------------------------------------------------
-- The tabbed page: this addon's page spec, mapped onto the library's
-- ---------------------------------------------------------------------------

-- LEAVING A TAB. A tab whose spec carries `onLeave` (the General page's Presets tab, whose preview
-- must end when the player moves on, spec 2026-11-14-auramaster-presets sections 6 and 16.4) is told
-- once when the page stops showing it: a later render that draws another tab or another section, or
-- the panel's own OnHide. The library has no leave callback; a tab click is its alone (it re-renders
-- the strip and the body without calling back). Every render calls the page's `chrome` before the
-- tab's content, a schema tab the library draws itself included, so the chrome below is where any
-- click lands; a host tab's render checks again, and Helpers.RenderContainerPage checks before it
-- draws a section. A redraw of the same tab is not a leave. The record is the ctx's `__tabLeave`
-- (this file already keeps the section state there); `__tabLeft` marks a render a leave started.

--- Tell the tab `ctx` last drew with an `onLeave` that it was left, once.
local function fireLeave(ctx)
    local held = ctx.__tabLeave
    if not held then return end
    ctx.__tabLeave = nil
    held.fn()
end

-- One OnHide hook per page context, keyed by the ctx (the library's table) rather than a flag on it.
local leaveHooked = setmetatable({}, { __mode = "k" })

local function hookLeaveOnHide(ctx)
    local panel = ctx.panel
    if leaveHooked[ctx] or type(panel) ~= "table" or type(panel.HookScript) ~= "function" then return end
    leaveHooked[ctx] = true
    panel:HookScript("OnHide", function() fireLeave(ctx) end)
end

--- Host tab `key` is being drawn on `ctx`: a tab held for a leave that is not this one is told first.
--- Answers whether it was (the registry may have changed under the render that is starting).
local function tabDrawn(ctx, key, onLeave)
    local held, left = ctx.__tabLeave, ctx.__tabLeft or false
    if held and held.key ~= key then
        fireLeave(ctx)
        left = true
    end
    if onLeave then
        ctx.__tabLeave = { key = key, section = ctx.activeSection, fn = onLeave }
        hookLeaveOnHide(ctx)
    end
    return left
end

--- The page's own tabs as the library takes them: those the container's aura type admits, each
--- handed the container as well as its rows. One keyed by a schema group takes that group's place
--- and is handed its rows; one with `before` is drawn ahead of the tab it names (LibKa0s Options
--- 24.31.4.7.4, `opts.tabs`). One with `onLeave` is told when the page moves off it (above); a tab
--- drawn just after such a leave is handed the container as it now stands.
local function hostTabs(spec, cfg)
    local out = {}
    for _, t in ipairs(spec.tabs or {}) do
        if not t.auraTypes or (cfg and t.auraTypes[cfg.auraType]) then
            local render, onLeave, key, n = t.render, t.onLeave, t.key, #out
            local entry = {
                key = t.key, label = t.label, tooltip = t.tooltip, before = t.before,
                render = function(ctx, rows)
                    local left = tabDrawn(ctx, key, onLeave)
                    return render(ctx, left and NS.ActiveContainer() or cfg, rows)
                end,
            }
            -- A tab told when it is left is never kept: a re-show runs no render, so nothing would
            -- arm its leave again (KEPT TABS, below). Every other tab leaves `keep` nil, deferring to
            -- the page's. An `if`, never an and/or: `x and false or nil` is nil whatever x is.
            if onLeave then entry.keep = false end
            out[n + 1] = entry
        end
    end
    return out
end

--- The render's chrome, ahead of every tab's content: a tab held for a leave that this render does
--- not draw is told first (a schema tab's click reaches no host render), then the spec's `intro`,
--- handed the container as the leave left it.
local function pageChrome(intro, cfg)
    return function(c)
        local held = c.__tabLeave
        c.__tabLeft = nil
        if held and held.key ~= c.activeTab then
            fireLeave(c)
            c.__tabLeft = true
        end
        local now = c.__tabLeft and NS.ActiveContainer() or cfg
        if intro and now then intro(c, now) end
    end
end

-- KEPT TABS (LibKa0s#160, OptionsTabbed 5). A spec with `keep = true` keeps the body of each tab
-- the player leaves and re-shows it on the click back, values re-read by its refreshers and no
-- widget made, across tab clicks and rail clicks (each a view switch). A structural refresh (a
-- container picked, a profile change, a write that redraws the page) lets every kept body go. The
-- spec's `keepKey(cfg, id)` names everything its bespoke tabs draw from beyond their rows and their
-- values -- the container, and the state their notes and sections are gated on -- so a body drawn
-- for other state is never re-shown: it is built anew.

--- The library's `opts` for one render of a page with a container (or an addon-wide page).
local function pageOpts(spec, cfg)
    local opts = { tabs = hostTabs(spec, cfg), cfg = cfg, chrome = pageChrome(spec.intro, cfg) }
    if spec.keep then
        opts.keep = true
        local keyOf = spec.keepKey
        opts.keepKey = function()
            local c, id = NS.ActiveContainer()
            if keyOf then return keyOf(c, id) end
            return tostring(id)
        end
    end
    return opts
end

--- Render one tabbed page through the library's O.RenderTabbedSchema: the optional `banner(ctx)`
--- first (the strip reserves its band under it), then the strip over the page's schema groups and
--- its own tabs, then the active tab's content. The library owns the partition, the stale-tab heal,
--- the tab-switch re-render and the release of the banner's widgets; this wrapper owns only what the
--- page spec means for this addon. General calls it directly, and the Containers page, for each of
--- its sections, through RenderContainerPage. A per-container spec with no container draws nothing
--- past the banner. No caller asks for one: while there are no containers the rail lists only the
--- addon-wide General section (railSections below), so the placeholder strip this used to draw was
--- unreachable and #23 removed it.
---
--- `spec` fields, all optional:
---   addonWide            the page's tabs do not depend on a container existing (General)
---   tabs                 { { key, label, render(ctx, cfg, rows), auraTypes, before } }: the page's
---                        own tabs, drawn when the container's aura type is in `auraTypes` (or it
---                        has none); one keyed by a schema group replaces that group's rows, one
---                        with `before` is drawn ahead of the tab it names
---   intro(ctx, cfg)      drawn above every tab's content, when a container is selected
---   afterGroup           the flow engine's { [group] = fn(ctx) } hooks
---   pairWith             the flow engine's { [path] = maker(ctx, rowGroup) } right-half partners
---   keep, keepKey(cfg, id)  keep each tab's body across switches (KEPT TABS above), re-shown only
---                        while keepKey answers what it did when the tab was drawn
function Helpers.RenderPage(ctx, pageKey, spec, banner)
    spec = spec or {}
    Helpers.ClearScroll(ctx)
    local scroll = Helpers.EnsureScroll(ctx)
    if banner then banner(ctx) end
    local cfg = NS.ActiveContainer()
    if cfg or spec.addonWide then
        Helpers.RenderTabbedSchema(ctx, pageKey, spec.afterGroup, spec.pairWith, pageOpts(spec, cfg))
    end
    if scroll and scroll.DoLayout then scroll:DoLayout() end
end

-- ---------------------------------------------------------------------------
-- The Containers page: the band, the nav rail, and the selected section's tabs (#6)
-- ---------------------------------------------------------------------------
--
-- The rail lists General, Filters, Layout and the ONE style section the selected container is drawn
-- in; each section renders through Helpers.RenderPage with its own page key and spec, so every row,
-- default and slash path is the sub-page's it replaced. The section, and each section's tab, are
-- session state on the ctx and never persisted (options-ui-§13).

-- The Containers page's ctx, recorded when its builder binds it: the one page SelectSection moves.
local containersCtx

--- The sections the rail lists for container `cfg`, in rail order. General always (it is where a
--- container is made); the rest only with a container, and a style section only for its own style.
local function railSections(cfg)
    local out = {}
    for _, key in ipairs(SECTION_ORDER) do
        local s = sections[key]
        if s and (key == GENERAL_SECTION or (cfg and (s.style == nil or s.style == cfg.style))) then
            out[#out + 1] = s
        end
    end
    return out
end

--- The section to draw: the one the page holds while the rail still lists it; else, when it held a
--- style section, the container's own style section (a Style change renames the entry, spec §3);
--- else the first.
local function settleSection(ctx, list)
    local held = sections[ctx.activeSection]
    local fallback = list[1]
    for _, s in ipairs(list) do
        if s.key == ctx.activeSection then return s end
        if held and held.style and s.style then fallback = s end
    end
    return fallback
end

--- Keep the tab the page is on for the section it last drew. Called before ANYTHING moves the
--- section: a strip click is the library's alone (O.RenderTabbedSchema re-renders the strip and the
--- body without calling back here), so just before leaving is the one moment the host sees the tab.
local function stashTab(ctx)
    local drawn = ctx.__renderedSection
    if drawn then ctx.sectionTabs[drawn] = ctx.activeTab end
    ctx.__renderedSection = nil
end

--- Bind the Containers page's ctx (settings/Containers.lua's builder). The page opens on General.
--- Every section key names the same ctx in the test seam: a section is the page, drawn on it.
function Helpers.__bindContainersPage(ctx)
    containersCtx = ctx
    ctx.sectionTabs = {}
    ctx.activeSection = GENERAL_SECTION
    for key in pairs(sections) do Helpers.__pageCtx[key] = ctx end
    Helpers.__pageCtx[GENERAL_SECTION] = ctx
end

--- Render the Containers page: the container band (`band` = ContainerBanner's { tooltip, action }),
--- then the nav rail, then the selected section's strip and tab -- the library's draw order,
--- PageBanner, NavRail, TabStrip (options-ui-§13, §14).
function Helpers.RenderContainerPage(ctx, band)
    ctx.sectionTabs = ctx.sectionTabs or {}
    stashTab(ctx)
    local list = railSections(NS.ActiveContainer())
    local section = settleSection(ctx, list)
    -- A tab held for a leave (the Presets tab) that this render will not draw is told before
    -- anything is drawn, so the section drawn reads the registry as the leave left it.
    local held = ctx.__tabLeave
    if held and (held.section ~= section.key or ctx.sectionTabs[section.key] ~= held.key) then
        fireLeave(ctx)
        list = railSections(NS.ActiveContainer())
        section = settleSection(ctx, list)
    end
    ctx.activeSection = section.key
    ctx.activeTab = ctx.sectionTabs[section.key]
    local entries = {}
    for i, s in ipairs(list) do entries[i] = { key = s.key, label = s.label, tooltip = s.tooltip } end
    Helpers.RenderPage(ctx, section.key, section.spec, function(c)
        Helpers.ContainerBanner(c, band)
        Helpers.NavRail(c, {
            entries  = entries,
            value    = section.key,
            onSelect = function(key)
                stashTab(c)
                c.activeSection = key
                Helpers.RefreshPanel(c, true)
            end,
        })
    end)
    ctx.__renderedSection = section.key
end

--- Select section `key` on the Containers page, and optionally its tab: the one seam a link, a deep
--- link or a suite moves the section through. A hidden page is marked owed a render and draws the
--- section on its next show. Refused in combat, as a tab switch is (options-ui-§2). A style section
--- the selected container is not drawn in is not on the rail, and selecting it moves nothing.
--- @return boolean  whether the section was selected
function Helpers.SelectSection(key, tabKey)
    if Helpers.__combatRefused() then return false end
    local ctx = containersCtx
    if not ctx then return false end
    local listed = false
    for _, s in ipairs(railSections(NS.ActiveContainer())) do
        if s.key == key then listed = true end
    end
    if not listed then return false end
    stashTab(ctx)
    ctx.activeSection = key
    if tabKey ~= nil then ctx.sectionTabs[key] = tabKey end
    Helpers.RefreshPanel(ctx, true)
    return true
end

--- Put the Containers page on General and its General tab, whatever section and tab the player was
--- on (owner, 2026-09-26): a container just made is named and set up there. The section left keeps
--- its tab. Draws nothing and has no combat check of its own: its callers, New container and
--- `/am new`, have just created a container (CM.Create refuses in combat), and their refresh draws
--- the page, or marks a hidden one owed a render. It never opens the settings window.
function Helpers.LandOnGeneral()
    local ctx = containersCtx
    local general = sections[GENERAL_SECTION]
    if not (ctx and general) then return end
    ctx.sectionTabs = ctx.sectionTabs or {}
    stashTab(ctx)
    ctx.activeSection = GENERAL_SECTION
    local tabs = general.spec.tabs
    ctx.sectionTabs[GENERAL_SECTION] = tabs and tabs[1] and tabs[1].key
end

-- The library's SelectTab moves one PAGE's tab. A section key is no page any more (#6): it routes to
-- SelectSection, so a link written against the old page keys still lands. Any other key -- General,
-- the addon page, settings/Filters.lua's "See spells" -- is the library's.
local selectTab = Helpers.SelectTab
function Helpers.SelectTab(pageKey, tabKey)
    if sections[pageKey] then return Helpers.SelectSection(pageKey, tabKey) end
    return selectTab(pageKey, tabKey)
end

-- Test seam: the ctx each tabbed page built, by page key. The library keeps its registry private,
-- and a page whose ctx is unreachable is a page whose render is untested.
Helpers.__pageCtx = {}
