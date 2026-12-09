-- tests/test_pages_stray_rows.lua — no settings page draws a row with no subgroup under the heading
-- of the subsection before it (options-ui-§7).
--
-- From LibKa0s v1.130.0 (OptionsFlow minor 4, LG-09) the flow engine reports such a row through
-- geterrorhandler, once per group per render, when its page opens: in-game that is a Lua error
-- report on a page the player only opened. The row still draws where it did, so nothing else in this
-- suite would notice. Each case records the handler and walks every tab of a page, and of every
-- Containers section, for a container in each style.

local T = _G.AM_TEST
local test, assertEqual = T.test, T.assertEqual
local fresh = dofile("tests/fresh_env.lua")
local pages = dofile("tests/page_helpers.lua")

--- A fresh environment whose error handler records every report, its page driver, and the reports.
local function env()
    local reports = {}
    local NS, m = fresh({ before = function(mocks)
        mocks.geterrorhandler = function()
            return function(err) reports[#reports + 1] = tostring(err) end
        end
    end })
    return NS, pages(NS, m), reports
end

--- Only the flow engine's stray-row reports, so an unrelated report cannot hide behind this suite.
local function strays(reports)
    local out = {}
    for _, r in ipairs(reports) do
        if r:find("has no subgroup but follows subsection", 1, true) then out[#out + 1] = r end
    end
    return out
end

test("stray rows: every General tab draws no row under another subsection's heading", function()
    local _, P, reports = env()
    P.eachTab("General", "general", function() end)
    local found = strays(reports)
    -- red under: a General row with no subgroup declared after a subsection of its group
    assertEqual(#found, 0, table.concat(found, "\n"))
end)

test("stray rows: every Containers section draws none, for a container drawn as bars, icons and text", function()
    local NS, P, reports = env()
    for _, id in ipairs({ 1, 2, 4 }) do   -- the starters drawn as bars, icons and text
        NS.Helpers.SelectContainer(id)
        local style = NS.Database.FindContainer(id).style
        for _, section in ipairs({ "containers", "filters", "layout", style }) do
            NS.Helpers.SelectSection(section)
            P.eachTab("Containers", section, function() end)
        end
    end
    local found = strays(reports)
    -- red under: a section row with no subgroup declared after a subsection of its group
    assertEqual(#found, 0, table.concat(found, "\n"))
end)
