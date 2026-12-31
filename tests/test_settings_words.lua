-- tests/test_settings_words.lua — what the panel's rows say (the settings review of 2026-12-30,
-- docs/settings/2026-12-30/): the default sentence on every row this addon writes, the fixed tails
-- after it, and the wording, graying and row names its decisions D-5 to D-11 fixed. Read as a hover
-- reads them: the row's words with the library's default sentence put in (options-ui-§32).

local T = _G.AM_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local fresh = dofile("tests/fresh_env.lua")

--- What a hover on the row at `path` shows.
local function tip(NS, mocks, path)
    local row = NS.FindSchemaRow(path)
    assertTrue(row ~= nil, "no row at " .. path)
    return mocks.LibStub("LibKa0s-Options-1.0").__withDefault(row, row.tooltip or row.desc)
end

-- ── the default sentence (D-4) ──────────────────────────────────────────────────────────────

-- Rows with no default a sentence could carry: a name is the container's own, an unset frame name and
-- an unset skin override are empty boxes.
local NO_DEFAULT = {
    ["container.name"] = true, ["container.attach.frame"] = true,
    ["skin.font"] = true, ["skin.texture"] = true,
}

test("settings words: every row but a color swatch and an empty box says its default, once", function()
    local NS, mocks = fresh()
    local silent, n = {}, 0
    for _, row in ipairs(NS.Schema) do
        if row.type ~= "color" and not NO_DEFAULT[row.path] then
            local _, said = tip(NS, mocks, row.path):gsub("Default: ", "")
            if said ~= 1 then silent[#silent + 1] = row.path .. " x" .. said end
            n = n + 1
        end
    end
    assertTrue(n > 250, "read only " .. n .. " rows")
    -- red under: RegisterSchemaRows without the stamp, or a composed row given words that are not restamped
    assertEqual(table.concat(silent, ", "), "")
end)

test("settings words: the default comes after a row's words and before its fixed tail", function()
    local NS, mocks = fresh()
    local want = {
        ["container.bars.height"] = "The height of one bar. Default: 18 px.",
        ["container.filter.castBy"] = "Default: Anyone.",
        ["container.filter.maxDuration"] = "Default: 0 seconds.",
        ["container.layout.strata"] = "Default: Medium.",
        ["container.attach.container"] = "Default: None.",
        ["container.icons.swipeAlpha"] = "Default: 60%.",
        ["container.label.justifyH"] = "Default: centered on bars and text, left on icons.",
        -- red under: a tail typed into the row's words (the default would follow it, options-ui-§32)
        ["container.bars.sparkWidth"] = "How wide the spark is. Default: 8 px. Needs Show spark.",
        ["container.layout.scale"] = "This container's scale. Default: 1. Multiplied by Master scale on the General page > Master controls.",
    }
    for path, words in pairs(want) do
        local got = tip(NS, mocks, path)
        assertEqual(got:sub(-#words), words, path)
    end
end)
