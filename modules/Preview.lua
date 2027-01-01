local _, NS = ...

-- modules/Preview.lua — placeholder auras, so a container can be seen, styled and placed without
-- waiting for a real buff (preview-mode).
--
-- WHY THESE ARE NOT ENGINE FRAMES. Blizzard's aura engine only ever shows real auras; there is no way
-- to hand it a fake one. So preview elements are Buttons of our own, dressed by the SAME Style code the
-- engine's buttons are (modules/Style*.lua, with `engine` false) and laid out by the same flow rules
-- the engine uses, with invented values filled in. Everything a player changes on the Bars, Icons or
-- Text section therefore shows up here exactly as it will on a real aura. A container showing debuffs
-- previews debuffs of every dispel type, one showing buffs previews buffs (C.PREVIEW_AURAS, TD-1).
--
-- Preview is on while TEST MODE is (NS.State.testMode, switched only by Preview.SetTestMode below);
-- while it is, each container's engine is disabled so real auras do not draw on top of the
-- placeholders. Unlocking is separate: it makes containers draggable and leaves live auras drawing
-- (B1, 2026-09-19).
--
-- THE HOLDER (TS2-1 of docs/test-sim/2026-12-16). The placeholders are children of one plain frame of
-- ours per container, `container.previewHolder`, under the anchor and covering it, so the test mode's
-- start fades them in through the library's fader (standalone-windows, *Fading in and out*;
-- preview-mode's fade bullet) while the anchor, the aura engine's ancestry, is left alone. They still
-- anchor to the anchor itself, so Preview.Offset, the extent and the followers do not move. The mode's
-- end hides the holder at once: the same pass re-enables the live engine, and a fade-out would draw
-- the placeholders over the auras replacing them (docs/ARCHITECTURE.md, ## Documented deviations).

NS.Preview = NS.Preview or {}
local Preview = NS.Preview

local C = NS.Constants

--- Whether a START must be refused because combat is on: traced and said in gray when it is.
local function refusedInCombat(on)
    if not (on and InCombatLockdown()) then return false end
    if NS.Debug then NS.Debug("Preview", "test mode refused (in combat)") end
    NS.Printf("|cff808080%s|r", NS.L["Test mode can't start in combat."])
    return true
end

--- Hold `full` as the FULL state, and whether that changed it. A change dresses every container
--- again, the same containers previewing with their other set.
local function holdFull(full)
    if NS.State.testFull == full then return false end
    NS.State.testFull = full
    local CM = NS.ContainerManager
    for _, inst in pairs(CM and CM.instances or {}) do
        inst.previewDirty = true
    end
    return true
end

--- The [Preview] line's word for the mode switched to.
local function modeWord(on, full)
    if not on then return "off" end
    return full and "on, full" or "on"
end

--- Turn test mode on or off: every container shows its placeholder auras while it is on
--- (preview-mode, options-ui-§15). Session-only, never saved. A START in combat is refused with one
--- gray line and changes nothing (the checkbox then reads false again); combat ending it is
--- core/AuraMaster.lua's PLAYER_REGEN_DISABLED, which calls this with false. The Master controls
--- checkbox, `/am test` and the launcher menu's Test mode entry all come through here.
---
--- `why` names a caller outside the write seam (`/am test`, which the launcher runs, and combat
--- starting), and a switch it makes writes one [Preview] line (debug-logging-§8). The checkbox passes
--- none: it is a session row, so the seam's [Set] line already records it (§10). A refused start is
--- traced whoever asked.
---
--- `full` holds the FULL state (`/am test full`, TS-4 of docs/test-sim/2026-12-09): every container
--- draws Preview.FullSet's placeholders, up to what it can hold, instead of its default set. Any other
--- start, and the mode ending, puts the default set back (NS.State.testFull).
--- @return boolean  whether test mode is now what was asked for
--- Make the switch: store it, trace it for a caller outside the seam, and run the visibility pass.
local function switchTestMode(on, why, full)
    NS.State.testMode = on
    if why and NS.Debug then NS.Debug("Preview", "test mode %s (%s)", modeWord(on, full), why) end
    -- Timed for the debug console (performance-§13): the switch's own frame, the visibility
    -- pass and the first slice of the stepped fill.
    local timer = NS.OpenTimer and NS.OpenTimer("Test mode " .. (full and "full" or on and "on" or "off"), "transition")
    NS.bus:SendMessage(NS.MSG.VISIBILITY_CHANGED)
    if timer then timer:Done() end
end

function Preview.SetTestMode(on, why, full)
    on = not not on
    full = on and not not full
    if refusedInCombat(on) then return false end
    local moved = NS.State.testMode ~= on
    -- A FULL flip while on is a switch too; while off it only clears the held state.
    if holdFull(full) then moved = moved or on end
    if moved then switchTestMode(on, why, full) end
    local H = NS.Helpers
    if H and H.RefreshScalars then H.RefreshScalars() end
    return true
end

--- Where preview element `index` (1-based) sits relative to the anchor, for `cfg`'s flow settings.
--- Pure arithmetic, so the layout rules are testable headlessly. The axis and growth are the
--- effective ones, inherited by a container attached to another (Anchors.EffectiveLayout, L-6).
--- @return string point, number x, number y
function Preview.Offset(cfg, index)
    local w, h = NS.Style.ElementSize(cfg)
    local L = NS.Anchors.EffectiveLayout(cfg) or {}
    local spacing, lineSpacing = tonumber(L.spacing) or 0, tonumber(L.lineSpacing) or 0
    local perLine = tonumber(L.perLine) or 0
    local vertical = (L.axis == "vertical")
    local i = index - 1
    local along, across
    if perLine > 0 then
        along, across = i % perLine, math.floor(i / perLine)
    else
        along, across = i, 0
    end

    local dx, dy
    if vertical then
        dy = along * (h + spacing)
        dx = across * (w + lineSpacing)
    else
        dx = along * (w + spacing)
        dy = across * (h + lineSpacing)
    end
    local right, down = (L.growH ~= "left"), (L.growV ~= "up")
    local point = (down and "TOP" or "BOTTOM") .. (right and "LEFT" or "RIGHT")
    return point, right and dx or -dx, down and -dy or dy
end

--- `cfg`'s compiled plan, as the engine would get it.
local function compilePlan(cfg)
    local FC = NS.FilterCompiler
    return FC.Compile(cfg, FC.ProfileContext())
end

--- The placeholder set for `cfg`: the weapon enchants for a container whose plan has enchant slots
--- and no aura group (one showing only Weapon enchants, batch 9 SEP-4), else its buffs or its
--- debuffs by aura type, and the buffs when the type is missing or unknown (batch 8 TD-1). `plan`
--- is its compiled plan when the caller has one; it is compiled here when not.
--- @return table  a list from C.PREVIEW_AURAS, never to be written to
function Preview.AurasFor(cfg, plan)
    local P = C.PREVIEW_AURAS
    if not cfg then return P.HELPFUL end
    plan = plan or compilePlan(cfg)
    if plan.enchants and not plan.groups[1] then return P.ENCHANT end
    return (cfg.auraType == "HARMFUL") and P.HARMFUL or P.HELPFUL
end

-- How many placeholders the FULL state draws (TS-4): enough to wrap at any Per line up to 8 and to
-- show a container's real extent, tuned to the default sizes. 16 bars of 18 are about 320 px tall and
-- 16 icons of 32 about 550 px in one line, so neither runs off a 1080p screen.
Preview.FULL_COUNT = 16

-- [default set] = its full set, built once per session.
local fullSets = {}

-- The values at the edges the default view never draws (TS-5): the rows past the default set
-- alternate a two-digit stack, which an icon's corner and a bar's stack text must fit, and two hours
-- left of two, which shows each time format's hour form. Size to fit already measures both (99
-- stacks, Style.TIME_SAMPLES), so a box sized for them now shows them.
local EDGE_STACKS, EDGE_SECONDS = 12, 7200

