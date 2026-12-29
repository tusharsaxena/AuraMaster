local addonName, NS = ...
NS.Util = NS.Util or {}
local Util = NS.Util

-- core/CoreSetup.lua — the LibKa0s-Core-1.0 seam: the secret-safe stringifier, the class-color
-- resolver, the shared window skin, the close-button factory and the [AM]-prefixed chat printer.
--
-- None of that is this addon's code. What is ours is which tag the lines carry and what happens when
-- the library is not there. LOAD-BEARING POSITION: after core/Namespace.lua (NS.PREFIX) and before
-- everything that prints or takes NS.Print as a load-time upvalue.

-- The one cause clause every seam uses to explain the same absence, so a degraded install says the
-- same thing about WHY and a different thing about WHAT in each place. Set here, first of the seams.
NS.LIBKA0S_MISSING = NS.L["The LibKa0s library is missing from this installation of Aura Master (expected in libs/LibKa0s)"]

local lib = LibStub and LibStub("LibKa0s-Core-1.0", true)

-- Every event name this client refused, in the order refused, each once (events-frames-taint-§1).
-- Every registration in the addon goes through NS.SafeRegisterEvent below with THIS list as its
-- `rejected` argument; the [Init] summary reads it at call time (core/DebugLogSetup.lua). Set above
-- the branch so both halves publish it. The append itself is the trace point: a name refused while
-- logging is on is traced the moment it is refused, whichever helper or half refused it.
NS.RejectedEvents = setmetatable(NS.RejectedEvents or {}, {
    __newindex = function(t, k, name)
        rawset(t, k, name)
        if NS.Debug then NS.Debug("Init", "event %s rejected by this client", name) end
    end,
})

-- THE WINDOW FADE (LibKa0s#98; LibKa0s-Widgets-1.0's WidgetsFade minor 1). Every window and HUD
-- display this addon shows or hides itself goes through these three, so the library's fader animates
-- it with this profile's General > Window settings (`general.fade`, `general.fadeIn`,
-- `general.fadeOut`), read at every show and hide; the same table answers Tool window scale,
-- `general.toolScale` (LibKa0s#167), for the library's own windows. Above the Core branch: the fade is the Widgets
-- major's, so both arms publish it. Without Widgets (a degraded install) a show is a Show and a hide a
-- Hide, as before. A toggle reads NS.FadeShown, the LOGICAL state: false from the moment a fade-out
-- starts, though the frame stays on screen until it ends.
local KW = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
local fading = KW and type(KW.FadeShow) == "function"

--- Register this addon's fade settings with the library (core/AuraMaster.lua's OnInitialize): a
--- function, so a profile switch or a reset needs nothing else. The library windows this addon opens
--- (the debug console, its copy window, the perf panel) follow the same settings.
function NS.RegisterFade()
    if not (KW and type(KW.RegisterFade) == "function") then return end
    KW.RegisterFade(addonName, function()
        local p = NS.db and NS.db.profile
        return p and p.general
    end)
end

function NS.FadeShow(frame)
    if fading then return KW.FadeShow(frame, addonName) end
    frame:Show()
    return true
end

function NS.FadeHide(frame)
    if fading then return KW.FadeHide(frame, addonName) end
    frame:Hide()
    return true
end

function NS.FadeShown(frame)
    if fading then return KW.FadeShown(frame) end
    return frame:IsShown() == true
end

--- The fader on `frame`, or nil (none attached, or no library).
function NS.FaderOf(frame)
    if not (KW and type(KW.FaderOf) == "function") then return nil end
    return KW.FaderOf(frame)
end

--- An explicit fader on `frame` for this addon (`spec`: LibKa0s-Widgets-1.0's Fader spec, `owner`
--- filled in), or nil without the library. For a display that states its resting alpha or is secure.
function NS.Fader(frame, spec)
    if not (KW and type(KW.Fader) == "function") then return nil end
    spec = spec or {}
    spec.owner = addonName
    return KW.Fader(frame, spec)
end

-- THE ICON CROP (skinning-§11; R10 and R11 of Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140).
-- Every aura icon this addon draws is game icon art, cropped at least the library's ICON_CROP (0.08)
-- a side: the player's zoom setting is floored at it when it draws (IconFloor), never when it is
-- saved, and the crop goes through Core's CropIcon, never a number of this addon's own. Above the
-- branch, so a degraded install draws the same 0.08 through the same two shapes.
if lib and type(lib.CropIcon) == "function" and type(lib.IconFloor) == "function" then
    NS.ICON_CROP, NS.CropIcon, NS.IconFloor = lib.ICON_CROP, lib.CropIcon, lib.IconFloor
