local _, NS = ...

-- core/Database.lua — AceDB, the schema migration runner, and the pure data helpers over the
-- container registry. Called from core/AuraMaster.lua's OnInitialize and headlessly by the harness.
-- The step bodies the ladder runs (Database.MigrateV2 .. MigrateV20, FollowSkin, RestoreOwnColors) are core/Database_Migrations.lua;
-- v23's, v24's and v25's (RestackPresets, TurnFarPair, HidePresetIconTime) are core/Database_PresetRestack.lua.
--
-- NOTHING HERE TOUCHES A FRAME. The registry's CRUD with its messages and live instances is
-- modules/ContainerManager.lua; this file only knows what a container looks like on disk.

NS.Database = NS.Database or {}
local Database = NS.Database

--- Recursive copy. A table default must never be handed out by reference, or two containers reset to
--- one default would share a color table and editing one would repaint the other.
function Database.DeepCopy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = Database.DeepCopy(x) end
    return out
end
local copy = Database.DeepCopy

--- Fill every key `template` has and `dst` lacks, recursively. Tested with `== nil`, never `or`, so a
--- stored `false`, `0` or empty string is the player's choice and survives (savedvariables-§5).
--- A template table whose shape is a MAP the player fills (categories, spell lists) is empty in the
--- template, so there is nothing to fill into it and the player's entries are never touched.
---
--- `repair`, for the LOAD path only: a stored value that is not a table where the template holds a
--- section (a hand-edited `position = "junk"`) is replaced by the template's section. Nothing a player
--- sets through the addon can produce one, and left in place it survived the load and raised later
--- (ContainerManager.Duplicate indexed it). A whole-section WRITE backfills without it, so a malformed
--- section handed to NS.SetByPath is still validated and refused rather than silently repaired.
--- @return number  how many leaves were filled or repaired
function Database.Backfill(dst, template, repair)
    local filled = 0
    for k, tv in pairs(template) do
        local dv = dst[k]
        if dv == nil then
            dst[k] = copy(tv)
            filled = filled + 1
        elseif type(tv) == "table" then
            if type(dv) == "table" then
                filled = filled + Database.Backfill(dv, tv, repair)
            elseif repair then
                dst[k] = copy(tv)
                filled = filled + 1
            end
        end
    end
    return filled
end

--- Deep-merge `overrides` onto `dst` (overrides win). For the starter containers, whose declarations
--- name only what differs from the template.
local function merge(dst, overrides)
    for k, v in pairs(overrides or {}) do
        if type(v) == "table" and type(dst[k]) == "table" then
            merge(dst[k], v)
        else
            dst[k] = copy(v)
        end
    end
    return dst
end
-- A test seam: tests/test_style.lua and tests/test_filtercompiler.lua call it; production uses the
-- local `merge`.
Database.Merge = merge

-- ---------------------------------------------------------------------------
-- The registry, read side
-- ---------------------------------------------------------------------------

local function profile()
    return NS.db and NS.db.profile
end

