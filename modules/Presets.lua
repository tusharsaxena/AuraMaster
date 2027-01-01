local _, NS = ...

-- modules/Presets.lua -- applying a container preset (spec
-- docs/superpowers/specs/2026-11-14-auramaster-presets-design.md, sections 3 and 5).
--
-- ONE WRITER, AND IT WRITES NOTHING ITSELF (architecture-§5). defaults/Presets.lua's pure builder says
-- what a preset creates; this file turns that into registry writes through the registry's own
-- writers: NS.ContainerManager.Create and Delete for the containers, NS.Categories.CreateUserCategory
-- for Advanced's two custom categories. It never assigns into the profile's containers, its order, its
-- id counter or its custom categories (tests/test_presets_apply.lua holds it to that).
--
-- REPLACE AND ADD. Replace deletes every container, then creates the preset's; Add creates them after
-- the player's own, ContainerManager.Create giving a name already in use a " (2)" suffix. A stack
-- member attaches to the id Create returned for the container above it, so Add over a profile that
-- already holds those names still chains to the new containers. Empty in Replace deletes every
-- container; Empty in Add is refused (it would add nothing).
--
-- CUSTOM CATEGORIES ARE REUSED. The builder states Advanced's two custom categories under the
-- placeholder keys SPECIAL_PLAYER and SPECIAL_TARGET; ResolveCustom maps each to a custom category of
-- the same name and aura type the profile already has, or creates it, and the writer stores the real
-- key. Re-applying Advanced keeps the categories and the spell lists the player filled. The builder is
-- handed the keys chosen, so a second category of the same name is hidden like any other custom one
-- in a container that shows only some categories.
--
-- Refused in combat before anything is written: a Replace that deleted first and then met Create's own
-- refusal would leave the profile half-changed. Peers are reached at call time.

NS.Presets = NS.Presets or {}
local Presets = NS.Presets

local L = NS.L

local MODES = { replace = true, add = true }
local PICKER_PATH = "presets.pickerSeen"
-- The account's latch, in the global store (presets spec section 18.5).
local ACCOUNT_PICKER_PATH = "global.presets.pickerSeen"

local function debug(fmt, ...)
    if NS.Debug then NS.Debug("Presets", fmt, ...) end
end

--- Whether `name` is a preset and `look` one of its styles.
local function known(name, look)
    local Data = NS.PresetData
    local isName, isLook = false, false
    for _, n in ipairs(Data.NAMES) do isName = isName or n == name end
    for _, l in ipairs(Data.LOOKS) do isLook = isLook or l == look end
    return isName and isLook
end

