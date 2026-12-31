local _, NS = ...

-- modules/ContainerManager.lua — the container registry and every live container instance.
--
-- THE REGISTRY WRITER (architecture-§5): create, delete, duplicate, restore; core/Database.lua's
-- NewContainerData minting the id. Only its load pass, Database.PrepareProfile, also writes it.
-- Renaming and copying between containers live here too, as settings writes through the seam
-- (settings/Schema.lua). This file is the only sender of CONTAINERS_CHANGED (architecture-§4).
--
-- APPLYING IS COALESCED AND DEFERRED. A settings change asks for its container to be re-applied
-- (RequestApply); the request is batched to the next frame, so a slider drag or a whole-profile reset
-- applies once. And an apply that would touch aura buttons while auras are secret — or rebuild frames
-- during combat lockdown — waits: FlushPending runs again on PLAYER_REGEN_ENABLED and on
-- ADDON_RESTRICTION_STATE_CHANGED (core/AuraMaster.lua), and the player is told once, naming the
-- cause: combat, or aura information being withheld (an encounter, a key or a match). Only the
-- player's own changes are announced: a request the addon makes for itself (a class-swap re-apply,
-- a learned timed spell, the startup build) waits the same way, silently.
--
-- NOT EVERY WRITE NEEDS AN APPLY. A row may declare `effect`: "visibility" rows (the master enable,
-- visibility, lock and alpha; a container's enable, its filter.zones, filter.unitFilter and filter.visibility) run the combat-legal visibility
-- pass at once; "none" rows (the Blizzard-frame toggles, a container's name) did it all in onChange, a
-- held toggle saying so via CM.NoteDeferred (same rule); "view" rows (filter.situations) switch the view at once.

NS.ContainerManager = NS.ContainerManager or {}
local CM = NS.ContainerManager

local Perf = NS.Perf
local L = NS.L

CM.instances = CM.instances or {}

local pending = {}        -- [id] = true
local pendingAll = false
local scheduled = false
local flushTimer = nil     -- the coalescing timer's handle, so a stand-down can cancel it
local userPending = false -- a pending request is the player's own, so a deferral of it is announced
local shownReason = nil   -- the cause the deferral notice last named: nil, "combat" or "secret"
-- The hold the [Apply] deferred line last traced (debug-logging-§9, quiet steady state): its secret
-- and lockdown reads and what was queued. Cleared when a flush may run, so the next hold traces again.
local heldSecret, heldLockdown, heldQueued = nil, nil, nil

local function print_(line)
    if NS.Print then NS.Print(line) end
end

--- How many containers exist.
function CM.Count()
    return #NS.Database.GetContainers()
end

--- The containers that are hidden, as `#id 'name' (why)`, for traceVisible: the list, how many live
--- containers there are, and the reason when every hidden one has the same. Nil while one waits for a
--- pass that is already on its way, which ends in traceVisible too.
local function hiddenList()
    local held = CM.MustDefer()
    local total, hidden, reason = 0, {}, nil
    for _, c in ipairs(NS.Database.GetContainers()) do
        local inst = CM.instances[c.id]
        local why = inst and inst:HiddenText()
        if inst then total = total + 1 end
        if why then
            if inst.parked and not held then return nil end
            hidden[#hidden + 1] = ("#%s '%s' (%s)"):format(c.id, NS.SafeToString(c.name), why)
            if #hidden == 1 then reason = why elseif reason ~= why then reason = nil end
        end
    end
    return hidden, total, reason
end

--- One [Visible] line when what shows has changed: how many containers do, and why each other one
--- does not (debug-logging-§8, "nothing happened" with its reason). Called at the end of every path
--- that can move the answer; the console's change gate keeps the rest quiet (§9), and with logging
--- off nothing is asked or built. Silent while stood down, whose own line says it.
local function traceVisible()
    local Dl = NS.DebugLog
    if not (NS.State.debug and Dl and Dl.DebugChanged) or NS.IsStoodDown() then return end
    local hidden, total, reason = hiddenList()
    if not hidden then return end
    local rest = ""
    if reason and total > 1 and #hidden == total then
        rest = ", every one hidden (" .. reason .. ")"   -- one rule hides them all: said once
    elseif hidden[1] then
        rest = "; hidden: " .. table.concat(hidden, ", ")
    end
    Dl.DebugChanged("Manager.visible", "Visible", "%s of %s shown%s", total - #hidden, total, rest)
end

-- ---------------------------------------------------------------------------
-- Instances follow the registry
-- ---------------------------------------------------------------------------

-- TEARDOWN WAITS FOR COMBAT TO END. Destroying a container hides its anchor and the engine under it,
-- which must not happen under lockdown. A container that leaves the registry while CM.MustDefer() is
-- true is PARKED instead (disabled, nothing hidden) and kept here until the next FlushPending that
-- may touch frames destroys it. A parked id that comes back first is revived, not rebuilt.
--
-- A DESTROYED INSTANCE IS KEPT, NOT DROPPED. Frames are never freed in WoW, so a destroyed container
-- is kept DORMANT under its id (engine retired, anchor hidden and unpointed), and an id that comes
-- back revives it rather than building a second anchor, engine, blocker, outline, handle and preview
-- pool over a new AuraMasterAnchor<id> global. CreateFrame("Frame", "AuraMasterAnchor"..id) so runs
-- once per id per session, however often the id leaves and returns.
--
-- A PROFILE CHANGE REUSES IDS. A reset reseeds the starters from id 1 and rewinds the id counter, and
-- a switch or copy lands on a profile with its own id 1, so an instance kept (or revived) under its
-- id may be built for a different container than the one now stored there. Under CM.MustDefer()
-- every such instance stays parked — engine disabled, nothing hidden, and ContainerClass:ShouldShow
-- keeps it off through every visibility pass — until the deferred apply rebuilds it for the new data
-- and unparks it. An instance a profile change sends to `retiring` is marked `staleData` too: a
-- reset rewinds the id counter, so a later Create or Duplicate in the same window can hand its id
-- out again. A dormant instance always comes back `staleData`: whatever its id names now, the apply
-- CM.Announce queues rebuilds it for that data, re-places and re-shows its anchor, and unparks it.
local retiring = {}       -- [id] = parked instance
local dormant = {}        -- [id] = destroyed instance, kept for its id's return
-- A profile change CM.Announce skipped while the addon was stood down. The stand-up's CM.Sync reads
-- it as its `profileChanged`, so a stand-up in combat still parks every id the switch reused.
local profileMovedWhileDown = false

--- Put a parked or dormant instance back in the registry. It draws again at once (Park disabled its
--- engine; the apply that re-enables it is itself deferred) unless it must stay parked: `hold` (a
--- profile change under MustDefer) or `staleData` (a profile change parked it, or it was dormant),
--- when the data under its id may be another container's.
local function revive(id, inst, hold)
    retiring[id] = nil
    inst.parked = (hold or inst.staleData) or nil
    CM.instances[id] = inst
    inst:ApplyVisibility()
end

--- Keep, revive (a parked or a dormant one) or build the instance for stored container `id`. `hold`
--- parks a kept one.
local function follow(id, hold)
    local inst = CM.instances[id]
    if inst then
        if hold then inst:Park() end
    elseif retiring[id] then
        revive(id, retiring[id], hold)
    elseif dormant[id] then
        local d = dormant[id]
        dormant[id] = nil
        d.staleData = true
        revive(id, d, hold)
    else
        CM.instances[id] = NS.Container.New(id)
    end
end

--- Make the live instances match the stored registry: build (or revive) one for every new container,
--- and destroy — or, under lockdown, park — the one for every container that is gone.
--- `profileChanged` (the AceDB profile callbacks) also parks every kept id while an apply must wait.
function CM.Sync(profileChanged)
    profileChanged = profileChanged or profileMovedWhileDown
    profileMovedWhileDown = false
    local defer = CM.MustDefer()
    local hold = defer and profileChanged or false
    local wanted, aside = {}, 0
    for _, c in ipairs(NS.Database.GetContainers()) do
        wanted[c.id] = true
        follow(c.id, hold)
    end
    for id, inst in pairs(CM.instances) do
        if not wanted[id] then
            CM.instances[id] = nil
            if defer then
                inst:Park()
                if profileChanged then inst.staleData = true end
                retiring[id] = inst
                aside = aside + 1
            else
                inst:Destroy()
                dormant[id] = inst
            end
        end
    end
    if aside > 0 and NS.Debug then
        NS.Debug("Containers", "%s set aside until %s", aside,
            InCombatLockdown() and "combat ends" or "auras can be read again")
    end
    traceVisible()
end

--- Destroy every parked instance and keep it dormant. Only called when frames may be touched.
local function destroyParked()
    local n = 0
    for id, inst in pairs(retiring) do
        inst:Destroy()
        retiring[id] = nil
        dormant[id] = inst
        n = n + 1
    end
    if n > 0 and NS.Debug then NS.Debug("Containers", "%s set aside now removed", n) end
end

--- The parked instances, by id (a test seam; Diagnostics reads it too).
function CM.__retiring() return retiring end

--- The destroyed instances kept for their id's return, by id (a test seam; Diagnostics reads it too).
function CM.__dormant() return dormant end

--- The registry changed: follow it, re-apply everything, and tell whoever is listening.
--- `profileChanged` is passed by NS.OnProfileChanged (see CM.Sync). A stood-down addon builds
--- nothing: the stand-up's own CM.Sync builds what the registry holds then, and is told of a profile
--- change made meanwhile. The message still goes out, so an open settings panel re-renders its
--- container list.
-- A batch in progress (CM.Batch): its depth, whether anything inside it announced, and whether any of
-- those announcements was a profile change.
local batchDepth, batchAnnounced, batchProfileChanged = 0, false, false

function CM.Announce(profileChanged)
    if batchDepth > 0 then
        batchAnnounced = true
        batchProfileChanged = batchProfileChanged or profileChanged or false
        return
    end
    if NS.IsStoodDown() then
        profileMovedWhileDown = profileMovedWhileDown or profileChanged or false
    else
        if NS.FontPrimer then NS.FontPrimer.PrimeAll() end   -- before the build: issue #24
        CM.Sync(profileChanged)
        CM.RequestApply()
    end
    NS.bus:SendMessage(NS.MSG.CONTAINERS_CHANGED)
end

--- Run `fn(...)` as ONE registry change: every CM.Announce inside it (a create, a delete, a restore)
--- is held and made once when the outermost batch ends, so a preset's write of 20 containers syncs
--- the registry, primes the fonts and sends CONTAINERS_CHANGED once rather than once a container
--- (PL-R-AuraMaster, the perf audit's ranks 3 and 6: 31-35 ms and 10,585 client calls in one frame
--- for the Advanced preset, headless). Batches nest. An error inside still announces what was
--- written, then raises. Answers what `fn` answers.
function CM.Batch(fn, ...)
    batchDepth = batchDepth + 1
    local res = { pcall(fn, ...) }
    batchDepth = batchDepth - 1
    if batchDepth == 0 and batchAnnounced then
        local changed = batchProfileChanged
        batchAnnounced, batchProfileChanged = false, false
        CM.Announce(changed)
    end
    if not res[1] then error(res[2], 0) end
    return unpack(res, 2, table.maxn(res))
end

-- ---------------------------------------------------------------------------
-- Applying
-- ---------------------------------------------------------------------------

--- Ask for container `id` — or every container, when `id` is nil — to be re-applied. Batched to the
--- next frame. `system` marks a request the addon makes for itself, not for a change the player
--- made: it waits like any other, but its deferral prints no notice (see noteDeferred).
function CM.RequestApply(id, system)
    -- A stood-down addon arms no timer (slash-commands-§7): the coalescing C_Timer is exactly the
    -- shape anti-pattern #85 names -- a repaint that keeps re-arming and then finds nothing to paint.
    -- Nothing is lost by dropping the request, because the stand-up re-applies everything from the
    -- settings as they are then. The stand-up's own call gets through: LibKa0s-Lifecycle-1.0 empties
    -- the hold set BEFORE it calls `standUp`, so the latch is already up by the time this is reached.
    if NS.IsStoodDown() then return end
    if id == nil then
        pendingAll = true
    else
        pending[id] = true
    end
    if not system then userPending = true end
    if not scheduled then
        scheduled = true
        flushTimer = C_Timer.NewTimer(0, function()
            flushTimer = nil
            CM.FlushPending()
        end)
    end
end

--- A read-only copy of the apply queue, for modules/Diagnostics.lua: the pending ids (sorted, and as
--- a set), whether everything is pending, whether a flush is scheduled, the cause the deferral
--- notice last named, and whether an apply would have to wait right now. Copies, never the live
--- tables.
--- @return table  { all, ids, idSet, scheduled, notice, mustDefer }
function CM.QueueSnapshot()
    local ids, idSet = {}, {}
    for id in pairs(pending) do
        local n = #ids
        ids[n + 1] = id
        idSet[id] = true
    end
    table.sort(ids, function(a, b) return tostring(a) < tostring(b) end)
    return { all = pendingAll, ids = ids, idSet = idSet, scheduled = scheduled, notice = shownReason,
             mustDefer = CM.MustDefer() }
end

--- Whether applies are still owed: a flush is scheduled or something is pending. Cheap and
--- allocation-free (QueueSnapshot copies): the preset picker reads it each frame while a preview lands.
--- @return boolean
function CM.Busy()
    return scheduled or pendingAll or next(pending) ~= nil
end

--- Whether an apply has to wait: aura buttons are locked while auras are secret, and an aura engine's
--- ancestry must not be rebuilt under combat lockdown.
function CM.MustDefer()
    return NS.Compat.AurasAreSecret() or InCombatLockdown()
end

--- What the queue holds, for the deferred line: "all", a container count, or "-".
local function queuedText()
    if pendingAll then return "all" end
    local n = 0
    for _ in pairs(pending) do n = n + 1 end
    return n > 0 and n or "-"
end

--- Trace a hold ONCE while it stays the same (debug-logging-§8 deferred work, §9 quiet steady state).
--- Every edge that flushes while the hold lasts (each combat end in a key, a restriction flip) would
--- otherwise write the same line; a line comes again only when the hold changes (secrecy, lockdown or
--- the queue). The flush that ends it is the `applied N container(s)` line. Built behind the gate.
local function traceHold(lockdown, edge)
    if not (NS.State and NS.State.debug and NS.Debug) then return end
    local secret, queued = NS.Compat.AurasAreSecret(), queuedText()
    if secret == heldSecret and lockdown == heldLockdown and queued == heldQueued then return end
    heldSecret, heldLockdown, heldQueued = secret, lockdown, queued
    NS.Debug("Apply", "deferred: secret=%s lockdown=%s edge=%s queued=%s", secret, lockdown, edge or "-", queued)
end

--- Say ONCE per blocked stretch why a change is waiting — not once per change. The one escalation:
--- a stretch announced as combat that is still held after combat, by secrecy, says so once more.
--- Never on the PLAYER_REGEN_ENABLED edge itself (`edge == "regen"`): the order of that event and
--- ADDON_RESTRICTION_STATE_CHANGED is unverified, and a momentary secret reading there after an
--- ordinary fight must not print a false restriction line. Secret then combat prints nothing more:
--- the restriction wording already covers combat. `quiet` (nothing held is the player's own change)
--- traces the deferral and prints nothing.
local function noteDeferred(edge, quiet)
    local lockdown = InCombatLockdown() and true or false
    local reason = lockdown and "combat" or "secret"
    traceHold(lockdown, edge)
    if quiet then return end
    local escalate = shownReason == "combat" and reason == "secret" and edge ~= "regen"
    if shownReason == nil or escalate then
        shownReason = reason
        print_(reason == "combat" and L["Aura Master settings changes will apply when combat ends."]
            or L["Aura Master settings changes will apply once aura information is available again (after the encounter, key or match)."])
    end
end

--- A settings write outside the apply queue had to wait as well — a Blizzard-frame toggle under
--- lockdown, which BlizzardFrames.Apply catches up on PLAYER_REGEN_ENABLED (core/AuraMaster.lua) —
--- or `/am redraw full` queued its re-dress, a system request whose flush says nothing (SP-AMX-02).
--- Say so under the same once-per-stretch rule, so one fight never prints the line twice.
function CM.NoteDeferred()
    noteDeferred()
end

-- The container being applied, handed to runApply through an upvalue: Lua 5.1's xpcall passes no
-- arguments to the function it calls, and a closure per container would allocate on every pass.
local applying

local function runApply()
    return applying:Apply()
end

--- A container's apply raised. The client's error handler gets it (BugSack shows it) and the pass
--- goes on. A client without one (the headless harness) keeps the FIRST error for FlushPending to
--- raise once the pass has finished, so a failure is never swallowed. Returns the error to keep.
local function reportApplyError(err, first)
    local handler = type(geterrorhandler) == "function" and geterrorhandler()
    if handler then
        handler(err)
        return first
    end
    if first == nil then return err end
    return first
end

--- Apply every container that is pending (or all of them). Each apply is guarded (B-5): one that
--- raises is reported with its stack (Style.WithStack, as Style.Element reports a styler) and never
--- stops the rest of the pass. Returns how many applied cleanly, and an error still to be raised.
local function applyDirty(all, which, cap, list)
    local applied, failed = 0, nil
    for _, c in ipairs(list or NS.Database.GetContainers()) do
        local inst = CM.instances[c.id]
        if inst and (all or which[c.id]) and cap and applied >= cap then
            -- Past this frame's slice: owed to the queue's next frame (THE APPLY IN SLICES below).
            pending[c.id] = true
        elseif inst and (all or which[c.id]) then
            applying = inst
            local ok, err = xpcall(runApply, NS.Style.WithStack)
            applying = nil
            if ok then
                applied = applied + 1
            else
                if NS.DebugOnce then NS.DebugOnce("Apply", "container", err, c.id) end
                failed = reportApplyError(err, failed)
            end
        end
    end
    return applied, failed
end

--- A rebuilt engine is a NEW frame, so every container attached to one re-anchors to it. Re-placing
--- every container-attached container is cheap and needs no dependency tracking.
local function replaceAttached()
    for _, c in ipairs(NS.Database.GetContainers()) do
        local inst = CM.instances[c.id]
        if inst and c.attach and c.attach.mode == "container" then NS.Anchors.Place(inst) end
    end
end

-- THE APPLY IN SLICES (PL-R-AuraMaster, the perf audit's rank 5, fix item 4; performance-§13). A
-- flush applies at most APPLY_SLICE containers, in registry order, and leaves the rest pending for
-- the queue's own next frame: the coalescing timer is the frame-paced loop, with the hold rules
-- below (combat, secrecy, the stand-down) already on it, so a LibKa0s-Stepper-1.0 on top would only
-- duplicate them. An all-container pass (a skin change, the font primer's refresh after a loading
-- screen, a timed spell learned, `/am redraw full`, a preset written) measured 21-33 ms in one frame
-- at 20 containers headless; a slice of four is about a fifth of that. A pass that starts owing
-- APPLY_WHOLE containers or fewer (the four starters and a few of the player's own) still applies in
-- its one frame, as before; one that starts owing more stays sliced to its end. A sliced pass hands
-- every placeholder it would show to the stepped fill (Preview.BeginPass(true)), so a frame holds
-- one slice and one fill step, never a slice and an inline dress as well. The startup build is whole: it runs under the loading screen, and it is the one
-- build allowed while auras are secret.
CM.APPLY_SLICE = 4
CM.APPLY_WHOLE = 8
-- True while a sliced pass still owes containers: its later flushes stay sliced, whatever they owe.
local slicing = false

--- How many containers of `list` (the registry, in order) this flush would apply: every live one for
--- `all`, else the pending ids live.
local function owed(all, which, list)
    local n = 0
    for _, c in ipairs(list) do
        if CM.instances[c.id] and (all or which[c.id]) then n = n + 1 end
    end
    return n
end

--- Destroy what was parked, then apply everything pending — unless it has to wait. Returns how many
--- containers were applied. `edge` names the event that asked ("regen" for PLAYER_REGEN_ENABLED,
--- "startup" for CM.Init's build); the coalescing timer passes nothing.
---
--- THE STARTUP BUILD IGNORES SECRECY, never lockdown. CM.Init runs at PLAYER_LOGIN, before the engine
--- applies its access restrictions to aura buttons (PLAYER_ENTERING_WORLD, docs/midnight-quirks.md),
--- so that is the one window a build is legal even while auras are secret. A /reload or relog in the
--- middle of a key logs in with auras already secret; held there, every container stayed blank until
--- the restriction lifted at the key's end.
local function mustHold(edge)
    if edge == "startup" then return InCombatLockdown() end
    return CM.MustDefer()
end

--- A flush run directly (the startup build, an event edge) makes the queued one redundant: cancel
--- it, so `flushTimer` always names the one live coalescing timer, the one a stand-down cancels.
local function cancelQueuedFlush()
    if flushTimer then
        flushTimer:Cancel()
        flushTimer = nil
    end
    scheduled = false
end

--- The slice cap for this flush, or nil for a whole pass (THE APPLY IN SLICES, above).
local function sliceCap(edge, all, which, list)
    if edge ~= "startup" and (slicing or owed(all, which, list) > CM.APPLY_WHOLE) then return CM.APPLY_SLICE end
    return nil
end

--- What the slice left is owed to the next frame, under the same request (its notice included).
local function scheduleRemainder(user)
    if next(pending) == nil then return end
    userPending = userPending or user
    if scheduled then return end
    scheduled = true
    flushTimer = C_Timer.NewTimer(0, function()
        flushTimer = nil
        CM.FlushPending()
    end)
end

-- The sliced pass running now, for its one [Apply] line: how many it has applied, in how many steps.
local sliceDone, sliceSteps = 0, 0

--- The [Apply] line for one step of a pass, or for the whole of it: a sliced pass says what it did once,
--- when its last step is done (`slicing` false) or when the rest has to wait (`cut`, why), never a
--- line per step (debug-logging-§9).
local function traceApplied(applied, cut)
    if not cut then
        sliceDone, sliceSteps = sliceDone + applied, sliceSteps + 1
        if slicing then return end
    elseif sliceSteps == 0 then
        return
    end
    local done, steps = sliceDone, sliceSteps
    sliceDone, sliceSteps = 0, 0
    if not NS.Debug then return end
    if cut then
        NS.Debug("Apply", "applied %s container(s) in %s step(s), the rest %s", done, steps, cut)
    elseif steps > 1 then
        NS.Debug("Apply", "applied %s container(s) in %s steps", done, steps)
    else
        NS.Debug("Apply", "applied %s container(s)", done)
    end
end

--- After a pass: a unit or filter write can change which units are watched, and a new plan's engine
--- has not gathered yet, so a pass re-predicts once it has (modules/EmptyWatch.lua); then the timing
--- and the debug lines.
local function notePassDone(t0, applied)
    if NS.EmptyWatch then NS.EmptyWatch.Sync() end
    if t0 then Perf.Note("applyPass", debugprofilestop() - t0) end
    traceApplied(applied)
    traceVisible()
end

function CM.FlushPending(edge)
    cancelQueuedFlush()
    -- The latch, not a flag of this file's own: a stood-down addon applies nothing, for either
    -- reason it is down (slash-commands-§7). Stand-up's own RequestApply drains the queue.
    if NS.IsStoodDown() then return 0 end
    local idle = not pendingAll and next(pending) == nil and next(retiring) == nil
    if mustHold(edge) then
        if not idle then
            traceApplied(0, "waits")
            noteDeferred(edge, not userPending)
        end
        return 0
    end
    -- Nothing is held any longer, even when the queue is empty: a stretch CM.NoteDeferred announced
    -- for a write outside the queue (a Blizzard-frame toggle) ends here too.
    shownReason = nil
    heldSecret, heldLockdown, heldQueued = nil, nil, nil
    if idle then return 0 end
    destroyParked()

    local t0 = Perf.on and debugprofilestop()
    local all, which, user = pendingAll, pending, userPending
    pending, pendingAll, userPending = {}, false, false
    -- The apply pass shows previews too (a preset written in test mode): sliced as a visibility
    -- pass is (modules/Preview.lua, THE STEPPED FILL).
    NS.Preview.BeginPass()
    local list = NS.Database.GetContainers()
    local cap = sliceCap(edge, all, which, list)
    if cap then NS.Preview.QueueAll() end
    local applied, failed = applyDirty(all, which, cap, list)
    NS.Preview.EndPass()
    slicing = cap ~= nil and next(pending) ~= nil
    scheduleRemainder(user)
    replaceAttached()
    notePassDone(t0, applied)
    if failed ~= nil then error(failed, 0) end
    return applied
end

--- Every container's visibility, once: false when combat deferred part of one (CM.ApplyVisibility).
local function visibilityLoop()
    local done = true
    for _, inst in pairs(CM.instances) do
        local _, _, deferred = inst:ApplyVisibility()
        if deferred then done = false end
    end
    return done
end

--- Re-evaluate every container's show ladder (combat started or ended, a master setting changed).
--- Answers `false` when combat refused part of the pass -- hiding a stood-down container's anchor is
--- hiding an aura engine's ancestry, which lockdown forbids, so core/LifecycleSetup.lua holds that
--- half pending and finishes it on PLAYER_REGEN_ENABLED.
function CM.ApplyVisibility()
    local t0 = Perf.on and debugprofilestop()
    local done = true
    -- One all-container pass: past its first slice, the placeholders are dressed in steps
    -- (modules/Preview.lua, THE STEPPED FILL).
    -- A container that raises still closes the pass (pcall, the error raised again after EndPass):
    -- a pass left open would hold the pass depth above 0 for the session, and no later pass would
    -- arm the stepper (PL-R-AuraMaster review).
    NS.Preview.BeginPass()
    local ok, res = pcall(visibilityLoop)
    NS.Preview.EndPass()
    if not ok then error(res, 0) end
    if res == false then done = false end
    -- Listen for aura changes, or stop, from the lock, test mode and combat state this pass saw.
    if NS.EmptyWatch then NS.EmptyWatch.Sync() end
    traceVisible()
    if t0 then Perf.Note("visibilityPass", debugprofilestop() - t0) end
    return done
end

--- Whether `unit`'s class differs from the one `inst`'s last apply painted with. Two unresolved
--- classes (an NPC, no such unit) are the same. Read only while an apply may run, as SnapshotClass is.
local function classChanged(inst, unit)
    local snap = inst.classColor
    if not snap then return true end
    local r, g, b = NS.Container.ClassOf(unit)
    return snap.r ~= r or snap.g ~= g or snap.b ~= b
end

--- `unit` now names someone else: every container tracking it refreshes. One that paints a class
--- color also re-applies when the new unit's class differs, so its class snapshot follows the unit
--- (modules/Container.lua's SnapshotClass); a same-class swap costs no apply. The request is the
--- addon's own (`system`), so if combat starts before it flushes it waits with no deferral notice:
--- nothing the player changed is being held. While an apply has to wait the class is not read: the
--- container is marked stale SILENTLY, with no request. ReapplyStaleClass catches up.
function CM.RefreshUnit(unit)
    for _, inst in pairs(CM.instances) do
        local cfg = inst:Cfg()
        if cfg and cfg.unit == unit then
            inst:Refresh()
            if inst.usesClass then
                if CM.MustDefer() then
                    inst.classStale = true
                elseif classChanged(inst, unit) then
                    CM.RequestApply(inst.id, true)
                end
            end
        end
    end
end

--- Switch every container on `unit` to the view of its plan that `unit`'s reaction picks now (spell-
--- list views, V2: ContainerClass:ApplyView). Combat-legal, and never held behind MustDefer. Matched on
--- the unit the engine was last applied with, the one ApplyView resolves for. When one moved, the engine
--- redrew in the new view, so EmptyWatch re-predicts at once (V3: the prediction agrees with the
--- engine); it gates itself on unlocked, out of combat and auras readable. `quiet` skips that re-predict:
--- OnUnitSwap passes it, because EmptyWatch hears the same swap and always re-predicts from its own
--- handler, so telling it here as well would run two passes for one swap whenever OnUnitSwap's handler
--- happens to run first (AceEvent's order is unspecified). `id` narrows it to that one container, on
--- whatever unit (the `view` effect of a Situations write, filter situations S2), and `unit` is nil
--- then. Answers how many moved.
--- @return number
function CM.ApplyViews(unit, quiet, id)
    local n = 0
    for instId, inst in pairs(CM.instances) do
        local match = (id ~= nil and instId == id) or (id == nil and inst.unit == unit)
        if match and inst:ApplyView() then n = n + 1 end
    end
    if n > 0 and not quiet and NS.EmptyWatch then NS.EmptyWatch.OnViewsMoved() end
    return n
end

--- `unit` may now be someone else, or stand otherwise toward the player: re-run the visibility pass
--- of each container on it whose Unit type gate (filter situations, S6; ContainerClass:ShouldShow)
--- now answers otherwise than its last pass saw. Combat-legal (ApplyVisibility's SetEnabled), and a
--- container whose answer did not move, or with no gate, costs no pass. Answers how many ran.
--- @return number
function CM.ApplyUnitGate(unit)
    local n = 0
    for _, inst in pairs(CM.instances) do
        if inst:UnitGateMoved(unit) then
            inst:ApplyVisibility()
            n = n + 1
        end
    end
    if n > 0 then traceVisible() end
    return n
end

--- Re-apply every container whose class snapshot went stale during combat or aura secrecy. Called on
--- the same edges as FlushPending (core/AuraMaster.lua), and a no-op while an apply still has to wait.
function CM.ReapplyStaleClass()
    if CM.MustDefer() then return end
    for id, inst in pairs(CM.instances) do
        if inst.classStale then
            inst.classStale = nil
            CM.RequestApply(id, true)
        end
    end
end

-- ---------------------------------------------------------------------------
-- The weapon-enchant reset (SP-AMX-01)
-- ---------------------------------------------------------------------------

-- A fresh login can draw an enchant bar with its icon and time but no name: the engine names it from
-- the equipped weapon's item name, once, and nothing redraws an unchanged enchant (ContainerClass:
-- ResetEnchants). Two moments redraw it, through one debounced C_Timer: the loading screen's end
-- (ENCHANT_DELAY.world, a quarter second after the font primer's WORLD_REFRESH and before its
-- WORLD_HOLD, so the primer's fonts are drawn by then; armed whether or not the primer primed
-- anything), and an equipped weapon's item data arriving (ENCHANT_DELAY.item, after the engine's own
-- retry on the same event). A trigger that comes while one is armed keeps the LATER deadline, so a
-- burst of item events flips once and never pulls the world reset forward. The timer is canceled
-- by CM.StopListening; the two events are lifecycle events (core/AuraMaster.lua), gone while stood down.
local ENCHANT_DELAY = { world = 1.75, item = 0.5 }
local ENCHANT_REASON = { world = "after the loading screen", item = "after item data" }
local WEAPON_SLOTS = { 16, 17 }   -- INVSLOT_MAINHAND, INVSLOT_OFFHAND
local enchantTimer, enchantDue = nil, nil

--- Flip every live instance that has enchant frames now, and write one [Apply] line naming the count
--- and the trigger (`reason`, a key of ENCHANT_REASON). Answers how many were flipped.
function CM.ResetEnchants(reason)
    local n = 0
    for _, inst in pairs(CM.instances) do
        if inst:ResetEnchants() then n = n + 1 end
    end
    if NS.Debug then
        NS.Debug("Apply", "enchants reset on %d container(s) %s", n, ENCHANT_REASON[reason] or reason)
    end
    return n
end

--- Arm the one enchant reset for `reason` ("world" or "item"), unless one armed already comes due
--- later. Answers whether it armed. A stood-down addon arms nothing (slash-commands-§7).
function CM.RequestEnchantReset(reason)
    if NS.IsStoodDown() then return false end
    local delay = ENCHANT_DELAY[reason] or ENCHANT_DELAY.item
    local due = GetTime() + delay
    if enchantTimer then
        if due <= enchantDue then return false end
        enchantTimer:Cancel()
    end
    enchantDue = due
    enchantTimer = C_Timer.NewTimer(delay, function()
        enchantTimer, enchantDue = nil, nil
        CM.ResetEnchants(reason)
    end)
    return true
end

--- ITEM_DATA_LOAD_RESULT / GET_ITEM_INFO_RECEIVED: an item's data arrived. When it is a weapon the
--- player has equipped and the load succeeded, arm the reset. Answers whether it armed.
function CM.OnWeaponItemData(itemID, success)
    if not (success and itemID) then return false end
    for _, slot in ipairs(WEAPON_SLOTS) do
        if GetInventoryItemID("player", slot) == itemID then return CM.RequestEnchantReset("item") end
    end
    return false
end

--- Cancel an armed enchant reset (the stand-down).
local function cancelEnchantReset()
    if enchantTimer then enchantTimer:Cancel() end
    enchantTimer, enchantDue = nil, nil
end

-- ---------------------------------------------------------------------------
-- /am redraw (SP-AMX-02)
-- ---------------------------------------------------------------------------

-- Two ways to repaint every container on demand, for a bar or a name that drew wrong and stayed
-- wrong. LIGHT is the SP-AMX-01 flip on every live instance (ContainerClass:Flip): legal in combat
-- and while auras are secret, so it runs now, in any state. FULL adds the font primer before it and
-- one system apply of every container after it, which re-dresses every button in place (Apply ->
-- Update -> Restyle: fonts, textures, labels, bindings). That apply is an ordinary queued request:
-- while an apply must wait (CM.MustDefer) it waits for the flush on the edge that lifts the hold,
-- and the verb says so after its own line with the usual deferral notice, once per blocked stretch
-- (CM.NoteDeferred; settings/Slash.lua). Neither form retires or builds an engine: a rebuild would
-- leak one engine frame per container per run, or five for a glowing Text container, since frames
-- are never freed. Each run writes one [Apply] line.

--- Flip every live instance now. Answers how many were flipped.
local function flipAll()
    local n = 0
    for _, inst in pairs(CM.instances) do
        if inst:Flip() then n = n + 1 end
    end
    return n
end

--- `/am redraw light`: flip every live instance now. Answers how many were flipped.
function CM.RedrawLight()
    local n = flipAll()
    if NS.Debug then NS.Debug("Apply", "redraw light: %d container(s) flipped", n) end
    return n
end

--- `/am redraw full`: prime the fonts, flip every live instance now, and ask for one system apply of
--- every container. Answers how many were flipped, and whether the re-apply has to wait (the caller
--- then says so through CM.NoteDeferred). A stood-down addon (a perf capture's hold) does nothing
--- and answers nil, so the caller never reports work that did not run (slash-commands-§7).
function CM.RedrawFull()
    if NS.IsStoodDown() then
        if NS.Debug then NS.Debug("Cmd", "full redraw skipped: stood down") end
        return nil
    end
    if NS.FontPrimer then NS.FontPrimer.PrimeAll() end
    local n = flipAll()
    CM.RequestApply(nil, true)
    local held = CM.MustDefer()
    if NS.Debug then
        NS.Debug("Apply", "redraw full: %d container(s) flipped, re-apply %s", n, held and "deferred" or "queued")
    end
    return n, held
end

-- ---------------------------------------------------------------------------
-- The registry, write side
-- ---------------------------------------------------------------------------

local function profile() return NS.db and NS.db.profile end

--- A name no other container is using: `base`, or `base (2)`, `base (3)`, … Names that differ
--- only in case count as taken, because `/am select|delete <name>` matches case-insensitively.
function CM.UniqueName(base, exceptId)
    base = (type(base) == "string" and base ~= "") and base or "Container"
    local taken = {}
    for _, c in ipairs(NS.Database.GetContainers()) do
        if c.id ~= exceptId and type(c.name) == "string" then taken[c.name:lower()] = true end
    end
    if not taken[base:lower()] then return base end
    -- Unbounded: the taken set is finite, so the count always reaches a free name; a cap would have
    -- to answer something past it, and every answer there is either taken or a guess.
    local n = 2
    while taken[("%s (%d)"):format(base, n):lower()] do n = n + 1 end
    return ("%s (%d)"):format(base, n)
end

--- A new container's stored data: the template plus `overrides`, with a unique name. Returns the
--- data and its id. Its Fill is the one its style suits (B5, C.STYLE_FILL_AXIS), as switching the
--- Style row sets it, unless `overrides` carries a Fill of its own: a duplicate does (the source's
--- whole layout), so it keeps the source's.
local function newContainerData(overrides)
    local c, id = NS.Database.NewContainerData(overrides)
    local axis = NS.Constants.STYLE_FILL_AXIS[c.style]
    if axis and not (overrides and overrides.layout and overrides.layout.axis ~= nil) then c.layout.axis = axis end
    c.name = CM.UniqueName(c.name ~= "Container" and c.name or L["Container %d"]:format(id))
    -- Offset a new container from the center by its id, so two new ones are not stacked exactly.
    if not (overrides and overrides.position) then
        c.position.y = -((id - 1) % 8) * 30
    end
    return c, id
end

--- Create a container from the template plus `overrides`. Returns its id, or nil, a message and — for
--- a refusal the caller should print gray — true. Refused under combat lockdown (options-ui-§2): its
--- apply, which places the anchor and builds the engine, waits for combat to end (CM.MustDefer), so
--- it would not draw until then. That covers `/am new`, Containers' New and Duplicate, and
--- any later caller.
function CM.Create(overrides)
    if InCombatLockdown() then
        if NS.Debug then NS.Debug("Containers", "create refused (in combat)") end
        return nil, L["cannot create a container during combat — it would not be drawn or placed until combat ends"], true
    end
    local p = profile()
    if not p then
        if NS.Debug then NS.Debug("Containers", "create refused (no profile is loaded)") end
        return nil, L["No profile is loaded."]
    end
    local c, id = newContainerData(overrides)
    p.containers[id] = c
    p.containerOrder[#p.containerOrder + 1] = id
    -- In a batch the caller's own line sums the act up (modules/Presets.lua), so one per container
    -- would only bury it (debug-logging-§9).
    if batchDepth == 0 then NS.Debug("Containers", "created %s '%s'", id, c.name) end
    CM.Announce()
    return id
end

--- Delete container `id`. Any container attached to it falls back to the screen.
function CM.Delete(id)
    local p = profile()
    if not (p and p.containers[id]) then
        if NS.Debug then NS.Debug("Containers", "delete %s refused (no such container)", id) end
        return false, L["No such container."]
    end
    p.containers[id] = nil
    local last = #p.containerOrder
    for i = last, 1, -1 do
        if p.containerOrder[i] == id then table.remove(p.containerOrder, i) end
    end
    for _, c in pairs(p.containers) do
        if c.attach and c.attach.mode == "container" and tonumber(c.attach.container) == id then
            NS.SetByPath("container.attach.mode", "screen", c.id)
        end
    end
    if NS.State and NS.State.activeContainerId == id then NS.State.SetActiveContainer(nil) end
    if batchDepth == 0 then NS.Debug("Containers", "deleted %s", id) end
    CM.Announce()
    return true
end

-- A SNAPSHOT IS THE REGISTRY WHOLE, AND RESTORING ONE IS A WRITER OF ITS OWN (architecture-§5). A
-- preset preview (modules/Presets.lua) takes one before it writes and puts it back when the preview
-- ends unkept, or at the next login after a /reload or a crash mid-preview. Restore is exact, ids
-- included, because an attach.container names an id: a sequence of Creates would mint new ones. The
-- custom categories travel with the containers, so a category the preview created is gone again; that
-- half is the category registry's own writer's (defaults/UserCategories.lua's
-- Cat.SnapshotUserCategories and Cat.RestoreUserCategories), so each registry keeps one writer.
local SNAPSHOT_FIELDS = { "containers", "containerOrder", "nextContainerId" }

--- A deep copy of profile `p`'s registry and custom categories (the active profile by default), in
--- the shape CM.RestoreSnapshot takes. Nil when there is no profile.
--- @return table|nil
function CM.Snapshot(p)
    p = p or profile()
    if type(p) ~= "table" then return nil end
    local snap = NS.Categories.SnapshotUserCategories(p)
    for _, field in ipairs(SNAPSHOT_FIELDS) do snap[field] = NS.Database.DeepCopy(p[field]) end
    return snap
end

--- Put snapshot `snap` back into profile `p` (the active profile by default): containers, order, id
--- counter and custom categories replaced by deep copies, ids kept. Restoring the ACTIVE profile also
--- re-materializes its custom categories and rebuilds every container, as a profile change does,
--- unless `quiet`: the login path (nothing is built yet, and NS.RunMigrations syncs and prepares
--- after it) and a profile event (core/AuraMaster.lua's prepareProfile syncs, prepares and rebuilds
--- after it). A profile not in use (the one a switch just left) is written and nothing more. It
--- writes no line of its own: its caller, modules/Presets.lua, says what the restore was for.
--- @return boolean  whether anything was restored
function CM.RestoreSnapshot(snap, p, quiet)
    local active = profile()
    p = p or active
    if type(snap) ~= "table" or type(p) ~= "table" then return false end
    for _, field in ipairs(SNAPSHOT_FIELDS) do p[field] = NS.Database.DeepCopy(snap[field]) end
    if type(p.containers) ~= "table" then p.containers = {} end
    if type(p.containerOrder) ~= "table" then p.containerOrder = {} end
    local still = p ~= active or quiet
    NS.Categories.RestoreUserCategories(snap, p, still)
    if still then return true end
    local selected = NS.State and NS.State.activeContainerId
    if selected and not p.containers[selected] then NS.State.SetActiveContainer(nil) end
    CM.Announce(true)
    return true
end

--- Rename container `id`, through the write seam so the change is logged and announced like any
--- other setting. The name row (settings/Containers.lua) makes the name unique in its normalize and
--- calls CM.NotifyRenamed in its onChange, so a rename typed into the panel or `/am set
--- container.name` lands the same way. The two checks here only give a caller a specific refusal.
--- A test seam: tests/test_containermanager.lua calls it; no production path does.
function CM.Rename(id, name)
    local c = NS.Database.FindContainer(id)
    if not c then return false, L["No such container."] end
    name = type(name) == "string" and name:match("^%s*(.-)%s*$") or ""
    if name == "" then return false, L["A container needs a name."] end
    return NS.SetByPath("container.name", name, id)
end

--- A container's name changed: every picker, handle and name label shows names.
function CM.NotifyRenamed()
    for _, inst in pairs(CM.instances) do
        inst:RefreshLabelText()
        if inst.handle and inst.handle:IsShown() then NS.Anchors.UpdateHandle(inst, true) end
    end
    NS.bus:SendMessage(NS.MSG.CONTAINERS_CHANGED)
end

--- A copy of container `id` with every setting, a fresh id and a new name. Returns the new id.
function CM.Duplicate(id)
    local src = NS.Database.FindContainer(id)
    if not src then return nil, L["No such container."] end
    local overrides = NS.Database.DeepCopy(src)
    overrides.id = nil
    overrides.name = L["%s (copy)"]:format(src.name)
    if overrides.attach and overrides.attach.mode == "screen" then
        overrides.position.x = (tonumber(overrides.position.x) or 0) + 20
        overrides.position.y = (tonumber(overrides.position.y) or 0) - 20
    end
    return CM.Create(overrides)
end

-- What "copy settings from" copies. Identity (name), placement (position, attach) and the registry's
-- own id are never copied: copying a container onto another is about how it looks and what it shows.
CM.COPY_SECTIONS = { "filter", "layout", "behavior", "label", "bars", "icons", "text" }
-- What "everything" copies: what the container IS, then every section. Identity first, because the
-- Style row's onChange resets Fill (B5, settings/Containers.lua): the copied layout lands after that
-- reset, so the copy keeps the source's Fill.
local COPY_ALL = { "unit", "auraType", "style" }
for _, key in ipairs(CM.COPY_SECTIONS) do
    local n = #COPY_ALL
    COPY_ALL[n + 1] = key
end

--- Write each of `keys` from `src` onto container `dstId` through the write seam — all of them or
--- none. Every write is checked first (NS.CheckWrite: the seam's own checks, nothing stored), and
--- nothing is written unless every one passes, so a refusal leaves `dstId` untouched and announces
--- nothing. A checked write cannot then be refused: SetByPath runs those same checks. The writes are
--- one bulk copy, `scope` naming it: one [Set] line counting the rows they changed
--- (debug-logging-§10). A refused copy writes no row and logs one line naming the refused key
--- (debug-logging-§8, refusals). Returns ok, err.
local function copyThrough(src, dstId, keys, scope)
    for _, key in ipairs(keys) do
        if src[key] ~= nil then
            local ok, err = NS.CheckWrite("container." .. key, src[key], dstId)
            if not ok then
                if NS.Debug then NS.Debug("Set", "copy %s refused at %s: %s", scope, key, err) end
                return false, err
            end
        end
    end
    NS.Bulk.Run("copy", scope, function()
        for _, key in ipairs(keys) do
            if src[key] ~= nil then
                NS.SetByPath("container." .. key, NS.Database.DeepCopy(src[key]), dstId)
            end
        end
    end)
    return true
end

--- A copy refused before any write was checked: the log's line, and the caller's `false, msg`.
local function copyRefused(srcId, dstId, why, msg)
    if NS.Debug then NS.Debug("Set", "copy container %s->%s refused (%s)", srcId, dstId, why) end
    return false, msg
end

--- Copy `section` (or every copyable section, and what the container is, when nil) from container
--- `srcId` onto `dstId`. Settings writes, not a registry change: each lands through the write seam,
--- which validates it and announces it, so nothing here sends CONTAINERS_CHANGED. All or nothing:
--- returns ok, err — false, with nothing copied, when the seam would refuse any one of the writes
--- (a source is stored data, so that means corrupt data).
function CM.CopyFrom(srcId, dstId, section)
    local src, dst = NS.Database.FindContainer(srcId), NS.Database.FindContainer(dstId)
    if not (src and dst) then return copyRefused(srcId, dstId, "no such container", L["No such container."]) end
    if srcId == dstId then return copyRefused(srcId, dstId, "onto itself", L["A container cannot copy itself."]) end
    -- The log's words, put together only while it is on: nothing else reads them.
    local scope = NS.State.debug and ("container %s->%s (%s)"):format(srcId, dstId, section or "all") or "container"
    local ok, err = copyThrough(src, dstId, section and { section } or COPY_ALL, scope)
    if not ok then return false, err end
    return true
end

--- Put every container back at its default screen position, staggered so they do not overlap. The
--- Master controls tab's Reset position and `/am resetposition` both land here. Each position is one
--- whole-section write through the seam; the applies those writes queue coalesce into one pass. The
--- whole act is one bulk reset: one `[Set] reset positions: N rows` line (debug-logging-§10).
function CM.ResetPositions()
    local template = NS.CONTAINER_TEMPLATE.position
    NS.Bulk.Run("reset", "positions", function()
        for i, c in ipairs(NS.Database.GetContainers()) do
            local pos = NS.Database.DeepCopy(template)
            pos.y = -(i - 1) * 30
            NS.SetByPath("container.position", pos, c.id)
            if c.attach and c.attach.mode ~= "screen" then
                NS.SetByPath("container.attach.mode", "screen", c.id)
            end
        end
    end)
end

-- ---------------------------------------------------------------------------
-- Startup
-- ---------------------------------------------------------------------------

local ev

-- A REACTION CHANGE WITHOUT A SWAP (spell-list views, V2): a duel starting or ending, mind control, an
-- NPC turning hostile. The unit still names the same creature, so no PLAYER_TARGET_CHANGED fires,
-- but whether Blizzard applies spell ids to its auras moved. UNIT_FACTION and UNIT_FLAGS for target
-- and focus come through events-frames-taint-§1's unit-filter frame carve-out, the pattern
-- modules/TimedSpells.lua uses (the vendored AceEvent has no RegisterUnitEvent): one private frame,
-- built once and reused, opened by CM.StartListening and closed by hand in CM.StopListening, since
-- AceEvent's UnregisterAllEvents never reaches it.
--
-- The PLAYER's own side moves the answer too (SV-05): a charmed (mind-controlled) player takes the
-- charmer's faction, so `UnitCanAssist("player", boss)` can turn true with no event for the boss.
-- The same two events for `player` re-resolve every target and focus container. RegisterUnitEvent
-- takes two units and a second call REPLACES the first, so the player has a frame of its own,
-- `CM.viewPlayerFrame`, built, opened and closed exactly like the first.
local VIEW_EVENTS = { "UNIT_FACTION", "UNIT_FLAGS" }

--- The unit frame's one OnEvent. The payload's unit is proven a safe key before it is compared. The
--- same reaction change can move the Unit type gate too (filter situations, S6), so its visibility
--- pass rides the same events: nothing new is registered for it.
local function onViewEvent(_, _, unit)
    if NS.Secrets.IsSafeKey(unit) and (unit == "target" or unit == "focus") then
        CM.ApplyViews(unit)
        CM.ApplyUnitGate(unit)
    end
end

--- The player frame's one OnEvent: both units' views, quietly, and one re-prediction if either moved;
--- then both units' Unit type gates (the player's own side moves a reaction too).
local function onPlayerViewEvent(_, _, unit)
    if not (NS.Secrets.IsSafeKey(unit) and unit == "player") then return end
    local n = CM.ApplyViews("target", true) + CM.ApplyViews("focus", true)
    if n > 0 and NS.EmptyWatch then NS.EmptyWatch.OnViewsMoved() end
    CM.ApplyUnitGate("target")
    CM.ApplyUnitGate("focus")
end

local function viewFrame(key, onEvent)
    local f = CM[key]
    if not f then
        -- Hidden: a frame hears its events shown or not, and nothing of it is ever drawn.
        f = CreateFrame("Frame")
        f:Hide()
        f:SetScript("OnEvent", onEvent)
        CM[key] = f
    end
    return f
end

local function openViewEvents()
    local f = viewFrame("viewFrame", onViewEvent)
    local p = viewFrame("viewPlayerFrame", onPlayerViewEvent)
    for _, event in ipairs(VIEW_EVENTS) do
        NS.SafeRegisterUnitEvent(f, event, NS.RejectedEvents, "target", "focus")
        NS.SafeRegisterUnitEvent(p, event, NS.RejectedEvents, "player")
    end
end

--- A write that moves a container's flow or its attachment moves every container following it too
--- (L-6): they continue its flow and anchor at points derived from it, so each is re-applied.
local function requestFollowers(p)
    if not (p.containerId and NS.Anchors.MovesFollowers(p.path)) then return end
    for _, id in ipairs(NS.Anchors.Followers(p.containerId)) do CM.RequestApply(id) end
end

-- The writes that change where on its parent a container joins (batch 9 AP-4; batch 11 G2).
local PARENT_PATHS = {
    ["container.attach"] = true,   -- the whole section: a drop's attach or detach (issue #22)
    ["container.attach.childPoint"] = true,
    ["container.attach.relPoint"] = true,
    ["container.attach.mode"] = true,
    ["container.attach.container"] = true,
}

--- A write to a container's points, attach mode or target re-applies the container it names too: a
--- parent's strip and label sit on a side its followers leave free. The parent it LEFT on a target
--- change is re-applied by the target row's own onChange (settings/Layout.lua), which is handed the
--- old value; the one named now is re-applied here, attached or not, so a detach reaches it as well.
local function requestParents(p)
    if not (p.containerId and PARENT_PATHS[p.path]) then return end
    local cfg = NS.Database.FindContainer(p.containerId)
    local id = cfg and cfg.attach and tonumber(cfg.attach.container)
    if id and id ~= p.containerId and CM.instances[id] then CM.RequestApply(id) end
end

--- Subscribe to the bus. Separate from CM.Init because the stand-down UNREGISTERS these three
--- (slash-commands-§7) and the stand-up has to put them back -- a handler left registered and gated
--- on a flag is the draw gate the section exists to end (anti-pattern #85). The view frame's unit
--- events (above) are opened here too, and closed with the rest.
function CM.StartListening()
    if not ev then
        ev = NS.NewBusTarget()
        -- A setting changed: run what its row's `effect` says — the visibility pass, the view switch
        -- (combat-legal, never held: a Situations row), nothing, or (the default) re-apply the
        -- container it belongs to, or all of them for an addon-wide row.
        ev:RegisterMessage(NS.MSG.CONFIG_CHANGED, function(_, payload)
            local p = type(payload) == "table" and payload or {}
            local row = p.path and NS.FindSchemaRow(p.path)
            local effect = row and row.effect
            if NS.FontPrimer then NS.FontPrimer.PrimeAll() end   -- a new font, before its apply (#24)
            if effect == "visibility" then CM.ApplyVisibility()
            elseif effect == "view" then CM.ApplyViews(nil, false, p.containerId)
            elseif effect ~= "none" then
                CM.RequestApply(p.containerId)
                requestFollowers(p)
                requestParents(p)
            end
        end)
        ev:RegisterMessage(NS.MSG.VISIBILITY_CHANGED, function() CM.ApplyVisibility() end)
        -- The learned timed-spell set changed: every container's excluded ids may have moved. A
        -- scan's news is the addon's own request; `/am forgettimed` marks its payload `byPlayer`.
        ev:RegisterMessage(NS.MSG.TIMED_SPELLS_CHANGED, function(_, payload)
            CM.RequestApply(nil, not (type(payload) == "table" and payload.byPlayer))
        end)
    end
    openViewEvents()
    -- Every font the containers use, drawn once before the first build draws in it (issue #24).
    if NS.FontPrimer then NS.FontPrimer.PrimeAll() end
end

--- Drop every subscription this file owns, the queue behind them, and the coalescing timer that would
--- have flushed it: canceled, not left armed to wake up and find the latch (slash-commands-§7).
--- `scheduled` goes down with it, or the stand-up's own RequestApply(nil, true) would be swallowed.
--- What was pending is not kept: the stand-up rebuilds from the settings AS THEY ARE THEN, never
--- from a snapshot taken on the way down (performance-§6). An armed enchant reset is canceled too,
--- and the view frame's unit events are closed by hand.
function CM.StopListening()
    if ev then
        ev:UnregisterAllMessages()
        ev = nil
    end
    if CM.viewFrame then CM.viewFrame:UnregisterAllEvents() end
    if CM.viewPlayerFrame then CM.viewPlayerFrame:UnregisterAllEvents() end
    if flushTimer then
        flushTimer:Cancel()
        flushTimer = nil
    end
    scheduled = false
    pending, pendingAll, userPending = {}, false, false
    traceApplied(0, "dropped by the stand-down")
    heldSecret, heldLockdown, heldQueued = nil, nil, nil
    cancelEnchantReset()
    if NS.FontPrimer then NS.FontPrimer.Stop() end
end

--- Forget the last hold traced, so the next deferral writes its line again. The console's Clear
--- calls it (core/DebugLogSetup.lua's `onClear`): this gate compares the hold's state, not its line,
--- because the edge is in the line and a hold that outlasts several edges is one hold, so it cannot
--- be the console's `DebugChanged` and is re-armed through the hook instead.
function CM.RearmHoldTrace()
    heldSecret, heldLockdown, heldQueued = nil, nil, nil
end

--- Whether this file is subscribed (a test seam).
function CM.__listening() return ev ~= nil end

--- Build every container and start listening. Called once from core/AuraMaster.lua's OnEnable; it
--- builds and subscribes only when the addon is actually running. A stood-down addon subscribes to
--- nothing and builds no frame: the stand-up (core/LifecycleSetup.lua) syncs the registry then.
function CM.Init()
    if not NS.Compat.EnsureAuraContainer() then
        print_(L["This client has no aura container API (Retail 12.1 or later, or WoW Forever, is required); containers will not be drawn."])
    end
    if NS.IsStoodDown() then
        if NS.TimedSpells and NS.TimedSpells.Sync then NS.TimedSpells.Sync() end
        return
    end
    CM.StartListening()
    CM.Sync()
    CM.RequestApply(nil, true)   -- the startup build: a reload in combat changed no setting
    CM.FlushPending("startup")
    if NS.TimedSpells and NS.TimedSpells.Sync then NS.TimedSpells.Sync() end
    -- The placeholders, built in idle time after the world entry (modules/Preview.lua, THE IDLE WARM).
    NS.Preview.QueueWarm()
end

-- A SKIN CHANGE RE-DRESSES THE HUD (skinning-§6). The HUD's fonts and bar textures resolve through
-- the skin at dress time (Style.SkinKey), and no primitive records an engine button, so the one way a
-- switch, an override or an exception change reaches them is a re-apply of every container: fonts
-- primed FIRST (a skin's face is an addon font, lazily loaded: issue #24, as CONFIG_CHANGED does),
-- then a system apply, which waits quietly under lockdown or secrecy and lands when it lifts
-- (DECISIONS D12). Only while subscribed: before CM.Init (the profile's skin is applied at
-- OnInitialize) and while stood down there is nothing built to re-dress, and the build reads the
-- skin as it is then.
NS.Skin.OnLooksChanged(function()
    if not ev then return end
    if NS.FontPrimer then NS.FontPrimer.PrimeAll() end
    CM.RequestApply(nil, true)
end)