--- Every container in display order, as an array of their stored tables (each carries its `id`).
--- @return table
function Database.GetContainers()
    local p = profile()
    local out = {}
    if not p then return out end
    for _, id in ipairs(p.containerOrder or {}) do
        local c = p.containers and p.containers[id]
        if c then
            out[#out + 1] = c
        end
    end
    return out
end

--- Every container sorted for a picker (smoke batch 2, B2-2): by name, case-insensitively, the id
--- breaking a tie. A new array: the display order (`containerOrder`) is never touched.
--- @return table
function Database.GetContainersByName()
    local out = Database.GetContainers()
    table.sort(out, function(a, b)
        local an, bn = tostring(a.name):lower(), tostring(b.name):lower()
        if an ~= bn then return an < bn end
        return a.id < b.id
    end)
    return out
end

--- One container's stored table by id, or nil.
function Database.FindContainer(id)
    local p = profile()
    if not (p and p.containers and id ~= nil) then return nil end
    return p.containers[id]
end

--- A new container table built from the template plus `overrides`, with a fresh id taken from the
--- profile's counter. It is NOT inserted: ContainerManager.Create does that and announces it.
--- @return table container, number id
function Database.NewContainerData(overrides)
    local p = profile()
    local id = (p and p.nextContainerId) or 1
    if p then p.nextContainerId = id + 1 end
    local c = merge(copy(NS.CONTAINER_TEMPLATE), overrides)
    c.id = id
    return c, id
end

--- Keys come back from SavedVariables as numbers, but a hand-edited file or an old export can carry
--- string ids; normalize so FindContainer(3) and FindContainer("3") cannot disagree. A key that is
--- neither a number nor a numeric string has no id to become, and every later pass compares ids as
--- numbers, so it is dropped (one gated [Migrate] line each). A numeric string whose id is already
--- stored as a number is dropped the same way: the numeric key is the form this addon writes, so the
--- string twin is the stale copy and never overwrites it.
--- Collected first, then moved: assigning a new key while `pairs` walks the same table is
--- undefined in Lua and raises "invalid key to 'next'".
local function normalizeKeys(p)
    local renames, drops = {}, {}
    for k in pairs(p.containers) do
        if type(k) ~= "number" then
            if tonumber(k) then
                renames[#renames + 1] = k
            else
                drops[#drops + 1] = k
            end
        end
    end
    for _, k in ipairs(renames) do
        local id = tonumber(k)
        if p.containers[id] == nil then
            p.containers[id] = p.containers[k]
            p.containers[k] = nil
        else
            drops[#drops + 1] = k
        end
    end
    for _, k in ipairs(drops) do
        p.containers[k] = nil
        if NS.Debug then NS.Debug("Migrate", "dropped container key %s", k) end
    end
end

-- Published for core/Database_Migrations.lua: MigrateV2 normalizes the keys before it reads them.
Database.NormalizeKeys = normalizeKeys

-- The preset a brand-new profile starts from (presets spec section 7): Simple, in Bars. The first-run
-- picker (settings/PresetPicker.lua) offers the others; closing it without a choice keeps this one.
local SEED_PRESET, SEED_LOOK = "simple", "bars"

--- Seed a brand-new profile with the Simple preset, once. An unseeded profile with no containers gets
--- the preset's containers, numbered from its own counter, its stack members attached to the ids
--- their heads took; an unseeded profile is then marked seeded either way, so deleting every
--- container never brings them back.
---
--- THE SAME WALK AS APPLYING THE PRESET. NS.PresetData.Build says what Simple creates on this screen
--- and NS.PresetData.Realize resolves each member's attach, exactly as modules/Presets.lua's Apply
--- does; only the writer differs. Apply's is NS.ContainerManager.Create, which is refused in combat,
--- announces, and writes the ACTIVE profile; this one writes `p`, the profile being prepared, at load
--- or on a profile event, before anything is built. With the profile empty, Create adds one thing of
--- its own: a container stated without a position, a stack member, is offset down the screen by its
--- id; seeded, it keeps the template's, which it never reads while it hangs from its head. Every
--- other field is the same: each Simple role states its fill, and the three names are distinct.
--- Peers are reached at call time (defaults/Presets.lua and modules/Presets.lua load after this file).
--- @return number  containers seeded
local function seedStarters(p)
    if p.seeded then return 0 end
    local seeded = 0
    local Data = NS.PresetData
    if next(p.containers) == nil and Data then
        local w, h
        if NS.Presets and NS.Presets.ParentSize then w, h = NS.Presets.ParentSize() end
        seeded = Data.Realize(Data.Build(SEED_PRESET, SEED_LOOK, w, h), nil, function(o)
            local id = p.nextContainerId or 1
            p.nextContainerId = id + 1
            local c = merge(copy(NS.CONTAINER_TEMPLATE), o)
            c.id = id
            p.containers[id] = c
            p.containerOrder[#p.containerOrder + 1] = id
            return id
        end)
    end
    p.seeded = true
    return seeded
end

-- The nine WoW points, as a set.
local KNOWN_POINT = {}
for _, point in ipairs(NS.Constants.POINTS) do KNOWN_POINT[point] = true end
local POINT_KEYS = { "childPoint", "relPoint" }

--- Drop a stored attach point on container `c` that is not one of the nine WoW points (batch 11
--- G2): hand-edited or imported data reads as Automatic rather than reaching SetPoint.
local function normalizeAttach(c)
    local at = c.attach
    if type(at) ~= "table" then return end
    for _, key in ipairs(POINT_KEYS) do
        local v = at[key]
        if v ~= nil and not KNOWN_POINT[v] then
            if NS.Debug then NS.Debug("Migrate", "container %s: unknown attach %s '%s' read as Automatic", c.id, key, v) end
            at[key] = nil
        end
    end
end

--- Backfill every stored container from the template and stamp its id from its key. An entry that
--- is not a table is dropped: clearing a key while `pairs` walks the table is allowed in Lua, only
--- adding one is not.
--- @return number  the largest id kept, or 0
local function backfillContainers(p)
    local maxId = 0
    for id, c in pairs(p.containers) do
        if type(c) == "table" then
            Database.Backfill(c, NS.CONTAINER_TEMPLATE, true)
            c.id = id
            normalizeAttach(c)
            if id > maxId then maxId = id end
        else
            p.containers[id] = nil
        end
    end
    return maxId
end

--- Rebuild `containerOrder` to hold exactly the ids that exist: dangling and duplicate ids dropped,
--- orphans appended in id order.
local function rebuildOrder(p)
    local seen, order = {}, {}
    for _, id in ipairs(p.containerOrder) do
        id = tonumber(id)
        if id and p.containers[id] and not seen[id] then
            seen[id] = true
            order[#order + 1] = id
        end
    end
    local orphans = {}
    for id in pairs(p.containers) do
        if not seen[id] then
            orphans[#orphans + 1] = id
        end
    end
    table.sort(orphans)
    for _, id in ipairs(orphans) do
        order[#order + 1] = id
    end
    p.containerOrder = order
end

--- Put a profile's registry into a shape every reader can trust: every stored container backfilled
--- from the template, `containerOrder` holding exactly the ids that exist (orphans appended, dangling
--- ids dropped), and — on a brand-new profile — the starter containers seeded once.
--- Idempotent: a second call changes nothing.
--- @return number  containers seeded by this call
function Database.PrepareProfile(p)
    if type(p) ~= "table" then return 0 end
    p.containers = p.containers or {}
    p.containerOrder = p.containerOrder or {}

    local seeded = seedStarters(p)
    normalizeKeys(p)
    local maxId = backfillContainers(p)
    if (p.nextContainerId or 1) <= maxId then p.nextContainerId = maxId + 1 end
    rebuildOrder(p)
    Database.FollowSkin(p)
    -- The seed as written, for the first-run picker's no-confirm Replace (modules/Presets.lua).
    if seeded > 0 and NS.Presets and NS.Presets.RecordSeed then NS.Presets.RecordSeed(p) end
    return seeded
end

-- ---------------------------------------------------------------------------
-- AceDB and migrations
-- ---------------------------------------------------------------------------

function NS.InitDB()
    local AceDB = LibStub and LibStub("AceDB-3.0", true)
    if AceDB then
        NS.db = AceDB:New("AuraMasterDB", NS.defaults, true)
        -- A profile switch, copy or reset re-prepares the registry and rebuilds every container.
        if NS.db.RegisterCallback then
            NS.db.RegisterCallback(NS, "OnProfileChanged", function() NS.OnProfileChanged() end)
            -- Each is traced by its own handler, in the event's words (debug-logging-§10). AceDB
            -- hands OnProfileCopied the SOURCE profile's key.
            NS.db.RegisterCallback(NS, "OnProfileCopied", function(_, _, source) NS.OnProfileCopied(source) end)
            NS.db.RegisterCallback(NS, "OnProfileReset", function() NS.OnProfileReset() end)
            -- Before a switch, while the profile being left is still the active one (no rebuild).
            NS.db.RegisterCallback(NS, "OnProfileShutdown", function() NS.OnProfileShutdown() end)
            -- At PLAYER_LOGOUT (a /reload too), before SavedVariables are written.
            NS.db.RegisterCallback(NS, "OnDatabaseShutdown", function() NS.OnDatabaseShutdown() end)
        end
    end
    -- Soft fallback when AceDB is absent: a db-shaped table over the raw SavedVariables global, so
    -- the addon still loads and still answers its CLI (savedvariables-§1).
    if not NS.db then
        AuraMasterDB = AuraMasterDB or {}
        AuraMasterDB.profile = AuraMasterDB.profile or {}
        AuraMasterDB.global = AuraMasterDB.global or {}
        Database.Backfill(AuraMasterDB.profile, NS.defaults.profile, true)
        Database.Backfill(AuraMasterDB.global, NS.defaults.global, true)
        NS.db = { profile = AuraMasterDB.profile, global = AuraMasterDB.global }
    end
    NS.RunMigrations()
end

--- Run `fn(profile, name)` over every stored profile: AceDB's raw store (`db.sv.profiles`, the
--- inactive ones included), or the no-AceDB fallback's one profile. Sorted, so the log is stable.
---
--- PUBLISHED because the schema ladder is no longer its only caller (issue #10 checkpoint 5).
--- `Cat.DeleteUserCategory` has to reach the same set of profiles a migration does -- a deleted
--- category's `filter.categories.<key>` sits in the containers of profiles nobody is logged into --
--- and a second walk written to look like this one would drift on exactly the case that matters:
--- the fallback branch below, which is the whole of the headless harness and of a client whose
--- AceDB failed to load. The local name is kept so the ladder's steps read as they did.
--- @param db table  NS.db, or anything carrying `sv.profiles` or `profile`
--- @param fn function  fn(profile, name)
function Database.EachProfile(db, fn)
    local store = type(db.sv) == "table" and db.sv.profiles
    if type(store) ~= "table" then
        if type(db.profile) == "table" then fn(db.profile, "Default") end
        return
    end
    local names = {}
    for name in pairs(store) do
        names[#names + 1] = name
    end
    table.sort(names, function(a, b) return tostring(a) < tostring(b) end)
    for _, name in ipairs(names) do
        if type(store[name]) == "table" then fn(store[name], name) end
    end
end

local eachProfile = Database.EachProfile

-- The account-wide schema ladder, in order, one row per version. v1 is the shape the addon shipped
-- with; each stored-shape change adds a row here in the same change (toc-file-§2). Containers live in
-- every profile, so a step walks them all, not only the active one: that is savedvariables-§1's
-- per-profile rule (v2.65.0), a profile-scoped step runs over every stored profile in the raw
-- `db.sv.profiles` and is never gated by the account-wide stamp alone. Every step is also
-- idempotent against a fresh default profile, because a fresh install (stamp 0) runs all of them,
-- and so does an account whose stamp AceDB stripped at logout for equalling the default.
--
-- THE LADDER LOGS THROUGH NS.DebugLog.DebugAtEnable, NOT THE GATED NS.Debug. The runner runs only
-- from NS:InitDB at OnInitialize, while NS.State.debug is still false, so a gated line here never
-- lands; the at-enable queue holds it and writes it after the [Init] summary when logging is turned
-- on (debug-logging-§8 Lifecycle coverage: a schema migration is a MUST line). The climb's one summary
-- goes there, a failed step's error, the starter seed, and a step's per-profile line when that step
-- changed the profile. A step hands its line to `note`, and climbLadder writes what is worth writing
-- (traceClimb): a new account climbs every step and changes nothing, and a line per step overflowed
-- the queue's bound (lib.AT_ENABLE_MAX) with the newest steps, the ones worth reading, dropped. The
-- per-container lines in the MigrateVn bodies stay on NS.Debug, because each step's line counts them.

-- What the step running now has to say: { name = <profile>, <fmt>, ... }. Emptied per step.
local stepNotes = {}

--- A step's line for profile `name`, kept until the step is known to have changed that profile.
local function note(name, ...)
    stepNotes[#stepNotes + 1] = { name = name, n = select("#", ...), ... }
end

local SCHEMA_STEPS = {
    { to = 2, apply = function(db)
        eachProfile(db, function(p, name)
            local n = Database.MigrateV2(p)
            note(name, "v2 profile '%s': spell lists, dispel colors, healing and strata over %s container(s)", name, n)
        end)
    end },
    { to = 3, apply = function(db)
        eachProfile(db, function(p, name)
            local n = Database.MigrateV3(p)
            note(name, "v3 profile '%s': category whitelist lift and weaponEnchants over %s container(s)", name, n)
        end)
    end },
    { to = 4, apply = function(db)
        -- R-8..R-11 retired; NS.Print (not just NS.Debug, which a player may never have enabled) is
        -- the one place a lost container is actually told about — one consolidated line for the whole
        -- migration pass, not one per profile, so a player with several affected containers sees a
        -- single, plain notice rather than a burst of chat spam. Structurally one-shot already: the
        -- schema-version gate below never re-runs this step once `schemaVersion` reaches 4.
        local allLost = {}
        eachProfile(db, function(p, name)
            local converted, lost, lostList = Database.MigrateV4(p)
            note(name, "v4 profile '%s': 'Only these categories' retired -- %s container(s) moved to Uncategorized = Hide, %s lost the capability", name, converted, lost)
            for _, entry in ipairs(lostList) do
                allLost[#allLost + 1] = ("%s (%s, profile '%s')"):format(
                    tostring(entry.name or entry.id), tostring(entry.auraType), tostring(name))
            end
        end)
        local lostCount = #allLost
        if lostCount > 0 and NS.Print then
            NS.Print(NS.L["The retired 'Only these categories' setting could not be carried over for: %s. These containers now draw their ordinary catch-all again, the same as any container that never used it."]:format(table.concat(allLost, ", ")))
        end
    end },
    { to = 5, apply = function(db)
        eachProfile(db, function(p, name)
            local n = Database.MigrateV5(p)
            note(name, "v5 profile '%s': the Weapon enchants aura type retired -- %s container(s) now show only the Weapon enchants category", name, n)
        end)
    end },
    { to = 6, apply = function(db)
        eachProfile(db, function(p, name)
            local n = Database.MigrateV6(p)
            note(name, "v6 profile '%s': the user-category store stamped -- %s category(ies) already stored", name, n)
        end)
    end },
    { to = 7, apply = function(db)
        eachProfile(db, function(p, name)
            local n = Database.MigrateV7(p)
            note(name, "v7 profile '%s': Consumables retired; Group buffs, Stances and Racials seeded over %s container(s)", name, n)
        end)
    end },
    { to = 8, apply = function(db)
        eachProfile(db, function(p, name)
            local n, fit = Database.MigrateV8(p)
            note(name, "v8 profile '%s': the old 0/-4 attach offset reset on %s container(s) attached to another; Size to fit stamped off on %s Text container(s)", name, n, fit)
        end)
    end },
    { to = 9, apply = function(db)
        eachProfile(db, function(p, name)
            local removed, stamped, reset = Database.MigrateV9(p)
            note(name, "v9 profile '%s': Size to fit removed from %s bars or icons container(s); attach side stamped after-start on %s; the old 0/-4 offset reset on %s screen container(s)", name, removed, stamped, reset)
        end)
    end },
    { to = 10, apply = function(db)
        eachProfile(db, function(p, name)
            local stamped, reset = Database.MigrateV10(p)
            note(name, "v10 profile '%s': attach side stamped after-start on %s container(s); the old 0/-4 offset reset on %s screen container(s)", name, stamped, reset)
        end)
    end },
    { to = 11, apply = function(db)
        eachProfile(db, function(p, name)
            local dropped, converted = Database.MigrateV11(p)
            note(name, "v11 profile '%s': attach side dropped to Automatic on %s container(s); converted to points on %s", name, dropped, converted)
        end)
    end },
    { to = 12, apply = function(db)
        eachProfile(db, function(p, name)
            local n = Database.MigrateV12(p)
            note(name, "v12 profile '%s': Soft CC split into CC Root and CC Snare on %s container(s)", name, n)
        end)
    end },
    { to = 13, apply = function(db)
        -- The one-time HUD reset onto the skin (O2): Database.MigrateV13 says what it moves and why
        -- the companions are seeded before ResetToSkin.
        local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
        local resetToSkin = Skin and type(Skin.ResetToSkin) == "function" and Skin.ResetToSkin or nil
        eachProfile(db, function(p, name)
            local n = Database.MigrateV13(p, resetToSkin)
            note(name, "v13 profile '%s': fonts and bar textures put back on the skin on %s container(s)", name, n)
        end)
    end },
    { to = 14, apply = function(db)
        -- Font flags onto From skin (LibKa0s v1.82.0, ruling D-07): Database.MigrateV14.
        eachProfile(db, function(p, name)
            local n = Database.MigrateV14(p)
            note(name, "v14 profile '%s': Font flags moved to From skin on %s text block(s)", name, n)
        end)
    end },
    { to = 15, apply = function(db)
        -- The player's own faces back off the skin (ruling D-15): Database.MigrateV15, against each
        -- profile's own skin's HUD face, resolved through the library (Ka0s Default's without it).
        local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
        local function hudFace(p)
            local key = type(p.skin) == "table" and p.skin.skin or nil
            if Skin and type(Skin.ResolveSkin) == "function" then
                local tokens = Skin:ResolveSkin(key or NS.DEFAULT_SKIN or "ka0s")
                if type(tokens) == "table" and type(tokens["hud.font"]) == "string" then return tokens["hud.font"] end
            end
            return Database.DEFAULT_HUD_FACE
        end
        eachProfile(db, function(p, name)
            local n = Database.MigrateV15(p, hudFace(p))
            note(name, "v15 profile '%s': Use the skin's font turned off on %s text block(s) with a face of their own", name, n)
        end)
    end },
    { to = 16, apply = function(db)
        -- Colors, borders and shadow onto the skin (the owner's rulings of 2026-11-01), recorded per
        -- profile: Database.FollowSkin.
        eachProfile(db, function(p, name)
            -- A profile not seeded yet (a new account's) had nothing to move: it gets the record alone.
            if Database.FollowSkin(p) and p.seeded then
                note(name, "v16 profile '%s': put on the skin", name)
            end
        end)
    end },
    { to = 17, apply = function(db)
        -- Defaults moved off the skin (SF-AM-1..3): Database.MigrateV17 moves old defaults, not picks.
        eachProfile(db, function(p, name)
            local n = Database.MigrateV17(p)
            if n > 0 then
                note(name, "v17 profile '%s': %s value(s) moved to the new defaults", name, n)
            end
        end)
    end },
    { to = 18, apply = function(db)
        -- LibKa0s v1.85.0 deleted Ka0s Friz Quadrata TT (R3-L7); a stored pick of it moves to Ka0s
        -- Ubuntu, WoW Default's face now (R3-FRIZ): Database.RetireFonts.
        eachProfile(db, function(p, name)
            local n = Database.RetireFonts(p)
            if n > 0 then
                note(name, "v18 profile '%s': %s font pick(s) moved to Ka0s Ubuntu", name, n)
            end
        end)
    end },
    { to = 19, apply = function(db)
        -- The first-run preset picker is for new profiles only (presets spec section 9): every profile
        -- already seeded is marked as having seen it, and keeps its containers. Keyed on `seeded`, not
        -- on the stamp, because a fresh install climbs the whole ladder before its first seeding and
        -- must still see the picker: Database.MigrateV19.
        eachProfile(db, function(p, name)
            local n = Database.MigrateV19(p)
            if n > 0 then
                note(name, "v19 profile '%s': marked as having seen the preset picker", name)
            end
        end)
    end },
    { to = 20, apply = function(db)
        -- "At the cursor" left the aura tooltip position (AD-92-AM, option B): Database.MigrateV20.
        eachProfile(db, function(p, name)
            local n = Database.MigrateV20(p)
            if n > 0 then
                note(name, "v20 profile '%s': %s tooltip position(s) moved from At the cursor to Below, to the left", name, n)
            end
        end)
    end },
    -- Retired (owner, 2026-11-22): v21 put six colors on the skin. The stamp alone climbs, so an
    -- account that has not run it yet is never moved; v22 repairs one that has.
    { to = 21, apply = function() end },
    { to = 22, apply = function(db)
        -- The six colors v21 put on the skin go back to their own: Database.RestoreOwnColors.
        eachProfile(db, function(p, name)
            local n = Database.RestoreOwnColors(p)
            if n > 0 then
                note(name, "v22 profile '%s': %s color(s) back off the skin", name, n)
            end
        end)
    end },
    { to = 23, apply = function(db)
        -- The owner's 2026-11-23 preset restack, recolor and 240-wide bars, carried into what an older
        -- preset wrote and the player has not changed: Database.RestackPresets. It reads the parent's
        -- size for the widths the old builder wrote on it, as the first-run seeding does.
        local W, H
        if NS.Presets and NS.Presets.ParentSize then W, H = NS.Presets.ParentSize() end
        eachProfile(db, function(p, name)
            local n, notes = Database.RestackPresets(p, W, H)
            if n > 0 or #notes > 0 then
                note(name, "v23 profile '%s': %s preset field(s) restacked, recolored or resized, %s left as the player set them", name, n, #notes)
            end
        end)
    end },
    { to = 24, apply = function(db)
        -- The owner's second 2026-11-23 change (the special roles' #393939, the far pair turned
        -- round), its own step because a client may already have stamped v23: Database.TurnFarPair.
        local W, H
        if NS.Presets and NS.Presets.ParentSize then W, H = NS.Presets.ParentSize() end
        eachProfile(db, function(p, name)
            local n, notes = Database.TurnFarPair(p, W, H)
            if n > 0 or #notes > 0 then
                note(name, "v24 profile '%s': %s preset field(s) recolored or re-anchored, %s left as the player set them", name, n, #notes)
            end
        end)
    end },
    { to = 25, apply = function(db)
        -- The owner's 2026-11-26 request: a preset's icon rows draw no time text, carried into what an
        -- older preset wrote where the player has not turned it off: Database.HidePresetIconTime.
        eachProfile(db, function(p, name)
            local n = Database.HidePresetIconTime(p)
            if n > 0 then
                note(name, "v25 profile '%s': time text hidden on %s preset icon container(s)", name, n)
            end
        end)
    end },
}

--- Current schema version: the last step's `to`, or 0 (the defaults' "never migrated" stamp).
function Database.CurrentSchemaVersion()
    local last = SCHEMA_STEPS[#SCHEMA_STEPS]
    return last and last.to or 0
end

--- The runner's target (savedvariables-§1): the stamp a fully migrated account carries.
NS.SCHEMA_VERSION = Database.CurrentSchemaVersion()

--- A deep copy that keeps each table's metatable (AceDB's defaults ride on it), so a restored table
--- reads as it did before the step.
local function snapshotTable(t)
    local out = {}
    for k, v in next, t do
        out[k] = type(v) == "table" and snapshotTable(v) or v
    end
    return setmetatable(out, getmetatable(t))
end

--- Put `snap`'s contents back into `t` IN PLACE: `t` stays the table AceDB handed out as
--- NS.db.profile / NS.db.global, which every module already holds.
local function restoreInPlace(t, snap)
    local keys = {}
    for k in next, t do keys[#keys + 1] = k end
    for _, k in ipairs(keys) do rawset(t, k, nil) end
    for k, v in next, snap do rawset(t, k, v) end
end

--- What one step can write: every stored profile (or the fallback's one), and the global. Taken
--- before the step, put back if it raises, so a step is all or nothing.
local function takeStepSnapshot(db)
    local s = { global = type(db.global) == "table" and snapshotTable(db.global) or nil }
    local store = type(db.sv) == "table" and db.sv.profiles
    if type(store) == "table" then
        s.store, s.profiles = store, {}
        for name, p in pairs(store) do s.profiles[name] = { live = p, copy = type(p) == "table" and snapshotTable(p) or p } end
    elseif type(db.profile) == "table" then
        s.profile = snapshotTable(db.profile)
    end
    return s
end

local function restoreStepSnapshot(db, s)
    if s.global then restoreInPlace(db.global, s.global) end
    if s.store then
        for name in pairs(s.store) do
            if not s.profiles[name] then s.store[name] = nil end
        end
        for name, e in pairs(s.profiles) do
            if type(e.live) == "table" then restoreInPlace(e.live, e.copy) end
            s.store[name] = e.live
        end
    elseif s.profile then
        restoreInPlace(db.profile, s.profile)
    end
end

--- Whether two stored values hold the same content.
local function sameContent(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k, v in next, a do
        if not sameContent(v, rawget(b, k)) then return false end
    end
    for k in next, b do
        if rawget(a, k) == nil then return false end
    end
    return true
end

--- Move the finished step's notes into `kept`, those of the profiles it changed (snapshot `s` against
--- what is stored now). Answers whether any was.
local function keepNotes(db, s, kept)
    local before, same = #kept, {}
    for _, line in ipairs(stepNotes) do
        local e = s.profiles and s.profiles[line.name]
        local live, was = e and e.live or db.profile, e and e.copy or s.profile
        if same[line.name] == nil then same[line.name] = sameContent(live, was) end
        if not same[line.name] then kept[#kept + 1] = line end
    end
    stepNotes = {}
    return #kept > before
end

-- The most step lines one climb writes; the at-enable queue is shared with every other login line.
local STEP_LINES_MAX = 20

--- The climb in the log: one summary, then the lines in `kept`, the newest when there are too many.
local function traceClimb(from, to, steps, changed, kept)
    local Dl = NS.DebugLog
    if not Dl or steps == 0 then return end
    if changed == 0 then
        Dl.DebugAtEnable("Migrate", "v%s -> v%s: %s step(s), nothing to change", from, to, steps)
        return
    end
    Dl.DebugAtEnable("Migrate", "v%s -> v%s: %s step(s), %s of them changed something", from, to, steps, changed)
    local first = math.max(1, #kept - STEP_LINES_MAX + 1)
    if first > 1 then Dl.DebugAtEnable("Migrate", "%s earlier step line(s) left out", first - 1) end
    for i = first, #kept do
        Dl.DebugAtEnable("Migrate", unpack(kept[i], 1, kept[i].n))
    end
end

--- Climb the ladder from `g.schemaVersion`. The runner owns the stamp and advances it only past a
--- step that returned without raising. A step is ALL OR NOTHING: every profile and the global are
--- snapshotted before it and put back, in place, if it raises, so the failure line's "your settings
--- were left as they were" is true and the retry at the next load starts from the same state. The
--- climb stops with the stamp where it was, and the log gets the error the chat line gave. Answers
--- true when every step the stamp had not passed ran clean.
local function climbLadder(g)
    -- 0, not the current version: AceDB backfills the declared default onto a legacy account with
    -- no stamp and strips a stored stamp equal to it at logout, and 0 is safe against both.
    g.schemaVersion = g.schemaVersion or 0
    local from, steps, changed, kept = g.schemaVersion, 0, 0, {}
    stepNotes = {}
    for _, step in ipairs(SCHEMA_STEPS) do
        if g.schemaVersion < step.to then
            local snap = takeStepSnapshot(NS.db)
            local ok, err = pcall(step.apply, NS.db)
            if not ok then
                restoreStepSnapshot(NS.db, snap)
                NS.Printf(NS.L["%s: migration to schema v%s failed; your settings were left as they were. %s"],
                    NS.name, step.to, err)
                traceClimb(from, g.schemaVersion, steps, changed, kept)
                if NS.DebugLog then
                    NS.DebugLog.DebugAtEnable("Migrate", "v%s -> v%s failed, settings put back: %s", g.schemaVersion,
                        step.to, err)
                end
                return false
            end
            steps = steps + 1
            if keepNotes(NS.db, snap, kept) then changed = changed + 1 end
            g.schemaVersion = step.to
        end
    end
    traceClimb(from, g.schemaVersion, steps, changed, kept)
    return true
end

function NS.RunMigrations()
    local g = NS.db and NS.db.global
    if not g then return end
    -- A preset preview a /reload or a crash interrupted (modules/Presets.lua): every profile's
    -- snapshot is put back BEFORE the ladder, so a snapshot taken under an older schema is migrated
    -- with its profile, and before anything is built.
    if NS.Presets and NS.Presets.RestoreStaleSnapshots then NS.Presets.RestoreStaleSnapshots() end
    -- A failed step leaves the stamp alone, and the rest of the load still runs below, so the addon
    -- loads on whatever the completed steps left.
    climbLadder(g)
    g.timedSpells = g.timedSpells or {}
    -- THE USER-CATEGORY SYNC RUNS AFTER THE WHOLE LADDER AND BEFORE PrepareProfile, and neither half
    -- of that is cosmetic (issue #10 checkpoint 3).
    --
    -- After the ladder, because materializing user definitions makes `Cat.IsSpellCategory`
    -- PROFILE-DEPENDENT, and `MigrateV2`'s `rekeyEdits` (core/Database_Migrations.lua) asks it. A v2
    -- profile cannot contain user keys, so the answer is the same either way today -- but moving this
    -- call earlier would quietly make a v2 migration's result depend on the active profile's user
    -- categories, which is not a dependency a migration may have.
    --
    -- Before PrepareProfile, because its `backfillContainers` is what stamps the template's newly
    -- added category keys into every stored container -- exactly the mechanism `Cat.DefaultStates`'
    -- own comment (defaults/Categories.lua) promises for a key added in a later version.
    NS.Categories.SyncUserCategories(NS.db.profile)
    local seeded = Database.PrepareProfile(NS.db.profile)
    if seeded > 0 and NS.DebugLog then NS.DebugLog.DebugAtEnable("Migrate", "seeded %s container(s) from the Simple preset", seeded) end
end
