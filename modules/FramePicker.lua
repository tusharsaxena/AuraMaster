local _, NS = ...

-- modules/FramePicker.lua — point at any frame on screen and click it, to attach a container to it.
--
-- The picker itself is LibKa0s-Widgets-1.0's (libs/LibKa0s/WidgetsFramePick.lua, minor 1), peeled out
-- of this file at LibKa0s v1.132.0 (LK-FP of Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH): the
-- overlay in the cursor tier that outlines the nearest NAMED ancestor of the frame under the cursor
-- (a container is stored against a frame's global name, so an unnamed frame cannot be re-found after
-- a /reload) and names it beside the cursor; it arms once both buttons are up, left-click takes,
-- right-click, Escape or combat cancels. Its outline is painted for this addon at each pick's start:
-- the edge in the owner token `am.pick`, the name in `text.accent` on the skin's body face, the hints
-- in `cover.text`.
--
-- What stays here is this addon's half: the owner (so the walk skips every `AuraMaster*` frame), the
-- edge token, the two hint lines in this addon's locale, and PickFor, the one pick flow with its
-- combat line and its two container writes. Without the library there is no picker: Start starts
-- nothing and PickFor answers false.

NS.FramePicker = NS.FramePicker or {}
local FP = NS.FramePicker

local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
local OWNER = "AuraMaster"
local WALK = { owner = OWNER }
-- The library's picker is one overlay shared by every Ka0s addon on the newest minor, so whether the
-- pick in progress is this addon's is kept here: set when a start succeeds, cleared when the pick
-- ends (a pick, a cancel, or another addon's start, which cancels this one). FP.Stop and FP.IsActive
-- answer for this addon's pick alone, so a stand-down never ends another addon's.
local mine

--- The nearest named ancestor of `f` that can be an anchor target, and its name: never a forbidden
--- frame, the screen or the world, or one of this addon's own frames.
--- @return table|nil frame, string|nil name
function FP.NamedAncestor(f)
    if not (W and W.FramePickTarget) then return nil end
    return W.FramePickTarget(f, WALK)
end

--- Start picking. `pick(name)` is called with the chosen frame's global name; `cancel()` if the
--- player cancels (or combat or another pick ends this one). Answers whether the pick started.
function FP.Start(pick, cancel)
    if not (W and W.FramePick) then return false end
    local L = NS.L
    local token = {}
    local started = W.FramePick({
        owner = OWNER,
        edge = "am.pick",
        L = {
            PICK = L["Left-click to attach, right-click to cancel"],
            POINT = L["Point at a named frame. Right-click to cancel."],
        },
        onPick = function(name)
            if mine == token then mine = nil end
            if pick then pick(name) end
        end,
        onCancel = function()
            if mine == token then mine = nil end
            if cancel then cancel() end
        end,
    })
    if started then mine = token end
    return started
end

--- The one pick flow, for `/am pick` and Layout's "Pick a frame..." alike: resolve the active
--- container, refuse under combat lockdown with one gray line, and start the picker with a completion
--- that attaches that container (the one selected when the pick began, even if the selection moves)
--- to the picked frame. The callers keep only their own messages and the panel re-open:
--- `onDone(c, name)` after the two writes, `onCanceled()` on a cancel.
--- @return boolean started, table|nil c the container being attached
function FP.PickFor(onDone, onCanceled)
    local L = NS.L
    local c, id = NS.ActiveContainer()
    if not c then
        if NS.Debug then NS.Debug("Anchor", "frame pick refused (no container)") end
        NS.Print(L["No containers yet — /am new creates one"])
        return false
    end
    if InCombatLockdown() then
        if NS.Debug then NS.Debug("Anchor", "frame pick refused (in combat)") end
        NS.Printf("|cff808080%s|r", L["cannot pick a frame during combat — attaching to a frame waits until combat ends"])
        return false
    end
    local started = FP.Start(function(name)
        NS.SetByPath("container.attach.frame", name, id)
        NS.SetByPath("container.attach.mode", "frame", id)
        if onDone then onDone(c, name) end
    end, function()
        if NS.Debug then NS.Debug("Anchor", "frame pick canceled") end
        if onCanceled then onCanceled() end
    end)
    if not started then
        if NS.Debug then NS.Debug("Anchor", "frame pick refused (the picker did not start)") end
        return false
    end
    return true, c
end

--- Stop a pick in progress with no callback -- what the stand-down calls (slash-commands-§7). The
--- overlay's OnUpdate goes with it, because a stood-down addon runs none; a canceled pick prints
--- nothing, since the player did not cancel it.
function FP.Stop()
    if not FP.IsActive() then return end
    mine = nil
    if NS.Debug then NS.Debug("Anchor", "frame pick stopped with the addon") end
    W.FramePickStop()
end

--- Whether this addon's pick is in progress (a test seam).
function FP.IsActive()
    return (mine ~= nil and W and W.FramePickActive and W.FramePickActive()) and true or false
end
