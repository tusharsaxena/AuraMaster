-- tests/test_debug_coverage_flows.lua — the debug coverage check of 2026-12-30
-- (docs/debug-coverage/2026-12-30/03_FIX_LIST.md, DC-1 to DC-16), asked of the real console: a flow
-- runs with logging on, and the lines it left in the buffer are what a bug report would hold. A flow
-- that repeats leaves one line, and with logging off nothing is put together for it.
-- tests/test_debug_coverage.lua holds the lines of the first pass.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local fresh = dofile("tests/fresh_env.lua")

--- An environment with logging on. The second answer reads, and forgets, what was written since it
--- was last called: `[Tag] text` lines, of the tags named or of all.
local function logging(opts)
    local NS, mocks = fresh(opts)
    NS.DebugLog:SetEnabled(true)
    local at = #NS.DebugLog.buffer
    local function take(...)
        local want, out, buf = { ... }, {}, NS.DebugLog.buffer
        for i = at + 1, #buf do
            local l = buf[i]:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("^[%d:]+ | ", "")
            local keep = #want == 0
            for _, tag in ipairs(want) do keep = keep or l:sub(1, #tag + 2) == "[" .. tag .. "]" end
            if keep then out[#out + 1] = l end
        end
        at = #buf
        return out
    end
    return NS, mocks, take
end

--- `lines` are exactly the ones given.
local function lines(got, ...)
    assertEqual(table.concat(got, "\n"), table.concat({ ... }, "\n"))
end

--- The first of `list` that holds `text`, or a failure that prints them all.
local function has(list, text)
    for _, l in ipairs(list) do
        if l:find(text, 1, true) then return l end
    end
    error("no line holds '" .. text .. "': " .. table.concat(list, " | "), 2)
end

--- None of `list` holds `text`.
local function lacks(list, text)
    for _, l in ipairs(list) do assertNil(l:find(text, 1, true), l) end
end

--- Run `fn` and answer how often a line inside one of `spans` ("file:from-to") called tostring,
--- string.format, table.concat or a string method that builds text.
local BUILDERS = { [tostring] = true, [string.format] = true, [table.concat] = true }
local function builtBy(fn, files)
    local n, where = 0, {}
    debug.sethook(function()
        local callee = debug.getinfo(2, "f")
        if not (callee and BUILDERS[callee.func]) then return end
        local caller = debug.getinfo(3, "Sln")
        local file = caller and (caller.source:gsub("^@", ""):gsub("^%./", ""))
        if file and files[file] and files[file](caller) then
            n = n + 1
            where[n] = file .. ":" .. caller.currentline
        end
    end, "c")
    local ok, err = pcall(fn)
    debug.sethook()
    assertTrue(ok, tostring(err))
    return n, table.concat(where, ", ")
end

--- A place on the screen for a mock frame the client would let an add-on anchor to.
local function plantFrame(mocks, name)
    local f = mocks.CreateFrame("Frame")
    f.IsForbidden = function() return false end
    f.GetObjectType = function() return "Frame" end
    mocks.__globals[name] = f
    return f
end

local function toFrame(NS, id, name)
    local c = NS.Database.FindContainer(id)
    c.attach.mode, c.attach.frame = "frame", name
    return NS.ContainerManager.instances[id]
end

-- ── placement: DC-1, DC-8 ────────────────────────────────────────────────────────────────────────

test("coverage: a container that cannot attach says what it waits for and why, once, and where it lands", function()
    local NS, mocks, take = logging()
    local inst = toFrame(NS, 2, "SomeFrame")
    for _ = 1, 3 do NS.Anchors.Place(inst) end
    -- red under: "container 2: frame target unavailable, screen fallback", which names no frame
    lines(take("Anchor"), "[Anchor] container 2: SomeFrame not found, on the screen for now")
    local frame = plantFrame(mocks, "SomeFrame")
    local real = inst.anchor.SetPoint
    inst.anchor.SetPoint = function(self, point, to, ...)
        if to == frame then error("Action[SetPoint] failed\nstack", 0) end
        return real(self, point, to, ...)
    end
    NS.Anchors.Place(inst)
    -- red under: the client's refusal dropped (it read as a frame that is not there)
    lines(take("Anchor"),
        "[Anchor] container 2: the client refused SomeFrame (Action[SetPoint] failed), on the screen for now")
    inst.anchor.SetPoint = real
    for _ = 1, 3 do NS.Anchors.Place(inst) end
    -- red under: the landing said by nobody (the fallback read as still true)
    lines(take("Anchor"), "[Anchor] container 2: placed on SomeFrame after all")
end)

test("coverage: a loop, a frame closed to add-ons and an ordinary placement read as what they are", function()
    local NS, mocks, take = logging()
    plantFrame(mocks, "Closed").IsForbidden = function() return true end
    local inst = toFrame(NS, 2, "Closed")
    NS.Anchors.Place(inst)
    -- red under: one wording for every reason
    lines(take("Anchor"), "[Anchor] container 2: Closed is closed to add-ons, on the screen for now")
    local a, b = NS.Database.FindContainer(2), NS.Database.FindContainer(3)
    a.attach.mode, a.attach.container = "container", 3
    b.attach.mode, b.attach.container = "container", 2
    NS.Anchors.Place(inst)
    lines(take("Anchor"), "[Anchor] container 2: container #3 would close a loop, on the screen for now")
    a.attach.mode, b.attach.mode = "screen", "screen"
    NS.Anchors.Place(inst)
    plantFrame(mocks, "Plain")
    NS.Anchors.Place(toFrame(NS, 3, "Plain"))
    -- red under: a landing line with no fallback before it (every apply would write one)
    lines(take("Anchor"))
end)

test("coverage: placing containers with logging off builds no text for the log", function()
    local NS = fresh()
    local inst = toFrame(NS, 2, "SomeFrame")
    NS.Anchors.Place(inst)
    -- red under: fallbackKey concatenated on every placement, and tostring'd ids, with logging off
    local n, where = builtBy(function()
        for _ = 1, 20 do NS.Anchors.Place(inst) end
    end, { ["modules/Anchors.lua"] = function() return true end })
    assertEqual(n, 0, where)
end)

-- ── nothing built while logging is off: DC-2 ─────────────────────────────────────────────────────

test("coverage: with logging off no debug line's arguments are turned into text on the way", function()
    local NS = fresh()
    local CM, sources = NS.ContainerManager, {}
    -- The text of the lines a call is made from: one that names the log is a debug call's own.
    local function onDebugLine(file)
        local rows = {}
        for l in assert(io.open(file, "rb")):lines() do rows[#rows + 1] = l end
        return function(caller)
            local l = rows[caller.currentline] or ""
            return l:find("[Dd]ebug") ~= nil or l:find("local scope", 1, true) ~= nil or l:find("logCandidates", 1, true) ~= nil
                or (rows[caller.currentline - 1] or ""):find("NS.Debug(", 1, true) ~= nil
        end
    end
    for _, file in ipairs({ "core/AuraMaster.lua", "core/Database.lua", "core/Database_Migrations.lua",
        "defaults/UserCategories.lua", "modules/Presets.lua", "modules/ContainerManager.lua",
        "modules/Anchors_Snap.lua" }) do
        sources[file] = onDebugLine(file)
    end
    -- red under: tostring() around a debug call's argument, and a scope or an outcome joined first
    local n, where = builtBy(function()
        NS.db:SetProfile("Other")
        NS.db:CopyProfile("Default", true)
        local key = NS.Categories.CreateUserCategory("Mine", "HELPFUL")
        NS.Categories.RenameUserCategory(key, "Ours")
        NS.Categories.DeleteUserCategory(key)
        CM.CopyFrom(1, 2, "layout")
        NS.Anchors.Snap.BeginDrag(CM.instances[1])
        NS.Anchors.Snap.Drop(CM.instances[1])
        NS.Presets.Apply("simple", "bars", "replace")
        CM.ResetEnchants("loading screen")
    end, sources)
    assertEqual(n, 0, where)
end)

-- ── what shows, and why not: DC-3 ────────────────────────────────────────────────────────────────

test("coverage: a container that hides or shows says so once, with the rule that did it", function()
    local NS, mocks, take = logging()
    local CM = NS.ContainerManager
    CM.ApplyVisibility()
    take()
    NS.SetByPath("container.enabled", false, 2)
    mocks.__fireTimers()
    -- red under: no line at all for a container that left the screen
    lines(take("Visible"), "[Visible] 3 of 4 shown; hidden: #2 'Player debuffs' (switched off)")
    NS.SetByPath("container.filter.visibility", "inCombat", 3)
    mocks.__fireTimers()
    has(take("Visible"), "#3 'Target debuffs (mine)' (its own visibility: only in combat)")
    NS.SetByPath("container.filter.zones.none", false, 4)
    mocks.__fireTimers()
    has(take("Visible"), "#4 'Player cooldowns' (this kind of place: none)")
    for _ = 1, 100 do CM.ApplyVisibility() end
    -- red under: the change gate dropped (a line per pass, debug-logging-§9)
    lines(take("Visible"))
    NS.SetByPath("visibility", "never")
    -- red under: the same reason repeated for every container
    has(take("Visible"), "General visibility: never")
end)

test("coverage: one rule that hides every container is said once, not once per container", function()
    local NS, mocks, take = logging()
    NS.SetByPath("visibility", "inCombat")
    mocks.__fireTimers()
    lines(take("Visible"), "[Visible] 0 of 4 shown, every one hidden (General visibility: only in combat)")
end)

test("coverage: the unit type gate names the units it keeps, and speaks again when the target answers", function()
    local NS, mocks, take = logging()
    local CM = NS.ContainerManager
    mocks.UnitExists = function() return true end
    mocks.UnitIsPlayer = function() return false end
    mocks.UnitReaction = function() return 6 end
    NS.SetByPath("container.filter.unitFilter.reaction", "hostile", 3)
    mocks.__fireTimers()
    CM.ApplyUnitGate("target")
    has(take("Visible"), "hidden: #3 'Target debuffs (mine)' (unit type: hostile only)")
    mocks.UnitReaction = function() return 2 end
    CM.ApplyUnitGate("target")
    lines(take("Visible"), "[Visible] 4 of 4 shown")
end)

test("coverage: nothing is asked for the log's sake while logging is off, and nothing said while stood down", function()
    local NS, _, take = logging()
    local asked = 0
    local class = getmetatable(NS.ContainerManager.instances[1]).__index
    local real = class.HiddenText
    class.HiddenText = function(self) asked = asked + 1 return real(self) end
    NS.DebugLog:SetEnabled(false)
    NS.ContainerManager.ApplyVisibility()
    -- red under: the line's words put together behind a closed gate (debug-logging-§4)
    assertEqual(asked, 0, "logging off asks no reason")
    NS.DebugLog:SetEnabled(true)
    take()
    NS.SetByPath("enabled", false)
    -- red under: "0 of 4 shown" beside the [Lifecycle] line that already says it
    lines(take("Visible"))
end)

-- ── the report: DC-9 ─────────────────────────────────────────────────────────────────────────────

--- The report's own lines, `[Tag] text`.
local function report(NS)
    local out = {}
    for i, l in ipairs(NS.DebugLog:BuildDiagnostics().lines) do out[i] = "[" .. l[1] .. "] " .. l[2] end
    return out
end

test("coverage: the report says why a container is hidden and where it is when that is not where it belongs", function()
    local NS, mocks = fresh()
    NS.SetByPath("container.filter.zones.none", false, 1)
    toFrame(NS, 2, "SomeFrame")
    NS.ContainerManager.RequestApply(2)
    mocks.__fireTimers()
    local r = report(NS)
    -- red under: `shows=no` with no reason
    has(r, "shows=no (this kind of place: none)")
    -- red under: `attach=frame` read as where it is
    has(r, "placed=screen")
    local n = 0
    for _, l in ipairs(r) do if l:find("placed=", 1, true) then n = n + 1 end end
    assertEqual(n, 1, "only the container that is elsewhere says so")
end)

test("coverage: the report lists the Situations settings that differ, and none for a container at defaults", function()
    local NS = fresh()
    lacks(report(NS), "situations:")
    NS.SetByPath("container.filter.zones.party", false, 3)
    NS.SetByPath("container.filter.zones.raid", false, 3)
    NS.SetByPath("container.filter.unitFilter.kind", "npc", 3)
    NS.SetByPath("container.filter.unitFilter.reaction", "hostile", 3)
    NS.SetByPath("container.filter.situations.players", "blizzard", 3)
    -- red under: the settings that hide a container left out of the report
    has(report(NS), "#3 situations: hidden in party, raid; unit type npc/hostile; without spell lists npcs="
        .. NS.CONTAINER_TEMPLATE.filter.situations.npcs .. " players=blizzard")
end)

test("coverage: a settings stamp that is not the code's shows both, in the report and in [Init]", function()
    local NS = fresh()
    lacks(report(NS), "(code v")
    NS.db.global.schemaVersion = NS.SCHEMA_VERSION - 1
    -- red under: the stamp alone (a failed step looked like an old version)
    has(report(NS), ("v%d (code v%d)"):format(NS.SCHEMA_VERSION - 1, NS.SCHEMA_VERSION))
    NS.DebugLog:SetEnabled(true)
    has(NS.DebugLog.buffer, ("schema v%d (code v%d)"):format(NS.SCHEMA_VERSION - 1, NS.SCHEMA_VERSION))
end)

-- ── the settings ladder: DC-4, DC-12, DC-14 ──────────────────────────────────────────────────────

--- The [Migrate] lines of a login, read once logging is turned on.
local function loginLines(saved)
    local NS = fresh({ savedVariables = saved, simple = true })
    NS.DebugLog:SetEnabled(true)
    local out = {}
    for _, l in ipairs(NS.DebugLog.buffer) do
        if l:find("[Migrate]", 1, true) then out[#out + 1] = (l:gsub("^[%d:]+ | ", "")) end
    end
    return out, NS
end

test("coverage: a new account's ladder is one line, however many steps it climbs", function()
    local got, NS = loginLines(nil)
    -- red under: a stamp line per step, which filled the console's at-enable queue on every new install
    lines(got, ("[Migrate] v0 -> v%d: %d step(s), nothing to change"):format(NS.SCHEMA_VERSION, NS.SCHEMA_VERSION - 1),
        "[Migrate] seeded 3 container(s) from the Simple preset")
end)

test("coverage: an old account's ladder says which steps changed something, and drops none", function()
    local saved = { global = { schemaVersion = 1 }, profiles = {} }
    for i = 1, 6 do
        saved.profiles["Alt" .. i] = { containers = { { id = 1, name = "Old", unit = "player", auraType = "HELPFUL",
            layout = { strata = "MEDIUM" } } }, containerOrder = { 1 }, nextContainerId = 2 }
    end
    local got, NS = loginLines(saved)
    has(got, ("[Migrate] v1 -> v%d: %d step(s), "):format(NS.SCHEMA_VERSION, NS.SCHEMA_VERSION - 1))
    has(got, "of them changed something")
    -- red under: a line per step and profile (six profiles ran past the queue's 32 and lost the end)
    assertTrue(#got <= 22, #got .. " lines")
    lacks(NS.DebugLog.buffer, "dropped")
end)

test("coverage: a step that failed at login names its error after [Init]", function()
    local NS = fresh({ simple = true })
    NS.Printf = function() end
    NS.Database.MigrateV4 = function() error("boom", 0) end
    NS.db.global.schemaVersion = 3
    NS.RunMigrations()
    NS.DebugLog:SetEnabled(true)
    local buf, init, failed = NS.DebugLog.buffer, nil, nil
    for i, l in ipairs(buf) do
        if l:find("[Init]", 1, true) then init = init or i end
        if l:find("[Migrate] v3 -> v4 failed, settings put back: boom", 1, true) then failed = i end
    end
    -- red under: the failure in chat alone, gone by the time a bug is reported
    assertTrue(failed ~= nil, table.concat(buf, " | "))
    assertTrue(init and init < failed, "after [Init]")
end)

test("coverage: what login settles before logging can be on is held for it", function()
    local NS = fresh({ simple = true })
    local p = NS.db.profile
    p.userCategories = p.userCategories or {}
    p.userCategories.userbroken = { name = "Broken", auraType = "NEITHER" }
    p.userCategories.userspaced = { name = "  Two  words ", auraType = "HELPFUL" }
    NS.Categories.SyncUserCategories(p)
    NS.DebugLog:SetEnabled(true)
    -- red under: both through the gated NS.Debug (dropped at login, never in a log)
    has(NS.DebugLog.buffer, "[Migrate] user category 'userbroken' skipped and left on disk: ")
    has(NS.DebugLog.buffer, "[Set] user category 'userspaced': name canonicalized to ")
end)

test("coverage: a preview's snapshot put back at login is in the log of that login", function()
    local NS, mocks = fresh({ simple = true })
    assertTrue(NS.Presets.BeginPreview("simple", "bars"))
    mocks.__fireTimers()
    local NS2 = fresh({ simple = true, savedVariables = _G.AuraMasterDB })
    NS2.DebugLog:SetEnabled(true)
    -- red under: the line through the gated NS.Debug, which login always drops
    has(NS2.DebugLog.buffer, "[Presets] restored the preview snapshot left in profile 'Default'")
end)

-- ── the engine: DC-5 ─────────────────────────────────────────────────────────────────────────────

test("coverage: a weapon-enchant slot the engine refuses is one line per slot and reason", function()
    local NS, mocks, take = logging()
    local real = mocks.CreateFrame
    local answer
    mocks.CreateFrame = function(kind, ...)
        local f = real(kind, ...)
        if kind == "AuraContainer" then f.AddItemEnchantment = function(_, slot) return answer(slot) end end
        return f
    end
    answer = function() error("no such slot\nstack", 0) end
    local id = NS.ContainerManager.Create({ unit = "player", auraType = "HELPFUL" })
    NS.SetByPath("container.filter.categories.enchants", "show", id)
    mocks.__fireTimers()
    local got = take("Engine")
    -- red under: addEnchants dropping what pcall answered (an enchant missing with nothing said)
    has(got, "[Engine] AddItemEnchantment (mainHand): no such slot")
    has(got, "[Engine] AddItemEnchantment (offHand): no such slot")
    local first = #got
    answer = function() return nil end
    NS.ContainerManager.Create({ unit = "player", auraType = "HELPFUL" })
    mocks.__fireTimers()
    got = take("Engine")
    has(got, "[Engine] AddItemEnchantment (mainHand): returned no frame")
    -- red under: a line per rebuild and glow twin
    assertTrue(#got <= first, "one line per slot: " .. table.concat(got, " | "))
end)

-- ── presets: DC-6, DC-10, DC-13 ──────────────────────────────────────────────────────────────────

test("coverage: a preset that is refused or fails says which one and why", function()
    local NS, mocks, take = logging()
    local P = NS.Presets
    mocks.__fireTimers()
    take()
    mocks.__lockdown = true
    P.Apply("advanced", "bars", "replace")
    -- red under: "apply advanced refused (in combat)" with neither look nor mode
    lines(take(), "[Presets] apply advanced (bars, replace) refused: in combat")
    P.BeginPreview("healer", "bars")
    lines(take(), "[Presets] preview healer (bars, replace) refused: in combat")
    NS.ConfirmPreset("simple", "bars", "add")
    -- red under: the chat verb's own combat check, which answered before the preset was asked
    lines(take(), "[Presets] apply simple (bars, add) refused: in combat")
    NS.ShowPresetPicker()
    lines(take(), "[Presets] picker refused (in combat)")
    mocks.__lockdown = false
    P.Apply("banana", "bars", "replace")
    lines(take(), "[Presets] apply banana (bars, replace) refused: no such preset or style")
    P.Apply("empty", "bars", "add")
    lines(take(), "[Presets] apply empty (bars, add) refused: Empty has nothing to add")
    local real = NS.PresetData.Realize
    NS.PresetData.Realize = function() return nil, "the third would not go in" end
    P.BeginPreview("simple", "bars")
    -- red under: the failure said in chat alone
    has(take("Presets"), "[Presets] preview simple (bars) failed, containers put back: the third would not go in")
    P.Apply("simple", "bars", "replace")
    has(take("Presets"), "[Presets] apply simple (bars, replace) failed part-way: the third would not go in")
    NS.PresetData.Realize = real
end)

test("coverage: a preset is one line with the ids it made, never a line per container", function()
    local NS, mocks, take = logging()
    NS.Presets.Apply("advanced", "bars", "replace")
    mocks.__fireTimers()
    local got = take()
    -- red under: 24 created and deleted lines before the one that says what happened
    lacks(got, "[Containers]")
    has(got, "[Presets] applied advanced (bars, replace): 4 deleted, 20 created (#5-#24), 2 custom category(ies) made")
    lacks(got, "created custom category")
    NS.Slash:OnSlash("new")
    has(take("Containers"), "created 25 ")
    NS.Slash:OnSlash("delete 25")
    has(take("Containers"), "deleted 25")
end)

test("coverage: a preview's end is one line, whatever it puts back", function()
    local NS, mocks, take = logging()
    NS.Presets.BeginPreview("advanced", "bars")
    mocks.__fireTimers()
    take()
    NS.Presets.EndPreview()
    local got = take("Presets", "Containers", "Preview")
    -- red under: the restore, the categories and test mode each on a line of their own
    lines(got, "[Presets] preview ended (restored): 4 containers")
end)

test("coverage: work combat holds is said when it is held and when it is let go", function()
    local NS, mocks, take = logging()
    local P = NS.Presets
    P.BeginPreview("simple", "bars")
    for _ = 1, 8 do mocks.__fireTimers() end
    take()
    mocks.__aurasSecret = true
    NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
    -- red under: a restore that waited with no word (the preview read as stuck)
    has(take("Presets"), "restore held until combat ends")
    mocks.__aurasSecret = false
    NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
    has(take("Presets"), "preview ended (restored)")
    NS.SetByPath("presets.pickerSeen", false)
    mocks.__lockdown = true
    NS.MaybeShowPresetPicker()
    NS.MaybeShowPresetPicker()
    -- red under: the picker's hold said by nobody, or said twice
    lines(take("Presets"), "[Presets] picker held: in combat")
    NS.db:SetProfile("Alt")
    has(take("Containers"), "set aside until combat ends")
    mocks.__lockdown = false
    NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
    has(take("Containers"), "set aside now removed")
end)

-- ── what the player typed: DC-11 ─────────────────────────────────────────────────────────────────

test("coverage: a typed command the addon turns away names the word and the reason", function()
    local NS, mocks, take = logging()
    local function typed(text)
        NS.Slash:OnSlash(text)
        return take("Cmd", "Anchor")
    end
    take()
    -- red under: the answer in chat alone, for every verb below
    lines(typed("new banana"), "[Cmd] refused new banana: unknown word")
    lines(typed("delete nobody"), "[Cmd] refused delete nobody: no such container")
    lines(typed("select nobody"), "[Cmd] refused select nobody: no such container")
    lines(typed("preset banana"), "[Cmd] refused preset banana: usage")
    lines(typed("test banana"), "[Cmd] refused test banana: usage")
    lines(typed("redraw banana"), "[Cmd] refused redraw banana: usage")
    NS.Database.FindContainer(1).name, NS.Database.FindContainer(2).name = "Twin", "Twin"
    has(typed("delete Twin"), "[Cmd] refused delete Twin: ")
    NS.Categories.CreateUserCategory("  ", "HELPFUL")
    NS.Categories.RenameUserCategory("nothing", "Name")
    NS.Categories.DeleteUserCategory("nothing")
    lines(take("Set"),
        "[Set] user category create refused: no name",
        "[Set] user category rename refused: not a category the player made",
        "[Set] user category delete refused: not a category the player made")
    NS.ContainerManager.CopyFrom(1, 1)
    NS.ContainerManager.CopyFrom(1, 99)
    lines(take("Set"), "[Set] copy container 1->1 refused (onto itself)",
        "[Set] copy container 1->99 refused (no such container)")
    NS.ContainerManager.Delete(99)
    lines(take("Containers"), "[Containers] delete 99 refused (no such container)")
    mocks.__fireTimers()
end)

test("coverage: a frame pick that is canceled says so", function()
    local NS, mocks, take = logging()
    local W, cancel = mocks.LibStub("LibKa0s-Widgets-1.0"), nil
    local real = W.FramePick
    W.FramePick = function(opts) cancel = opts.onCancel return true end
    NS.FramePicker.PickFor()
    take()
    cancel()
    W.FramePick = real
    -- red under: a cancel written nowhere, so an attach that never came looked like a failure
    lines(take("Anchor"), "[Anchor] frame pick canceled")
end)

-- ── a setting's own line: DC-7 ───────────────────────────────────────────────────────────────────

test("coverage: a container's setting names the container, a color its fields and a spell list its size", function()
    local NS, _, take = logging()
    NS.SetByPath("container.layout.scale", 1.2, 1)
    NS.SetByPath("container.layout.scale", 1.3, 3)
    -- red under: two containers' writes reading as one setting changed twice
    lines(take("Set"), "[Set] container.layout.scale #1 = 1.2", "[Set] container.layout.scale #3 = 1.3")
    NS.SetByPath("container.bars.bgColor", { r = 0.1, g = 0.2, b = 0.3, a = 1 }, 1)
    -- red under: a table handed to the console, which prints it as a secret value
    lines(take("Set"), "[Set] container.bars.bgColor #1 = {a=1, b=0.3, g=0.2, r=0.1}")
    NS.SetByPath("container.filter.whitelist", { [774] = true, [8936] = true }, 1)
    lines(take("Set"), "[Set] container.filter.whitelist #1 = 2 entries")
    NS.SetByPath("alpha", 0.9)
    lines(take("Set"), "[Set] alpha = 0.9")
    NS.SetByPath("container.attach.container", 3, 3)
    has(take("Set"), "[Set] container.attach.container #3 refused: ")
end)

-- ── one line per pass: DC-15 ─────────────────────────────────────────────────────────────────────

test("coverage: a pass drawn in steps is one [Apply] line, and says how far it got when combat cuts it", function()
    local NS, mocks, take = logging()
    NS.Presets.Apply("advanced", "bars", "replace")
    for _ = 1, 12 do mocks.__fireTimers() end
    -- red under: "applied 4 container(s)" five times over
    lines(take("Apply"), "[Apply] applied 20 container(s) in 5 steps")
    NS.ContainerManager.RequestApply(NS.Database.GetContainers()[1].id)
    for _ = 1, 3 do mocks.__fireTimers() end
    lines(take("Apply"), "[Apply] applied 1 container(s)")
    NS.Presets.Apply("healer", "bars", "replace")
    NS.ContainerManager.FlushPending()
    mocks.__lockdown = true
    NS.ContainerManager.FlushPending("regen")
    local got = take("Apply")
    has(got, "container(s) in 1 step(s), the rest waits")
    has(got, "deferred: ")
    mocks.__lockdown = false
end)