--- Why `name`, `look`, `mode` cannot be applied now, or nil when they can. The message is a
--- player-facing line; `gray` marks a refusal the caller prints gray (ContainerManager.Create's shape);
--- `why` is the log's word for it.
--- @return string|nil message, boolean|nil gray, string|nil why
local function refusal(name, look, mode)
    if InCombatLockdown() then
        return L["cannot apply a preset during combat — its containers would not be drawn or placed until combat ends"],
            true, "in combat"
    end
    if not (NS.db and NS.db.profile) then return L["No profile is loaded."], nil, "no profile is loaded" end
    if not known(name, look) then return L["No such preset."], nil, "no such preset or style" end
    if not MODES[mode] then return L["A preset either replaces your containers or adds to them."], nil, "no such mode" end
    if name == "empty" and mode == "add" then
        return L["The Empty preset has no containers to add."], nil, "Empty has nothing to add"
    end
    return nil
end

--- The log's line for an act on preset `name` that did not happen: `what` is "apply" or "preview".
--- The picker writes its own combat refusals through it too (settings/PresetPicker.lua).
function Presets.NoteRefused(what, name, look, mode, why)
    debug("%s %s (%s, %s) refused: %s", what, name, look, mode, why)
end

--- The key of the custom category placeholder `customKey` (NS.PresetData.CUSTOM) stands for: a custom
--- category of the same name (any case) and aura type the profile already has, used as is with its
--- spell list, or else one created through the custom-category writer. Nil for a key that is not a
--- placeholder, or when the writer refuses (then with its reason).
--- @param customKey string
--- @return string|nil key, string|nil reason, boolean|nil made  whether it was created now
function Presets.ResolveCustom(customKey)
    local Data = NS.PresetData
    local spec = Data.CUSTOM[customKey]
    if not spec then return nil end
    for _, def in ipairs(NS.Categories.For(spec.auraType)) do
        if def.userCategory and Data.CustomKeyOf(def) == customKey then return def.key end
    end
    local key, reason = NS.Categories.CreateUserCategory(L[spec.nameKey], spec.auraType)
    return key, reason, key ~= nil or nil
end

--- Every placeholder preset `name` names, resolved: [placeholder] = key, and how many had to be made.
--- Nil and a reason when one cannot be.
local function resolveAll(name)
    local keys, made = {}, 0
    if not NS.PresetData.CreatesCustom(name) then return keys, made end
    local order = {}
    for customKey in pairs(NS.PresetData.CUSTOM) do order[#order + 1] = customKey end
    table.sort(order)   -- SPECIAL_PLAYER, then SPECIAL_TARGET: created in a stable order
    for _, customKey in ipairs(order) do
        local key, reason, new = Presets.ResolveCustom(customKey)
        if not key then return nil, reason or L["No profile is loaded."] end
        keys[customKey] = key
        if new then made = made + 1 end
    end
    return keys, made
end

--- Delete every container through the registry writer, the last created first, so a stack's members
--- go before the container they attach to. Answers how many it deleted.
local function deleteAll()
    local ids = {}
    for _, c in ipairs(NS.Database.GetContainers()) do ids[#ids + 1] = c.id end
    for i = #ids, 1, -1 do NS.ContainerManager.Delete(ids[i]) end
    return #ids
end

--- The parent's size, as the builder reads it: nil when UIParent cannot be read. Published for
--- core/Database.lua's first-run seeding, which builds the Simple preset on the same parent.
--- @return number|nil width, number|nil height
function Presets.ParentSize()
    local parent = _G.UIParent
    if not (parent and parent.GetWidth and parent.GetHeight) then return nil, nil end
    return parent:GetWidth(), parent:GetHeight()
end

--- Create every spec in order through the registry writer (NS.PresetData.Realize walks them).
--- @return number|nil created, string|nil message
local function createAll(specs, keys)
    return NS.PresetData.Realize(specs, keys, NS.ContainerManager.Create)
end

--- The one line a written preset leaves (debug-logging-§9): the registry writer writes none per
--- container inside a batch, so this names the ids. They run together: the profile's counter hands
--- them out in order.
local function traceWritten(name, look, mode, deleted, created, made)
    if not NS.State.debug then return end
    local order = NS.db.profile.containerOrder
    local ids = created > 0 and (" (#%s-#%s)"):format(order[#order - created + 1], order[#order]) or ""
    local cats = made > 0 and (", %s custom category(ies) made"):format(made) or ""
    debug("applied %s (%s, %s): %s deleted, %s created%s%s", name, look, mode, deleted, created, ids, cats)
end

--- Write preset `name` over the registry as it stands, a preview's containers included: Apply's
--- body, and what BeginPreview writes once its snapshot is taken. Refusals are the caller's.
local function writeBody(name, look, mode)
    local keys, made = resolveAll(name)
    if not keys then return nil, made end   -- `made` carries the reason here
    local deleted = (mode == "replace") and deleteAll() or 0
    local w, h = Presets.ParentSize()
    local specs = NS.PresetData.Build(name, look, w, h, keys)
    local created, msg = createAll(specs, keys)
    if not created then return nil, msg end
    traceWritten(name, look, mode, deleted, created, made)
    return true
end

--- The write as one registry change (ContainerManager.Batch): one sync, one font prime and one
--- CONTAINERS_CHANGED for the whole preset, not one per container deleted or created.
local function write(name, look, mode)
    return NS.ContainerManager.Batch(writeBody, name, look, mode)
end

--- Apply preset `name` in style `look`: `mode` "replace" deletes every container first, "add" keeps
--- them. Returns true, or nil, a player-facing message and (for the combat refusal) true, the gray
--- flag ContainerManager.Create answers with. A refusal changes nothing.
---
--- A PREVIEW UP IS SETTLED FIRST, by a restore (EndPreview(false)), so the write lands on the
--- player's own containers and no snapshot outlives it: one left stored would put the player's old
--- containers back over this preset at the preview's next end (a surface's leave, a profile event, the
--- next login). Every caller gets this, whatever it checked when it asked.
--- @param name string  one of NS.PresetData.NAMES
--- @param look string  "bars" | "icons"
--- @param mode string  "replace" | "add"
--- @return boolean|nil ok, string|nil message, boolean|nil gray
function Presets.Apply(name, look, mode)
    local msg0, gray0, why = refusal(name, look, mode)
    if msg0 then
        Presets.NoteRefused("apply", name, look, mode, why)
        return nil, msg0, gray0
    end
    if Presets.IsPreviewing() then
        local ok, msg, mgray = Presets.EndPreview(false)
        if not ok then return nil, msg, mgray end
        debug("apply %s ended the preview up first", name)
    end
    -- Timed for the debug console (performance-§13): the write's own frame; the applies land after.
    local timer = NS.OpenTimer and NS.OpenTimer("Preset apply", "transition")
    local ok, msg, wgray = write(name, look, mode)
    if timer then timer:Done(name) end
    if not ok then debug("apply %s (%s, %s) failed part-way: %s", name, look, mode, msg) end
    return ok, msg, wgray
end

-- ---------------------------------------------------------------------------
-- Preview on the real screen (spec section 6)
-- ---------------------------------------------------------------------------
--
-- WRITE AND SNAPSHOT. A preview is a Replace written into the profile, with test mode on so every
-- container fills with sample auras. Before the first one the registry and the custom categories are
-- snapshotted (ContainerManager.Snapshot) into the profile's own `presets.previewSnapshot`, so a
-- /reload, a disconnect or a crash mid-preview still gives the player their containers back: the next
-- login restores every snapshot it finds before the migration ladder runs, so a snapshot left in a
-- profile nobody is logged into is migrated with its profile. Picking again swaps the preset and keeps
-- the first snapshot, restoring it before the new preset is written, so each preview starts from the
-- player's own containers and categories and a kept one carries nothing of the last. Ending it unkept restores the snapshot exactly, ids included, through the
-- registry's own restore writer; keeping it in Replace drops the snapshot, and keeping it in Add
-- restores the snapshot and then adds the preset on top.
--
-- EVERY OTHER END RESTORES. A profile switch restores the profile just left, by the table the
-- preview was taken in, before anything rebuilds for the new one, so the snapshot never lands in the
-- new profile; a profile arrived at with a snapshot in it was interrupted and is restored too. Combat ends a preview by restoring: the
-- PLAYER_REGEN_DISABLED edge comes before lockdown, so the restore is applied in that handler; when
-- an apply would have to wait anyway (lockdown already up, auras secret) it is held to
-- PLAYER_REGEN_ENABLED, with test mode off at once either way. A stand-down (the switch, a performance
-- capture) restores too, and waits for combat's end the same way.

-- The preset on the screen in this session: { name, look, profile }, for an Add that keeps it and a
-- profile event that must restore the profile it was taken in. Nil when no preview is up; a snapshot
-- from an earlier session is restored at login, so the two agree.
local onScreen = nil
-- A preview combat started that could not be restored under lockdown: restored at combat's end.
local heldForCombat = false

--- The profile's `presets` table, this module's own key (spec section 9). defaults/Profile.lua gives
--- it `pickerSeen` and no `previewSnapshot` (present only while a preview is up); the table is made
--- here as well, so a profile AceDB has not backfilled yet still has somewhere to keep a snapshot.
local function profilePresets()
    local p = NS.db and NS.db.profile
    if not p then return nil end
    if type(p.presets) ~= "table" then p.presets = {} end
    return p.presets
end

local function stopTestMode(why)
    if NS.State and NS.State.testMode then NS.Preview.SetTestMode(false, why) end
end

--- Restore `store`'s snapshot into profile `p` and forget it. `quiet` as ContainerManager.RestoreSnapshot.
local function restoreInto(p, store, quiet)
    NS.ContainerManager.RestoreSnapshot(store.previewSnapshot, p, quiet)
    store.previewSnapshot = nil
end

--- Whether a preset is being previewed: the active profile holds a snapshot.
--- @return boolean
function Presets.IsPreviewing()
    local store = NS.db and NS.db.profile and NS.db.profile.presets
    return type(store) == "table" and store.previewSnapshot ~= nil
end

--- The preview this session put on the screen: its preset, its style and a token naming this one
--- preview (the stored snapshot, opaque to the caller), so a surface can tell the preview it started
--- from one another surface started after it. Nil while none is up.
--- @return string|nil name, string|nil look, table|nil token
function Presets.Previewed()
    if not (onScreen and Presets.IsPreviewing()) then return nil end
    return onScreen.name, onScreen.look, NS.db.profile.presets.previewSnapshot
end

--- Show preset `name` in style `look` on the real screen, in test mode, snapshotting the player's own
--- containers first. A second call restores that snapshot, keeps it, and writes the new preset. Refused, with
--- nothing changed, on the same grounds as Apply; a preset that fails part-way is undone by restoring.
--- @return boolean|nil ok, string|nil message, boolean|nil gray
function Presets.BeginPreview(name, look)
    local msg0, gray0, why = refusal(name, look, "replace")
    if msg0 then
        Presets.NoteRefused("preview", name, look, "replace", why)
        return nil, msg0, gray0
    end
    local store = profilePresets()
    if store.previewSnapshot == nil then
        store.previewSnapshot = NS.ContainerManager.Snapshot()
    else
        -- A swap starts from the player's own state, so a kept preset carries none of the previous
        -- preview's custom categories. The snapshot is restored by copy and stays stored.
        NS.ContainerManager.RestoreSnapshot(store.previewSnapshot, NS.db.profile)
    end
    local ok, msg, mgray = write(name, look, "replace")
    if not ok then
        restoreInto(NS.db.profile, store)
        onScreen = nil
        debug("preview %s (%s) failed, containers put back: %s", name, look, msg)
        stopTestMode("preset preview failed")
        return nil, msg, mgray
    end
    onScreen = { name = name, look = look, profile = NS.db.profile }
    NS.Preview.SetTestMode(true, "preset preview")
    debug("previewing %s (%s)", name, look)
    return true
end

--- End the preview. `keep` with `mode` "replace" keeps the preset as previewed; with "add" the
--- player's containers come back and the preset is added after them; not `keep` restores. Every
--- branch turns test mode off and clears the snapshot. Refused in combat (the restore and the add
--- rebuild frames), and with nothing previewed.
--- @return boolean|nil ok, string|nil message, boolean|nil gray
function Presets.EndPreview(keep, mode)
    if not Presets.IsPreviewing() then return nil, L["No preset is being previewed."] end
    if InCombatLockdown() then
        debug("end preview refused (in combat)")
        return nil, L["cannot end a preset preview during combat — your containers would not be rebuilt until combat ends"], true
    end
    if keep and not MODES[mode] then return nil, L["A preset either replaces your containers or adds to them."] end
    local shown, store = onScreen, profilePresets()
    if keep and mode == "add" and not shown then return nil, L["No preset is being previewed."] end
    if keep and mode == "replace" then store.previewSnapshot = nil else restoreInto(NS.db.profile, store) end
    onScreen, heldForCombat = nil, false
    -- Test mode goes with it, on the preview's own line: no `why`, so no [Preview] line beside it.
    stopTestMode()
    debug("preview ended (%s): %s containers", keep and mode or "restored", #NS.db.profile.containerOrder)
    local ok, msg, gray = true, nil, nil
    if keep and mode == "add" then ok, msg, gray = Presets.Apply(shown.name, shown.look, "add") end
    -- The first-run picker repaints from the screen: a preview combat or another surface ended is
    -- not left claiming to be up (settings/PresetPicker.lua). Reached at call time.
    if NS.RefreshPresetPicker then NS.RefreshPresetPicker() end
    return ok, msg, gray
end

--- Login: restore every snapshot a profile still holds, a preview a /reload or a crash interrupted.
--- Called by NS.RunMigrations before the ladder (core/Database.lua), so a snapshot taken under an
--- older schema is migrated with its profile, and before any container is built. Quiet: the sync
--- and the prepare that follow the ladder materialize and backfill what came back.
function Presets.RestoreStaleSnapshots()
    if not NS.db then return end
    NS.Database.EachProfile(NS.db, function(p, profileName)
        if type(p.presets) == "table" and p.presets.previewSnapshot ~= nil then
            restoreInto(p, p.presets, true)
            -- Held until logging starts (debug-logging-§8): this runs at login, before it can be on.
            if NS.DebugLog then
                NS.DebugLog.DebugAtEnable("Presets", "restored the preview snapshot left in profile '%s'", profileName)
            end
        end
    end)
end

--- A profile event (a switch, a copy or a reset), before anything rebuilds for the profile now
--- active. A preview this session showed is restored into the profile it was taken in: after a
--- switch that is the profile just left (AceDB keeps its table), so the snapshot never lands in the
--- new one; after a reset or a copy the snapshot went with the old contents and there is nothing to
--- put back. Then a snapshot the active profile arrived holding (a preview another session never
--- ended) is restored too. Quiet: core/AuraMaster.lua's prepareProfile syncs, prepares and rebuilds
--- after it.
function Presets.RestoreStaleSnapshot()
    local shown = onScreen
    onScreen, heldForCombat = nil, false
    if shown then
        stopTestMode("profile changed")
        local left = shown.profile
        if left ~= NS.db.profile and type(left.presets) == "table" and left.presets.previewSnapshot ~= nil then
            restoreInto(left, left.presets, true)
            debug("preview restored into the profile it was taken in")
        end
    end
    if not Presets.IsPreviewing() then return end
    restoreInto(NS.db.profile, NS.db.profile.presets, true)
    debug("restored the preview snapshot left in profile '%s'", NS.db:GetCurrentProfile())
end

--- Combat started (PLAYER_REGEN_DISABLED) with a preview up: restore now, or, when an apply would
--- have to wait, at combat's end. Test mode goes off at once either way. One line in chat.
--- The restore is APPLIED here, in the same handler, not left to the coalescing timer: that timer
--- fires on the next frame, when lockdown has begun and the apply is held to PLAYER_REGEN_ENABLED,
--- so the restored containers would be anchors with no engine for the whole fight. When an apply
--- must wait even now (lockdown already up, or auras secret), nothing is restored: the preview's
--- containers keep showing real auras through the fight and the restore runs when it ends.
function Presets.OnCombatStart()
    if not Presets.IsPreviewing() then return end
    local CM = NS.ContainerManager
    if not CM.MustDefer() and Presets.EndPreview(false) then
        CM.FlushPending()
        NS.Printf("%s", L["Preset preview ended: combat started, and your containers are back."])
        return
    end
    heldForCombat = true
    debug("restore held until combat ends")
    stopTestMode("combat started")
    NS.Printf("%s", L["Preset preview ended: combat started, and your containers come back when it ends."])
end

--- Combat ended (PLAYER_REGEN_ENABLED): a restore combat held runs now. core/AuraMaster.lua calls
--- this before its own regen flush, which applies what the restore queued.
function Presets.OnCombatEnd()
    if not heldForCombat then return end
    heldForCombat = false
    if Presets.IsPreviewing() then Presets.EndPreview(false) end
end

--- The addon stands down (core/LifecycleSetup.lua), so nothing is left to end what is up: a preview is
--- restored and test mode goes off, and the addon comes back showing live auras. Under lockdown the
--- restore waits, as it does for combat's start: OnCombatEnd runs it.
--- @return boolean  false when a restore is owed to combat's end
function Presets.StandDown()
    local owed = Presets.IsPreviewing() and not Presets.EndPreview(false)
    if owed then heldForCombat = true end
    stopTestMode("stood down")
    return not owed
end

-- ---------------------------------------------------------------------------
-- The first-run picker's latch (spec sections 7 and 9)
-- ---------------------------------------------------------------------------
--
-- Two latches, each a settings row (settings/General.lua, skipRender), so a write goes through the
-- seam and `/am get|set|reset` reaches both; settings/PresetPicker.lua reads and writes them here
-- rather than naming the paths itself.
--   * `presets.pickerSeen`, the profile's (the twin of skin.pickerSeen): a new, reset or copied
--     profile is offered the picker once.
--   * `global.presets.pickerSeen`, the account's (spec section 18.5): a player whose profiles were
--     made before the presets (the v19 step marked each one seen) is offered it exactly once, on
--     whatever profile is active. Every close sets both, so a brand-new install's first showing
--     counts for the account too and nobody sees it twice.

--- Whether the account has closed the first-run preset picker on any profile.
local function accountSeen()
    local g = NS.db and NS.db.global
    return type(g) == "table" and type(g.presets) == "table" and g.presets.pickerSeen == true
end

--- Whether the picker is owed nothing: the active profile and the account have both closed it.
--- True with no profile loaded, so nothing offers a picker before the store exists.
--- @return boolean
function Presets.PickerSeen()
    local p = NS.db and NS.db.profile
    if not p then return true end
    return type(p.presets) == "table" and p.presets.pickerSeen == true and accountSeen()
end

--- Record that the player closed the first-run preset picker, on the profile and the account, each
--- through the write seam. The seed's fingerprint goes with it: only a first-run showing reads it.
function Presets.MarkPickerSeen()
    local store = profilePresets()
    if not store then return end
    store.seedPrint = nil
    NS.SetByPath(PICKER_PATH, true)
    NS.SetByPath(ACCOUNT_PICKER_PATH, true)
end

-- ---------------------------------------------------------------------------
-- The untouched seed (spec section 5)
-- ---------------------------------------------------------------------------
--
-- The first-run picker skips the Replace confirm only while nothing of the player's would be lost:
-- the profile still holds exactly what the seed wrote. core/Database.lua's PrepareProfile records a
-- fingerprint of the seeded registry (`presets.seedPrint`, a number); SeedUntouched compares the
-- player's own containers against it. Any change since (a new container, a deleted one, an edited
-- field, a reorder) moves the fingerprint, and the picker asks. The record lives in the profile, so
-- a /reload with the picker still due keeps asking over a profile the player has since changed. A
-- profile with no record (seeded before v19, or holding containers before its seed ran) always asks.

local KEY_RANK = { boolean = 1, number = 2, string = 3 }

local function keyBefore(a, b)
    local ta, tb = type(a), type(b)
    if ta ~= tb then return (KEY_RANK[ta] or 9) < (KEY_RANK[tb] or 9) end
    if ta == "number" or ta == "string" then return a < b end
    return tostring(a) < tostring(b)
end

--- Append `v` to `out` as text, keys sorted. Numbers to three places, so a value read back from
--- the saved file reads the same.
local function serialize(v, out, depth)
    local t = type(v)
    if t == "number" then out[#out + 1] = string.format("%.3f", v); return end
    if t ~= "table" then out[#out + 1] = t:sub(1, 1) .. tostring(v); return end
    if depth > 16 then out[#out + 1] = "{?}"; return end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, keyBefore)
    out[#out + 1] = "{"
    for _, k in ipairs(keys) do
        serialize(k, out, depth + 1)
        out[#out + 1] = "="
        serialize(v[k], out, depth + 1)
        out[#out + 1] = ";"
    end
    out[#out + 1] = "}"
end

--- A 32-bit fingerprint of a registry's containers and their order.
--- @return number
function Presets.Fingerprint(containers, order)
    local out = {}
    serialize({ containers or {}, order or {} }, out, 0)
    local s, h = table.concat(out), 5381
    for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
    return h
end

--- Record profile `p`'s registry as the untouched seed: core/Database.lua's PrepareProfile, after
--- the seed and the backfill that follows it.
function Presets.RecordSeed(p)
    if type(p) ~= "table" then return end
    if type(p.presets) ~= "table" then p.presets = {} end
    p.presets.seedPrint = Presets.Fingerprint(p.containers, p.containerOrder)
end

--- Whether the player's own containers (the snapshot's while a preview is up) are still exactly
--- what the seed wrote.
--- @return boolean
function Presets.SeedUntouched()
    local store = NS.db and NS.db.profile and NS.db.profile.presets
    if type(store) ~= "table" or type(store.seedPrint) ~= "number" then return false end
    local own = store.previewSnapshot or NS.db.profile
    return Presets.Fingerprint(own.containers, own.containerOrder) == store.seedPrint
end

--- How many containers are the player's own: the snapshot's while a preview is up (the preview's are
--- not theirs), else the profile's. What a Replace confirm names.
--- @return number
function Presets.OwnContainerCount()
    local store = NS.db and NS.db.profile and NS.db.profile.presets
    local snap = type(store) == "table" and store.previewSnapshot or nil
    if snap then return #(snap.containerOrder or {}) end
    return #NS.Database.GetContainers()
end
