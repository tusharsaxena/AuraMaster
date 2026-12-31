-- tests/test_disabled.lua — the stand-down conformance suite (slash-commands-§7).
--
-- WHAT THIS SUITE IS FOR, AND WHAT IT REFUSES TO ASSERT ON. Disabled means the addon is NOT RUNNING
-- — not hidden, not quiet, not skipping a repaint. Eleven addons in this collection, this one among
-- them, used to implement it as a DRAW GATE: a stored boolean read as one rung of a show ladder,
-- handlers that early-return, and every event, message and bucket still registered underneath. From
-- outside those two are indistinguishable, which is how the draw gate survived eleven audits, and a
-- case written as "call the handler and assert it returned early" CANNOT tell them apart — an early
-- return is exactly what a draw gate does. Such a case would certify the bug it exists to catch.
--
-- So every negative assertion here is made against the kit's REGISTRATION SET (`__registrations`),
-- its LIVE TIMER SET (`__timers()`), its SHOWN FRAMES, its SavedVariables writes and its printed
-- lines. Those five lose entries when the addon gives something up, which is the half that matters.
-- Nothing below asserts on a return value.
--
-- The one seam it drives is the one a player drives: `NS.SetByPath("enabled", …)`, the addon's
-- single write seam (architecture-§5), which is what the Master controls checkbox and `/am enable`
-- both go through. A case calling `standDown()` directly would be testing a function rather than
-- the switch.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse
local fresh = dofile("tests/fresh_env.lua")

-- ---------------------------------------------------------------------------
-- Reading the five records
-- ---------------------------------------------------------------------------

--- The registration set as a COUNTED MULTISET keyed `kind:event`, so two subscribers to one message
--- are two entries. Counted rather than a plain set because the interesting failure is a partial
--- stand-down: one of the two CONFIG_CHANGED subscriptions dropped and the other left alive reads
--- as "still registered" either way, and only the count says which.
local function regs(mocks)
    local out = {}
    for _, r in ipairs(mocks.__registrations()) do
        local key = r.kind .. ":" .. tostring(r.event) .. (r.unit and (":" .. r.unit) or "")
        out[key] = (out[key] or 0) + 1
    end
    return out
end

local function sortedKeys(t)
    local keys = {}
    for k in pairs(t) do
        local n = #keys
        keys[n + 1] = k
    end
    table.sort(keys)
    return keys
end

local function dumpRegs(t)
    local out = {}
    for _, k in ipairs(sortedKeys(t)) do
        local n = #out
        out[n + 1] = k .. "x" .. t[k]
    end
    return "{" .. table.concat(out, " | ") .. "}"
end

local function sameRegs(a, b)
    local na = #sortedKeys(a)
    local nb = #sortedKeys(b)
    if na ~= nb then return false end
    for k, n in pairs(a) do if b[k] ~= n then return false end end
    return true
end

--- Every registration whose target is `target`, by name.
local function regsOn(mocks, target)
    local out = {}
    for _, r in ipairs(mocks.__registrations()) do
        if r.target == target then
            local n = #out
            out[n + 1] = r.kind .. ":" .. tostring(r.event)
        end
    end
    table.sort(out)
    return out
end

