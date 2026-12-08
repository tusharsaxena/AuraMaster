-- tests/test_surface_parity.lua — every degradation stub carries the whole live surface it stands
-- in for, minus the members named here with the reason (testing-§8).
--
-- The degraded half always comes from a real load without the library (tests/degraded_env.lua),
-- never from a hand-written table: a hand-stub asserts its author's typing, not the shipped file.
-- The live halves are the INSTANCES tests/run.lua registers with Kit.setSurfaceSource.

local T = _G.AM_TEST
local test, assertTrue = T.test, T.assertTrue
local NS = T.NS
local loadDegraded = dofile("tests/degraded_env.lua")

test("parity: the Core stub publishes everything core/CoreSetup.lua publishes live", function()
    -- Both halves are blocks of ONE file; what they share is a set of NS names, derived from the
    -- source so a publication added to the live half joins this case in the commit that adds it.
    local f = io.open("core/CoreSetup.lua", "r")
    local src = f:read("*a")
    f:close()
    local live, n = {}, 0
    for name in src:gmatch("\nNS%.([A-Za-z_]+)%s*=") do
        if NS[name] ~= nil then live[name] = NS[name]; n = n + 1 end
    end
    assertTrue(n >= 5, "the derivation found only " .. n .. " publications")
    T.assertSurfaceParity(live, loadDegraded(), "Core stub")
end)

test("parity: the DebugLog stub carries every member the addon calls", function()
    local NS2 = loadDegraded()
    T.assertSurfaceParity(NS2.DebugLog, "LibKa0s-DebugLog-1.0", {
        -- The formatters and text accessors are reached only inside the library's own Add; a copy
        -- of the line format in the stub is the duplicate testing-§8 forbids.
        "FormatPlain", "FormatColored", "CopyText", "Text",
        -- Stamped on the live instance when it builds its window; a library-less build has none.
        "_frameForTest", "_toggleClickForTest",
    })
end)

