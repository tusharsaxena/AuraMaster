-- tests/test_fade.lua — the window fade (LibKa0s#98; FF-2 of Ka0sAddonsCommonTasks
-- docs/2026-12-15-FADE_AND_FOLDED_MARKER, calls C1-C5 and C8): the General > Window tab, its three
-- fade rows and its Tool window scale (LibKa0s#167), the config this addon registers with LibKa0s-Widgets-1.0's fader, and the two families of
-- frames it routes through the fader -- the first-run preset picker (a standalone window: fades in
-- and out) and each container's anchor (a HUD display on the aura engine's ancestry: fades in only,
-- hides at once), and test mode's placeholders, under a holder of their own that fades in and hides at
-- once (TS2-1 and TS2-3 of docs/test-sim/2026-12-16).
--
-- The kit runs every fade instantly (LIBKA0S_FADE_MODE = "instant", kit revision 76), which is what
-- every other suite's end-state assertions rely on. The ramp cases here switch the library to "live"
-- for the length of one case, step its clock with W.FadeStep and put the mode back with
-- W.FadeMode(nil). Each case builds its own environment (tests/fresh_env.lua): the cases write the
-- profile, and the library's fade state lives in the environment's own copy of the library.

local freshEnv = dofile("tests/fresh_env.lua")
local pages = dofile("tests/page_helpers.lua")

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse, assertNear, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNear, T.assertNil

local OWNER = "AuraMaster"

