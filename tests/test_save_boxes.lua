-- The settings pages' text boxes are save boxes (options-ui-§36, standalone-windows "Typed text is saved on
-- Enter or Save, and the box shows whether it is"; Ka0sAddonsCommonTasks docs/2026-12-31-SAVE_BOXES).
-- Every case drives the real page, on screen, through tests/save_box_bench.lua, whose edit boxes behave as
-- the client's. Three are the library's own rows; what is this addon's in them is that unsaved text stays
-- with its container, that a refusal is told apart, and that the redraw a save asks for keeps the green
-- seconds. The other two, General -> Spell categories' rename and new-category boxes, this addon makes
-- itself and hands to O.SaveBox (settings/GeneralUserCategories.lua).

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local fresh = dofile("tests/fresh_env.lua")
local pages = dofile("tests/page_helpers.lua")
local bench = dofile("tests/save_box_bench.lua")

--- One environment under the bench: `e` = { NS, m, P, B }, `e.box(label)` the page's box on screen now.
local function onBench(body)
    local NS, m = fresh()
    local P, B = pages(NS, m), bench(m)
    local e = { NS = NS, m = m, P = P, B = B }
    function e.box(label)
        local list = m.LibStub("AceGUI-3.0").__created
        for i = #list, 1, -1 do
            local w = list[i]
            if w.type == "EditBox" and w.labelText == label and not w.__released then return w end
        end
        error("no box captioned " .. label, 2)
    end
    function e.state(w) return NS.Helpers.SaveBoxState(w) end
    --- Show the page `name` and keep it on screen, so a refresh redraws it at once.
    function e.show(name)
        P.show(name)
        m.__subcategories[name == "General" and name or "Containers"]:Show()
    end
    B.run(function() body(e) end)
end

--- Select container `id`, open Containers' `section` on `tab`.
local function openContainer(e, id, section, tab)
    e.NS.Helpers.SelectContainer(id)
    e.show(section)
    local key = section:lower()
    if tab and e.NS.Helpers.__pageCtx[key].activeTab ~= tab then e.P.tab(key, tab) end
end

--- Open General's Spell categories tab on category `key` (the first one when nil).
local function openCategories(e, key)
    e.NS.GeneralSpells.Select(key)
    e.NS.Helpers.RefreshAllPanels()
    e.show("General")
    local tab = e.NS.L["Spell categories"]
    if e.NS.Helpers.__pageCtx.general.activeTab ~= tab then e.P.tab("general", tab) end
end

-- Each box of one subject of several: `setup` once, `open(e, n)` shows it for subject 1 or 2, `stored(e, n)`
-- what is saved there, and two values it accepts.
local BOXES = {
    {
        name = "Name", label = "Name", old = "Alpha", new = "Omega",
        setup = function(e)
            e.NS.SetByPath("container.name", "Alpha", 1)
            e.NS.SetByPath("container.name", "Beta", 2)
        end,
        open = function(e, n) openContainer(e, n, "Containers") end,
        stored = function(e, n) return e.NS.Database.FindContainer(n).name end,
    },
    {
        name = "Frame name", label = "Frame name", old = "PlayerFrame", new = "TargetFrame",
        setup = function(e)
            for id = 1, 2 do
                e.NS.SetByPath("container.attach.mode", "frame", id)
                e.NS.SetByPath("container.attach.frame", "PlayerFrame", id)
            end
        end,
        open = function(e, n) openContainer(e, n, "Layout", e.NS.L["Position and growth"]) end,
        stored = function(e, n) return e.NS.Database.FindContainer(n).attach.frame end,
    },
    {
        name = "Custom template", label = "Custom template", old = "$spellname$ a", new = "$spellname$ b",
        setup = function(e)
            for id = 1, 2 do
                e.NS.SetByPath("container.style", "text", id)
                e.NS.SetByPath("container.text.template", "$spellname$ a", id)
            end
        end,
        open = function(e, n) openContainer(e, n, "Text") end,
        stored = function(e, n) return e.NS.Database.FindContainer(n).text.template end,
    },
    {
        name = "Rename this category", label = "Rename this category", old = "Affixes", new = "Boss debuffs",
        setup = function(e)
            local Cat = e.NS.Categories
            e.keys = { Cat.CreateUserCategory("Affixes", "HELPFUL"), Cat.CreateUserCategory("Other", "HARMFUL") }
        end,
        open = function(e, n) openCategories(e, e.keys[n]) end,
        stored = function(e, n) return e.NS.db.profile.userCategories[e.keys[n]].name end,
    },
}

