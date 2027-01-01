local _, NS = ...

-- defaults/Profile.lua — the ONE place a default value is hardcoded (savedvariables-§2).
--
-- Two shapes live here:
--
--   NS.defaults           what AceDB merges into a profile and into `global`. Addon-wide settings
--                         only — the containers themselves are not defaults.
--   NS.CONTAINER_TEMPLATE the full shape of ONE container. A container is created at runtime by the
--                         player, so it cannot be an AceDB default; modules/ContainerManager.lua
--                         deep-copies this template when one is created, and core/Database.lua fills
--                         any key a later version added into every stored container (`== nil`, never
--                         `or`, so a stored `false` survives — savedvariables-§5).
--
-- Every `container.<...>` schema row in settings/ resolves its default against the template, and
-- settings/Schema.lua's validator proves every path resolves.

local C = NS.Constants
local L = function(s) return s end   -- keys are the English strings (localization-§2)

local function color(r, g, b, a) return { r = r, g = g, b = b, a = a or 1 } end

--- core/Constants.lua's dispel palette as stored colors, each one its own table.
local function dispelColors()
    local out = {}
    for k, v in pairs(C.DEFAULT_DISPEL_COLORS) do out[k] = color(v.r, v.g, v.b, v.a) end
    return out
end

NS.defaults = NS.defaults or {}

