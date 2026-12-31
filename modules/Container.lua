local _, NS = ...

-- modules/Container.lua — one live container: its anchor, its drag handle, the Blizzard aura engine
-- that draws its auras, and with a Text glow on, its twin engines (modules/Container_Twins.lua).
--
-- BUILD, UPDATE OR REBUILD. A container's settings compile (modules/FilterCompiler.lua) into a plan of
-- aura groups. The engine lets most of a group change live — filter string, candidate filters,
-- sorting, cap, layout — so a plan with the same SHAPE as the last one (same number of groups, same
-- enchant slots and hide-permanent flag, same style, same growth corner) is applied in place and
-- every existing button is restyled. A plan of a different shape needs a new engine: groups are
-- add-only, the engine is pinned at its growth corner before its first group and never again, and a
-- frame once created is never destroyed, so the old engine is disabled, hidden and set aside, and a
-- fresh one is built. That only happens on a settings change, never in play.
--
-- NEVER WHILE AURAS ARE SECRET. Building, updating and restyling all touch aura buttons, which the
-- engine locks while auras are secret. modules/ContainerManager.lua holds every apply until secrecy
-- lifts; this file assumes it is only called when it is safe. The one exception is ApplyView (below),
-- which sends only two live setters Blizzard does not gate, and so runs in combat and while secret.

NS.Container = NS.Container or {}
local ContainerClass = {}
ContainerClass.__index = ContainerClass

local Perf = NS.Perf
local D = NS.CONTAINER_TEMPLATE
local HUGE = math.huge
-- The unlocked outline's color token, Ka0s Default's white at 0.35: a guide, never a border (B1).
local OUTLINE_TOKEN = "chart.crosshair"
local EMPTY = {}

local function callEngine(engine, method, ...)
    local fn = engine and engine[method]
    if type(fn) ~= "function" then return false end
    local ok, err = pcall(fn, engine, ...)
    -- Once per distinct error: a refresh runs on every target swap (debug-logging-§8, §9).
    if not ok and NS.DebugOnce then NS.DebugOnce("Engine", method, err) end
    return ok
end
--- The guarded engine call, shared with modules/Container_Twins.lua, which builds a glowing text
--- container's twin engines through the same sends.
NS.Container.CallEngine = callEngine

--- A new live container for stored container `id`. Builds the anchor and the handle; the engine is
--- built by the first Apply.
function NS.Container.New(id)
    local self = setmetatable({ id = id, retired = {}, enchantFrames = {} }, ContainerClass)
    -- DisableUntrustedLayoutScriptsTemplate: the anchor may be attached to ANOTHER container's engine
    -- frame (modules/Anchors.lua), and Blizzard refuses that anchoring to any frame without it.
    self.anchor = CreateFrame("Frame", "AuraMasterAnchor" .. id, UIParent,
        "DisableUntrustedLayoutScriptsTemplate")
    self.anchor:SetMovable(true)
    -- Movable frames are saved in the client's layout cache and restored at login over the stored
    -- position; the stored position is the only one.
    if self.anchor.SetDontSavePosition then self.anchor:SetDontSavePosition(true) end
    self.anchor:SetClampedToScreen(true)
    self.handle = NS.Anchors.BuildHandle(self)
    return self
end

function ContainerClass:Cfg()
    return NS.Database.FindContainer(self.id)
end

-- ---------------------------------------------------------------------------
-- Layout
-- ---------------------------------------------------------------------------

--- A layout's growth, normalized: "right" unless "left", "down" unless "up". Published for the drag
--- handle (modules/Anchors.lua), which sits on the side the auras do not grow into.
local function growthOf(L)
    return (L.growH == "left") and "left" or "right", (L.growV == "up") and "up" or "down"
end
NS.Container.Growth = growthOf

--- The corner auras grow away from: auras growing down and right start at the top left.
function NS.Container.AnchorPoint(growH, growV)
    return ((growV == "down") and "TOP" or "BOTTOM") .. ((growH == "right") and "LEFT" or "RIGHT")
end

--- How long one line may get before the engine starts the next: `perLine` elements, or no limit.
local function maxLineSize(perLine, elementSize, spacing)
    if perLine <= 0 then return HUGE end
    return perLine * elementSize + (perLine - 1) * spacing
end

-- The four corners by growth, as constants: FlowAnchorPoint answers one without a concatenation.
local CORNERS = { right = { down = "TOPLEFT", up = "BOTTOMLEFT" }, left = { down = "TOPRIGHT", up = "BOTTOMRIGHT" } }
local NO_LAYOUT = {}   -- read only: a missing layout block, without a table per call

--- The corner `cfg`'s auras grow away from, as FlowSettings(cfg).anchorPoint answers it, with nothing
--- allocated: the effective growth read off the chain root's layout (Anchors.FlowRoot), not a copy of
--- the merged layout (Anchors.EffectiveLayout). Container:Apply's structure key reads it on every
--- apply (PL-R-AuraMaster, the perf audit's fix item 4).
--- @return string
function NS.Container.FlowAnchorPoint(cfg)
    local root = NS.Anchors.FlowRoot(cfg)
    local L
    if root then L = root.layout or NO_LAYOUT else L = cfg.layout or NO_LAYOUT end
    local growH, growV = growthOf(L)
    return CORNERS[growH][growV]
end

--- The engine's flow-layout settings for `cfg`, as plain values (a test seam as much as a helper).
--- The axis and growth are the EFFECTIVE ones: a container attached to another continues its chain
--- root's flow (Anchors.EffectiveLayout, L-6). The per-line count and spacing are always its own.
--- @return table { axis, anchorPoint, growH, growV, maxLineSize }
function NS.Container.FlowSettings(cfg)
    local L = NS.Anchors.EffectiveLayout(cfg) or {}
    local w, h = NS.Style.ElementSize(cfg)
    local vertical = (L.axis == "vertical")
    local growH, growV = growthOf(L)
    return {
        axis        = vertical and "vertical" or "horizontal",
        anchorPoint = NS.Container.AnchorPoint(growH, growV),
        growH       = growH,
        growV       = growV,
        maxLineSize = maxLineSize(tonumber(L.perLine) or 0, vertical and h or w, tonumber(L.spacing) or 0),
    }
end

--- The per-group layout table the engine takes (AddAuraGroup's `layout`).
local function groupLayout(cfg, index)
    local L = cfg.layout or {}
    local w, h = NS.Style.ElementSize(cfg)
    local spacing, lineSpacing = tonumber(L.spacing) or 0, tonumber(L.lineSpacing) or 0
    return {
        elementSpacing = spacing, lineSpacing = lineSpacing,
        groupSpacing = spacing, groupLineSpacing = lineSpacing,
        elementWidth = w, elementHeight = h, layoutIndex = index,
    }
end

-- ---------------------------------------------------------------------------
-- The engine's lead (the owner's chain residue, 2026-09-26)
-- ---------------------------------------------------------------------------
-- An engine that holds no aura is the flow layout's 1x1 minimum rect (AnchorUtil.ApplyFlowLayout
-- sizes it math.max(size, 1)), and a follower hangs from it whenever its parent is locked or in
-- combat. Pinned AT its anchor's start corner, that rect's far edge sat one unit past the start, so
-- every empty link pushed the rest of a chain on by one unit (docs/midnight-quirks.md). So the
-- engine is pinned ENGINE_LEAD units BEHIND its anchor's start corner on both growth axes, and its
-- flow layout pads its start sides by the same amount: a populated engine's first element still
-- starts exactly at the anchor's start and its far edge is start + content, while an empty engine
-- spans [start - 1, start] and its far edge IS the start. No prediction of emptiness, so it holds in
-- every hang state and in combat, as the engine resizes. A follower's relative point on the start
-- side (or the middle) takes the unit back (modules/Anchors_Attach.lua, engineLead).
NS.Container.ENGINE_LEAD = 1

