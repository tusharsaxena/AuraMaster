local _, NS = ...

-- modules/Anchors.lua — where a container sits, and the handle a player drags it by.
--
-- Every container has an ANCHOR: a small frame of ours, sized to one element, that the aura engine
-- hangs its layout from. Positions are STORED and never read back off an aura frame, because an
-- engine container's geometry is secret (its size depends on how many auras it holds) — the only
-- frame whose position is ever read is the anchor, and only right after a drag, when it is attached
-- to UIParent and carries nothing secret.
--
-- A container attaches to one of three things (container.attach.mode):
--   screen     UIParent, at container.position, where a drag stores its drop;
--   container  another container's ENGINE frame, so it follows that container as it grows. The
--              anchor inherits DisableUntrustedLayoutScriptsTemplate, Blizzard's opt-in for a frame
--              that anchors to an aura container (whose layout scripts are forbidden to addons).
--              While that container previews it hangs from its preview extent instead, and while
--              it is unlocked and predicted empty from its one-element anchor (Anchors.HangMode);
--   frame      any named frame — a unit frame, another add-on's bar — re-resolved when the add-on
--              that creates it loads, and again when combat ends (Anchors.ResolvePending).
-- A chain that would loop back on itself, a target that does not exist, or a frame that is forbidden
-- falls back to the screen position rather than to nowhere, and says so in the [Anchor] debug trace.
--
-- How a follower joins its parent (the two points, their classification into the nine sides, the
-- seam gap, the steady join and the engine lead) is modules/Anchors_Attach.lua, peeled out of this
-- file (AM-ATS-04). It loads first, and this file binds what it needs of it below.

NS.Anchors = NS.Anchors or {}
local Anchors = NS.Anchors
local D = NS.CONTAINER_TEMPLATE
local C = NS.Constants

-- From modules/Anchors_Attach.lua, at file load: the token -> { side, align } table, a container's
-- own scale, and the points and offsets a container attaches with (attachSpec).
local AA = NS.AnchorsAttach
local EDGE_PARTS, ownScale, attachSpec = AA.EDGE_PARTS, AA.ownScale, AA.Spec

-- Frame-mode containers whose frame did not exist yet, by container id.
local pending = {}
-- The lines below are behind the console's change gates (DebugLog 18, DebugLogGates 1), which a
-- Clear and turning logging on re-arm; these are their keys. The fallback's is per container.
local SKIP_KEY = "Anchors.skip"
local function fallbackKey(container) return "Anchors.fallback." .. tostring(container.id) end
-- [id] = true while a container's fallback has been said and it has not landed since.
local fellBack = {}

--- The console's gates while logging is on, else nil: with it off no key and no line is built
--- (debug-logging-§4), and turning it on re-arms every gate, so nothing is missed by it.
local function gates()
    local Dl = NS.DebugLog
    return Dl and Dl.DebugChanged and Dl.IsEnabled and Dl:IsEnabled() and Dl or nil
end

--- Whether `name` names a frame that EXISTS but is forbidden to add-ons: never a target, now or after
--- any add-on loads.
local function isForbidden(name)
    local f = _G[name]
    return type(f) == "table" and type(f.IsForbidden) == "function" and f:IsForbidden() and true or false
end

--- What attach settings `at` name, for the log: "container #3", or the frame's name.
local function targetText(at)
    if at.mode == "container" then return "container #" .. NS.SafeToString(at.container) end
    if at.frame == nil or at.frame == "" then return "a frame with no name" end
    return NS.SafeToString(at.frame)
end

--- Why the container could not attach: the client's own refusal (`err`), a target only its settings
--- rule out (a loop, itself, a frame add-ons may not touch), or one that is not there.
local function fallbackText(container, at, err)
    local name = targetText(at)
    if err ~= nil then
        return ("the client refused %s (%s)"):format(name, NS.SafeToString(err):match("^[^\n]*"))
    end
    if at.mode == "container" then
        local id = tonumber(at.container)
        if id and Anchors.WouldCycle(container.id, id) then return name .. " would close a loop" end
    elseif type(at.frame) == "string" and isForbidden(at.frame) then
        return name .. " is closed to add-ons"
    end
    return name .. " not found"
end

--- Trace a container's screen fallback ONCE per fallback, not once per placement (debug-logging-§9,
--- quiet steady state): every apply pass, every visibility pass that re-places a follower and every
--- ADDON_LOADED at login re-places it, and each would repeat the line. The console's `DebugChanged`
--- holds the line last traced per container (the target and the reason are in it); a placement that
--- lands forgets it. `err` is what SetPoint raised, when the target was there and it did.
local function noteFallback(container, at, err)
    local Dl = gates()
    if not Dl then return end
    fellBack[container.id] = true
    Dl.DebugChanged(fallbackKey(container), "Anchor", "container %s: %s, on the screen for now",
        container.id, fallbackText(container, at, err))
end

--- A placement landed, on the target `at` names (or, with no `at`, on the screen by choice): the next
--- fallback is a new one. One that ends a fallback the log named says so.
local function forgetFallback(container, at)
    local Dl = gates()
    if not Dl then return end
    Dl.DebugForget(fallbackKey(container))
    if not fellBack[container.id] then return end
    fellBack[container.id] = nil
    if at then NS.Debug("Anchor", "container %s: placed on %s after all", container.id, targetText(at)) end
end

-- The room a container's own strip and label take on its before side, and the room its parent's
-- take that a side follower clears (batch 10 F2, F4), defined with the strip below and handed to
-- modules/Anchors_Attach.lua's seamRoom there. The strip's span across, which its label is
-- shortened to (stripLabel) and its extent is sized to (placeExtent), defined with the extent.
local furnitureRoom, sideRoom, stripSpan

--- Whether attaching container `fromId` to container `toId` would close a loop.
--- @return boolean
function Anchors.WouldCycle(fromId, toId)
    local id, hops = toId, 0
    while id ~= nil and hops < 64 do
        if id == fromId then return true end
        local c = NS.Database.FindContainer(id)
        if not (c and c.attach and c.attach.mode == "container") then return false end
        id = tonumber(c.attach.container)
        hops = hops + 1
    end
    return hops >= 64
end

--- A named frame usable as an anchor target, or nil.
function Anchors.ResolveFrame(name)
    if type(name) ~= "string" or name == "" then return nil end
    local f = _G[name]
    if type(f) ~= "table" or type(f.GetObjectType) ~= "function" then return nil end
    if f.IsForbidden and f:IsForbidden() then return nil end
    return f
end

local function toScreen(anchor, cfg)
    local pos = cfg.position or {}
    anchor:SetPoint(pos.point or D.position.point, UIParent,
        pos.relativePoint or pos.point or D.position.relativePoint,
        tonumber(pos.x) or 0, tonumber(pos.y) or 0)
end

--- The frame container `container` attaches to and the mode that names it, or nil when its setting
--- names nothing usable: a missing or looping container, or a frame that is absent or forbidden. A
--- named frame that simply does not exist YET is remembered, to be retried when an add-on loads; a
--- forbidden one is not, since no add-on loading makes it a target.
--- The live container `container`'s attach settings `at` name, or nil when it cannot be used: missing,
--- itself, or closing a loop.
local function targetContainer(container, at)
    local targetId = tonumber(at.container)
    local target = targetId and NS.ContainerManager and NS.ContainerManager.instances[targetId]
    if target and targetId ~= container.id and not Anchors.WouldCycle(container.id, targetId) then
        return target
    end
    return nil
end

--- What a container attached to container `t` hangs from, as ContainerClass:ApplyVisibility last
--- recorded it (`t.hangMode`):
---   preview  test mode: its preview extent, since its engine is disabled and keeps a stale rect (L-4);
---   slot     unlocked, not previewing and predicted EMPTY (modules/EmptyWatch.lua, batch 9 HG-1):
---            its anchor, exactly one element, the rect its placeholder outline marks. Its engine
---            holds a 1x1 provisional rect while it has no aura, so a follower hung from it sat
---            about 5px under the parent's top, and an empty chain collapsed onto itself (#9);
---   engine   anything else (locked, or unlocked holding auras or not knowable): the engine, so a
---            follower grows and shrinks with its auras.
--- Before its first visibility pass a container answers from its preview state.
--- @return string  "preview" | "slot" | "engine"
function Anchors.HangMode(t)
    return t.hangMode or (t.previewShown and "preview") or "engine"
end