--- A fresh environment, its Widgets major, and chat captured in `lines`. `live()` switches the
--- library's fades to the live ramp; `done()` puts the kit's instant mode back.
local function fresh(opts)
    local NS, m = freshEnv(opts)
    local W = m.LibStub("LibKa0s-Widgets-1.0")
    local lines = {}
    rawset(m.DEFAULT_CHAT_FRAME, "AddMessage", function(_, msg) lines[#lines + 1] = tostring(msg) end)
    local function live() W.FadeMode("live") end
    local function done() W.FadeMode(nil) end
    return NS, m, W, lines, live, done
end

--- Make `f` remember its alpha (the kit's base mock answers GetAlpha with the frame itself).
local function recordAlpha(f)
    rawset(f, "SetAlpha", function(self, a) rawset(self, "__alpha", a) end)
    rawset(f, "GetAlpha", function(self) return rawget(self, "__alpha") or 1 end)
end

--- Make `f`'s Hide fire its OnHide, as the client does on a shown frame (the kit's mock does not),
--- so the window's close handler sees the real Hide a fade-out ends in.
local function clientHide(f)
    local hide = f.Hide
    rawset(f, "Hide", function(self, ...)
        local was = self:IsShown()
        local r = hide(self, ...)
        if was then self:__fire("OnHide") end
        return r
    end)
end

--- The preset picker, built and down, recording its alpha and firing OnHide as the client does, with
--- the fades live from here on.
local function picker(NS, live)
    local f = NS.ShowPresetPicker()
    NS.HidePresetPicker()
    recordAlpha(f)
    clientHide(f)
    live()
    return f
end

local function count(lines, needle)
    local n = 0
    for _, l in ipairs(lines) do if l:find(needle, 1, true) then n = n + 1 end end
    return n
end

-- ── the Window tab ───────────────────────────────────────────────────────────────────────────

test("fade: General draws the Window tab after Dispel colors and before Skin", function()
    local NS, m = freshEnv()
    local P = pages(NS, m)
    P.show("General")
    -- red under: no O.FadeRows on the page, or the rows registered after the Skin group
    -- (standard v2.133.0: the Window tab goes after the schema-drawn tabs, before Skin)
    assertEqual(table.concat(P.tabKeys("general"), ","),
        "Master controls,Presets,Spell categories,Dispel colors,Window,Appearance")
end)

test("fade: the Window tab's three fade rows write general.fade, fadeIn and fadeOut, on, 0.2 s and 0.2 s", function()
    local NS = freshEnv()
    local want = {
        { "general.fade", "bool", true, NS.L["Fade windows and displays"] },
        { "general.fadeIn", "number", 0.2, NS.L["Fade-in duration (s)"] },
        { "general.fadeOut", "number", 0.2, NS.L["Fade-out duration (s)"] },
    }
    for _, w in ipairs(want) do
        local row = NS.FindSchemaRow(w[1])
        -- red under: a missing row, a row off the General page's Window group, or a default off C1
        assertTrue(row ~= nil, w[1] .. " is a schema row")
        assertEqual(row.page, "general", w[1])
        assertEqual(row.group, NS.L["Window"], w[1])
        assertEqual(row.type, w[2], w[1])
        assertEqual(row.label, w[4], w[1])
        assertEqual(NS.GetSetting(w[1]), w[3], w[1] .. ": the profile default (defaults/Profile.lua)")
        if w[2] == "number" then
            assertEqual(row.min, 0, w[1]); assertEqual(row.max, 1, w[1]); assertEqual(row.step, 0.05, w[1])
        end
    end
end)

-- LK-167 (LibKa0s#167, v1.148.0): FadeRows' opt-in fourth row, the size of the library's own windows.
test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
    -- red under: FadeRows without `toolScale` (three rows), or a profile default without the key
    local NS, _, W = fresh()
    local rows = {}
    for _, r in ipairs(NS.Schema) do
        if r.page == "general" and r.group == NS.L["Window"] then rows[#rows + 1] = r end
    end
    assertEqual(#rows, 4, "the Window tab holds four rows")
    local row = rows[4]
    assertEqual(row.path, "general.toolScale"); assertEqual(row.type, "number")
    assertEqual(row.label, "Tool window scale")
    assertEqual(row.default, 1); assertEqual(row.min, 0.5); assertEqual(row.max, 2); assertEqual(row.step, 0.05)
    assertNil(row.disabledIf, "the fade switch does not dim it")
    assertEqual(NS.db.profile.general.toolScale, 1, "stored in the profile")
    assertEqual(W.ToolScale(OWNER), 1, "the fade source answers it")
    NS.SetByPath("general.toolScale", 1.5)
    assertEqual(W.ToolScale(OWNER), 1.5, "a write reaches the library")
end)

-- LK-179 (LibKa0s#179, v1.149.0): the tooltip is composed from the windows settings/General.lua names. Aura
-- Master opens four of the library's seven, and its Master controls hold a Master scale row.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
    -- red under: `toolScale = true` (no window named), a TOOL_SCALE_TIP of the addon's own, a window this addon
    -- cannot open named, one it opens left out, or masterScale left out
    local NS = freshEnv()
    local tip = NS.FindSchemaRow("general.toolScale").desc
    for word, here in pairs({ ["debug console"] = true, copy = true, performance = true, ["skin picker"] = true,
        export = false, simulator = false, icon = false }) do
        assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
    end
    assertEqual(NS.FindSchemaRow("scale").label, "Master scale", "the row the last sentence speaks of")
    assertEqual(tip, "Scales this addon's debug console, copy, performance and skin picker windows. " ..
        "Separate from Master scale.")
end)

test("window tab: a new Tool window scale reaches the open debug console at once", function()
    -- red under: a host onChange in place of the library's (the console keeps its size until reopened)
    local NS = fresh()
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil and f:IsShown(), "the console is open")
    local got = {}
    f.SetScale = function(_, s) got[#got + 1] = s end
    f.GetScale = function() return got[#got] or 1 end
    NS.SetByPath("general.toolScale", 1.5)
    assertEqual(#got, 1, "resized while open"); assertEqual(got[1], 1.5, "the new scale")
    NS.SetByPath("general.toolScale", 1)
    assertEqual(#got, 2, "and back"); assertEqual(got[2], 1, "the default")
end)

test("fade: the library reads this profile's Window settings, and the sliders gray while the fade is off", function()
    local NS, _, W = fresh()
    -- red under: no W.RegisterFade (the library answers its defaults whatever the profile says)
    local on, fin, fout = W.FadeConfig(OWNER)
    assertTrue(on); assertNear(fin, 0.2, 1e-9); assertNear(fout, 0.2, 1e-9)
    NS.SetByPath("general.fadeIn", 0.5)
    NS.SetByPath("general.fadeOut", 0)
    _, fin, fout = W.FadeConfig(OWNER)
    assertNear(fin, 0.5, 1e-9, "a write takes at once")
    assertEqual(fout, 0, "0 is no fade")
    assertFalse(NS.FindSchemaRow("general.fadeIn").disabledIf(), "the slider is live while the fade is on")
    NS.SetByPath("general.fade", false)
    assertFalse((W.FadeConfig(OWNER)), "off")
    assertTrue(NS.FindSchemaRow("general.fadeIn").disabledIf(), "fade-in grays while the fade is off")
    assertTrue(NS.FindSchemaRow("general.fadeOut").disabledIf(), "fade-out grays too")
end)

test("fade: the General page's Defaults puts the Window rows back", function()
    local NS, m = freshEnv()
    local P = pages(NS, m)
    P.show("General")
    NS.SetByPath("general.fade", false)
    NS.SetByPath("general.fadeIn", 0.75)
    NS.SetByPath("general.fadeOut", 0)
    NS.SetByPath("general.toolScale", 1.5)
    assertEqual(NS.GetSetting("general.fadeIn"), 0.75, "the write took")
    m.__subcategories.General.defaultsOnClick()
    -- red under: the rows off the General page (a page the press does not reach), or a default off C1
    assertEqual(NS.GetSetting("general.fade"), true)
    assertEqual(NS.GetSetting("general.fadeIn"), 0.2)
    assertEqual(NS.GetSetting("general.fadeOut"), 0.2)
    assertEqual(NS.GetSetting("general.toolScale"), 1)
end)

-- ── the preset picker (a standalone window) ──────────────────────────────────────────────────

test("fade: the preset picker fades in to full alpha", function()
    local NS, _, W, _, live, done = fresh({ simple = true })
    local f = picker(NS, live)
    NS.ShowPresetPicker()
    -- red under: a plain f:Show() in show() (shown at full alpha at once, no fade running)
    assertTrue(f:IsShown(), "shown at once")
    assertEqual(W.FadeIsFading(f), "in")
    assertEqual(f:GetAlpha(), 0, "from nothing")
    W.FadeStep(0.1)
    assertNear(f:GetAlpha(), 0.5, 1e-6, "half way at half the time")
    W.FadeStep(0.2)
    assertEqual(W.FadeIsFading(f), nil)
    assertEqual(f:GetAlpha(), 1, "at its resting alpha")
    done()
end)

test("fade: a close fades the preset picker out, then hides it, and the close runs once", function()
    local NS, _, W, lines, live, done = fresh({ simple = true })
    local f = picker(NS, live)
    NS.ShowPresetPicker()
    W.FadeFinish()
    local hint = NS.L["Type /am unlock to enter unlock mode and move your containers."]
    f.notNow:__fire("OnClick")
    -- red under: a plain f:Hide() in finish() (hidden at once), or NS.PresetPickerHolding reading
    -- the frame's own IsShown (true until the fade-out ends)
    assertTrue(f:IsShown(), "still on screen while it fades")
    assertEqual(W.FadeIsFading(f), "out")
    assertFalse(NS.PresetPickerHolding(), "logically closed from the press")
    assertEqual(count(lines, hint), 1, "the close ran at the press")
    W.FadeStep(0.25)
    assertFalse(f:IsShown(), "hidden once the fade ends")
    -- red under: the fade-out's real Hide read by OnHide as a second close (the `closing` flag
    -- cleared before the Hide lands)
    assertEqual(count(lines, hint), 1, "the real Hide at the end is not a second close")
    assertEqual(f:GetAlpha(), 1, "the resting alpha is back on the hidden frame")
    done()
end)

test("fade: showing the preset picker while it fades out reverses the fade, and a later Escape still closes it", function()
    local NS, _, W, lines, live, done = fresh({ simple = true })
    local f = picker(NS, live)
    NS.ShowPresetPicker()
    W.FadeFinish()
    NS.HidePresetPicker()
    W.FadeStep(0.1)
    local mid = f:GetAlpha()
    assertTrue(mid > 0 and mid < 1, "part way out")
    NS.ShowPresetPicker()
    -- red under: show() reading the frame's own IsShown (a fading-out window counted as open, so the
    -- fade is not reversed), or a plain Show (the fade-out still ends in a Hide)
    assertEqual(W.FadeIsFading(f), "in", "reversed")
    assertTrue(f:GetAlpha() >= mid - 1e-9, "from the alpha it had, not from nothing")
    W.FadeStep(0.5)
    assertTrue(f:IsShown(), "never hidden")
    assertEqual(f:GetAlpha(), 1)
    assertTrue(NS.PresetPickerHolding())
    -- red under: the `closing` flag left set by the reversed hide, swallowing the player's Escape
    local hint = NS.L["Type /am unlock to enter unlock mode and move your containers."]
    local before = count(lines, hint)
    f:Hide()
    assertEqual(count(lines, hint), before + 1, "Escape after the reversal is the player's close")
    done()
end)

test("fade: 0 s and the fade switched off show and hide the preset picker at once", function()
    local NS, _, W, _, live, done = fresh({ simple = true })
    local f = picker(NS, live)
    NS.SetByPath("general.fadeIn", 0)
    NS.SetByPath("general.fadeOut", 0)
    NS.ShowPresetPicker()
    -- red under: a host ramp that ignores the configured duration
    assertEqual(W.FadeIsFading(f), nil, "0 s: no fade-in")
    assertEqual(f:GetAlpha(), 1)
    NS.HidePresetPicker()
    assertFalse(f:IsShown(), "0 s: hidden at once")
    NS.SetByPath("general.fadeIn", 0.2)
    NS.SetByPath("general.fadeOut", 0.2)
    NS.SetByPath("general.fade", false)
    NS.ShowPresetPicker()
    assertEqual(W.FadeIsFading(f), nil, "off: no fade-in")
    NS.HidePresetPicker()
    assertFalse(f:IsShown(), "off: hidden at once")
    done()
end)

-- ── the containers (HUD displays on the engine's ancestry) ───────────────────────────────────

--- The first live container whose anchor is shown, with its stored config.
local function firstShown(NS)
    local ids = {}
    for id in pairs(NS.ContainerManager.instances) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local inst = NS.ContainerManager.instances[id]
        if inst.anchor and inst.anchor:IsShown() then return inst, inst:Cfg() end
    end
end

test("fade: a container hides at once on the stand-down and fades in to its opacity on the stand-up", function()
    local NS, _, W, _, live, done = fresh()
    local inst, cfg = firstShown(NS)
    assertTrue(inst ~= nil, "a starter container is on screen")
    recordAlpha(inst.anchor)
    live()
    cfg.layout.alpha = 0.5
    NS.SetByPath("alpha", 0.8)
    NS.SetByPath("enabled", false)
    -- red under: a fader that is not marked secure (the anchor would fade out over the stand-down,
    -- its engine already off)
    assertFalse(inst.anchor:IsShown(), "hidden at once: no fade-out on the engine's ancestry")
    assertEqual(W.FadeIsFading(inst.anchor), nil)
    NS.SetByPath("enabled", true)
    -- red under: a plain anchor:Show() in ApplyAnchorShown (no fade-in)
    assertTrue(inst.anchor:IsShown())
    assertEqual(W.FadeIsFading(inst.anchor), "in", "the stand-up fades it in")
    W.FadeStep(0.1)
    assertTrue(inst.anchor:GetAlpha() < 0.4, "part way")
    W.FadeStep(0.2)
    -- red under: no resting alpha stated to the fader (it ends at 1, over the two opacities)
    assertNear(inst.anchor:GetAlpha(), 0.4, 1e-6, "its own opacity times Master opacity")
    done()
end)

test("fade: an opacity change during a container's fade-in moves where it ends, not where it is", function()
    local NS, _, W, _, live, done = fresh()
    local inst = firstShown(NS)
    recordAlpha(inst.anchor)
    live()
    NS.SetByPath("enabled", false)
    NS.SetByPath("enabled", true)
    W.FadeStep(0.05)
    local mid = inst.anchor:GetAlpha()
    NS.SetByPath("alpha", 0.5)
    -- red under: a bare SetAlpha in ApplyAlpha (the anchor jumps to the new opacity mid-fade)
    assertNear(inst.anchor:GetAlpha(), mid, 1e-9, "the fade keeps its own alpha")
    W.FadeStep(0.5)
    assertNear(inst.anchor:GetAlpha(), 0.5, 1e-6, "and ends at the new opacity")
    -- With no fade running, an opacity change takes at once, as before.
    NS.SetByPath("alpha", 0.7)
    assertNear(inst.anchor:GetAlpha(), 0.7, 1e-6)
    done()
end)

test("fade: a container is not shown or faded under combat lockdown, and its stand-up waits for the end", function()
    local NS, m, W, _, live, done = fresh()
    local inst = firstShown(NS)
    recordAlpha(inst.anchor)
    live()
    NS.SetByPath("enabled", false)
    m.InCombatLockdown = function() return true end
    NS.SetByPath("enabled", true)
    -- red under: an anchor Show (plain or faded) under lockdown, where the engine's ancestry is protected
    assertFalse(inst.anchor:IsShown(), "held in combat")
    assertEqual(W.FadeIsFading(inst.anchor), nil)
    m.InCombatLockdown = function() return false end
    m.__fireEvent("PLAYER_REGEN_ENABLED")
    assertTrue(inst.anchor:IsShown(), "shown once combat ends")
    W.FadeFinish()
    assertNear(inst.anchor:GetAlpha(), 1, 1e-6)
    done()
end)

-- ── test mode's placeholders (TS2-1 of docs/test-sim/2026-12-16) ─────────────────────────────

--- The placeholders `inst` draws now, of every style's pool.
local function placeholders(inst)
    local out = {}
    for _, pool in pairs(inst.previewPools or {}) do
        for _, f in ipairs(pool.active) do out[#out + 1] = f end
    end
    return out
end

test("fade: /am test fades each container's placeholders in through their holder, under the anchor (TS2-1)", function()
    local NS, m, W, _, live, done = fresh()
    local inst = firstShown(NS)
    live()
    NS.Slash:OnSlash("test")
    m.__fireTimers()
    local holder = inst.previewHolder
    -- red under: placeholders parented to the anchor with no fader (no holder, nothing fading)
    assertTrue(holder ~= nil, "the placeholders' holder is built")
    assertTrue(holder.__parent == inst.anchor, "under the anchor")
    assertTrue(holder:IsShown(), "shown at once")
    assertEqual(W.FadeIsFading(holder), "in", "fading in")
    local fd = W.FaderOf(holder)
    assertEqual(fd:Alpha(), 0, "from nothing")
    local shown = placeholders(inst)
    assertTrue(#shown > 0, "placeholders are drawn")
    for i, f in ipairs(shown) do
        assertTrue(f.__parent == holder, "placeholder " .. i .. " is a child of the holder")
        assertTrue(f:IsShown(), "placeholder " .. i .. " is shown")
    end
    -- The anchor is not what fades: it is the engine's ancestry and stays as it was.
    assertEqual(W.FadeIsFading(inst.anchor), nil, "the anchor is left alone")
    W.FadeStep(0.1)
    local mid = fd:Alpha()
    assertTrue(mid > 0 and mid < 1, "part way at half the default 0.2 s")
    W.FadeStep(0.2)
    assertEqual(W.FadeIsFading(holder), nil)
    assertEqual(fd:Alpha(), 1, "at full alpha: the anchor carries the opacities")
    -- red under: a re-dress that fades the holder again (Preview.Show fading on every dress)
    NS.Slash:OnSlash("test full")
    m.__fireTimers()
    assertTrue(#placeholders(inst) > #shown, "the full set is drawn")
    assertEqual(W.FadeIsFading(holder), nil, "the full switch while on starts no second fade")
    assertEqual(fd:Alpha(), 1)
    done()
end)

test("fade: test mode off hides the placeholders at once, mid-fade, and a new start fades in from nothing (TS2-1)", function()
    local NS, m, W, _, live, done = fresh()
    local inst = firstShown(NS)
    live()
    NS.Slash:OnSlash("test")
    m.__fireTimers()
    W.FadeStep(0.05)
    local holder = inst.previewHolder
    assertEqual(W.FadeIsFading(holder), "in", "mid-fade")
    NS.Slash:OnSlash("test")
    m.__fireTimers()
    assertFalse(NS.State.testMode, "the bare verb ended the mode")
    -- red under: a hide routed through NS.FadeHide (the holder stays shown over the live auras while it
    -- fades out), or a fade left running on the hidden holder
    assertFalse(holder:IsShown(), "hidden at once")
    assertEqual(W.FadeIsFading(holder), nil, "no fade left running")
    assertEqual(#placeholders(inst), 0, "no placeholder drawn")
    NS.Slash:OnSlash("test")
    m.__fireTimers()
    assertEqual(W.FadeIsFading(holder), "in", "a new start fades in again")
    assertEqual(W.FaderOf(holder):Alpha(), 0, "from nothing")
    NS.Slash:OnSlash("test")
    -- With the fade switched off the placeholders show at once (the library's own config).
    NS.SetByPath("general.fade", false)
    NS.Slash:OnSlash("test")
    m.__fireTimers()
    assertTrue(holder:IsShown())
    assertEqual(W.FadeIsFading(holder), nil, "fade off: shown at once")
    assertEqual(W.FaderOf(holder):Alpha(), 1)
    done()
end)

test("fade: test mode started inside the stand-up's fade adds no second one, at the container's opacity (TS2-3)", function()
    local NS, m, W, _, live, done = fresh()
    local inst, cfg = firstShown(NS)
    recordAlpha(inst.anchor)
    cfg.layout.alpha = 0.5
    NS.SetByPath("alpha", 0.8)
    -- Drawn once before, so the holder is there and the mode is one the stand-down has to end.
    NS.Slash:OnSlash("test")
    m.__fireTimers()
    assertTrue(#placeholders(inst) > 0, "test mode on")
    live()
    NS.SetByPath("enabled", false)
    m.__fireTimers()
    assertFalse(inst.anchor:IsShown(), "the stand-down hides the container at once")
    assertEqual(#placeholders(inst), 0, "and its placeholders")
    NS.SetByPath("enabled", true)
    m.__fireTimers()
    -- The stand-down ended the mode (AM-57; tests/test_disabled.lua): live auras come back.
    assertEqual(#placeholders(inst), 0, "no placeholder comes back with the stand-up")
    -- red under: a stand-up that shows the anchor with a bare Show (no fade-in, alpha never 0)
    assertEqual(W.FadeIsFading(inst.anchor), "in", "the anchor fades in")
    assertEqual(inst.anchor:GetAlpha(), 0, "from nothing")
    NS.Slash:OnSlash("test")
    m.__fireTimers()
    local shown = placeholders(inst)
    assertTrue(#shown > 0, "the placeholders are drawn")
    for i, f in ipairs(shown) do assertTrue(f:IsShown(), "placeholder " .. i .. " is shown") end
    -- red under: the holder faded too (a doubled ramp under the anchor's)
    assertEqual(W.FadeIsFading(inst.previewHolder), nil, "one fade: the holder shows at once under it")
    assertTrue(inst.previewHolder:IsShown())
    W.FadeStep(0.1)
    local mid = inst.anchor:GetAlpha()
    assertTrue(mid > 0 and mid < 0.4, "part way")
    W.FadeStep(0.2)
    assertNear(inst.anchor:GetAlpha(), 0.4, 1e-6, "its own opacity times Master opacity")
    done()
end)
