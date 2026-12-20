-- tests/test_pages_general_spells_page.lua -- the General page's Spell categories tab at a fixed cost
-- (PL-R-AuraMaster, the perf audit's rank 7, fix item 5; performance-§13 "a transition <= 16 ms").
-- The tab drew every spell of the chosen category (62 for Hard crowd control, 192 widgets for the
-- default Defensive cooldowns), and each entry's "?" mark asked FC.ClaimingCategories again, which
-- walks every category of the aura type and builds each one's effective set: 47 walks a draw. Now
-- one claim index (FC.ClaimIndex) answers every entry of a draw, and the list draws its first
-- GeneralSpells.ENTRY_PAGE entries with a "Show N more" button under them.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local H = dofile("tests/general_page_helpers.lua")
local spells, entry = H.spells, H.entry

--- A category of `auraType` holding more spells than one page, and its spell count.
local function longCategory(NS, auraType)
    local best, most = nil, 0
    for _, def in ipairs(NS.Categories.For(auraType or "HELPFUL")) do
        if def.kind == "spells" then
            local n = 0
            for _ in pairs(def.spells or {}) do n = n + 1 end
            if n > most then best, most = def, n end
        end
    end
    return best, most
end

--- How many entries the drawn widgets `ws` hold.
local function entryCount(ws) return #H.drawnEntries(ws) end

--- Name every spell id `ids` holds, so each entry draws "<name> (<id>)".
local function nameAll(m, set)
    for id in pairs(set) do m.__spells[id] = m.__spells[id] or { name = "Spell " .. id, iconID = 1 } end
end

test("claim index: FC.ClaimIndex answers what FC.ClaimingCategories answers, for every id of both aura types", function()
    local NS = dofile("tests/fresh_env.lua")()
    local FC, Cat = NS.FilterCompiler, NS.Categories
    local edits = { defensives = { [424242] = true } }
    for _, auraType in ipairs({ "HELPFUL", "HARMFUL" }) do
        -- red under: no FC.ClaimIndex
        local index = FC.ClaimIndex(Cat, auraType, edits)
        local ids = { [424242] = true }
        for _, def in ipairs(Cat.For(auraType)) do
            for id in pairs(def.spells or {}) do ids[id] = true end
        end
        for id in pairs(ids) do
            local want = FC.ClaimingCategories(Cat, auraType, {}, edits, id)
            local got = index[id] or {}
            assertEqual(#got, #want, auraType .. " " .. id)
            for i, c in ipairs(want) do
                assertEqual(got[i].key, c.key)
                assertEqual(got[i].label, c.label)
            end
        end
    end
end)

test("spell categories: one draw walks the category set once, not once per entry", function()
    local NS, m, P = spells()
    local def = longCategory(NS, "HELPFUL")
    nameAll(m, def.spells)
    NS.GeneralUserCategories.SetSelected(def.key)
    local walks, real = 0, NS.FilterCompiler.ClaimingCategories
    NS.FilterCompiler.ClaimingCategories = function(...) walks = walks + 1; return real(...) end
    P.rerender("General")
    -- red under: one ClaimingCategories per drawn entry (40-62)
    assertEqual(walks, 0, "the draw reads the claim index")
end)

test("spell categories: a long category draws one page of entries and a Show more button", function()
    local NS, m, P = spells()
    local def, n = longCategory(NS, "HELPFUL")
    local page = NS.GeneralSpells.ENTRY_PAGE
    assertTrue(n > page, "the shipped data has a category longer than a page: " .. n)
    nameAll(m, def.spells)
    NS.GeneralUserCategories.SetSelected(def.key)
    local ws = P.rerender("General")
    -- red under: every entry drawn
    assertEqual(entryCount(ws), page)
    local more = P.find(ws, "Button", NS.L["Show %d more"]:format(math.min(page, n - page)))
    assertTrue(more ~= nil, "the button names how many more it shows")
    more:__fire("OnClick")
    ws = P.rerender("General")
    assertEqual(entryCount(ws), math.min(n, 2 * page))
    if n <= 2 * page then
        assertNil(P.find(ws, "Button", NS.L["Show %d more"]:format(page)), "no button once all are drawn")
    end
end)

test("spell categories: another category starts at one page again, and an add shows the whole list", function()
    local NS, m, P = spells()
    local def, n = longCategory(NS, "HELPFUL")
    local page = NS.GeneralSpells.ENTRY_PAGE
    nameAll(m, def.spells)
    NS.GeneralUserCategories.SetSelected(def.key)
    local ws = P.rerender("General")
    P.find(ws, "Button", NS.L["Show %d more"]:format(math.min(page, n - page))):__fire("OnClick")
    local other = longCategory(NS, "HARMFUL")
    nameAll(m, other.spells)
    NS.GeneralUserCategories.SetSelected(other.key)
    P.rerender("General")
    NS.GeneralUserCategories.SetSelected(def.key)
    ws = P.rerender("General")
    assertEqual(entryCount(ws), page, "the page count is per visit to a category")
    -- An add lands by name anywhere in the list: the whole list draws so it is on screen.
    m.__spells[424243] = { name = "Zzz last by name", iconID = 1 }
    NS.SetByPath("categorySpells", {})
    local add = P.find(ws, "EditBox", NS.L["Add a spell"])
    add:__fire("OnEnterPressed", "424243")
    ws = P.rerender("General")
    assertEqual(entryCount(ws), n + 1)
    assertTrue(entry(ws, 424243) ~= nil, "the added spell is drawn")
end)