--- A copy of placeholder `a` at one of the two edges: odd `n` the stacks, even `n` the long timer.
local function edgeOf(a, n)
    local e = {}
    for key, v in pairs(a) do e[key] = v end
    if n % 2 == 1 then
        e.stacks = EDGE_STACKS
    else
        e.remaining, e.duration = EDGE_SECONDS, EDGE_SECONDS
        e.pandemic = nil   -- two hours left is nowhere near a pandemic window
    end
    return e
end

--- `set` repeated in order up to FULL_COUNT: the default set first, unchanged, then each repeated row
--- at an edge (edgeOf), so the full state is the same on every toggle (no PRNG). Built once per set
--- and never to be written to.
--- @return table
function Preview.FullSet(set)
    local full = fullSets[set]
    if full then return full end
    full = {}
    for i = 1, Preview.FULL_COUNT do
        local a = set[(i - 1) % #set + 1]
        full[i] = (i <= #set) and a or edgeOf(a, i - #set)
    end
    fullSets[set] = full
    return full
end

--- The placeholders `cfg` draws now: its set (Preview.AurasFor), or that set's full set while the
--- FULL state is held (NS.State.testFull).
--- @return table
function Preview.Placeholders(cfg, plan)
    local set = Preview.AurasFor(cfg, plan)
    return NS.State.testFull and Preview.FullSet(set) or set
end

-- [placeholder entry] = a plain copy of it with the client's own name and icon, built once per session
-- and never written back into the constant (TD-3). No secret name can reach it: the preview draws only
-- in test mode, which cannot start or stay on in combat (SetTestMode above; core/AuraMaster.lua).
local resolved = {}

--- `a` with the client's name and icon for its spell id, the fixed literals where the client has none.
local function resolve(a)
    local r = resolved[a]
    if r then return r end
    local name, icon = NS.Compat.GetSpellInfo(a.spellId)
    r = {
        name = (type(name) == "string" and name ~= "") and name or a.name,
        icon = (type(icon) == "number") and icon or a.icon,
        remaining = a.remaining, duration = a.duration, stacks = a.stacks, dispel = a.dispel,
        pandemic = a.pandemic,
    }
    resolved[a] = r
    return r
end

local function factory(parent)
    return function()
        return CreateFrame("Button", nil, parent)
    end
end

--- `container`'s holder (THE HOLDER above), built hidden on first use: a plain non-secure Frame
--- under the anchor, covering it, taking no mouse. WoW never frees a frame, so it is kept.
local function holderOf(container)
    local holder = container.previewHolder
    if not holder then
        holder = CreateFrame("Frame", nil, container.anchor)
        holder:SetAllPoints(container.anchor)
        holder:Hide()
        container.previewHolder = holder
    end
    return holder
end

--- Show the holder as the preview goes from hidden to shown: faded in through the library's fader,
--- or at once while the anchor is itself fading in (test mode started inside a stand-up's fade, where one
--- fade is the one the player sees and a second would square the ramp).
local function showHolder(container, holder)
    local anchorFade = NS.FaderOf(container.anchor)
    if anchorFade and anchorFade:IsFading() == "in" then
        holder:Show()
    else
        NS.FadeShow(holder)
    end
end

--- A placeholder holds the hover exactly when its container's real buttons would (Style.TakesHover),
--- so the world unit under it is not moused over and its tooltip does not show (L-3). It has no aura,
--- so it shows no tooltip of its own. It never takes clicks: those reach whatever is under it, and
--- the drag handle sits above every placeholder (modules/Anchors.lua).
local function setMouse(f, cfg)
    f:SetMouseMotionEnabled(NS.Style.TakesHover(cfg))
    f:SetMouseClickEnabled(false)
end

--- Park every placeholder of every style's pool.
local function releaseAll(pools)
    for _, pool in pairs(pools) do NS.Pool.ReleaseAll(pool) end
end

--- `style`'s pool for `container`, created on demand, after parking every style's placeholders.
local function poolFor(container, style)
    local pools = container.previewPools
    if not pools then
        pools = {}
        container.previewPools = pools
    end
    releaseAll(pools)
    local pool = pools[style]
    if not pool then
        pool = NS.Pool.New()
        pools[style] = pool
    end
    return pool
end

--- How many placeholders `cfg` shows: every placeholder aura of its set (its full set while the FULL
--- state is held), under the per-group cap,
--- and no more than its enchant slots for a container whose plan has no aura group (one showing only Weapon
--- enchants, schema v5: the engine draws those slots and nothing else). The plan is compiled here
--- when the caller has none, not read off the container: Show runs only when the preview is dirty,
--- and a container that has never built an engine has no plan to read.
local function placeholderCount(cfg, plan)
    plan = plan or compilePlan(cfg)
    local count = #Preview.Placeholders(cfg, plan)
    local cap = tonumber(cfg.filter and cfg.filter.maxAuras) or 0
    if cap > 0 and cap < count then count = cap end
    if plan.enchants and not plan.groups[1] then
        local slots = #plan.enchants.slots
        if slots < count then count = slots end
    end
    return count
end

-- THE STEPPED FILL (PL-R-AuraMaster, the perf audit's ranks 1, 2 and 4; performance-§13: a test
-- mode start is a transition, 16 ms). Inside an all-container pass (Preview.BeginPass/EndPass around
-- ContainerManager.ApplyVisibility and the apply pass) containers are dressed in the pass's own frame
-- while their placeholders fit in SYNC_SLICE; the rest wait in a queue that a LibKa0s-Stepper-1.0
-- stepper dresses STEP_SLICE placeholders' worth a frame. A slice always takes at least one
-- container. On the Advanced preset (20 containers) test mode on measured 21-34 ms and FULL 58-73 ms
-- in one frame headless. A slice of 24 holds the four starters' default sets (each 5-7
-- placeholders), so a small profile still dresses in the switch's own frame; a step of 12 holds two
-- default sets, and a FULL set (16) is a slice of its own and two steps (the step below). A
-- queued container's extent is placed at once, so whatever hangs from it is laid out in the pass,
-- and its placeholders fade in on its step. Counts, not a clock, decide the slice, so the offline
-- perf figures stay deterministic. A Show outside a pass (one container's own apply) dresses at once,
-- as before; without the library's stepper there is no queue. Preview.Hide takes a container off the
-- queue, so test mode off (and the stand-down's hide pass) cancels what is still waiting, and
-- Preview.CancelFill empties it outright.
Preview.SYNC_SLICE = 24
Preview.STEP_SLICE = 12
-- And at most this many containers in the pass's own frame, whatever their sets hold: on Advanced
-- (20 containers, 3-4 placeholders each) a slice of 24 alone dressed 7 on top of the 20-container
-- visibility pass, 21-26 ms headless against the 16 ms transition budget (PL-R-AuraMaster review).
-- The four starters still dress in the switch's own frame.
Preview.SYNC_CONTAINERS = 4
-- How many container dresses ran this session: what tests/perf_budgets.lua counts per frame.
Preview.dresses = 0

local Stepper = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
-- Pass depth, and the placeholders and containers the outermost pass has dressed in its frame.
local passDepth, slice, sliceN = 0, 0, 0
-- The queue: containers in the order they asked, a set of those still waiting, and the read head.
local queue, waiting, head = {}, {}, 1
local stepper

--- Draw the placeholders for one container. They are dressed again only when they were hidden in
--- between or the container's settings were applied since the last dress (`previewDirty`, set by
--- ContainerClass:Apply): a visibility pass alone leaves them as they are.
---
--- ONE POOL PER STYLE (`container.previewPools[style]`, C-4): a placeholder built as a bar is never
--- handed out again as an icon, so a style switch cannot re-dress a frame with the other style's
--- regions (Style.RegionsFor is the element-level guard). Every pool is released before acquiring,
--- so a switch leaves none of the old style's placeholders drawn.
local function dress(container, cfg, plan, count, from, to)
    from, to = from or 1, to or count
    local style = NS.Style.StyleKey(cfg)
    local pool
    if from == 1 then
        Preview.dresses = Preview.dresses + 1
        pool = poolFor(container, style)
    else
        pool = container.previewPools[style]
    end
    local styler = NS.Style.Styler(cfg)
    local holder = holderOf(container)
    local make = container.previewFactory or factory(holder)
    container.previewFactory = make
    local auras = Preview.Placeholders(cfg, plan)
    for i = from, to do
        local f = NS.Pool.Acquire(pool, make)
        NS.Style.Element(f, cfg, false, container.classColor)
        styler.FillPreview(f, resolve(auras[i]), cfg)
        setMouse(f, cfg)
        local point, x, y = Preview.Offset(cfg, i)
        f:ClearAllPoints()
        f:SetPoint(point, container.anchor, point, x, y)
    end
    if to < count then return end
    Preview.Extent(container, count)
    -- Only from hidden: a re-dress while shown (previewDirty, the FULL switch) does not fade again.
    if not container.previewShown then showHolder(container, holder) end
    container.previewShown, container.previewDirty = true, false
end

--- How many containers wait for the stepper.
function Preview.Queued()
    local n = 0
    for _ in pairs(waiting) do n = n + 1 end
    return n
end

--- Whether the stepped fill still has containers to dress (no count, no allocation).
function Preview.Filling() return next(waiting) ~= nil end

--- Whether `container` waits for the stepper.
function Preview.IsQueued(container) return waiting[container] == true end

local function resetQueue()
    for i = #queue, 1, -1 do queue[i] = nil end
    for k in pairs(waiting) do
        k.previewFill = nil
        waiting[k] = nil
    end
    head = 1
end

--- One step: dress the containers still waiting and still wanting a preview (each is asked again,
--- since a frame has passed) while their placeholders fit in STEP_SLICE. A set larger than a step (a
--- FULL one, 16) is dressed STEP_SLICE placeholders a step, the container shown once its last one is
--- placed. Answers true when the queue is empty.
local function step()
    local drawn = 0
    while head <= #queue do
        local container = queue[head]
        if not waiting[container] then
            head = head + 1
        else
            local cfg = container:Cfg()
            local show, previewing = container:ShouldShow()
            if not (cfg and show and previewing) then
                waiting[container] = nil
                container.previewFill = nil
                head = head + 1
            else
                local plan = compilePlan(cfg)
                local count = placeholderCount(cfg, plan)
                local style = NS.Style.StyleKey(cfg)
                -- A part-dressed container goes on from where it stopped, unless its set changed.
                local fill = container.previewFill
                local from = (fill and fill.count == count and fill.style == style) and fill.at or 1
                local left = count - from + 1
                if drawn > 0 and drawn + left > Preview.STEP_SLICE then break end
                local to = math.min(count, from + Preview.STEP_SLICE - drawn - 1)
                dress(container, cfg, plan, count, from, to)
                drawn = drawn + (to - from + 1)
                if to < count then
                    -- The rest of a large set (a FULL one) on the next step.
                    fill = fill or {}
                    fill.at, fill.count, fill.style = to + 1, count, style
                    container.previewFill = fill
                    break
                end
                container.previewFill = nil
                waiting[container] = nil
                head = head + 1
            end
        end
    end
    if head > #queue then
        resetQueue()
        return true
    end
    return false
end

local function stepperOf()
    if not stepper then
        stepper = Stepper:New{ name = "AuraMaster preview fill", step = step,
            lifecycle = NS.lifecycle, debug = NS.Debug and function(tag, msg) NS.Debug(tag, "%s", msg) end }
    end
    return stepper
end

--- Open an all-container pass: the slice count starts again. Passes nest (an apply inside a
--- visibility pass); the outermost one counts.
function Preview.BeginPass()
    if passDepth == 0 then slice, sliceN = 0, 0 end
    passDepth = passDepth + 1
end

--- Inside a pass, dress nothing inline from here on: every container goes to the stepped fill. The
--- apply pass in slices asks it (modules/ContainerManager.lua, THE APPLY IN SLICES), so its frame
--- holds the slice's applies and one fill step, not an inline dress besides.
function Preview.QueueAll()
    if passDepth > 0 then slice = math.huge end
end

--- Close a pass: arm the stepper when the pass left containers waiting.
function Preview.EndPass()
    passDepth = math.max(0, passDepth - 1)
    if passDepth == 0 and next(waiting) ~= nil then stepperOf():Start() end
end

-- THE IDLE WARM (PL-R-AuraMaster, the perf audit's fix item 2). Building a placeholder is the
-- dear half of a dress: a Button, then the style's regions on its first Style.Element. A few seconds
-- after the world entry, out of combat (LibKa0s-Stepper-1.0's idle queue, once a session), each
-- container's pool for its current style is filled to its default set and parked, STEP_SLICE
-- placeholders a step, so test mode on and the picker's open dress frames that already exist.
-- Containers previewing or queued are left alone, as is a pool already holding enough. A FULL set's
-- extra placeholders are not warmed: FULL is a rarer switch, and its fill is stepped anyway.
local warmList, warmAt = {}, 1
local warmer

--- Build `container`'s placeholders for its current style up to its default set, parked. Answers how
--- many it built, or nil, building nothing, when that set is more than `room` (the step's room left).
--- How many placeholders `cfg`'s default set warms: its placeholder auras, under the per-group cap.
local function warmCount(cfg)
    local count = #Preview.AurasFor(cfg, compilePlan(cfg))
    local cap = tonumber(cfg.filter and cfg.filter.maxAuras) or 0
    if cap > 0 and cap < count then count = cap end
    return count
end

--- `container`'s pool for `style`, created on demand; unlike poolFor it parks nothing.
local function warmPool(container, style)
    local pools = container.previewPools
    if not pools then
        pools = {}
        container.previewPools = pools
    end
    local pool = pools[style]
    if not pool then
        pool = NS.Pool.New()
        pools[style] = pool
    end
    return pool
end

local function warmOne(container, room)
    local cfg = container:Cfg()
    if not cfg or container.previewShown or waiting[container] or container.parked then return 0 end
    local count = warmCount(cfg)
    local pool = warmPool(container, NS.Style.StyleKey(cfg))
    local free, active = NS.Pool.Counts(pool)
    if active > 0 or free >= count then return 0 end
    if count > room then return nil end
    local make = container.previewFactory or factory(holderOf(container))
    container.previewFactory = make
    for _ = 1, count do
        NS.Style.Element(NS.Pool.Acquire(pool, make), cfg, false, container.classColor)
    end
    NS.Pool.ReleaseAll(pool)
    return count
end

local function warmStep()
    local built = 0
    -- A set is taken only while it fits the step's room (PL-R-AuraMaster review: checking `built`
    -- alone let a step take STEP_SLICE - 1 and then a whole set); a step's first set always goes.
    while warmAt <= #warmList and built < Preview.STEP_SLICE do
        local room = built > 0 and Preview.STEP_SLICE - built or math.huge
        local n = warmOne(warmList[warmAt], room)
        if not n then break end
        warmAt = warmAt + 1
        built = built + n
    end
    if warmAt > #warmList then
        for i = #warmList, 1, -1 do warmList[i] = nil end
        warmAt = 1
        return true
    end
    return false
end

--- Start the warm over every container, in registry order: the idle job (Preview.QueueWarm).
function Preview.StartWarm()
    if not Stepper then return false end
    local CM = NS.ContainerManager
    for i = #warmList, 1, -1 do warmList[i] = nil end
    warmAt = 1
    for _, c in ipairs(NS.Database.GetContainers()) do
        local inst = CM.instances[c.id]
        if inst then warmList[#warmList + 1] = inst end
    end
    warmer = warmer or Stepper:New{ name = "AuraMaster preview warm", step = warmStep,
        lifecycle = NS.lifecycle, debug = NS.Debug and function(tag, msg) NS.Debug(tag, "%s", msg) end }
    return warmer:Start()
end

--- Whether the warm is under way.
function Preview.Warming() return warmer ~= nil and warmer:IsRunning() end

--- Queue the warm on the library's idle queue (ContainerManager.Init): it runs once a session, a few
--- seconds after the world entry, out of combat.
function Preview.QueueWarm()
    if Stepper and Stepper.WhenIdle then Stepper.WhenIdle("AuraMaster.previewWarm", Preview.StartWarm) end
end

--- Empty the queue and cancel the steppers, the fill's and the warm's: the stand-down
--- (core/LifecycleSetup.lua).
function Preview.CancelFill()
    resetQueue()
    if stepper then stepper:Cancel() end
    if warmer then warmer:Cancel() end
end

--- Draw the placeholders for one container, or queue them inside a pass past its slice (THE STEPPED
--- FILL above).
function Preview.Show(container)
    local cfg = container:Cfg()
    if not cfg then return end
    if container.previewShown and not container.previewDirty then return end
    if waiting[container] then return end
    local plan = compilePlan(cfg)
    local count = placeholderCount(cfg, plan)
    if passDepth > 0 and Stepper then
        if slice == math.huge or (slice > 0 and (slice + count > Preview.SYNC_SLICE
            or sliceN >= Preview.SYNC_CONTAINERS)) then
            waiting[container] = true
            queue[#queue + 1] = container
            Preview.Extent(container, count)
            return
        end
        slice, sliceN = slice + count, sliceN + 1
    end
    dress(container, cfg, plan, count)
end

--- The frame a container attached to this one hangs from while this one previews (L-4). The engine
--- is disabled then and keeps only a stale rect (its provisional 1x1 on a fresh build), so a child
--- anchored to it sat on the first placeholder with its handle among them. The extent is a plain
--- frame of ours under the anchor, hung from the corner the placeholders start at and as wide and
--- tall as their block, by Preview.Offset's arithmetic: the child sits where it would beside real
--- auras. It is never hidden, so a child still hanging from it has a rect to hang from.
---
--- Placing it moves every container attached to it, whose anchor parents an aura engine: layout
--- work (events-frames-taint-§2). Under lockdown a placed extent stands; one never placed is placed
--- once, because nothing hangs from it yet (Anchors.Place never runs under lockdown).
--- @return table|nil  the extent, or nil when the container's settings are gone
function Preview.Extent(container, count)
    local cfg = container:Cfg()
    if not cfg then return nil end
    local extent = container.previewExtent
    if not extent then
        extent = CreateFrame("Frame", nil, container.anchor)
        container.previewExtent = extent
    end
    if extent.placed and InCombatLockdown() then return extent end
    local w, h, corner = Preview.BlockSize(cfg, count)
    extent:ClearAllPoints()
    extent:SetPoint(corner, container.anchor, corner, 0, 0)
    extent:SetSize(w, h)
    -- Kept as plain numbers: what a follower's strip room reads (Anchors, EO-2) and the drag strip's
    -- span while it previews (Anchors' stripSpan, PS-AM). The frame's own size can read secret under
    -- an attached anchor.
    extent.width, extent.height = w, h
    extent.placed = true
    return extent
end

--- The size of the block `count` placeholders of `cfg` fill (its whole placeholder set when `count`
--- is nil), by Preview.Offset's arithmetic, and the corner they start at: what Preview.Extent sizes
--- its frame to. Pure, so a caller with no container yet can measure one (defaults/Presets.lua sizes
--- the presets' call-out block in test mode through it).
--- @return number width, number height, string corner
function Preview.BlockSize(cfg, count)
    local w, h = NS.Style.ElementSize(cfg)
    local corner, farX, farY = Preview.Offset(cfg, 1), 0, 0
    for i = 2, count or placeholderCount(cfg) do
        local _, x, y = Preview.Offset(cfg, i)
        farX, farY = math.max(farX, math.abs(x)), math.max(farY, math.abs(y))
    end
    return farX + w, farY + h, corner
end

--- The TEST tag the unlocked drag strip's label carries after the name (modules/Anchors.lua's
--- handleParts): the localized TEST in the skin's `sem.warn` (Ka0s Default's orange, ff8000;
--- decision D5), read at each call so a skin switch reaches the next label. Nothing draws a TEST
--- over the placeholders: the owner removed that marker (D-14 of Ka0sAddonsCommonTasks
--- docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK, image-35, where it covered a bar's name). The test mode's
--- marker is the library's strip, docked outside the block (Anchors.UpdateTestStrip, AD-88-AM;
--- preview-mode's *Where the strip sits*, v2.110.0), and this tag is the drag strip's lock chrome. It is
--- also the whole of the badge that marks the mode when the library is absent and there is no strip
--- (Anchors.UpdateTestBadge, TS-2), which sits outside the block too.
function Preview.TestTag()
    return (NS.SkinEscape("sem.warn") or "") .. NS.L["TEST"] .. "|r"
end

--- Remove one container's placeholders, of every style, and hide their holder AT ONCE (THE HOLDER
--- above): a fade-in still running is finished first, so nothing keeps fading a hidden frame. Runs
--- on every visibility pass that does not preview, so a holder already hidden costs one Hide.
function Preview.Hide(container)
    waiting[container] = nil
    container.previewFill = nil
    if container.previewPools then releaseAll(container.previewPools) end
    local holder = container.previewHolder
    if holder then
        local fd = NS.FaderOf(holder)
        if fd then fd:Finish() end
        holder:Hide()
    end
    container.previewShown = false
end
