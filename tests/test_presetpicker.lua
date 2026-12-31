-- tests/test_presetpicker.lua -- settings/PresetPicker.lua: the first-run preset picker (AM-PR05; spec
-- sections 5, 6 and 7). When it is due (a new profile, once, the addon standing up), that it shows
-- before the skin picker and holds it until it closes, what a pick, Apply, Empty, Not now, the close
-- control and Escape each do to the profile, and that combat holds it. Every case writes the profile,
-- so each builds its own environment (tests/fresh_env.lua). A fresh profile holds the harness's
-- starter containers and has not seen the picker.

local freshEnv = dofile("tests/fresh_env.lua")

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil, assertNear =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil, T.assertNear

--- A fresh environment whose skin picker is a recorder (`calls`, one spec per showing), with chat
--- captured in `lines`.
local function fresh(opts)
    local NS, m = freshEnv(opts)
    local calls = {}
    NS.Helpers.SkinPicker = function(spec)
        calls[#calls + 1] = spec
        return { spy = true }
    end
    local lines = {}
    rawset(m.DEFAULT_CHAT_FRAME, "AddMessage", function(_, msg) lines[#lines + 1] = tostring(msg) end)
    return NS, m, calls, lines
end

--- Record StaticPopup_Show calls; each popup a table, as the client's is. StaticPopup_Hide hides
--- each shown one of that kind, running its OnHide once, as the client's does.
local function popups(m)
    local shown = {}
    m.StaticPopup_Show = function(which, a1, a2)
        local popup = { which = which, a1 = a1, a2 = a2 }
        shown[#shown + 1] = popup
        return popup
    end
    m.StaticPopup_Hide = function(which)
        for _, popup in ipairs(shown) do
            if popup.which == which and not popup.hidden then
                popup.hidden = true
                m.StaticPopupDialogs[which].OnHide(popup, popup.data)
            end
        end
    end
    return shown
end

--- The player's Apply on popup `popup`: OnAccept, then the hide every answer makes.
local function accept(m, popup)
    local dialog = m.StaticPopupDialogs.AURAMASTER_APPLY_PRESET
    if popup.hidden then return end
    dialog.OnAccept(popup, popup.data)
    if not popup.hidden then popup.hidden = true; dialog.OnHide(popup, popup.data) end
end

--- The ids of the profile's containers, in order, as text.
local function ids(NS)
    local out = {}
    for _, c in ipairs(NS.Database.GetContainers()) do out[#out + 1] = tostring(c.id) end
    return table.concat(out, ",")
end

local WINDOW = "AuraMasterPresetPicker"

local function anyLine(lines, needle)
    for _, l in ipairs(lines) do if l:find(needle, 1, true) then return true end end
    return false
end

-- ── when it is due ───────────────────────────────────────────────────────────────────────────

test("picker: due on new profile only", function()
    local NS = fresh()
    -- red under: a picker due on a profile that has closed it, or never due on a new one
    assertTrue(NS.PresetPickerDue(), "a fresh install's profile has not seen it")
    NS.Presets.MarkPickerSeen()
    assertFalse(NS.PresetPickerDue(), "a profile that closed it")
    local migrated = fresh({ savedVariables = {
        profiles = { Default = { seeded = true, nextContainerId = 2,
            containers = { [1] = { name = "Mine", unit = "player", auraType = "HELPFUL", style = "bars" } },
            containerOrder = { 1 } } },
        global = { schemaVersion = 18 },
    } })
    assertTrue(migrated.PresetPickerDue(), "a profile migrated from v18 is offered it once (spec section 18.5)")
    migrated.SetByPath("global.presets.pickerSeen", true)
    assertFalse(migrated.PresetPickerDue(), "and never once the account has seen it")
    local NS3 = fresh()
    NS3.SetByPath("enabled", false)
    NS3.SyncEnabled()
    assertFalse(NS3.PresetPickerDue(), "a stood-down addon offers no picker")
    assertNil(NS3.MaybeShowPresetPicker())
end)

test("picker: the latch is a settings row, written through the seam", function()
    local NS = fresh()
    local row = NS.FindSchemaRow("presets.pickerSeen")
    -- red under: a latch with no row (`/am get|set|reset` cannot reach it), or written beside the seam
    assertTrue(row ~= nil, "a schema row, as skin.pickerSeen has")
    assertTrue(row.skipRender == true and row.effect == "none", "drawn by nothing, re-applies nothing")
    local writes, real = {}, NS.SetByPath
    NS.SetByPath = function(path, ...) writes[#writes + 1] = path; return real(path, ...) end
    NS.Presets.MarkPickerSeen()
    NS.SetByPath = real
    assertEqual(writes[1], "presets.pickerSeen", "MarkPickerSeen writes through the seam")
    assertTrue(NS.GetSetting("presets.pickerSeen"))
    NS.Slash:OnSlash("reset presets.pickerSeen")
    assertTrue(NS.PresetPickerDue(), "a reset of the row offers the picker again")
end)

test("picker: shows before skin picker", function()
    local NS, m, calls = fresh()
    m.__fireEvent("PLAYER_ENTERING_WORLD")
    local f = NS.PresetPicker.frame
    -- red under: the login arming the skin picker's two-second start while the preset picker is due
    assertTrue(f ~= nil and f:IsShown(), "the world entry shows the preset picker at once")
    for _, t in ipairs(m.__timers()) do
        if t.delay == 2 then t.fn() end
    end
    assertEqual(#calls, 0, "no skin picker while the preset picker is up")
    assertEqual(NS.MaybeShowSkinPicker(), nil, "a direct ask is held too")
    assertEqual(#calls, 0)
    f.notNow:__fire("OnClick")
    assertFalse(f:IsShown())
    assertEqual(#calls, 1, "closing the preset picker shows the skin picker next")
    m.__fireEvent("PLAYER_ENTERING_WORLD")
    assertFalse(f:IsShown(), "a second loading screen shows nothing")
end)

test("picker: the footer names the General page's Presets tab, and the body says the skin picker is next", function()
    local NS, m = fresh()
    -- The paint recorder, so the window's font strings keep their text (tests/_kit/mock_paint.lua).
    local restore = dofile("tests/_kit/mock_paint.lua")(m)
    m.__fireEvent("PLAYER_ENTERING_WORLD")
    local f = NS.PresetPicker.frame
    -- red under: the footer still sending the player to Containers > General > Presets (spec 16.4)
    -- (the line is the library footer's left text since LibKa0s#89, `f.footer.left`); and under the
    -- bare "General > Presets", which the General rail entry and General tabs make ambiguous
    -- (options-ui-§21's location strings; settings rework 2026-12-09, S-1)
    assertEqual(f.footer.left:GetText(), NS.L["Change it later on the General page > Presets."])
    -- red under: the second sentence riding the footer's one unwrapped line, cut to "..." (the
    -- review of AD-89-AM): it is a body line of its own, shown while the skin picker is due
    assertTrue(f.nextHint:IsShown(), "the first-run showing says what opens next")
    assertEqual(f.nextHint:GetText(), NS.L["The skin picker opens next."])
    f.notNow:__fire("OnClick")
    NS.SkinPickerDue = function() return false end
    NS.ShowPresetPicker()
    assertEqual(f.footer.left:GetText(), NS.L["Change it later on the General page > Presets."], "with the skin picker no longer due")
    assertFalse(f.nextHint:IsShown(), "and no next-window line")
    NS.HidePresetPicker()
    restore()
end)

-- The footer's left line is one line with word wrap off, LEFT+8 to RIGHT-8 (FOOTER.PAD): 284 px on
-- this 300 px window. The mock measures no glyphs, so the budget is a character count: 48 characters
-- of GameFontHighlightSmall (about 5.5 px each at its 10 pt, wider than its average) is about 264 px,
-- 20 px inside the line. It was 45 (under 250 px) until options-ui-§21's "the General page" form took
-- the line to 46 characters (settings rework 2026-12-09, S-1).
test("picker: every footer line the window can show fits the footer's single line", function()
    local NS, m = fresh()
    local restore = dofile("tests/_kit/mock_paint.lua")(m)
    local seen = {}
    for _, due in ipairs({ true, false }) do
        NS.SkinPickerDue = function() return due end
        NS.ShowPresetPicker()
        seen[#seen + 1] = NS.PresetPicker.frame.footer.left:GetText()
        NS.HidePresetPicker()
    end
    restore()
    for _, line in ipairs(seen) do
        -- red under: the 65-character two-sentence line of a first-run showing (about 330-360 px)
        assertTrue(#line > 0 and #line <= 48, "the footer line is " .. #line .. " characters: " .. line)
    end
end)

-- LibKa0s#89 (standalone-windows, *The footer* and *Window chrome geometry*, WowAddonStandards
-- v2.110.0): the window's footer line is the library's W.Footer, 24 px, on its bottom edge, painted
-- from this addon's skin, and the body ends above it.
test("picker: the footer is the library's W.Footer, FOOTER.HEIGHT tall, the buttons ending above it", function()
    local NS, m = fresh()
    local W = m.LibStub("LibKa0s-Widgets-1.0")
    local built, real = {}, W.Footer
    W.Footer = function(parent, opts)
        local foot = real(parent, opts)
        built[#built + 1] = { parent = parent, opts = opts, foot = foot }
        return foot
    end
    local heights, rows = {}, {}
    local mk = m.CreateFrame
    m.CreateFrame = function(kind, name, ...)
        local f = mk(kind, name, ...)
        if name == "AuraMasterPresetPicker" then
            rawset(f, "SetHeight", function(self, h) heights[#heights + 1] = h; return self end)
        end
        return f
    end
    m.__fireEvent("PLAYER_ENTERING_WORLD")
    m.CreateFrame = mk
    local f = NS.PresetPicker.frame
    for _, key in ipairs({ "apply", "notNow" }) do
        rawset(f[key], "SetPoint", function(self, _, _, _, _, y) rows[key] = -y; return self end)
    end
    NS.RefreshPresetPicker()
    W.Footer = real
    -- red under: the hand-built GameFontDisableSmall line stacked as the window's last row
    assertEqual(#built, 1, "one footer, the library's")
    assertTrue(built[1].parent == f, "across the window's bottom edge")
    assertTrue(f.footer == built[1].foot, "the window's footer is it")
    assertEqual(built[1].opts.owner, "AuraMaster", "painted from this addon's skin")
    assertTrue(f.footer.line ~= nil, "with the library's hairline")
    assertEqual(W.FOOTER.HEIGHT, 24, "the standard's footer height")
    local h = heights[#heights]
    local bottom = rows.notNow + 22   -- the buttons' row is ROW_H tall
    assertEqual(rows.apply, rows.notNow, "Apply and Not now share the last row")
    -- the body ends FOOTER.HEIGHT above the bottom edge, plus the window's own row gap
    assertEqual(h - bottom, W.FOOTER.HEIGHT + 8, "the buttons end a gap above the footer")
    NS.HidePresetPicker()
end)

test("picker: a profile that has seen it arms the skin picker's start as before", function()
    local NS, m, calls = fresh()
    NS.Presets.MarkPickerSeen()
    m.__fireEvent("PLAYER_ENTERING_WORLD")
    assertTrue(NS.PresetPicker.frame == nil or not NS.PresetPicker.frame:IsShown())
    local armed = 0
    for _, t in ipairs(m.__timers()) do
        if t.delay == 2 then armed = armed + 1; t.fn() end
    end
    assertEqual(armed, 1)
    assertEqual(#calls, 1)
end)

-- ── existing players see it once per account (spec section 18.5) ────────────────────────────

local ACCOUNT_PATH = "global.presets.pickerSeen"

--- SavedVariables from before the presets: two seeded profiles of the player's own, at schema v18,
--- and no account latch. The v19 step marks both profiles seen.
local function existingAccount()
    local function profile(name, unit)
        return { seeded = true, nextContainerId = 2,
            containers = { [1] = { name = name, unit = unit, auraType = "HELPFUL", style = "bars" } },
            containerOrder = { 1 } }
    end
    return {
        profileKeys = {},
        profiles = { Default = profile("Mine", "player"), Alt = profile("Alt's", "target") },
        global = { schemaVersion = 18 },
    }
end

--- A relog: the logout strip, then a new environment over what was saved.
local function relog(NS, m)
    m.__logout()
    return fresh({ savedVariables = NS.Database.DeepCopy(NS.db.sv) })
end

test("picker: an existing profile sees the picker once per account", function()
    local NS, m = fresh({ savedVariables = existingAccount() })
    -- red under: a picker keyed on the profile alone, which v19 marked seen on every existing profile
    assertTrue(NS.db.profile.presets.pickerSeen, "the v19 step still marks the profile")
    assertTrue(NS.PresetPickerDue(), "the account has never seen it: due once")
    m.__fireEvent("PLAYER_ENTERING_WORLD")
    local f = NS.PresetPicker.frame
    assertTrue(f ~= nil and f:IsShown(), "shown at the next login, on the active profile")
    f.notNow:__fire("OnClick")
    assertTrue(NS.GetSetting(ACCOUNT_PATH), "the account latch is set")
    assertFalse(NS.PresetPickerDue())
    local again, m2 = relog(NS, m)
    assertFalse(again.PresetPickerDue(), "never again after a relog")
    m2.__fireEvent("PLAYER_ENTERING_WORLD")
    assertTrue(again.PresetPicker.frame == nil or not again.PresetPicker.frame:IsShown())
    again.db:SetProfile("Alt")
    assertFalse(again.PresetPickerDue(), "nor on the account's other existing profile")
end)

test("picker: closing it by any route marks it shown for every profile", function()
    local routes = {
        apply = function(f, m)
            local shown = popups(m)
            f.apply:__fire("OnClick")
            if shown[1] then accept(m, shown[1]) end
        end,
        ["not now"] = function(f) f.notNow:__fire("OnClick") end,
        close = function(f) f.close:__fire("OnClick") end,
        escape = function(f) f:Hide(); f:__fire("OnHide") end,
    }
    for route, close in pairs(routes) do
        local NS, m = fresh({ savedVariables = existingAccount() })
        local f = NS.MaybeShowPresetPicker()
        assertTrue(f ~= nil and f:IsShown(), route .. ": shown")
        close(f, m)
        assertFalse(f:IsShown(), route .. ": closed")
        -- red under: a route that sets the profile's latch and not the account's
        assertTrue(NS.db.global.presets.pickerSeen, route .. ": the account latch is set")
        NS.db:SetProfile("Alt")
        assertFalse(NS.PresetPickerDue(), route .. ": the other profile is not offered it")
        assertTrue(NS.PresetPicker.frame == nil or not NS.PresetPicker.frame:IsShown(), route .. ": down")
    end
    -- A hide this addon makes is not the player's close: the account still owes it.
    local NS = fresh({ savedVariables = existingAccount() })
    NS.MaybeShowPresetPicker()
    NS.HidePresetPicker()
    assertFalse(NS.GetSetting(ACCOUNT_PATH), "this addon's own hide writes no account latch")
    assertTrue(NS.PresetPickerDue())
end)

test("picker: a brand-new install does not see it twice", function()
    local NS, m = fresh()
    assertFalse(NS.GetSetting(ACCOUNT_PATH), "a new account has not seen it")
    m.__fireEvent("PLAYER_ENTERING_WORLD")
    local f = NS.PresetPicker.frame
    assertTrue(f ~= nil and f:IsShown(), "the first profile shows the first-run picker")
    f.notNow:__fire("OnClick")
    -- red under: the first-run close leaving the account latch unset, so the next login shows it again
    assertTrue(NS.GetSetting(ACCOUNT_PATH), "its close marks the account too")
    assertTrue(NS.db.profile.presets.pickerSeen, "and the profile")
    local again, m2 = relog(NS, m)
    m2.__fireEvent("PLAYER_ENTERING_WORLD")
    assertFalse(again.PresetPickerDue(), "not offered a second time")
    assertTrue(again.PresetPicker.frame == nil or not again.PresetPicker.frame:IsShown())
    again.db:SetProfile("BrandNew")
    assertTrue(again.PresetPickerDue(), "a profile made later is still offered it (spec section 18.4)")
end)

test("picker: combat holds it until it can show", function()
    local NS, m = fresh({ savedVariables = existingAccount() })
    m.__lockdown = true
    m.__fireEvent("PLAYER_ENTERING_WORLD")
    -- red under: an existing account's showing dropped by combat rather than held for its end
    assertTrue(NS.PresetPicker.frame == nil or not NS.PresetPicker.frame:IsShown(), "nothing in combat")
    assertFalse(NS.GetSetting(ACCOUNT_PATH), "held, not marked")
    m.__lockdown = false
    m.__fireEvent("PLAYER_REGEN_ENABLED")
    local f = NS.PresetPicker.frame
    assertTrue(f ~= nil and f:IsShown(), "the combat edge shows it")
    f.close:__fire("OnClick")
    assertTrue(NS.GetSetting(ACCOUNT_PATH))
end)

test("picker: an existing player's containers stay unless they apply and confirm", function()
    local NS, m = fresh({ savedVariables = existingAccount() })
    local shown = popups(m)
    local f = NS.MaybeShowPresetPicker()
    f.dd.onSelect("advanced")
    assertTrue(NS.Presets.IsPreviewing(), "a pick previews")
    f.notNow:__fire("OnClick")
    assertEqual(NS.Database.GetContainers()[1].name, "Mine", "Not now: the player's own container back")
    assertEqual(#NS.Database.GetContainers(), 1)
    -- Opened again on demand: Apply asks, and a Cancel writes nothing.
    f = NS.ShowPresetPicker()
    f.dd.onSelect("advanced")
    f.apply:__fire("OnClick")
    -- red under: the first-run no-confirm path taken over a profile the seed never wrote
    assertEqual(#shown, 1, "Replace asks first")
    assertEqual(shown[1].a1, 1, "naming the player's one container")
    m.StaticPopupDialogs.AURAMASTER_APPLY_PRESET.OnHide(shown[1], shown[1].data)   -- Cancel
    f.notNow:__fire("OnClick")
    assertEqual(NS.Database.GetContainers()[1].name, "Mine", "a Cancel keeps the player's container")
    f = NS.ShowPresetPicker()
    f.dd.onSelect("advanced")
    f.apply:__fire("OnClick")
    accept(m, shown[2])
    assertEqual(#NS.Database.GetContainers(), NS.PresetData.Count("advanced"), "Apply and confirm: replaced")
end)

test("picker: the account latch is a global row, written through the seam", function()
    local NS = fresh()
    local row = NS.FindSchemaRow(ACCOUNT_PATH)
    -- red under: an account latch with no row, or stored in the profile
    assertTrue(row ~= nil, "a schema row in the global store")
    assertTrue(row.skipRender == true and row.effect == "none", "drawn by nothing, re-applies nothing")
    assertEqual(NS.DefaultFor(ACCOUNT_PATH), false, "the default from defaults/Profile.lua's global table")
    local writes, real = {}, NS.SetByPath
    NS.SetByPath = function(path, ...) writes[#writes + 1] = path; return real(path, ...) end
    NS.Presets.MarkPickerSeen()
    NS.SetByPath = real
    assertTrue(writes[1] == ACCOUNT_PATH or writes[2] == ACCOUNT_PATH, "MarkPickerSeen writes it through the seam")
    assertTrue(NS.db.global.presets.pickerSeen, "stored account-wide")
    assertNil(NS.db.profile.global, "nothing written into the profile")
    NS.Helpers.RestoreDefaults("general")
    assertTrue(NS.GetSetting(ACCOUNT_PATH), "a page's Defaults leaves the account latch alone")
    NS.Slash:OnSlash("reset " .. ACCOUNT_PATH)
    assertFalse(NS.GetSetting(ACCOUNT_PATH), "`/am reset` names it and brings it back")
end)

-- ── the window ───────────────────────────────────────────────────────────────────────────────

test("picker: the window is a movable, clamped DIALOG, closed by Escape", function()
    local NS, m = fresh()
    -- The window's build, recorded: the kit's frames answer these setters with no record.
    local rec, real = {}, m.CreateFrame
    m.CreateFrame = function(kind, name, parent, template)
        local f = real(kind, name, parent, template)
        if name == WINDOW then
            rawset(f, "SetFrameStrata", function(self, v) rec.strata = v; return self end)
            rawset(f, "SetToplevel", function(self, v) rec.toplevel = v; return self end)
            rawset(f, "SetClampedToScreen", function(self, v) rec.clamped = v; return self end)
            rawset(f, "SetMovable", function(self, v) rec.movable = v; return self end)
            rawset(f, "SetPoint", function(self, ...)
                -- The window's own anchor: the one placed on UIParent (the kit's font strings are
                -- the frame itself, so their points land here too).
                if select(2, ...) == m.UIParent then rec.anchor = { ... } end
                return self
            end)
        end
        return f
    end
    local f = NS.MaybeShowPresetPicker()
    assertTrue(f ~= nil and f:IsShown())
    assertEqual(rec.strata, "DIALOG", "frame-layering: the skin picker's layer")
    assertTrue(rec.movable and rec.clamped and rec.toplevel, "movable, clamped and toplevel")
    local listed = false
    for _, n in ipairs(m.UISpecialFrames) do listed = listed or n == WINDOW end
    assertTrue(listed, "Escape closes it (UISpecialFrames)")
    assertTrue(f.close ~= nil and f.apply ~= nil and f.notNow ~= nil and f.dd ~= nil)
    assertFalse(f.status:IsShown(), "nothing is previewed until a pick")
end)

test("picker: pick previews, close restores, latch set", function()
    local NS, m = fresh()
    local before = ids(NS)
    local f = NS.MaybeShowPresetPicker()
    f.dd.onSelect("intermediate")
    -- red under: a pick that writes nothing, or writes without test mode
    assertTrue(NS.Presets.IsPreviewing(), "a pick previews")
    assertTrue(NS.State.testMode, "in test mode")
    assertEqual(#NS.Database.GetContainers(), NS.PresetData.Count("intermediate"))
    assertTrue(f.status:IsShown(), "the preview line shows")
    -- Picked a moment later: picks closer than the picker's debounce fold into one trailing
    -- preview (tests/test_presetpicker_loading.lua).
    m.__now = m.__now + 1
    f.styleIcons:__fire("OnClick")
    assertTrue(NS.Presets.IsPreviewing(), "a style pick swaps the preview")
    assertEqual(NS.Database.GetContainers()[1].style, "icons")
    f.close:__fire("OnClick")
    assertFalse(f:IsShown())
    assertFalse(NS.Presets.IsPreviewing(), "the close control restores")
    assertFalse(NS.State.testMode, "and turns test mode off")
    assertEqual(ids(NS), before, "the player's own containers, ids included")
    assertTrue(NS.Presets.PickerSeen(), "every close sets the latch")
    assertFalse(NS.PresetPickerDue())
end)

test("picker: Escape restores like Not now", function()
    local NS = fresh()
    local before = ids(NS)
    local f = NS.MaybeShowPresetPicker()
    f.dd.onSelect("healer")
    assertTrue(NS.Presets.IsPreviewing())
    f:Hide()
    f:__fire("OnHide")   -- Escape: the client hides a UISpecialFrames window, then OnHide
    assertFalse(NS.Presets.IsPreviewing())
    assertEqual(ids(NS), before)
    assertTrue(NS.Presets.PickerSeen())
end)

test("picker: apply keeps", function()
    local NS, m = fresh({ simple = true })
    local shown = popups(m)
    local f = NS.MaybeShowPresetPicker()
    f.dd.onSelect("advanced")
    f.apply:__fire("OnClick")
    -- red under: a first-run Apply that asks (nothing of the player's is lost on an untouched seed)
    assertEqual(#shown, 0, "the first-run picker does not ask")
    assertFalse(f:IsShown())
    assertFalse(NS.Presets.IsPreviewing(), "kept: the snapshot is dropped")
    assertFalse(NS.State.testMode, "test mode off")
    assertEqual(#NS.Database.GetContainers(), 20)
    assertTrue(NS.Presets.PickerSeen())
end)

test("picker: Apply with nothing picked keeps what the profile holds", function()
    local NS = fresh()
    local before = ids(NS)
    local f = NS.MaybeShowPresetPicker()
    f.apply:__fire("OnClick")
    assertFalse(f:IsShown())
    assertEqual(ids(NS), before, "no pick, nothing written")
    assertTrue(NS.Presets.PickerSeen())
end)

test("picker: empty previews an empty screen and applies no containers", function()
    local NS, m = fresh({ simple = true })
    local f = NS.MaybeShowPresetPicker()
    f.dd.onSelect("simple")
    assertTrue(NS.Presets.IsPreviewing())
    -- Picked a moment later: picks closer than the picker's debounce fold into one trailing
    -- preview (tests/test_presetpicker_loading.lua).
    m.__now = m.__now + 1
    f.dd.onSelect("empty")
    -- red under: Empty putting the player's own containers back on screen during its preview
    assertTrue(NS.Presets.IsPreviewing(), "Empty is a preview too")
    assertEqual(#NS.Database.GetContainers(), 0, "its preview shows no containers")
    assertTrue(NS.State.testMode, "test mode stays on")
    assertFalse(NS.GetSetting("locked"), "containers stay unlocked")
    assertFalse(f.styleBars:IsShown(), "no Bars / Icons switch for Empty")
    f.apply:__fire("OnClick")
    assertEqual(#NS.Database.GetContainers(), 0, "Empty applied: no containers")
    assertFalse(f:IsShown())
end)

test("picker: Not now after an Empty preview puts the player's containers back", function()
    local NS = fresh({ simple = true })
    local before = ids(NS)
    local f = NS.MaybeShowPresetPicker()
    f.dd.onSelect("empty")
    assertEqual(#NS.Database.GetContainers(), 0, "previewing Empty")
    f.notNow:__fire("OnClick")
    assertEqual(ids(NS), before, "Not now restores the player's own containers")
    assertFalse(NS.Presets.IsPreviewing())
end)

test("picker: every pick turns test mode on and unlocks, whatever the buttons were set to", function()
    local NS, m = fresh({ simple = true })
    local f = NS.MaybeShowPresetPicker()
    for _, name in ipairs({ "simple", "empty", "advanced" }) do
        -- Picked a moment later: picks closer than the picker's debounce fold into one trailing
        -- preview (tests/test_presetpicker_loading.lua).
        m.__now = m.__now + 1
        NS.SetByPath("locked", true)
        if NS.State.testMode then NS.Preview.SetTestMode(false, "test") end
        f.dd.onSelect(name)
        -- red under: a pick that leaves test mode off or the containers locked
        assertTrue(NS.State.testMode, name .. ": test mode on")
        assertFalse(NS.GetSetting("locked"), name .. ": containers unlocked")
    end
end)

test("picker: refused in combat holds", function()
    local NS, m, calls = fresh()
    m.__lockdown = true
    assertNil(NS.MaybeShowPresetPicker(), "nothing shows in combat")
    NS.MaybeShowPresetPicker()
    assertTrue(NS.PresetPicker.frame == nil or not NS.PresetPicker.frame:IsShown())
    assertEqual(NS.MaybeShowSkinPicker(), nil, "the skin picker waits behind a held preset picker")
    m.__lockdown = false
    m.__fireEvent("PLAYER_REGEN_ENABLED")
    local f = NS.PresetPicker.frame
    assertTrue(f ~= nil and f:IsShown(), "the combat edge shows it")
    assertEqual(#calls, 0, "and still no skin picker")
    m.__lockdown = true
    f.dd.onSelect("simple")
    assertFalse(NS.Presets.IsPreviewing(), "a pick in combat is refused")
end)

test("picker: on demand it asks before replacing the player's containers", function()
    local NS, m = fresh()
    NS.Presets.MarkPickerSeen()
    local shown = popups(m)
    local f = NS.ShowPresetPicker()
    assertTrue(f ~= nil and f:IsShown(), "/am preset's window shows whatever the latch says")
    f.dd.onSelect("simple")
    f.apply:__fire("OnClick")
    assertEqual(#shown, 1, "Replace asks first")
    assertEqual(shown[1].which, "AURAMASTER_APPLY_PRESET")
    assertEqual(shown[1].a1, 4, "naming the count it removes: the player's own four, not the preview's")
    assertTrue(f:IsShown(), "the window waits for the answer")
    m.StaticPopupDialogs.AURAMASTER_APPLY_PRESET.OnAccept(shown[1], shown[1].data)
    assertFalse(f:IsShown())
    assertFalse(NS.Presets.IsPreviewing())
    assertEqual(#NS.Database.GetContainers(), 3)
end)

test("picker: a profile event takes it down with a restore, then offers it to the new profile", function()
    local NS = fresh()
    local f = NS.MaybeShowPresetPicker()
    f.dd.onSelect("advanced")
    NS.db:SetProfile("PickerProbe")
    -- AceDB strips what equals its defaults from the profile it leaves, the whole presets table too.
    local left = NS.db.sv.profiles.Default.presets or {}
    assertFalse(left.previewSnapshot ~= nil, "restored into the profile left")
    assertEqual(#NS.db.sv.profiles.Default.containerOrder, 4, "the old profile's own four")
    assertTrue(f:IsShown(), "the new profile has not seen it: shown again, fresh")
    assertFalse(NS.Presets.IsPreviewing())
    assertFalse(left.pickerSeen, "a profile event is not the player's close")
end)

test("picker: HidePresetPicker restores, unmarked", function()
    local NS, _, _, lines = fresh()
    local before = ids(NS)
    local f = NS.MaybeShowPresetPicker()
    f.dd.onSelect("simple")
    NS.HidePresetPicker()
    assertFalse(f:IsShown())
    assertEqual(ids(NS), before)
    assertFalse(NS.Presets.PickerSeen(), "this addon's own hide writes no latch")
    assertFalse(anyLine(lines, "error"))
end)

-- ── the untouched seed (review fixes: the first-run Replace asks once the seed has changed) ───

test("picker: a first-run Apply asks once the player has made a container", function()
    local NS, m = fresh({ simple = true })
    local shown = popups(m)
    local f = NS.MaybeShowPresetPicker()
    assertTrue(NS.Presets.SeedUntouched(), "the seed as written")
    NS.Slash:OnSlash("new")
    -- red under: the no-confirm path keyed on how the window opened, not on the profile
    assertFalse(NS.Presets.SeedUntouched(), "a container made with the window up")
    f.dd.onSelect("simple")
    f.apply:__fire("OnClick")
    assertEqual(#shown, 1, "Replace asks: the player's container would be lost")
    assertEqual(shown[1].a1, NS.PresetData.Count("simple") + 1, "naming the player's own count")
    assertTrue(f:IsShown(), "the window waits for the answer")
end)

test("picker: an edited seed asks too, and an untouched one survives a reload", function()
    local NS = fresh({ simple = true })
    local sv = NS.Database.DeepCopy(NS.db.sv)
    local first = NS.Database.GetContainers()[1]
    local name = first.name
    first.name = "Renamed"
    assertFalse(NS.Presets.SeedUntouched(), "an edited field moves the fingerprint")
    first.name = name
    assertTrue(NS.Presets.SeedUntouched(), "and putting it back restores it")
    -- A /reload with the picker still due: the record is read back from the saved profile.
    local NS2, m2 = fresh({ simple = true, savedVariables = sv })
    local shown = popups(m2)
    assertTrue(NS2.PresetPickerDue())
    assertTrue(NS2.Presets.SeedUntouched(), "the seed reads back the same")
    local f = NS2.MaybeShowPresetPicker()
    f.dd.onSelect("healer")
    f.apply:__fire("OnClick")
    assertEqual(#shown, 0)
    assertFalse(f:IsShown())
end)

test("picker: a profile with no seed record always asks", function()
    local NS, m = fresh()   -- the harness's four: containers the seed never wrote
    local shown = popups(m)
    assertFalse(NS.Presets.SeedUntouched())
    local f = NS.MaybeShowPresetPicker()
    f.dd.onSelect("simple")
    f.apply:__fire("OnClick")
    assertEqual(#shown, 1)
    assertEqual(shown[1].a1, 4)
end)

-- ── /am preset with the first-run window up (review fixes) ───────────────────────────────────

test("picker: /am preset simple with the first-run window up is the player's close", function()
    local NS, m, calls = fresh()
    local shown = popups(m)
    m.__fireEvent("PLAYER_ENTERING_WORLD")
    local f = NS.PresetPicker.frame
    assertTrue(f ~= nil and f:IsShown())
    NS.Slash:OnSlash("preset simple")
    assertFalse(f:IsShown(), "the window goes down")
    -- red under: the slash taking it down through the profile-event hide (no latch, no skin picker)
    assertTrue(NS.Presets.PickerSeen(), "the latch is set")
    assertEqual(#shown, 1, "the player's four: Replace asks")
    assertEqual(#calls, 0, "no skin picker over the confirm")
    local dialog = m.StaticPopupDialogs.AURAMASTER_APPLY_PRESET
    dialog.OnAccept(shown[1], shown[1].data)
    dialog.OnHide(shown[1], shown[1].data)
    assertEqual(#calls, 1, "the skin picker is offered once the confirm is answered")
    dialog.OnHide(shown[1], shown[1].data)
    assertEqual(#calls, 1, "once")
    assertEqual(#NS.Database.GetContainers(), NS.PresetData.Count("simple"))
end)

test("picker: /am preset with the window up offers the skin picker on a Cancel too", function()
    local NS, m, calls = fresh()
    local shown = popups(m)
    NS.MaybeShowPresetPicker()
    NS.Slash:OnSlash("preset advanced")
    assertTrue(NS.Presets.PickerSeen())
    m.StaticPopupDialogs.AURAMASTER_APPLY_PRESET.OnHide(shown[1], shown[1].data)   -- Cancel
    assertEqual(#calls, 1)
    assertEqual(#NS.Database.GetContainers(), 4, "nothing written")
end)

test("picker: /am preset with the window down leaves the latch alone", function()
    local NS, m, calls = fresh()
    local shown = popups(m)
    NS.Slash:OnSlash("preset simple")
    m.StaticPopupDialogs.AURAMASTER_APPLY_PRESET.OnHide(shown[1], shown[1].data)
    assertFalse(NS.Presets.PickerSeen(), "no window closed: the first-run picker is still owed")
    assertEqual(#calls, 0)
end)

-- ── frame-layering-§4: a confirm shown first stays above the window ──────────────────────────

test("picker: showing re-raises a shown StaticPopup", function()
    local NS, m = fresh()
    local raised = {}
    local function popupFrame(name, isShown)
        return { IsShown = function() return isShown end, Raise = function() raised[#raised + 1] = name end }
    end
    m.StaticPopup1 = popupFrame("StaticPopup1", true)
    m.StaticPopup2 = popupFrame("StaticPopup2", false)
    -- red under: show() raising its own window and nothing else
    NS.ShowPresetPicker()
    assertEqual(#raised, 1, "the shown popup, not the hidden one")
    assertEqual(raised[1], "StaticPopup1")
    m.StaticPopup1, m.StaticPopup2 = nil, nil
end)

-- ── the confirm is answered as things stand when it is answered (AM-PR08 review fixes) ───────

test("picker: a pick made under the confirm still applies what the confirm named", function()
    local NS, m, _, lines = fresh()
    NS.Presets.MarkPickerSeen()
    local shown = popups(m)
    local f = NS.ShowPresetPicker()
    f.dd.onSelect("advanced")
    f.apply:__fire("OnClick")
    assertEqual(shown[1].a2, "Advanced")
    f.dd.onSelect("simple")   -- the window stays usable under the confirm
    accept(m, shown[1])
    -- red under: the keep decided at the click (Simple's preview kept, Advanced announced)
    assertEqual(#NS.Database.GetContainers(), NS.PresetData.Count("advanced"), "what the confirm named")
    assertTrue(anyLine(lines, "Applied the Advanced preset"))
    assertFalse(NS.Presets.IsPreviewing(), "no snapshot left behind")
    assertFalse(f:IsShown())
end)

test("picker: combat under the confirm restores, and the answer still applies", function()
    local NS, m, _, lines = fresh()
    NS.Presets.MarkPickerSeen()
    local shown = popups(m)
    local f = NS.ShowPresetPicker()
    f.dd.onSelect("simple")
    f.apply:__fire("OnClick")
    NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")
    assertFalse(NS.Presets.IsPreviewing(), "combat restored the preview")
    -- red under: a window repainted only by its own clicks (the preview line left showing)
    assertFalse(f.status:IsShown(), "the window no longer claims a preview")
    NS.addon:OnCombatChanged("PLAYER_REGEN_ENABLED")
    accept(m, shown[1])
    -- red under: EndPreview(true) on no preview ("No preset is being previewed.", nothing written)
    assertFalse(anyLine(lines, "No preset is being previewed."))
    assertEqual(#NS.Database.GetContainers(), NS.PresetData.Count("simple"))
    assertFalse(f:IsShown())
end)

test("picker: Not now under the confirm takes the confirm down with it", function()
    local NS, m = fresh()
    NS.Presets.MarkPickerSeen()
    local shown = popups(m)
    local before = ids(NS)
    local f = NS.ShowPresetPicker()
    f.dd.onSelect("healer")
    f.apply:__fire("OnClick")
    f.notNow:__fire("OnClick")
    -- red under: a confirm that outlives the window that raised it
    assertTrue(shown[1].hidden, "the confirm goes down with the window")
    m.StaticPopupDialogs.AURAMASTER_APPLY_PRESET.OnAccept(shown[1], shown[1].data)
    assertEqual(ids(NS), before, "a late answer writes nothing")
end)

test("picker: a profile event takes an open preset confirm down unanswered", function()
    local NS, m, calls = fresh()
    local shown = popups(m)
    NS.Slash:OnSlash("preset healer")
    assertEqual(shown[1].a1, 4)
    NS.db:SetProfile("ConfirmProbe")
    -- red under: the confirm left up, its Replace then run on a profile it never counted
    assertTrue(shown[1].hidden, "the profile event hides it")
    local held = #NS.Database.GetContainers()
    m.StaticPopupDialogs.AURAMASTER_APPLY_PRESET.OnAccept(shown[1], shown[1].data)
    assertEqual(#NS.Database.GetContainers(), held, "nothing written into the new profile")
    assertEqual(#NS.db.sv.profiles.Default.containerOrder, 4, "nor the old one")
    assertEqual(#calls, 0, "a hide this addon makes offers no skin picker")
end)

-- ── placed where the skin picker is, opened unlocked, lock and test mode on the window ──
-- (AM-PR10 and AM-PR12; spec sections 15 and 15.1)

--- Record the window's own anchor (`rec.anchor`, its last SetPoint on UIParent, or a bare one-point
--- SetPoint, the CENTER fallback; the kit's child regions are the frame itself and anchor to it) and
--- the heights its layout sets (`rec.heights`), as the shape case records its setters.
local function recordWindow(m)
    local rec, real = { heights = {} }, m.CreateFrame
    m.CreateFrame = function(kind, name, parent, template)
        local f = real(kind, name, parent, template)
        if name == WINDOW then
            rawset(f, "SetPoint", function(self, ...)
                if select("#", ...) == 1 or select(2, ...) == m.UIParent then rec.anchor = { ... } end
                return self
            end)
            rawset(f, "SetHeight", function(self, v) rec.heights[#rec.heights + 1] = v; return self end)
        end
        return f
    end
    return rec
end

--- Whether two { left, right, top, bottom } rectangles share any area.
local function intersects(a, b)
    return a.left < b.right and b.left < a.right and a.bottom < b.top and b.bottom < a.top
end

--- The LibKa0s skin picker's rectangle on a W x H parent: centered across, its center `skinShare` of
--- the way up (libs/LibKa0s/OptionsSkinPicker.lua's place()), the size PresetData.ROOM gives it.
local function skinRect(R, W, H)
    local cy = H * R.skinShare
    return { left = W / 2 - R.skinWidth / 2, right = W / 2 + R.skinWidth / 2,
        top = cy + R.skinHeight / 2, bottom = cy - R.skinHeight / 2 }
end

--- Record what the lock and test-mode buttons say (the kit's font strings are the frame itself and
--- keep no text), then repaint the window so both say it now: `label(btn)` reads the last one.
local function recordLabels(NS, f)
    for _, btn in ipairs({ f.lockToggle, f.testToggle }) do
        rawset(btn.text, "SetText", function(self, v) rawset(self, "__label", v); return self end)
    end
    NS.RefreshPresetPicker()
end

local function label(btn) return rawget(btn.text, "__label") end

test("picker: opens where the skin picker does", function()
    local NS, m = fresh()
    local rec = recordWindow(m)
    local R = NS.PresetData.ROOM
    for _, H in ipairs({ 1080, 768, 1440 }) do
        local W = H * 16 / 9
        NS.Presets.ParentSize = function() return W, H end
        local f = NS.MaybeShowPresetPicker() or NS.ShowPresetPicker()
        local place = NS.PresetPicker.Placement(W, H)
        -- red under: the window placed by its TOP under the lowest call-out block (AM-PR10)
        assertEqual(rec.anchor[1], "CENTER", H .. ": placed by its center, as the skin picker")
        assertTrue(rec.anchor[2] == m.UIParent, H .. ": on UIParent")
        assertEqual(rec.anchor[3], "BOTTOM", H .. ": from UIParent's bottom edge")
        assertEqual(rec.anchor[4], 0, H .. ": centered across")
        assertNear(rec.anchor[5], H * 0.75, 0.001, H .. ": 75% of the way up")
        assertEqual(R.skinShare, 0.75, "the skin picker's share (libs/LibKa0s/OptionsSkinPicker.lua HEIGHT_SHARE)")
        assertNear((place.top + place.bottom) / 2, H * 0.75, 0.001, H .. ": the placement's center")
        assertNear((place.left + place.right) / 2, W / 2, 0.001, H .. ": the placement is centered across")
        assertEqual(place.top - place.bottom, R.pickerHeight, H .. ": the room it is given")
        assertTrue(place.top <= H and place.bottom >= 0, H .. ": on the screen")
        -- The placement no longer reads any preset's call-outs (spec section 15.1).
        local real = NS.PresetData.CalloutRect
        NS.PresetData.CalloutRect = function() error("the picker placement read a call-out block") end
        local again = NS.PresetPicker.Placement(W, H)
        NS.PresetData.CalloutRect = real
        assertEqual(again.top, place.top, H .. ": the same without the call-outs")
        -- The window's laid-out height fits the room it is given, in every state it shows.
        f.dd.onSelect("advanced")
        for _, h in ipairs(rec.heights) do assertTrue(h <= R.pickerHeight, "laid out within its room: " .. h) end
        f.notNow:__fire("OnClick")
    end
    -- UIParent unreadable: the bare CENTER, as the skin picker's place() falls back.
    NS.Presets.ParentSize = function() return 0, 0 end
    NS.ShowPresetPicker()
    assertEqual(#rec.anchor, 1, "the fallback has no parent or offset")
    assertEqual(rec.anchor[1], "CENTER", "the fallback")
    local fb = NS.PresetPicker.Placement(nil, nil)
    assertNear((fb.top + fb.bottom) / 2, 1080 * 0.75, 0.001, "the pure fallback is 1920 x 1080")
end)

test("picker: the call-out block starts at the picker's top for every preset", function()
    local NS = fresh()
    local D, R = NS.PresetData, NS.PresetData.ROOM
    -- 16:9, 16:10, 21:9, 4:3 and 5:4 at 1080 tall, 16:9 at 1440, and 768 tall (UI scale off).
    for _, scr in ipairs({ { 1920, 1080 }, { 1728, 1080 }, { 2520, 1080 }, { 1440, 1080 }, { 1350, 1080 },
        { 2560, 1440 }, { 1365, 768 }, { 1792, 768 }, { 1024, 768 } }) do
        local W, H = scr[1], scr[2]
        local place, skin = NS.PresetPicker.Placement(W, H), skinRect(R, W, H)
        assertTrue(place.bottom >= R.margin and place.left >= 0 and place.right <= W, W .. ": the picker on the screen")
        -- The two pickers share one spot and never show at once.
        assertTrue(intersects(place, skin), W .. ": the picker is where the skin picker is")
        for _, name in ipairs(D.NAMES) do
            for _, look in ipairs(D.LOOKS) do
                local block, where = D.CalloutRect(name, look, W, H), ("%s/%s at %dx%d"):format(name, look, W, H)
                if block then
                    -- Spec section 18.3: the block's top at the picker's, which it may overlap, and
                    -- no nearer the top edge than the margin. red under: section 15.1's block, under it
                    assertNear(block.top, math.min(place.top, H - R.margin), 0.5, where .. ": at the picker's top")
                    assertTrue(intersects(block, place), where .. ": over the picker, as the owner accepts")
                    assertTrue(block.bottom >= R.margin - 0.5, where .. ": above the bottom edge")
                end
            end
        end
    end
end)

test("picker: opening unlocks and remembers the lock", function()
    local NS = fresh()
    assertTrue(NS.GetSetting("locked"), "a new profile is locked")
    local writes, real = {}, NS.SetByPath
    NS.SetByPath = function(path, ...) writes[#writes + 1] = path; return real(path, ...) end
    local f = NS.MaybeShowPresetPicker()
    NS.SetByPath = real
    -- red under: a window that opens over locked containers
    assertFalse(NS.GetSetting("locked"), "opening unlocks")
    assertEqual(writes[1], "locked", "through the seam /am unlock writes")
    NS.ShowPresetPicker()
    f.notNow:__fire("OnClick")
    assertTrue(NS.GetSetting("locked"), "the lock it found, back")
    -- Opened over unlocked containers, it leaves them unlocked.
    NS.SetByPath("locked", false)
    f = NS.ShowPresetPicker()
    assertFalse(NS.GetSetting("locked"))
    f.notNow:__fire("OnClick")
    assertFalse(NS.GetSetting("locked"), "unlocked at the open, unlocked after")
end)

test("picker: the lock button flips the lock", function()
    local NS = fresh()
    local f = NS.MaybeShowPresetPicker()
    assertTrue(f.lockToggle ~= nil, "a lock button")
    recordLabels(NS, f)
    assertEqual(label(f.lockToggle), NS.L["Containers: unlocked"], "it says the lock")
    f.lockToggle:__fire("OnClick")
    -- red under: a button that writes nothing, or a label that keeps the old state
    assertTrue(NS.GetSetting("locked"), "locked")
    assertEqual(label(f.lockToggle), NS.L["Containers: locked"])
    f.lockToggle:__fire("OnClick")
    assertFalse(NS.GetSetting("locked"), "unlocked again")
    -- /am lock while the window is up repaints it.
    NS.Slash:OnSlash("lock")
    assertEqual(label(f.lockToggle), NS.L["Containers: locked"], "a lock made elsewhere shows")
end)

test("picker: the test button flips test mode, and turning it off ends a preview", function()
    local NS = fresh()
    local before = ids(NS)
    local f = NS.MaybeShowPresetPicker()
    assertTrue(f.testToggle ~= nil, "a test-mode button")
    recordLabels(NS, f)
    assertEqual(label(f.testToggle), NS.L["Test mode: off"])
    f.testToggle:__fire("OnClick")
    assertTrue(NS.State.testMode, "on")
    assertEqual(label(f.testToggle), NS.L["Test mode: on"])
    assertFalse(NS.Presets.IsPreviewing(), "test mode alone previews nothing")
    f.testToggle:__fire("OnClick")
    assertFalse(NS.State.testMode, "off")
    f.dd.onSelect("advanced")
    assertTrue(NS.Presets.IsPreviewing() and NS.State.testMode)
    assertEqual(label(f.testToggle), NS.L["Test mode: on"], "a pick's test mode shows")
    f.testToggle:__fire("OnClick")
    -- red under: test mode off with the preset's containers left in the profile
    assertFalse(NS.State.testMode)
    assertFalse(NS.Presets.IsPreviewing(), "the preview ends, as Not now ends it")
    assertEqual(ids(NS), before, "the player's own containers back")
    assertFalse(f.status:IsShown(), "the window no longer claims a preview")
    assertTrue(f:IsShown(), "and stays up")
end)

test("picker: its two buttons follow a switch made elsewhere, on every showing (AM-52)", function()
    local NS = fresh()
    NS.ShowPresetPicker()
    local f = NS.PresetPicker.frame
    f.notNow:__fire("OnClick")
    NS.ShowPresetPicker()
    recordLabels(NS, f)
    -- red under: the subscriptions dropped by the first close and not taken again by the next show
    NS.Preview.SetTestMode(true)
    assertEqual(label(f.testToggle), NS.L["Test mode: on"])
    NS.SetByPath("locked", true)
    assertEqual(label(f.lockToggle), NS.L["Containers: locked"])
    NS.SetByPath("locked", false)
    assertEqual(label(f.lockToggle), NS.L["Containers: unlocked"])
end)

test("picker: apply leaves containers locked and test mode off", function()
    local NS = fresh({ simple = true })
    NS.SetByPath("locked", false)
    local f = NS.MaybeShowPresetPicker()
    f.dd.onSelect("advanced")
    f.apply:__fire("OnClick")
    -- red under: Apply putting back the unlocked state the window found
    assertFalse(f:IsShown())
    assertEqual(#NS.Database.GetContainers(), 20)
    assertTrue(NS.GetSetting("locked"), "locked")
    assertFalse(NS.State.testMode, "test mode off")
    -- Nothing picked, test mode on as the window opened (owner, 2026-11-15): Apply still locks and
    -- turns it off.
    f = NS.ShowPresetPicker()
    assertTrue(NS.State.testMode)
    f.apply:__fire("OnClick")
    assertTrue(NS.GetSetting("locked"))
    assertFalse(NS.State.testMode)
end)

test("picker: not now, close and escape put the lock back and test mode off", function()
    local routes = {
        ["not now"] = function(f) f.notNow:__fire("OnClick") end,
        close = function(f) f.close:__fire("OnClick") end,
        escape = function(f) f:Hide(); f:__fire("OnHide") end,
    }
    for route, close in pairs(routes) do
        for _, lockedAtOpen in ipairs({ true, false }) do
            local NS = fresh()
            NS.SetByPath("locked", lockedAtOpen)
            local before = ids(NS)
            local f = NS.MaybeShowPresetPicker()
            f.dd.onSelect("healer")
            f.lockToggle:__fire("OnClick")
            f.lockToggle:__fire("OnClick")
            f.lockToggle:__fire("OnClick")   -- left locked, whatever it opened on
            close(f)
            local where = ("%s, opened %s"):format(route, lockedAtOpen and "locked" or "unlocked")
            assertEqual(NS.GetSetting("locked") == true, lockedAtOpen, where .. ": the lock it found")
            assertFalse(NS.State.testMode, where .. ": test mode off")
            assertEqual(ids(NS), before, where .. ": restored as before")
        end
    end
    -- Test mode the button turned on, with nothing picked, goes off too.
    local NS = fresh()
    local f = NS.MaybeShowPresetPicker()
    f.testToggle:__fire("OnClick")
    f.notNow:__fire("OnClick")
    assertFalse(NS.State.testMode)
    assertTrue(NS.GetSetting("locked"))
end)

test("picker: /am preset opens unlocked too", function()
    local NS = fresh()
    NS.Presets.MarkPickerSeen()
    NS.Slash:OnSlash("preset")
    local f = NS.PresetPicker.frame
    assertTrue(f ~= nil and f:IsShown())
    assertFalse(NS.GetSetting("locked"), "unlocked")
    f.close:__fire("OnClick")
    assertTrue(NS.GetSetting("locked"))
end)

test("picker: opening unlocks and turns test mode on, the first-run showing and /am preset alike", function()
    -- The first-run showing, with the picker's own behavior (no harness hold, tests/picker_baseline.lua).
    local NS = fresh({ pickerTestMode = true })
    NS.SetByPath("locked", true)
    assertFalse(NS.State.testMode, "test mode off before the window")
    local f = NS.MaybeShowPresetPicker()
    recordLabels(NS, f)
    f.lockToggle:__fire("OnClick"); f.lockToggle:__fire("OnClick") -- repaint the recorded labels
    -- red under: a window that opens with test mode off, as it did before 2026-11-15
    assertTrue(NS.State.testMode, "first run: test mode on as it opens")
    assertFalse(NS.GetSetting("locked"), "first run: unlocked as it opens")
    assertEqual(label(f.testToggle), NS.L["Test mode: on"], "the button says so")
    assertEqual(label(f.lockToggle), NS.L["Containers: unlocked"])
    assertFalse(NS.Presets.IsPreviewing(), "test mode alone previews nothing")
    f.notNow:__fire("OnClick")
    assertFalse(NS.State.testMode, "Not now turns it off")
    assertTrue(NS.GetSetting("locked"), "and puts the lock back")
    -- /am preset, the same.
    NS.Slash:OnSlash("preset")
    assertTrue(NS.State.testMode, "/am preset: test mode on as it opens")
    assertFalse(NS.GetSetting("locked"), "/am preset: unlocked")
    NS.PresetPicker.frame.close:__fire("OnClick")
    assertFalse(NS.State.testMode)
end)

test("picker: a hide this addon makes puts the lock back and test mode off", function()
    local NS = fresh()
    local f = NS.MaybeShowPresetPicker()
    f.testToggle:__fire("OnClick")
    NS.HidePresetPicker()
    assertTrue(NS.GetSetting("locked"), "the stand-down's hide puts the lock back")
    assertFalse(NS.State.testMode)
    assertFalse(f:IsShown())
end)

-- ── the review fixes: a profile event, `/am preset <name>` and a drag under the preview (AM-PR10) ──

test("picker: a profile switch puts the lock back in the profile it opened on", function()
    local NS = fresh()
    local f = NS.MaybeShowPresetPicker()
    local default = NS.db.profile
    assertFalse(NS.GetSetting("locked"), "opened unlocked")
    NS.db:SetProfile("LockProbe")
    -- red under: the lock written only while the profile is still the active one, after the swap
    -- AceDB strips a value equal to its default from the profile it leaves: nil reads locked.
    assertTrue(default.locked ~= false, "the profile left is locked, as it was found")
    assertTrue(f:IsShown(), "offered again to the new profile")
    assertFalse(NS.GetSetting("locked"), "the new profile's own lock, taken off by its showing")
    NS.db:SetProfile("Default")
    assertTrue(NS.db.sv.profiles.LockProbe.locked ~= false, "the probe profile back to locked too")
    assertTrue(f:IsShown(), "Default has not closed it: shown again")
    f.notNow:__fire("OnClick")
    assertTrue(NS.GetSetting("locked"), "Not now on Default: the lock it found there")
    -- An unlocked profile stays unlocked through the same round trip.
    NS.SetByPath("locked", false)
    NS.ShowPresetPicker()
    NS.db:SetProfile("LockProbe")
    assertTrue(default.locked == false, "unlocked when found, unlocked when left")
end)

test("picker: a profile reset under the window keeps the reset's lock", function()
    local NS = fresh()
    NS.SetByPath("locked", false)
    local f = NS.MaybeShowPresetPicker()
    NS.db:ResetProfile()
    -- red under: the hide writing the lock the window found over the reset's default
    assertTrue(f:IsShown(), "a reset profile is offered it again")
    f.notNow:__fire("OnClick")
    assertTrue(NS.GetSetting("locked"), "the default lock, as the reset wrote it")
end)

test("picker: /am preset <name> with the window up puts the lock back and test mode off", function()
    for _, lockedAtOpen in ipairs({ true, false }) do
        local NS, m = fresh()
        local shown = popups(m)
        NS.SetByPath("locked", lockedAtOpen)
        local f = NS.MaybeShowPresetPicker()
        f.dd.onSelect("advanced")
        assertTrue(NS.State.testMode)
        NS.Slash:OnSlash("preset healer")
        local where = lockedAtOpen and "opened locked" or "opened unlocked"
        -- red under: the window going down with the containers left as it set them
        assertFalse(f:IsShown(), where .. ": the window down")
        assertEqual(NS.GetSetting("locked") == true, lockedAtOpen, where .. ": the lock it found")
        assertFalse(NS.State.testMode, where .. ": test mode off")
        accept(m, shown[1])
        assertEqual(NS.GetSetting("locked") == true, lockedAtOpen, where .. ": the answer keeps it")
        assertFalse(NS.State.testMode, where .. ": still off")
        assertTrue(NS.Presets.PickerSeen(), where .. ": a close of the window")
    end
end)

test("picker: a container dragged under the preview keeps its drop on Apply", function()
    local NS = fresh({ simple = true })
    local f = NS.MaybeShowPresetPicker()
    f.dd.onSelect("advanced")
    local id = NS.Database.GetContainers()[1].id
    local drop = { point = "CENTER", relativePoint = "CENTER", x = 123.4, y = -56.7 }
    -- What a drag stop stores (modules/Anchors.lua, SavePosition): the whole section, on this container.
    assertTrue(NS.SetByPath("container.position", drop, id))
    f.apply:__fire("OnClick")
    -- red under: Apply rebuilding the preset from its data over the drop
    assertFalse(f:IsShown())
    assertFalse(NS.Presets.IsPreviewing())
    local kept = NS.GetSetting("container.position", id)
    assertEqual(kept.point, "CENTER")
    assertEqual(kept.x, 123.4, "where it was dragged to")
    assertEqual(kept.y, -56.7)
    assertTrue(NS.GetSetting("locked"), "locked")
    assertFalse(NS.State.testMode, "test mode off")
end)

-- ── the review fixes: a /reload or a logout with the window up (AM-PR11) ───────────────────────

--- A deep copy of `t`, so a second environment reads what the first one saved, not its live tables.
local function copy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = copy(v) end
    return out
end

test("picker: a logout with the window up writes back the lock it found", function()
    for _, lockedAtOpen in ipairs({ true, false }) do
        local NS, m = fresh()
        local where = lockedAtOpen and "opened locked" or "opened unlocked"
        NS.SetByPath("locked", lockedAtOpen)
        local f = NS.MaybeShowPresetPicker()
        f.dd.onSelect("advanced")
        assertFalse(NS.GetSetting("locked"), where .. ": the window unlocked them")
        m.__logout()
        -- red under: the window's lock lived only in the session, so locked=false was what got saved
        assertEqual(NS.GetSetting("locked") == true, lockedAtOpen, where .. ": the lock it found, saved")
        assertFalse(NS.State.testMode, where .. ": test mode off")
        assertFalse(NS.Presets.IsPreviewing(), where .. ": the preview restored")
        assertNil(NS.db.profile.presets.previewSnapshot, where .. ": no snapshot left to save")
        assertFalse(f:IsShown(), where .. ": down")
        assertFalse(NS.Presets.PickerSeen(), where .. ": a logout is not the player's close")
    end
end)

test("picker: after a /reload with the window up, Not now leaves the containers locked", function()
    local NS, m = fresh()
    NS.SetByPath("locked", true)
    NS.MaybeShowPresetPicker()
    m.__logout()
    local saved = copy(NS.db.sv)
    local again = fresh({ savedVariables = saved })
    local f = again.MaybeShowPresetPicker()
    assertTrue(f and f:IsShown(), "not closed before the reload: offered again")
    assertFalse(again.GetSetting("locked"), "opened unlocked")
    f.notNow:__fire("OnClick")
    -- red under: the reload's window finding locked=false, and Not now putting that back
    assertTrue(again.GetSetting("locked"), "locked, as before the reload")
end)

-- ── the unlock hint (spec section 17.5) ──────────────────────────────────────────────────────

--- How many chat lines carry the unlock hint.
local function hints(NS, lines)
    local n, want = 0, NS.L["Type /am unlock to enter unlock mode and move your containers."]
    for _, l in ipairs(lines) do
        if l:find(want, 1, true) then n = n + 1 end
    end
    return n
end

test("picker: every close prints the unlock hint once", function()
    local routes = {
        apply = function(f) f.dd.onSelect("advanced"); f.apply:__fire("OnClick") end,
        ["apply, nothing picked"] = function(f) f.apply:__fire("OnClick") end,
        ["not now"] = function(f) f.dd.onSelect("healer"); f.notNow:__fire("OnClick") end,
        close = function(f) f.close:__fire("OnClick") end,
        escape = function(f) f:Hide(); f:__fire("OnHide") end,
    }
    for route, close in pairs(routes) do
        local NS, _, _, lines = fresh({ simple = true })
        local f = NS.MaybeShowPresetPicker()
        -- red under: a close that says nothing, or a line printed twice
        assertEqual(hints(NS, lines), 0, route .. ": nothing while the window is up")
        close(f)
        assertFalse(f:IsShown(), route .. ": closed")
        assertEqual(hints(NS, lines), 1, route .. ": the hint, once")
        f:__fire("OnHide")
        assertEqual(hints(NS, lines), 1, route .. ": a stray hide after the close prints no second")
        assertTrue(type(NS.PREFIX) == "string" and anyLine(lines, NS.PREFIX .. " " .. NS.L["Type /am unlock to enter unlock mode and move your containers."]),
            route .. ": with the addon's prefix")
    end
    -- /am preset <name> with the window up closes it too: the hint once the confirm is answered.
    local NS, m, _, lines = fresh()
    local shown = popups(m)
    NS.MaybeShowPresetPicker()
    NS.Slash:OnSlash("preset simple")
    assertEqual(hints(NS, lines), 0, "not under the confirm")
    accept(m, shown[1])
    assertEqual(hints(NS, lines), 1, "slash: once the confirm is answered")
    -- A hide this addon makes (a profile event, the stand-down) is not the player's close.
    local NS2, _, _, lines2 = fresh()
    NS2.MaybeShowPresetPicker()
    NS2.HidePresetPicker()
    assertEqual(hints(NS2, lines2), 0, "no hint for the addon's own hide")
end)
