-- Headless test runner for Ka0s Aura Master.
-- Run from the repo root:  lua tests/run.lua        (add --list for the case inventory)
--
-- The registry, the assertions, the source loader and the universal WoW-API mock live in the shared
-- kit under tests/_kit/ (vendored from the LibKa0s repo's testkit/). What stays here is what is this
-- addon's: the load list, the lifecycle kick, and the suite list.

local Kit        = dofile("tests/_kit/framework.lua")
local Loader     = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")

local mocks = buildMocks()
local NS = {}

Loader.addonName = "AuraMaster"

-- The vendored library files, which the TOC reaches through libs\LibKa0s\LibKa0s.xml and so are
-- invisible to Loader.tocFiles. Derived from that XML: a hand-kept list short by one file does not
-- raise — the module never registers, its degradation stub takes over, and the suite measures the
-- stub (testing-§9).
local LIB_FILES = Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml")

-- The addon's own files come from the TOC, so this runner cannot drift from what the client loads.
local ADDON_FILES = Loader.tocFiles("AuraMaster.toc")

Loader.loadAll(LIB_FILES, NS, mocks)
Loader.loadAll(ADDON_FILES, NS, mocks)

-- The harness's container fixture, the pre-v19 starter set, written into the first profile prepared
-- (tests/starters_fixture.lua says why).
local Starters = dofile("tests/starters_fixture.lua")
Starters.install(NS)

-- Mirror the in-game lifecycle: OnInitialize (the database, the slash command), then OnEnable at
-- PLAYER_LOGIN (the containers, Blizzard's frames, the settings panel), then the coalesced first
-- apply the next frame would run.
NS.addon:OnInitialize()
-- The first-run picker leaves test mode alone in the harness (tests/picker_baseline.lua says why).
dofile("tests/picker_baseline.lua")(NS)
NS.addon:OnEnable()
mocks.__fireTimers()
-- The shared environment wears Ka0s Default on both kit profiles (tests/wear_ka0s.lua says why).
dofile("tests/wear_ka0s.lua")(NS, mocks)

-- The live halves the degradation stubs are compared against: INSTANCES, not library tables, so
-- registered by name before Kit.expose would auto-wire the wrong thing.
Kit.setSurfaceSource{
    ["LibKa0s-Options-1.0"]  = NS.Helpers,
    ["LibKa0s-DebugLog-1.0"] = NS.DebugLog,
    ["LibKa0s-Slash-1.0"]    = NS.Slash and NS.Slash.__cli,
    ["LibKa0s-Launcher-1.0"] = NS.Launcher,
    -- A library table, not an instance: this host calls Bus.Catalog alone.
    ["LibKa0s-Bus-1.0"]      = mocks.LibStub("LibKa0s-Bus-1.0", true),
    -- A library table too: core/Compat.lua and core/Secrets.lua wire its members one by one.
    ["LibKa0s-Compat-1.0"]   = mocks.LibStub("LibKa0s-Compat-1.0", true),
}

AM_TEST = Kit.expose{
    NS = NS, mocks = mocks,
    loadedAddonFiles = ADDON_FILES,
    loadedLibFiles   = LIB_FILES,
    -- The one Loader and mock builder of this process, so every fresh environment reuses the
    -- compiled-chunk cache and the parsed mock stack instead of re-reading both (tests/fresh_env.lua
    -- says why). The builder hands back a fresh mock on every call (tests/_kit/mock_base.lua).
    Loader = Loader, buildMocks = buildMocks,
    -- The fixture's four overrides (tests/starters_fixture.lua), and its installer for fresh_env.
    STARTERS = Starters.list(NS), Starters = Starters,
}

-- The kit's diagnostics contract (debug-logging-§14), run against this addon's own dispatcher:
-- both forms, while disabled, append, ungated, the branded markers, and no `diag` or `dx`. The
-- switches write state directly, so no case pays for a chat line or a [Set] echo.
Kit.diagnostics = {
    brand       = "Ka0s Aura Master",
    dispatch    = function(line) NS.Slash:OnSlash(line) end,
    console     = function() return NS.DebugLog end,
    setDebug    = function(on) NS.State.debug = on and true or false end,
    setDisabled = function(off)
        NS.SetByPath("enabled", not off)
        NS.SyncEnabled()
    end,
}

-- The kit's typed-value gate and skin-switch test (skinning-§1, kit revision 50). The facts are
-- tests/skin_gate.lua's.
dofile("tests/skin_gate.lua")(Kit, NS, mocks)

-- Suites, in load-order-sensitive order. `dir` is explicit, so Kit.run asserts the inventory: a
-- tests/test_*.lua on disk but missing here, or listed but absent, takes the run down.
--
-- `jobs = "auto"`: the serial gate is past testing-§14's ten seconds, so the suites fan out across
-- contiguous shards by default; `-j 1` runs them serially. The sharded run must match the serial
-- one (same totals, same transcript, same exit code) — docs/testing.md has the figures.
Kit.run{
    dir = "tests/",
    jobs = "auto",
    suites = {
        "test_loadorder",
        "test_setups",
        "test_launcher",
        "test_launcher_skin_entry",
        "test_database",
        "test_database_steps",
        "test_database_categories",
        "test_migrations",
        "test_schema",
        "test_schema_paths",
        "test_settings_pin",
        "test_settings_words",
        "test_filtercompiler",
        "test_filtercompiler_uncategorized",
        "test_filtercompiler_categories",
        "test_filterviews",
        "test_filterviews_situations",
        "test_situations_settings",
        "test_unitfilter_settings",
        "test_container",
        "test_container_views",
        "test_container_situations",
        "test_container_zones",
        "test_container_unitfilter",
        "test_container_visibility",
        "test_container_twins",
        "test_containermanager",
        "test_containermanager_queue",
        "test_containermanager_slices",
        "test_compat",
        "test_clients",
        "test_categories_clients",
        "test_secrets",
        "test_bus",
        "test_state",
        "test_lifecycle",
        "test_anchors",
        "test_anchors_handle",
        "test_anchors_tooltip",
        "test_anchors_seam",
        "test_anchors_edges",
        "test_anchors_hang",
        "test_emptywatch",
        "test_fontprimer",
        "test_enchantreset",
        "test_redraw",
        "test_anchors_close",
        "test_anchors_settings",
        "test_anchors_label",
        "test_anchors_strip",
        "test_anchors_teststrip",
        "test_anchors_place",
        "test_anchors_column",
        "test_anchors_points",
        "test_anchors_steady",
        "test_anchors_collapse",
        "test_anchors_width",
        "test_anchors_snap",
        "test_anchors_drag",
        "test_anchors_attach",
        "test_anchors_mark",
        "test_anchors_drop",
        "test_texttemplate",
        "test_style",
        "test_style_borders",
        "test_castaura",
        "test_timedspells",
        "test_style_bars",
        "test_style_icons",
        "test_style_text",
        "test_style_text_icon",
        "test_style_text_autosize",
        "test_style_text_glow",
        "test_preview",
        "test_preview_stepped",
        "test_preview_warm",
        "test_preview_currency",
        "test_render_coverage",
        "test_blizzardframes",
        "test_framepicker",
        "test_layers",
        "test_disabled",
        "test_slash",
        "test_slash_verbs",
        "test_diagnostics",
        "test_diagnostics_situations",
        "test_bulklog",
        "test_debug_coverage",
        "test_debug_coverage_flows",
        "test_debug_library_lines",
        "test_optionssetup",
        "test_options_descriptor",
        "test_pages_general",
        "test_skinsetup",
        "test_skin_surfaces",
        "test_skin_hud",
        "test_skin_flip",
        "test_defaults_v17",
        "test_defaults_v22",
        "test_skin_border",
        "test_skin_fix",
        "test_skin_flags",
        "test_skin_glow_restore",
        "test_skin_outline",
        "test_skin_verb",
        "test_skin_picker",
        "test_glyphs",
        "test_pages_general_categories",
        "test_save_boxes",
        "test_pages_general_spells_page",
        "test_pages_containers",
        "test_pages_filters",
        "test_pages_flush_notes",
        "test_pages_stray_rows",
        "test_settings_refuse_combat",
        "test_pages_filters_overrides",
        "test_pages_situations",
        "test_pages_layout",
        "test_pages_bars",
        "test_pages_icons",
        "test_pages_text",
        "test_pages_tabs",
        "test_pages_rail",
        "test_pages_about",
        "test_pages_profiles",
        "test_envsetup",
        "test_poolsetup",
        "test_defaults",
        "test_presets_data",
        "test_presets_cluster",
        "test_presets_look",
        "test_database_restack",
        "test_preset_icon_time",
        "test_presets_apply",
        "test_presets_batch",
        "test_presets_preview",
        "test_presets_seed",
        "test_presetpicker",
        "test_fade",
        "test_presetpicker_titlebar",
        "test_presetpicker_selected",
        "test_presetpicker_loading",
        "test_timing",
        "test_pages_presets",
        "test_perf",
        "test_debuglogsetup",
        "test_locale",
        "test_docs",
        "test_sample_names",
        { name = "test_prose", dir = "tests/_kit/" },
        "test_surface_parity",
        "test_vendor_sync",
        "test_lintconfig",
        { name = "test_eol", dir = "tests/_kit/" },
        { name = "test_layout_cap", dir = "tests/_kit/" },
        { name = "test_diagnostics_contract", dir = "tests/_kit/" },
        { name = "test_lizard_sighted", dir = "tests/_kit/" },
        { name = "test_skin_values", dir = "tests/_kit/" },
        { name = "test_skin_switch", dir = "tests/_kit/" },
        { name = "test_client_globals", dir = "tests/_kit/" },
        { name = "test_toc_paths", dir = "tests/_kit/" },
        { name = "test_foreverdb_loads", dir = "tests/_kit/" },
    },
}