--- The frame a container attached to live container `t` hangs from, in its hang mode
--- (Anchors.HangMode): its preview extent while previewing, its anchor in the slot mode, else its
--- engine (its anchor when it has none). Published for the snap (modules/Anchors_Snap.lua, issue
--- #22), whose target rect has to be the very frame a drop would hang the container from.
function Anchors.HangFrame(t)
    local mode = Anchors.HangMode(t)
    if mode == "preview" and t.previewExtent then return t.previewExtent end
    if mode == "slot" then return t.anchor end
    return t.engine or t.anchor
end

--- The frame to hang from, the mode that names it and, for a container target, the live container.
local function targetFor(container, at)
    if at.mode == "container" then
        local target = targetContainer(container, at)
        if target then return Anchors.HangFrame(target), "container", target end
    elseif at.mode == "frame" then
        local f = Anchors.ResolveFrame(at.frame)
        if f then return f, "frame" end
        if at.frame and at.frame ~= "" and not isForbidden(at.frame) then
            pending[container.id] = true
        end
    end
    return nil
end

-- ---------------------------------------------------------------------------
-- Inherited flow (L-6)
-- ---------------------------------------------------------------------------
-- A container attached to ANOTHER container continues that container's flow: its fill axis and both
-- growth directions are its chain root's, and it joins the parent by the points in effect
-- (Anchors.AttachPoints: below it by default), one of its own gaps past the parent's block when the
-- pair is one of the nine sides (Anchors.SeamOffset, SS-1).
-- Its offsets nudge on top of that gap; its per-line count and spacing stay its own. Nothing is
-- written: the stored values stay as they are, so a detach restores them at the next apply. A
-- frame-attached or screen container inherits nothing — a named frame has no flow to continue.

local FLOW_KEYS = { "axis", "growH", "growV" }

-- The writes that change what a follower inherits or where its chain leads, so they re-apply every
-- container following the one written (Anchors.Followers; modules/ContainerManager.lua).
local FLOW_PATHS = {
    ["container.layout"] = true,
    ["container.attach"] = true,   -- the whole section: a drop's attach or detach (issue #22)
    ["container.layout.axis"] = true,
    ["container.layout.growH"] = true,
    ["container.layout.growV"] = true,
    ["container.attach.mode"] = true,
    ["container.attach.container"] = true,
    -- The two points (batch 11 G2), and what picks the automatic ones (G3): a parent's style and
    -- text justify choose its followers' default align.
    ["container.attach.childPoint"] = true,
    ["container.attach.relPoint"] = true,
    ["container.style"] = true,
    ["container.text.justifyH"] = true,
}

--- The container whose flow `cfg` follows, or nil when it follows none: not attached to a container,
--- or attached to one Place cannot use (missing, itself, a loop), which puts it on the screen. The
--- walk goes up the chain while each target is itself container-attached, and stops at the first
--- link that leads nowhere, because that container sits on the screen with its own flow.
function Anchors.FlowRoot(cfg)
    local at = cfg and cfg.attach
    if not (at and at.mode == "container") then return nil end
    local id = tonumber(at.container)
    if id == nil or id == cfg.id or Anchors.WouldCycle(cfg.id, id) then return nil end
    local root, hops = NS.Database.FindContainer(id), 0
    while root and hops < 64 do
        local up = root.attach
        local nextId = up and up.mode == "container" and tonumber(up.container)
        local nextCfg = nextId and NS.Database.FindContainer(nextId)
        if not nextCfg then return root end
        root, hops = nextCfg, hops + 1
    end
    return root
end

--- The layout `cfg` actually flows by. For a container that follows another it is a shallow copy of
--- its own layout with the fill axis and both growth directions taken from its chain root; for any
--- other it is `cfg.layout` itself, with no allocation. Every flow reader goes through this:
--- Container.FlowSettings, Preview.Offset, the handle's side and the anchor's clamp.
--- @return table|nil
function Anchors.EffectiveLayout(cfg)
    local root = Anchors.FlowRoot(cfg)
    if not root then return cfg.layout end
    local out = {}
    for k, v in pairs(cfg.layout or {}) do out[k] = v end
    local from = root.layout or {}
    for _, k in ipairs(FLOW_KEYS) do out[k] = from[k] end
    return out
end


--- Whether container `c`'s chain of container attachments passes through container `id`.
local function follows(c, id)
    local at, hops = c.attach, 0
    while at and at.mode == "container" and hops < 64 do
        local targetId = tonumber(at.container)
        if targetId == id then return true end
        local nextCfg = targetId and NS.Database.FindContainer(targetId)
        at, hops = nextCfg and nextCfg.attach, hops + 1
    end
    return false
end

--- Every container whose chain passes through container `id`, directly or further down: the ones a
--- change to `id`'s flow or attachment moves.
--- @return table  container ids
function Anchors.Followers(id)
    local out = {}
    for _, c in ipairs(NS.Database.GetContainers()) do
        if c.id ~= id and follows(c, id) then
            out[#out + 1] = c.id
        end
    end
    return out
end

--- The container `childCfg` could attach to by id `targetId`, or nil: none, itself, missing, a loop.
local function attachableTarget(childCfg, targetId)
    local id = tonumber(targetId)
    if not (childCfg and id) or id == 0 or id == childCfg.id then return nil end
    local target = NS.Database.FindContainer(id)
    if not target or Anchors.WouldCycle(childCfg.id, id) then return nil end
    return target
end

--- The FLOW_KEYS on which layouts `own` and `from` differ, in order, each read over the template.
local function flowKeysDiffering(own, from)
    local base = D.layout or {}
    local keys = {}
    for _, k in ipairs(FLOW_KEYS) do
        if (own[k] or base[k]) ~= (from[k] or base[k]) then
            local n = #keys
            keys[n + 1] = k
        end
    end
    return keys
end

--- What attaching container `childCfg` to container `targetId` would change about how it flows
--- (batch 9 GC-1, E3): nil when nothing would (no usable target: none, itself, missing, a loop; or
--- the same axis and growth), else { root = the chain root it would follow, keys = the FLOW_KEYS that
--- differ, in order, followers = how many containers re-flow with it }. The root is the target's
--- own flow root, or the target itself when it follows none. Compared with the child's own STORED
--- flow, which an attachment never writes, so a detach brings it back. Reads only.
--- @return table|nil
function Anchors.FlowChangeOnAttach(childCfg, targetId)
    local target = attachableTarget(childCfg, targetId)
    if not target then return nil end
    local root = Anchors.FlowRoot(target) or target
    local keys = flowKeysDiffering(childCfg.layout or {}, root.layout or {})
    local changed = #keys
    if changed == 0 then return nil end
    local followers = Anchors.Followers(childCfg.id)
    local count = #followers
    return { root = root, keys = keys, followers = count }
end

--- Whether a write to `path` changes what a container's followers inherit or where they sit.
function Anchors.MovesFollowers(path)
    return FLOW_PATHS[path] == true
end

--- Place one container's anchor from its settings. Returns the mode it actually ended up in, which
--- differs from the setting when a target could not be used.
--- @return string  "screen" | "container" | "frame"
function Anchors.Place(container)
    -- HOLDING THE DRAG STEADY (issue #22): while a player drags it (beginDrag set `dragging`, the
    -- drop clears it) its points stay as the drag left them, so a visibility pass, a parent's hang
    -- mode change (PlaceAttached) or an apply cannot yank the anchor back to its parent mid-drag.
    if container.dragging then return container.placedAs or "screen" end
    local cfg = container:Cfg()
    local anchor = container.anchor
    if not (cfg and anchor) then return "screen" end

    local w, h = NS.Style.ElementSize(cfg)
    anchor:SetSize(w, h)
    anchor:ClearAllPoints()
    pending[container.id] = nil
    container.placedRoom = nil   -- set again by an after-side placement (seamRoom)

    local at = cfg.attach or {}
    local target, mode, owner = targetFor(container, at)
    local refused = nil
    if target then
        local onEngine = owner ~= nil and target == owner.engine
        local point, relativePoint, x, y = attachSpec(container, cfg, at, mode, owner, onEngine)
        local ok, err = pcall(anchor.SetPoint, anchor, point, target, relativePoint, x, y)
        if ok then
            forgetFallback(container, at)
            container.landedOn = mode
            return mode
        end
        refused = err == nil and "no reason given" or err
        anchor:ClearAllPoints()
    end
    if at.mode and at.mode ~= "screen" then
        noteFallback(container, at, refused)
    else
        forgetFallback(container)
    end
    toScreen(anchor, cfg)
    container.landedOn = "screen"   -- the report's `placed=` (modules/Diagnostics.lua)
    return "screen"
end

--- Re-place container `container` itself once the room its own strip and label take on its before
--- side (furnitureRoom) differs from what its after-side seam was placed with (batch 10 F2): an
--- unlock shows its strip, a lock hides it, a label turns on. Called on every visibility pass after
--- the strip and the label are shown or hidden, so a pass that changes nothing re-places nothing and
--- allocates nothing. Layout work beside an aura engine, so never under lockdown: the first pass
--- after combat catches up.
function Anchors.RefreshSeam(container)
    local room = container.placedRoom
    if room == nil or room == furnitureRoom(container) or InCombatLockdown() then return end
    container.placedAs = Anchors.Place(container)
end

--- Re-place every container attached to `target` once what they hang from has changed since they
--- were last placed: its hang mode (Anchors.HangMode; test mode, lock, unlock and the empty
--- prediction: L-4, HG-1), the room its strip and label take over a side follower's column
--- (sideRoom, batch 10 F4) or on its before side, which a before-side follower clears (furnitureRoom,
--- Anchors_Attach.lua's beforeRoom, DD-10). Called on every visibility pass
--- (ContainerClass:ApplyVisibility), so a pass that changes nothing re-places nothing. Layout work
--- beside an aura engine, so never under lockdown: the last placement stands, unrecorded, and the
--- first pass after combat catches up.
function Anchors.PlaceAttached(target)
    local mode, room, own = Anchors.HangMode(target), sideRoom(target), furnitureRoom(target)
    local same = target.attachedPlacedFor == mode and target.attachedPlacedRoom == room
        and target.attachedPlacedOwn == own
    if same or InCombatLockdown() then return end
    target.attachedPlacedFor, target.attachedPlacedRoom, target.attachedPlacedOwn = mode, room, own
    local CM = NS.ContainerManager
    if not CM then return end
    for _, inst in pairs(CM.instances) do
        local cfg = inst ~= target and inst:Cfg()
        local at = cfg and cfg.attach
        if at and at.mode == "container" and tonumber(at.container) == target.id then
            inst.placedAs = Anchors.Place(inst)
        end
    end
end

--- Re-place every container whose frame target did not exist when it was placed. Called whenever an
--- add-on loads, since that is when a new named frame can appear, and when combat ends, since an
--- add-on that loaded during combat could not be resolved then. Traced only when something is held
--- or resolved (debug-logging-§8 deferred work): the skip under lockdown once per stretch while a
--- container waits, and a resolve that attached one. A pass that resolves nothing writes nothing.
function Anchors.ResolvePending()
    if InCombatLockdown() then
        local Dl = gates()
        if Dl and next(pending) ~= nil then
            Dl.DebugOnce(SKIP_KEY, "Anchor", "pending resolve skipped under lockdown; retried when combat ends")
        end
        return
    end
    local Dl = gates()
    if Dl then Dl.DebugForget(SKIP_KEY) end
    local CM = NS.ContainerManager
    if not CM then return end
    local resolved, left = 0, 0
    for id in pairs(pending) do
        local inst = CM.instances[id]
        if not inst then
            pending[id] = nil
        elseif Anchors.Place(inst) == "screen" then
            left = left + 1
        else
            resolved = resolved + 1
        end
    end
    if resolved > 0 and NS.Debug then
        NS.Debug("Anchor", "resolved %d pending frame target(s), %d still pending", resolved, left)
    end
end

--- Which containers are still waiting on their frame (a test seam: tests/test_anchors.lua).
function Anchors.Pending()
    local out = {}
    for id in pairs(pending) do
        out[#out + 1] = id
    end
    table.sort(out)
    return out
end

--- An offset to one decimal place: what a drag stores.
local function round(v) return math.floor((tonumber(v) or 0) * 10 + 0.5) / 10 end

--- After a drag: read the anchor's point back (it is attached to UIParent and holds nothing secret)
--- and store it through the single write seam, on THIS container rather than the settings panel's
--- active one. One whole-section write: the position lands whole or not at all, announced once.
--- Answers whether it was stored: a drop's detach (modules/Anchors_Snap.lua) goes on to the screen
--- mode only when it was, or the container would land at a stale position.
--- @return boolean|nil
function Anchors.SavePosition(container)
    local anchor = container.anchor
    if not (anchor and anchor.GetPoint) then return end
    local point, _, relPoint, x, y = anchor:GetPoint(1)
    -- A screen-attached anchor holds nothing secret, but a read is guarded anyway (feedback E): a
    -- secret offset would raise in round(), and storing one would poison the saved position. `point`
    -- is checked before it is truth-tested below, so a secret point is never boolean-tested either.
    local S = NS.Secrets
    if not (S.CanAccess(point) and S.CanAccess(relPoint) and S.CanAccess(x) and S.CanAccess(y)) then
        if NS.Debug then NS.Debug("Anchor", "container %s: position reads secret, not saved", container.id) end
        return
    end
    if not point then return end
    return NS.SetByPath("container.position",
        { point = point, relativePoint = relPoint or point, x = round(x), y = round(y) }, container.id)
end

-- ---------------------------------------------------------------------------
-- The drag handle
-- ---------------------------------------------------------------------------

-- A labeled strip OUTSIDE the anchor, on the side the auras do not grow into: a dark fill with a 1px
-- gold edge, a gold label, and inside its far end the media catalog's close mark (an X that disables
-- the container, batch 8 CX-3) immediately left of its help mark. Outside, because
-- the anchor is exactly one element in size and the first element sits on it: a handle covering the
-- anchor covered the first bar or icon. Nothing moves to make room for it — the anchor, the engine
-- (which may never be re-anchored once it holds groups) and the preview stay where they are.
-- The strip is LibKa0s-Widgets-1.0's (libs/LibKa0s/WidgetsDragHandle.lua, minor 4): the fill, the
-- edge, the label, the help and close marks with their own art fallbacks, the tooltips, the drag
-- scripts and the width arithmetic are the library's; what the X DOES (disableContainer) is ours. ConsumableMaster drew the same strip
-- over its macro bar, which is why the widget exists. Resolved at file load like every other library
-- seam here; absent, Anchors.BuildHandle answers nil and a container simply has no handle, which
-- Anchors.UpdateHandle and Container:Park already tolerate.
local KW   = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
local DRAG = KW and KW.DRAG_HANDLE

-- The strip's height, the gap it leaves and what it keeps clear each side of its label are the
-- widget's numbers (`lib.DRAG_HANDLE`), read through DRAG rather than copied back here: a copy is a
-- second set to keep in step. The strip's level is OURS, because nothing in the widget knows what an
-- aura engine stacks above its anchor: the HANDLE band of the layers table (core/Constants.lua),
-- over every element and every other piece of chrome the container shows.
local LEVEL = C.LAYERS.LEVEL

-- The strip's height and gap as the name label (batch 8 NL-2) reads them: the label takes the strip's
-- spot and is as tall as the strip, and it still draws on a build without the widget, so the widget's
-- own figures stand in when it is missing.
local STRIP_H   = DRAG and DRAG.HEIGHT or 18
local STRIP_GAP = DRAG and DRAG.GAP or 2
-- One furniture row along a chain, the strip's or the label's (furnitureRoom below): what a caller
-- with no container yet sizes an unlocked chain by (defaults/Presets.lua, the call-out block).
Anchors.STRIP_ROW = STRIP_H + STRIP_GAP

-- The strip's own edge as the widget paints it once, at build (LibKa0s-Widgets' dhBuildChrome calls
-- the painter we hand it, `edge = NS.Style.DrawEdge` in BuildHandle, with the owner's `handle.edge`,
-- Ka0s Default's 1px of gold at 0.6 alpha). The widget repaints its own fill, label and marks on a
-- skin switch but never a host painter's edge (DragHandle minor 6), so this addon redraws it there
-- (Anchors.Reskin), and so does the one other painter of that edge: the drag's mark
-- (modules/Anchors_Snap.lua), which repaints the target's strip in its own color and must give back
-- exactly this when it leaves (the owner-feedback addendum's A6). Read from the skin at each paint.
local STRIP_EDGE_SIZE = 1

--- Paint `strip`'s own edge as the widget drew it: STRIP_EDGE_SIZE px in the skin's `handle.edge`.
function Anchors.PaintStripEdge(strip)
    local r, g, b, a = NS.Skin.Color("handle.edge")
    NS.Style.DrawEdge(strip, STRIP_EDGE_SIZE, r, g, b, a)
end

--- A tooltip line `{ text, r, g, b }` (the widget's entry shape) whose color is the skin's token
--- `token`, read on every hover, so a skin switch shows through without rebuilding the spec.
local function tokenLine(text, token)
    return setmetatable({ text }, { __index = function(_, i)
        if i == 2 or i == 3 or i == 4 then return (select(i - 1, NS.Skin.Color(token))) end
    end })
end

--- Right-click (the strip or its "?"): the Containers page, with THIS container selected in its band
--- (feedback #9). Under combat lockdown the open is refused with options-ui-§2's gray line, and the
--- selection is left where it was: a refused click moves nothing. NS.OpenOptionsPage is the one
--- panel-open seam that carries the refusal; the panels are redrawn first, so a Containers page built
--- earlier shows the new subject when it opens.
local function openSettings(container)
    if not InCombatLockdown() then
        if NS.State then NS.State.SetActiveContainer(container.id) end
        if NS.RefreshOptionsPanel then NS.RefreshOptionsPanel() end
    end
    if NS.OpenOptionsPage then NS.OpenOptionsPage("containers") end
end

--- The join the strip's tooltip names (SEP-2) for a container placed on another container: the
--- parent's point it joins (AttachPoints), and the parent's name. Nil for any other
--- placement (a frame, or a target it could not use), which keeps the general attached line.
--- @return string|nil
function Anchors.JoinText(container, cfg)
    if container.placedAs ~= "container" or cfg.attach.mode ~= "container" then return nil end
    local parent = NS.Database.FindContainer(tonumber(cfg.attach.container))
    if not parent then return nil end
    local _, rel = Anchors.AttachPoints(cfg)
    -- The location is built from the Layout tab's own group constant (AUR-L28, settings/Layout.lua's
    -- NS.LayoutTabs), so a tab rename carries this tooltip with it.
    local tabs = NS.LayoutTabs
    if not tabs then return nil end
    return NS.L["Joined to the %s of '%s'. Change the anchor points on %s."]:format(NS.L[C.POINT_LABELS[rel]],
        tostring(parent.name or ""), tabs.section .. " > " .. tabs.position)
end

--- The tooltip descriptor the strip and its help mark share: the container's name, how to use the
--- handle, and — for an attached container only — where its offsets are set.
---
--- THE LINES ARE FUNCTIONS because the widget calls them on EVERY hover rather than capturing them
--- when the handle is built: a renamed container and a container that has just been attached or
--- detached both show through without rebuilding anything. The title and the how-to line take their
--- bands' colors, which the widget reads from this owner's skin on each hover (`gtip.title` and
--- `gtip.value`, LibKa0s WidgetsDragHandle minor 7). The attached line is the one with a color of its
--- own, through the `{ entry, r, g, b }` shape (tokenLine): `gtip.title`, gold inside the white body
--- band under Ka0s Default (skinning-§7: the lines an addon writes take the skin).
---
--- PLACED BY THE LIBRARY, CENTERED ABOVE THE STRIP (LibKa0s v1.107.0, WidgetsDragHandleTip minor 2;
--- the owner's ruling of 2026-11-19, AF-STRIP-AM), owned by UIParent and pinned to UIParent by
--- absolute points, never by or to the hovered frame. The anchor inherits
--- DisableUntrustedLayoutScriptsTemplate (modules/Container.lua), and that restriction reaches every
--- frame anchored under it: the strip and the marks. GameTooltip does not inherit the template, so the
--- client refuses SetOwner on either ("Anchoring disallowed as dependent object would inherit
--- forbidden aspects: UntrustedLayoutScriptExecution"). This addon passes no placement of its own:
--- its beside-the-strip `tooltipPlace` hook (the Anchors_Tooltip file, AD-92-AM) was deleted in
--- AF-STRIP-AM, since the library no longer reads one.
local function tooltipSpec(container)
    -- How to use the strip (issue #22): on the screen, drag it, or drop it on another container to
    -- attach it there; attached to another container, by that parent's name, drag it away until the
    -- marks turn red to detach it (sooner, it snaps back: the addendum's A4 leeway) or onto another
    -- to attach it there; Shift places it without attaching either way. Attached
    -- to a named frame, by the frame's name (or, before one is set, by saying so), why a drag does
    -- nothing (beginDrag; the owner, 2026-09-26). A container-attached one whose parent is gone reads
    -- as a screen one: a drop attaches or detaches it all the same.
    local function howTo()
        local cfg = container:Cfg()
        local at = cfg and cfg.attach
        if at and at.mode == "frame" then
            if not (at.frame and at.frame ~= "") then
                return NS.L["Set to a named frame, so it cannot be dragged. Right-click for settings."]
            end
            return NS.L["Anchored to '%s', so it cannot be dragged. Right-click for settings."]:format(tostring(at.frame))
        end
        local parent = at and at.mode == "container" and NS.Database.FindContainer(tonumber(at.container))
        if parent and parent.name and parent.name ~= "" then
            return NS.L["Attached to '%s'. Drag it away and let go once the marks turn red to detach it; let go sooner and it snaps back. Drop it on another container to attach it there; hold Shift to drop it without attaching. Right-click for settings."]:format(tostring(parent.name))
        end
        return NS.L["Drag to move. Drop it on another container to attach it there; hold Shift to place it without attaching. Right-click for settings."]
    end
    local function attached()
        local cfg = container:Cfg()
        if not (cfg and cfg.attach and cfg.attach.mode ~= "screen") then return nil end
        return Anchors.JoinText(container, cfg) or NS.L["Attached — set its offsets in the Layout section."]
    end
    return {
        title = function()
            local cfg = container:Cfg()
            return cfg and cfg.name or NS.L["Container"]
        end,
        body = {
            howTo,
            tokenLine(attached, "gtip.title"),
        },
    }
end

--- The close mark's left click (batch 8 CX-3): disable THIS container through the one write seam,
--- with no confirmation, and say in chat which one and how to bring it back. The row's `visibility`
--- effect does the rest exactly as the Enabled checkbox does: the visibility pass hides the preview,
--- the outline and this strip and re-places its followers, and none of that touches the protected
--- anchor, so it is combat-legal. A refused write prints its reason and nothing else.
local function disableContainer(container)
    local cfg = container:Cfg()
    local name = cfg and cfg.name or NS.L["Container"]
    local ok, err = NS.SetByPath("container.enabled", false, container.id)
    if not ok then
        if err then NS.Print(err) end
        return
    end
    NS.Printf(NS.L["%s disabled. Turn Enable this container back on for it on the Containers page to bring it back."], name)
end

--- The close mark's own tooltip: the container's name (a function, read on every hover, so a rename
--- shows through), what the click does and how to bring the container back. Placed above the strip
--- like the strip's (see tooltipSpec).
local function closeTooltipSpec(container)
    return {
        title = function()
            local cfg = container:Cfg()
            return cfg and cfg.name or NS.L["Container"]
        end,
        body = {
            NS.L["Click to disable this container. Its settings are kept; turn Enable this container back on for it on the Containers page to bring it back."],
        },
    }
end

--- The settings mark's tooltip (AD-86-AM, LibKa0s#86): the container's name, read on every hover so
--- a rename follows, and what the click opens. Without it the mark would show the strip's own
--- tooltip, whose body is the drag hint.
local function settingsTooltipSpec(container)
    return {
        title = function()
            local cfg = container:Cfg()
            return cfg and cfg.name or NS.L["Container"]
        end,
        body = {
            NS.L["Click to open this container's settings on the Containers page."],
        },
    }
end

--- The widget's canDrag, asked at every OnDragStart immediately before it calls StartMoving
--- (libs/LibKa0s/WidgetsDragHandle.lua, dhSetDragScripts), so it both answers the gate and, on a yes,
--- begins the drag (issue #22, D9). A screen container drags as it always has; a container-attached
--- one drags too, to be dropped onto another container or away from its parent
--- (modules/Anchors_Snap.lua: Snap.BeginDrag lifts its anchor onto UIParent first, so the move never
--- starts from its parent's geometry). A frame-attached one does not: it follows its frame, and its
--- offsets are set in the Layout section. Never mid-combat: the anchor parents an aura engine.
local function beginDrag(container)
    local cfg = container:Cfg()
    local mode = cfg and cfg.attach and cfg.attach.mode
    if not (mode == "screen" or mode == "container") or InCombatLockdown() then return false end
    Anchors.Snap.BeginDrag(container)
    return true
end

--- The handle's label, in its three parts: the container's name, a warm gray
--- (the owner token `am.attachedName`) while it is attached to another container or a named frame, the sign that
--- it is attached and follows that (the owner, 2026-09-26; since issue #22 a container-attached one
--- drags too, so the gray says "attached", not "cannot be dragged"); and while test
--- mode is on an orange TEST tag after it (feedback #8; `sem.warn`, decision D5), so the placeholders on screen read as
--- placeholders. Apart, so a strip too narrow for the whole shortens the name alone (stripLabel).
--- @return string open, string name, string close, string tag  open and close wrap the name's color
local function handleParts(cfg)
    local name = cfg.name or ""
    local open, close, tag = "", "", ""
    local mode = cfg.attach and cfg.attach.mode
    if mode == "container" or mode == "frame" then
        open, close = NS.SkinEscape("am.attachedName"), "|r"
    end
    if NS.State and NS.State.testMode then
        tag = "  " .. NS.Preview.TestTag()
    end
    return open, name, close, tag
end

--- The handle's whole label. It sits ABOVE BuildHandle because the strip is born with its text —
--- `label` is the widget's one required string.
local function handleText(cfg)
    if not cfg then return "" end
    local open, name, close, tag = handleParts(cfg)
    return open .. name .. close .. tag
end

--- The growth the unlock anchor reads on every placement (the place spec's `grow`, PS-AM): "UP" for
--- a container whose auras grow up, which puts the strip under its block, else "DOWN", on top. The
--- effective growth: an attached container's auras grow the way its parent's do (L-6).
local function stripGrow(container)
    local cfg = container:Cfg()
    local _, growV = NS.Container.Growth(cfg and Anchors.EffectiveLayout(cfg) or {})
    return (growV == "up") and "UP" or "DOWN"
end

--- Whether the library can place the strip (`spec.place`, WidgetsDragHandle minor 18 with
--- WidgetsDragPlace minor 1, LibKa0s#120) at the width this addon states (`place.width`,
--- WidgetsDragPlace minor 3, LibKa0s#131). The vendored copy has both; an older copy that won
--- LibStub would ignore the width and size a strip on secret geometry from a secret read, so the
--- container then has no handle, as without the library.
local function canPlaceStrip()
    return KW and type(KW.DragHandle) == "function" and type(KW.MODULES) == "table"
        and (tonumber(KW.MODULES.WidgetsDragPlace) or 0) >= 3 or false
end

--- Build the handle a player drags a container by: LibKa0s-Widgets-1.0's strip, wearing this
--- addon's strings, art and callbacks. Shown only while unlocked; it sits outside the anchor, so no
--- element is covered and nothing moves to make room. THE LIBRARY PLACES AND SIZES IT (PS-AM, the
--- unlock anchor of LibKa0s#120, `spec.place`): centered on the edge of its extent (placeExtent:
--- the block's span, pushed out past a shown name label) that the auras grow away from, GAP out, as
--- wide as max(the span, its own Measure()), flipped to the other side with its test strip when the
--- stack would leave the screen. No `onDrop` and no `snap`: a drop stays this addon's (Snap.Drop
--- attaches to nine container points, the library snaps only to an extent's four sides), so the
--- saved position is written where it always was. A placement fires no script, so every move path
--- here calls `handle:Place()` (Anchors.UpdateHandle, Refit and PlaceStrips). The one exception to
--- "nothing moves" is the screen edge: while the handle shows, the anchor's clamp rect takes the
--- strip in (clampToHandle), so a container flush with the edge on the handle's side is pushed in by
--- the strip while unlocked and returns when locked. Its stored position does not change.
---
--- THE WIDGET BUILDS A PLAIN BUTTON, never a BackdropTemplate, and paints its edge with the painter
--- we hand it: under an anchor attached to another frame or container the strip's size can read
--- secret, and the Backdrop does arithmetic on that size on every SetBackdrop and every resize
--- (docs/midnight-quirks.md, "A backdrop on an engine button reads a secret size"). `number` hands it
--- NS.Secrets.NumberOr for the same reason, so a measured width that reads secret falls back to the
--- element instead of raising. The widget hides the strip at birth, exactly as this file did.
---
--- THE LEVEL IS OURS: the widget sets it at birth from `level` (the HANDLE band over the anchor,
--- DragHandle minor 5), before it builds the marks, so they are born at the strip's level + 1, and
--- placeHandle re-sets it wherever the strip is placed. The strip ignores the anchor's alpha
--- (`ignoreParentAlpha`, AUR-Z12, frame-layering-§2): a container faded by its layout opacity and
--- Master opacity must still show the strip a player drags it by.
--- @return table|nil  nil without LibKa0s-Widgets-1.0, and in a client that cannot make the frame
function Anchors.BuildHandle(container)
    if not canPlaceStrip() then return nil end
    local anchor = container.anchor
    local handle = KW.DragHandle(anchor, {
        -- The skin owner, the folder name (skinning-§1, DragHandle minor 6): the strip's fill, label
        -- and marks read this addon's skin. The edge stays the host painter's (`edge` below).
        owner        = NS.name,
        label        = handleText(container:Cfg()),
        moveFrame    = anchor,
        helpIcon     = NS.Icon and NS.Icon("ph:question") or nil,
        closeIcon    = NS.Icon and NS.Icon("close") or nil,
        onClose      = function() disableContainer(container) end,
        closeTooltip = closeTooltipSpec(container),
        -- The settings mark (DragHandle minor 14, LibKa0s#86, standalone-windows *Title-bar
        -- controls*): left of the X, opening the Containers page on THIS container, the right
        -- click's page, rather than the panel's last page through the launcher's opener. It is also
        -- the right click's action on the strip and every mark: with no `onRightClick` the widget runs
        -- `settings` (DragHandle minor 17, standalone-windows *A right-click opens what the gear opens*).
        settings     = function() openSettings(container) end,
        settingsIcon = NS.Icon and NS.Icon("settings") or nil,
        settingsTooltip = settingsTooltipSpec(container),
        canDrag      = function() return beginDrag(container) end,
        onDragStop   = function() Anchors.Snap.Drop(container) end,
        tooltip      = tooltipSpec(container),
        edge         = NS.Style.DrawEdge,
        number       = NS.Secrets.NumberOr,
        level        = LEVEL.HANDLE,
        ignoreParentAlpha = true,
        -- The capped strip is sized here, not by the widget's own re-fit (DragHandle minor 8, D-12):
        -- after every repaint of its skin the widget calls this instead (Anchors.Refit, below).
        onRefit      = function() Anchors.Refit(container) end,
        -- The unlock anchor (PS-AM): the extent is read on every placement, so the frame
        -- placeExtent makes on the first one is what the strip sits on; no onDrop, no snap. The
        -- width is the span placeExtent set from configuration (LibKa0s#131), never an engine read.
        place        = {
            extent = function() return container.stripExtent end,
            grow   = function() return stripGrow(container) end,
            width  = function() return container.stripExtent and container.stripExtent.span end,
        },
    })
    if not handle then return nil end
    return handle
end

--- A frame's level, READ GUARDED (feedback E): an anchor attached to an engine container, or to a
--- frame anchored to one, can answer its level secret (FrameLevel is a secret aspect), and
--- arithmetic on a secret raises. An unreadable level is the one Container:Apply set from the stored
--- `layout.level`.
local function levelOf(frame, cfg)
    local stored = tonumber(cfg and cfg.layout and cfg.layout.level) or D.layout.level
    return NS.Secrets.NumberOr(frame:GetFrameLevel(), stored)
end

--- Put the strip on the side the auras do not grow into: above the anchor when they grow down,
--- below when they grow up, its edge lined up with the edge they start from so it runs along the
--- first line. As wide as one element, its name shortened to fit (stripLabel, batch 11 T11), or its
--- natural width on an element too narrow for the marks and a readable label. The
--- growth is the effective one: an attached container's auras grow the way its parent's do (L-6).
--- A container attached to another puts it there too, in its own column (batch 10 F1): its seam
--- makes the room (seamRoom).
--- The strip's frame level, set wherever it is placed, since the first apply sets its anchor's level
--- after BuildHandle ran: the HANDLE band above its anchor. A container attached to another also clears
--- that one's placeholders (L-4), which its strip can still meet where the two blocks sit side by
--- side; every placeholder, inner frames included, stacks under that container's own strip,
--- the HANDLE band above its anchor, so the child's strip goes HOP over that.
--- Levels order frames within one strata only: a target in a higher strata still draws on top.
--- Every level is read through levelOf (feedback E).
local function handleLevel(container, cfg)
    local level = levelOf(container.anchor, cfg) + LEVEL.HANDLE
    local at = cfg.attach
    local target = at and at.mode == "container" and targetContainer(container, at)
    if target then
        level = math.max(level, levelOf(target.anchor, target:Cfg()) + LEVEL.HANDLE + LEVEL.HOP)
    end
    return level
end

-- ---------------------------------------------------------------------------
-- The strip and the label in each container's own column (batch 10 F1-F5)
-- ---------------------------------------------------------------------------
-- Every container's strip and name label sit on its BEFORE side, the side its auras start from
-- (above its block growing down, below it growing up), in one order: the strip outermost, then the
-- label, then the block. A root, an after follower and a side follower alike, so a chain reads
-- strip, block, strip, block down one column (the owner's mockup). This replaces batch 9's SEP-3,
-- which put an after follower's strip beside the column, behind or ahead of its first element or
-- inside its top band. An after follower makes the room itself: its seam is moved on along the chain
-- by its own furniture (seamRoom, F2). A side follower's parent sits beside it, so it needs no
-- spread, but it is moved on past its parent's label while it shows and its strip while that runs
-- over its column (sideRoom, F4).

--- The side container `cfg` sits on in its chain, with no allocation: nil for a container that
--- follows none, "free" for a pair that is none of the nine (G5), else its token's side.
local function ownSide(cfg)
    if not (cfg and Anchors.FlowRoot(cfg)) then return nil end
    local edge = Anchors.AttachEdge(cfg)
    return edge and EDGE_PARTS[edge][1] or "free"
end

--- The room, in container `c`'s own units, that its strip and label take on its before side: one
--- strip row (the strip's height and its gap) for the strip while it shows, one for the label while
--- it shows. The test-mode strip takes none (SS-3: test mode moves no follower; see
--- Anchors.CarriesTestStrip). The strip and the label are frames under its anchor, in its scale, so no conversion.
furnitureRoom = function(c)
    local rows = ((DRAG and c.stripShown) and 1 or 0) + (c.labelShown and 1 or 0)
    return rows * (STRIP_H + STRIP_GAP)
end

--- The room, in screen units before the Master scale, that an ahead follower of `target` clears
--- (F4): `target`'s label row while its label shows, locked or not, since the label does not wrap and
--- a name longer than the element runs on over the column beside it (its width is not read: the
--- label can sit on secret geometry); and its strip row while that strip shows and runs past its
--- element (the width the last placement measured, `stripOverhang`). 0 with neither.
sideRoom = function(target)
    local strip = DRAG and target.stripShown and (target.stripOverhang or 0) > 0
    local rows = (strip and 1 or 0) + (target.labelShown and 1 or 0)
    if rows == 0 then return 0 end
    local cfg = target.Cfg and target:Cfg()
    if not cfg then return 0 end
    return rows * (STRIP_H + STRIP_GAP) * ownScale(cfg)
end

-- modules/Anchors_Attach.lua's seamRoom reads both at call time.
AA.furnitureRoom, AA.sideRoom = furnitureRoom, sideRoom

--- Where the name label sits (NL-2), and the corner the strip's extent starts from (placeExtent):
--- out past V0, the edge the auras start from (TOP growing down), one strip gap from the block, lined
--- up with H0, the side their lines start from (LEFT growing right). A behind follower's is lined up
--- with H1 instead, the edge that faces its parent.
--- @return string point, string relativePoint, number x, number y, string growH, string growV
function Anchors.StripPoints(cfg)
    local growH, growV = NS.Container.Growth(Anchors.EffectiveLayout(cfg) or {})
    local V0, V1 = "TOP", "BOTTOM"
    if growV ~= "down" then V0, V1 = "BOTTOM", "TOP" end
    local H0, H1 = "LEFT", "RIGHT"
    if growH == "left" then H0, H1 = "RIGHT", "LEFT" end
    local h = (ownSide(cfg) == "behind") and H1 or H0
    return V1 .. h, V0 .. h, 0, (growV == "down") and STRIP_GAP or -STRIP_GAP, growH, growV
end

--- How far the strip's extent reaches out past V0 to clear a shown name label (D6, NL-3, F3): the
--- label's height and the gap, so the order reads strip, label, block.
local function labelRow(container)
    return container.labelShown and (STRIP_H + STRIP_GAP) or 0
end

local LABEL_JUSTIFY = { LEFT = true, CENTER = true, RIGHT = true }

--- The name label's justify in effect (B9 LJ-1, E7), inside its own block's width: the player's
--- pick, or with none (AUTO, nil or anything unknown) the style's own. Bars and Text center it.
--- Icons justify it toward the element it names: LEFT, RIGHT when the auras grow left, mirrored for
--- a behind follower, whose label lines up with the edge that faces its parent. The Label tab's
--- Justify row shows this.
--- @return string "LEFT"|"CENTER"|"RIGHT"
function Anchors.LabelJustify(cfg)
    if not cfg then return "CENTER" end
    local pick = cfg.label and cfg.label.justifyH
    if LABEL_JUSTIFY[pick] then return pick end
    if NS.Style.StyleKey(cfg) ~= "icons" then return "CENTER" end
    local growH = NS.Container.Growth(Anchors.EffectiveLayout(cfg) or {})
    local mirror = ownSide(cfg) == "behind"
    return ((growH == "left") ~= mirror) and "RIGHT" or "LEFT"
end

--- How far the label's text sits in from its host's edge, by justify: none when centered.
local LABEL_INSET = { LEFT = 4, CENTER = 0, RIGHT = -4 }

--- Place a container's name label on its block's before side, nudged by its X/Y (NL-2, F3): one
--- element wide and one strip tall, its text on one line, justified per Anchors.LabelJustify. Layout
--- work, so run from Container:Apply (kept out of lockdown) and once on a first show
--- (Container:ApplyLabelShown).
function Anchors.PlaceLabel(container, cfg)
    local host, fs = container.label, container.labelText
    if not (host and fs and cfg) then return end
    local lc = cfg.label or D.label
    -- The LABEL band (AUR-Z04): over the block a nudged label may overlap, under the outline, the
    -- marker and the strip.
    host:SetFrameLevel(levelOf(container.anchor, cfg) + LEVEL.LABEL)
    local point, rel, x, y = Anchors.StripPoints(cfg)
    host:ClearAllPoints()
    host:SetPoint(point, container.anchor, rel, x + (tonumber(lc.x) or 0), y + (tonumber(lc.y) or 0))
    host:SetSize(NS.Style.ElementSize(cfg), STRIP_H)
    local side = Anchors.LabelJustify(cfg)
    fs:ClearAllPoints()
    fs:SetPoint(side, host, side, LABEL_INSET[side], 0)
    fs:SetJustifyH(side)
    fs:SetWordWrap(false)
    host.placed = true
end

-- ---------------------------------------------------------------------------
-- The strip is never wider than its container (batch 11 T11)
-- ---------------------------------------------------------------------------
-- The widget's own width is its natural one (the label, the pads and the marks: Measure) floored at
-- a minimum, so a long name, or a name and the TEST tag, ran the strip past the bars it sits on (the
-- owner, 2026-09-26: about 15 px on three of five containers of one bar width). The strip is now the
-- element's width, and a label that does not fit between the marks is shortened here, the name only,
-- with STRIP_ELLIPSIS, so the TEST tag stays whole after it; the widget bounds its label between
-- its reserves with word wrap off, so what we hand it draws on one line inside the strip. The one
-- exception is an element too narrow for both reserves and MIN_STRIP_LABEL of name: a one-icon
-- container keeps the natural width, as before, so its name still reads. Measuring goes through the
-- widget's public SetLabel and Measure (a detached string, never the label, which can sit on secret
-- geometry) and runs only when the name or the width changes, so a visibility pass allocates nothing.

local MIN_STRIP_LABEL = 40   -- px of label the capped strip keeps readable
local STRIP_ELLIPSIS  = "..."

--- True when the strip is capped at element width `w`: it holds both reserves and a readable label.
local function stripCapped(handle, w)
    return w >= handle:Reserve() * 2 + MIN_STRIP_LABEL
end

--- The width `text` draws in the strip's label face (0 when it cannot be measured).
local function labelWidth(handle, text)
    handle:SetLabel(text)
    return handle:Measure() - handle:Reserve() * 2
end

--- The largest byte count no greater than `n` that ends `s` on a whole UTF-8 character.
local function charEnd(s, n)
    while n > 0 do
        local b = s:byte(n + 1)
        if not b or b < 0x80 or b >= 0xC0 then return n end
        n = n - 1
    end
    return 0
end

--- The label with the name cut to the longest start that fits `avail` with the ellipsis and the tag
--- (a binary search over the name's bytes, snapped to whole characters). None fitting leaves the
--- ellipsis alone before the tag; the widget's bound still keeps it inside the strip.
local function shortened(handle, cfg, avail)
    local open, name, close, tag = handleParts(cfg)
    local function compose(n)
        local head = name:sub(1, charEnd(name, n)):gsub("%s+$", "")
        return open .. head .. STRIP_ELLIPSIS .. close .. tag
    end
    local lo, hi = 0, #name - 1
    while lo < hi do
        local mid = math.floor((lo + hi + 1) / 2)
        if labelWidth(handle, compose(mid)) <= avail then lo = mid else hi = mid - 1 end
    end
    return compose(lo)
end

--- The face the strip's label draws in, as one string (file, size, flags): what a measure measures
--- in, so the shortened label is cached per face too. A skin switch, Ignore fonts or the Font
--- outline moves it under an unchanged name and room (LibKa0s v1.82.0, D-12). Our own font string,
--- never secret; "" when it cannot say.
local function stripFace(handle)
    local label = handle.label
    if not (label and label.GetFont) then return "" end
    local path, size, flags = label:GetFont()
    return tostring(path) .. "|" .. tostring(size) .. "|" .. tostring(flags)
end

--- The scale the strip draws at, which its measure follows (DragHandle minor 10, LibKa0s#68): a
--- layout or Master scale change moves it under an unchanged name, room and face. It can read secret
--- under an anchor attached to an engine frame, and every such read is the one fallback key.
local function stripScale(handle)
    if not handle.GetEffectiveScale then return 1 end
    return NS.Secrets.NumberOr(handle:GetEffectiveScale(), 1)
end

--- The text the strip draws: the whole label on a natural-width strip or when it fits, else the
--- name shortened (shortened). Cached on the container by the whole label, the room it has, the
--- face it draws in and its scale, so an unchanged pass measures nothing. Config math and the
--- widget's own measure only: safe in combat.
local function stripLabel(container, handle, cfg)
    local full = handleText(cfg)
    if not (handle.Reserve and cfg) then return full end
    local w = stripSpan(container, cfg)
    if not stripCapped(handle, w) then return full end
    local avail = w - handle:Reserve() * 2
    local face, scale = stripFace(handle), stripScale(handle)
    if container.stripFull == full and container.stripAvail == avail and container.stripFace == face
        and container.stripScale == scale then
        return container.stripText
    end
    local text, need = full, labelWidth(handle, full)
    if need > avail then
        text = shortened(handle, cfg, avail)
        need = labelWidth(handle, text)
    end
    container.stripFull, container.stripAvail, container.stripFace = full, avail, face
    container.stripScale, container.stripText = scale, text
    -- What the strip measures with this text (PS-AM): the library sizes it to max(span, this), so
    -- even the ellipsis not fitting shows as an overhang (placeHandle) without a measure per pass.
    container.stripNeed = need + handle:Reserve() * 2
    return text
end

--- The block the strip sits on, while it previews: its placeholder block (Preview.Extent), else nil.
--- A container waiting for the stepped fill (Preview.IsQueued) counts as previewing: its extent is
--- placed when it is queued and the dress later places it the same, so its strips measure the block
--- in the pass and need no second placement (PL-R-AuraMaster review).
local function previewBlock(container)
    local shown = container.previewShown or (NS.Preview and NS.Preview.IsQueued(container))
    return shown and container.previewExtent or nil
end

--- How wide the strip's block is across (config math, never secret): the placeholder block while it
--- previews (Preview.Extent's `width`, the whole visible block the place spec asks for), else
--- Anchors.RowSpan (one element, or a whole row of a set count, so an icon row's strip spans its row
--- as a bar's spans its bar).
stripSpan = function(container, cfg)
    local block = previewBlock(container)
    return block and tonumber(block.width) or Anchors.RowSpan(cfg)
end

--- Place `container`'s strip extent, the frame the library centers the strip on and sizes it to
--- (PS-AM, the place spec's `extent`), made on the first call. Our own plain frame under the anchor,
--- holding nothing, so placing it moves no follower. Across, the block's span: the placeholder block
--- while it previews (from its left edge, its own width), else Anchors.RowSpan from the corner
--- Anchors.StripPoints lines up with (H0, or H1 for a behind follower). Along the growth it starts at the block's V0 edge pushed out past a
--- shown name label (labelRow) and reaches the block's far edge, so the strip sits GAP past the label
--- (strip, label, block, as before) and a flipped strip sits GAP past the block's far edge.
---
--- ITS WIDTH IS CONFIGURATION, NEVER READ BACK (PS-AM review, LibKa0s#131). Under an anchor on
--- secret geometry (attached to another container's engine frame, or to a frame whose rect reads
--- secret) every frame of ours reads secret too (docs/midnight-quirks.md), so a width read from the
--- engine would leave the strip at its label's natural width and the test strip at none. The span
--- set here (`ext.span`) reaches the library as the place spec's `width` (BuildHandle): it floors the
--- strip's ApplyWidth at it, and sizes the docked test strip to the width it gave the strip. The quirk
--- doc's rule, compute layout from configuration and never read geometry back; the library re-reads
--- the width on every show and hide.
--- @return number span, number far  the span across, and how far the block reaches past the
---                                  anchor's V1 edge (the placeholders beyond the first row)
local function placeExtent(container, cfg)
    local ext = container.stripExtent
    if not ext then
        ext = CreateFrame("Frame", nil, container.anchor)
        container.stripExtent = ext
    end
    local _, rel, _, _, _, growV = Anchors.StripPoints(cfg)
    local v0 = (growV == "down") and "TOP" or "BOTTOM"
    local row = labelRow(container)
    local out = (growV == "down") and row or -row
    local _, eh = NS.Style.ElementSize(cfg)
    local block, span = previewBlock(container), stripSpan(container, cfg)
    local blockH = block and tonumber(block.height) or eh
    ext:ClearAllPoints()
    if block then
        ext:SetPoint(v0 .. "LEFT", block, v0 .. "LEFT", 0, out)
    else
        ext:SetPoint(rel, container.anchor, rel, 0, out)
    end
    ext:SetSize(span, blockH + row)
    ext.span = span
    ext.placed = true
    return span, math.max(0, blockH - eh)
end

--- Place the strip through the library (`handle:Place()`, PS-AM) on its extent, at the HANDLE level.
--- Records how far it runs past its block across (`stripOverhang`: 0 when capped, the label shortened
--- to the span, unless not even the ellipsis fits), centered, so half of it on each side, which an
--- ahead follower clears (sideRoom) and the clamp takes in.
--- @return number, number  the overhang, and how far the block reaches past the anchor's V1 edge
local function placeHandle(container, cfg)
    local handle = container.handle
    handle:SetFrameLevel(handleLevel(container, cfg))
    local span, far = placeExtent(container, cfg)
    handle:Place()
    handle.placed = true
    local overhang
    if handle.Reserve and stripCapped(handle, span) then
        overhang = math.max(0, (container.stripNeed or span) - span)
    else
        overhang = math.max(0, NS.Secrets.NumberOr(handle:Measure(), span) - span)
    end
    container.stripOverhang = overhang
    return overhang, far
end

--- Set the anchor's clamp insets only when they change. This runs on every visibility pass, and a
--- pass that moves nothing must cost nothing: no engine call, no allocation after the first set.
local function setClamp(container, l, r, t, b)
    local c = container.clampInsets
    if c and c[1] == l and c[2] == r and c[3] == t and c[4] == b then return end
    if not c then
        c = {}
        container.clampInsets = c
    end
    c[1], c[2], c[3], c[4] = l, r, t, b
    container.anchor:SetClampRectInsets(l, r, t, b)
end

--- The anchor is clamped to the screen; while its handle shows, the clamp rect reaches over the strip
--- too, so the handle cannot be dragged off-screen. Out of combat only (Anchors.UpdateHandle). The
--- strip is centered on its block, so it reaches half the overhang past each end, and out on the side
--- the library put it (`handle:Side()`, the flip included): past V0 by the strip, its gap and a shown
--- label's row, or, flipped, past the block's far edge (`far` beyond the anchor's V1) by the strip
--- and its gap.
local function clampToHandle(container, cfg, overhang, far)
    if not overhang then
        setClamp(container, 0, 0, 0, 0)
        return
    end
    local _, growV = NS.Container.Growth(Anchors.EffectiveLayout(cfg) or {})
    local before = (growV == "up") and "BOTTOM" or "TOP"
    local side = container.handle.Side and container.handle:Side() or before
    local reach = STRIP_H + STRIP_GAP + ((side == before) and labelRow(container) or (far or 0))
    local half = overhang / 2
    setClamp(container, -half, half, (side == "TOP") and reach or 0, (side == "BOTTOM") and -reach or 0)
end

--- Show or hide a container's handle, with its current name, re-placed each time it is shown: the
--- name sets its width and the layout's growth sets its side. Shown first, so the library's flip
--- counts it in the stack (its own OnShow places it too). Placing the strip and clamping the anchor
--- are layout work beside an aura engine's parent, so neither runs under lockdown: the handle keeps
--- its last placement and only shows or hides (the library anchors it again on a show or hide, never
--- re-measuring in combat), and the next visibility pass after combat catches both up. The one
--- exception is a handle never placed (first shown in combat): it has no extent and would sit on the
--- anchor, so it is placed once, being our own unprotected strip on our own frame, while the anchor's
--- clamp still waits for combat to end.
function Anchors.UpdateHandle(container, show)
    local handle = container.handle
    if not handle then return end
    local cfg = container:Cfg()
    show = (show and cfg) and true or false
    -- a hidden strip keeps the whole label and measures nothing (a locked pass allocates nothing)
    handle:SetLabel(show and stripLabel(container, handle, cfg) or handleText(cfg))
    container.stripShown = show   -- the room its own seam makes (furnitureRoom)
    handle:SetShown(show)
    if not InCombatLockdown() then
        if show then
            clampToHandle(container, cfg, placeHandle(container, cfg))
        else
            clampToHandle(container, cfg, nil)
        end
    elseif show and not handle.placed then
        placeHandle(container, cfg)
    end
end

--- The widget's re-fit for a strip this addon sizes (DragHandle minor 8's `spec.onRefit`, D-12),
--- called after every repaint of its skin, which can change the label's face under a width measured
--- in the old one. A shown strip drops its cached label, takes it again in the new face and, out of
--- combat, is re-placed through the library (capped at its span, or its natural width) with the
--- anchor's clamp. Under
--- lockdown only the label moves: placing is layout work beside an aura engine's parent, and the next
--- visibility pass after combat catches it up (UpdateHandle). A hidden strip, or one not yet built,
--- is left alone: UpdateHandle sizes it when it shows.
function Anchors.Refit(container)
    local handle = container and container.handle
    local cfg = handle and container.stripShown and container:Cfg()
    if not cfg then return end
    container.stripFull = nil
    handle:SetLabel(stripLabel(container, handle, cfg))
    if InCombatLockdown() then return end
    clampToHandle(container, cfg, placeHandle(container, cfg))
end

-- ---------------------------------------------------------------------------
-- The test-mode strip (AD-88-AM, LibKa0s#88)
-- ---------------------------------------------------------------------------
-- preview-mode's *Where the strip sits* (WowAddonStandards v2.110.0, a MUST from the re-vendor of
-- LibKa0s v1.103.0): while test mode fills a container with placeholder auras, the container carries
-- LibKa0s-Widgets-1.0's mode strip, the amber test flavor (this addon has no simulator, so never the
-- cyan). The LIBRARY places it, docked on the drag strip (`dock = "anchor"`, Widgets minor 31, PS-AM,
-- LibKa0s#120): beyond the strip on the same side, GAP apart and as wide as it, so outside the name
-- label and the block; while the strip is hidden (locked) in the strip's own slot; flipped with it
-- when the stack would leave the screen; taking the mouse, its right-click the strip's, only while
-- the strip shows. Nothing here anchors it. It is parented to the anchor, so it scales with the
-- container and hides with it; it ignores the anchor's alpha as the drag strip does, so a faded
-- container still reads as a test.
--
-- WHICH CONTAINERS. The strip takes the drag strip's slot, on the container's BEFORE side (above the
-- block growing down, below it growing up: Anchors.StripPoints). An after follower's before side is
-- its parent's seam, so it carries none, whichever way the chain grows, and the chain's strip sits on
-- its root: at the chain's top growing down, at its bottom growing up. Every other container (a root,
-- a side follower) carries one. The seam stays as it is locked (SS-3: test mode moves no follower),
-- so a strip on a seam would cover the neighbor's first row, the very thing D-14 removed. Before
-- AuraMaster#29 a chain growing up gave the strip to its top container, a rule from when the strip
-- always sat above the block (AD-88-AM), so once PS-AM docked it on the drag strip it drew below
-- that container, on the seam, under the next one's first row (the presets' side stacks grow up).
-- An after follower is part of its chain's display (preview-mode: each display the player positions
-- ON ITS OWN carries a strip), as KickCD's anchored cast bar is part of its grid's (KickCD
-- modules/SimStrip.lua).
--
-- DOCKED ONCE. The strip is docked on its container's drag strip the first time it shows and never
-- again, so a visibility pass allocates nothing. The library re-places the stack on the strip's own
-- show and hide and on the drag strip's; a pass that may have moved the display places it through
-- the drag strip (`handle:Place()`, Anchors.PlaceStrips), which places every strip docked on it. The
-- library's reads go through its guarded measure, so a block on secret geometry places the strip
-- unflipped and raises nothing (WidgetsDragPlace minor 1); its width there is the width the library
-- gave the drag strip, or the place spec's `width` (the span placeExtent set from configuration)
-- while the drag strip was never fitted (WidgetsDragPlace minor 3, LibKa0s#131), so a strip on secret
-- geometry never draws zero wide.
--
-- This reverses D-14's reading that a HUD display may go unmarked (WS-01): D-14 removed a TEST word
-- drawn OVER the placeholders, where it covered a bar's name (image-35); the docked strip sits
-- outside the block and covers nothing. The drag strip's TEST tag stays: it is lock chrome.
-- Built lazily, on the first test mode: a container never previewed holds no strip frame. Without
-- the library's docking there is no strip and no error.

--- Whether the library can build the strip and dock it on the drag strip (Widgets minor 31).
local function canDockStrip(container)
    return KW and type(KW.TestStrip) == "function" and type(KW.DockTestStrip) == "function"
        and container.handle ~= nil and type(container.handle.Place) == "function" or false
end

--- Build `container`'s strip, born hidden, or nil without the library's docking.
local function buildTestStrip(container)
    if not canDockStrip(container) then return nil end
    local strip = KW.TestStrip(container.anchor, {
        -- The skin owner (skinning-§1): the wash's legibility follows this addon's skin; the amber
        -- is the library's meaning color under every skin (skinning-§7).
        owner = NS.name,
        text  = NS.L["Test mode - /am test ends it."],
        icon  = NS.Icon and NS.Icon("info") or nil,
    })
    if strip and strip.SetIgnoreParentAlpha then strip:SetIgnoreParentAlpha(true) end
    return strip
end

-- THE BADGE WITHOUT THE LIBRARY (TS-2 of docs/test-sim/2026-12-09). Without LibKa0s-Widgets-1.0
-- there is no strip, yet `/am test` still runs through the slash stub and the placeholders draw.
-- preview-mode: in a load with no Widgets library a header word or a badge remains the marker
-- (anti-pattern #97). So a container that would carry the strip carries a small TEST in its place:
-- the strip's TEST tag (Preview.TestTag: plain where the skin has no color to give), on the preview
-- extent's top edge, outside the block, in the HANDLE band (frame-layering-§2), ignoring the anchor's
-- alpha and taking no mouse. With the library present it is never built, so a normal install has one
-- marker for the mode (anti-pattern #118).

--- Build `container`'s badge, born hidden.
local function buildTestBadge(container)
    local host = CreateFrame("Frame", nil, container.anchor)
    host:EnableMouse(false)
    if host.SetIgnoreParentAlpha then host:SetIgnoreParentAlpha(true) end
    host.text = host:CreateFontString(nil, "OVERLAY")
    host.text:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 0, 0)
    host:Hide()
    return host
end

--- Show `container`'s TEST badge while `on` (it previews, carries a strip and has none), placed on its
--- preview extent's before edge (the top growing down, the bottom growing up: where the strip would
--- sit, so never on a seam, AuraMaster#29), and hide it otherwise. Built on the first show.
function Anchors.UpdateTestBadge(container, on)
    local badge = container.testBadge
    if on and not badge then
        badge = buildTestBadge(container)
        container.testBadge = badge
    end
    if not badge then return end
    if on then
        local cfg, font = container:Cfg(), D.label.font
        NS.Style.ApplyFont(badge.text, font, font, false)
        badge.text:SetText(NS.Preview.TestTag())
        badge:SetFrameLevel(levelOf(container.anchor, cfg) + LEVEL.HANDLE)
        badge:ClearAllPoints()
        local _, growV = NS.Container.Growth(Anchors.EffectiveLayout(cfg) or {})
        if growV == "down" then
            badge:SetPoint("BOTTOMLEFT", container.previewExtent, "TOPLEFT", 0, STRIP_GAP)
        else
            badge:SetPoint("TOPLEFT", container.previewExtent, "BOTTOMLEFT", 0, -STRIP_GAP)
        end
        badge:SetSize(NS.Style.ElementSize(cfg), STRIP_H)
    end
    badge:SetShown(on)
end

--- Whether `container`, previewing, carries the test-mode strip: whether its before side is free,
--- that is, whether it is no after follower (WHICH CONTAINERS, above), whichever way it grows. Config
--- only, so it reads no geometry.
--- @return boolean
function Anchors.CarriesTestStrip(container)
    local cfg = container and container.Cfg and container:Cfg()
    if not cfg then return false end
    return ownSide(cfg) ~= "after"
end

--- Whether `container` shows its test-mode strip on this pass: `on`, a placeholder block to sit on,
--- and its before side free (no parent's seam there).
local function testStripWanted(container, on)
    return not not (on and container.previewExtent and Anchors.CarriesTestStrip(container))
end

--- Show `container`'s test-mode strip while `on` (it previews) and it carries one, docked on its
--- drag strip, and hide it otherwise. Run from Container:ApplyVisibility after the drag strip and the
--- label, which it stacks beyond. While the drag strip is hidden (locked) nothing else placed the
--- extent this pass, so the stack is placed here (Anchors.PlaceStrips).
function Anchors.UpdateTestStrip(container, on)
    on = testStripWanted(container, on)
    local strip = container.testStrip
    if on and not strip then
        strip = buildTestStrip(container)
        container.testStrip = strip
    end
    container.testStripShown = on and not not strip
    Anchors.UpdateTestBadge(container, on and not strip)
    if not strip then return end
    if on and not container.testStripDocked then
        container.testStripDocked = true
        KW.DockTestStrip(strip, { dock = "anchor", handle = container.handle })
    end
    strip:SetShown(on)
    if on and not container.stripShown then Anchors.PlaceStrips(container) end
end

--- Place `container`'s drag strip and every strip docked on it again (`handle:Place()`, PS-AM): after
--- the drop of a drag, and on a locked test-mode pass. A move fires no script, so without an `onDrop`
--- the library cannot see it; the side and the flip are read again here, and the clamp follows a
--- shown strip. Out of combat, as every placement here (the next pass after combat catches up), but
--- for a stack never placed, which is placed once on our own frames.
function Anchors.PlaceStrips(container)
    local handle = container and container.handle
    local cfg = handle and handle.Place and (container.stripShown or container.testStripShown) and container:Cfg()
    if not cfg then return end
    if InCombatLockdown() and handle.placed then return end
    if container.stripShown then
        local overhang, far = placeHandle(container, cfg)
        if not InCombatLockdown() then clampToHandle(container, cfg, overhang, far) end
        return
    end
    -- The hidden strip still sets the test strip's width (as wide as the handle): its label is the
    -- one it would show, shortened to the span, so a capped block's test strip spans the block.
    handle:SetLabel(stripLabel(container, handle, cfg))
    placeExtent(container, cfg)
    handle:Place()
    handle.placed = true
end

--- Hide `container`'s test-mode strip outright (Container:Park and Destroy).
function Anchors.HideTestStrip(container)
    if container.testStrip then container.testStrip:Hide() end
    container.testStripShown = false
end

--- Redraw what the widget leaves to this addon after a skin switch: each strip's own edge (the host
--- painter's, which the widget never repaints) and its label, whose attached-name gray and TEST tag
--- are markup read from the skin (handleParts). The label is the strip's cached text re-derived, a
--- config-and-measure pass that is combat-safe, as UpdateHandle's is; nothing is placed here.
function Anchors.Reskin()
    local CM = NS.ContainerManager
    for _, container in pairs(CM and CM.instances or {}) do
        local handle = container.handle
        local cfg = handle and container:Cfg()
        if cfg then
            Anchors.PaintStripEdge(handle)
            handle:SetLabel(container.stripShown and stripLabel(container, handle, cfg) or handleText(cfg))
        end
    end
end

NS.Skin.OnLooksChanged(function() Anchors.Reskin() end)