--- The engine's offset from its anchor's start corner: ENGINE_LEAD against the growth on each axis.
--- @return number x, number y
function NS.Container.EngineOffset(growH, growV)
    local lead = NS.Container.ENGINE_LEAD
    return (growH == "left") and lead or -lead, (growV == "up") and -lead or lead
end

--- The engine's flow-layout padding: ENGINE_LEAD on the two start sides, none on the far ones.
--- @return number left, number right, number top, number bottom
function NS.Container.EnginePadding(growH, growV)
    local lead = NS.Container.ENGINE_LEAD
    local left = (growH == "left") and 0 or lead
    local top = (growV == "up") and 0 or lead
    return left, lead - left, top, lead - top
end

local function applyFlow(engine, cfg)
    local Compat = NS.Compat
    local flow = NS.Container.FlowSettings(cfg)
    callEngine(engine, "SetFlowLayoutAxis", Compat.FlowAxis(flow.axis))
    callEngine(engine, "SetFlowLayoutAnchorPoint", flow.anchorPoint)
    callEngine(engine, "SetFlowLayoutGrowthDirection", Compat.FlowDirection(flow.growH),
        Compat.FlowDirection(flow.growV))
    callEngine(engine, "SetFlowLayoutPadding", NS.Container.EnginePadding(flow.growH, flow.growV))
    callEngine(engine, "SetFlowLayoutMaximumLineSize", flow.maxLineSize)
    return flow
end
NS.Container.ApplyFlow = applyFlow

-- ---------------------------------------------------------------------------
-- Engine build / update
-- ---------------------------------------------------------------------------

function ContainerClass:InitFrame(frame)
    local cfg = self:Cfg()
    if cfg then NS.Style.Element(frame, cfg, true, self.classColor) end
end

--- A glow twin's button init (modules/Container_Twins.lua): the main's dress, as twin `k`, which
--- Style.Text dresses in the glow and leaves without mouse.
function ContainerClass:InitTwinFrame(frame, k)
    local cfg = self:Cfg()
    if cfg then NS.Style.Element(frame, cfg, true, self.classColor, k) end
end

