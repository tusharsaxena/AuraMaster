-- tests/test_pages_flush_notes.lua — no line of text on a settings page sits flush on the control
-- under it (LibKa0s#127).
--
-- A schema row gets the library's row gap after its line; a note this addon draws with H.TextRow got
-- nothing, so where the next thing was a control the page drew itself (a button line, a RenderGrid
-- line, a choice grid, an id list) the text sat on it with no gap. The library's fix is an option on
-- members this addon already binds (`H.TextRow(ctx, text, { gapBelow = true })`,
-- `H.Section(ctx, label, { gapAbove = true })`, OptionsWidgets minor 47, LibKa0s v1.129.0), and the
-- kit's Kit.flushNotes is the check that makes forgetting it red. Each case draws a page in the
-- states that put its notes on screen and walks every group the page drew, not only the scroll,
-- because some notes sit inside a nested group.

local T = _G.AM_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local fresh = dofile("tests/fresh_env.lua")
local pages = dofile("tests/page_helpers.lua")

--- Every flush note under `node`, at any depth, as "text -> next widget type" lines. The spacer
--- predicate is this environment's Options library's: a fresh environment has its own LibStub, so the
--- kit's default (the LibStub it was exposed with) would read every spacer here as a stranger.
local function flushUnder(node, isSpacer, out)
    out = out or {}
    for _, f in ipairs(T.flushNotes(node, nil, isSpacer)) do
        out[#out + 1] = tostring(f.text):sub(1, 70) .. " -> " .. tostring(f.next)
    end
    for _, c in ipairs(node.children or {}) do
        if type(c) == "table" and c.children then flushUnder(c, isSpacer, out) end
    end
    return out
end

--- A fresh environment and its page driver, and `check(pageKey, label)`, which asserts that page's
--- current render has no flush note.
local function env(opts)
    local NS, m = fresh(opts)
    local P = pages(NS, m)
    local isSpacer = m.LibStub("LibKa0s-Options-1.0").__isSpacer
    assertTrue(type(isSpacer) == "function", "the vendored Options records its spacers (OptionsWidgets minor 47)")
    local function check(pageKey, label)
        local flush = flushUnder(NS.Helpers.EnsureScroll(NS.Helpers.__pageCtx[pageKey]), isSpacer)
        assertEqual(#flush, 0, label .. ": a note sits flush on the control below it:\n" .. table.concat(flush, "\n"))
    end
    return NS, m, P, check
end

test("flush notes: General > Presets has no flush note", function()
    local _, _, P, check = env()
    P.show("General")
    P.tab("general", "Presets")
    -- red under: the lead-in sitting on the Preset and Style dropdowns
    check("general", "Presets")
end)

test("flush notes: General > Spell categories has none, for a shipped category, one of yours and Weapon enchants", function()
    local NS, _, P, check = env()
    P.show("General")
    P.tab("general", NS.L["Spell categories"])
    -- red under: the lead-in sitting on the category dropdown's line
    check("general", "a shipped category")
    NS.GeneralSpells.Select(NS.Categories.CreateUserCategory("Mine", "HELPFUL"))
    P.rerender("General")
    check("general", "a category you made")
    NS.GeneralSpells.Select("weaponEnchants")
    P.rerender("General")
    -- red under: the enchant lead-in on the dropdown, and the slots note on the slot toggles
    check("general", "Weapon enchants")
end)

test("flush notes: General > Dispel colors leaves a row gap under the last bullet, not the bullets' hairline", function()
    local NS, _, P = env()
    P.show("General")
    P.tab("general", NS.L["Dispel colors"])
    local kids = NS.Helpers.EnsureScroll(NS.Helpers.__pageCtx.general).children
    local last
    for i, w in ipairs(kids) do
        if w.type == "Label" and tostring(w.text):find("Blizzard's own colors", 1, true) then last = i end
    end
    assertTrue(last ~= nil, "the last bullet is drawn")
    -- red under: BULLET_GAP (4) after the last bullet too, so the rows start a hairline under it
    assertEqual(kids[last + 1].height, NS.Helpers.ROW_VSPACER, "the gap under the last bullet")
end)

test("flush notes: Filters > Categories and Overrides have none, on your buffs, your debuffs and a target's", function()
    local NS, _, P, check = env()
    for id = 1, 3 do   -- the starters: player buffs, player debuffs, target debuffs
        local cfg = NS.Database.FindContainer(id)
        NS.Helpers.SelectContainer(id)
        P.show("Filters")
        P.tab("filters", NS.L["Categories"])
        -- red under: the view note on the Show all / Hide all line, the lists blurb on the grid and
        -- the Weapon enchants tie on its row
        check("filters", ("Categories, container %d (%s %s)"):format(id, cfg.unit, cfg.auraType))
        P.tab("filters", "overrides")
        -- red under: each list's blurb on its add box
        check("filters", ("Overrides, container %d"):format(id))
    end
end)

test("flush notes: Layout > Position and growth has none under either Growth note, and no doubled gap", function()
    local NS, _, P, check = env()
    NS.SetByPath("container.attach.mode", "container", 2)
    NS.SetByPath("container.attach.container", 1, 2)
    NS.Helpers.SelectContainer(1)
    P.show("Layout")
    P.tab("layout", NS.L["Position and growth"])
    -- red under: the follower count on the Growth rows
    check("layout", "a chain root with a follower")
    NS.Helpers.SelectContainer(2)
    P.show("Layout")
    P.tab("layout", NS.L["Position and growth"])
    check("layout", "the follower")
    local kids = NS.Helpers.EnsureScroll(NS.Helpers.__pageCtx.layout).children
    local isSpacer = NS.Helpers.__isSpacer
    for i, w in ipairs(kids) do
        if w.type == "Label" and tostring(w.text):find("because this container is attached to it", 1, true) then
            assertTrue(isSpacer(kids[i + 1]), "one gap under the follower's note")
            -- red under: gapBelow added while the hand-written ROW_VSPACER stayed (16 px)
            assertTrue(not isSpacer(kids[i + 2]), "and only one")
        end
    end
end)

test("flush notes: Text > General has none under the Justify note or the Size to fit note", function()
    local NS, _, P, check = env()
    NS.SetByPath("container.style", "text", 1)
    NS.SetByPath("container.text.autoSize", true, 1)
    NS.Helpers.SelectContainer(1)
    P.show("Text")
    -- red under: the Justify note on the offsets and the fit note on the template picker
    check("text", "General, sized to fit")
end)
