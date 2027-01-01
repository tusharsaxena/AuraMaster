local addonName, NS = ...

-- core/DebugLogSetup.lua — the LibKa0s-DebugLog-1.0 seam: the on-screen debug console.
--
-- The console window, the copy window, both formatters, the 3000-line buffer, the scrollbar and the
-- enable seam are the library's and are NOT in this addon's source (debug-logging). This file supplies
-- only what is ours: the frame-name prefix, the title, the monospace face, where the flag lives, and
-- what the [Init] session summary says.
--
-- LOAD-BEARING POSITION: after core/Constants.lua (FONT_MONO), core/State.lua (the flag) and
-- core/CoreSetup.lua (NS.Print / NS.SafeToString), and before anything that calls NS.Debug.

local lib = LibStub and LibStub("LibKa0s-DebugLog-1.0", true)

-- The open timer (performance-§13, *Measured in game*; LibKa0s DebugLogTiming 1), wrapped so every
-- caller judges a surface the same way: its first time in the session against the open budget,
-- every later one against the transition budget, unless the caller names the kind (a pick or a
-- test-mode switch is always a transition). NS.DebugLog is read at CALL time, so the degradation
-- stub's timer (which measures nothing) answers when the library is absent. The labels are the
-- [TIMING] lines the owner reads: `Preset picker`, `Preset pick`, `Preset apply`, `Test mode on`,
-- `Test mode full` and `Test mode off`.
local timedOnce = {}
function NS.OpenTimer(label, kind)
    if not kind then
        kind = timedOnce[label] and "transition" or "open"
        timedOnce[label] = true
    end
    return NS.DebugLog:OpenTimer(label, kind)
end