else
    NS.ICON_CROP = 0.08
    -- The library's rules, case for case (tests/test_setups.lua holds the two to the same coords): a
    -- finite number only (NaN and the infinities are not), an inset in [0, 0.49], a sub-rect only
    -- when all four of its edges are finite.
    local function finite(v)
        return type(v) == "number" and v == v and v > -math.huge and v < math.huge
    end
    --- Crop `tex` `z` a side (the crop by default), inside `coords = { l, r, t, b }` when given.
    function NS.CropIcon(tex, z, coords)
        if type(tex) ~= "table" or type(tex.SetTexCoord) ~= "function" then return false end
        z = finite(z) and math.min(math.max(z, 0), 0.49) or NS.ICON_CROP
        local l, r, t, b = 0, 1, 0, 1
        if type(coords) == "table" and finite(coords[1]) and finite(coords[2]) and finite(coords[3])
            and finite(coords[4]) then
            l, r, t, b = coords[1], coords[2], coords[3], coords[4]
        end
        local dx, dy = (r - l) * z, (b - t) * z
        tex:SetTexCoord(l + dx, r - dx, t + dy, b - dy)
        return true
    end
    function NS.IconFloor(z)
        if not finite(z) then return NS.ICON_CROP end
        return math.max(z, NS.ICON_CROP)
    end
end

if not lib then
    -- Degrade, never error. Settings files do `local print = NS.Print` at load, so a nil printer
    -- would take the settings UI with it and a no-op one would make /am answer nothing. These are
    -- short working fallbacks, and "not installed" is said ONCE, on the first line printed.
    local function probeConcat(v) return table.concat({ v }) end
    local function isConcatSafe(v)
        return (pcall(probeConcat, v))
    end

    function NS.SafeToString(v)
        if v == nil then return "nil" end
        if type(v) == "boolean" then return tostring(v) end
        if isConcatSafe(v) then return tostring(v) end
        return "<secret>"
    end

    -- A unit's class color, or nil when the class does not resolve (an NPC, no such unit). The
    -- library's answer: nil is an answer, and the caller falls through to its stored swatch.
    function NS.ClassColor(unit)
        local ok, _, token = pcall(UnitClass, unit or "player")
        local c = (ok and type(token) == "string" and type(RAID_CLASS_COLORS) == "table")
            and RAID_CLASS_COLORS[token] or nil
        if type(c) ~= "table" or type(c.r) ~= "number" then return nil end
        return c.r, c.g, c.b
    end

    -- The class-color resolver, working rather than a no-op, because every colored surface calls it
    -- on each paint. The library's three rules (options-ui-§17): the stored alpha survives the mode,
    -- an unresolvable class falls through to the stored swatch, and the swatch is read under both.
    function NS.ResolveColor(stored, on, unit)
        if type(stored) ~= "table" then stored = {} end
        local r, g, b, a = stored.r or 1, stored.g or 1, stored.b or 1, stored.a or 1
        if not on then return r, g, b, a end
        local cr, cg, cb = NS.ClassColor(unit)
        if cr == nil then return r, g, b, a end
        return cr, cg, cb, a
    end

    -- The chrome degrades to NOTHING rather than to a hand-copied backdrop: Core.SKIN's values ARE the
    -- contract (standalone-windows), and a host copy is the copy that goes stale. SKIN is an empty
    -- table so a window may index it unguarded, and MakeCloseButton answers nil exactly as Core's own
    -- does where CreateFrame is unavailable.
    NS.SKIN            = {}
    NS.ApplySkin       = function() end
    NS.MakeCloseButton = function() return nil end

    local announced = false
    function NS.Print(...)
        local parts = { NS.PREFIX }
        for i = 1, select("#", ...) do parts[i + 1] = NS.SafeToString((select(i, ...))) end
        if not DEFAULT_CHAT_FRAME then return end
        if not announced then
            announced = true
            DEFAULT_CHAT_FRAME:AddMessage(NS.SafeToString(NS.PREFIX) .. " " ..
                NS.L["%s; running on reduced built-in fallbacks."]:format(NS.LIBKA0S_MISSING))
        end
        DEFAULT_CHAT_FRAME:AddMessage(table.concat(parts, " "))
    end
    Util.print = NS.Print

    -- The formatting half, with the library's contract: every argument is stringified secret-safe
    -- BEFORE format sees it, so a secret in a %s slot prints the sentinel instead of raising. Reached
    -- through NS.Print at call time, so the one-time notice above still leads.
    function NS.Printf(fmt, ...)
        local n = select("#", ...)
        if n == 0 then return NS.Print(NS.SafeToString(fmt)) end
        local parts = {}
        for i = 1, n do parts[i] = NS.SafeToString((select(i, ...))) end
        NS.Print(NS.SafeToString(fmt):format(unpack(parts, 1, n)))
    end
    Util.printf = NS.Printf

    -- The event-registration helpers, one rung: pcall and no IsEventValid front gate, as the Core
    -- minor-8 Degradation note prescribes. The library's signatures; a refused name is appended to
    -- `rejected` once, and the answer is whether the registration took.
    local function noteRejected(rejected, event)
        if type(rejected) ~= "table" then return end
        local n = #rejected
        for i = 1, n do
            if rejected[i] == event then return end
        end
        rejected[n + 1] = event
    end

    function NS.SafeRegisterEvent(target, event, handler, rejected)
        local ok = pcall(target.RegisterEvent, target, event, handler)
        if not ok then noteRejected(rejected, event) end
        return ok
    end

    function NS.SafeRegisterUnitEvent(frame, event, rejected, u1, u2)
        local ok = pcall(frame.RegisterUnitEvent, frame, event, u1, u2)
        if not ok then noteRejected(rejected, event) end
        return ok
    end

    function NS.SafeRegisterEvents(target, events, handler, rejected)
        local n = 0
        for _, event in ipairs(type(events) == "table" and events or {}) do
            if NS.SafeRegisterEvent(target, event, handler, rejected) then n = n + 1 end
        end
        return n
    end

    return
