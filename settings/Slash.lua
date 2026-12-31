local _, NS = ...
NS.Slash = NS.Slash or {}
local Sl = NS.Slash

-- settings/Slash.lua — NS.COMMANDS and the LibKa0s-Slash-1.0 descriptor (slash-commands).
--
-- The dispatcher, the help renderer, the key/value formatters, the list builder and the type-aware
-- value parser are the library's. What stays here is what is genuinely ours: the ordered verb
-- table, the host verbs that reach into this addon's own state, and the note appended to a
-- container setting saying WHICH container it read.
--
-- NS.COMMANDS is passed INTO the library rather than owned by it: the landing page renders the
-- same table (settings/About.lua), and a library that owned it would force the options library to
-- consume this one — two libraries reaching for each other is a real dependency cycle.
--
-- Entries are positional triples {name, desc, fn}; a table of named fields is invisible to the
-- library and every verb becomes unknown.

local L = NS.L
local print = NS.Print
-- The formatting printer, captured the same way: this file loads after core/AuraMaster.lua has
-- reclaimed both from AceConsole. A whole sentence goes in as one L[...] key with %s slots, and the
-- printer formats it over secret-safe arguments (events-frames-taint-§8).
local printf = NS.Printf

local SlashLib = LibStub and LibStub("LibKa0s-Slash-1.0", true)
-- The refusal line's format, byte for byte the library's DISABLED_LINE_FORMAT (slash-commands-§7),
-- for the library-absent stub. Published as Sl.__stubDisabledLineFormat in BOTH builds so
-- tests/test_surface_parity.lua compares it against the live major: the copy that could drift is
-- falsifiable rather than trusted.
local STUB_DISABLED_LINE_FORMAT = "%s is disabled \226\128\148 enable it with |cFFFFFF00%s|r"
Sl.__stubDisabledLineFormat = STUB_DISABLED_LINE_FORMAT
-- Built at the bottom, once NS.COMMANDS exists; every handler reaches it at CALL time.
local cli

local runEnabled, runResetAll, runContainers, runSelect, runNew, runDelete, runLock, runPick
local runResetPosition, runForgetTimed, runRedraw, runDebug, runPerf, runTest, runPreset

