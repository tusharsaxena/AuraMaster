-- tests/test_preview_currency.lua — every placeholder aura and text sample names a spell its client
-- has (preview-mode, *Kept current at every release*, currency; clients-§5; TS-1 of
-- docs/test-sim/2026-12-09).
--
-- Each client draws its own sets (core/Constants.lua's C.PREVIEW_AURAS_BY_CLIENT and
-- C.TEXT_SAMPLE_AURAS_BY_CLIENT). A Retail id on WoW Forever drew Unknown spell, or the Retail
-- fallback name with a question-mark icon. Every set is checked against its own client's frozen DB2
-- tables, the newest docs/spell-research/<date>-<client>/raw/ bundle (SpellName for the id and the
-- fallback name, SpellMisc for the fallback icon), so both clients' sets are checked on either kit
-- profile. The tables are read through `gzip -dc`, the way tests/test_sample_names.lua reads
-- `git ls-files`.

local T = _G.AM_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local NS = T.NS
local C = NS.Constants

local CLIENTS = { "retail", "forever" }

--- The newest docs/spell-research/<date>-<client>/raw/ folder, or nil.
local function rawDir(client)
    local p = io.popen("ls -d docs/spell-research/*-" .. client .. "/raw 2>/dev/null | sort | tail -n 1")
    if not p then return nil end
    local dir = p:read("*l")
    p:close()
    return (dir and dir ~= "") and dir or nil
end