for _, row in ipairs(BOXES) do
    --- Run `body(e, box)` on the box for subject 1, on screen.
    local function on(body)
        onBench(function(e)
            row.setup(e)
            e.B.frame()
            row.open(e, 1)
            body(e, function() return e.box(row.label) end)
        end)
    end

    test("save boxes: " .. row.name .. ": typing, leaving, closing and a redraw store nothing and keep the text", function()
        -- red under: a refresher that reads the store over unsaved text
        on(function(e, box)
            local w = box()
            assertEqual(e.state(w), "saved"); assertEqual(w:GetText(), row.old); assertFalse(e.B.edge(w))
            e.B.type(w, row.new)
            assertEqual(e.state(w), "unsaved"); assertTrue(e.B.edge(w)); assertEqual(e.B.word(w), "Save")
            e.B.leave(w)
            assertEqual(e.state(w), "unsaved"); assertEqual(row.stored(e, 1), row.old)
            e.NS.Helpers.RefreshScalars()
            assertEqual(w:GetText(), row.new)
            e.NS.RequestPanelRefresh()
            e.B.frame()
            local again = box()
            assertTrue(again ~= w, "the redraw kept the widget, so the case proves nothing")
            assertEqual(again:GetText(), row.new); assertEqual(e.state(again), "unsaved")
            again.editbox:Hide()
            row.open(e, 1)
            assertEqual(box():GetText(), row.new); assertEqual(row.stored(e, 1), row.old)
        end)
    end)

    test("save boxes: " .. row.name .. ": Enter and the Save button store the text, green through the redraw that follows", function()
        -- red under: the redraw left for the next frame, which releases the box and its green seconds
        on(function(e, box)
            local function enter(w) e.B.press(w, "Enter") end
            for i, act in ipairs({ enter, e.B.click }) do
                local value = i == 1 and row.new or row.old
                e.B.type(box(), value)
                act(box())
                assertEqual(row.stored(e, 1), value)
                e.B.frame()
                local w = box()
                assertEqual(w:GetText(), value)
                assertEqual(e.state(w), "justSaved"); assertEqual(e.B.word(w), "Saved"); assertTrue(e.B.edge(w))
                e.B.wait()
                assertEqual(e.state(w), "saved"); assertFalse(e.B.edge(w))
            end
        end)
    end)

    test("save boxes: " .. row.name .. ": Escape puts the stored text back and lets go of the keys", function()
        on(function(e, box)
            local w = box()
            e.B.type(w, row.new)
            e.B.press(w, "Escape")
            assertEqual(w:GetText(), row.old); assertEqual(e.state(w), "saved")
            assertFalse(w.editbox:HasFocus()); assertEqual(row.stored(e, 1), row.old)
        end)
    end)

    test("save boxes: " .. row.name .. ": unsaved text stays with its subject, and is there when that one is picked again", function()
        -- red under: a draft kept by the path alone, or a draftKey that does not name the subject
        on(function(e, box)
            e.B.type(box(), row.new)
            row.open(e, 2)
            assertEqual(box():GetText(), row.stored(e, 2)); assertEqual(e.state(box()), "saved")
            row.open(e, 1)
            assertEqual(box():GetText(), row.new); assertEqual(e.state(box()), "unsaved")
        end)
    end)

    test("save boxes: " .. row.name .. ": a profile switch drops the unsaved text, there and back", function()
        -- red under: prepareProfile without DropSaveDrafts: the old profile's own tables bring it back
        on(function(e, box)
            e.B.type(box(), row.new)
            e.NS.db:SetProfile("Raid")
            e.B.frame()
            e.NS.db:SetProfile("Default")
            e.B.frame()
            row.open(e, 1)
            assertEqual(box():GetText(), row.old); assertEqual(e.state(box()), "saved")
            assertEqual(row.stored(e, 1), row.old)
        end)
    end)

    test("save boxes: " .. row.name .. ": in combat a save is refused and the text stays", function()
        on(function(e, box)
            local w = box()
            e.B.type(w, row.new)
            e.m.InCombatLockdown = function() return true end
            e.B.press(w, "Enter")
            assertEqual(row.stored(e, 1), row.old)
            assertEqual(box():GetText(), row.new); assertEqual(e.state(box()), "unsaved")
        end)
    end)
end