end

NS.SafeToString = lib.SafeToString

-- The one way this addon registers a game event (events-frames-taint-§1): an unknown name costs
-- only itself and lands in NS.RejectedEvents, which every caller passes as `rejected`. Handed over by
-- reference; the library keeps no state of ours.
NS.SafeRegisterEvent     = lib.SafeRegisterEvent
NS.SafeRegisterUnitEvent = lib.SafeRegisterUnitEvent
NS.SafeRegisterEvents    = lib.SafeRegisterEvents

-- ONE class-color resolver for the collection (options-ui-§17). Handed over by reference: it closes
-- over nothing of ours, and the memoized player color is the library's to keep.
NS.ResolveColor = lib.ResolveColor
-- The class lookup on its own, for a surface that reads a unit's class once and paints with it many
-- times (modules/Container.lua snapshots a tracked unit's class per apply).
NS.ClassColor = lib.ClassColor

-- The shared window edge: the standalone-windows skin seam, published flat for a future standalone
-- window so it reaches the edge by name rather than through a private lookalike (standalone-windows).
-- Nothing consumes it today: the addon has no standalone window, and the frame picker draws its own
-- outline rather than reading NS.SKIN. ApplySkin is WRAPPED to hand the skin owner, the folder name
-- (skinning-§1: every library factory that takes an owner is given one), so a future caller paints
-- through this addon's skin rather than Ka0s Default.
NS.SKIN      = lib.SKIN
NS.ApplySkin = function(frame, keys)
    return lib.ApplySkin(frame, keys, addonName)
end

-- WRAPPED, TO SAY WHO IS ASKING — and this wrapper is a MUST (standalone-windows, anti-patterns
-- #64/#65). Core draws the catalog's `close` mark only when told which addon FOLDER to build the path
-- from, and a vendored library cannot work that out. A bare two-argument call to the factory draws
-- the fallback glyph with nothing raised, so EVERY close control goes through here:
--
--   grep -rn 'MakeCloseButton(' --include='*.lua' | grep -v '/libs/'
--
-- must return this definition and calls to NS.MakeCloseButton, and nothing else.
NS.MakeCloseButton = function(parent, onClick)
    return lib.MakeCloseButton(parent, onClick, addonName)
end

-- The prefix goes in as a FUNCTION: the printer is built once at load, and the function form keeps a
-- later change to NS.PREFIX from being frozen out.
local printer = lib:New({ prefix = function() return NS.PREFIX end })

-- NS.Print and NS.Util.print MUST be the SAME function object (architecture-§2, anti-pattern #36).
-- AceAddon:NewAddon(NS, …, "AceConsole-3.0") stamps AceConsole's :Print over NS.Print, and
-- core/AuraMaster.lua reclaims it by repointing NS.Print at NS.Util.print — which only restores what
-- the settings files captured because it is the identical object.
NS.Print = printer.Print
Util.print = NS.Print

-- The same rule for the formatting printer: AceConsole's mixins include :Printf too, so NS.Printf is
-- clobbered and reclaimed exactly like NS.Print. Format stringifies every argument secret-safe before
-- format() sees it, so a whole-sentence key with %s slots is formatted INSIDE the printer.
NS.Printf = printer.Format
Util.printf = NS.Printf
