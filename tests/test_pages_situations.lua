-- tests/test_pages_situations.lua — filter situations S4 (SI-05), driven through the widgets. The
-- section "Where spell lists don't apply" opens the Categories tab since item 020 (AUR-L03): the unit
-- wording, then the dropdowns the container's FC.IdsMode calls for (On NPCs and On players on a
-- target or focus; one "Your own and your pet's debuffs" on a player or pet debuff container; none,
-- and a note, on a player or pet buff container), the honor line, and the timeless note. The
-- Situations tab, last on the Filters strip: section "Which units" (S6, the addendum; headed "Unit
-- type" until AUR-L04), FIRST: Unit type and Reaction on a target or focus container, a note on a
-- player or pet one; then section "Show in": the six zone checkboxes. The Spell categories and Overrides NOTE lines that point here
-- are tests/test_pages_filters.lua's; the rows' data is tests/test_situations_settings.lua's.
-- Spec: docs/superpowers/specs/2026-10-02-filter-situations-design.md S4.

local T = _G.AM_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse
local fresh = dofile("tests/fresh_env.lua")
local pages = dofile("tests/page_helpers.lua")

local HONOR = "Every aura still honors Cast by, Duration, Maximum duration and the Blizzard, Dispel and Who cast it rows you set to Hide; spell categories, Uncategorized and Overrides do not apply there."
local ALWAYS = "Spell lists always apply to your own and your pet's buffs."
local TIMELESS = "Every aura draws nothing extra here: 'Without a duration' is built from spell lists."
local ZONES = { "Open world", "Dungeons", "Scenarios and delves", "Raids", "Battlegrounds", "Arenas" }

--- Filters tab `tabKey` (default Situations) of container `id`, on `unit` when given; `setup(NS)`
--- runs before the draw.
local function situations(id, unit, setup, tabKey)
    local NS, m = fresh()
    local P = pages(NS, m)
    if unit then assertTrue(NS.SetByPath("container.unit", unit, id)) end
    if setup then setup(NS) end
    NS.Helpers.SelectContainer(id)
    P.show("Filters")
    return NS, P, P.tab("filters", tabKey or NS.L["Situations"])
end

--- The Categories tab of container `id`, whose first section is "Where spell lists don't apply".
local function spellLists(id, unit, setup)
    return situations(id, unit, setup, "Categories")
end

--- The texts of the section headings a render drew, in order.
local function headings(ws)
    local out = {}
    for _, w in ipairs(ws) do
        if w.type == "Heading" then out[#out + 1] = w.text end
    end
    return table.concat(out, "|")
end

--- The index of the first widget whose text or label is `text`, or nil.
local function at(ws, text)
    for i, w in ipairs(ws) do
        if w.text == text or w.labelText == text then return i end
    end
    return nil
end

--- The labels of every Dropdown drawn, in order.
local function dropdowns(ws)
    local out = {}
    for _, w in ipairs(ws) do
        if w.type == "Dropdown" then out[#out + 1] = w.labelText end
    end
    return table.concat(out, "|")
end

test("situations tab: the Filters strip reads General, Categories, Overrides, Situations", function()
    for _, id in ipairs({ 1, 2, 3 }) do
        local NS, m = fresh()
        local P = pages(NS, m)
        local L = NS.L
        NS.Helpers.SelectContainer(id)
        P.show("Filters")
        -- red under: a Sorting tab left behind after its rows joined General (AUR-L02), or Overrides
        -- placed anywhere but after Categories
        assertEqual(table.concat(P.tabKeys("filters"), ","),
            table.concat({ L["General"], L["Categories"], "overrides", L["Situations"] }, ","),
            "container " .. id)
    end
end)

test("situations tab: a target or focus buff container draws its unit line, On NPCs and On players, and the honor line at the top of Categories", function()
    for _, unit in ipairs({ "target", "focus" }) do
        local NS, P, ws = spellLists(1, unit)
        local L = NS.L
        -- red under: the section left on Situations, or drawn anywhere on Categories but first (AUR-L03)
        assertEqual(headings(ws):match("^[^|]*"), L["Where spell lists don't apply"], unit)
        assertTrue(at(ws, L["Where spell lists don't apply"]) < at(ws, L["Blizzard categories"]), unit .. ": above the grids")
        -- red under: a unit line in another wording than the Spell categories NOTE's
        local line = at(ws, L["On units you can't assist, spell lists don't apply to this container."])
        assertTrue(line ~= nil, unit .. ": the unit line")
        -- red under: the dropdowns gated on anything but FC.IdsMode "dynamic"
        assertEqual(dropdowns(ws), L["On NPCs"] .. "|" .. L["On players"], unit)
        local honor = at(ws, L[HONOR])
        assertTrue(honor ~= nil and honor > at(ws, L["On players"]), unit .. ": the honor line under the dropdowns")
        assertTrue(line < at(ws, L["On NPCs"]), unit .. ": the unit line above them")
        assertFalse(P.hasText(ws, L[ALWAYS]), unit .. ": no always note")
        assertFalse(P.hasText(ws, L[TIMELESS]), unit .. ": not in 'Without a duration' mode")
    end
end)

test("situations tab: a target debuff container names units you can assist", function()
    local NS, _, ws = spellLists(3)
    -- red under: the unit line ignoring the aura type (debuffs lose spell lists on assistable units)
    assertTrue(at(ws, NS.L["On units you can assist, spell lists don't apply to this container."]) ~= nil)
    assertEqual(dropdowns(ws), NS.L["On NPCs"] .. "|" .. NS.L["On players"])
end)

test("situations tab: a player or pet debuff container draws one dropdown, the players setting, relabeled", function()
    local cases = {
        { unit = nil,   line = "On your own debuffs, spell lists don't apply to this container." },
        { unit = "pet", line = "On your pet's debuffs, spell lists don't apply to this container." },
    }
    for _, c in ipairs(cases) do
        local NS, _, ws = spellLists(2, c.unit)
        local L = NS.L
        local where = tostring(c.unit or "player")
        assertTrue(at(ws, L[c.line]) ~= nil, where .. ": the unit line")
        -- red under: On NPCs drawn where no NPC can carry the auras, or the players row unrelabeled
        assertEqual(dropdowns(ws), L["Your own and your pet's debuffs"], where)
        assertTrue(at(ws, L[HONOR]) ~= nil, where .. ": the honor line")
        local dd = ws[at(ws, L["Your own and your pet's debuffs"])]
        dd:__fire("OnValueChanged", "blizzard")
        local s = NS.Database.FindContainer(2).filter.situations
        -- red under: the relabeled copy writing the npcs leaf
        assertEqual(s.players, "blizzard", where .. ": writes the players setting")
        assertEqual(s.npcs, "every", where .. ": and leaves the NPC one alone")
    end
end)

test("situations tab: a player or pet buff container says spell lists always apply, and draws no dropdown", function()
    for _, unit in ipairs({ "player", "pet" }) do
        local NS, P, ws = spellLists(1, unit)
        local L = NS.L
        -- red under: the dropdowns drawn where spell lists always apply (they would change nothing)
        assertEqual(dropdowns(ws), "", unit)
        assertTrue(P.hasText(ws, L[ALWAYS]), unit .. ": the always note")
        assertFalse(P.hasText(ws, L[HONOR]), unit .. ": no honor line")
        assertFalse(P.hasText(ws, "spell lists don't apply to this container"), unit .. ": no unit line")
        -- red under: the timeless note drawn outside the where-spell-lists-don't-apply branch (no
        -- every view on these units)
        NS.SetByPath("container.filter.durationMode", "timeless", 1)
        ws = P.rerender("Filters")
        assertFalse(P.hasText(ws, L[TIMELESS]), unit .. ": no timeless note where ids always apply")
        -- and the zones still draw, on Situations
        ws = P.tab("filters", L["Situations"])
        assertEqual(#P.all(ws, "CheckBox"), #ZONES, unit .. ": the six zone checkboxes")
    end
end)

test("situations tab: the player and pet debuff dropdown carries its own tooltip, not the On players one", function()
    for _, unit in ipairs({ "player", "pet" }) do
        local descs = {}
        local NS = spellLists(2, unit ~= "player" and unit or nil, function(NS)
            local render = NS.Helpers.RenderRows
            NS.Helpers.RenderRows = function(ctx, rows, ...)
                for _, r in ipairs(rows or {}) do descs[r.label or "?"] = r.desc end
                return render(ctx, rows, ...)
            end
        end)
        local L = NS.L
        -- red under: the copy keeping the players row's desc ("what a player shows")
        assertEqual(descs[L["Your own and your pet's debuffs"]], L["Where Blizzard won't apply spell lists to your own or your pet's debuffs: every aura once, or only the Blizzard categories set to Show."], unit)
        assertEqual(NS.FindSchemaRow("container.filter.situations.players").desc,
            L["Where Blizzard won't apply spell lists to this container's auras, what a player shows: every aura once, or only the Blizzard categories set to Show."],
            unit .. ": the schema row keeps its own")
    end
end)

test("situations tab: the timeless note keys on the effective mode, timeless buffs only", function()
    local timeless = function(id)
        return function(NS) assertTrue(NS.SetByPath("container.filter.durationMode", "timeless", id)) end
    end
    local NS, P, ws = spellLists(1, "target", timeless(1))
    -- red under: no timeless note on a target buff container in 'Without a duration' mode
    assertTrue(P.hasText(ws, NS.L[TIMELESS]), "target buffs, timeless")
    assertTrue(at(ws, NS.L[TIMELESS]) > at(ws, NS.L[HONOR]), "under the honor line")
    NS, P, ws = spellLists(3, nil, timeless(3))
    -- red under: the note keyed on the literal setting (timeless on debuffs compiles as 'any')
    assertFalse(P.hasText(ws, NS.L[TIMELESS]), "target debuffs: timeless is not effective")
end)

test("situations tab: Show in draws the six zone checkboxes in order, all ticked, each writing its zone", function()
    local NS, P, ws = situations(1, "target")
    local L = NS.L
    local boxes = P.all(ws, "CheckBox")
    local labels = {}
    for i, b in ipairs(boxes) do labels[i] = b.labelText end
    local want = {}
    for i, z in ipairs(ZONES) do want[i] = L[z] end
    -- red under: the zone rows drawn out of C.ZONE_KEYS order, or one missing
    assertEqual(table.concat(labels, "|"), table.concat(want, "|"))
    for _, b in ipairs(boxes) do assertTrue(b.value == true, b.labelText .. " ticked") end
    assertTrue(at(ws, L["Show in"]) < at(ws, L["Open world"]), "under the Show in heading")
    boxes[4]:__fire("OnValueChanged", false)
    -- red under: the checkbox drawn from a copy that writes nowhere
    assertEqual(NS.Database.FindContainer(1).filter.zones.raid, false, "Raids unticked")
    assertEqual(NS.Database.FindContainer(1).filter.zones.party, true, "the rest untouched")
end)

test("situations tab: On NPCs writes the npcs setting", function()
    local NS, P, ws = spellLists(1, "target")
    P.find(ws, "Dropdown", NS.L["On NPCs"]):__fire("OnValueChanged", "blizzard")
    local s = NS.Database.FindContainer(1).filter.situations
    -- red under: the dropdown drawn from a row with no path
    assertEqual(s.npcs, "blizzard")
    assertEqual(s.players, "every")
end)

-- ── Unit type (S6) ──────────────────────────────────────────────────────────────────────────

local OWN = "Always your own character or pet."

--- The last widget drawn that carries a text or a label (layout groups and spacers carry neither).
local function lastWithText(ws)
    for i = #ws, 1, -1 do
        local w = ws[i]
        if (w.text ~= nil and w.text ~= "") or (w.labelText ~= nil and w.labelText ~= "") then return w end
    end
    return nil
end

test("situations tab: Which units is the first section, with Unit type and Reaction on a target or focus, then Show in and Combat", function()
    for _, unit in ipairs({ "target", "focus" }) do
        local NS, P, ws = situations(1, unit)
        local L = NS.L
        -- red under: the heading still repeating its first row's label (AUR-L04), or the spell-list
        -- section still on this tab (AUR-L03)
        assertEqual(headings(ws), L["Which units"] .. "|" .. L["Show in"] .. "|" .. L["Combat"], unit)
        local kind = P.find(ws, "Dropdown", L["Unit type"])
        local reaction = P.find(ws, "Dropdown", L["Reaction"])
        assertTrue(kind ~= nil and reaction ~= nil, unit .. ": both dropdowns")
        assertTrue(at(ws, L["Reaction"]) < at(ws, L["Show in"]), unit .. ": Reaction above the zones")
        local rule = P.find(ws, "Dropdown", L["Container visibility"])
        -- red under: renderSituations drawing the zone rows alone
        assertEqual(lastWithText(ws), rule, unit .. ": the combat rule closes the tab")
        assertTrue(at(ws, L["Arenas"]) < at(ws, L["Container visibility"]), unit .. ": under the zones")
        assertFalse(P.hasText(ws, L[OWN]), unit .. ": no own-character note")
        kind:__fire("OnValueChanged", "npc")
        reaction:__fire("OnValueChanged", "hostile")
        local f = NS.Database.FindContainer(1).filter.unitFilter
        -- red under: the dropdowns drawn from copies that write nowhere
        assertEqual(f.kind, "npc", unit)
        assertEqual(f.reaction, "hostile", unit)
        rule:__fire("OnValueChanged", "inCombat")
        assertEqual(NS.Database.FindContainer(1).filter.visibility, "inCombat", unit)
    end
end)

test("situations tab: a player or pet container says it is always your own character or pet, with no Unit type dropdowns", function()
    for _, c in ipairs({ { id = 1 }, { id = 1, unit = "pet" }, { id = 2 }, { id = 2, unit = "pet" } }) do
        local NS, P, ws = situations(c.id, c.unit)
        local L = NS.L
        local where = "#" .. c.id .. " " .. tostring(c.unit or "player")
        local heading = at(ws, L["Which units"])
        assertTrue(heading ~= nil, where .. ": the section heading")
        -- red under: the dropdowns drawn where the gate is ignored (they would change nothing)
        assertTrue(P.find(ws, "Dropdown", L["Reaction"]) == nil, where .. ": no Reaction dropdown")
        local note = at(ws, L[OWN])
        assertTrue(note ~= nil and note > heading, where .. ": the note under the heading")
        -- red under: the note left at the foot of the tab after the section moved to the top
        assertTrue(note < at(ws, L["Show in"]), where .. ": the note sits in the first section")
    end
end)

test("situations: the subsection headings come from their rows' subgroup, each drawn once (LibKa0s#135 AuraMaster S-3)", function()
    local NS = fresh()
    local L = NS.L
    local want = {
        ["container.filter.situations.npcs"] = L["Where spell lists don't apply"],
        ["container.filter.situations.players"] = L["Where spell lists don't apply"],
        ["container.filter.unitFilter.kind"] = L["Which units"],
        ["container.filter.unitFilter.reaction"] = L["Which units"],
        ["container.filter.hidePermanentEnchants"] = L["Spell categories"],
        ["container.filter.visibility"] = L["Combat"],
    }
    for _, zone in ipairs(NS.Constants.ZONE_KEYS) do want["container.filter.zones." .. zone] = L["Show in"] end
    for path, subgroup in pairs(want) do
        -- red under: the builder drawing the heading over rows that declare none (options-ui-§7)
        assertEqual(NS.FindSchemaRow(path).subgroup, subgroup, path)
    end
    -- Drawn: each heading once, in the order the tabs always had.
    for _, unit in ipairs({ "player", "target" }) do
        local _, _, ws = spellLists(1, unit)
        local h = headings(ws)
        assertEqual(h:sub(1, #L["Where spell lists don't apply"]), L["Where spell lists don't apply"], unit .. ": " .. h)
        local n = select(2, h:gsub(L["Spell categories"]:gsub("%p", "%%%0"), ""))
        assertEqual(n, 1, unit .. ": one Spell categories heading: " .. h)
        local _, _, sit = situations(1, unit)
        assertEqual(headings(sit), L["Which units"] .. "|" .. L["Show in"] .. "|" .. L["Combat"], unit)
    end
end)
