-- tests/test_settings_refuse_combat.lua — every confirmation a settings-page control opens is refused
-- in combat through the library, on its press and at the top of its OnAccept (options-ui-§2,
-- anti-pattern #132, LibKa0s v1.130.0's O.RefuseInCombat).
--
-- A StaticPopup sits at DIALOG, above the page's combat cover, so it can be accepted after combat
-- starts, where the library's write seam never sees it. The refusal is the library's: one gray notice
-- per combat and one Cfg line per refused act, never this addon's own sentence. A slash verb running
-- the same act keeps this addon's rule (tests/test_slash.lua), and so does the preset confirm when
-- `/am preset` or the first-run window opened it.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local fresh = dofile("tests/fresh_env.lua")
local pages = dofile("tests/page_helpers.lua")

local NOTICE = "settings are locked during combat"

--- A fresh environment, its page driver, the chat lines, and the refusals the Options instance was
--- asked for, as "kind subject" strings (the spy delegates, so the library still answers).
local function env()
    local NS, m = fresh()
    local P = pages(NS, m)
    local lines, asked = {}, {}
    rawset(m.DEFAULT_CHAT_FRAME, "AddMessage", function(_, msg) lines[#lines + 1] = tostring(msg) end)
    local refuse = NS.Helpers.RefuseInCombat
    assertTrue(type(refuse) == "function", "the vendored Options publishes RefuseInCombat (Options minor 41)")
    NS.Helpers.RefuseInCombat = function(kind, subject, ...)
        local said = refuse(kind, subject, ...)
        if said then asked[#asked + 1] = tostring(kind) .. " " .. tostring(subject) end
        return said
    end
    return NS, m, P, lines, asked
end

--- How many chat lines carry `needle`.
local function count(lines, needle)
    local n = 0
    for _, line in ipairs(lines) do
        if line:find(needle, 1, true) then n = n + 1 end
    end
    return n
end

test("refuse in combat: Delete container refuses on the press and on the accept, in the library's words", function()
    local NS, m, P, lines, asked = env()
    local popups = P.popups()
    NS.Helpers.SelectContainer(2)
    local btn = P.find(P.rerender("Containers"), "Button", NS.L["Delete container…"])
    m.__lockdown = true
    btn:__fire("OnClick")
    -- red under: doDelete opening the popup in combat
    assertEqual(#popups, 0, "no confirmation opens in combat")
    m.StaticPopupDialogs.AURAMASTER_DELETE_CONTAINER.OnAccept(nil, 2)
    -- red under: an accept that tears the container down mid-pull
    assertTrue(NS.Database.FindContainer(2) ~= nil, "the container is kept")
    assertEqual(#NS.Database.GetContainers(), #AM_TEST.STARTERS)
    -- The press may be refused by the library's own button before the host's check runs (a control the
    -- library draws on a locked page); the accept is the host's alone.
    assertEqual(asked[#asked], "delete container", "the accept asks the library")
    -- red under: the host's own sentence ("cannot delete a container during combat — ...")
    assertEqual(count(lines, "cannot delete a container"), 0, "no host combat sentence")
    assertEqual(count(lines, NOTICE), 1, "the library's notice, once per combat")
end)

test("refuse in combat: the attach confirmation's accept writes nothing", function()
    local NS, m, _, lines, asked = env()
    m.__lockdown = true
    m.StaticPopupDialogs.AURAMASTER_ATTACH_FLOW.OnAccept(nil,
        { path = "container.attach.container", value = 1, id = 2 })
    -- red under: the accept's own InCombatLockdown sentence, or a write mid-pull
    assertEqual(NS.Database.FindContainer(2).attach.mode, "screen", "nothing attached")
    assertEqual(table.concat(asked, ","), "attach container")
    assertEqual(count(lines, "cannot attach a container"), 0, "no host combat sentence")
    assertEqual(count(lines, NOTICE), 1)
end)

test("refuse in combat: Delete this category refuses on the press and on the accept", function()
    local NS, m, P, lines, asked = env()
    local key = NS.Categories.CreateUserCategory("Affixes", "HELPFUL")
    P.show("General")
    P.tab("general", NS.L["Spell categories"])
    NS.GeneralSpells.Select(key)
    local btn = P.find(P.rerender("General"), "Button", NS.L["Delete this category…"])
    local popups = P.popups()
    m.__lockdown = true
    btn:__fire("OnClick")
    assertEqual(#popups, 0, "no confirmation opens in combat")
    m.StaticPopupDialogs.AURAMASTER_DELETE_CATEGORY.OnAccept(nil, key)
    -- red under: the accept discarding the category and re-applying every container mid-pull
    assertTrue(NS.db.profile.userCategories[key] ~= nil, "the category is kept")
    assertEqual(table.concat(asked, ","), "delete category,delete category")
    assertEqual(count(lines, NOTICE), 1)
end)

test("refuse in combat: Forget unreadable categories refuses on the press and on the accept", function()
    local NS, m, P, lines, asked = env()
    NS.db.profile.userCategories["userbadbad00"] = { key = "userbadbad00", name = "Broken" }
    NS.Categories.SyncUserCategories(NS.db.profile)
    P.show("General")
    local btn = P.find(P.tab("general", NS.L["Spell categories"]), "Button", NS.L["Forget unreadable categories…"])
    local popups = P.popups()
    m.__lockdown = true
    btn:__fire("OnClick")
    assertEqual(#popups, 0, "no confirmation opens in combat")
    m.StaticPopupDialogs.AURAMASTER_FORGET_BROKEN_CATEGORIES.OnAccept()
    -- red under: the accept discarding the records mid-pull
    assertTrue(NS.db.profile.userCategories["userbadbad00"] ~= nil, "the record is kept")
    assertEqual(table.concat(asked, ","), "forget categories,forget categories")
    assertEqual(count(lines, NOTICE), 1)
end)

test("refuse in combat: Reset all settings refuses on the press and on the accept; /am resetall does not", function()
    local NS, m, P, lines, asked = env()
    local ws = P.show("General")
    local btn = P.find(ws, "Button", "Reset all settings")
    NS.SetByPath("scale", 2)
    local popups = P.popups()
    m.__lockdown = true
    btn:__fire("OnClick")
    assertEqual(#popups, 0, "no confirmation opens in combat")
    m.StaticPopupDialogs.AURAMASTER_RESET_ALL.OnAccept()
    -- red under: the accept resetting the profile mid-pull (it did, by the parked teardown, until
    -- options-ui-§2 bound host confirmations at LibKa0s v1.130.0)
    assertEqual(NS.db.profile.scale, 2, "nothing reset")
    assertEqual(asked[#asked], "reset all", "the accept asks the library")
    assertEqual(count(lines, NOTICE), 1)
    assertEqual(count(lines, "All settings reset to defaults."), 0)
end)

test("refuse in combat: the Presets tab refuses on the press, and its confirm's accept; /am preset's keeps Apply's own", function()
    local NS, m, P, lines, asked = env()
    local shown = {}
    m.StaticPopup_Show = function(which, a1, a2)
        local popup = { which = which, a1 = a1, a2 = a2 }
        shown[#shown + 1] = popup
        return popup
    end
    P.show("General")
    local ws = P.tab("general", "Presets")
    P.find(ws, "Dropdown", NS.L["Preset"]):__fire("OnValueChanged", "intermediate")
    local apply = P.find(ws, "Button", NS.L["Apply preset…"])
    apply:__fire("OnClick")
    assertEqual(#shown, 1, "out of combat the tab asks")
    -- red under: a panel-opened confirm not marked as the panel's
    assertTrue(shown[1].data.panel == true, "the confirm knows the settings page opened it")
    local before = #NS.Database.GetContainers()
    m.__lockdown = true
    apply:__fire("OnClick")
    assertEqual(#shown, 1, "no second confirmation opens in combat")
    m.StaticPopupDialogs.AURAMASTER_APPLY_PRESET.OnAccept(nil, shown[1].data)
    assertEqual(#NS.Database.GetContainers(), before, "nothing applied")
    assertTrue(NS.Presets.IsPreviewing(), "the preview is still up")
    assertEqual(asked[#asked], "preset intermediate", "the accept asks the library")
    local panelAsked = #asked
    assertEqual(count(lines, NOTICE), 1)

    -- The slash verb's confirm is not the options surface: its accept keeps Apply's own refusal.
    m.__lockdown = false
    NS.ConfirmPreset("advanced", "bars", "add")
    assertTrue(shown[2] and shown[2].data and shown[2].data.panel == nil, "a slash-opened confirm is not the panel's")
    m.__lockdown = true
    m.StaticPopupDialogs.AURAMASTER_APPLY_PRESET.OnAccept(nil, shown[2].data)
    assertEqual(#asked, panelAsked, "no library refusal asked")
    assertEqual(count(lines, "cannot apply a preset during combat"), 1, "Apply's own line")
end)

test("refuse in combat: out of combat every act runs, and nothing is refused", function()
    local NS, m, P, lines, asked = env()
    local popups = P.popups()
    NS.Helpers.SelectContainer(2)
    P.find(P.rerender("Containers"), "Button", NS.L["Delete container…"]):__fire("OnClick")
    assertEqual(#popups, 1, "the press asks")
    m.StaticPopupDialogs.AURAMASTER_DELETE_CONTAINER.OnAccept(popups[1], popups[1].data)
    assertTrue(NS.Database.FindContainer(2) == nil, "the accept deletes")
    NS.SetByPath("scale", 2)
    m.StaticPopupDialogs.AURAMASTER_RESET_ALL.OnAccept()
    assertEqual(NS.db.profile.scale, 1, "the accept resets")
    assertEqual(#asked, 0, "nothing refused")
    assertEqual(count(lines, NOTICE), 0)
    assertFalse(m.__lockdown == true)
end)