NS.defaults.profile = {
    -- The Master controls tab (options-ui-§15). Addon-wide: `enabled` gates every container,
    -- `visibility` is the four-value dropdown, `scale` and `alpha` multiply each container's own,
    -- `locked` hides every container's drag handle and ends preview mode.
    enabled    = true,
    visibility = "always",
    scale      = 1.0,
    alpha      = 1.0,
    locked     = true,

    -- Blizzard's own buff and debuff frames. Reparented to a hidden frame rather than hidden
    -- (events-frames-taint-§3), and only while not in combat.
    hideBlizzardBuffs   = false,
    hideBlizzardDebuffs = false,

    -- The General > Window tab (LibKa0s#98, the library's O.FadeRows): whether this addon's windows and
    -- displays fade in on show and out on hide, and how long each takes in seconds (0 = at once). The
    -- library's defaults (LibKa0s-Widgets-1.0's FADE_DEFAULTS), read by its fader at every show and
    -- hide through core/CoreSetup.lua's NS.RegisterFade. `toolScale` (LibKa0s#167) is read there too. Additive: no schema step.
    general = {
        fade = true, fadeIn = 0.2, fadeOut = 0.2,
        toolScale = 1,   -- the scale of the library's own windows (Tool window scale)
    },

    -- The skin this addon wears (skinning-§2: per addon, per profile), written only through the write
    -- seam (core/SkinSetup.lua's NS.WriteSkinChoice) and drawn by the library's Skin tab on General.
    -- `source` starts on the Ka0s skins and `skin` on the client's default skin, NS.DEFAULT_SKIN
    -- (core/SkinSetup.lua: WoW Forever on the Forever client, Ka0s Default on Retail); the Scope's two exceptions leave the settings panel
    -- the client's and skin the fonts (the owner's call for a new profile, LootHistory SF-45); `font`
    -- and `texture` are the overrides, "" for the skin's own; `pickerSeen` is the first-run picker's
    -- memory, false on every profile, old and new (owner ruling O3); `outline` is the Font outline,
    -- "all" text, "hud" text only or "off" (LibKa0s v1.82.0, ruling D-06).
    skin = {
        source = "ka0s", skin = NS.DEFAULT_SKIN or "ka0s", ignorePanel = true, ignoreFonts = false,
        font = "", texture = "", outline = "hud", pickerSeen = false,
        -- The record of the one step onto the skin (core/Database.lua's Database.FollowSkin): no schema
        -- row, so no Defaults path walks it and a companion turned off afterwards stays off.
        fullSkinReset = false,
    },

    -- Profile-wide since schema v2 (core/Database_Migrations.lua's MigrateV2 lifted them off the
    -- containers): every container shares one set of spell-category edits and one dispel palette.
    -- `categorySpells` is [categoryKey] = { [spellId] = true (added) | false (removed) }, layered
    -- over defaults/Categories.lua's starter lists, so a shipped list update still reaches a player
    -- who has edited one. Written whole through settings/Schema.lua's `categorySpells` carve-out.
    categorySpells = {},
    -- One color per dispel type, for a bar colored by dispel type.
    dispelColors   = dispelColors(),
    -- Which weapon slots the weaponEnchants category draws (settings/Filters.lua). Profile-wide, like
    -- categorySpells: one set of slots every container's enchant block shares.
    enchantSlots   = { mainHand = true, offHand = true, ranged = true },

    -- The categories the PLAYER made (issue #10 checkpoint 3, schema v6). Profile-wide for the same
    -- reason categorySpells is: a category is a set of spells every container may show or hide, not
    -- a property of one container.
    --   userCategories    [key] = { key = key, name = "<the player's text>", auraType = "HELPFUL"|"HARMFUL" }
    --   userCategoryOrder { key, key, ... } -- declaration order, the ONLY ordering source
    -- There is no `spells` field on a record: a user category's list is `categorySpells[key]` like
    -- every other category's edits, because defaults/UserCategories.lua materializes the definition with
    -- an empty starter list and modules/FilterCompiler.lua's FC.CategorySpells is already defined as
    -- starters plus edits. Both are MAPS THE PLAYER FILLS, so the template holds them empty and the
    -- backfill has nothing to fill into them (core/Database.lua's Backfill header); AceDB may drop
    -- either from the file entirely while it is empty, so every read of them is nil-safe.
    userCategories    = {},
    userCategoryOrder = {},

    -- The container registry. `containers` is keyed by id; `containerOrder` is display order (the
    -- settings picker, the CLI, and the order containers are built in). Both are written at runtime by
    -- modules/ContainerManager.lua, and on load by core/Database.lua's PrepareProfile (repair and
    -- first-run seeding, from the Simple preset). `seeded` records that a fresh profile has had its
    -- first containers created, so deleting them all does not bring them back on the next login.
    containers      = {},
    containerOrder  = {},
    nextContainerId = 1,
    seeded          = false,

    -- modules/Presets.lua's own key (presets spec section 9). `pickerSeen` records that this profile
    -- has closed the first-run preset picker. `previewSnapshot` has no default: it is present only
    -- while a preset preview is up, holding the registry and custom categories the preview replaced.
    -- `seedPrint` has no default either: the fingerprint of what the seed wrote, present until the
    -- picker is closed (modules/Presets.lua's SeedUntouched).
    presets = { pickerSeen = false },
}

NS.defaults.global = {
    -- Account-wide schema stamp (savedvariables-§1, v2.65.0), owned by NS.RunMigrations, whose
    -- target is NS.SCHEMA_VERSION. Defaults to 0, NOT the current version, for two AceDB reasons:
    -- it backfills a declared default onto a legacy account with no stamp (a current-version
    -- default would read every old database as already migrated), and it strips a stored value
    -- equal to its default at logout (a stamp equal to a non-zero default would be lost, and the
    -- next build's step skipped). 0 is safe against both. Raising the schema adds a step to
    -- core/Database.lua's SCHEMA_STEPS; this value stays 0.
    schemaVersion = 0,

    -- Spell ids modules/TimedSpells.lua has seen carry a duration. Account-wide on purpose: whether a
    -- spell is timed is a fact about the game, not a preference, and a character learns it for all.
    timedSpells = {},

    -- LibDBIcon's OWN table, and the declaration here is what materializes it (architecture-§5):
    -- the library writes `minimapPos` into it when the player drags the button and `hide` when
    -- they use its own menu, and the Minimap button row writes the same `hide`. One record, never
    -- a `show` beside it (launcher-§3, anti-pattern #81).
    --
    -- GLOBAL, deliberately, not profile: a ring of minimap buttons is furniture the player
    -- arranged once, so a profile switch must not move it, and Reset all settings -- a profile
    -- reset by definition (options-ui-§12) -- must not un-hide a button they deliberately hid.
    --
    -- `hide = false`: the button ships SHOWN. The row's label says shown and this key says
    -- hidden, which is why settings/Schema.lua's seam inverts.
    minimap = { hide = false },

    -- The first-run preset picker's ACCOUNT latch (presets spec section 18.5): true once the picker
    -- was closed on any profile of this account. Account-wide on purpose: a player whose profiles
    -- were made before the presets sees the picker exactly once, at the next login, on whatever
    -- profile is active, never again on another. No migration: an account from before it reads this
    -- default, false, which is what offers that one showing. The skipRender row
    -- `global.presets.pickerSeen` (settings/General.lua) addresses it, so it is written through
    -- NS.SetByPath by modules/Presets.lua's MarkPickerSeen, beside the profile's `presets.pickerSeen`.
    presets = { pickerSeen = false },
}

--- The six canonical font leaves (options-ui-§16): white, flags From skin ("@skin": the Skin tab's
--- Font outline decides, LibKa0s v1.82.0, ruling D-07), no shadow, at `size`; and the
--- face's "Use the skin's font" companion (LibKa0s OptionsCompose's `fromSkin`), default ON (the
--- rollout's X3), so a new container follows the skin's `hud.font` the way a stored one does after
--- the v13 reset (core/Database_Migrations.lua). The color and the shadow have a companion of their
--- own, default ON too (schema v16, the owner's rulings of 2026-11-01). Each stored value is kept for
--- when the player turns its companion off. Size stays the player's (cause L11).
local function font(size)
    return {
        font              = "Ka0s Prototype",
        fontFromSkin      = true,
        fontSize          = size,
        fontColor         = color(1, 1, 1, 1),
        fontColorFromSkin = true,
        useClassColorFont = false,
        fontFlags         = "@skin",
        fontShadow        = false,
        fontShadowFromSkin = true,
    }
end

--- The Text container's font: the six leaves with the color's companion off (SF-AM-3), so the
--- stored color draws under every skin until the player ticks Use the skin's color.
local function textFont(size)
    local t = font(size)
    t.fontColorFromSkin = false
    return t
end

--- The name label's font: the six leaves, gold at 12 (the strip's own look).
local function labelFont()
    local t = font(12)
    t.fontColor = color(1, 0.82, 0, 1)
    return t
end

--- The font block every Bars and Icons text element carries: the six font leaves, then where the
--- text sits.
local function text(show, size, point, x, y, justify)
    local t = font(size)
    t.show, t.point, t.x, t.y, t.justify = show, point, x, y, justify
    return t
end

NS.CONTAINER_TEMPLATE = {
    name     = L("Container"),
    enabled  = true,
    unit     = "player",
    auraType = "HELPFUL",
    style    = "bars",

    -- What the container shows. See modules/FilterCompiler.lua for how each field reaches the engine.
    filter = {
        -- [categoryKey] = "show" | "hide". Every key of both lists, so each resolves as a schema
        -- row (settings/Filters.lua) and a key added later backfills as Show (the default: it
        -- excludes nothing). defaults/Categories.lua loads first for exactly this line.
        categories      = NS.Categories.DefaultStates(),
        -- The spell-list edits are the profile's since schema v2 (`profile.categorySpells`).
        whitelist       = {},   -- [spellId] = true — always shown, whatever the categories say
        blacklist       = {},   -- [spellId] = true — never shown
        castBy          = "any",
        durationMode    = "any",
        maxDuration     = 0,    -- seconds; 0 = no limit
        hidePermanentEnchants = true,
        sortMethod      = "expirationOnly",
        sortDirection   = "normal",
        maxAuras        = 0,    -- per group; 0 = no limit
        -- Filter situations (S5, settings/Filters.lua's Situations rows). Where Blizzard won't
        -- apply spell lists, what NPCs and players draw: "every" (every aura, once) or "blizzard"
        -- (only the Blizzard categories set to Show). Under `filter`, so Copy settings from ->
        -- Filters and the Filters page's Defaults carry them; the load backfill stamps them into
        -- every stored container, so no schema step is needed.
        situations      = { npcs = "every", players = "every" },
        -- The instance types (IsInInstance()) the container shows in; all on (opt-out).
        zones           = { none = true, party = true, scenario = true, raid = true, pvp = true, arena = true },
        -- The Unit type gate (S6): a target or focus container shows only for units of this kind
        -- ("all" | "npc" | "player") and reaction to you ("all" | "friendly" | "neutral" | "hostile").
        unitFilter      = { kind = "all", reaction = "all" },
        -- The container's own combat rule ("always" | "inCombat" | "outOfCombat"), beside the
        -- profile's General visibility: both must allow. Backfilled like the rest, so no schema step.
        visibility      = "always",
    },

    -- Where the container sits when it is attached to the screen: stored, never read back off a frame.
    position = { point = "CENTER", relativePoint = "CENTER", x = 0, y = 0 },

    -- What the container is attached to (modules/Anchors.lua). `container` is a container id; `frame`
    -- is a global frame name, re-resolved when the add-on that owns it loads. `x`/`y` are a nudge: on
    -- a container attached to another they add to the seam gap, which is the child's own spacing
    -- (batch 8 SS-1, SS-2); the old default 0/-4 is reset to 0/0 there by schema v8, and on a screen
    -- container by v9. `point`/`relativePoint` are a named frame's. Attached to another container it
    -- joins it by `childPoint` (its own) and `relPoint` (the parent's), absolute WoW points, each
    -- absent for Automatic, so neither is declared here: a backfill never stamps a pick (batch 11
    -- G2, modules/Anchors_Attach.lua's AttachPoints). Schema v11 turned the old `edge` side into them.
    attach = {
        mode = "screen", container = 0, frame = "",
        point = "TOPLEFT", relativePoint = "BOTTOMLEFT", x = 0, y = 0,
    },

    -- How elements are arranged.
    layout = {
        axis = "vertical", growH = "right", growV = "down",
        spacing = 2, lineSpacing = 2, perLine = 0,
        scale = 1.0, alpha = 1.0, strata = "MEDIUM", level = 5,
    },

    -- Mouse behavior shared by both styles.
    behavior = {
        tooltips = true, tooltipAnchor = "ANCHOR_BOTTOMLEFT", tooltipInCombat = true,
        clickThrough = false, cancelOnRightClick = true,
    },

    -- The optional name label (batch 8 NL-1): off by default. Its text is always `name`; it sits
    -- where the unlock strip does (modules/Anchors.lua's StripPoints), nudged by x/y, locked or not,
    -- and while unlocked the strip moves out past it (D6). Gold, like the strip's own label.
    -- justifyH "AUTO" is no pick: Bars and Text center the name, Icons justify it toward the
    -- element (B9 E7, modules/Anchors.lua's LabelJustify).
    label = { show = false, justifyH = "AUTO", x = 0, y = 0, font = labelFont() },

    bars = {
        width = 220, height = 18,

        -- The fill and the background each follow the skin's `bar.texture` while their "Use the
        -- skin's texture" companion is on: default ON (X3), as the font's. The stored picks are kept.
        -- Every color and border has a companion too (schema v16). Class colors come first and have
        -- none. A skin's None `bar.borderStyle` leaves Show border and the stored style the player's,
        -- so this block ships off; a skin's real style wins over both (modules/Style_Border.lua).
        -- The fill, background and border colors stay off the skin, and so do every icon border's and
        -- the Text line's color (SF-AM-2, SF-AM-3; OVERRIDE, owner 2026-11-22, over R-2, U-8 and U-9:
        -- docs/ARCHITECTURE.md, Documented deviations). A follow-the-skin sweep does not flip them.
        barTexture = "Ka0s Default", barTextureFromSkin = true, barAlpha = 1.0,
        barColor = color(0.20, 0.55, 0.95, 1), barColorFromSkin = false, useClassColorBar = false,
        colorMode = "static",   -- "dispel" tints by the profile's dispelColors (schema v2)
        drain = "left", smooth = false,

        bgTexture = "Ka0s Default", bgTextureFromSkin = true, bgAlpha = 1.0, bgColor = color(0, 0, 0, 0.5),
        bgColorFromSkin = false, useClassColorBg = false,
        bgColorMode = "static",   -- "dispel" tints the background as colorMode does the fill (feedback #7)

        borderShow = true, borderStyle = "Solid", borderStyleFromSkin = true, borderSize = 1,
        borderColor = color(0, 0, 0, 1), borderColorFromSkin = false, useClassColorBorder = false,

        icon = "LEFT", iconSize = 0, iconGap = 1, iconZoom = 0.08,
        iconBorderShow = false, iconBorderStyle = "Solid", iconBorderStyleFromSkin = true, iconBorderSize = 1,
        iconBorderColor = color(0, 0, 0, 1), iconBorderColorFromSkin = false, useClassColorIconBorder = false,

        spark = true, sparkWidth = 8, sparkColor = color(1, 1, 1, 0.9), useClassColorSpark = false,
        sparkTimeless = true,   -- false: no spark on an aura without a duration (modules/Style_Bars.lua)

        name   = text(true, 11, "LEFT", 4, 0, "LEFT"),
        time   = text(true, 11, "RIGHT", -4, 0, "RIGHT"),
        stacks = text(true, 10, "BOTTOMRIGHT", -1, 1, "RIGHT"),

        timeFormat = "blizzard",
        expiringColorOn = false, expiringThreshold = 5, expiringColor = color(1, 0.25, 0.25, 1),

        pandemic = false, pandemicColor = color(1, 0.85, 0.10, 1),
    },

    icons = {
        width = 32, height = 32, zoom = 0.08,

        borderShow = true, borderStyle = "Solid", borderStyleFromSkin = true, borderSize = 1,
        borderColor = color(0, 0, 0, 1), borderColorFromSkin = false, useClassColorBorder = false,
        dispelBorder = true,

        cooldown = true, cooldownReverse = false, cooldownEdge = true,
        swipeAlpha = 0.6, blizzardNumbers = false,

        time   = text(true, 11, "BOTTOM", 0, -12, "CENTER"),
        stacks = text(true, 11, "BOTTOMRIGHT", -1, 1, "RIGHT"),

        timeFormat = "blizzard",
        expiringColorOn = false, expiringThreshold = 5, expiringColor = color(1, 0.25, 0.25, 1),

        pandemic = false, pandemicColor = color(1, 0.85, 0.10, 1),
    },

    -- The text style (issue #2): each aura one line, built from `template` by
    -- modules/TextTemplate.lua and drawn as a chain of font strings (modules/Style_Text.lua).
    text = {
        width = 220, height = 16,
        -- Size to fit (batch 8, AS-1): the size follows the line's content (Style.ElementSize), and
        -- width/height stand only when it cannot be measured. On for a new profile or container;
        -- core/Database_Migrations.lua's v8 stamps it off on every container stored before it (D7).
        autoSize = true,
        template = "$spellname$[ x$stacks$][ - $remainingduration$]",
        justifyH = "LEFT", justifyV = "MIDDLE", x = 2, y = 0,
        font = textFont(12),
        timeFormat = "blizzard",

        icon = "NONE", iconSize = 0, iconGap = 2, iconZoom = 0.08,
        iconBorderShow = false, iconBorderStyle = "Solid", iconBorderStyleFromSkin = true, iconBorderSize = 1,
        iconBorderColor = color(0, 0, 0, 1), iconBorderColorFromSkin = false, useClassColorIconBorder = false,

        anim = "none", animSpeed = 1.0, animIntensity = 0.3, animBounce = 3,

        expiringColorOn = false, expiringThreshold = 5, expiringColor = color(1, 0.25, 0.25, 1),
        expiringBlink = false,

        -- Color by dispel type (feedback #7): each opt-in, all off (owner, 2026-09-19).
        dispelTypeColor = false,
        dispelBackdrop = false, dispelBackdropAlpha = 0.35,
        dispelEdge = false, dispelEdgeSize = 1,

        -- The glow around the text (text glow, owner 2026-10-15; glyph glow addendum 2026-10-16): off, a
        -- black ring of copies hugging each letter when turned on. It adds to the font's outline and
        -- shadow and never replaces them. glowIntensity scales the color's alpha; glowThickness is the
        -- ring's radius in px, glowX/glowY shift the whole ring. Off, yet set to the look it should
        -- have when turned on: full intensity, 2 px, down and to the right by 1 (owner, 2026-11-14).
        -- The glow's color stays black in every skin, off the skin (SF-AM-1, OVERRIDE, owner U-10 of
        -- 2026-11-20).
        glow = false,
        glowColor = color(0, 0, 0, 1), glowColorFromSkin = false, useClassColorGlow = false,
        glowIntensity = 1, glowThickness = 2,
        glowX = 1, glowY = -1,
    },
}