local function capture(mocks)
    local lines = {}
    rawset(mocks.DEFAULT_CHAT_FRAME, "AddMessage", function(_, msg)
        lines[#lines + 1] = tostring(msg)
    end)
    return lines
end

local function strip(s)
    s = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    return (s:gsub("^%[AM%] ", ""))
end

local function plain(lines)
    local out = {}
    for i, l in ipairs(lines) do out[i] = strip(l) end
    return out
end

local function clear(lines)
    for k in pairs(lines) do lines[k] = nil end
end

local function dump(p) return "{" .. table.concat(p, " | ") .. "}" end

--- Run one `/am` line and answer what it printed, plain.
local function slash(NS, lines, msg)
    clear(lines)
    NS.Slash:OnSlash(msg)
    return plain(lines)
end

local function said(p, text)
    for _, l in ipairs(p) do if l == text then return true end end
    return false
end

-- The collection's one refusal line, as LibKa0s-Slash-1.0 builds it from `brandName` and `slash`
-- (slash-commands-§7). Spelled out rather than read back off the dispatcher: a suite that asked the
-- code under test for the expected answer would pass on any wording at all.
local REFUSAL = "Ka0s Aura Master is disabled — enable it with /am enable"

-- ---------------------------------------------------------------------------
-- What is on screen, and whose it is
-- ---------------------------------------------------------------------------
--
-- The kit builds a frame SHOWN, as the client's CreateFrame does (kit revision 26), so its
-- `__shownFrames()` survey lists two kinds of frame this suite must not count as "ours on screen".
--
-- The CLIENT'S OWN: UIParent, the chat frame and AceAddon's event frame exist before a line of this
-- addon loads and are shown whether it runs or not. They are recorded before the addon's files load
-- (`client`, below), with UIParent named outright because a kit that builds it hidden would leave
-- it out of that snapshot.
--
-- A CHILD OF A HIDDEN FRAME: shown by its own flag and never drawn. The client's `IsVisible` walks
-- the parent chain; the kit's answers the frame's own flag (revision 26's docs say so). Stand-down
-- hides a container's anchor, not every button under it, which is what the client needs and all a
-- stand-down should do. So "on screen" here is what the client means by it: shown, and every
-- ancestor up to a client root shown too. A frame of ours with no parent is judged by its own flag.

--- The frames of this build that exist before the addon loads, as a set.
local function clientFrames(mocks)
    local set = { [mocks.UIParent] = true }
    for _, f in ipairs(mocks.__shownFrames()) do set[f] = true end
    return set
end

--- Every frame of OURS the client would draw right now, in creation order.
local function onScreen(mocks, client)
    local out = {}
    for _, f in ipairs(mocks.__shownFrames()) do
        if not client[f] then
            local p = f.__parent
            while p and not client[p] and p.__shown do p = p.__parent end
            if p == nil or client[p] then
                local n = #out
                out[n + 1] = f
            end
        end
    end
    return out
end

--- Bring the addon up enabled and take the three baseline snapshots step 1 asks for. `broker`
--- installs the LibDataBroker / LibDBIcon fakes so the launcher's OnClick can be driven. The last
--- return is the client's own frames, for `onScreen`.
local function baseline(broker)
    local rec = { objects = {} }
    local client
    local opts = { before = function(mocks)
        client = clientFrames(mocks)
        if not broker then return end
        local LDB = mocks.LibStub:NewLibrary("LibDataBroker-1.1", 4)
        LDB.NewDataObject = function(_, name, obj) rec.objects[name] = obj; return obj end
        LDB.GetDataObjectByName = function(_, name) return rec.objects[name] end
        local Icon = mocks.LibStub:NewLibrary("LibDBIcon-1.0", 45)
        Icon.Register, Icon.Show, Icon.Hide = function() end, function() end, function() end
        Icon.IsRegistered = function() return true end
    end }
    local NS, mocks = fresh(opts)
    mocks.__fireTimers()
    -- THE SKIN LIBRARY'S LOGIN RETRY, SETTLED, AND NOT OURS. Since LibKa0s v1.78.0 the first
    -- RegisterOwner (core/SkinSetup.lua) makes LibKa0s-Skin-1.0's EllesmereUI retry frame, registered
    -- for ADDON_LOADED and PLAYER_LOGIN; in the client PLAYER_LOGIN fires once, long before a player
    -- can switch the addon off, and the frame unregisters both. The headless run never fires it, so
    -- the one login event the client delivers is delivered here (LootHistory's test_disabled does the
    -- same). The frame is the library's, parentless and never drawn, so it joins the client's own.
    local skinLib = mocks.LibStub("LibKa0s-Skin-1.0", true)
    local retry = skinLib and skinLib.__euiEventFrame
    if retry then
        retry:__fire("OnEvent", "PLAYER_LOGIN")
        client[retry] = true
    end
    -- THE STEPPER'S IDLE QUEUE FRAME, SETTLED, AND NOT OURS. Since PL-R-AuraMaster's idle warm
    -- (modules/Preview.lua) the build queues one job on LibKa0s-Stepper-1.0's idle queue, whose frame
    -- (made on a session's first job, shared by every host) is registered for PLAYER_ENTERING_WORLD
    -- and unregisters it on that event, which the client fires at login, long before a player can
    -- switch the addon off. The event is delivered here and the idle moment run to its end (the warm
    -- included), so the baseline holds nothing the login would not have settled. The frame is the
    -- library's, parentless and never drawn, so it joins the client's own.
    local stepper = mocks.LibStub("LibKa0s-Stepper-1.0", true)
    local idleFrame = stepper and stepper.__idleFrame
    if idleFrame then
        idleFrame:__fire("OnEvent", "PLAYER_ENTERING_WORLD")
        local frames = 0
        while mocks.__fireTimers() > 0 do
            frames = frames + 1
            assert(frames < 500, "the idle moment never settled")
        end
        client[idleFrame] = true
    end
    return NS, mocks, regs(mocks), mocks.__timers(), onScreen(mocks, client), rec, client
end

--- Disable through the SINGLE WRITE SEAM — never by calling the teardown directly. The checkbox and
--- the verb both take this route, and a case that took a shorter one would leave the route the
--- player takes untested.
local function disable(NS) NS.SetByPath("enabled", false) end
local function enable(NS) NS.SetByPath("enabled", true) end

-- ---------------------------------------------------------------------------
-- 1-3. The registration set
-- ---------------------------------------------------------------------------

test("disabled: enabled, the addon registers a non-empty set", function()
    local NS, mocks, R_on = baseline()
    assertTrue(#sortedKeys(R_on) > 0, "an addon that registers nothing when enabled would pass every later case trivially")
    -- Named, so the baseline cannot silently shrink to one row and keep this case green.
    -- red under: ZONE_CHANGED_NEW_AREA registered outside the lifecycle list (filter situations, S3)
    assertEqual(#regsOn(mocks, NS.addon), 12, "the twelve lifecycle events: " .. dump(regsOn(mocks, NS.addon)))
    assertTrue(#regsOn(mocks, NS.TimedSpells.__bus()) == 2, "TimedSpells' two subscriptions")
end)

test("disabled: every registration the addon owns is UNREGISTERED, not gated", function()
    local NS, mocks = baseline()
    disable(NS)

    -- red under: drop the UnregisterLifecycleEvents in core/LifecycleSetup.lua's standDown, or put
    -- the disabled check back inside the handlers as an early return. THIS IS THE ASSERTION THE
    -- WHOLE SUITE EXISTS FOR — it is what tells a stand-down apart from a draw gate, because a
    -- handler that early-returns leaves every one of these rows in place.
    assertEqual(#regsOn(mocks, NS.addon), 0,
        "the addon target still watches " .. dump(regsOn(mocks, NS.addon)))
    assertEqual(#regsOn(mocks, NS.TimedSpells.__events()), 0,
        "TimedSpells still watches " .. dump(regsOn(mocks, NS.TimedSpells.__events())))
    assertEqual(#regsOn(mocks, NS.TimedSpells.__bus()), 0,
        "TimedSpells is still subscribed " .. dump(regsOn(mocks, NS.TimedSpells.__bus())))
    assertFalse(NS.ContainerManager.__listening(), "ContainerManager is still subscribed")

    -- And by COUNT over the whole build: what is left is the SETUP that slash-commands-§7 names,
    -- and nothing else. The settings panel keeps one subscription so the tree it is listed in stays
    -- correct while the addon is off; that is the whole of the survivor list here.
    assertEqual(dumpRegs(regs(mocks)), "{message:Ka0s_AuraMaster_ContainersChangedx1}")
end)

test("disabled: TimedSpells' private unit frame is in the census while enabled and gone when disabled", function()
    -- The unit-filter frame (events-frames-taint-§1's carve-out): UNIT_AURA for player and pet, on a
    -- frame AceEvent's UnregisterAllEvents never reaches, so the stand-down must drop it by hand.
    -- No starter uses the "only without a duration" mode, so the case turns it on first.
    local NS, mocks = baseline()
    NS.SetByPath("container.filter.durationMode", "timeless", 1)
    local frame = NS.TimedSpells.unitFrame
    assertTrue(frame ~= nil, "no unit frame while a timeless container is enabled")
    assertEqual(dump(regsOn(mocks, frame)), "{unit:UNIT_AURA | unit:UNIT_AURA}")
    local R = regs(mocks)
    assertEqual(R["unit:UNIT_AURA:player"], 1, "player row: " .. dumpRegs(R))
    assertEqual(R["unit:UNIT_AURA:pet"], 1, "pet row: " .. dumpRegs(R))
    disable(NS)
    -- red under: TS.Stop without its hand-written unregistration of the unit frame.
    assertEqual(#regsOn(mocks, frame), 0, "the unit frame still watches " .. dump(regsOn(mocks, frame)))
    assertEqual(dumpRegs(regs(mocks)), "{message:Ka0s_AuraMaster_ContainersChangedx1}")
end)

--- How many subscriptions each of the preset picker's two messages has.
local function pickerRegs(NS, mocks)
    local R = regs(mocks)
    return ("%d config, %d visibility"):format(R["message:" .. NS.MSG.CONFIG_CHANGED] or 0,
        R["message:" .. NS.MSG.VISIBILITY_CHANGED] or 0)
end

test("disabled: the preset picker, once opened, leaves nothing registered (AM-52, AM-55)", function()
    local NS, mocks, R_on = baseline()
    capture(mocks)
    local never = pickerRegs(NS, mocks)
    NS.ShowPresetPicker()
    assertTrue(pickerRegs(NS, mocks) ~= never, "an open picker that subscribes to nothing proves nothing here")
    disable(NS)
    -- red under: the picker subscribing once, in build(), on a target nothing keeps
    assertEqual(dumpRegs(regs(mocks)), "{message:Ka0s_AuraMaster_ContainersChangedx1}")
    enable(NS)
    mocks.__fireTimers()
    assertTrue(sameRegs(regs(mocks), R_on),
        "the set came back as " .. dumpRegs(regs(mocks)) .. ", not " .. dumpRegs(R_on))
end)

test("disabled: a preset picker still fading out leaves nothing registered (AM-52)", function()
    local NS, mocks = baseline()
    capture(mocks)
    local W = mocks.LibStub("LibKa0s-Widgets-1.0")
    NS.ShowPresetPicker()
    W.FadeMode("live")
    -- What the settings mark does first: the window hidden by itself, its close still to come.
    NS.FadeHide(NS.PresetPicker.frame)
    local fading = NS.PresetPicker.frame:IsShown() and not NS.FadeShown(NS.PresetPicker.frame)
    disable(NS)
    -- The picker's own two: the library's fade driver watches for combat while a fade runs.
    local left = pickerRegs(NS, mocks)
    W.FadeMode(nil)
    assertTrue(fading, "the window was not mid-fade, so the case proves nothing")
    -- red under: HidePresetPicker returning for a window already on its way out before it unregisters
    assertEqual(left, "0 config, 0 visibility")
end)

test("disabled: what MUST survive does — the dispatcher, the panel, AceDB and the launcher", function()
    local NS, mocks = baseline()
    local lines = capture(mocks)
    disable(NS)

    -- The switch has to go both ways, so none of these is a feature.
    assertTrue(type(NS.Slash.OnSlash) == "function", "the dispatcher")
    assertTrue(type(NS.addon.RegisterChatCommand) == "function", "the chat command registration")
    assertTrue(#NS.COMMANDS > 0, "the COMMANDS table")
    assertTrue(NS.db ~= nil and NS.db.profile ~= nil, "the AceDB handle")
    assertTrue(type(NS.Launcher.Object) == "function", "the launcher")
    assertTrue(NS.OpenOptionsPanel ~= nil, "the settings panel opener")
    -- The panel is still reachable, which is what replaces nothing here: `config` answers too.
    local opened = 0
    NS.OpenOptionsPanel = function() opened = opened + 1 end
    slash(NS, lines, "config")
    assertEqual(opened, 1)
end)

-- ---------------------------------------------------------------------------
-- 4-5. Timers and frames
-- ---------------------------------------------------------------------------

test("disabled: nothing is left armed, and nothing arms itself afterwards", function()
    local NS, mocks = baseline()
    disable(NS)
    -- Nothing needs draining: a one-shot in flight when the switch flipped is canceled by the
    -- stand-down (the next case). Firing the queue anyway proves nothing re-arms from it.
    mocks.__fireTimers()

    -- red under: drop the NS.IsStoodDown guard at the top of CM.RequestApply, which re-arms the
    -- coalescing C_Timer — the shape anti-pattern #85 names as the most expensive of the family.
    assertEqual(#mocks.__timers(), 0, "something is still going to wake up")

    -- Ten frames of a raid's worth of pushing, through the seams that would arm one.
    NS.ContainerManager.RequestApply()
    NS.ContainerManager.RequestApply(NS.Database.GetContainers()[1].id)
    NS.bus:SendMessage(NS.MSG.VISIBILITY_CHANGED)
    NS.bus:SendMessage(NS.MSG.CONFIG_CHANGED, { path = "alpha" })
    assertEqual(#mocks.__timers(), 0, "a stood-down addon armed a timer")
end)

test("disabled: a queued apply and a queued scan are canceled, not left armed", function()
    local NS, mocks = baseline()
    local CM = NS.ContainerManager
    -- A 'timeless' container, so TimedSpells opens its UNIT_AURA gate.
    NS.SetByPath("container.filter.durationMode", "timeless", 1)
    mocks.__fireTimers(); mocks.__fireTimers()
    assertEqual(#mocks.__timers(), 0, "the baseline settled")

    -- Arm both one-shots: the coalescing apply and the timed-spell scan.
    NS.SetByPath("container.bars.width", 180, 1)
    mocks.__fire("UNIT_AURA", "player")
    assertEqual(#mocks.__timers(), 2, "the apply and the scan are both armed")

    disable(NS)
    -- red under: C_Timer.After -- no handle, so both would stay queued to wake up and find the latch.
    -- The kit's NewTimer:Cancel takes a handle out of the live set (revision 17).
    assertEqual(#mocks.__timers(), 0, "a queued one-shot is still going to wake up")

    -- The stand-up's own RequestApply(nil, true) is not swallowed by a `scheduled` left set on the
    -- way down: it arms a fresh flush, and that flush applies.
    local passes, realFlush = 0, CM.FlushPending
    CM.FlushPending = function(...)
        local n = realFlush(...)
        if n > 0 then passes = passes + 1 end
        return n
    end
    enable(NS)
    mocks.__fireTimers()
    CM.FlushPending = realFlush
    assertEqual(passes, 1, "the stand-up's apply pass")
end)

test("disabled: the skin notice's combat retry and the login skin offer are canceled, and write nothing", function()
    -- The two first-run one-shots core/SkinSetup.lua arms: the notice's five-second retry while the
    -- player is in combat (the library's O.SkinNoticeArm since LibKa0s v1.129.0), and the two-second
    -- skin picker start of the first world entry. Either one firing after the stand-down could record
    -- the notice in db.global.skinNotice when another addon has claimed it this session.
    local NS, mocks = baseline()
    NS.Presets.MarkPickerSeen()   -- the preset picker shows first and arms no skin start otherwise
    NS.db.global.skinNotice = nil
    mocks.__lockdown = true
    NS.MaybeShowSkinNotice()
    mocks.__fireEvent("PLAYER_ENTERING_WORLD")
    mocks.__lockdown = false
    local armed = 0
    for _, t in ipairs(mocks.__timers()) do
        if t.delay == 5 or t.delay == 2 then armed = armed + 1 end
    end
    assertEqual(armed, 2, "the notice retry and the login skin offer are both armed")

    disable(NS)
    -- red under: either one armed on C_Timer.After, which has no handle to cancel.
    assertEqual(#mocks.__timers(), 0, "a first-run skin one-shot is still going to wake up")

    local Options = mocks.LibStub("LibKa0s-Options-1.0")
    Options.__noticeClaimed = Options.SKIN_NOTICE_VERSION
    mocks.__fireTimers()
    assertEqual(NS.db.global.skinNotice, nil, "a stood-down addon wrote the notice record from a timer")

    -- The canceled start never showed the picker, so the next world entry the addon stands up for
    -- offers it again. red under: offerPickers still latched by skinPickerOffered.
    enable(NS)
    mocks.__fireTimers()
    mocks.__fireEvent("PLAYER_ENTERING_WORLD")
    local again = 0
    for _, t in ipairs(mocks.__timers()) do
        if t.delay == 2 then again = again + 1 end
    end
    assertEqual(again, 1, "the canceled login start is offered again")
end)

test("disabled: every frame that was shown is hidden, at the source", function()
    local NS, mocks, _, _, F_on, _, client = baseline()
    assertTrue(#F_on > 0, "the baseline draws something")
    disable(NS)

    local after = {}
    for _, f in ipairs(onScreen(mocks, client)) do after[f] = true end
    for _, f in ipairs(F_on) do
        assertFalse(after[f] or false, "a frame shown at baseline is still shown")
    end
    assertEqual(#onScreen(mocks, client), 0, "something of ours is still on screen")

    -- AT THE SOURCE, not imperatively: a hidden frame comes back on a combat transition or a target
    -- swap unless the show ladder itself answers no. red under: make standDown hide the anchors
    -- itself and leave ContainerClass:ShouldShow reading `p.enabled` alone.
    for _, inst in pairs(NS.ContainerManager.instances) do
        assertFalse((inst:ShouldShow()), "the show ladder says yes while the addon is off")
        inst:ApplyVisibility()
    end
    assertEqual(#onScreen(mocks, client), 0, "a visibility pass re-showed a container")
end)

-- ---------------------------------------------------------------------------
-- 6. Fire everything anyway
-- ---------------------------------------------------------------------------

test("disabled: firing every baseline event writes nothing, says nothing and shows nothing", function()
    local NS, mocks, R_on, _, _, _, client = baseline()
    local before = mocks.__registrations()
    local lines = capture(mocks)
    disable(NS)
    mocks.__fireTimers()
    mocks.__resetSvWrites()
    clear(lines)

    -- THE HARNESS CAN STILL DISPATCH. Without this the case below is a claim about the suite rather
    -- than about the addon: __fire over an empty registry runs nothing whether the addon stood down
    -- or the mock lost the ability to fire at all.
    local heard = 0
    local spy = {}
    mocks.LibStub("AceEvent-3.0"):Embed(spy)
    spy:RegisterEvent("PLAYER_REGEN_DISABLED", function() heard = heard + 1 end)
    assertEqual(mocks.__fire("PLAYER_REGEN_DISABLED"), 1, "the mock can still dispatch")
    assertEqual(heard, 1)
    spy:UnregisterAllEvents()

    -- red under: leave any RegisterEvent in place and gate its handler instead. Combat entry is
    -- named explicitly: it is the event that caught an addon in this collection writing
    -- `locked = true` and printing to chat while it was switched off.
    for key in pairs(R_on) do
        local kind, event = key:match("^(%a+):(.+)$")
        if kind == "event" or kind == "frame" or kind == "unit" then
            assertEqual(mocks.__fire(event), 0, event .. " still reached a handler")
        end
    end
    assertEqual(mocks.__fire("PLAYER_REGEN_DISABLED"), 0, "combat entry still reached a handler")
    assertEqual(mocks.__fire("PLAYER_REGEN_ENABLED"), 0)
    assertEqual(mocks.__fire("UNIT_AURA", "player"), 0)

    -- AND THEN AT EVERY STOOD-DOWN HANDLER ANYWAY (slash-commands-§7 step 6). The registry fires
    -- above answer 0 for a correct stand-down and for a harness with nothing left to reach alike, so
    -- each baseline registration is fired again AT ITS TARGET, past the registry, and each fire must
    -- reach a handler. Only then do the three zeros below say the bodies are inert rather than unrun.
    -- red under: a handler body that writes while stood down.
    for _, r in ipairs(before) do
        if r.kind == "event" or r.kind == "frame" or r.kind == "unit" then
            local reached = mocks.__fireUnconditional(r.target, r.event, r.unit or "player")
            assertTrue(reached >= 1, r.kind .. ":" .. r.event .. " reached no handler past the registry")
        end
    end

    assertEqual(#mocks.__svWrites(), 0, "a game event wrote SavedVariables while the addon was off")
    assertEqual(#plain(lines), 0, "a game event printed while the addon was off: " .. dump(plain(lines)))
    assertEqual(#onScreen(mocks, client), 0, "a game event showed a frame while the addon was off")
end)

-- ---------------------------------------------------------------------------
-- 7. The slash surface — NOT the stand-down
-- ---------------------------------------------------------------------------
--
-- Green here says NOTHING about whether the addon is inert; the six cases above are that. What this
-- pins is the surface, which v2.57.0 restored after v2.56.0 narrowed it: every reserved verb
-- answers, the schema CLI reads and repairs, and the BARE `/am` opens the panel — the case that
-- settled it, because the panel is the surface a player switches the addon back on from by hand.

test("disabled: every reserved verb answers, and the bare /am opens the panel", function()
    local NS, mocks = baseline()
    local lines = capture(mocks)
    local opened = 0
    NS.OpenOptionsPanel = function() opened = opened + 1 end
    disable(NS)

    for _, line in ipairs({ "config", "version", "list", "get alpha", "set alpha 0.5",
                            "reset alpha", "debug", "debug off", "diagnostics", "debug diagnostics", "perf",
                            "enable", "disable" }) do
        local p = slash(NS, lines, line)
        assertFalse(said(p, REFUSAL), "/am " .. line .. " was refused: " .. dump(p))
    end

    -- THE BARE COMMAND. It runs `config`, in either state.
    opened = 0
    slash(NS, lines, "")
    assertEqual(opened, 1, "the bare /am must open the panel")

    -- `help` prints the index IN FULL, with the line under its header rather than instead of it:
    -- the player has to be able to SEE `enable` to type it.
    local help = slash(NS, lines, "help")
    assertEqual(help[2], REFUSAL, "the line follows the help header: " .. dump(help))
    assertTrue(#help > 20, "and the whole index still prints")

    -- EVERY ENTRY in NS.COMMANDS, through the real dispatcher (slash-commands-§7 step 7), so a verb
    -- added later is classified here rather than skipped. The live set is SPELLED OUT, not read back
    -- off settings/Slash.lua: the twelve reserved verbs plus `containers` and `select`, which aim the
    -- schema CLI, `diagnostics`, a diagnostic like `debug` (owner, 2026-09-25), and `profile`, since
    -- switching to a profile where the addon is on is how a disabled player brings it back
    -- (2026-09-29). Disabled again before each verb, because `enable` and `resetall` legitimately turn
    -- the addon back on, and a walk without that would test the rest of the table enabled.
    local LIVE = {}
    for _, v in ipairs({ "help", "config", "version", "enable", "disable", "debug", "perf", "get",
                         "set", "list", "reset", "resetall", "containers", "select", "diagnostics",
                         "profile" }) do
        LIVE[v] = true
    end
    local refused = {}
    for _, e in ipairs(NS.COMMANDS) do
        local verb = e[1]
        disable(NS)
        local p = slash(NS, lines, verb == "debug" and "debug off" or verb)
        if LIVE[verb] then
            if verb ~= "help" then assertFalse(said(p, REFUSAL), "/am " .. verb .. " was refused: " .. dump(p)) end
        else
            assertEqual(#p, 1, "/am " .. verb .. " answered " .. dump(p))
            assertEqual(p[1], REFUSAL, "/am " .. verb)
            refused[#refused + 1] = verb
        end
    end
    assertEqual(table.concat(refused, ","), "skin,new,delete,preset,lock,unlock,test,pick,resetposition,forgettimed,redraw",
        "exactly the feature verbs refuse")

    -- And `set` really wrote. The point of keeping the schema CLI live is repair, not politeness.
    disable(NS)
    slash(NS, lines, "set alpha 0.25")
    assertEqual(NS.db.profile.alpha, 0.25)
end)

test("disabled: this addon's own feature verbs refuse on one line and reach no write seam", function()
    local NS, mocks = baseline()
    local lines = capture(mocks)
    local id = NS.Database.GetContainers()[1].id
    NS.SetByPath("locked", true)
    disable(NS)
    mocks.__resetSvWrites()

    -- This addon ADOPTS slash-commands-§2's SHOULD, so the suite pins that choice: a later pass that quietly let
    -- the feature verbs act would redden here rather than drift.
    for _, line in ipairs({ "new target debuffs icons", "delete " .. id, "lock", "unlock", "pick",
                            "resetposition", "forgettimed", "redraw", "redraw light", "redraw full" }) do
        local p = slash(NS, lines, line)
        assertEqual(#p, 1, "/am " .. line .. " answered " .. dump(p))
        assertEqual(p[1], REFUSAL, "/am " .. line)
    end
    assertEqual(#mocks.__svWrites(), 0, "a refused verb still wrote: " .. dump(plain(lines)))
    assertEqual(NS.GetSetting("locked"), true, "the lock moved behind a refusal")
    assertFalse(NS.FramePicker.IsActive(), "the frame picker started behind a refusal")
end)

-- ---------------------------------------------------------------------------
-- 8. The launcher
-- ---------------------------------------------------------------------------

test("disabled: the launcher's left-click opens the panel and its menu grays every feature toggle", function()
    local NS, mocks, _, _, _, rec, client = baseline(true)
    local menu = dofile("tests/mock_menu.lua")(mocks)
    local lines = capture(mocks)
    local opened = 0
    NS.OpenOptionsPanel = function() opened = opened + 1 end
    disable(NS)
    mocks.__resetSvWrites()
    clear(lines)

    -- The BUTTON stays: `minimap.hide` is a per-installation display preference and says nothing
    -- about whether the addon is running (launcher-§3). What the clicks do is what is pinned.
    local obj = rec.objects.AuraMaster
    assertTrue(obj ~= nil and obj.OnClick ~= nil, "the launcher stays registered while disabled")

    -- LEFT-CLICK OPENS THE PANEL in either state (launcher-§2, LibKa0s-Launcher-1.0 minor 4): the
    -- panel is setup, and slash-commands-§7 lists it among the things that survive a stand-down.
    obj.OnClick(obj, "LeftButton")
    assertEqual(opened, 1, "left-click must open the panel while disabled")
    assertEqual(#plain(lines), 0, "the left click printed " .. dump(plain(lines)))

    -- RIGHT-CLICK OPENS THE MENU, whose feature toggles are grayed. red under: a descriptor whose
    -- isEnabled answers true while disabled, so Test mode stays clickable and a click on it
    -- rewrites the stored tree of an addon the player switched off.
    obj.OnClick(obj, "RightButton")
    local m = menu.last
    assertTrue(m ~= nil, "the right click opened the menu")
    assertTrue(m:Find("Enabled").enabled, "Enabled stays live: it is how the addon comes back")
    assertFalse(m:Find("Locked").enabled, "Locked is grayed")
    assertFalse(m:Find("Test mode").enabled, "Test mode is grayed")
    assertEqual(m:Click("Test mode"), nil, "a grayed entry does nothing")
    m:ForceClick("Test mode")
    m:ForceClick("Locked")
    assertFalse(NS.State.testMode, "a disabled menu started test mode")
    assertEqual(#mocks.__svWrites(), 0, "a disabled launcher click wrote SavedVariables")
    assertEqual(#onScreen(mocks, client), 0, "a disabled launcher click showed a frame")
    assertEqual(opened, 1, "and the right click opened no panel beside the menu")
end)

test("disabled: the panel's Test mode row refuses to start while disabled and prints one refusal line", function()
    local NS, mocks = baseline()
    local lines = capture(mocks)
    disable(NS)
    clear(lines)

    -- The third door onto the switch. `/am test` and the launcher's grayed menu entry already refuse, so
    -- the checkbox (reached through the one write seam, as the panel reaches it) must too, or a tick
    -- while stood down brings the addon back up in test mode.
    -- red under: row.set bound straight to Preview.SetTestMode
    NS.SetByPath("state.testMode", true)
    assertFalse(NS.State.testMode, "a disabled panel tick started test mode")
    local p = plain(lines)
    assertEqual(#p, 1, "the tick answered " .. dump(p))
    assertEqual(p[1], REFUSAL)
    assertEqual(p[1], strip(NS.Slash.DisabledLine()), "the dispatcher's own line")

    -- Turning it OFF is not a feature and stays allowed while disabled.
    NS.State.testMode = true
    clear(lines)
    NS.SetByPath("state.testMode", false)
    assertFalse(NS.State.testMode, "turning test mode off was refused while disabled")
    assertFalse(said(plain(lines), REFUSAL), "turning it off printed the refusal: " .. dump(plain(lines)))
end)

-- The perf hold's own refusal (slash-commands-§7, *Which refusal, by hold*), spelled out as REFUSAL is.
local PERF_REFUSAL = "Not available during a performance capture."

--- Draw the General page's Presets tab, enabled, and answer its helpers and widgets.
local function presetsTab(NS, mocks)
    local P = dofile("tests/page_helpers.lua")(NS, mocks)
    P.show("General")
    return P, P.tab("general", "Presets")
end

--- The stored containers, ids and names in order, as one line.
local function containerNames(NS)
    local out = {}
    for i, c in ipairs(NS.Database.GetContainers()) do out[i] = c.id .. "=" .. tostring(c.name) end
    return table.concat(out, ",")
end

test("disabled: the Presets tab's picks and Apply refuse on one line and preview nothing (AM-53)", function()
    local NS, mocks = baseline()
    local P, ws = presetsTab(NS, mocks)
    local lines = capture(mocks)
    local shown = 0
    mocks.StaticPopup_Show = function() shown = shown + 1; return {} end
    local before = containerNames(NS)
    local acts = {
        Preset = function() P.find(ws, "Dropdown", NS.L["Preset"]):__fire("OnValueChanged", "advanced") end,
        Style = function() P.find(ws, "Dropdown", NS.L["Style"]):__fire("OnValueChanged", "icons") end,
        Apply = function() P.find(ws, "Button", NS.L["Apply preset…"]):__fire("OnClick") end,
    }
    local function refusedWith(line, hold)
        for _, name in ipairs({ "Preset", "Style", "Apply" }) do
            clear(lines)
            acts[name]()
            -- red under: pickPreset, pickLook or apply without the shared refusal
            local p = plain(lines)
            assertEqual(#p, 1, hold .. ", " .. name .. " answered " .. dump(p))
            assertEqual(p[1], line)
            assertFalse(NS.Presets.IsPreviewing(), hold .. ", " .. name .. " started a preview")
            assertFalse(NS.State.testMode, hold .. ", " .. name .. " turned test mode on")
            assertEqual(containerNames(NS), before, hold .. ", " .. name .. " wrote the containers")
        end
        assertEqual(shown, 0, hold .. ": Apply opened its confirm")
    end

    disable(NS)
    refusedWith(REFUSAL, "disabled")
    -- The refused pick is not kept: the redrawn tab still offers the selection it had.
    -- red under: the selection written before the refusal
    mocks.__fireTimers()
    local again = P.show("General")
    assertEqual(P.find(again, "Dropdown", NS.L["Preset"]).value, "simple")
    assertEqual(P.find(again, "Dropdown", NS.L["Style"]).value, "bars")
    ws = again

    -- Under a capture's hold alone the switch is on, so `/am enable` would be false advice.
    -- red under: the refusal reading the disabled hold only, or printing its line for either hold
    enable(NS)
    mocks.__fireTimers()
    ws = P.show("General")
    NS.lifecycle:Hold(NS.HOLD_PERF)
    refusedWith(PERF_REFUSAL, "perf")
end)

test("disabled: Layout's Pick a frame... refuses on one line and starts no overlay (AM-53)", function()
    local NS, mocks = baseline()
    local P = dofile("tests/page_helpers.lua")(NS, mocks)
    NS.SetByPath("container.attach.mode", "frame", 1)
    mocks.__fireTimers()
    P.show("Layout")
    local btn = P.find(P.tab("layout", NS.L["Position and growth"]), "Button", NS.L["Pick a frame..."])
    assertTrue(btn ~= nil, "the button is drawn")
    local lines = capture(mocks)
    local closed = mocks.__settingsClosed

    for _, case in ipairs({ { "disabled", REFUSAL }, { "perf", PERF_REFUSAL } }) do
        if case[1] == "disabled" then disable(NS) else enable(NS); NS.lifecycle:Hold(NS.HOLD_PERF) end
        clear(lines)
        btn:__fire("OnClick")
        -- red under: pickFrame reaching FramePicker.PickFor while the addon is stood down
        assertFalse(NS.FramePicker.IsActive(), case[1] .. ": the overlay is up")
        assertEqual(mocks.__settingsClosed, closed, case[1] .. ": the settings closed")
        local p = plain(lines)
        assertEqual(#p, 1, case[1] .. ": the click answered " .. dump(p))
        assertEqual(p[1], case[2])
    end
end)

--- AM-57, under each hold in turn: `start(NS)`, the hold, `down(NS, hold, before)`, the release; then
--- no container may show a sample where the player's live auras belong.
local function acrossEachHold(start, down)
    for _, hold in ipairs({ "disabled", "perf" }) do
        local NS, mocks = baseline()
        capture(mocks)
        local before = containerNames(NS)
        start(NS)
        if hold == "disabled" then disable(NS) else NS.lifecycle:Hold(NS.HOLD_PERF) end
        -- red under: standDown without Presets.StandDown
        assertFalse(NS.State.testMode or NS.State.testFull, hold .. ": test mode is still on")
        if down then down(NS, hold, before) end
        if hold == "disabled" then enable(NS) else NS.lifecycle:Release(NS.HOLD_PERF) end
        mocks.__fireTimers()
        assertEqual(containerNames(NS), before, hold .. ": the stored containers after the stand-up")
        for _, c in pairs(NS.ContainerManager.instances) do assertFalse(c.previewShown or false, hold .. ": samples") end
    end
end

test("disabled: test mode ends with the stand-down, under either hold (AM-57)", function()
    acrossEachHold(function(NS)
        NS.Preview.SetTestMode(true, "case", true)
        assertTrue(NS.State.testFull, "test mode never started, so the case proves nothing")
    end)
end)

test("disabled: a Presets tab preview ends with the stand-down, the containers put back (AM-57)", function()
    acrossEachHold(function(NS)
        assertTrue(NS.Presets.BeginPreview("simple", "bars"))
    end, function(NS, hold, before)
        -- red under: a stand-down that turns test mode off and leaves the preset stored
        assertFalse(NS.Presets.IsPreviewing(), hold .. ": the preview is still up")
        assertEqual(containerNames(NS), before, hold)
        for _, c in pairs(NS.ContainerManager.instances) do assertFalse(c.engine and c.engine.__enabled or false, hold) end
    end)
end)

test("disabled: a restore combat holds runs when the fight ends, enabled again or not (AM-57)", function()
    -- `easy`: combat refuses nothing else, so the wait rests on the restore alone.
    for _, case in ipairs({ "down", "easy", "up" }) do
        local NS, mocks = baseline()
        capture(mocks)
        local yes = function() return true end
        if case == "easy" then NS.BlizzardFrames.Apply, NS.ContainerManager.ApplyVisibility = yes, yes end
        local before = containerNames(NS)
        assertTrue(NS.Presets.BeginPreview("simple", "bars"))
        mocks.__fireTimers()
        mocks.__lockdown = true
        mocks.__fire("PLAYER_REGEN_DISABLED")
        disable(NS)
        assertTrue(NS.Presets.IsPreviewing(), case .. ": the restore was not held")
        assertEqual(dump(regsOn(mocks, NS.addon)), "{event:PLAYER_REGEN_ENABLED}", case)
        if case == "up" then enable(NS) end
        -- red under: the pending handler finishing the hiding and forgetting the preview
        mocks.__lockdown = false
        mocks.__fire("PLAYER_REGEN_ENABLED")
        assertFalse(NS.Presets.IsPreviewing(), case .. ": the preset is still stored after the fight")
        assertEqual(containerNames(NS), before, case)
        assertEqual(#regsOn(mocks, NS.addon), case == "up" and 12 or 0, case .. ": registrations after the fight")
    end
end)

-- ---------------------------------------------------------------------------
-- 9. Re-enabling, from CURRENT state
-- ---------------------------------------------------------------------------

test("disabled: re-enabling restores the registration set, from the settings as they are NOW", function()
    local NS, mocks, R_on = baseline()

    disable(NS)
    enable(NS)
    mocks.__fireTimers()
    assertTrue(sameRegs(regs(mocks), R_on),
        "the set came back as " .. dumpRegs(regs(mocks)) .. ", not " .. dumpRegs(R_on))

    -- A SETTING CHANGED WHILE IT WAS OFF. The rebuild must reflect it, never a snapshot taken on the
    -- way down (performance-§6). Every container deleted while disabled means TimedSpells has
    -- nothing to scan for, so its UNIT_AURA gate stays shut on the way back up — a difference the
    -- registration set shows and a snapshot-restoring stand-up would hide.
    disable(NS)
    for _, c in ipairs(NS.Database.GetContainers()) do NS.ContainerManager.Delete(c.id) end
    enable(NS)
    mocks.__fireTimers()
    assertEqual(#regsOn(mocks, NS.addon), 12, "the lifecycle events come back either way")
    assertEqual(#regsOn(mocks, NS.TimedSpells.__events()), 0,
        "with no container left, nothing to listen for: " .. dump(regsOn(mocks, NS.TimedSpells.__events())))
end)

-- ---------------------------------------------------------------------------
-- 10. The latch — two holds, one way down
-- ---------------------------------------------------------------------------

test("disabled: releasing one hold does not stand up an addon the other still holds down", function()
    local NS, mocks = baseline()

    -- red under: give the perf arm its own `resume` that stands the addon up directly, instead of
    -- releasing its hold on the one latch. That resurrects the addon mid-capture under a player who
    -- disabled it, which is the trap this major exists to prevent.
    NS.lifecycle:Hold(NS.HOLD_PERF)
    disable(NS)
    NS.lifecycle:Release(NS.HOLD_PERF)
    assertTrue(NS.IsStoodDown(), "the disabled hold is still taken")
    assertEqual(#regsOn(mocks, NS.addon), 0, "the addon stood back up mid-capture")

    enable(NS)
    mocks.__fireTimers()
    assertFalse(NS.IsStoodDown())
    assertEqual(#regsOn(mocks, NS.addon), 12)

    -- The other order, which fails the same way for the mirror-image reason: a `disable` that calls
    -- a bare stand-up on its way out ruins a run just as thoroughly.
    disable(NS)
    NS.lifecycle:Hold(NS.HOLD_PERF)
    enable(NS)
    assertTrue(NS.IsStoodDown(), "the perf hold is still taken")
    assertEqual(#regsOn(mocks, NS.addon), 0, "the addon stood back up inside a capture")
    NS.lifecycle:Release(NS.HOLD_PERF)
    mocks.__fireTimers()
    assertFalse(NS.IsStoodDown())
    assertEqual(#regsOn(mocks, NS.addon), 12)
end)

test("disabled: a profile switch to an enabled profile stands the addon back up", function()
    local NS, mocks = baseline()
    disable(NS)
    assertEqual(#regsOn(mocks, NS.addon), 0)

    -- A profile switch can flip the enable path with nothing else touched, which is why a disabled
    -- addon MUST keep AceDB's three callbacks. The new profile's `enabled` defaults to true.
    NS.db:SetProfile("elsewhere")
    NS.OnProfileChanged()
    mocks.__fireTimers()
    assertFalse(NS.IsStoodDown(), "the new profile has the addon enabled")
    assertEqual(#regsOn(mocks, NS.addon), 12)
end)

-- ---------------------------------------------------------------------------
-- 11. Coming up disabled: nothing is built until the stand-up
-- ---------------------------------------------------------------------------
--
-- Every case above starts enabled and stands down. These two start DOWN: a login with the stored
-- switch off, and a profile switch made while it is off. Built frames are the record here, counted
-- at CreateFrame, because an anchor the kit starts shown (revision 26) would draw even while empty.

--- A fresh environment whose Default profile is stored disabled, with CreateFrame spied for the
--- container anchors from before the first file loads. `extra` adds stored profiles.
local function loginDisabled(extra)
    local profiles = { Default = { enabled = false } }
    for name, p in pairs(extra or {}) do profiles[name] = p end
    local made = { 0 }
    local NS, mocks = fresh({
        savedVariables = { profiles = profiles },
        before = function(m)
            local orig = m.CreateFrame
            m.CreateFrame = function(frameType, name, ...)
                if type(name) == "string" and name:find("AuraMasterAnchor", 1, true) == 1 then
                    made[1] = made[1] + 1
                end
                return orig(frameType, name, ...)
            end
        end,
    })
    return NS, mocks, made
end

local function instanceCount(NS)
    local n = 0
    for _ in pairs(NS.ContainerManager.instances) do n = n + 1 end
    return n
end

test("disabled: a disabled login builds no container frame", function()
    local NS, mocks, made = loginDisabled()
    assertTrue(NS.IsStoodDown(), "the stored switch is off")
    -- red under: CM.Init building before the latch check
    assertEqual(made[1], 0, "a disabled login built an anchor")
    assertEqual(instanceCount(NS), 0, "a disabled login holds a live container")
    assertEqual(#mocks.__timers(), 0, "a disabled login armed a timer")

    -- The stand-up builds what the login did not, and draws it.
    enable(NS)
    mocks.__fireTimers()
    local list = NS.Database.GetContainers()
    assertTrue(#list > 0, "the starters are stored")
    assertEqual(made[1], #list, "one anchor per stored container")
    for _, c in ipairs(list) do
        local inst = NS.ContainerManager.instances[c.id]
        assertTrue(inst ~= nil, "container " .. c.id .. " was built on enable")
        assertTrue(inst.engine ~= nil and inst.engine.__enabled, "container " .. c.id .. " draws")
    end
end)

test("disabled: a profile switch while disabled builds nothing until enable", function()
    local raid = {
        enabled = false, seeded = true, nextContainerId = 10,
        containers = { [9] = { name = "Raid", unit = "player", auraType = "HELPFUL", style = "icons" } },
        containerOrder = { 9 },
    }
    local NS, mocks, made = loginDisabled({ Raid = raid })
    made[1] = 0

    NS.db:SetProfile("Raid")
    mocks.__fireTimers()
    assertTrue(NS.IsStoodDown(), "the Raid profile is stored disabled too")
    -- red under: CM.Announce syncing while the addon is stood down
    assertEqual(made[1], 0, "a disabled profile switch built an anchor")
    assertEqual(instanceCount(NS), 0, "a disabled profile switch holds a live container")

    enable(NS)
    mocks.__fireTimers()
    assertEqual(made[1], 1, "the stand-up builds the Raid profile's one container")
    local inst = NS.ContainerManager.instances[9]
    assertTrue(inst ~= nil and inst.engine ~= nil and inst.engine.__enabled, "container 9 draws")
    assertEqual(instanceCount(NS), 1)
end)

test("disabled: a profile switch while down, then a stand-up in combat, keeps a reused id parked", function()
    -- Built while running, for the OLD container 1 (unit focus); then down, then a switch to a
    -- profile whose container 1 is someone else. The stand-up comes in combat, where no apply may
    -- run, so the instance under the reused id must not draw the old container's data.
    local raid = {
        enabled = false, seeded = true, nextContainerId = 2,
        containers = { [1] = { name = "Raid", unit = "player", auraType = "HELPFUL", style = "icons" } },
        containerOrder = { 1 },
    }
    local NS, mocks = fresh({ savedVariables = { profiles = { Raid = raid } } })
    local CM = NS.ContainerManager
    assertTrue(NS.SetByPath("container.unit", "focus", 1))
    mocks.__fireTimers()
    local inst = CM.instances[1]
    assertEqual(inst.unit, "focus")

    NS.SetByPath("enabled", false)
    mocks.__fireTimers()
    NS.db:SetProfile("Raid")
    mocks.__fireTimers()
    assertTrue(NS.IsStoodDown(), "the Raid profile is stored disabled")

    mocks.__lockdown = true
    enable(NS)
    assertTrue(CM.instances[1] == inst, "the id is kept")
    -- red under: the stand-up's CM.Sync forgetting the profile switch it skipped while down
    assertFalse(inst.engine.__enabled, "the old container's engine does not draw under the new one's id")

    mocks.__lockdown = false
    NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
    assertEqual(inst.unit, "player", "rebuilt for the Raid profile's container 1")
    assertTrue(inst.engine.__enabled, "and drawing")
end)