--- Split one CSV line into its fields, unquoting "…" and its doubled quotes.
local function fields(line)
    local out, pos = {}, 1
    while pos <= #line + 1 do
        if line:sub(pos, pos) == '"' then
            local value, i = {}, pos + 1
            while true do
                local q = line:find('"', i, true)
                if not q then value[#value + 1] = line:sub(i); pos = #line + 2; break end
                value[#value + 1] = line:sub(i, q - 1)
                if line:sub(q + 1, q + 1) == '"' then
                    value[#value + 1] = '"'
                    i = q + 2
                else
                    pos = q + 2
                    break
                end
            end
            out[#out + 1] = table.concat(value)
        else
            local comma = line:find(",", pos, true) or (#line + 1)
            out[#out + 1] = line:sub(pos, comma - 1)
            pos = comma + 1
        end
    end
    return out
end

--- Rows of `dir`/`table`.csv.gz as header-keyed tables, only those whose `key` column is in `want`.
local function rows(dir, tbl, key, want)
    local p = io.popen("gzip -dc '" .. dir .. "/" .. tbl .. ".csv.gz' 2>/dev/null")
    assertTrue(p ~= nil, "gzip runs")
    local header, cheap, out = nil, nil, {}
    for line in p:lines() do
        line = line:gsub("\r$", "")
        if not header then
            header = fields(line)
            -- The key is the first or the last column of both tables read here, so a row is tested
            -- by that column before it is split: the tables run to hundreds of thousands of rows.
            cheap = (header[1] == key) and "^([^,]*)" or "([^,]*)$"
        elseif want[line:match(cheap)] then
            local f, r = fields(line), {}
            for i, h in ipairs(header) do r[h] = f[i] end
            if want[r[key]] then out[#out + 1] = r end
        end
    end
    p:close()
    return out
end

--- Every row of a client's preview and text-sample sets, each as { where, row }.
local function entries(client)
    local out = {}
    for kind, set in pairs(C.PREVIEW_AURAS_BY_CLIENT[client]) do
        for i, a in ipairs(set) do out[#out + 1] = { where = client .. " " .. kind .. " " .. i, a = a } end
    end
    return out
end

--- The client's table facts for `ids`: names[id], icons[id] (the base difficulty's SpellMisc row).
local function lookup(client, ids)
    local dir = rawDir(client)
    if not dir then return nil end
    local names, icons = {}, {}
    for _, r in ipairs(rows(dir, "SpellName", "ID", ids)) do names[r.ID] = r.Name_lang end
    for _, r in ipairs(rows(dir, "SpellMisc", "SpellID", ids)) do
        if r.DifficultyID == "0" and not icons[r.SpellID] then icons[r.SpellID] = r.SpellIconFileDataID end
    end
    return { names = names, icons = icons, dir = dir }
end

--- The currency faults of `list` ({ where, a } rows) against a client's `facts`, in order.
local function faults(list, facts)
    local bad = {}
    for _, e in ipairs(list) do
        local id = tostring(e.a.spellId)
        local name = facts.names[id]
        if not name then
            bad[#bad + 1] = e.where .. ": spell " .. id .. " is not in " .. facts.dir
        else
            if name ~= e.a.name then bad[#bad + 1] = e.where .. ": named " .. name .. ", not " .. e.a.name end
            if facts.icons[id] ~= tostring(e.a.icon) then
                bad[#bad + 1] = e.where .. ": icon " .. tostring(facts.icons[id]) .. ", not " .. tostring(e.a.icon)
            end
        end
    end
    return bad
end

--- The ids `list` names, as a lookup set of strings.
local function idSet(list)
    local want = {}
    for _, e in ipairs(list) do want[tostring(e.a.spellId)] = true end
    return want
end

test("preview currency: each client's placeholder sets and text samples name spells that client has, with its own name and icon", function()
    for _, client in ipairs(CLIENTS) do
        -- red under: one shared set for both clients (eight of Retail's ids are not in Forever's SpellName)
        assertTrue(C.PREVIEW_AURAS_BY_CLIENT and C.PREVIEW_AURAS_BY_CLIENT[client] ~= nil, client .. " has its own placeholder sets")
        assertTrue(C.TEXT_SAMPLE_AURAS_BY_CLIENT and C.TEXT_SAMPLE_AURAS_BY_CLIENT[client] ~= nil, client .. " has its own text samples")
        local list = entries(client)
        for kind, a in pairs(C.TEXT_SAMPLE_AURAS_BY_CLIENT[client]) do
            list[#list + 1] = { where = client .. " text sample " .. kind, a = a }
        end
        local facts = lookup(client, idSet(list))
        assertTrue(facts ~= nil, "a docs/spell-research/*-" .. client .. "/raw/ bundle exists")
        assertEqual(table.concat(faults(list, facts), "; "), "", client .. " currency")
    end
end)

test("preview currency: the running client draws its own sets, through Preview.AurasFor and the text sample", function()
    local key = NS.Compat.ClientKey()
    local mine = C.PREVIEW_AURAS_BY_CLIENT[key]
    -- red under: the published sets left on Retail's whatever the client
    assertTrue(C.PREVIEW_AURAS == mine, key .. "'s placeholder sets are the published ones")
    assertTrue(C.TEXT_SAMPLE_AURAS == C.TEXT_SAMPLE_AURAS_BY_CLIENT[key], key .. "'s text samples are the published ones")
    assertTrue(NS.Preview.AurasFor({ auraType = "HARMFUL" }) == mine.HARMFUL, "debuffs")
    assertTrue(NS.Preview.AurasFor({ auraType = "HELPFUL" }) == mine.HELPFUL, "buffs")
end)

test("preview currency: the check is falsifiable, a planted missing id, a wrong name and a wrong icon are caught", function()
    local facts = lookup("forever", { ["2825"] = true, ["589"] = true })
    assertTrue(facts ~= nil, "the Forever bundle exists")
    -- red under: a scan that reports nothing, so the guard above passes on any set
    local bad = faults({
        { where = "planted 1", a = { spellId = 2825, name = "Bloodlust", icon = 136012 } },
        { where = "planted 2", a = { spellId = 589, name = "Shadow Word: Agony", icon = 136207 } },
        { where = "planted 3", a = { spellId = 589, name = "Shadow Word: Pain", icon = 1 } },
        { where = "clean", a = { spellId = 589, name = "Shadow Word: Pain", icon = 136207 } },
    }, facts)
    assertEqual(#bad, 3, table.concat(bad, "; "))
    assertTrue(bad[1]:find("planted 1: spell 2825", 1, true) ~= nil)
    assertTrue(bad[2]:find("planted 2: named", 1, true) ~= nil)
    assertTrue(bad[3]:find("planted 3: icon", 1, true) ~= nil)
end)