NS.COMMANDS = {
    {"help",          L["List available commands"],
        function() cli:PrintHelp() end},
    {"config",        L["Open the settings panel"],
        function() NS.OpenOptionsPanel() end},
    -- The reserved skin verb (LibKa0s v1.82.0's O.SkinVerb, ruling D-16): the picker a new profile
    -- shows, whatever skin.pickerSeen says. A feature verb, refused while disabled (not in liveVerbs).
    {"skin",          L["Choose a skin: open the skin picker"],
        function() NS.RunSkinVerb() end},
    {"enable",        L["Turn Aura Master on (every enabled container shows again)"],
        function() runEnabled(true) end},
    {"disable",       L["Turn Aura Master off (hides every container)"],
        function() runEnabled(false) end},
    {"list",         L["List every setting and its current value (container settings read the selected container)"],
        function() cli:CliList() end},
    {"get",           L["Print a setting's current value — /am get path"],
        function(rest) cli:CliGet(rest) end},
    {"set",           L["Set a setting — /am set path value (try /am list)"],
        function(rest) cli:CliSet(rest) end},
    {"reset",         L["Reset one setting to its default — /am reset path"],
        function(rest) cli:CliReset(rest) end},
    {"resetall",      L["Reset every setting to defaults"],
        function() runResetAll() end},
    -- The verb is the library's (LibKa0s-Slash minor 17): bare lists the profiles, a name switches
    -- to an EXISTING one (quotes stripped, case and spaces kept), an unknown name is refused with
    -- the list and never created, and a switch in combat is refused. The switch's one debug line is
    -- NS.OnProfileChanged's, fired by AceDB (core/AuraMaster.lua).
    {"profile",       L["List profiles, or switch to one: profile <name>"],
        function(rest) cli:CliProfile(rest) end},
    {"containers",    L["List your containers in the debug console; the selected one is marked"],
        function() runContainers() end},
    {"select",        L["Choose the container settings apply to — /am select id or name"],
        function(rest) runSelect(rest) end},
    {"new",           L["Create a container — /am new [player|target|focus|pet] [buffs|debuffs|enchants] [bars|icons|text]"],
        function(rest) runNew(rest) end},
    {"delete",        L["Delete a container — /am delete id or name"],
        function(rest) runDelete(rest) end},
    -- A feature verb (presets spec section 5): refused while disabled, as it is not in liveVerbs.
    {"preset",        L["Choose a container preset: open the preset picker, or apply one — /am preset [name] [icons] [add]"],
        function(rest) runPreset(rest) end},
    {"lock",          L["Lock every container in place"],
        function() runLock(true) end},
    {"unlock",        L["Unlock containers so they can be dragged"],
        function() runLock(false) end},
    {"test",          L["Toggle test mode: placeholder auras on every container — /am test [on|off|full]"],
        function(rest) runTest(rest) end},
    {"pick",          L["Attach the selected container to a frame by clicking it"],
        function() runPick() end},
    {"resetposition", L["Move every container back to its default screen position"],
        function() runResetPosition() end},
    {"forgettimed",   L["Forget which buffs were learned to have a duration"],
        function() runForgetTimed() end},
    -- A feature verb (SP-AMX-02): refused while disabled, as it is not in liveVerbs below.
    {"redraw",        L["Repaint every container: light now, full with fonts and styling — /am redraw [light|full]"],
        function(rest) runRedraw(rest) end},
    {"debug",         L["Toggle the debug console — on/off enable/disable logging"],
        function(rest) runDebug(rest) end},
    {"diagnostics",   L["Write a diagnostic report to the debug console (also /am debug diagnostics)"],
        function() NS.DebugLog:RunDiagnostics() end},
    {"perf",          L["Measure performance — try /am perf for the workflow"],
        function(rest) runPerf(rest) end},
    {"version",       L["Print the addon version"],
        function() printf("v%s", NS.Version()) end},
}

-- ---------------------------------------------------------------------------
-- The disabled gate (slash-commands-§2, §7)
-- ---------------------------------------------------------------------------
--
-- THE GATE IS THE LIBRARY'S, and the host's whole share of it is three descriptor fields at the
-- bottom of this file: `isEnabled`, `brandName` and `liveVerbs`. There is no wrapper around the verb
-- table any more and there is no per-verb guard, because a branch written eleven times is a branch
-- one host writes backwards -- which is precisely what happened the last time the rule moved.
--
-- WHAT ANSWERS WHILE DISABLED: everything. `help`, `config`, `version`, `enable`, `disable`, `debug`,
-- `diagnostics`, `perf`, `profile` and the whole schema CLI -- `get`, `set`, `list`, `reset`,
-- `resetall` -- and the BARE `/am`,
-- which opens the settings panel. That last one is the case that settled it: the panel is the one
-- surface a player switches the addon back on from by hand, and a rule that answers it with a
-- refusal has hidden the off switch. Reading and repairing settings is what a player needs from an
-- addon they have switched off, and `debug` and `perf` are diagnostics rather than features -- the
-- usual reason to reach for either is that something is misbehaving.
--
-- WHAT IS REFUSED: this addon's OWN feature verbs, on one line, through the library's
-- `DisabledLine()`. That is slash-commands-§2's SHOULD, and the wording is the collection's rather than ours -- one
-- spelling across eleven addons, which is why it is not an L[] key here.
--
-- AND THE REFUSAL IS NOT THE STAND-DOWN. The addon being genuinely inert is slash-commands-§7 and
-- it lives in core/LifecycleSetup.lua; this file only decides what the command surface says about
-- it. A green gate here says nothing about whether anything is still registered.

--- The verbs that keep answering. The library's own default is the standard's twelve reserved verbs
--- and it is named rather than copied, so a change upstream arrives with the re-vendor instead of
--- being missed here.
---
--- FOUR MORE THAN THE LIBRARY SHIPS, and the reason is this addon's path model. Almost every schema
--- path here is container-relative (`container.bars.width`) and resolves against the SELECTED
--- container, so `/am containers` and `/am select` are how a player AIMS get, set and reset at the
--- container they mean -- they are part of reading and repairing settings, not features. Neither
--- draws, hides, creates or deletes anything: `containers` writes a report to the debug console
--- (D:Report), and `select` moves one integer of session state. slash-commands-§2's list is what a refusal may never be turned on, not a ceiling on
--- what stays live.
---
--- AND `diagnostics`, the third, for the same reason `debug` is live: it is a diagnostic, not a
--- feature, and the report is most wanted when something is misbehaving (owner, 2026-09-25).
---
--- AND `profile`, the fourth, because it is a host verb the library does not reserve (LibKa0s-Slash
--- minor 17 leaves it out of LIVE_VERBS) and a switch is how a disabled player reaches a profile
--- where the addon is on: NS.OnProfileChanged re-reads the latch. It sits in `out`, so the
--- library-absent fallback below carries it too (spec S3, 2026-09-29).
local function liveVerbs()
    local out = { "containers", "select", "diagnostics", "profile" }
    for _, verb in ipairs((SlashLib and SlashLib.LIVE_VERBS) or {
        "help", "config", "version", "enable", "disable", "debug", "perf",
        "get", "set", "list", "reset", "resetall",
    }) do
        out[#out + 1] = verb
    end
    return out
end

-- ---------------------------------------------------------------------------
-- Host verbs
-- ---------------------------------------------------------------------------

local C = NS.Constants

local function firstWord(rest)
    return ((rest or ""):match("^%s*(%S*)") or ""):lower()
end

--- The one container whose name is `arg` (case-insensitive), or nil. A name more than one container
--- answers to — a profile saved before names were kept unique case-insensitively — is refused
--- rather than guessed: nil and the refusal { sentence, name as typed }.
local function findByName(arg)
    local want, found = arg:lower(), nil
    for _, c in ipairs(NS.Database.GetContainers()) do
        if type(c.name) == "string" and c.name:lower() == want then
            if found then
                return nil, { L["More than one container is called '%s' — use its number from /am containers."], arg }
            end
            found = c
        end
    end
    return found
end

--- A container by id or by name, or nil plus a refusal { sentence, args... } for sayNotFound to
--- printf. The precedence (AM-R-05; docs/slash-dispatch.md rows 12 and 14):
---   * `#N` is always the id N, never a name, so a container can always be reached by number;
---   * otherwise an exact name match (case-insensitive) wins, because the validator accepts a
---     bare-number name like '3' and the player who typed it meant that container;
---   * a bare number that is one container's name and a DIFFERENT container's id is refused,
---     naming both: `delete` is destructive and AceDB has no undo, so it never guesses;
---   * a bare number no container is named falls back to the id.
local function findContainer(arg)
    arg = (arg or ""):match("^%s*(.-)%s*$")
    if arg == "" then return nil end
    local hashId = arg:match("^#(%d+)$")
    if hashId then return NS.Database.FindContainer(tonumber(hashId)) end
    local named, refusal = findByName(arg)
    if refusal then return nil, refusal end
    local id = tonumber(arg)
    if not id then return named end
    local byId = NS.Database.FindContainer(id)
    if named and byId and byId ~= named then
        return nil, { L["'%s' is the name of container #%s and the number of container #%s — type #%s for the number."],
            arg, tostring(named.id), tostring(byId.id), tostring(byId.id) }
    end
    return named or byId
end

--- A host verb's own refusal in the log, in the library's shape for the ones it decides
--- (`[Cmd] refused <verb>[ <arg>]: <why>`, debug-logging-§8). The player's line is the caller's.
local function noteRefused(verb, arg, why)
    if NS.Debug then NS.Debug("Cmd", "refused %s %s: %s", verb, arg, why) end
end

--- The line for a lookup that found nothing: the refusal, formatted, when there is one. `verb` and
--- `arg` are what the player typed, for the log.
local function sayNotFound(refusal, verb, arg)
    noteRefused(verb, arg, refusal and "it could mean more than one container" or "no such container")
    if refusal then return printf(unpack(refusal)) end
    print(L["No such container — /am containers lists them"])
end

-- The fields are one localized string per state (localization-§1), so a translator can reorder
-- them and the status tag; only the name and the gray markup around the fields stay outside.
local function describe(c)
    local fields = c.enabled and L["#%s - %s - %s - %s"] or L["#%s - %s - %s - %s - disabled"]
    return ("%s  |cff888888%s|r"):format(NS.SafeToString(c.name or "?"), fields:format(tostring(c.id),
        L[C.UNIT_LABELS[c.unit] or tostring(c.unit)],
        L[C.AURA_TYPE_LABELS[c.auraType] or tostring(c.auraType)],
        L[C.STYLE_LABELS[c.style] or tostring(c.style)]))
end

local function afterRegistryChange()
    if NS.RefreshOptionsPanel then NS.RefreshOptionsPanel() end
end

-- The gray combat refusal (options-ui-§2's canonical shape).
local function refuse(line) printf("|cff808080%s|r", line) end

--- Confirm a host verb's write the way `/am set` confirms one (slash-commands-§5's set shape): the
--- stored value read back through the library's own CliGet, so the line is exactly what
--- `/am get <path>` prints (`enabled = true`), with no private variant of the formatter (§5 MUST
--- NOT). The degraded stub has no formatter and its CliGet names the missing library, so there the
--- verb's own sentence (`prose`) is the confirmation.
local function echo(path, prose)
    if SlashLib and SlashLib.FormatKV then return cli:CliGet(path) end
    print(prose)
end

-- The master switch, through the same seam as General → Master controls' "Enable Aura Master" and
-- `/am set enabled`: the [Set] line, CONFIG_CHANGED and the visibility pass. Not refused in combat —
-- the pass flips each engine through its own SetEnabled, which is combat-legal.
--
-- The latch is synced HERE as well as in the row's onChange: idempotent on the live path, where the
-- row's onChange already ran, and required without LibKa0s, where the path is a writeThrough one
-- with no row and so no onChange (settings/Schema.lua, NS.WRITE_THROUGH).
function runEnabled(on)
    local ok, err = NS.SetByPath("enabled", on)
    if not ok then return print(err) end
    NS.SyncEnabled()
    echo("enabled", on and L["Aura Master enabled"] or L["Aura Master disabled — /am enable turns it back on"])
end

function runResetAll()
    -- Not refused in combat: this is Profiles → Reset Profile (options-ui-§12), which takes the
    -- parked teardown there. The acknowledgment lives INSIDE the guard: on a load where
    -- settings/OptionsSetup.lua never ran there is nothing to delegate to, and printing it anyway
    -- would claim work that did not happen.
    if NS.Helpers and NS.Helpers.RestoreAllDefaults then
        NS.Helpers.RestoreAllDefaults()
        -- The same keys the General page's Reset Profile prints: one message, one key (F-018).
        print(L["All settings reset to defaults."])
    else
        print(L["Cannot reset settings — the settings helpers failed to load."])
    end
end

--- `/am containers` is a REPORT (debug-logging-§15, the owner's ruling of 2026-11-08, LibKa0s#79):
--- the list goes to the debug console through the library's D:Report, written whether or not
--- logging is on, the console revealed, and chat gets the one pointer line. The header is the
--- library's `/am containers`. With no containers the short answer stays in chat and the body writes
--- nothing, so no report is written. Without the library the stub streams the list to chat.
function runContainers()
    local list = NS.Database.GetContainers()
    if #list == 0 then return print(L["No containers yet — /am new creates one"]) end
    local _, activeId = NS.ActiveContainer()
    NS.DebugLog:Report("Containers", "containers", function(out)
        for _, c in ipairs(list) do
            out(("  %s %s"):format(c.id == activeId and "|cff33ff99>|r" or " ", describe(c)))
        end
    end)
end

function runSelect(rest)
    local c, refusal = findContainer(rest)
    if not c then return sayNotFound(refusal, "select", rest) end
    NS.State.SetActiveContainer(c.id)
    afterRegistryChange()
    printf(L["Selected %s"], describe(c))
end

-- The words `/am new` understands, each mapped onto the stored value it means.
local NEW_WORDS = {
    player = { unit = "player" }, target = { unit = "target" }, focus = { unit = "focus" },
    pet = { unit = "pet" },
    buff = { auraType = "HELPFUL" }, buffs = { auraType = "HELPFUL" },
    debuff = { auraType = "HARMFUL" }, debuffs = { auraType = "HARMFUL" },
    -- Weapon enchants are a buff category (schema v5, feedback #6): the word makes a player buff
    -- container showing only that category (runNew builds its states), whatever unit or aura-type
    -- word came with it: enchants are only ever the player's buffs.
    enchant = { enchantOnly = true }, enchants = { enchantOnly = true },
    bars = { style = "bars" }, bar = { style = "bars" },
    icons = { style = "icons" }, icon = { style = "icons" },
    text = { style = "text" },
}

function runNew(rest)
    local overrides = {}
    for word in (rest or ""):gmatch("%S+") do
        local spec = NEW_WORDS[word:lower()]
        if not spec then
            noteRefused("new", word, "unknown word")
            return printf(L["Unknown word '%s' — try /am new target debuffs icons"], word)
        end
        for k, v in pairs(spec) do overrides[k] = v end
    end
    if overrides.enchantOnly then
        overrides.enchantOnly = nil
        overrides.auraType, overrides.unit = "HELPFUL", "player"
        overrides.filter = { categories = NS.Categories.EnchantOnlyStates() }
    end
    local id, err, refused = NS.ContainerManager.Create(overrides)
    if not id then
        if refused then return refuse(err) end
        return print(err or L["Could not create a container"])
    end
    NS.State.SetActiveContainer(id)
    -- As the panel's New container does: the Containers page shows General/General on the new
    -- container, on screen now or on its next show. Nothing opens it.
    if NS.Helpers and NS.Helpers.LandOnGeneral then NS.Helpers.LandOnGeneral() end
    afterRegistryChange()
    printf(L["Created %s"], describe(NS.Database.FindContainer(id)))
end

function runDelete(rest)
    if InCombatLockdown() then
        if NS.Debug then NS.Debug("Containers", "delete refused (in combat)") end
        return refuse(L["cannot delete a container during combat — its display cannot be torn down until combat ends"])
    end
    local c, refusal = findContainer(rest)
    if not c then return sayNotFound(refusal, "delete", rest) end
    local name = c.name
    local ok, err = NS.ContainerManager.Delete(c.id)
    if not ok then return print(err) end
    afterRegistryChange()
    printf(L["Deleted '%s'"], name)
end

-- `/am preset` opens the picker (settings/PresetPicker.lua); `/am preset <name> [bars|icons]
-- [add|replace]` applies one behind the same confirm the Presets tab uses (NS.ConfirmPreset), Bars
-- and Replace when unsaid. A word it cannot read prints the usage line and writes nothing.
local PRESET_WORDS = {
    bars = { look = "bars" }, icons = { look = "icons" },
    add = { mode = "add" }, replace = { mode = "replace" },
}

--- The preset `rest` names and its style and mode, or nil when a word is not one /am preset reads.
local function readPreset(words)
    local name = words[1]
    local known = false
    for _, n in ipairs(NS.PresetData.NAMES) do known = known or n == name end
    if not known then return nil end
    local look, mode = "bars", "replace"
    for i = 2, #words do
        local w = PRESET_WORDS[words[i]]
        if not w then return nil end
        look, mode = w.look or look, w.mode or mode
    end
    return name, look, mode
end

function runPreset(rest)
    local words = {}
    for word in (rest or ""):gmatch("%S+") do words[#words + 1] = word:lower() end
    if #words == 0 then return NS.ShowPresetPicker() end
    local name, look, mode = readPreset(words)
    if not name then
        noteRefused("preset", rest, "usage")
        return print(L["Usage: /am preset [simple|intermediate|advanced|healer|empty] [bars|icons] [add]"])
    end
    NS.ConfirmPreset(name, look, mode)
end

function runLock(locked)
    local ok, err = NS.SetByPath("locked", locked)
    if not ok then return print(err) end
    echo("locked", locked and L["Containers locked"] or L["Containers unlocked — drag a container by its handle"])
end

-- `/am test` toggles; `on` / `off` set; `full` holds the full state (TS-4 of docs/test-sim/2026-12-09),
-- every container drawing as many placeholders as it can hold. A bare `/am test` while full puts the
-- default set back rather than ending the mode. Through Preview.SetTestMode, the switch the Master
-- controls checkbox and the launcher use, which refuses a start in combat with its own line.
local TEST_WORDS = { on = true, off = false, full = true }

function runTest(rest)
    local word = (rest or ""):match("^%s*(%S*)"):lower()
    local want = TEST_WORDS[word]
    if want == nil then
        if word ~= "" then
            noteRefused("test", word, "usage")
            return print(L["Usage: /am test [on|off|full]"])
        end
        want = NS.State.testFull or not NS.State.testMode
    end
    local full = (word == "full")
    if NS.Preview.SetTestMode(want, full and "/am test full" or "/am test", full) then
        print(full and L["Test mode on — every container shows as many placeholder auras as it can hold"]
            or want and L["Test mode on — every container shows placeholder auras"] or L["Test mode off"])
    end
end

function runPick()
    local started, c = NS.FramePicker.PickFor(function(picked, name)
        printf(L["'%s' is now attached to %s"], picked.name, name)
    end, function()
        print(L["Frame pick canceled"])
    end)
    if started then
        printf(L["Point at a frame and left-click to attach '%s'. Right-click or Escape cancels."], c.name)
    end
end

function runResetPosition()
    NS.ContainerManager.ResetPositions()
    print(L["Container positions reset"])
end

function runForgetTimed()
    NS.TimedSpells.Forget()
    print(L["Forgot every learned timed buff; they are relearned out of combat"])
end

-- `/am redraw [light|full]` (SP-AMX-02). light flips every live container now, in any state; full
-- primes the fonts, flips, and re-dresses every container through one system apply, which waits
-- with the usual deferral notice while combat or aura secrecy holds applies (CM.RedrawFull). A bare
-- `/am redraw` is full when nothing holds an apply right now, else light, and says a full one waits.
-- Each form's line names which ran. While a perf capture stands the addon down, full does nothing
-- (CM.RedrawFull answers nil) and the line says so rather than claim a repaint.
local REDRAW_WORDS = { light = true, full = true }

function runRedraw(rest)
    local word = firstWord(rest)
    if word ~= "" and not REDRAW_WORDS[word] then
        noteRefused("redraw", word, "usage")
        return print(L["Usage: /am redraw [light|full]"])
    end
    local CM = NS.ContainerManager
    local held = word == "" and CM.MustDefer()
    if word == "light" or held then
        printf(L["Light redraw: %d container(s) repainted"], CM.RedrawLight())
        if held then print(L["A full redraw has to wait right now, so a light one ran; /am redraw full queues the rest"]) end
        return
    end
    local n, waits = CM.RedrawFull()
    if n == nil then return print(L["Full redraw skipped: Aura Master is stood down while a perf capture runs"]) end
    printf(waits and L["Full redraw: fonts primed, %d container(s) repainted; the re-dress waits until it is allowed"]
        or L["Full redraw: fonts primed, %d container(s) repainted, every container re-dressed"], n)
    -- The usual deferral notice, once per blocked stretch: the queued request is the addon's own, so
    -- its flush says nothing.
    if waits then CM.NoteDeferred() end
end

-- /am debug        toggles the console WINDOW (the logging flag is untouched).
-- /am debug on|off enables or disables session logging through the one SetEnabled seam.
-- /am debug diagnostics  writes the diagnostic report (the library's RunDiagnostics over modules/Diagnostics.lua's
--                  sections), the same as /am diagnostics; first, so it never falls through to the toggle.
--                  There is no `diag` alias (owner, 2026-09-25): that word toggles like any other.
function runDebug(rest)
    local word = firstWord(rest)
    if word == "diagnostics" then
        NS.DebugLog:RunDiagnostics()
        return
    end
    if word == "on" or word == "off" then
        NS.DebugLog:SetEnabled(word == "on")
        return
    end
    NS.DebugLog:Toggle()
end

-- `perf` is a reserved verb the ADDON registers (performance-§4); the harness returns lines and
-- this prints them with the addon's own tag.
function runPerf(rest)
    for _, line in ipairs(NS.Perf.OnCommand(rest or "")) do print(line) end
end

-- ---------------------------------------------------------------------------
-- The degradation stub
-- ---------------------------------------------------------------------------
--
-- Degrade, never error: `/am` is registered unconditionally, so something must answer it. The
-- host verbs never went to the library and keep working; the schema verbs name the missing
-- library instead of going quiet. The landing page and `/am help` still list the verbs, each as a
-- plain "/am verb  desc" row: no gold command and no em dash, because the stub MUST NOT copy the
-- library's FormatRow (slash-commands-§1). Nothing else of the library is copied here either: no
-- parser, no `key = value` shape.
if not SlashLib then
    SlashLib = {}

    function SlashLib.New(_, d)
        local stub = { SetRowAnnotator = function() end }
        -- The library-absent line, one sentence through the locale (WS-02).
        local function absent(verb)
            return function() printf(L["%s is unavailable: the LibKa0s library did not load."], "/am " .. verb) end
        end
        for _, verb in ipairs({ "List", "Get", "Set", "Reset", "Profile" }) do
            stub["Cli" .. verb] = absent(verb:lower())
        end
        -- The live instance's switch (LibKa0s-Slash minor 17), on the same route: with no library
        -- there is no store adapter to trust, so it names the missing library and switches nothing.
        local profileAbsent = absent("profile")
        stub.ProfileSwitch = function() profileAbsent(); return false end
        stub.LandingRows = function()
            local out = {}
            for _, e in ipairs(d.commands) do
                out[#out + 1] = "/am " .. e[1] .. "  " .. e[2]
            end
            return out
        end
        stub.PrintHelp = function()
            printf(L["v%s — slash commands"], d.version())
            for _, row in ipairs(stub.LandingRows()) do printf("  %s", row) end
        end
        -- The verb by name, or nil. Bare /am runs `config` (slash-commands-§4), as the library's
        -- dispatcher does since Slash minor 11; with no `config` it falls back to the help list.
        local function verb(name)
            for _, e in ipairs(d.commands) do
                if e[1] == name then return e end
            end
        end
        -- The refusal line, in the library's exact bytes (slash-commands-§7): the file-level
        -- STUB_DISABLED_LINE_FORMAT, which tests/test_surface_parity.lua pins to the live major's
        -- DISABLED_LINE_FORMAT. Plain text plus the one gold command.
        local live = {}
        for _, name in ipairs(d.liveVerbs or {}) do live[name] = true end
        stub.DisabledLine = function()
            return STUB_DISABLED_LINE_FORMAT:format(tostring(d.brandName or d.slash), d.slash .. " enable")
        end
        stub.OnSlash = function(_, msg)
            local raw = (msg or ""):match("^%s*(.-)%s*$") or ""
            -- The bare command opens the panel in EITHER state: it is the surface the addon gets
            -- switched back on from.
            if raw == "" then
                local config = verb("config")
                if config then return config[3]("") end
                return stub.PrintHelp()
            end
            local cmd, rest = raw:match("^(%S+)%s*(.*)$")
            cmd = (cmd or ""):lower()
            cmd = (d.aliases or {})[cmd] or cmd
            local e = verb(cmd)
            -- After the lookup, exactly as the library gates: a verb this addon SHIPS and is
            -- standing down from is refused; a TYPO still gets `unknown command` and the index.
            local down = type(d.isEnabled) == "function" and not d.isEnabled()
            if down and e and not live[cmd] then return print(stub.DisabledLine()) end
            if e then return e[3](rest or "") end
            printf(L["Unknown command '%s'"], cmd)
            stub.PrintHelp()
        end
        return stub
    end
end

-- ---------------------------------------------------------------------------
-- The dispatcher
-- ---------------------------------------------------------------------------

local function colorDecode(c)
    if type(c) ~= "table" then c = {} end
    return c.r or 1, c.g or 1, c.b or 1, c.a or 1
end

--- A value as `/am get|set|list|reset` echo it. A row marked `printLabel` (the Filters categories)
--- prints the label the panel shows, Show / Hide, with the stored value that `/am set` takes after
--- it in gray; every other row prints as the library formats it. The hook replaces the library's
--- formatter outright, colorDecode included, so a color is decoded here.
local function formatValue(row, v)
    if type(row) == "table" and row.printLabel then
        for _, choice in ipairs(row.values or {}) do
            if choice.value == v then
                return ("%s |cff808080(%s)|r"):format(choice.text, tostring(v))
            end
        end
    end
    if type(row) == "table" and row.type == "color" and type(v) == "table" then
        local r, g, b, a = colorDecode(v)
        return SlashLib.FormatValue(row, { r = r, g = g, b = b, a = a })
    end
    return SlashLib.FormatValue(row, v)
end
-- Published for modules/Diagnostics.lua, which strips its color escapes before the Copy text.
Sl.FormatValue = formatValue

--- `/am set`'s parser: the library's, after a row's own `cliParse(text)` has rewritten what was
--- typed. The anchor-point rows fold case there (batch 11 G7: `top`, `Top` and `TOP` are one
--- point), so the library's exact match against the row's values still names what is allowed.
local function parseValue(row, text)
    if type(row) == "table" and type(row.cliParse) == "function" then text = row.cliParse(text) end
    return SlashLib.ParseValue(row, text)
end

cli = SlashLib:New({
    slash        = "/am",
    slashAliases = { "/auramaster" },
    commands     = NS.COMMANDS,
    aliases      = { options = "config" },

    -- The disabled gate (see the section above).
    -- The one enabled predicate, core/LifecycleSetup.lua's (loaded earlier by the TOC); the library
    -- asks it at DISPATCH TIME, never cached, so the command after an `/am enable` works.
    isEnabled    = NS.EnabledStored,
    -- THE BRAND NAME IN PLAIN TEXT, the same string core/LauncherSetup.lua hands the broker object
    -- as its `label` (launcher-§1). One brand spelling per addon, and that field is already
    -- forbidden escape sequences, which is what makes it safe to drop into a colored line.
    brandName    = "Ka0s Aura Master",
    liveVerbs    = liveVerbs(),
    -- The profile store the `profile` verb reads (LibKa0s-Slash minor 17), asked at CALL time
    -- because NS.db is built in OnInitialize, after this file runs. AceDB-3.0's db is the shape the
    -- library duck-types; the no-AceDB fallback table (core/Database.lua) lacks the methods, and the
    -- verb then answers that profiles are not available.
    profiles     = function() return NS.db end,

    print   = function(line) print(line) end,
    version = function() return NS.Version() end,
    -- The gated sink (debug-logging-§4). Every refusal the dispatcher decides (the disabled gate,
    -- an unknown verb, get/set/reset usage and not-found, a parse or write refusal, the profile
    -- verb's) writes its own `[Cmd] refused <verb>: <guard>` line through it (Slash 18); no verb
    -- here logs a second one.
    debug   = function(tag, message) NS.Debug(tag, "%s", message) end,

    -- The schema seams. SetByPath rather than a bare write, so a CLI change takes the path a panel
    -- change takes — the [Set] line, the row's onChange, CONFIG_CHANGED and the panel re-sync.
    get          = function(path) return NS.GetSetting(path) end,
    -- The seam's answer, returned whole (LibKa0s-Slash minor 15): a refusal answers `false, err,
    -- why` and CliSet prints it as INVALID, then err and the row's reason (the Text template's
    -- parser) each indented, the shape slash-commands-§6 gives a failed parse, with no echo after.
    set          = function(path, v) return NS.SetByPath(path, v) end,
    findRow      = function(path) return NS.FindSchemaRow(path) end,
    -- Only a row with no meaningful default (the container name's `noReset`) answers false, and
    -- CliReset prints NO_DEFAULT ("<path> has no default to restore"). CliReset discards err, so a
    -- seam refusal (no container yet) prints its own reason here and answers nil, not false: that
    -- row HAS a default, and NO_DEFAULT would misreport it.
    applyDefault = function(row)
        local ok, err, why = NS.ApplyDefault(row)
        if ok ~= false or not err then return ok end
        print(err)
        if why then print("  " .. why) end
    end,
    allRows      = function() return NS.Schema end,
    groupKey     = function(row) return row.page end,
    -- The same bulk pair the Options descriptor takes (LibKa0s-Slash minor 8): CliResetAll writes
    -- through the seam muted and logs one `[Set] reset all: N rows` line (debug-logging-§10).
    bulkBegin    = function(...) NS.Bulk.Begin(...) end,
    bulkEnd      = function(...) NS.Bulk.End(...) end,

    parse       = parseValue,
    colorDecode = colorDecode,
    colorEncode = function(r, g, b, a) return { r = r, g = g, b = b, a = a or 1 } end,
    format      = formatValue,
})

-- A `container.` value is the SELECTED container's, and a CLI line that did not say which would
-- read as the only one. Gray, so it stays subordinate to the gold key and white value.
cli:SetRowAnnotator(function(row)
    if type(row) == "table" and type(row.path) == "string" and row.path:find("^container%.") then
        local c = NS.ActiveContainer()
        if c then return "  |cff808080(" .. tostring(c.name) .. ")|r" end
    end
    return ""
end)

-- Published for introspection (read by tests/run.lua and tests/test_surface_parity.lua).
Sl.__cli = cli

--- The one refusal line, built by the library from `brandName` and `slash`. Published because the
--- panel's refused controls (Sl.RefuseWhileDown below) print THIS line rather than a second spelling
--- of it (slash-commands-§7).
function Sl.DisabledLine()
    return cli.DisabledLine and cli:DisabledLine() or ""
end

--- The refusal a settings control that STARTS a feature runs first: the Test mode row
--- (settings/General.lua), the Presets tab (settings/GeneralPresets.lua) and Layout's Pick a frame...
--- While the addon is stood down it writes one debug line under `tag` naming `what`, prints one chat
--- line, asks for a panel redraw so the control reads its old value again, and answers true; the
--- caller then does nothing. WHICH line is the hold's (slash-commands-§7, *Which refusal, by hold*):
--- the disabled line while the player's switch is off, the library's perf line under a capture's
--- hold alone, where `/am enable` would be false advice. Without LibKa0s there is no perf hold.
--- @return boolean refused
function Sl.RefuseWhileDown(tag, what)
    if not NS.IsStoodDown() then return false end
    local disabled = NS.IsDisabled()
    if NS.Debug then
        NS.Debug(tag, "%s refused (%s)", what, disabled and "addon disabled" or "performance capture")
    end
    print(disabled and Sl.DisabledLine() or cli:PerfHeldLine())
    if NS.RequestPanelRefresh then NS.RequestPanelRefresh() end
    return true
end

--- The command list the landing page renders — the same rows `/am help` prints, without the chat
--- indent.
function Sl.LandingRows() return cli:LandingRows() end

function Sl.OnSlash(_, msg) cli:OnSlash(msg) end

-- THE LAUNCHER MENU'S THREE HANDLERS (launcher-§2, LibKa0s-Launcher-1.0 minor 4). The right-click
-- menu's Enabled, Locked and Test mode entries (core/LauncherSetup.lua) call these, and each is the
-- verb's OWN handler rather than a second path to the same setting, so the menu confirms, refuses
-- and prints exactly as the slash command does.

--- Enable or disable -- what `/am enable` / `/am disable` run.
function Sl.SetEnabled(on) runEnabled(on and true or false) end

--- Flip the lock -- what `/am lock` / `/am unlock` run, handed the state the lock moves TO.
function Sl.ToggleLock() runLock(not NS.GetSetting("locked")) end

--- Toggle test mode -- what a bare `/am test` runs. The mode lives once, in NS.State.testMode,
--- written only by Preview.SetTestMode.
function Sl.ToggleTestMode() runTest("") end

function Sl.Register()
    NS.addon:RegisterChatCommand("am", function(msg) Sl:OnSlash(msg) end)
    NS.addon:RegisterChatCommand("auramaster", function(msg) Sl:OnSlash(msg) end)
end