-- ---------------------------------------------------------------------------
-- Class color, snapshotted per apply
-- ---------------------------------------------------------------------------
-- A container tracking another unit paints its class colors with that unit's class (options-ui-§17).
-- The class is read HERE, once per apply — and an apply only runs while auras are readable — then
-- used by every dress until the next one: engine buttons created mid-combat, a restyle, the preview.
-- So every button of one container shows one class at every moment. A swap of the tracked unit to a
-- different class re-applies the container (modules/ContainerManager.lua's RefreshUnit), or marks it
-- stale while that has to wait.

--- A unit's class color, or nil when it does not resolve. Guarded, because the unit is not the
--- player: a class token the client withholds (a secret) raises where the library indexes
--- RAID_CLASS_COLORS with it, and that failure is an unresolved class, painted with the swatch.
function NS.Container.ClassOf(unit)
    local ok, r, g, b = pcall(NS.ClassColor, unit)
    if not ok then return nil end
    return r, g, b
end

--- The tracked unit's class as { r, g, b }, in a table reused per instance. When the class does not
--- resolve (an NPC, no such unit) the channels are nil, and Style.Color falls through to the color
--- the surface draws with no class color on: the skin's, or the swatch with its companion off.
function ContainerClass:ResolveUnitClass(unit)
    local c = self.classBuf or {}
    self.classBuf = c
    c.r, c.g, c.b = NS.Container.ClassOf(unit)
    return c
end

--- Record the class this apply paints with, and whether a unit swap has to re-apply the container.
--- The class read here is the current one, so a stale mark (ContainerManager.RefreshUnit) is settled
--- too: an apply that ran on the flush ending a hold must not be followed by ReapplyStaleClass's.
function ContainerClass:SnapshotClass(cfg)
    local unit = cfg.unit
    local tracked = unit ~= "player"
    self.classColor = tracked and self:ResolveUnitClass(unit) or nil
    self.usesClass = tracked and NS.Style.UsesClassColor(cfg)
    self.classStale = nil
end

function ContainerClass:Retire()
    local engine = self.engine
    if not engine then return end
    callEngine(engine, "SetEnabled", false)
    -- Hidden, never re-anchored: once a group exists the engine forbids untrusted layout work on
    -- itself, and a disabled, hidden engine draws nothing wherever it is anchored.
    engine:Hide()
    -- The blocker is anchored to THIS engine (SetAllPoints); hidden with it rather than left covering
    -- a retired frame until Build re-anchors it to the replacement.
    if self.blocker then self.blocker:Hide() end
    self.retired[#self.retired + 1] = engine
    -- Its glow twins go with it, onto their own list (Twins.Retire).
    NS.ContainerTwins.Retire(self)
    self.engine, self.structure, self.plan, self.enchantDir = nil, nil, nil, nil
    self.enchantFrames = {}
end

--- Create or refresh the container-wide mouse blocker (Style.ApplyBlockerBehavior, L-3 continued):
--- one frame, made once and kept for the container's life, re-anchored to cover WHATEVER engine
--- currently exists and re-gated on the current settings every apply — the same behavior block a
--- live button re-applies. DisableUntrustedLayoutScriptsTemplate, like the anchor itself (New,
--- above) and the frame picker's outline: a frame anchored TO an aura container must carry it or the
--- engine refuses the point (docs/midnight-quirks.md).
---
--- Its level is read from the engine's ACTUAL, current level and set one below that (floored at 0)
--- EVERY apply, never assumed or computed from the anchor: the anchor's own level can be raised by a
--- later apply (layout.level) without the engine's level following it, so deriving the blocker from
--- anything but the engine itself would only hold by coincidence. GetFrameLevel is
--- a read, not a protected mutation, so this never goes through callEngine; ApplyBlocker still never
--- WRITES to the engine, which forbids untrusted work once a group exists (Retire's comment,
--- callEngine) and might refuse a level change reached through the Update path on a live engine.
function ContainerClass:ApplyBlocker(cfg)
    local engine, anchor = self.engine, self.anchor
    if not engine then return end
    local blocker = self.blocker
    if not blocker then
        blocker = CreateFrame("Frame", nil, anchor, "DisableUntrustedLayoutScriptsTemplate")
        self.blocker = blocker
    end
    local ok, engineLevel = pcall(engine.GetFrameLevel, engine)
    -- Guarded (feedback E): an engine's level can read secret, and arithmetic on it raises.
    local level = ok and NS.Secrets.NumberOr(engineLevel, 0) or 0
    blocker:SetFrameLevel(math.max(0, level + NS.Constants.LAYERS.LEVEL.BLOCKER))
    blocker:ClearAllPoints()
    blocker:SetAllPoints(engine)
    NS.Style.ApplyBlockerBehavior(blocker, cfg)
end

-- ---------------------------------------------------------------------------
-- The views of a plan (spell-list views, V2; filter situations, S1)
-- ---------------------------------------------------------------------------
-- Every compiled group carries three views: the IDS view (its own filter and candidates), and the
-- BLIZZARD and EVERY views (`group.views`, modules/FilterViews.lua), sent where Blizzard will not apply
-- spell ids, so a spell-list group matches nothing there instead of every aura. The container keeps
-- `self.view` ("ids" | "blizzard" | "every"), the view the engine currently holds, and
-- `self.situation` ("npcs" | "players" | "unknown", nil on the ids view), the setting that picked it.
-- Build and Update send the active view; ApplyView switches a live engine when the unit's reaction
-- or player-ness moves, or a Situations setting changes (docs/superpowers/specs/
-- 2026-10-02-spell-list-views-design.md; 2026-10-02-filter-situations-design.md S2).
--
-- COMBAT-LEGAL. A switch is SetAuraGroupFilterString and SetAuraGroupCandidateFilters only:
-- Blizzard's Lua checks neither combat nor secrecy on them, and both end in UpdateAllAuras, the call
-- Refresh already makes on every target swap. So ApplyView never goes through ContainerManager's
-- apply hold, which an aura-touching apply needs.

local function auraTypeOf(cfg)
    return (cfg.auraType == "HARMFUL") and "HARMFUL" or "HELPFUL"
end

--- A stored Situations value as a view: "blizzard" is the blizzard view, anything else (the template
--- default "every", a missing or hand-edited value) the every view.
local function situationView(v)
    return v == "blizzard" and "blizzard" or "every"
end

--- Which Situations setting applies on `unit` where spell lists don't: player and pet debuff
--- containers (FC.IdsMode "never") take Players outright; a target or focus is a player or an NPC
--- by NS.Compat.IsPlayerUnit, and "unknown" when that is not knowable.
local function situationOf(unit, mode)
    if mode == "never" then return "players" end
    local isPlayer = NS.Compat.IsPlayerUnit(unit)
    if isPlayer == nil then return "unknown" end
    return isPlayer and "players" or "npcs"
end

--- Which view this container sends on `unit` for `auraType` auras right now, and the situation that
--- picked it (nil on the ids view). FC.IdsMode "always" (player and pet buffs) is ids; "dynamic" is
--- ids where NS.Compat.IdsApply says Blizzard applies spell ids; otherwise the container's own
--- `filter.situations` setting for that situation, read from `cfg` (Build and Update pass the one
--- they apply) or the stored settings. An unknowable side takes the stricter of the two settings:
--- blizzard draws a subset of every, so an unsure answer can only under-show (filter situations, S2).
--- @return string view  "ids" | "blizzard" | "every"
--- @return string|nil situation  "npcs" | "players" | "unknown"
function ContainerClass:ResolveView(unit, auraType, cfg)
    local mode = NS.FilterCompiler.IdsMode(unit, auraType)
    if mode == "always" then return "ids" end
    if mode == "dynamic" and NS.Compat.IdsApply(unit, auraType) then return "ids" end
    cfg = cfg or self:Cfg()
    local sit = cfg and cfg.filter and cfg.filter.situations or {}
    local situation = situationOf(unit, mode)
    if situation ~= "unknown" then return situationView(sit[situation]), situation end
    local strict = situationView(sit.npcs) == "blizzard" or situationView(sit.players) == "blizzard"
    return strict and "blizzard" or "every", situation
end

--- Group `g`'s filter string and candidate filters in `view` ("ids" | "blizzard" | "every").
local function viewOf(g, view)
    local v = (view ~= "ids" and g.views and g.views[view]) or g
    return v.filter, v.candidateFilters
end

--- Group `g`'s filter string and candidate filters in `view`, for the diagnostics report.
NS.Container.ViewOf = viewOf

--- Send group `g` its `view` values where they differ from what the engine holds: `o`'s values in
--- `oldView` (o is g itself for a view switch, the last plan's group for an update). `force` sends
--- both regardless, for an engine whose last send was refused (`viewStale`): what it holds then is not
--- known. Answers whether every call the engine was sent went through.
--- @return boolean
local function sendGroupView(engine, g, view, o, oldView, force)
    local f, c = viewOf(g, view)
    local of, oc = viewOf(o, oldView)
    local ok = true
    if force or of ~= f then
        ok = callEngine(engine, "SetAuraGroupFilterString", g.key, f) and ok
    end
    local Sig = NS.FilterCompiler.Signature
    if force or Sig(oc) ~= Sig(c) then
        ok = callEngine(engine, "SetAuraGroupCandidateFilters", g.key, c or {}) and ok
    end
    return ok
end

local VIEW_WORDS = { blizzard = "only Blizzard categories set to Show", every = "every aura" }
local SITUATION_WORDS = { npcs = "NPC", players = "player", unknown = "NPC or player not knowable" }

--- Why a container is on `view`, for its [Filter] line: "spell lists on (unit can be assisted)",
--- "spell lists off, every aura (NPC; unit cannot be assisted)", and so on.
local function viewReason(view, situation, unit, auraType)
    if NS.FilterCompiler.IdsMode(unit, auraType) == "never" then
        return "off, " .. VIEW_WORDS[view] .. " (your own and your pet's debuffs)"
    end
    local assistable = (view == "ids") == (auraType == "HELPFUL")
    local reason = assistable and "unit can be assisted" or "unit cannot be assisted"
    if view == "ids" then return "on (" .. reason .. ")" end
    return "off, " .. VIEW_WORDS[view] .. " (" .. SITUATION_WORDS[situation or "unknown"] .. "; " .. reason .. ")"
end

--- Record the view the engine now holds and the situation that picked it, and say so when the view
--- moved. A container starts on the ids view, Blizzard's own default, so a build on it says nothing.
function ContainerClass:NoteView(view, unit, auraType, situation)
    local was = self.view or "ids"
    self.view, self.auraType, self.situation = view, auraType, situation
    -- The line's arguments only behind the gate (debug-logging-§4): this runs on every view-moving
    -- target and focus swap, and the name lookup and the reason concat are not free.
    if was == view or not (NS.State and NS.State.debug) then return end
    local cfg = self:Cfg()
    NS.Debug("Filter", "%s: spell lists %s", cfg and cfg.name or ("#" .. tostring(self.id)),
        viewReason(view, situation, unit, auraType))
end

--- Switch a live engine to the view its unit and its Situations settings pick now, sending each group
--- only the setters whose values differ between the two views. Answers whether the view changed. Runs
--- in combat and while auras are secret (above). The unit and aura type are the last apply's, never a
--- pending edit's; the Situations settings are read live, which is safe only because no plan reads
--- them (FC.Compile never does), so the plan the engine holds is the one they choose a view of.
--- @return boolean
function ContainerClass:ApplyView()
    local engine, plan = self.engine, self.plan
    if not (engine and plan) then return false end
    local unit, auraType = self.unit, self.auraType
    local view, situation = self:ResolveView(unit, auraType)
    local was, stale = self.view, self.viewStale
    if view == was and not stale then
        self.situation = situation
        return false
    end
    -- A refused setter (callEngine logs it once) leaves the view STALE: recorded as the one asked for,
    -- so the report says which, and resent in full at the next switch, since what the engine holds
    -- after a partial send is not known. Every glow twin holds the same plan in the same view, so it
    -- takes the same sends, and its refusal leaves the view stale too.
    local ok = true
    for _, g in ipairs(plan.groups) do
        ok = sendGroupView(engine, g, view, g, was, stale) and ok
        for _, twin in NS.ContainerTwins.Each(self) do
            ok = sendGroupView(twin, g, view, g, was, stale) and ok
        end
    end
    self.viewStale = (not ok) or nil
    self:NoteView(view, unit, auraType, situation)
    return true
end

--- A weapon-enchant slot the engine gave no frame for, said once per slot and reason: the glow twins
--- and every rebuild ask again. `err` is what it raised, nil when it only answered nothing.
local function noteEnchantRefused(slot, err)
    local Dl = NS.DebugLog
    if not (NS.State.debug and Dl and Dl.DebugOnce) then return end
    local why = err ~= nil and NS.SafeToString(err):match("^[^\n]*") or "returned no frame"
    Dl.DebugOnce("Engine.enchant." .. slot .. "." .. why, "Engine", "AddItemEnchantment (%s): %s", slot, why)
end

--- The weapon-enchant slots of a new engine, its frames appended to `frames`.
local function addEnchants(engine, cfg, plan, init, frames)
    local Compat = NS.Compat
    local layout = groupLayout(cfg, #plan.groups + 1)
    layout.placement = Compat.EnchantPlacementAfter()
    callEngine(engine, "SetItemEnchantmentSortMethod", Compat.EnchantSortByDuration(),
        Compat.SortDirection(cfg.filter and cfg.filter.sortDirection))
    callEngine(engine, "SetItemEnchantmentLayout", layout)
    for _, slot in ipairs(plan.enchants.slots) do
        local ok, frame = pcall(engine.AddItemEnchantment, engine, Compat.EnchantSlot(slot), {
            initializeFrame = init, hidePermanent = plan.enchants.hidePermanent,
        })
        if ok and frame then
            frames[#frames + 1] = frame
        else
            noteEnchantRefused(slot, not ok and frame or nil)
        end
    end
end

--- Give a new, anchored engine its content: every group of `plan` in `view`, its buttons dressed by
--- `init`, then the enchant slots (frames appended to `frames`), then the unit. A glow twin takes the
--- same content through this same function (modules/Container_Twins.lua).
local function populate(engine, cfg, plan, view, init, frames)
    local Compat = NS.Compat
    for i, g in ipairs(plan.groups) do
        local filter, cand = viewOf(g, view)
        callEngine(engine, "AddAuraGroup", g.key, filter, {
            initializeFrame  = init,
            candidateFilters = cand,
            sortMethod       = Compat.SortMethod(g.sortMethod),
            sortDirection    = Compat.SortDirection(g.sortDirection),
            maxFrameCount    = g.maxFrameCount,
            layout           = groupLayout(cfg, i),
        })
    end
    if plan.enchants then addEnchants(engine, cfg, plan, init, frames) end
    -- The unit LAST, once every group exists, so the engine registers UNIT_AURA for a container that
    -- already knows what it is looking for.
    callEngine(engine, "SetUnit", cfg.unit)
end
NS.Container.Populate = populate

function ContainerClass:Build(cfg, plan, structure)
    local anchor = self.anchor
    local engine = CreateFrame("AuraContainer", nil, anchor, "CustomAuraContainerTemplate")
    if not engine then return end
    self.engine = engine

    -- One unit behind the anchor's start corner (ENGINE_LEAD, above), so an empty engine adds
    -- nothing along a chain; the start padding applyFlow sets brings the first element back.
    -- Anchor the engine BEFORE adding any group: AddAuraGroup forbids untrusted layout scripts on the
    -- container, after which an addon can no longer anchor it (Blizzard_CustomAuraContainer.lua).
    local flow = applyFlow(engine, cfg)
    local ex, ey = NS.Container.EngineOffset(flow.growH, flow.growV)
    engine:ClearAllPoints()
    engine:SetPoint(flow.anchorPoint, anchor, flow.anchorPoint, ex, ey)
    -- A provisional size: the engine drains its parse and layout work from an OnUpdate that runs only
    -- while visible, so it needs a renderable rect from its first dirty mark. Every layout pass then
    -- replaces the size with the real one (CustomAuraContainerFlowLayoutMixin:OnLayoutComplete).
    engine:SetSize(1, 1)
    -- With the text glow on, the main's level, written in the same pre-group window; nil otherwise.
    local level = NS.ContainerTwins.LevelMain(self, engine, cfg)

    local auraType = auraTypeOf(cfg)
    local view, situation = self:ResolveView(cfg.unit, auraType, cfg)
    self.enchantFrames = {}
    populate(engine, cfg, plan, view, function(frame) self:InitFrame(frame) end, self.enchantFrames)
    -- The glow twins, once the main is complete, each with the main's content (none while off).
    NS.ContainerTwins.Build(self, cfg, plan, view, flow, level)
    self.unit = cfg.unit
    self.enchantDir = cfg.filter and cfg.filter.sortDirection
    self.plan, self.structure = plan, structure
    -- A fresh engine took every group's values with AddAuraGroup: whatever the retired one was
    -- refused, this one holds a known view.
    self.viewStale = nil
    self:NoteView(view, cfg.unit, auraType, situation)
end

--- The enchant slots on a live engine: the layout every time, the sort only when the direction moved
--- (`dirMoved`, decided once by Update for every engine). hidePermanent cannot change here; it is part
--- of the structure key, so toggling it rebuilds.
local function updateEnchants(engine, cfg, plan, dirMoved)
    if not plan.enchants then return end
    local Compat = NS.Compat
    local layout = groupLayout(cfg, #plan.groups + 1)
    layout.placement = Compat.EnchantPlacementAfter()
    callEngine(engine, "SetItemEnchantmentLayout", layout)
    if dirMoved then
        callEngine(engine, "SetItemEnchantmentSortMethod", Compat.EnchantSortByDuration(),
            Compat.SortDirection(cfg.filter and cfg.filter.sortDirection))
    end
end

--- Send one live engine the groups of `plan`, against `old` held in `oldView` (`stale` resends both
--- view setters). Answers whether every view send went through.
--- @return boolean
local function updateGroups(engine, cfg, plan, old, view, oldView, stale)
    local Compat = NS.Compat
    local ok = true
    for i, g in ipairs(plan.groups) do
        local o = old.groups[i]
        -- What the engine holds is the last plan in the view it was sent in.
        ok = sendGroupView(engine, g, view, o, oldView, stale) and ok
        if o.sortMethod ~= g.sortMethod or o.sortDirection ~= g.sortDirection then
            callEngine(engine, "SetAuraGroupSortMethod", g.key, Compat.SortMethod(g.sortMethod),
                Compat.SortDirection(g.sortDirection))
        end
        if o.maxFrameCount ~= g.maxFrameCount then
            callEngine(engine, "SetAuraGroupMaxFrameCount", g.key, g.maxFrameCount)
        end
        callEngine(engine, "SetAuraGroupLayout", g.key, groupLayout(cfg, i))
    end
    return ok
end

--- Update one live engine in place: the flow, the groups, the enchant slots and, when it moved, the
--- unit. The main and each glow twin go through this with the same decisions.
--- @return boolean
local function updateEngine(engine, cfg, plan, old, view, oldView, stale, dirMoved, unitMoved)
    applyFlow(engine, cfg)
    local ok = updateGroups(engine, cfg, plan, old, view, oldView, stale)
    updateEnchants(engine, cfg, plan, dirMoved)
    if unitMoved then callEngine(engine, "SetUnit", cfg.unit) end
    return ok
end

function ContainerClass:Update(cfg, plan)
    local auraType = auraTypeOf(cfg)
    local view, situation = self:ResolveView(cfg.unit, auraType, cfg)
    -- Decided ONCE, before any engine is sent, and recorded after the last: the glow twins hold what
    -- the main holds, and a direction or unit recorded after the main's send would read unchanged to
    -- every twin after it.
    local dir = cfg.filter and cfg.filter.sortDirection
    local dirMoved = plan.enchants ~= nil and dir ~= self.enchantDir
    local unitMoved = self.unit ~= cfg.unit
    local old, oldView, stale = self.plan, self.view, self.viewStale
    local ok = updateEngine(self.engine, cfg, plan, old, view, oldView, stale, dirMoved, unitMoved)
    for _, twin in NS.ContainerTwins.Each(self) do
        ok = updateEngine(twin, cfg, plan, old, view, oldView, stale, dirMoved, unitMoved) and ok
    end
    if dirMoved then self.enchantDir = dir end
    self.unit = cfg.unit
    self.plan = plan
    self.viewStale = (not ok) or nil
    self:NoteView(view, cfg.unit, auraType, situation)
    self:Restyle(cfg)
end

--- Re-dress one live button, guarded: a dress that raises costs that button and is reported
--- (Style.ReportError, smoke batch 2 item 7), never swallowed and never the rest of the restyle.
--- `twin` is a glow twin's index on a twin's button, nil on the main's.
local function redress(frame, cfg, classColor, twin)
    local ok, err = pcall(NS.Style.Element, frame, cfg, true, classColor, twin)
    if not ok then NS.Style.ReportError("restyle", err) end
end

--- Re-dress every button `engine` has created for `plan`, and its enchant `frames`. Answers how many.
local function restyleEngine(engine, plan, frames, cfg, classColor, twin)
    local count = 0
    for _, g in ipairs(plan.groups) do
        local ok, n = pcall(engine.GetAuraGroupFrameCount, engine, g.key)
        for i = 1, (ok and n or 0) do
            local okF, frame = pcall(engine.GetAuraGroupFrame, engine, g.key, i)
            if okF and frame then
                redress(frame, cfg, classColor, twin)
                count = count + 1
            end
        end
    end
    for _, frame in ipairs(frames or EMPTY) do
        redress(frame, cfg, classColor, twin)
        count = count + 1
    end
    return count
end

--- Re-dress every button the engine has created, from the current settings, then each glow twin's
--- as that twin. Answers the MAIN's count: the twins' buttons are decoration, never auras shown.
function ContainerClass:Restyle(cfg)
    local engine, plan = self.engine, self.plan
    if not (engine and plan) then return end
    local count = restyleEngine(engine, plan, self.enchantFrames, cfg, self.classColor)
    local twinFrames = self.twinEnchantFrames or EMPTY
    for k, twin in NS.ContainerTwins.Each(self) do
        restyleEngine(twin, plan, twinFrames[k], cfg, self.classColor, k)
    end
    return count
end

--- Apply the container's current settings. The caller (ContainerManager) guarantees aura secrecy is
--- not active. Returns the plan applied.
function ContainerClass:Apply()
    local cfg = self:Cfg()
    if not cfg then return nil end
    local t0 = Perf.on and debugprofilestop()

    local plan = NS.FilterCompiler.Compile(cfg, NS.FilterCompiler.ProfileContext())
    self.warnings = plan.warnings

    local anchor = self.anchor
    local L = cfg.layout or {}
    local p = NS.db.profile
    anchor:SetScale(math.max(0.1, (tonumber(L.scale) or 1) * (tonumber(p.scale) or 1)))
    anchor:SetFrameStrata(L.strata or D.layout.strata)
    anchor:SetFrameLevel(tonumber(L.level) or D.layout.level)
    self.placedAs = NS.Anchors.Place(self)
    -- Before any dress below: Update restyles, and Build's buttons are dressed as they are created.
    self:SnapshotClass(cfg)

    if NS.Compat.HasAuraContainer() then
        -- The style, and for a text container its template's shape (Style.StructureKey): a new
        -- shape gets new buttons, so no engine binding is left in the old shape's font strings.
        -- The growth corner too (the effective one, a follower's inherited): Build pins the engine
        -- there and it can never be re-anchored after its first group, so a new corner needs a new
        -- engine. An axis, spacing or per-line change keeps the corner and stays in place.
        local structure = NS.FilterCompiler.StructureKey(plan) .. ":" .. NS.Style.StructureKey(cfg)
            .. ":" .. NS.Container.FlowAnchorPoint(cfg)
        if self.engine and self.structure == structure then
            self:Update(cfg, plan)
        else
            self:Retire()
            self:Build(cfg, plan, structure)
        end
        -- The glow ring follows its leaves with no rebuild: the twins' holders re-pointed and re-leveled.
        NS.ContainerTwins.Place(self, cfg)
        self:ApplyBlocker(cfg)
    end
    -- After SnapshotClass (its class color is the tracked unit's) and outside the engine branch: the
    -- label is our own frame and draws on a client without the engine too.
    self:ApplyLabel(cfg)

    -- The look may have changed, so the next visibility pass re-dresses the preview (Preview.Show).
    self.previewDirty = true
    -- Built for the data now stored under this id, so a container parked by a profile change while
    -- an apply must wait (combat or aura secrecy), including one marked staleData, may draw again.
    self.parked, self.staleData = nil, nil
    self:ApplyVisibility()
    if t0 then Perf.Note("applyContainer", debugprofilestop() - t0, "applyPass") end
    return plan
end

-- ---------------------------------------------------------------------------
-- Visibility
-- ---------------------------------------------------------------------------

--- Whether a combat rule lets a container show right now: General visibility (options-ui-§15's four
--- values), or a container's own (C.CONTAINER_VISIBILITY's three; a missing or unknown one allows).
local function visibilityAllows(vis)
    if vis == "never" then return false end
    if vis == "inCombat" or vis == "outOfCombat" then
        local inCombat = UnitAffectingCombat("player") and true or false
        return (vis == "inCombat") == inCombat
    end
    return true
end

--- Whether the container's Situations -> Show in boxes let it show in the kind of place the player
--- is in now (filter situations, S3). Read on every pass, never cached, so the first pass after a
--- /reload inside an instance is already right. A type with no checkbox, or one that cannot be read
--- (NS.Compat.InstanceType answering nil), is allowed: no box exists to untick it.
local function zoneAllows(cfg)
    local zones = cfg.filter and cfg.filter.zones
    local kind = zones and NS.Compat.InstanceType()
    if not kind then return true end
    return zones[kind] ~= false
end

--- Whether `unit` exists: true, false, or nil when that is not knowable.
local function unitExists(unit)
    local ok, v = pcall(UnitExists, unit)
    if not (ok and NS.Secrets.CanAccess(v)) then return nil end
    return v and true or false
end

-- The Unit type choices that gate (S6); "all", or a stored value that is no choice, does not.
local GATING_KINDS = { npc = true, player = true }
local GATING_REACTIONS = { friendly = true, neutral = true, hostile = true }

--- Whether `unit`, which exists, is of `kind` and stands `reaction` toward the player. A choice that
--- does not gate, or an answer that is not knowable, allows.
local function unitMatches(unit, kind, reaction)
    if GATING_KINDS[kind] then
        local isPlayer = NS.Compat.IsPlayerUnit(unit)
        if isPlayer ~= nil and isPlayer ~= (kind == "player") then return false end
    end
    if GATING_REACTIONS[reaction] then
        local band = NS.Compat.UnitReactionKind(unit)
        if band ~= nil and band ~= reaction then return false end
    end
    return true
end

--- Whether the container's Situations -> Unit type choices let it show for its unit now (filter
--- situations, S6). Target and focus containers only (C.UNIT_FILTER_UNITS): a player or pet one is
--- always your own character or pet. No unit, an unknowable answer, or a stored value that is no
--- choice allows: the container then simply has nothing to draw, or the gate cannot say.
local function unitAllows(cfg)
    local f = cfg.filter and cfg.filter.unitFilter
    local unit = cfg.unit
    if not (f and NS.Constants.UNIT_FILTER_UNITS[unit]) then return true end
    if not (GATING_KINDS[f.kind] or GATING_REACTIONS[f.reaction]) then return true end
    if unitExists(unit) ~= true then return true end
    return unitMatches(unit, f.kind, f.reaction)
end

--- The show ladder, in order. STEP 0 IS THE LATCH (slash-commands-§7, core/LifecycleSetup.lua):
--- whether the addon is running at all, for either reason it might not be -- the player switched it
--- off, or a perf capture is measuring its suspended arm. Nothing below it can re-show a container
--- behind the latch's back, which is why the stand-down refuses AT THE SOURCE rather than hiding
--- frames imperatively: a hidden frame comes back on the next combat transition or target swap.
--- The stored `enabled` path is NOT read again here: on a build with no LibKa0s the degraded
--- NS.IsStoodDown answers from that path itself, so step 0 is the one question.
--- A parked container (Park) shows nothing either: its engine may still be built for a container
--- that no longer lives under its id.
---
--- PREVIEWING IS THE TEST MODE (NS.State.testMode), not the lock (B1): unlocking makes a container
--- draggable and its live auras keep drawing. An UNLOCKED container shows whatever its visibility
--- rule says, so one set to "in combat only" can still be found and moved out of combat. A container
--- in TEST MODE shows too, locked or not: the mode shows the display without an unlock
--- (options-ui-§15).
--- THE ZONE GATE (filter situations, S3) sits beside General visibility and follows the same rule:
--- a locked container hides where its Show in box is unticked, and an unlocked or test-mode one
--- still shows so it can be found. Like visibility it reaches the engine only through ApplyLive's
--- SetEnabled, which is combat-legal, never through the anchor.
--- THE CONTAINER'S OWN COMBAT RULE (`filter.visibility`, Container visibility) sits beside General
--- visibility under the same rule: both must allow. The pass that runs when combat starts and ends
--- re-reads both.
--- THE UNIT TYPE GATE (filter situations, S6) sits beside the zone gate under the same rule, for a
--- target or focus container: a unit that does not match both its choices hides it while locked.
--- @return string|nil  the step that hides it (a key of HIDDEN_TEXT), nil when it shows
function ContainerClass:HiddenBy()
    if NS.IsStoodDown() then return "down" end
    if self.parked then return "parked" end
    local p = NS.db and NS.db.profile
    local cfg = self:Cfg()
    if not (p and cfg and cfg.enabled) then return "off" end
    if NS.State.testMode or not p.locked then return nil end
    if not visibilityAllows(p.visibility) then return "general" end
    if not visibilityAllows(cfg.filter and cfg.filter.visibility) then return "own" end
    if not zoneAllows(cfg) then return "place" end
    if not unitAllows(cfg) then return "unit" end
    return nil
end

--- The ladder's answer (HiddenBy, above).
--- @return boolean show, boolean previewing
function ContainerClass:ShouldShow()
    if self:HiddenBy() then return false, false end
    return true, NS.State.testMode and true or false
end

-- The log's and the report's words for a combat rule, and for each step of the ladder.
local RULE_TEXT = { never = "never", inCombat = "only in combat", outOfCombat = "only out of combat" }
local HIDDEN_TEXT = {
    down   = function() return "Aura Master is stood down" end,
    parked = function()
        if InCombatLockdown() then return "set aside until combat ends" end
        return NS.ContainerManager.MustDefer() and "set aside until auras can be read again" or "waiting to be applied"
    end,
    off    = function() return "switched off" end,
    general = function() return "General visibility: " .. (RULE_TEXT[NS.db.profile.visibility] or "?") end,
    own    = function(cfg) return "its own visibility: " .. (RULE_TEXT[cfg.filter.visibility] or "?") end,
    place  = function() return "this kind of place: " .. NS.SafeToString(NS.Compat.InstanceType()) end,
    unit   = function(cfg)
        local f = cfg.filter.unitFilter
        local kind = GATING_KINDS[f.kind] and f.kind or nil
        local reaction = GATING_REACTIONS[f.reaction] and f.reaction or nil
        return "unit type: " .. (reaction or "") .. ((reaction and kind) and " " or "") .. (kind or "") .. " only"
    end,
}

--- Why the container is hidden, in words, or nil when it shows. For the debug log and the report
--- alone (ContainerManager's traceVisible, modules/Diagnostics.lua): it builds text, so ask only while one is written.
--- @return string|nil
function ContainerClass:HiddenText()
    local why = self:HiddenBy()
    return why and HIDDEN_TEXT[why](self:Cfg()) or nil
end

--- Whether the Unit type gate's answer for this container on `unit` differs from the one its last
--- visibility pass saw (`unitOpen`, recorded by ApplyVisibility), so a swap or a reaction change
--- re-runs the pass only where it can move something (CM.ApplyUnitGate).
function ContainerClass:UnitGateMoved(unit)
    local cfg = self:Cfg()
    if not (cfg and cfg.unit == unit and NS.Constants.UNIT_FILTER_UNITS[unit]) then return false end
    return unitAllows(cfg) ~= self.unitOpen
end

--- The anchor's resting alpha: the container's own opacity times Master opacity (the `alpha` setting).
local function restAlpha(cfg, p)
    local L = cfg and cfg.layout or {}
    return (tonumber(L.alpha) or 1) * (tonumber(p and p.alpha) or 1)
end

--- The anchor's fader (LibKa0s#98, core/CoreSetup.lua's NS.Fader), or nil without the library. The
--- container is a HUD display, and its anchor is the aura engine's ancestry, never shown or hidden
--- under lockdown: so it is SECURE to the fader (call C4), which fades it IN only, hides it at once
--- and refuses both in combat. Its resting alpha is the container's own opacity times Master opacity
--- (restAlpha), read live, so a fade-in ends at the opacity the settings say when it ends.
function ContainerClass:AnchorFader()
    return NS.Fader(self.anchor, { secure = true, host = self,
        alpha = function(inst) return restAlpha(inst:Cfg(), NS.db and NS.db.profile) end })
end

--- The anchor's own half of a stand-down (see ApplyVisibility). Returns whether combat deferred it.
--- Through the fader: the stand-up fades the container in, the stand-down hides it at once.
function ContainerClass:ApplyAnchorShown()
    if NS.IsStoodDown() then
        if InCombatLockdown() then return true end
        local fd = self:AnchorFader()
        if fd then fd:Hide() else self.anchor:Hide() end
    elseif not self.anchor:IsShown() and not InCombatLockdown() then
        local fd = self:AnchorFader()
        if fd then fd:Show() else self.anchor:Show() end
    end
    return false
end

--- The engine's enable and the mouse blocker, which follow one rule: shown and not previewing. The
--- glow twins follow their main, so every hide path reaches them through this one call.
function ContainerClass:ApplyLive(on)
    if self.engine then callEngine(self.engine, "SetEnabled", on) end
    NS.ContainerTwins.Send(self, "SetEnabled", on)
    if self.blocker then self.blocker:SetShown(on) end
end

--- Put the resting alpha on the anchor. Not while its fader runs a fade-in: that fade ends at the
--- resting alpha it reads when it ends (AnchorFader), and a SetAlpha now would jump it there.
function ContainerClass:ApplyAlpha(cfg, p)
    local fd = NS.FaderOf(self.anchor)
    if fd and fd:IsFading() then return end
    self.anchor:SetAlpha(restAlpha(cfg, p))
end

--- Paint the unlocked outline `o`'s 1px edge in the skin's guide color, `chart.crosshair`: a guide
--- line over content is the crosshair's role (the M0 consolidation refuted AM-G3: no owner token).
local function paintOutline(o)
    local r, g, b, a = NS.Skin.Color(OUTLINE_TOKEN)
    NS.Style.DrawEdge(o, 1, r, g, b, a)
end

--- The container's OUTLINE: a faint one-pixel box, a frame of ours under the anchor, never the
--- engine's. Two shapes:
---   the empty-only PLACEHOLDER (B1, batch 9 HG-1): one element's size, at the corner its flow starts
---     from, so an EMPTY container can still be seen while unlocked and its followers hang from it.
---     Shown only while unlocked, predicted empty (modules/EmptyWatch.lua) and hung as `slot`;
---   the test-mode BLOCK (batch 9 SEP-1, E4): around its whole placeholder block, the preview extent
---     (`block`), so each container of a chain reads as its own even at a seam of 0. Unlocked only
---     (owner, 2026-09-27): a guide for placing containers, so a locked test mode draws no box.
--- Hidden otherwise: when it holds auras or that is not knowable, and whenever locked. The
--- outline is not an attach target, so showing it moves nothing. It takes no mouse: the drag handle does the grabbing. A PLAIN frame
--- with its edge drawn as strips (Style.DrawEdge), never a BackdropTemplate: under an anchor attached
--- to another frame or container its size can read secret, and the Backdrop does arithmetic on the
--- size on every SetBackdrop and resize (docs/midnight-quirks.md, "A backdrop on an engine button
--- reads a secret size").
function ContainerClass:ApplyOutline(cfg, on, block)
    local o = self.outline
    if not on then
        if o then o:Hide() end
        return
    end
    if not o then
        o = CreateFrame("Frame", nil, self.anchor)
        paintOutline(o)
        o:EnableMouse(false)
        self.outline = o
    end
    -- Over the placeholders and live auras it outlines, under the marker and the strip (AUR-Z03):
    -- read guarded, as the strip's level is (Anchors.lua's levelOf, feedback E).
    local stored = tonumber(cfg and cfg.layout and cfg.layout.level) or D.layout.level
    o:SetFrameLevel(NS.Secrets.NumberOr(self.anchor:GetFrameLevel(), stored) + NS.Constants.LAYERS.LEVEL.OUTLINE)
    o:ClearAllPoints()
    if block then
        o:SetAllPoints(block)
    else
        local w, h = NS.Style.ElementSize(cfg)
        local point = NS.Preview.Offset(cfg, 1)
        o:SetPoint(point, self.anchor, point, 0, 0)
        o:SetSize(w, h)
    end
    o:Show()
end

--- The optional NAME LABEL (batch 8 NL-1..NL-3): the container's name where its strip sits
--- (Anchors.PlaceLabel), built on the first apply that turns it on. A PLAIN frame under the anchor,
--- taking no mouse and never a backdrop, like the outline: it inherits the anchor's scale, alpha and
--- stand-down. Its font, text and place are set here, in Apply, which is kept out of lockdown; the
--- visibility pass only shows or hides it (ApplyLabelShown). Its class color is the snapshot's, or the
--- player's for a player container (Style.ColorWith).
function ContainerClass:ApplyLabel(cfg)
    local lc = cfg.label
    if not (lc and lc.show) then return end
    if not self.label then
        local host = CreateFrame("Frame", nil, self.anchor)
        host:EnableMouse(false)
        self.label, self.labelText = host, host:CreateFontString(nil, "OVERLAY")
    end
    local fs = self.labelText
    NS.Style.ApplyFont(fs, lc.font or D.label.font, D.label.font, self.classColor or false)
    fs:SetText(tostring(cfg.name or ""))
    NS.Anchors.PlaceLabel(self, cfg)
end

--- Show or hide the name label: shown whenever the container is, locked or unlocked, whatever it holds
--- (its contents are secret), and while unlocked beside the strip, which moves out past it (D6). Our
--- own unprotected frame, so combat-legal; it moves only on a first show, having no points before.
--- `labelShown` is what the strip (Anchors.UpdateHandle) and this container's own seam (Anchors.RefreshSeam) read.
--- `show` is whether the container shows at all (ShouldShow).
function ContainerClass:ApplyLabelShown(cfg, show)
    local host = self.label
    local lc = cfg and cfg.label
    local on = (show and host and lc and lc.show) and true or false
    self.labelShown = on
    if not host then return end
    if on and not host.placed then NS.Anchors.PlaceLabel(self, cfg) end
    host:SetShown(on)
end

--- Set a renamed container's label text (CM.NotifyRenamed): a rename applies nothing else.
function ContainerClass:RefreshLabelText()
    local cfg = self.labelText and self:Cfg()
    if cfg then self.labelText:SetText(tostring(cfg.name or "")) end
end

--- What a container attached to this one hangs from (Anchors.HangMode): the placeholder block in test
--- mode (L-4); the one-element anchor its outline marks while unlocked, ONLY when predicted empty
--- (`empty == true`, batch 9 HG-1 as amended 2026-09-25); else the engine. Nil, not knowable, counts
--- as not empty: a wrong "not empty" costs the #9 collapse, a wrong "empty" an overlap.
local function hangModeFor(previewing, unlocked, empty)
    if previewing then return "preview" end
    return (unlocked and empty == true) and "slot" or "engine"
end

--- Whether this container is empty right now: true, false, or nil when that is not knowable
--- (modules/EmptyWatch.lua).
--- @return boolean|nil
function ContainerClass:PredictEmpty()
    return NS.EmptyWatch.Predict(self)
end

--- Record what this container's followers hang from and show its outline to match: around its
--- placeholder block while it previews unlocked (SEP-1), its one-element placeholder while hung as `slot`. The
--- prediction is read only while it can matter: shown, unlocked and not previewing (`watchEmpty`,
--- which EmptyWatch's re-evaluation pass reads).
function ContainerClass:ApplyHang(cfg, show, previewing, unlocked)
    local watch = (unlocked and cfg and not previewing) and true or false
    local empty = nil
    if watch then empty = self:PredictEmpty() end
    self.watchEmpty, self.predictedEmpty = watch, empty
    self.hangMode = hangModeFor(show and cfg and previewing, unlocked and cfg, empty)
    -- `unlocked` is only ever true while shown (ApplyVisibility), so it stands for `show` here.
    local block = (unlocked and cfg and previewing) and self.previewExtent or nil
    self:ApplyOutline(cfg, block ~= nil or (watch and self.hangMode == "slot"), block)
end

--- Enable or disable the engine and show or hide the preview and the handle. Uses the engine's own
--- SetEnabled rather than hiding the anchor, because this runs on every combat transition, when an
--- aura button's ancestry must not be shown or hidden. The blocker is OUR OWN frame, not the engine's
--- ancestry, so it is hidden outright rather than disabled — gated the same as the engine's enable,
--- or a disabled-but-still-drawn engine (out-of-combat visibility, the master switch, perf suspend, a
--- parked container) would leave an invisible mouse-blocking rect over the world where nothing shows.
--- @return boolean show, boolean previewing, boolean deferred -- `deferred` when combat refused the
--- anchor half of a stand-down (core/LifecycleSetup.lua re-runs it on PLAYER_REGEN_ENABLED).
function ContainerClass:ApplyVisibility()
    local show, previewing = self:ShouldShow()
    local p = NS.db and NS.db.profile
    local cfg = self:Cfg()
    -- What the Unit type gate answered for this pass (UnitGateMoved compares against it).
    self.unitOpen = cfg and unitAllows(cfg) or false
    -- THE ANCHOR ITSELF, and only while the addon is stood down. A stood-down addon draws NOTHING,
    -- and an anchor left shown is a frame of ours still on screen. It is the aura engine's ancestry,
    -- though, so it must not be shown or hidden under combat lockdown (events-frames-taint-§2):
    -- that half waits for PLAYER_REGEN_ENABLED and is reported here as `deferred`.
    local deferred = self:ApplyAnchorShown()
    self:ApplyLive(show and not previewing)
    self:ApplyAlpha(cfg, p)
    if show and previewing and cfg then
        NS.Preview.Show(self)
    else
        NS.Preview.Hide(self)
    end
    local unlocked = (show and p and not p.locked) and true or false
    self:ApplyHang(cfg, show, previewing, unlocked)
    -- Before the strip, which moves out past a shown label (D6).
    self:ApplyLabelShown(cfg, show)
    NS.Anchors.UpdateHandle(self, unlocked)
    -- The test-mode strip (AD-88-AM), after the drag strip and the label it stacks beyond.
    NS.Anchors.UpdateTestStrip(self, show and previewing and cfg ~= nil)
    -- After the strips and the label: a follower's own seam makes their room (batch 10 F2).
    NS.Anchors.RefreshSeam(self)
    NS.Anchors.PlaceAttached(self)
    return show, previewing, deferred
end

--- Tell the engine, and its glow twins, that its unit may now be someone else (target / focus / pet
--- changed).
function ContainerClass:Refresh()
    if self.engine then callEngine(self.engine, "UpdateAllAuras") end
    NS.ContainerTwins.Send(self, "UpdateAllAuras")
end

--- Turn a LIVE engine off and on again (SP-AMX-01): a disabled engine clears its aura and enchant
--- frames, and an enabled one draws them afresh. Never an engine that should be off (parked, stale,
--- not shown, or previewing, when ApplyVisibility keeps it disabled), because the flip ends enabled.
--- SetEnabled is the combat-legal call ApplyLive makes, so this runs in combat and while auras are
--- secret. Nothing is retired or built. `/am redraw light` flips every container this way
--- (SP-AMX-02). Answers whether it flipped.
function ContainerClass:Flip()
    local engine = self.engine
    if not engine or self.parked or self.staleData then return false end
    local show, previewing = self:ShouldShow()
    if not show or previewing then return false end
    callEngine(engine, "SetEnabled", false)
    callEngine(engine, "SetEnabled", true)
    -- The glow twins after their main, so a twin drops what the main dropped.
    NS.ContainerTwins.Send(self, "SetEnabled", false)
    NS.ContainerTwins.Send(self, "SetEnabled", true)
    return true
end

--- Redraw the weapon-enchant frames from scratch: Flip, on a container with enchant frames only.
--- The engine names an enchant frame from the equipped weapon's item name, written once when the
--- enchant is first shown, and only updates an unchanged enchant in place, so a name lost at login
--- (the item's data or the font not loaded yet) stays blank. The flip draws it afresh, asking for
--- the name again (docs/midnight-quirks.md, "Weapon enchants"). A container with no enchant frames
--- is left alone, so an aura bar does not flicker for nothing. Answers whether it flipped.
function ContainerClass:ResetEnchants()
    local slots = #self.enchantFrames
    if slots == 0 then return false end
    return self:Flip()
end

--- Set the container aside under combat lockdown, when its anchor and the engine's ancestry must not
--- be shown, hidden or re-anchored (events-frames-taint-§2): the engine is disabled — combat-legal,
--- the same call ApplyVisibility makes — and only our own preview and handle are hidden.
--- modules/ContainerManager.lua destroys a parked container once combat ends, or revives it if its
--- id comes back first.
function ContainerClass:Park()
    if self.engine then callEngine(self.engine, "SetEnabled", false) end
    NS.ContainerTwins.Send(self, "SetEnabled", false)
    if self.blocker then self.blocker:Hide() end
    if self.outline then self.outline:Hide() end
    NS.Preview.Hide(self)
    if self.handle then self.handle:Hide() end
    if self.label then self.label:Hide() end
    NS.Anchors.HideTestStrip(self)
    self.hangMode, self.stripShown, self.labelShown = "engine", false, false   -- re-evaluated by the next visibility pass
    self.watchEmpty, self.predictedEmpty = false, nil
    self.parked = true
end

--- Tear the container down for good: the engine is retired and the anchor hidden. Frames are never
--- destroyed in WoW, so this is as far as "delete" can go. Only ever reached out of lockdown; under
--- lockdown the container is parked instead. A drag still live on it (issue #22: its strip hides with
--- it, so no OnDragStop will come) is stopped and ended first, so neither the anchor nor the snap
--- driver goes on following the cursor for an instance nothing holds. Park leaves a live drag to the
--- driver, which cancels it once combat ends, since the anchor may not be stopped under lockdown.
--- A strip the mark of ANOTHER container's drag has repainted gets its gold back too
--- (Snap.ReleaseStrip, the owner-feedback addendum's A6), since this instance stays dormant and may
--- come back under its id with that same strip before the drag's next tick.
function ContainerClass:Destroy()
    if self.dragging then
        self.anchor:StopMovingOrSizing()
        NS.Anchors.Snap.EndDrag(self)
    end
    NS.Anchors.Snap.ReleaseStrip(self)
    self:Retire()
    NS.Preview.Hide(self)
    if self.outline then self.outline:Hide() end
    if self.handle then self.handle:Hide() end
    if self.label then self.label:Hide() end
    NS.Anchors.HideTestStrip(self)
    self.hangMode, self.stripShown, self.labelShown = "engine", false, false
    self.watchEmpty, self.predictedEmpty = false, nil
    -- Through the fader when it has one: a secure fader hides at once, and a fade-in still running
    -- stops with it.
    local fd = NS.FaderOf(self.anchor)
    if fd then fd:Hide() else self.anchor:Hide() end
    self.anchor:ClearAllPoints()
end

-- A skin switch repaints every built outline (its edge is ours, drawn by Style.DrawEdge).
NS.Skin.OnLooksChanged(function()
    for _, inst in pairs(NS.ContainerManager and NS.ContainerManager.instances or {}) do
        if inst.outline then paintOutline(inst.outline) end
    end
end)