--- An error a pcall of ours caught, logged ONCE per distinct error (debug-logging-§8, "Errors
--- caught"): `[<tag>] <site> failed: <first line>`, or `<site> #<id> failed: ...` with an `id`. A
--- guarded call on a repeating path (a restyle of forty buttons, a refresh on every target swap)
--- that keeps failing the same way writes one line, not one per pass (§9). Gated first: with logging
--- off it builds and records nothing, so an error first met then is logged once logging is on.
---
--- THE GATE IS THE CONSOLE'S (DebugLog 18, DebugLogGates 1): `D.DebugOnce` keeps the key, so a
--- Clear or turning logging on re-arms it and the error is said again to a reader starting over.
--- This wrapper only builds the key (the tag, the site, the id and the error's first line) and the
--- line's shape. Looked up at call time: NS.DebugLog is built below, after this definition.
function NS.DebugOnce(tag, site, err, id)
    local D = NS.DebugLog
    if not (D and D.DebugOnce and D:IsEnabled()) then return end
    local first = tostring(err):match("^[^\n]*")
    local key = ("%s|%s|%s|%s"):format(tostring(tag), tostring(site), tostring(id), first)
    if id ~= nil then
        D.DebugOnce(key, tag, "%s #%s failed: %s", site, id, first)
    else
        D.DebugOnce(key, tag, "%s failed: %s", site, first)
    end
end

if not lib then
    -- Degrade, never error. The stub answers EVERY member the addon calls — `/am debug`, the Master
    -- controls tab's console row and core/PerfSetup.lua's log sink all reach for one — and the flag
    -- itself still works, because NS.State.debug is ours. What is lost is the window, said once.
    local missing = NS.L["%s, so the debug console window is unavailable."]:format(NS.LIBKA0S_MISSING)
    local announced = false
    local function sayOnce()
        if announced then return end
        announced = true
        if NS.Print then NS.Print(missing) end
    end

    -- No formatters here: nothing in the addon calls them, and a copy of the library's line format is
    -- the one duplicate testing-§8 forbids.
    NS.DebugLog = {
        buffer = {},
        Add             = function() end,
        Debug           = function() end,
        -- The console's change gates and at-enable queue (DebugLog 18, DebugLogGates 1): gated off
        -- with no console, so each answers false, as the library does with logging off.
        DebugOnce       = function() return false end,
        DebugChanged    = function() return false end,
        DebugForget     = function() end,
        DebugAtEnable   = function() return false end,
        Clear           = function() end,
        Show            = function() sayOnce() end,
        Hide            = function() end,
        Toggle          = function() sayOnce() end,
        IsShown         = function() return false end,
        IsEnabled       = function() return NS.State and NS.State.debug or false end,
        SetEnabled      = function(_, on)
            on = not not on
            if NS.State then NS.State.debug = on end
            -- Two whole sentences; the color is a layout-only wrap with no words in it.
            if NS.Printf then
                NS.Printf(on and "|cff40ff40%s|r" or "|cffff4040%s|r",
                    on and NS.L["Debug logging on."] or NS.L["Debug logging off."])
            end
            if on then sayOnce() end
        end,
        RefreshHeader   = function() end,
        ShowCopy        = function() sayOnce() end,
        UpdateScrollBar = function() end,
        UpdateStatus    = function() end,
        BufferSize      = function() return 0 end,
        LastLine        = function() return nil end,
        FindLine        = function() return nil end,
        MakeCloseButton = function() return nil end,
        -- The diagnostics report (DebugLog 14.1, debug-logging-§14). With no console there is nowhere
        -- to write it, so one line says so and nothing is written: 0 lines, as the library counts.
        RunDiagnostics  = function()
            if NS.Printf then
                NS.Printf(NS.L["%s is unavailable: the LibKa0s library did not load."], "/am diagnostics")
            end
            return 0
        end,
        BuildDiagnostics = function()
            return { lines = {}, dropped = 0, capped = false, capsHit = false }
        end,
        -- `false` for every word, so the host's own `/am debug` fallback answers.
        DebugVerb       = function() return false end,
        -- The report seam (DebugLog 23, LibKa0s#79), which `/am containers` writes through
        -- (settings/Slash.lua). With no console the report the player asked for streams to chat
        -- with no pointer line (debug-logging-§15); a serialize answers one line.
        Report          = function(_, _, _, fn)
            local n = 0
            if type(fn) == "function" then
                fn(function(line)
                    n = n + 1
                    if NS.Print then NS.Print(NS.SafeToString(line)) end
                end)
            end
            return n
        end,
        -- A long report's stepped fill (DebugLogDiagnostics 18, LibKa0s v1.137.0): no console,
        -- so no fill is pending and the cancel drops 0 lines, as the library counts.
        CancelReport    = function() return 0 end,
        -- The open timer and the long-frame watcher (DebugLogTiming 1, LibKa0s v1.137.0). With no
        -- console there is nowhere to log a timing, so a timer is inert (Mark and Done answer
        -- nothing), the list is empty and the diagnostics section adds no line.
        OpenTimer       = function()
            return { Mark = function() end, Done = function() return nil end }
        end,
        TimingNote      = function() end,
        Timings         = function() return {} end,
        TimingSection   = function() end,
        WatchLongFrames = function() end,
        Serialize       = function(_, v)
            return { NS.SafeToString(type(v) == "table" and "<table>" or v) }
        end,
        ConsoleCheckbox = function()
            return {
                label   = NS.L["Debug console"],
                tooltip = missing,
                get = function() return false end,
                set = function() sayOnce() end,
            }
        end,
    }
    NS.Debug = NS.DebugLog.Debug
    return
end

--- The stored settings' schema stamp for the [Init] line, with the code's own beside it when the two
--- differ: a migration step failed, or a newer version wrote the settings.
local function schemaText()
    local stamp, code = NS.db and NS.db.global and NS.db.global.schemaVersion, NS.SCHEMA_VERSION
    local text = NS.SafeToString(stamp or "?")
    if code and stamp ~= code then text = text .. " (code v" .. NS.SafeToString(code) .. ")" end
    return text
end

--- What the [Init] line adds when something is not as a healthy session has it, each once per
--- enable (debug-logging-§8, "Dependencies" and the stand-down state): a missing optional library,
--- no aura container API, a stood-down addon. Nothing on a healthy session, so its line is unchanged.
local function initNotes()
    local notes = {}
    if not (LibStub and LibStub("LibSharedMedia-3.0", true)) then
        notes[1] = "LibSharedMedia-3.0 missing (media-pack fonts and textures fall back)"
    end
    local C = NS.Compat
    if C and C.HasAuraContainer and not C.HasAuraContainer() then
        local n = #notes
        notes[n + 1] = "no aura container API (containers are not drawn)"
    end
    if NS.IsStoodDown and NS.IsStoodDown() then
        local n = #notes
        notes[n + 1] = "stood down (holds: " .. (NS.HoldsText and NS.HoldsText() or "?") .. ")"
    end
    return notes
end

NS.DebugLog = lib:New({
    -- Seeds AuraMasterDebugWindow / …DebugCopyWindow. Two hosts sharing a name would clobber each
    -- other's globals and Esc handlers.
    name      = addonName,
    -- THE FOLDER NAME, a different question from `name` even though this addon answers both with one
    -- string: `addonName` is what the library builds texture paths from, so the console's close, copy
    -- and clear controls draw the collection's marks. Passed explicitly, never inferred.
    addonName = addonName,
    title     = "Aura Master",
    -- The diagnostics report's markers name the full brand (debug-logging-§14 STD-08), not the
    -- console's short title.
    brandName = "Ka0s Aura Master",
    font      = NS.Constants.FONT_MONO,
    slash     = "/am",

    -- The flag stays ours. The library never stores a copy: a second copy would be a second truth.
    isEnabled  = function() return NS.State and NS.State.debug or false end,
    setEnabled = function(on) if NS.State then NS.State.debug = on end end,

    -- CALL-TIME forwarders, never captured references: NS.Print is reclaimed from AceConsole's embed
    -- in core/AuraMaster.lua, which loads after this file.
    print        = function(line) NS.Print(line) end,
    safeToString = function(v) return NS.SafeToString(v) end,

    -- The one chat line each kind of report prints, through our locale: the diagnostics report's and
    -- every other report's pointer (`/am containers`, D:Report). A plain table the library rawgets
    -- from, never NS.L itself: its key-echo fallback would answer every other key with the key.
    L = {
        DIAG_WRITTEN   = NS.L["Diagnostic report written to the debug console: %s lines. Use Copy to share it."],
        REPORT_WRITTEN = NS.L["%s: %d lines written to the debug console. Use Copy to share it."],
    },

    -- The report's sections (modules/Diagnostics.lua, which loads after this file), fetched per run.
    diagnostics = function()
        return NS.Diagnostics and NS.Diagnostics.Sections and NS.Diagnostics.Sections() or {}
    end,

    initSummary = function()
        local profile = NS.db and NS.db.GetCurrentProfile and NS.db:GetCurrentProfile()
        local containers = NS.ContainerManager and NS.ContainerManager.Count and NS.ContainerManager.Count()
        local line = ("%s v%s, schema v%s, profile '%s', %s container(s)"):format(
            NS.SafeToString(NS.name), NS.SafeToString(NS.Version and NS.Version() or NS.version),
            schemaText(), NS.SafeToString(profile or "?"),
            NS.SafeToString(containers or "?"))
        -- Where a player sees the event names this client refused (events-frames-taint-§1). Read at
        -- call time: the library calls this each time logging turns on.
        local rejected = NS.RejectedEvents or {}
        local count = #rejected
        if count > 0 then
            line = line .. ", rejected events: " .. table.concat(rejected, ", ")
        end
        local notes = initNotes()
        if notes[1] then line = line .. ", " .. table.concat(notes, ", ") end
        return line
    end,

    -- The one change gate this addon keeps of its own, the apply queue's hold trace (its memory is
    -- the hold's state, not its line: see modules/ContainerManager.lua's traceHold), re-armed here so
    -- a Clear starts it over as it does the console's own gates (DebugLog 18).
    onClear = function()
        if NS.ContainerManager and NS.ContainerManager.RearmHoldTrace then NS.ContainerManager.RearmHoldTrace() end
    end,

    -- The Master controls tab's console row mirrors the window, so `/am debug` has to move the
    -- checkbox on an options panel that is already open.
    onVisibilityChanged = function()
        if NS.Helpers and NS.Helpers.RefreshAllPanels then NS.Helpers.RefreshAllPanels() end
    end,
})

-- The gated sink (debug-logging-§4), bound bare so call sites stay `NS.Debug("Tag", "%s", v)`.
NS.Debug = NS.DebugLog.Debug

-- The long-frame watch (DebugLogTiming 1): wanted from setup, it runs only while logging is on, and
-- names any frame past 100 ms with the last timed work.
if NS.DebugLog.WatchLongFrames then NS.DebugLog:WatchLongFrames(true) end