test("save boxes: Name: an empty name is refused and stays unsaved; a taken one is stored made unique", function()
    onBench(function(e)
        BOXES[1].setup(e)
        BOXES[1].open(e, 1)
        local w = e.box("Name")
        e.B.type(w, "")
        e.B.press(w, "Enter")
        assertEqual(e.state(w), "unsaved"); assertEqual(BOXES[1].stored(e, 1), "Alpha")
        e.B.type(w, "Beta")
        e.B.press(w, "Enter")
        local unique = BOXES[1].stored(e, 1)
        assertTrue(unique ~= "Beta" and unique:find("Beta", 1, true) == 1, unique)
        assertEqual(e.box("Name"):GetText(), unique); assertEqual(e.state(e.box("Name")), "justSaved")
        e.B.wait()
        -- Typed again, it comes back to the very name already stored: an accepted save all the same.
        -- red under: the descriptor's set answering nothing, which reads "unchanged" as refused
        e.B.type(e.box("Name"), "Beta")
        e.B.press(e.box("Name"), "Enter")
        assertEqual(BOXES[1].stored(e, 1), unique)
        assertEqual(e.box("Name"):GetText(), unique); assertEqual(e.state(e.box("Name")), "justSaved")
    end)
end)

test("save boxes: Defaults keeps unsaved text in Name, which it never resets, and drops it in a box it does reset", function()
    onBench(function(e)
        local name, frame = BOXES[1], BOXES[2]
        name.setup(e)
        frame.setup(e)
        name.open(e, 1)
        e.B.type(e.box(name.label), name.new)
        e.m.__subcategories.Containers.defaultsOnClick()
        e.B.frame()
        -- red under: the descriptor's applyDefault dropping NS.ApplyDefault's false for a noReset row
        assertEqual(e.box(name.label):GetText(), name.new); assertEqual(e.state(e.box(name.label)), "unsaved")
        assertEqual(name.stored(e, 1), name.old)

        frame.open(e, 2)
        e.B.type(e.box(frame.label), frame.new)
        frame.open(e, 1)
        e.B.type(e.box(frame.label), frame.new)
        e.m.__subcategories.Containers.defaultsOnClick()
        e.B.frame()
        e.NS.SetByPath("container.attach.mode", "frame", 1)
        e.B.frame()
        frame.open(e, 1)
        -- red under: applyDefault answering false for a row it wrote
        assertEqual(e.box(frame.label):GetText(), frame.stored(e, 1))
        assertTrue(e.state(e.box(frame.label)) ~= "unsaved", "Defaults left the text of a row it reset")
        frame.open(e, 2)
        -- red under: a Defaults that drops the text typed for the other container (LibKa0s v1.151.0)
        assertEqual(e.box(frame.label):GetText(), frame.new); assertEqual(e.state(e.box(frame.label)), "unsaved")
    end)
end)

test("save boxes: Custom template: a template the parser refuses stays in the box, with the reason in chat", function()
    onBench(function(e)
        local row = BOXES[3]
        row.setup(e)
        row.open(e, 1)
        local lines, w = e.P.chat(), e.box(row.label)
        e.B.type(w, "$bogus$")
        e.B.press(w, "Enter")
        e.B.frame()
        assertEqual(row.stored(e, 1), row.old)
        assertEqual(e.box(row.label):GetText(), "$bogus$"); assertEqual(e.state(e.box(row.label)), "unsaved")
        assertTrue(table.concat(lines, "\n"):find("Unknown token $bogus$.", 1, true) ~= nil, table.concat(lines, "\n"))
    end)
end)