test("parity: the Options stub carries every helper the host calls, off the load path as a no-op", function()
    local NS2 = loadDegraded()
    -- members from: grep -rnoE "\bH(elpers)?[.:][A-Za-z_]+" settings/ core/ modules/
    -- The stub carries EVERY function member of the live instance, the host's own decorations
    -- included: the composers and MASTER_GROUP complete the load, RestoreAllDefaults is the recovery
    -- reset, and every other member (reached from a builder, a render or a click) answers as a no-op
    -- or one honest line (options-ui-§1). Load-completing narrows what a member DOES, never which
    -- members exist, so no member the host calls is missing from it (testing-§8).
    T.assertSurfaceParity(NS2.Helpers, "LibKa0s-Options-1.0", {
        -- What the stub MUST NOT carry (options-ui-§1): lib.LAYOUT's scalars and the composer
        -- constants, read inside a render (settings/Layout.lua's BUTTON_PAIR_REL), behind a nil
        -- guard at load (settings/Bars.lua's CLASS_COLOR_NOTE, which then adds no note) or stamped
        -- onto rows by the live composers; AceGUI; and the media lister, evaluated only inside the
        -- live composers' own row literals. A host copy of any of them is the copy that goes stale.
        "ROW_VSPACER", "SECTION_HEADING_H", "BUTTON_PAIR_REL", "PADDING_X", "CHROME_GAP", "TAB_H",
        "BANNER_H", "CLASS_COLOR_NOTE", "FONT_FLAGS", "FONT_FLAGS_SORT", "VISIBILITY_SORT",
        "VISIBILITY_VALUES", "AceGUI", "LSMValues",
        -- LibKa0s v1.129.0 (Options minor 40): the skin notice's combat retry. Without the library
        -- no skin notice is shown, so a stub copy of its retry would have no work to do.
        "SkinNoticeArm",
    })
end)

test("parity: the Bus stub carries every LibKa0s-Bus-1.0 member the addon calls", function()
    local NS2 = loadDegraded()
    assertTrue(type(NS2.BusLib) == "table", "core/Bus.lua published its degraded arm")
    T.assertSurfaceParity(NS2.BusLib, "LibKa0s-Bus-1.0", {
        -- The stand-down record's constructor. This host takes Catalog alone and keeps its own
        -- untracked factory (core/Bus.lua, NS.NewBusTarget; docs/revendor/2026-09-23-v1.55.0/03_DECISIONS.md
        -- D2), so nothing here calls New and a stub copy of it would be a member with no caller.
        "New",
    })
end)

-- LibKa0s-Compat-1.0's members sit on two host tables here: GetSpellInfo on NS.Compat, the three
-- guards on NS.Secrets. Two calls, each ignoring what the other carries, so a member the major gains
-- later is ignored by neither and fails one of them until this host decides where it goes.
local COMPAT_READERS = { "GetSpellInfo", "GetSpellName", "GetSpellTexture", "GetSpellCooldown",
                         "GetSpecialization", "GetSpecializationInfo",
                         "IsForever", "IsRetail", "ClientKey", "ForClient",
                         "RegionalNames", "UnitCharacterName", "CharacterKey", "RealmKey",
                         -- LibKa0s v1.110.0 (Compat minor 6): no bag or bank reader here.
                         "ContainerGroups", "CONTAINER_PATTERNS_BY_CLIENT", "CanViewCharacterBank",
                         "NumPurchasedBankTabs", "UnreadyBankContainers", "BankerKind" }

test("parity: the Compat arms carry every LibKa0s-Compat-1.0 member the addon wires", function()
    local NS2 = loadDegraded()
    T.assertSurfaceParity(NS2.Compat, "LibKa0s-Compat-1.0", {
        -- The guards live on NS.Secrets (the call below).
        "IsSecret", "CanAccess", "IsSafeKey",
        -- Readers with no caller here: this addon reads no spell name, texture or cooldown and no
        -- spec apart from GetSpellInfo's name.
        "GetSpellName", "GetSpellTexture", "GetSpellCooldown", "GetSpecialization",
        "GetSpecializationInfo",
        -- LibKa0s v1.92.0 (Compat minor 2) added these four client helpers. No caller here until the Forever port.
        "IsForever", "IsRetail", "ClientKey", "ForClient",
        -- LibKa0s v1.94.0 (Compat minor 4) added character identity. No caller here: AceDB keys the
        -- profile store itself, and nothing in this addon names a character or a realm.
        "RegionalNames", "UnitCharacterName", "CharacterKey", "RealmKey",
        -- LibKa0s v1.110.0 (Compat minor 6) added the container-group and bank-readiness reader. No
        -- caller here: this addon reads no bag or bank.
        "ContainerGroups", "CONTAINER_PATTERNS_BY_CLIENT", "CanViewCharacterBank", "NumPurchasedBankTabs",
        "UnreadyBankContainers", "BankerKind",
    })
    T.assertSurfaceParity(NS2.Secrets, "LibKa0s-Compat-1.0", COMPAT_READERS)
end)

test("parity: the Slash stub carries every dispatcher member the addon calls", function()
    local NS2 = loadDegraded()
    assertTrue(type(NS.Slash.__cli) == "table" and type(NS2.Slash.__cli) == "table")
    T.assertSurfaceParity(NS2.Slash.__cli, "LibKa0s-Slash-1.0", {
        -- Live-only, with no call site here: `grep -n "cli[:.]" settings/Slash.lua` names what is
        -- called, and a stub member with no caller is a copy waiting to go stale.
        "HelpHeader", "HelpRows", "BuildListLines", "CliVersion", "CliResetAll", "Text",
        -- LibKa0s v1.129.0 (Slash minor 24): the perf-hold refusal line. This descriptor passes no
        -- isPerfHeld, so nothing here reads it.
        "PerfHeldLine",
    })
end)

test("parity: the Slash stub's refusal line is the library's own format, byte for byte", function()
    local NS2 = loadDegraded()
    -- Published by both branches of settings/Slash.lua, so the stub's copy is falsifiable against the
    -- live major rather than trusted (slash-commands-§7).
    assertTrue(NS.Slash.__stubDisabledLineFormat == NS2.Slash.__stubDisabledLineFormat,
        "both branches publish the one format")
    -- red under: the library rewording
    T.assertLibraryConstant(NS2.Slash.__stubDisabledLineFormat, "LibKa0s-Slash-1.0", "DISABLED_LINE_FORMAT")
end)

test("parity: the degraded Skin facade answers every name the live facade carries", function()
    -- core/SkinSetup.lua: live, NS.Skin is LibKa0s-Skin-1.0's `Skin:For("AuraMaster")`; without the
    -- library it is the host's table, whose painting names are no-ops and whose Token / Color / Text
    -- answer the host copy NS.SKIN_FALLBACK and the owner tokens' defaults. A facade is per owner and
    -- built by `For`, so this is the two-table form, key for key, with nothing ignored: a vocabulary
    -- name the library adds fails here until the stub answers it.
    local NS2 = loadDegraded()
    T.assertSurfaceParity(NS.Skin, NS2.Skin, "Skin facade vs host stub", {})
end)

test("parity: the degraded facade's Escape writes the live facade's bytes for every owner color token", function()
    -- LibKa0s v1.129.0 (Skin minor 19) added Escape to the facade. The degraded answer is a string a
    -- caller concatenates: the host copy's color, or the bare text for a token it does not hold.
    -- red under: a stub Escape that answers nil, drops the text or rounds differently from the library.
    local NS2, n = loadDegraded(), 0
    for name, def in pairs(NS.SKIN_TOKENS) do
        if type(def.default) == "table" then
            n = n + 1
            assertTrue(NS2.Skin.Escape(name, "x") == NS.Skin.Escape(name, "x"),
                ("%s: live %q, degraded %q"):format(name, NS.Skin.Escape(name, "x"), NS2.Skin.Escape(name, "x")))
        end
    end
    assertTrue(n > 0, "no owner color token, so this case asserts nothing")
    assertTrue(NS2.Skin.Escape("no.such.token", 7) == "7", "an unheld token answers the bare text")
end)

test("parity: each host-copy skin token is the live library's Ka0s Default value", function()
    -- The degraded facade answers Ka0s Default from NS.SKIN_FALLBACK, a copy of the library's own
    -- values limited to the tokens this addon reads. A copy is the thing that drifts, so every entry
    -- is held to LibKa0s-Skin-1.0's resolved Ka0s Default here (LootHistory's case).
    -- red under: a token added to the copy with a value of its own, or the library moving a value.
    local live = T.mocks.LibStub("LibKa0s-Skin-1.0"):ResolveSkin("ka0s")
    local n = 0
    for name, c in pairs(loadDegraded().SKIN_FALLBACK) do
        n = n + 1
        local want = live[name]
        assertTrue(type(want) == "table", name .. " is not a Ka0s Default color token in the library")
        for i = 1, 4 do
            local a, b = c[i] or 1, want[i] or 1
            assertTrue(math.abs(a - b) < 1e-6, ("%s[%d]: host copy %s, library %s"):format(name, i, a, b))
        end
    end
    assertTrue(n > 0, "the host copy is empty, so this case asserts nothing")
end)

test("parity: the Skin seam publishes the same NS members on both paths", function()
    -- Members from: grep -nE '^\s*function NS\.[A-Za-z_]+|^\s*NS\.[A-Za-z_]+\s*=' core/SkinSetup.lua
    local f = io.open("core/SkinSetup.lua", "r")
    local src = f:read("*a")
    f:close()
    local names = {}
    for name in src:gmatch("\n%s*function NS%.([A-Za-z_]+)") do names[name] = true end
    for name in src:gmatch("\n%s*NS%.([A-Za-z_]+)%s*=") do names[name] = true end
    local NS2, n = loadDegraded(), 0
    for name in pairs(names) do
        n = n + 1
        assertTrue(NS[name] ~= nil, "core/SkinSetup.lua's live arm does not publish NS." .. name)
        assertTrue(NS2[name] ~= nil, "core/SkinSetup.lua's degraded arm does not publish NS." .. name)
        assertTrue(type(NS[name]) == type(NS2[name]), "NS." .. name .. " is a " .. type(NS[name])
            .. " live and a " .. type(NS2[name]) .. " degraded")
    end
    assertTrue(n >= 12, "the derivation found only " .. n .. " publications")
end)

test("parity: the degraded facade answers the owner tokens' Ka0s Default values", function()
    -- Without the library the owner tokens are still read (AM-02's surfaces): the host stub answers
    -- each one's `default`, the value the live library answers on Ka0s Default.
    local NS2 = loadDegraded()
    for name, def in pairs(NS.SKIN_TOKENS) do
        if type(def.default) == "number" then
            assertTrue(NS2.Skin.Token(name) == NS.Skin.Token(name), name)
        else
            local a = { NS.Skin.Color(name) }
            local b = { NS2.Skin.Color(name) }
            assertTrue(#a == 4 and #b == 4, name .. ": both facades answer four components")
            for i = 1, 4 do
                assertTrue(math.abs(a[i] - b[i]) < 1e-6, ("%s[%d]: live %s, degraded %s"):format(name, i, a[i], b[i]))
            end
        end
    end
end)