test("save boxes: Rename this category: a name with nothing left in it is refused, said on the page, and stays unsaved", function()
    onBench(function(e)
        local row = BOXES[4]
        row.setup(e)
        row.open(e, 1)
        for _, text in ipairs({ "", "||" }) do
            e.B.type(e.box(row.label), text)
            e.B.press(e.box(row.label), "Enter")
            e.B.frame()
            -- red under: the stored name put back over the refused one
            assertEqual(e.box(row.label):GetText(), text); assertEqual(e.state(e.box(row.label)), "unsaved")
            assertEqual(row.stored(e, 1), row.old)
        end
        local said = {}
        for _, w in ipairs(e.m.LibStub("AceGUI-3.0").__created) do
            if not w.__released and w.text == e.NS.L["A category needs a name."] then said[#said + 1] = w end
        end
        assertEqual(#said, 1, "the answer line")
    end)
end)

test("save boxes: Rename this category: a name the store tidies back to its own is saved", function()
    onBench(function(e)
        local row = BOXES[4]
        row.setup(e)
        row.open(e, 1)
        e.B.type(e.box(row.label), "Affix|es")
        e.B.click(e.box(row.label))
        -- red under: onSave answering nothing, which reads an unmoved name as refused
        assertEqual(e.box(row.label):GetText(), "Affixes"); assertEqual(e.state(e.box(row.label)), "justSaved")
    end)
end)

test("save boxes: New category's name: an add box, which holds unsaved text until it makes the category and is then empty", function()
    onBench(function(e)
        local L, label = e.NS.L, e.NS.L["New category's name"]
        local function made(name)
            for _, rec in pairs(e.NS.db.profile.userCategories) do
                if rec.name == name then return rec end
            end
        end
        openCategories(e)
        local w = e.box(label)
        assertEqual(e.state(w), "empty"); assertEqual(e.B.word(w), L["Add"])
        e.B.type(w, "Affixes")
        e.B.leave(w)
        e.NS.RequestPanelRefresh()
        e.B.frame()
        -- red under: no draftKey, or a create on leaving the box
        assertEqual(e.box(label):GetText(), "Affixes"); assertEqual(e.state(e.box(label)), "unsaved")
        assertEqual(made("Affixes"), nil, "a category was made without Enter or the button")

        for _, dd in ipairs(e.m.LibStub("AceGUI-3.0").__created) do
            if dd.labelText == L["Aura type"] and not dd.__released then dd:__fire("OnValueChanged", "HARMFUL") end
        end
        e.B.click(e.box(label))
        e.B.frame()
        assertEqual(made("Affixes").auraType, "HARMFUL", "of the type the form shows")
        assertEqual(e.box(label):GetText(), ""); assertEqual(e.state(e.box(label)), "justSaved")
        assertEqual(e.box(L["Rename this category"]):GetText(), "Affixes", "the new category is the one shown")
        e.B.wait()
        assertEqual(e.state(e.box(label)), "empty")
        e.B.type(e.box(label), "Second")
        e.B.press(e.box(label), "Enter")
        assertTrue(made("Second") ~= nil, "Enter makes one too")
    end)
end)

test("save boxes: New category's name: a refused name stays unsaved; Escape and a profile switch empty the box", function()
    onBench(function(e)
        local label = e.NS.L["New category's name"]
        openCategories(e)
        e.B.type(e.box(label), "||")
        e.B.press(e.box(label), "Enter")
        e.B.frame()
        assertEqual(e.box(label):GetText(), "||"); assertEqual(e.state(e.box(label)), "unsaved")
        assertEqual(next(e.NS.db.profile.userCategories or {}), nil, "nothing was made")
        e.B.press(e.box(label), "Escape")
        assertEqual(e.box(label):GetText(), ""); assertEqual(e.state(e.box(label)), "empty")
        e.B.type(e.box(label), "Affixes")
        e.NS.db:SetProfile("Raid")
        e.B.frame()
        assertEqual(e.box(label):GetText(), "", "typed under the profile that is gone")
    end)
end)

test("save boxes: every EditBox the settings files make is a save box, but the read-only Preview", function()
    -- red under: a new hand-made box whose OnEnterPressed the addon sets itself (anti-pattern #151)
    local made, saved, files = 0, 0, 0
    for _, path in ipairs(T.loadedAddonFiles) do
        if path:gsub("\\", "/"):match("^settings/") then
            files = files + 1
            local f = assert(io.open((path:gsub("\\", "/")), "r"))
            local body = f:read("*a")
            f:close()
            made = made + select(2, body:gsub('Create%("EditBox"%)', ""))
            saved = saved + select(2, body:gsub("H%.SaveBox%(", ""))
            assertEqual(body:find('SetCallback%("OnEnterPressed"'), nil, path .. " sets OnEnterPressed itself")
        end
    end
    assertTrue(files > 10, "the settings files were read")
    assertEqual(made, 3, "Rename, New category's name and the Text page's Preview")
    assertEqual(saved, 2)
end)

test("save boxes: the older smoke steps for the two category boxes describe the boxes drawn now", function()
    -- red under: FILT-31 clicking a button that is gone, or FILT-37 passing on the stored name put back
    local f = assert(io.open("docs/smoke-tests.md", "r"))
    local body = f:read("*a"):gsub("\r", "")
    f:close()
    local function step(id)
        local text = body:match("%*%*" .. id:gsub("%-", "%%-") .. "%. .-\n\n")
        return (assert(text, "no " .. id):gsub("%s+", " "))
    end
    local create, empty = step("FILT-31"), step("FILT-37")
    assertNil(create:find("click **Create category**", 1, true), "the Create category button is gone")
    assertTrue(create:find("**Add**", 1, true) ~= nil, "the button inside the box makes the category")
    assertNil(empty:find("the box snaps back", 1, true), "a refused name stays in the box")
    assertTrue(empty:find("the box stays empty, not saved", 1, true) ~= nil)
end)
