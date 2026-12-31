# Test Cases

The full inventory of every headless test case in this repo, grouped by the suite file it
lives in. The `## Totals` table below counts the cases that run: its **Total** is the
authoritative pass count, and the README test badge and any count quoted in the docs must equal
it. A declared skip is listed by name in its group and counted on the `Skipped` row, never in
Total.

**Generated — do not hand-edit.** Regenerate with `lua tests/run.lua --list > docs/test-cases.md`.

### test_loadorder.lua (10)

- loadorder: the TOC lists the locale first and the Profiles page last
- loadorder: every TOC path exists, and none is a library
- loadorder: the load-bearing pairs are in order, and the TOC says why
- loadorder: GeneralDispel loads after GeneralSpells and before General
- loadorder: every addon file in the TOC is covered by a LOAD-BEARING or Conventional note
- loadorder: Container loads after the container template it binds at load, and the TOC says so
- loadorder: every module binding the container template at load follows it, and its note says so
- loadorder: the runner loaded exactly the TOC's files and the XML's library files
- loadorder: the offline perf runner and the degraded list derive from the TOC too
- loadorder: the library registered — NS.Perf is the real probe, not the stub

### test_setups.lua (16)

- core: NS.Print is reclaimed from AceConsole and prints with the cyan [AM] tag
- core: NS.Printf is reclaimed from AceConsole and formats inside the secret-safe printer
- core: every close control goes through the one NS.MakeCloseButton wrapper
- media: icons and the monospace face resolve inside this addon's folder
- media: the LibKa0s icons line declares exactly the marks this addon and its library hosts draw
- env: the version falls back to NS.version where the TOC cannot be read
- env: the metadata reader never calls the deprecated global
- debug: the logging flag is ours, session-only, and never written to the profile
- degraded: without LibKa0s the addon still loads and every seam answers
- degraded: the icon crop and floor fallbacks answer as the library's CropIcon and IconFloor
- media: the shipped face and bar textures reach LibSharedMedia, from this addon's folder
- core: the degraded printer names the missing library once, on the first line it prints
- core: the degraded Printf stringifies every argument before it formats
- core: the degraded color resolver keeps the stored alpha, and falls through for a unit with no class
- core: every close button is built with this addon's folder, so it can draw the catalog mark
- namespace: NS is private — no global — and carries the folder name and the [AM] tag

### test_launcher.lua (30)

- launcher: one broker object, of type launcher, registered with LibDBIcon under the FOLDER name
- launcher: Register is idempotent, so a second call builds no second button
- launcher: the icon is this addon's own 128 logo — the file ## IconTexture names
- launcher: the icon file ships as an uncompressed 32-bit 128x128 TGA
- launcher: the descriptor passes the three toggle pairs this addon has, and no retired field
- launcher: the LEFT click opens the settings panel and changes nothing else
- launcher: the LEFT click opens the panel while disabled too — it is where the addon is re-enabled
- launcher menu: titled with the brand, entries Enabled, Locked, Test mode, in that order
- launcher menu: every checkbox reads the live state when the menu opens
- launcher menu: Enabled calls the enable/disable handler, and prints what /am disable prints
- launcher menu: Locked calls the lock/unlock handler, and prints what /am unlock prints
- launcher menu: Test mode calls the /am test handler, through the switch the checkbox uses
- launcher menu: while disabled, Locked and Test mode are grayed and Enabled stays live
- launcher menu: on a client without MenuUtil the right click opens the settings panel
- launcher tooltip: enabled, locked, test mode off — the whole block, in the library's order
- launcher tooltip: every state is read on the show — unlock and test mode change the next hover
- launcher tooltip: shown while disabled, with the same two hints
- minimap row: composed, stored not session, default SHOWN, in its canonical position
- minimap row: the seam inverts — the row says shown, LibDBIcon's key says hidden
- minimap row: one record of one state — LibDBIcon writes the very table the row writes
- minimap row: Reset all settings and a profile switch both leave the button alone
- minimap row: the General page's Defaults button leaves the button alone and resets the rest
- minimap row: /am set and /am reset reach it through the same seam, inverted the same way
- verbs: /am enable and /am disable are aliases of the Enable row's path, holding no state
- verbs: the dispatcher answers while the addon is disabled, or the pair is one-way
- verbs: the launcher's menu, /am test and the Test mode checkbox are three doors onto one switch
- launcher: a host with neither broker library does not raise, and still records the choice
- launcher: with LibDataBroker but no LibDBIcon, the broker plugin still exists
- launcher: with LibKa0s absent the stub answers every member, and the row still stores
- parity: the Launcher stub carries every member of the live instance

### test_launcher_skin_entry.lua (1)

- launcher descriptor passes openSkinPicker, which runs the skin verb

### test_database.lua (56)

- database: a fresh profile is seeded with the Simple preset's three containers, once
- database: PrepareProfile is idempotent
- database: string ids, dangling order entries and orphans are repaired
- database: the backfill fills a missing leaf and keeps a stored false
- database: every category key is present on a stored container, at Show (schema v3)
- database: category keys are unique across the buff and debuff lists
- database: a new container's data is a deep copy of the template with a fresh id
- database: the migration runner stamps the schema and creates the timed-spell store
- database: an existing SavedVariables file keeps its containers
- database: a stored section of the wrong type is replaced from the template on load
- database: a non-numeric container key is dropped and the profile loads
- database: a string key naming an id already stored as a number is dropped; the numeric key wins
- database: a dropped string twin leaves one [Migrate] line naming the key
- database: PrepareProfile seeds an empty profile from its own counter, in declaration order
- database: PrepareProfile marks a stocked profile seeded, drops a non-table entry and restamps ids
- database: a schema version newer than this build is never lowered
- database: learned timed spells survive a load
- database: without AceDB the addon runs on the raw SavedVariables, keeping what was stored
- database: GetContainers follows the stored order and skips an id with no container
- database: a string id in the stored order keeps its place
- database: a deleted id is never handed out again, not even after a reload
- database: NewContainerData takes an id from the counter without registering the container
- database: seeded starters share no table with each other or with the template
- database: a file from before the seeded flag, the id counter and the order keeps its containers
- database v2: spell additions from every container are united in the profile
- database v2: a starter is removed profile-wide only when every container that edited it removed it
- database v2: an addition beats another container's removal of the same spell
- database v2: the two healing lists' spell edits merge under healing
- database v2: a container's two healing states merge — show beats hide beats neutral
- database v2: dispel colors come from the first dispel-colored container in display order
- database v2: with no dispel-colored container the first container's colors win, completed from the defaults
- database v2: a stale string twin or a non-numeric container key takes no part in the merge
- database v2: a profile with no containers gets the default dispel colors and empty spell lists
- database v2: stored Medium strata rises to High and every other strata is kept
- database v2: the step is idempotent over a profile it already migrated
- database v2: RunMigrations migrates every stored profile, the inactive one included
- database v2: RunMigrations logs one [Migrate] line per profile, and a second run is a no-op
- database v2: without AceDB the step migrates the one profile there is
- database v2: a fresh profile carries the profile-wide spell lists and dispel colors
- v3: a container that whitelisted a category hides every other category of its type
- v3: a container with no whitelisted category gets every row at show
- v3: includeEnchants becomes the weaponEnchants row and the old key is cleared
- v3: a HARMFUL container is never given a weaponEnchants row — that category does not exist for debuffs
- v3: an ENCHANT container is left alone
- v3: a container with a missing or unrecognized auraType is left completely untouched
- v3: MigrateV3 is idempotent — a second run changes nothing a first run already decided
- v3: a container with no filter.categories table at all converges without an enchant row narrowing it, even once weaponEnchants is a real kind="enchant" category
- v3: a narrowed container's filter.whitelist is left untouched — the compiler rescues the shown categories now
- v3: uncategorized is left to the ordinary backfill (X-2), not to MigrateV3 itself — UNWHITELISTED branch only
- v3: a WHITELISTED (narrowed) container gets uncategorized stamped hide directly from MigrateV3, never left for the backfill
- v3: a narrowed container does not gain unlisted auras after migrating — compiled, not just stored
- v3: MigrateV3 returns the number of containers it walked
- v3: a container skipped for an unrecognized auraType is not counted in the walked total, and logs its own line
- v3: the whitelist lift never sweeps a category the aura type does not have
- v12: the v12 step is on the ladder, below v13's skin reset, v14's Font flags, v15's own faces and v16's skin
- v3: RunMigrations migrates every stored profile, the inactive one included

### test_database_steps.lua (17)

- v4: a HELPFUL container with the toggle on ends up with Uncategorized hidden, and the dead key cleared
- v4: a HARMFUL container with the toggle on ends up with Uncategorized (debuffs) hidden, and the dead key cleared
- v4: a container with the toggle off or absent is untouched
- v4: an ENCHANT container with the toggle on is neither converted nor lost — it compiles to no groups, so nothing was ever lost
- v4: an unrecognized auraType with the toggle on is genuinely lost, named in lostList, and its dead key still cleared
- v4: MigrateV4 is idempotent
- v4: a genuinely lost container's notice reaches NS.Print, not just NS.Debug (item 3)
- v4: no notice is printed when nothing was lost
- database: a fresh profile seeds the Player cooldowns text container last, showing only two buff lists
- v5: an ENCHANT container becomes a player buff container showing only Weapon enchants, its look kept (feedback #6)
- v5: a whitelist on the ENCHANT container is cleared, so the migrated container draws no buffs (fix round 1, review Important #1)
- v5: a container with no filter table at all still converts cleanly (review Minor #2)
- v5: only ENCHANT containers are touched, and a second run changes nothing (feedback #6)
- v5: RunMigrations converts every stored profile, and the result draws enchants only (feedback #6)
- v5: MigrateV5 logs one [Migrate] line per converted container, naming it (feedback #6)
- v5: the profile's retired dispelColors.None leaf is cleared (feedback #7)
- database: GetContainersByName sorts by name, case-insensitively, the id breaking a tie; display order untouched (B2-2)

### test_database_categories.lua (28)

- v6: MigrateV6 stamps the user-category store, and a second run changes nothing
- v6: a profile that predates user categories climbs the ladder and stays valid
- v7: MigrateV7 retires Consumables and seeds the new categories from where their auras fell
- v7: the debuff-side Racials is Hidden wherever Hard CC or Soft CC is
- v7: a second MigrateV7 run changes nothing, and a new key's stored edit wins over a moved one
- v7: a v6 profile climbs to v7 with every schema row still resolving
- v12: every container that stored a Soft CC state gets it on BOTH CC Root and CC Snare
- v12: the player's Soft CC edits follow their ids, an unshipped id to both, and a second run changes nothing
- v12: the frozen split is the shipped CC Root and CC Snare lists exactly
- v12: a v11 profile climbs to v12 in every profile with every schema row still resolving
- user categories: one round-trips through a reload, with its spells
- user categories: the sync runs BEFORE PrepareProfile, so a stored one reaches every container
- user categories: the schema row resolves, and the seam reads and writes it per container
- user categories: a new one starts hidden in every existing container, shown in a container made after it
- user categories: creating one never overwrites a state a container already holds for its key
- user categories: Cat.AuraTypeOf answers for a user category KEY, not only for its definition
- user categories: a profile switch swaps the set and leaves no stale definition, row or template key
- user categories: a new key collides with nothing shipped and with nothing in any stored profile
- user categories: a rename keeps the key, so a container's stored Show/Hide survives it
- user categories: a stored record alone protects its spell list from the categorySpells write
- user categories: deleting one clears the record, the list and every container's state, in the active profile and in an inactive one
- user categories: deleting one leaves a COPY of it in another profile entirely alone
- user categories: delete and rename are refused at the ACT for a shipped category, and the aura type has no setter at all
- user categories: the reserved namespace is what BOTH the rename and the delete rest on
- user categories: a record the sync cannot read can still be got rid of, and taking it leaves a shipped category alone
- user categories: a profile the sweep raises on costs its own leaves and nothing else
- user categories: the name cap counts characters, so a non-ASCII name is never cut mid-sequence
- user categories: a deleted category is gone from the grid and from the union, and Uncategorized is still last

### test_migrations.lua (32)

- migrations: NS.SCHEMA_VERSION is the runner's target, the last step's version
- migrations: a legacy v1 account with NO stamp runs every step
- migrations: the ladder's [Migrate] lines, written at load with logging off, land after [Init] when logging is turned on
- migrations: a stored stamp survives the logout strip, so the next build's step runs
- migrations: every step is idempotent on a fresh default profile
- migrations: a step that raises leaves the stamp where it was and the addon loads
- migrations: a step that raises part-way leaves every profile and the global as they were
- migrations: an inactive profile is migrated too
- migrations: v8 zeroes the old 0/-4 offset on a container attached to another, and nothing else
- migrations: a v7 account climbs to v8 in every profile
- migrations: a new container's attach offset is 0/0
- migrations: v8 stamps Size to fit off on every stored Text container only, and keeps a stored value
- migrations: a v7 account keeps its hand-set text size; a fresh install's starters fit their content
- migrations: after v8 a new container and a new profile start with Size to fit on; a duplicate keeps its source's
- migrations: v9 removes Size to fit from bars and icons containers, and keeps every Text one
- migrations: a v8 account climbs through v9 in every profile
- migrations: a v1 account reaches v9 with Size to fit off on Text only
- migrations: v9 stamps attach.edge after-start where it is missing or unknown, and keeps a known one
- migrations: v9 resets a screen container's old 0/-4 to 0/0, and leaves frame and container offsets
- migrations: a v7 and a v8 account climb past v9 with every chain on after-start, Automatic since v11, and no screen 0/-4
- migrations: v10 stamps the attach side and resets a screen 0/-4 that an early v9 left
- migrations: v10 changes nothing on a profile a full v9 already migrated
- migrations: a v9 account missing both climbs through v10 in every profile
- migrations: a v8 account reaches v11 with the same result as one that climbed through a full v9
- migrations: v11 drops the default side and converts every other to the points it resolved to
- migrations: v11 converts to the very points ResolvedEdge and EdgePoints gave at v10
- migrations: v11 keeps points already stored and still removes the side
- migrations: a v10 account reaches v11 in every profile, each converted under its own chain
- migrations: v9, v8 and v1 accounts reach v11 with no attach side left and every chain Automatic
- migrations: on load a stored point that is not one of the nine is read as Automatic, and a known one kept
- migrations: v18 moves a stored Ka0s Friz Quadrata TT to Ka0s Ubuntu in every profile, Blizzard's Friz kept
- migrations: v20 moves a stored At the cursor tooltip position to Below, to the left in every profile, other picks kept

### test_schema.lua (38)

- schema: every row validates against defaults/Profile.lua
- schema: the validator is falsifiable — an unresolvable path and a missing group each fail
- schema: no path is registered twice
- schema: every row has a label and a group (a row without a group belongs to no tab)
- schema: a row's default comes from the template, never from a composer
- schema: every color row has its class-color companion next to it, or is a palette swatch
- schema: every category of both lists is a row, offered only for its aura type
- schema: the Filters page offers the active container's categories and no others
- schema: a container path writes the selected container and no other
- schema: an explicit container id overrides the selection
- schema: with nothing selected, a container path means the first container
- schema: a container write with no containers refuses, naming why
- schema: an unknown path refuses
- schema: every write announces CONFIG_CHANGED once, naming the container
- schema: a failed validation writes nothing
- schema: renaming to a taken name through the seam stores a unique, trimmed name
- schema: a session row is stored by its own set, never in the profile
- schema: a session row announces no CONFIG_CHANGED and queues no apply
- schema: ApplyDefault restores the shipped value without sharing a table
- schema: a spell set is written whole and normalized to positive integer ids
- schema: a carve-out's refusal is the locale's sentence
- schema: category spell edits keep only real spell categories
- schema: the spell lists are one profile-wide set at the absolute path categorySpells (schema v2)
- schema: the validator resolves the profile-wide sets, and the dispel swatches are profile rows
- schema: a whole section written through the seam replaces it, backfills it, logs once and announces once
- schema: a section write refuses a non-section path, a non-table, and a value a row rejects
- schema: a section write runs the normalize hook of every row under it, with the target id
- schema: CheckWrite answers what SetByPath would, and stores and announces nothing
- schema: a row's own refusal reason travels as the third return of SetByPath and CheckWrite
- schema: with LibKa0s the bracket, registry and validator are the library's
- schema: the registry follows an insert and a removal, the library's and the host's
- schema: without LibKa0s the host arm still answers
- schema: -0 over 0 is still no change under SameValue
- schema: a path with no segment past its root reads nil, the library's Read and the host's (#21)
- schema: a duplicate path answers the first row registered, and an appended row answers at once, the library's and the host's (#21)
- schema: the bracket nests, survives a raise and ignores a stray End, the library's and the host's (#21)
- schema: a color with a -0 channel over 0 is no change, the library's SameValue and the host's (#21)
- schema: a duplicate path fails validation, the library's and the host's (#21)

### test_schema_paths.lua (38)

- schema paths: the seam validates before it resolves, so a bad value names the value, not the container
- schema paths: normalize is handed the resolved id, so a container keeps its own name in any case
- schema paths: the seam writes, then reacts, then logs, then announces — each seeing the stored value
- schema paths: onChange, the [Set] line and CONFIG_CHANGED all see the normalized value
- schema paths: a refused write reacts to nothing, announces nothing and logs one refusal line naming the guard
- schema paths: a path that is not a string is refused by every seam, naming what was passed
- schema paths: a selection naming a container that no longer exists falls back to the first
- schema paths: an explicit container id that does not exist is refused, never redirected to the selection
- schema paths: an absolute path writes the profile whatever container is named or selected
- schema paths: GetSetting reads paths that are not rows, and a container path reads nil with no containers
- schema paths: a table value is stored as a copy, so the caller's table can never edit the container
- schema paths: a row's validate runs at the seam — the attach target refuses a non-number and a cycle
- schema paths: an explicit-id attach write is checked for a loop from the container it writes
- schema paths: an explicit-id attach write that would loop is refused, whatever is selected
- schema paths: an attach write through the selection still checks the selected container
- schema paths: DefaultFor answers the template or the profile defaults, as a copy, never the stored value
- schema paths: RegisterSchemaRows stamps a resolvable row's default, and leaves session and unresolved rows alone
- schema paths: ValidateSchema fails an unknown page, an unknown type and an empty group, and says which
- schema paths: SchemaForPage keeps declaration order and drops hidden rows and rows the container's type does not take
- schema paths: Choices keeps the key order and localizes each label, falling back to the key
- schema paths: Choices draws a colored key in its color and leaves an uncolored one plain
- schema paths: every list row draws through the addon's dropdown; a named control keeps its own
- schema paths: a spell set goes to the container it names, announced as filters and logged once
- schema paths: a spell set or a section with no container to land in is refused, naming why
- schema paths: category edits drop an empty edit set and store a truthy edit as true
- schema paths: exactly the documented sections are whole-writable
- schema paths: a section write fires onChange only for the leaves it changed, with the target id
- schema paths: a row under a section that refuses its leaf refuses the whole section — CheckWrite says the same
- schema paths: a section write backfills a copy, so the caller's table comes back as it went in
- schema paths: a section replaces the stored one from the template, not merges into it, and normalizes its spell sets
- schema paths: a section's [Set] line renders the stored table with sorted keys and nested tables elided
- schema paths: a section's [Set] line is not even built while debug is off
- schema paths: with no containers CheckWrite refuses a container row and passes a global one
- schema paths: ApplyDefault is a no-op for nothing, a row with no path, and a row with no default
- schema paths: ApplyDefault restores a session row through its own set
- schema paths: a session row needs no database — it checks and writes before InitDB has run
- schema paths: a session row's validate still guards it
- schema paths: a session row with no get reads nil, never the profile

### test_settings_pin.lua (1)

- settings pin: every stored path, default, range and choice set is the snapshot's

### test_settings_words.lua (10)

- settings words: every row but a color swatch and an empty box says its default, once
- settings words: the default comes after a row's words and before its fixed tail
- settings words: each Use the skin's color names its surface, its swatch and the class color
- settings words: every row under a text's Show grays while it is off, but for the swatch
- settings words: Mouse says in plain words what each row does
- settings words: Click-through and Show tooltips gray the rows they switch off
- settings words: the name label's rows say they need it
- settings words: the renamed rows read as the review ruled
- settings words: the spark and swipe rows gray with their switch
- settings words: the Pandemic tabs say what each row needs, and gray the window nothing uses

### test_filtercompiler.lua (62)

- filter: an unfiltered buff container is one HELPFUL group with no candidate filters
- filter: a debuff container starts from HARMFUL
- filter: cast by me and by others compile to PLAYER and its negation
- filter: a max duration becomes the engine's maxDuration candidate filter
- filter: 'only timed' is maxDuration = huge, which drops permanent auras
- filter: 'only timeless' excludes every learned timed spell and ignores a max duration
- filter: 'only timeless' on a debuff container is reported and treated as any duration
- filter: showing a token category adds nothing when nothing is hidden — there is always exactly one group (R-3)
- filter: hiding a token category negates its token in the catch-all (R-5)
- filter: hiding a flag category asks for the opposite value
- filter: a dispel category shown includes nothing when nothing is hidden, hidden excludes
- filter: two shown categories with nothing hidden still compile to the one, unfiltered group (R-3)
- filter: two hidden token categories both negate, in the catch-all (R-5)
- filter: a hidden category's spell edits add and remove ids from the catch-all's exclusion
- filter: spell edits are the profile's, handed in ctx; a container's own old copy is ignored (schema v2)
- filter: both compile sites hand the compiler the profile's spell lists
- filter: showing a spell category with every id removed, and nothing hidden, still contributes nothing (R-3)
- filter: a shown spell category with every id removed can never match, and is dropped as a conflict (R-6)
- filter: categories set to show add no group when nothing is hidden — there is always exactly one
- filter: a category set to hide excludes its spells from the catch-all
- filter: a token category set to hide negates its token
- filter: show and hide are not symmetric — show excludes nothing
- filter: a hidden spell category with no ids left contributes no exclusion
- filter: the whitelist is its own first group and every other group excludes it
- filter: the whitelist beats the blacklist — an id on both lists is shown (R-2)
- filter: the blacklist still reaches the catch-all, but never the whitelist group (R-7)
- filter: a stray filter.onlyShown key, however it got there, is inert — the compiler never reads it (D8 retired)
- filter: spell lists on your own debuffs are flagged as ignored
- filter: spell lists on a target's buffs only apply while it is friendly
- filter: the player's own buffs carry no identity warning
- filter: the weaponEnchants row decides the enchant slots, and adds no group
- filter: the enchant row does nothing on a debuff or a non-player container
- filter: the enchant slots the container draws are exactly the profile's, in a fixed order
- filter: an enchant-only buff container's slots also come from the profile, falling back to all three
- filter: max auras caps each group; 0 means no cap
- filter: max auras stamps EVERY group, not just the first — the cap is per group, not per container
- filter: an aura in a Show category is drawn even if it is also in a Hide category (rank 3 beats rank 4)
- filter: a Hide plus a Show yields a group per shown category plus the catch-all, with no aura drawn twice (R-4/R-5)
- filter: one Hide on the real shipped category list explodes to one group per other shown category — 17 for HELPFUL, 19 for HARMFUL today
- filter: an unknown sort method falls back to Blizzard's default
- filter: Signature is independent of key insertion order and sees nested changes
- filter: StructureKey tracks the group count, the enchant slots and hide-permanent
- filter: the whole plan for four rich containers is unchanged (characterization)
- filter: Signature tells a number from its string and a boolean from its name
- filter: numeric strings in the duration and cap settings are read as numbers
- filter: spell lists accept string ids and drop ids switched off
- filter: a category's spell edits accept string ids and ignore keys that are not ids
- filter: an unknown aura type compiles as buffs, and only buffs append weapon enchants
- filter: the spell-list warning follows the unit and the aura type
- filter: 'only timeless' with nothing learned yet filters no ids and warns about none
- filter: a hidden spell category with every id removed excludes nothing
- filter: a contradiction drops the catch-all without disturbing the whitelist group's key
- filter: hiding two categories that contradict on the same flag leaves nothing, and says so
- explain: the whitelist beats the blacklist — rank 1, shown
- explain: the blacklist alone hides — rank 2
- explain: a Show category rescues an aura another category hides — rank 3, shown, both named
- explain: an aura whose every category says Hide is hidden — rank 4
- explain: an aura in no category is shown, with no categories named — rank 5
- explain: a stray filter.onlyShown key does not affect rank 5 — the toggle is retired
- explain: a token category is never named — only spells-kind categories are reasoned about
- filter: the Player cooldowns starter draws one group per list it shows and no catch-all
- filter: a buff container showing only Weapon enchants draws the slots, no aura group and no never-matches warning (feedback #6)

### test_filtercompiler_uncategorized.lua (23)

- filter: Uncategorized Show draws an unlisted aura even when a Blizzard token category is Hidden — the owner's exact case
- filter: no two groups can match the same aura when Uncategorized is Show — the catch-all would have (fix round 1)
- filter: Uncategorized Hide drops the catch-all entirely rather than shipping a group that can never match (fix round 1)
- filter: a listed aura's own category group is unaffected by Uncategorized either way
- filter: Uncategorized Show on a debuff container contributes no group and does not neuter another category's Hide
- filter: Uncategorized Hide on a debuff container reproduces the retired 'Only these categories' toggle exactly
- filter: Uncategorized Show on a debuff container with nothing else hidden changes nothing (R-3 still applies)
- filter: FC.IdsHonored is the CAN-EVER predicate — true wherever a spell list could ever bite
- filter: FC.IdsMode "always" is the CERTAIN gate — only for buffs on the player and pet
- filter: a PLAYER debuff container with a non-empty union still gives Uncategorized Show no group — fix round 3's failure through issue #11's new door
- filter: a TARGET debuff container gives Uncategorized Show no group either — a target may be FRIENDLY
- filter: a FRIENDLY-target buff container loses the Uncategorized Show rescue — the accepted cost, pinned
- filter: a target debuff container still warns about units you can assist although the gate dropped its Show group
- filter: a TARGET debuff container's spells-kind Show emits its ids-view group, whose blizzard view is NEVER, and warns (the issue #11 residual, superseded)
- explain: an unlisted id is rank 3 (shown) when Uncategorized is Show — not the old rank 5
- explain: an unlisted id is rank 4 (hidden) when Uncategorized is Hide
- explain: with no Uncategorized category for the aura type at all, an unclaimed id is still rank 5
- explain: HARMFUL, Uncategorized Show (default): an unclaimed id is rank 5, not rank 3 — hasUnion is false, nothing to rescue
- explain: HARMFUL, Uncategorized Hide: an unclaimed id is rank 4, naming Uncategorized
- explain: HARMFUL with a non-empty union on the PLAYER: an unclaimed id is still rank 5, never a rescue the compiler does not compile
- explain: HARMFUL with a non-empty union on a TARGET: still rank 5, in lockstep with the gate
- explain: HELPFUL on a TARGET: the rescue the accepted cost gives up is not claimed here either
- filter: every unit/aura-type combination prints exactly the identity warning it printed before the predicate split

### test_filtercompiler_categories.lua (9)

- categories: a user category joins the categorized union, so Uncategorized stops rescuing what it claims
- categories: a user category reaches the compiler as an ordinary spells-kind def of Categories.For
- categories: ClaimingCategories names every spells-kind category of the aura type that holds an id, in declaration order
- categories: ClaimingCategories is the same answer ExplainSpell gives, and the container's filter decides only the state
- categories: a user category alone on Show compiles to its group, with its own spell ids on it
- categories: a user category with an EMPTY list is the one shape that compiles to nothing, and it warns
- categories: an empty user category shown does not take Uncategorized's catch-all down with it
- categories: a user DEBUFF category alone on Show compiles the same way, and warns about hostility
- categories: a user category shown beside a shipped one gets its own group, after it and minus its ids

### test_filterviews.lua (14)

- views: FC.IdsMode is always for player/pet buffs, never for player/pet debuffs, dynamic elsewhere
- views: the owner's target container compiles to seven groups, every blizzard view NEVER
- views: a Blizzard Show group keeps its own constraint and the earlier Blizzard exclusions, and no ids
- views: a blacklisted id stays excluded in every drawing blizzard view once a category is Hidden
- views: Timeless's learned ids stay excluded in a stripped blizzard view
- views: a dispel Show group's blizzard view keeps its include map and its earlier flag exclusions
- views: the whitelist group and the catch-all are NEVER without spell ids
- views: a spells-kind Show and an Uncategorized Show group are NEVER without spell ids
- views: with no category Hidden the single group's blizzard view is the ids view minus the whitelist (R-3)
- views: a whitelisted NeverSecret id is not excluded by the R-3 blizzard view (player debuffs)
- views: the NEVER view is the group's own filter string and an empty include-dispel map
- views: each mode prints the new sentence where a category is Hidden
- views: an Overrides list alone raises the Overrides-only sentence
- views: no sentence on a container the rule changes nothing for

### test_filterviews_situations.lua (13)

- situations: an R-4 target buff plan ends in a remainder slot, NEVER in the ids and blizzard views
- situations: the remainder slot exists only for R-4 on units whose ids are not always applied
- situations: an R-3 plan's every view is its blizzard view
- situations: a player buff plan (ids always applied) is unchanged, every reading as blizzard
- situations: the remainder subtracts Hidden Dispel types and one Hidden Who cast it row
- situations: both Who cast it rows Hidden make the remainder NEVER in every view
- situations: a remainder that cannot draw leaves the every view equal to the blizzard view
- situations: 'Without a duration' makes the remainder NEVER in the every view (buffs)
- situations: the remainder keeps the blacklist and ignores the whitelist and spell categories
- situations: the warnings and NEVER_MATCHES ignore the remainder slot
- situations: the owner's 'Target Bar CD (All)' draws only the remainder in the every view
- situations: every container of the owner's real profile keeps master's ids and blizzard views
- situations: no aura is drawn twice in any view, and the every view draws exactly its definition

### test_situations_settings.lua (11)

- situations settings: the template holds both situations at 'every' and all six zones on
- situations settings: eight rows on the Filters page, situations offering the two modes, zones booleans
- situations settings: the seam refuses a mode outside every/blizzard and a zone that is not a boolean
- situations settings: the owner's real profile loads with both tables on every container, and a stored choice is kept
- situations settings: Copy settings from -> Filters carries both tables
- situations settings: a source holding a mode the rows refuse fails Copy -> Filters, and nothing is stored
- situations settings: Duplicate carries both tables, and shares no table with the source
- situations settings: the Filters page's Defaults restores both tables
- situations settings: a profile reset re-seeds both tables at their defaults
- situations settings: a zone write takes the visibility pass and queues no apply
- situations settings: the rows are the Situations group, declared last, and drawn by the flow engine (SI-05)

### test_unitfilter_settings.lua (7)

- unit type settings: the template holds kind and reaction at All
- unit type settings: two rows in the Situations group, offering their choices, taking the visibility effect
- unit type settings: the seam refuses a choice the rows do not offer
- unit type settings: the owner's real profile loads with All / All on every container, a stored choice kept
- unit type settings: Copy settings from -> Filters and Duplicate carry it, Defaults restores it
- unit type settings: a source holding a choice the rows refuse fails Copy -> Filters
- unit type settings: a write takes the visibility pass and queues no apply

### test_container.lua (52)

- container: the engine is anchored before its first group and given its unit last
- container: a player buff container with enchants adds all three enchant slots
- container: a filter change is applied in place, sending only what changed
- container: a change of shape retires the engine and builds a new one
- container: toggling hide-permanent rebuilds the engine with the new flag
- container: a sort-direction change reaches the enchant sort in place
- container: a restyle re-dresses every button the engine has made
- container: nothing touches the engine while auras are secret, and it catches up after
- container: the show ladder — suspend, the master switch, the container switch, visibility
- container: test mode previews placeholders through the style code and disables the engine
- container: unlocked, a container shows whatever its visibility rule, its engine drawing, under an outline (B1)
- container: the unlocked outline under a secret anchor size draws strips and never raises
- container: test mode shows the placeholders while locked, whatever the visibility rule (B1)
- container: test mode off, a locked container set to never is hidden again (B1)
- container: a visibility pass re-dresses no preview element unless the settings changed
- container: a new target refreshes only the containers tracking the target
- container: Blizzard's load-on-demand aura container is loaded before the first engine
- container: on a client without the aura engine nothing is built and preview still works
- container: deleting a container disables its engine and hides its anchor
- container: an anchor is movable but never saved by the client's layout cache
- container: a line holds perLine elements and the spacing between them; 0 per line is unbounded
- container: growth normalizes to right and down, and the anchor corner is the one auras grow away from
- container: a changed candidate filter is re-sent on the live engine; the filter string is not
- container: clearing the last candidate filter sends the engine an empty table, not nil
- container: sort, cap and layout changes each send only their own setter
- container: a unit change is sent to the live engine once
- container: switching style rebuilds the engine even when the filter plan keeps its shape
- container: a text template of a new shape rebuilds the engine; one of the same shape restyles it
- container: flipping Grow vertically retires the engine and pins the new one at the new corner, before its first group
- container: flipping Grow horizontally retires the engine and pins the new one at the new corner, before its first group
- container: a spacing, per-line or fill change keeps the corner and updates the engine in place
- container: a buff container showing only Weapon enchants draws the engine's three slots and no aura group (feedback #6)
- container: an enchant slot the engine refuses costs that slot, not the build
- container: an engine call that raises is traced, and the build carries on to the unit
- container: a restyle dresses every group button and every enchant frame, and skips a lookup the engine refuses
- container: a re-dress that raises is reported, a debug line and the client's error handler once per message (item 7)
- container: an instance whose container is gone applies nothing and touches no engine
- container: the anchor's scale is the container's times the master's, never below a tenth
- container: the anchor's alpha is the container's times the master's
- container: out-of-combat visibility shows out of combat and hides in it
- container: the class snapshot is the tracked unit's, and nothing for the player
- container: a class the client withholds resolves to no class instead of raising
- container: a button the engine creates is dressed with the container's class snapshot
- container: a live container has a mouse blocker covering its engine, below its buttons
- container: a shape change re-anchors the blocker to the new engine
- container: raising the anchor's level after the engine exists leaves the blocker strictly below it
- container: the blocker follows TakesHover and never takes clicks, matching the live buttons
- container: a live click-through flip re-gates the blocker without a rebuild
- container: a hidden container hides its blocker along with its engine, and Park hides it too
- container: on a client without the aura engine a container is deleted without error
- container: an engine whose frame level reads secret leaves the blocker at level 0, never raising (E)
- container: ApplyVisibility records the hang mode for test mode, unlocked and locked; Park and Destroy reset it

### test_container_views.lua (21)

- container views: a target buff container is built on the view its unit's reaction picks
- container views: player debuffs are always built on the blizzard view, player buffs on the ids view
- container views: ApplyView switches in place, sending only what differs, and nothing when unchanged
- container views: the switch runs in combat and while auras are secret
- container views: an in-place update compares and sends the active view's values
- container views: an update that finds the reaction changed sends the new view's values
- container views: an update that leaves the plan's view values alone still sends the view switch
- container views: a view change writes one [Filter] line, and an unchanged view none
- container views: with logging off a view change builds no [Filter] line
- container views: a setter the engine refuses is caught, and logged once
- container views: a target swap switches the view BEFORE it refreshes the engine
- container views: a focus swap moves focus containers only
- container views: UNIT_FACTION and UNIT_FLAGS on the target and focus switch the view without a swap
- container views: a secret unit token from a unit event switches nothing and raises nothing
- container views: the view frame's unit events go down with the addon and come back with it
- container views: UNIT_FACTION and UNIT_FLAGS on the player move target and focus views
- container views: the stand-up moves the view before it re-enables, in combat too
- container views: a refused setter leaves the view stale, and the next switch resends it in full
- container views: a refused filter-string setter is resent for every group at the next switch
- container views: an Update whose setter is refused leaves the view stale, and the next Update resends in full
- container views: a rebuilt engine starts clean, not stale, and a same-view switch then sends nothing

### test_container_situations.lua (16)

- situations runtime: player and pet buffs are ids whatever the Situations settings say
- situations runtime: a target whose ids apply is ids whatever the Situations settings say
- situations runtime: a hostile NPC follows the NPCs setting, a hostile player the Players setting
- situations runtime: both settings at their default draw every aura on a hostile NPC and player
- situations runtime: player and pet debuffs follow the Players setting, never the NPCs one
- situations runtime: an unknowable player-ness picks the stricter of the two settings
- situations runtime: a stored value outside the two modes reads as every, the template default
- situations runtime: Build sends the every view's values on a hostile NPC
- situations runtime: a target swap from an NPC to a player with different settings moves the view
- situations runtime: switching blizzard <-> every sends candidate filters only where they differ
- situations runtime: a Situations write switches the live engine at once, in combat, with no apply held
- situations runtime: a Situations write moves only the container it names
- situations runtime: the stand-up re-resolves a player or pet debuff container's view, apply held
- situations runtime: a Situations write on a container on the ids view moves nothing
- situations runtime: the [Filter] line names the view and the situation
- situations runtime: player debuffs' [Filter] line names your own and your pet's debuffs

### test_container_zones.lua (8)

- zones: a locked container is hidden in each unticked kind of place and shown in the others
- zones: a type with no checkbox, no type and an unreadable answer are all allowed
- zones: unlocked or in test mode, a container shows in an unticked place, so it can be found
- zones: the zone gate sits beside General visibility, both must allow
- zones: a place change under lockdown disables the engine and never hides the anchor
- zones: ZONE_CHANGED_NEW_AREA and PLAYER_ENTERING_WORLD each re-run the visibility pass
- zones: the first visibility pass after a /reload inside an unticked place already hides it
- zones: a follower of a zone-hidden parent re-seams as it does for a visibility-hidden one

### test_container_unitfilter.lua (14)

- unit type: a locked target container shows only on a unit matching both choices
- unit type: no unit, and an unknowable answer, allow
- unit type: a hand-edited choice the rows do not offer allows
- unit type: unlocked or in test mode, a container shows on a unit it is set against
- unit type: the gate sits beside General visibility and the zone rule, all must allow
- unit type: player and pet containers ignore it
- unit type: the focus container follows the focus, not the target
- unit type: a target swap re-evaluates it in combat, through SetEnabled, never the anchor
- unit type: a focus swap re-evaluates focus containers
- unit type: UNIT_FACTION and UNIT_FLAGS on the target, the focus and the player re-evaluate it
- unit type: an event that does not move a container's answer runs no visibility pass for it
- unit type: a full visibility pass between events keeps the moved-answer check true
- unit type: the unit events stay on the view frames, nothing new is registered
- unit type: a Unit type write takes effect at once, in combat too

### test_container_visibility.lua (6)

- container visibility: the template holds Always, and one row offers the three choices
- container visibility: it and General visibility must both allow, in and out of combat
- container visibility: combat starting and ending hides and shows it, under lockdown
- container visibility: unlocked or in test mode, a container it hides still shows
- container visibility: an older profile loads as Always, and Copy, Duplicate and Defaults carry it
- container visibility: the diagnostic report names it

### test_container_twins.lua (32)

- twins: a text container with the glow on builds C.TEXT_GLOW_TWINS twins beside its main, none while off
- twins: a bars or icons container with a true glow leaf builds no twin and writes no main level
- twins: each twin is anchored, sized and leveled before its first group, its unit last
- twins: a twin that cannot be made ends the build, so no live twin is out of reach
- twins: each twin takes the main's flow and groups, only the button init differing
- twins: a glowing container with weapon enchants gives each twin the slots, kept apart from the main's
- twins: holder k sits at thickness x d_k + (X, Y) from the anchor, twin k at the main's own point on it
- twins: the main's level is written before its first group, max(anchor + 1, 4), and only with the glow on
- twins: a refused main level write falls back to the main's level as read
- twins: holder k is leveled before twin k is made, twin k at E - 3 and holder k at E - 4
- twins: a filter change sends every twin the main's own calls, in place
- twins: a sort, cap or layout change reaches every twin as it reaches the main
- twins: an enchant sort-direction change reaches every twin, not the main alone
- twins: a unit change reaches every twin, its own engine kept
- twins: a view switch sends every twin the main's setters, and a twin's refusal keeps the view stale
- twins: a unit refresh tells every twin to re-read its unit
- twins: every hide path disables the twins with the main, and the show path enables them
- twins: the Unit type gate disables the twins with the main on a unit it is set against
- twins: a flip turns every twin off and on after the main, and ResetEnchants flips them too
- twins: a park disables every twin
- twins: a delete retires the twins apart from the main, disabled and hidden
- twins: the glow toggle rebuilds, retiring the twins and keeping the holders for the next build
- twins: a thickness, X or Y change re-points the holders and builds nothing
- twins: a frame level change re-levels every holder from the main's current level and writes no engine
- twins: a color or intensity change re-dresses each twin's buttons in place as that twin
- twins: a color change re-dresses each twin's enchant frames in place as that twin
- twins: a glow toggle in combat or while auras are secret waits for the flush
- twins: the structure key carries the glow, so a toggle rebuilds and nothing else of the glow does
- twins: a twin's buttons take no mouse, no click and no cancel
- twins: the hang frame and the mouse blocker are the main's, never a twin
- twins: Diagnostics' frame, shown and button counts read the main, never a twin
- twins: the empty watch reads the main's pool only

### test_containermanager.lua (42)

- manager: Create appends a container, names it uniquely and announces it
- manager: two containers with one name become 'X' and 'X (2)'
- manager: deleting a container sends the ones attached to it back to the screen
- manager: Rename trims, refuses an empty name and keeps names unique
- manager: names that differ only in case are not unique
- manager: UniqueName keeps counting past (999), never answering a taken name
- manager: Duplicate copies every setting under a new id and name, offset on screen
- manager: CopyFrom copies the chosen section, never the name or the position
- manager: CopyFrom and ResetPositions write through the seam, send no CONTAINERS_CHANGED, and report a rejected write
- manager: CopyFrom is all or nothing — a corrupt later section stores and announces nothing
- manager: many apply requests in one frame schedule one pass
- manager: an apply under combat lockdown waits, says so once, and runs after combat
- manager: /am lock and a rename under lockdown print no deferral notice
- manager: a master visibility row hides containers at once, with no apply pass
- manager: a profile-wide dispel color or spell-list write re-applies every container (G-2, G-3)
- manager: disabling a container in combat hides it at once, with no apply and no deferral notice
- manager: a deferral out of combat while auras are secret names the restriction, and combat inside it adds no line
- manager: the regen edge never escalates the notice; a later held request does
- manager: a Blizzard-frame toggle in combat says it waits, once, and applies after combat
- manager: a container deleted under lockdown is parked — disabled, nothing hidden — and destroyed after combat
- manager: a parked id that comes back before combat ends reuses its instance and draws again
- manager: a profile switch under lockdown parks departing containers and tears them down after combat
- manager: a profile reset under lockdown parks departing containers and tears them down after combat
- manager: a profile reset in combat keeps a reused id parked until the deferred apply rebuilds it
- manager: a profile switch in combat keeps a reused id parked until the deferred apply rebuilds it
- manager: a profile copy in combat keeps a reused id parked until the deferred apply rebuilds it
- manager: a parked id revived by a profile change in combat stays parked until the deferred apply
- manager: an id a later Create reuses after a profile reset while auras are secret stays parked until the deferred apply
- manager: an id that returns out of combat revives its destroyed instance
- manager: an id a profile reset hands out again out of combat revives its destroyed instance
- manager: creating or duplicating a container in combat is refused and creates nothing
- manager: ResetPositions puts every container back on the screen, staggered
- manager: a target swap under lockdown leaves the class color silently stale and re-applies after combat
- manager: a stale class and a held change of the player's re-apply the container once after the hold
- manager: a target swap out of combat re-applies only class-colored containers of that unit
- manager: an out-of-combat swap to a same-class target, or NPC to NPC, queues no apply
- manager: a class-changing swap queued just before combat applies after it, with no deferral notice
- manager: timed spells learned just before combat apply after it, with no deferral notice
- manager: /am forgettimed in combat is the player's change, so it says it waits
- manager: a player's change held beside the addon's own request is announced once
- manager: a reload in combat builds silently and applies once combat ends
- manager: a reload while auras are secret (mid-key, out of combat) still builds at login

### test_containermanager_queue.lua (13)

- manager: a request for one container applies only that one
- manager: a flushed queue is empty, and a later request schedules a pass of its own
- manager: a held request keeps exactly its container through the hold
- manager: a flush with nothing queued traces no deferral, even under lockdown
- manager: a container row re-applies its own container; an addon-wide row re-applies every one
- manager: a new container is named and staggered by its id; a given position is kept
- manager: UniqueName skips every taken suffix, and a blank name becomes Container
- manager: deleting a container leaves every other attachment and the selection alone
- manager: a duplicate of an attached container keeps its position; an unknown id is refused
- manager: a rebuilt engine re-anchors every container attached to it
- manager: a client without the aura engine is told once, at startup
- apply: an error in one container's Apply does not stop the others or replaceAttached
- apply: with no client error handler the pass finishes, then the first error is raised

### test_containermanager_slices.lua (5)

- apply slices: an all-container pass applies APPLY_SLICE containers a frame, in registry order
- apply slices: the structure key's corner agrees with FlowSettings and allocates nothing
- apply slices: the startup build is whole
- apply slices: combat between slices holds the rest, and combat's end goes on
- apply slices: a request for one container during a sliced pass is kept

### test_compat.lua (35)

- compat: the aura engine counts as present only with its sort enum and CreateFrame
- compat: EnsureAuraContainer loads Blizzard_AuraContainer only when it is not loaded yet
- compat: a LoadAddOn that raises, or no C_AddOns at all, still answers from the enums
- compat: AurasAreSecret answers a strict boolean, and false when the client cannot say
- compat: every sort key reaches a distinct member of the engine's sort enum
- compat: sort direction reads the engine enum, else 1 for reverse and 0 for normal
- compat: enchant slots read the engine enum by member, with the client's numbering as fallback
- compat: the enchant sort and placement read their enums, else 1
- compat: flow axis and direction use AnchorUtil's enums, else pass the name through
- compat: the status-bar and dispel-style enums answer nil on a client without them
- compat: no duration formatter without C_StringUtil, or when creation fails
- compat: a detailed formatter shows two units with a carry, a short one a single unit
- compat: every time format rounds a fractional second up, as the cooldown countdown does (I-2)
- compat: the Blizzard format copies the engine's default formatter, rounding up (I-2)
- compat: without the curve API, or with a curve that refuses a point, the Blizzard format tops out at days
- compat: the expiring text color is a step curve from the expiring color to the normal one at the threshold
- compat: no curve API, or a curve that refuses a point, gives no text color
- compat: a duration property reads the engine enum by member, and nil without it
- compat: a rule formatter is built with its breakpoints, and nil without the API or when refused
- compat: a duration binding writes nothing for a timeless or expired aura, and refreshes only when asked
- compat: the blink curve alternates the running-out color's alpha every quarter second, then the normal color
- compat: spell info comes from C_Spell, and the pre-11.0 global only when C_Spell is absent
- compat: spell info answers name then icon on a hit, and exactly one nil on a C_Spell miss
- compat: with LibKa0s a spell info hit is the major's six values, and a legacy miss one nil
- compat: without LibKa0s spell info is the major's absent answer, one nil
- compat: a dispel border color goes through AuraUtil, as the engine's PreserveAsset style paints it (DB-1)
- compat: without AuraUtil a dispel border color is DebuffTypeColor's, and nothing without either
- compat: IdsApply mirrors Blizzard's predicate for buffs and debuffs
- compat: IdsApply is false whenever the answer is not knowable
- compat: IsPlayerUnit answers UnitIsPlayer as a strict boolean
- compat: IsPlayerUnit is nil whenever the answer is not knowable
- compat: InstanceType answers IsInInstance's second value
- compat: InstanceType is nil whenever the answer is not knowable
- compat: UnitReactionKind bands UnitReaction(unit, "player") into friendly, neutral and hostile
- compat: UnitReactionKind is nil whenever the answer is not knowable

### test_clients.lua (9)

- clients: ClientKey names the kit profile's client
- clients: IsForever and IsRetail answer the kit profile's client, exactly one true
- clients: ForClient serves a Retail-only declaration on retail only, and nil on both
- clients: without LibKa0s the stand-in answers Retail on either profile
- clients: the default skin is the client's, WoW Forever on forever and Ka0s Default on retail
- clients: a fresh profile wears the default skin, from the Ka0s source
- clients: before the profile store exists the read answers the client's default skin
- clients: without LibKa0s the default skin stays Ka0s Default
- clients: without LibKa0s either client gets Retail's seed lists and Retail's cast table

### test_categories_clients.lua (12)

- categories clients: retail categories unchanged, the same keys in the same order with the same ids
- categories clients: forever seeds picked, every spells category's ids are the client's own list
- categories clients: the Forever data covers every shipped spells category exactly once
- categories clients: the Retail seed file covers every shipped spells category once, aura type matching
- categories clients: hardCC holds every Polymorph rank on forever
- categories clients: no Retail-only class key on forever
- categories clients: empty forever category absent everywhere on forever, present on retail
- categories clients: a gated key leaves no ghost in the Player cooldowns starter
- categories clients: a gated key in a stored profile is inert
- categories clients: CastToAura selects per client
- categories clients: only the running client's seed tables stay reachable after load
- categories clients: user categories still materialize on forever

### test_secrets.lua (6)

- secrets: without the client's secrets system nothing is secret and every value is readable
- secrets: issecretvalue alone decides access when canaccessvalue is absent, as a strict boolean
- secrets: canaccessvalue, when the client has it, overrides the secret test
- secrets: the guard trio answers the pinned matrix, one strict boolean each
- secrets: with LibKa0s present the three guards ARE LibKa0s-Compat-1.0's
- secrets: without LibKa0s the host's guard bodies answer the same pinned matrix

### test_bus.lua (8)

- bus: every message name carries this addon's prefix and no two share one
- bus: the catalog is exactly these four keys and wire names
- bus: a key the catalog never declared raises, for a publisher as well as a subscriber
- bus: without LibKa0s the catalog is the same four pairs, as a plain table
- bus: two receivers on their own targets both hear one message, with its payload
- bus: CONTAINERS_CHANGED goes out once per registry act, and never for a refused one
- bus: world entry and each combat edge send one VISIBILITY_CHANGED; a unit swap sends none
- bus: a CONFIG_CHANGED the receiver cannot read re-applies the container it names, or every one

### test_state.lua (2)

- state: the session flags start off, are never saved, and a reload starts them clean
- state: test mode is session-only and off at login; unlocking keeps real auras drawing (B1)

### test_lifecycle.lua (19)

- lifecycle: the twelve lifecycle events are registered to their handlers, and nothing else is
- lifecycle: a focus change refreshes the focus containers, a target change the target ones
- lifecycle: UNIT_PET refreshes the pet containers only for the player's own pet
- lifecycle: entering the world runs an apply held while auras were secret
- lifecycle: combat starting runs no held apply; combat ending does
- lifecycle: a profile switch out of combat rebuilds every container for the new profile at once
- lifecycle: every profile event clears the container selection and re-renders the panel once
- lifecycle: a profile switch, copy and reset each drop unsaved settings text before anything else
- lifecycle: a copied profile is prepared before its containers are built
- lifecycle: a reset profile is seeded with the Simple preset again, numbered from 1
- lifecycle: a profile switch applies the new profile's Blizzard-frame settings
- lifecycle: the degraded latch stands up and down only on an edge
- lifecycle: one bad event name leaves the other eleven registered and is recorded
- lifecycle: one bad event name, on a client without C_EventUtils, is caught by the probe rung
- lifecycle: a rejection while logging is on is traced at the moment it happens
- lifecycle: the degraded Core stub's SafeRegisterEvent records a bad name and keeps the rest
- lifecycle: the state-changing events each leave one [Event] line while logging is on
- lifecycle: target, focus and pet swaps and ADDON_LOADED leave no [Event] line
- lifecycle: with logging off no [Event] line is written

### test_anchors.lua (51)

- anchors: a chain that would loop is detected
- anchors: a container attaches to another one, and a loop falls back to the screen
- anchors: a named frame that does not exist yet waits, and attaches once it does
- anchors: a frame that appears during combat is attached when combat ends
- anchors: a screen fallback and a skipped resolve are traced
- anchors: a fallback and a lockdown skip are traced once while they last, not on every pass (quiet steady state)
- anchors: a forbidden frame, or something that is not a frame, is never a target
- anchors: a forbidden frame falls back to the screen without waiting, so an add-on load never re-places it
- anchors: a drag saves the dragged container's position, rounded, whatever is selected
- anchors: a drag saves the position in one write
- picker: a frame resolves to its nearest named ancestor, skipping the screen and ourselves
- picker: a forbidden frame under the cursor ends the walk without calling its methods
- picker: it arms on release, then a left-click on a named frame picks it
- picker: combat starting mid-pick cancels it
- picker: Escape cancels
- anchors: a screen container sits at its stored point on UIParent, sized to one element
- anchors: a container attaches to its target's engine frame at the derived points, or to its anchor before it has one
- anchors: a container never attaches to itself or to one that does not exist
- anchors: a frame target takes the stored attach point, relative point and offsets
- anchors: a frame that refuses the anchor falls back to the screen, cleanly re-placed
- anchors: an empty frame name is a screen fallback that waits on nothing
- anchors: a waiting container set back to the screen stops waiting
- anchors: a waiting container deleted before its frame appears is dropped from the wait
- anchors: an add-on loading re-places only the containers still waiting
- anchors: a loop among other containers is refused, and the walk still ends
- anchors: a chain that ends at a screen container is no loop; one that returns to the start is
- anchors: a real, unforbidden frame resolves, even one without IsForbidden; a name that is not a string never does
- anchors: a drag with no relative point stores the point for both, and each offset to one decimal
- anchors: an anchor that reads back no point writes nothing
- anchors: derived points continue a vertical/right/down parent
- anchors: derived points continue a vertical/left/down parent
- anchors: derived points continue a vertical/right/up parent
- anchors: derived points continue a vertical/left/up parent
- anchors: derived points continue a horizontal/right/down parent
- anchors: derived points continue a horizontal/right/up parent
- anchors: derived points continue a horizontal/left/down parent
- anchors: derived points continue a horizontal/left/up parent
- anchors: derived points do not depend on the parent's fill axis
- anchors: a container attached to an icon row stacks below it, on the side its rows start from
- anchors: an attached container flows as its parent does, and its own flow stays stored
- anchors: a chain inherits its root's flow; a broken or looping chain stops where it breaks
- anchors: a container attached to another takes derived points from the parent's flow
- anchors: a frame-attached container keeps its stored points
- anchors: the engine's flow, the placeholders and the handle all read the inherited flow
- anchors: detaching a container restores its own stored flow at the next apply
- anchors: a write that moves a container's flow re-applies every container following it
- anchors: a parent's growth flip rebuilds its follower's engine, pinned at the derived corner, and re-anchors it to the parent's new engine
- anchors: while its parent previews, an attached container hangs from the parent's preview extent, not its engine (L-4)
- anchors: ending test mode re-anchors an attached container off the extent, and starting it back to the extent (L-4)
- anchors: under lockdown ending test mode leaves an attached container where it is; the pass after combat moves it (L-4)
- handle: an attached container's strip sits above every placeholder of the container it is attached to (L-4)

### test_anchors_handle.lua (29)

- handle: a dark strip with a 1px gold edge, a gold label and the catalog help mark
- handle: under a secret anchor size it builds, resizes and draws its edge without arithmetic
- handle: above the anchor when auras grow down, below when up, edge-aligned where they start
- handle: at least as wide as its container's element, and as its label with room for the help mark
- handle: while shown the anchor's clamp rect takes it in; hidden, or in combat, the rect is left alone
- handle: under lockdown a changed layout does not re-place the handle; the next pass after it does
- handle: a handle first shown under lockdown is placed once; the anchor's clamp still waits
- handle: a visibility pass that changes nothing re-sets no clamp insets
- handle: the help mark carries the tooltip and right-click opens the settings on this container
- handle: where neither the strip's rect nor the tooltip reads, the tooltip is owned by UIParent at ANCHOR_NONE once per show, never at the cursor, never by the strip or the mark
- handle: a left-drag that starts on the help mark moves the container as one on the strip does
- handle: with no media catalog the help mark falls back to Blizzard's information icon
- handle: with LibKa0s absent a container has no handle at all, and every pass over it is a no-op
- handle: the strip names its container, and a container whose settings are gone hides it
- handle: an attached container's tooltip says where its offsets are set; a screen one does not
- handle: a container-attached tooltip whose parent is gone tells how to drop it, as a screen one's does (#22)
- handle: a container set to a named frame with no name yet says it cannot be dragged, not how to drop it
- handle: a frame-attached container, or one in combat, does not move on a drag, and a stray drag stop stores nothing
- handle: the strip sits fifty levels above its anchor, over the container's elements
- handle: a left click on the strip opens nothing; a right click opens this container's settings
- handle: the width comes from a detached measuring string, never the label, which may sit on secret geometry (E)
- handle: a measured width that reads secret falls back to the element's width, never raising (E)
- handle: an anchor whose frame level reads secret places the strip from the stored level (E)
- handle: an attached container's strip falls back to the stored level when its target's frame level reads secret (E)
- anchors: a drag whose offsets read secret saves nothing (E)
- handle: while test mode is on the label carries an orange TEST tag after the name; off, the name alone (feedback #8)
- handle: a right-click on the ? opens the Containers page with this container selected in its band (feedback #9)
- handle: under combat lockdown the right-click is refused in gray and selects nothing (feedback #9)
- handle: an attached container's name is a desaturated gray, to the screen it keeps the plain color (owner, 2026-09-26)

### test_anchors_tooltip.lua (5)

- tooltip: the strip and each of its marks show it centered above the strip, owned by UIParent with no anchor
- tooltip: a strip whose rect reads secret, or not at all, raises nothing, reads no cursor and is never anchored into the strip's tree
- tooltip: a strip whose rect reads secret shows its tooltip above its nearest readable container (LibKa0s#99, SD-AM-99)
- tooltip: BuildHandle wires all three marks, each with its own tooltip, and passes no placement
- tooltip guard: no addon file places a tooltip at the cursor or owns one at an anchor of its own

### test_anchors_seam.lua (10)

- seam: SeamOffset leaves one of the child's gaps in the direction the chain stacks
- seam: a child attached below a column leaves its own spacing, and its X/Y nudge on top
- seam: a chain growing up leaves the gap upward, so the child never overlaps its parent
- seam: a child attached below an icon row leaves its own line spacing
- seam: the gap is the child's spacing, never the parent's
- seam: a frame-attached container keeps its stored offsets and takes no gap
- seam: a container whose target cannot be used sits at its screen position, with no gap
- seam: while the parent previews, the child hangs from its extent with the same gap as locked
- seam: an attached child's strip sits before its own block, in its own column (batch 10 F1)
- seam: a screen container's strip keeps its place above or below its auras

### test_anchors_edges.lua (14)

- edges: EDGES lists the nine tokens, after then ahead then behind, and no before or center side
- edges: EdgePoints gives the design table's pair for every token and growth
- edges: EdgePoints(L, 'after-start') is exactly the old DerivedPoints for all 8 axis, growH and growV combinations
- edges: SeamOffset leaves the child's own gap across for a side, and after is unchanged (AP-2)
- edges: a side-attached child is placed at its edge's points with its gap across and the nudge on top
- edges: flipping the root's growth mirrors an Automatic child; an explicit pair stays and takes the seam of the side it now is
- edges: a side-attached follower of a follower takes no strip room; an after one does (AP-2)
- edges: the default side follows a Text container's justify; a bars child under a bars parent is after-start (E5, G3)
- edges: an attachment writes no points: a centered Text container attaches Automatic, on after-center (G2, G3)
- edges: picked points survive an attach, a retarget and a detach and re-attach
- edges: a write to either point, the mode or the container re-applies the followers and the parents (AP-4)
- anchors: FlowChangeOnAttach is nil when nothing would change or nothing is usable
- anchors: FlowChangeOnAttach names the keys that change and the followers that re-flow too
- anchors: FlowChangeOnAttach compares with the target's chain root, not the target

### test_anchors_hang.lua (11)

- hang: unlocked and not in test mode, an attached container hangs from its parent's one-element anchor, not its empty engine
- hang: a chain 3 -> 2 -> 1 unlocked: 3 hangs from 2's anchor, 2 from 1's
- hang: locking re-anchors followers onto the parent's engine, unlocking puts them back; a pass that changes nothing re-places nothing
- hang: unlocked, ending test mode moves followers from the preview extent to the parent's anchor, and starting it moves them back
- hang: under lockdown a lock leaves a follower where it is; the pass after combat moves it
- hang: three empty Text containers chained and unlocked: no two strips overlap, and each sits between its parent's block and its own
- hang: the room for a strip is the follower's own: unlocked it adds its strip's row to the seam, locked the seam alone (F2)
- hang: locked, a follower of a follower keeps its own seam: no strip shows, so none needs room
- hang: in test mode a chain leaves the same room for its strips (EO-2)
- hang: a test-mode chain locked shows no strips and keeps its own seams
- hang: HangMode reads the recorded mode, and before any visibility pass falls back on the preview

### test_emptywatch.lua (32)

- empty: a token-only group holding an aura is not empty, asked with a count of one
- empty: a token-only group with nothing to show is empty
- empty: a unit that does not exist is empty without reading an aura
- empty: a readable pool of 0 is empty without reading an aura
- empty: an include id hits and misses
- empty: spell ids are ignored where the engine holds a no-ids view, as the engine ignores them
- empty: whether ids apply is the view the engine holds (inst.view), never a re-resolve
- empty: the prediction reads the ACTIVE view's groups
- empty: a max duration drops a permanent aura and one that runs longer
- empty: dispel types include and exclude
- empty: a secret dispel type is not knowable, checked before it is compared with anything
- empty: a flag the aura data does not carry is not knowable
- empty: a read that raises, a secret field and secret auras are not knowable
- empty: weapon enchants present, absent, and permanent under Hide permanent
- empty: an enchant on a container with no aura is not empty even when its unit's auras are unknowable
- empty: unlocked and predicted empty, the follower hangs from the slot and the placeholder shows
- empty: a parent that gains an aura moves its follower onto the engine and hides its placeholder; losing it moves it back
- empty: a prediction that is not knowable hangs from the engine with the placeholder hidden
- empty: 50 UNIT_AURA events cost one pass
- empty: PLAYER_REGEN_DISABLED puts every follower on the engine before lockdown, and combat's end brings the slot back
- empty: under lockdown nothing is re-placed, whatever the prediction
- empty: an oil on the weapon arms one pass at its expiry, and the lapse brings the placeholder back
- empty: UNIT_AURA is heard only while unlocked, and a lock drops it
- empty: target and focus are heard on a second frame only while a target or focus container shows
- empty: test mode, secret auras and a stand-down each drop UNIT_AURA
- empty: the player frame filters UNIT_AURA alone; pet and inventory changes ride AceEvent
- empty: a target switch re-predicts at once, so no follower hangs from the emptied engine in between
- empty: a target switch folds a pass already due into its own, leaving no timer behind
- empty: a target swap EmptyWatch hears before OnUnitSwap predicts from the new unit's view
- empty: a hostile NPC on the every view predicts from the remainder slot
- empty: a target swap OnUnitSwap hears first still costs one pass, in the new unit's view
- empty: UNIT_FLAGS flipping the view on the same target re-predicts at once

### test_fontprimer.lua (32)

- fontprimer: the starter profile draws only in the client's own font, so nothing is primed
- fontprimer: the triples come from every text block of every container, deduplicated
- fontprimer: a font under Fonts\ is built into the client and skipped
- fontprimer: the primed triple is the one Style.ApplyFont sets, flags and fallback included
- fontprimer: a font the client refuses is not counted, listed as primed, or refreshed for
- fontprimer: one shown 1x1 frame on UIParent draws each new triple, and hides after HOLD
- fontprimer: a second PrimeAll primes nothing new, shows nothing and arms no timer
- fontprimer: a font change primes only the new triple and arms one refresh
- fontprimer: the refresh reaches only live, shown, non-previewing instances
- fontprimer: the refresh re-applies, so a name label drawn in the font is written again
- fontprimer: in test mode the refresh re-applies the previewing container, never its engine
- fontprimer: a refresh timer that fires on a stood-down addon does nothing
- fontprimer: Stop cancels both timers and hides the frame, and the primed set survives
- fontprimer: disabling the addon stops the primer, and nothing primes while stood down
- fontprimer: a login priming waits for the world, then refreshes at WORLD_REFRESH and hides at WORLD_HOLD
- fontprimer: a loading screen that outlasts WORLD_HOLD after PLAYER_ENTERING_WORLD still primes before the refresh
- fontprimer: a client that refuses LOADING_SCREEN_DISABLED times the world from PLAYER_ENTERING_WORLD
- fontprimer: a later loading screen with nothing newly primed arms nothing
- fontprimer: a font change during play keeps the short path, never the world timers
- fontprimer: Stop cancels the world timers, and ends the wait for the world
- fontprimer: a login stood down takes the short path on a stand-up in play
- fontprimer: DiagState names which refresh is armed, or that it waits for the world
- fontprimer: a settings write primes before its apply is requested
- fontprimer: a profile switch primes the new profile's fonts before it builds
- fontprimer: one Fonts debug line per PrimeAll that primed something, and none otherwise
- fontprimer: a refused font is not marked primed, and the next PrimeAll primes it on the same font string
- fontprimer: a font refused again stays on the refused set once, and every PrimeAll retries it
- fontprimer: a font refused under the loading screen is primed at its end, and the world refresh follows
- fontprimer: on a client without the loading screen's end, PLAYER_ENTERING_WORLD retries a refused font
- fontprimer: a loading screen's end with a font still refused arms nothing
- fontprimer: one Fonts debug line when the refused count moves, counts only
- fontprimer: DiagState lists the refused triples, copies only, and a primed one leaves the list

### test_enchantreset.lua (23)

- enchantreset: a live, shown enchant container is turned off and on again, in that order
- enchantreset: the flip is two SetEnabled calls on the same engine and nothing else
- enchantreset: a container with no enchant frames is not flipped
- enchantreset: a container without an engine is not flipped
- enchantreset: a parked or stale container is not flipped
- enchantreset: the parked gate holds on its own, whatever ShouldShow answers
- enchantreset: a hidden container is not flipped
- enchantreset: a previewing container is not flipped
- enchantreset: a stood-down addon flips nothing
- enchantreset: the flip runs under combat lockdown and while auras are secret
- enchantreset: CM.ResetEnchants flips every eligible container and counts them
- enchantreset: the loading screen's end arms one reset WORLD_DELAY later, and it flips then
- enchantreset: the loading-screen reset does not wait on the font primer
- enchantreset: every loading screen arms a reset, a zone change included
- enchantreset: the main-hand weapon's item data arriving arms one reset ITEM_DELAY later
- enchantreset: GET_ITEM_INFO_RECEIVED for the off-hand weapon arms the reset too
- enchantreset: item data for anything but an equipped weapon, or a failed load, arms nothing
- enchantreset: with no weapon equipped, item data arms nothing
- enchantreset: a burst of item data arms one timer and flips once
- enchantreset: an armed reset keeps the later of two deadlines
- enchantreset: a fired reset clears the debounce, so the next trigger arms again
- enchantreset: a stand-down cancels an armed reset and hears no trigger
- enchantreset: a reset writes one [Apply] line naming its count and its trigger

### test_redraw.lua (14)

- redraw: /am redraw light flips every live container, enchant slots or not, and says how many
- redraw: light is the flip alone: no rebuild, no apply, no font priming
- redraw: light leaves a hidden, parked, stale or previewing container off
- redraw: light runs under combat lockdown and while auras are secret, with no deferral notice
- redraw: /am redraw full primes the fonts, flips now, then re-dresses every container in place
- redraw: full in combat flips now and queues the re-dress with the combat notice
- redraw: full while auras are secret names the restriction instead
- redraw: the deferral notice keeps its once-per-stretch rule
- redraw: a bare /am redraw runs full when nothing holds an apply, and says so
- redraw: a bare /am redraw in combat or while secret runs light, says so, and queues nothing
- redraw: the word is read in any case, and any other word prints the usage and flips nothing
- redraw: while disabled every form refuses on one line and flips, primes and queues nothing
- redraw: while a perf capture stands the addon down, full and bare say they were skipped, light repaints none
- redraw: each run writes one [Apply] line naming the form and the count

### test_anchors_close.lua (6)

- close: the X holds the strip's corner, right of the gear and the ?, the catalog close glyph at the help mark's size
- close: with no media catalog the X falls back to the library's Blizzard stop button
- close: a left click disables THIS container through the write seam and says how to bring it back
- close: a right click on the X opens the settings like the strip and the ?, and disables nothing
- close: in combat the X still disables the container, raising nothing and moving no anchor
- close: the X's tooltip names the container (following a rename) and says how to turn it back on

### test_anchors_settings.lua (5)

- settings mark: it sits immediately left of the X, the catalog settings art at the close mark's size
- settings mark: a left click opens the Containers page on THIS container, as a right click on the strip does
- settings mark: a right click opens the settings too, like the strip, the ? and the X
- settings mark: its tooltip names the container (following a rename) and says what the click opens
- settings mark: the strip passes no onRightClick, so its right click is the gear's own action

### test_anchors_label.lua (23)

- label: the template carries label = { show = false, justifyH = AUTO, x = 0, y = 0, font = gold Ka0s Prototype 12 From skin }
- label: a stored container without a label gains the whole block, and a stored one survives the backfill
- label: off by default, no label frame is ever built
- label: on and locked, the name shows in a plain, mouse-less frame; turned off it hides
- label: unlocked, the label AND the strip both show, the strip moved out past the label (D6)
- label: the strip's clamp reaches over the label too while both show
- label: test mode shows it, locked or not; visibility never, disabled and the stand-down hide it
- label: Park and Destroy hide it
- label: a visibility pass under lockdown moves a placed label not at all; a never-placed one is placed once
- label: growing right and down it sits where the strip does, plus its X/Y, text justified LEFT
- label: growing left and down it sits where the strip does, plus its X/Y, text justified RIGHT
- label: growing right and up it sits where the strip does, plus its X/Y, text justified LEFT
- label: growing left and up it sits where the strip does, plus its X/Y, text justified RIGHT
- label justify: with no pick, Bars and Text center the name on its host, whatever the growth
- label justify: a pick wins over the style default, Left and Right inset 4, Center none
- label justify: an icons pick holds when the growth flips; AUTO goes back to the style default
- label justify: LabelJustify answers the style default for nil, AUTO and an unknown stored value
- label: a container attached to another puts its label on its own block's before side, like a root's; the strip moves out past it
- label: a follower's follower makes room for its own strip, not for its parent's label and strip
- label: a rename lands on the label at once, also under lockdown, with no apply queued
- label: Copy settings copies the label section and not the name; Everything includes it
- label: its class color makes a tracked container re-apply on a unit swap, only while the label shows
- label: ApplyFont paints an explicit class, falls back to the swatch for none, and keeps its three-argument path

### test_anchors_strip.lua (7)

- strip: a behind follower's strip sits before it, lined up with the edge that faces its parent, so it runs away from it
- strip: a behind follower's before strip clamps centered over its own block
- strip: an icons label mirrors only for a behind follower, whose strip lines up with the edge facing its parent
- strip: no join dot is built for a container joined to another, unlocked or in test mode
- strip: the tooltip of a container joined to another names the parent's point and the parent
- strip: in test mode the outline encloses the whole placeholder block only while unlocked; locked, none
- strip: the test-mode outline moves no follower: the seam is the same locked and in test mode (SS-3)

### test_anchors_teststrip.lua (10)

- test strip: a locked test mode docks the library's amber strip on each root's placeholder block
- test strip: test mode off hides it, and a container never previewed builds none
- test strip: growing down, an after follower carries none and the chain's root carries it
- test strip: growing up, the chain's root carries it below the block and an after follower carries none
- test strip: it stacks beyond the drag strip unlocked and beyond the name label locked
- test strip: a pass that moves nothing re-places it and docks nothing
- test strip: the drop of a drag places it again, and a parked container hides it
- test strip: a block whose edges read secret still carries its strip, unflipped, as wide as its block
- test strip: with LibKa0s absent, test mode marks each previewing root with a TEST badge, gone when it ends
- test strip: with the library present no badge is built, the strip is the marker

### test_anchors_place.lua (13)

- place: a capped strip covers its bar exactly, one gap above it growing down
- place: a shown name label pushes the strip out one row: strip, label, block
- place: growing up, the capped strip sits one gap under the block
- place: growing left, the capped strip still covers its bar from the start corner
- place: BuildHandle hands the library a place spec, extent and grow, with no onDrop and no snap
- place: a strip wider than its element is centered on it, half its overhang past each end
- place: in test mode the test strip takes the hidden drag strip's slot locked, and stacks beyond it unlocked
- place: a stack that would leave the screen's top flips under the block, and the clamp follows it
- place: a drop places the strip again through the library and re-clamps the anchor
- place: on a secret anchor the drag strip spans its bar through place.width
- place: on a secret anchor the test strip is drawn as wide as its block, never at zero
- place: the strip extent carries no GetWidth override, so it answers the engine's read
- place: on a secret anchor a one-icon container's test strip matches its overhanging drag strip

### test_anchors_column.lua (21)

- column: an after follower's strip sits before its own block, like a root's, mirrored by the growth
- column: a follower's strip stays before it whatever other followers hold its sides
- column: unlocked with the label on, a follower reads strip, label, block before its own block
- column: locked with the label on, a follower's label sits on its block's before side, not beside the column
- column: a label is justified inside its own block per LJ-1, with no mirror for an after follower
- column: an after follower sits past its parent by its own strip's room while unlocked, and by the seam alone locked
- column: the label's row counts locked and unlocked, the strip's only while it shows
- column: growing up, the chain spreads upward, the furniture below each block
- column: the X/Y nudge adds on top of the spread seam
- column: a lock or unlock re-places a follower through its own visibility pass, and a repeat pass re-places nothing
- column: under lockdown the seam waits; the first pass after combat catches up
- column: RefreshSeam allocates nothing when the seam already fits
- column: test mode, unlocked, spreads the chain the same way and hangs from the preview block
- column: the owner's Text chain reads strip, block, strip, block, strip, block in one column
- column: an ahead follower is pushed along the growth past its parent's strip and label while that strip runs over it
- column: an ahead follower clears its parent's label row, locked or not, since a long name runs on over its column
- column: an ahead follower stays level when its parent's strip fits its own block, and growing up it is pushed upward
- column: a behind follower keeps its strip before it, lined up with the edge facing its parent, and is never pushed
- column: a follower of a side follower spreads by its own strip, as any after follower does
- column: an ahead follower of an Icons row of a set count sits level beside the whole row, the row's strip spanning it
- column: an Icons row with no set count still hands its ahead follower its live far edge

### test_anchors_points.lua (18)

- points: a bars or icons child under a bars or icons parent defaults to after-start, under every growth
- points: an icons or bars child under a Text parent justified CENTER is centered; LEFT or RIGHT is not
- points: a Text child lines up with its own justify, whatever the parent, and flips with growH
- points: the default follows the chain root's growth, not the child's own stored growth
- points: an explicit pair is used as stored, and does not mirror when the growth flips
- points: one explicit point keeps the other automatic, as the matching half of the default pair
- points: a stored point that is not one of the nine reads as Automatic
- points: a stored attach.edge is not read outside the migration
- points: AttachEdge classifies the pair in effect as one of the nine tokens, or nil when free
- points: a classified explicit pair is placed exactly as batch 10 places its token
- points: behind is no longer refused: a child several auras wide sits on its behind pair
- points: a free pair is placed at X/Y alone: no seam, no spread, no push
- points: an after pair spreads by the child's furniture while unlocked; the free pair beside it does not
- points: a before-side pair clears its parent's strip and label while each shows, in the parent's scale
- points: a parent's strip shown or hidden re-places its followers, though its hang mode and side room stay
- points: a free follower's strip and label sit on its own before side, lined up with H0
- points: a write to either point, a style or a text justify re-applies the followers
- points: AttachPoints and AttachEdge allocate nothing

### test_anchors_steady.lua (8)

- steady: the owner's centered chain growing up lands on the same x with its parent's engine empty as populated
- steady: an end join (right) holds too, and growth left mirrors both
- steady: hanging from the parent's one-element anchor (slot) or its preview gives the same place
- steady: a parent one row across (icons filling a row) is steady on y for a side join centered
- steady: a side join holds steady on y under every growth direction, the engine lead included
- steady: a parent more than one element across is not rewritten on that axis
- steady: parent and child at different scales convert the offset to the child's scale
- steady: start-aligned pairs are placed as before, along the chain and across it

### test_anchors_collapse.lua (9)

- collapse: the owner's chain growing up, three empty links, #19 lands level with #22's start
- collapse: #22 holding n auras puts #19 at #22's start + n bars, exactly
- collapse: every link populated lands where it always has, one block past its parent
- collapse: growing down mirrors it, and growing left too
- collapse: an engine that held auras and emptied adds nothing either, with no re-place
- collapse: the across-axis landing (batch 11 T9) is unchanged, empty or populated
- collapse: a join hung from the slot or the preview is not given the engine's unit
- collapse: Build pins the engine one unit behind its anchor's start corner and pads the start sides
- collapse: a live update re-sends the same start padding (no rebuild)

### test_anchors_width.lua (11)

- width: a long name on a wide Bars container gives a strip exactly as wide as its bar, the name shortened with ...
- width: in test mode the name is shortened, never the TEST tag, which stays after it
- width: a name that fits is drawn whole, the strip still the bar's width
- width: the full name stays the strip's tooltip title
- width: a one-icon container too narrow for the marks and a readable label keeps its natural width
- width: the label is worked out once per name and width, not on every pass
- width: the strip hands the widget an onRefit, and a skin repaint re-shortens a capped label in the new face
- width: the cached label is keyed by the strip's face as well as the name and the room
- width: the cached label is keyed by the strip's scale as well, and a scale that moves nothing else measures again
- width: a strip whose scale reads secret keeps its cache on the fallback and never raises
- width: a hidden strip's repaint re-places nothing, and an onRefit under lockdown only relabels

### test_anchors_snap.lua (31)

- snap: PointAt gives each of the nine WoW points on a rect
- snap: Nearest picks each of the twelve outside pairs, the child's point the mirror of the parent's, under two growths
- snap: Nearest picks the pair of each of the nine sides under each growth, and names its token
- snap: Nearest answers nil past the radius, and takes a pair exactly on it
- snap: a tie keeps the first target in the order given, and the first side in the A2 table's order
- snap: equal-width containers pick the middle pair centered, and the start or end pair in the outer thirds, on all four sides (A7)
- snap: a third's border goes to the middle pair, and a target one point wide answers its middle pair
- snap: a side is eligible by its gap and its span widened by the radius; a side it faces beats a corner, then the shorter line (A7, A12)
- snap: a child let go off a wide parent's top-right corner joins its right side, not its top end to end (A12)
- snap: a child let go beside a parent joins that side, though a neighbor's corner is nearer by its gap (A12)
- snap: Candidates lists every other live container in id order, with its rect and flow growth
- snap: Candidates gives id order whatever order pairs walks the instances in, so a tie keeps the lower id
- snap: a follower of the dragged container, and one further down its chain, is never a target
- snap: a disabled container, and one whose anchor is hidden, is never a target
- snap: Candidates allocates nothing on a tick, though the dragged container is the last id and never a target
- snap: the target rect is the frame a follower would hang from in its hang mode
- snap: rects are read in UIParent units
- snap: an engine whose rect reads secret falls back to the anchor; an unreadable anchor drops the target
- snap: Find reads the dragged anchor and answers the nearest in-range target
- snap: a target's rect is its strip's while that shows and reads, on each growth (A10)
- snap: a strip that is hidden or does not read falls back to the block with its name label (A8, A10)
- snap: Find measures the side on the target's strip and the dragged one's own strip (A10)
- snap: a parent's rect is its strip, each edge on a side it grows toward out to its block's far edge (A11)
- snap: a strip that overhangs its block on a side the parent grows toward keeps its own edge there (A11)
- snap: a block past the strip on the sides the parent does not grow toward leaves the strip's edges there (A11)
- snap: a parent's block is read with its guards and fallback, and one that does not read leaves the strip (A11)
- snap: the side pick measures a parent's growth sides on its block's far edges, its other sides on its strip (A11)
- snap: a picked side equal to Automatic stores nil for both points
- snap: a side other than Automatic's stores the whole absolute pair, even one sharing a point with it
- snap: folding reads Automatic for the target dropped on, not the container's current parent
- snap: the radius is 24 UIParent units and the highlight is an opaque green

### test_anchors_drag.lua (21)

- drag: a screen container and a container-attached one drag; a frame-attached one does not
- drag: no drag starts in combat, and none leaves the container marked dragging
- drag: a container-attached anchor is lifted onto UIParent where it reads, before it moves
- drag: a container-attached anchor whose rect reads secret is centered under the cursor
- drag: a screen container is not re-anchored at the start; it already hangs from UIParent
- drag: Place leaves a dragging anchor where the drag has it, and answers how it was placed
- drag: the driver runs only while a drag is live, at most every 0.03s, and is cleared at the drop
- drag: Shift held, or combat started, means no candidate this tick
- drag: the mark repaints the target strip's own edge 2px in green, never boxes its placeholder, and gives the gold back with no candidate (A6)
- drag: the repaint moves to the new target's strip, and the old one gets its gold back, as the mark moves (A6)
- drag: a target with no strip, or with its strip hidden, is boxed over its rect instead (A5, A6)
- drag: the highlight puts a dot of the parent's size on the child's join point and a 2px line between the two (A3)
- drag: a before-side pair draws the line from the target's top to the child's bottom, as a free pair (A2, A3)
- drag: the dots and the line sit on the target's strip and the dragged one's own strip, never on their placeholders (A8, A10)
- drag: a parent growing up whose strip sits below its block takes the dot on the strip's corner, not the block's, on its before side (A10, A11)
- drag: the parent's dot sits on its block's far edge on the side it grows toward (A11)
- drag: the box fallback frames the target's footprint, its name label included (A8)
- drag: the highlight hides on Shift, on combat and at the drop
- drag: a strip hidden mid-drag ends the drag at the next tick, and the container goes back where its settings put it
- drag: a container destroyed mid-drag ends its drag and stops the driver
- drag: the target strip's own gold comes back on every path the mark ends by (A6)

### test_anchors_attach.lua (22)

- drag: held within C.DETACH_RADIUS of its current pair, green on that pair; past it, red, and green again on the way back (A4)
- drag: the leeway runs from where the container rests, seam room and nudge included, never from the bare join (A4)
- drag: another pair in snap range beats the hold, and Shift suppresses only that (A4)
- drag: a pair no nearer than its current one does not take it, so a child let go where it sits holds (A4)
- drag: an equal-width child let go where it rests holds by its own pair, though its center is in the middle third; moved into another third, that pair takes it (A4, A7)
- drag: a child resting a unit under its parent, nudged within REST_SLACK, is not re-attached by the pick where it rests (A4, A7)
- drag: a child wider than its parent, moved off where it rests, is re-attached by the end pair its rest pick named (A4, A7)
- drag: a child flush under a long parent, in snap range of its own pair far from that pair's points, holds (A4, A7)
- drag: the leeway is measured on the parent's rect and the child's own strip (A4, A10, A11)
- drag: a child let go where it rests holds, though a neighbor's strip is nearer than its own pair's points are apart (A4, A10, A11)
- drag: an unreadable parent holds while the cursor has moved less than C.DETACH_RADIUS, in UIParent units (A4)
- drag: a hidden parent is measured by the cursor and drawn as the child's dot alone, never at its last rect (A4)
- drag: a parent whose block reads secret is measured by the cursor, never by its one-element fallback (A4)
- drag: a parent whose block reads secret but whose strip reads holds on its strip, two dots and a line (A4, A11; DRAG-9)
- drag: on a parent whose block reads secret, a hit on its one-element fallback never takes the current parent back (A4)
- drag: on a parent whose block reads secret but whose strip reads, a nudge inside the radius holds on the stored pair (A4, A11)
- drag: under a parent read off its strip, a child whose anchor read secret at the start holds until the cursor moves C.SNAP_RADIUS (A4, A11)
- drag: with no rest read, a neighbor in snap range takes no child until the cursor moves C.SNAP_RADIUS (A4, A11)
- drag: with no rect of its parent readable and no rest read, a neighbor takes no child until the cursor moves C.SNAP_RADIUS (A4)
- drag: beside a parent whose block reads secret but whose strip reads, a child re-pairs onto that side (A4, A11)
- drag: a drop on the right side of a parent whose block reads secret but whose strip reads re-attaches there (A4, A11)
- drag: a screen container's drag has no hold and no red (A4)

### test_anchors_mark.lua (8)

- mark: the dragged container's own strip is repainted with the target's, 2px in green (A13)
- mark: past the leeway the dragged strip turns red with its parent's, and a hold is green (A4, A13)
- mark: a Destroy of the dragged container gives its strip's gold back by itself, before the drag ends (A13)
- mark: with logging on, a drag's start and its drop each log what the snap sees, and nothing with it off
- mark: the snapshot lines, byte for byte: a target's rect, why one is none, or no rect, the drop's outcome, and no targets at all
- drag: a container whose rect reads secret is re-placed at the drag's start, parents first, and becomes a target (owner's 2026-10-03 log)
- drag: nothing is re-placed in combat, and a container that reads is never re-placed
- mark: the dragged strip's own gold comes back on every path the mark ends by (A13)

### test_anchors_drop.lua (25)

- drop: a candidate in range attaches by one whole-section write: the side's points, x and y 0, the rest kept
- drop: on the Automatic side both points store nil (Automatic), as a fresh attach on the panel does
- drop: on the parent's before side the absolute pair is stored, and it places as a free pair (A2)
- drop: container.attach written whole re-applies the new parent, the container and its followers
- drop: a written attach places the container on its new parent at once, even while applies are held
- drop: an attached container dropped in combat goes back on its parent when combat ends, applies held or not
- drop: a chain that flows differently asks with the attach popup, writes nothing and re-places the container
- drop: accepting the drop's popup writes the section; canceling it leaves everything as it was
- drop: accepting the drop's popup after its target was deleted writes nothing and says why
- drop: re-attaching onto the chain it already follows asks nothing, however its own flow differs
- drop: moving along its own chain asks nothing and says nothing in chat, though the target changes
- drop: an attached container dropped with no candidate detaches: position, then mode screen with x and y 0
- drop: Shift held at the drop places without attaching: a screen one moves, an attached one detaches
- drop: let go within the leeway, an attached container snaps back onto its parent and writes nothing
- drop: let go past the leeway, an attached container detaches where it was let go
- drop: released where it rests, a container its settings put past the radius snaps back and writes nothing
- drop: the release is classified again, never taken from the last tick
- drop: Shift within the leeway still snaps back; another pair in range attaches without Shift
- drop: an attached container whose parent has no live instance detaches, with no leeway to hold it
- drop: with its parent unreadable, a release before the cursor travels C.DETACH_RADIUS snaps back
- drop: a one-row parent reading secret, released where it rests, snaps back and keeps its nudge
- drop: an attached container whose drop position reads secret is not detached; it goes back to its parent
- drop: combat started mid-drag attaches nothing; an attached one writes nothing and waits to be re-placed
- drop: every outcome writes one [Anchor] line
- drop: a container dragged off its parent and straight back onto it re-attaches there (the owner's 2026-10-03 report)

### test_texttemplate.lua (26)

- template: an unknown token is refused, naming it and every known token (rule 1)
- template: a lone $ with no closing $ is literal text (rule 1)
- template: a token used twice is refused (rule 2)
- template: a token between two duration tokens is refused, naming it (rule 3)
- template: nested and unmatched brackets are refused (rule 4)
- template: a [ ] group holds exactly one of stacks, dispel type or the duration run (rule 4)
- template: a bracket around the duration run must hold all of it (rule 5)
- template: { and } are refused inside the duration run and its bracket, allowed elsewhere (rule 6)
- template: an empty template, or one with no token, is refused (rule 7)
- template: longer than 200 characters is refused (rule 8)
- template: the first broken rule is the one reported
- template: [[, ]] and $$ write a literal [, ] and $
- template: an odd run of [ opens with its first, an even run is all escapes (]] ]  mirror)
- template: tokens are case-insensitive
- template: the default template folds its bracket text into the stacks and duration pieces
- template: the name alone is one piece, and single
- template: a duration run keeps its inner text in the format, one component per token
- template: a bracketed duration run carries the bracket text in its format
- template: a % in a stacks bracket is doubled in the rule format and kept in pre/post
- template: a dispel type keeps its bracket text as pre and post
- template: adjacent literals merge into one piece, and none is empty
- template: compiled results are memoized per template string
- template: Validate answers true, or false and the refusal
- template: ForDraw draws a refused stored template as the default one, and says it fell back
- template: every built-in compiles, and each aura type's list is the pinned one
- template: a stored template matches a built-in by its text and its justify rule, else none

### test_style.lua (38)

- style: an element's size comes from its style's settings
- style: a stored-nil leaf falls back to the template's own value
- style: a bar's fill and background take their texture, color and opacity from settings
- style: the background opacity multiplies onto the background texture
- preview: a column of bars grows down from the top left
- preview: rows of icons growing left and up wrap after perLine
- style: a restyle clears the additive bindings before adding them again
- style: a bar binds the engine's timer bar, icon, name, time and stacks
- style: an icon binds the cooldown and the dispel border
- style: right-click cancel is offered only on your own buffs, and never click-through
- style: a preview element is dressed but never bound to the engine
- style: a class color keeps the stored alpha; off, the stored swatch is used
- style: a target container's class color is the target's, snapshotted at apply
- style: a tracked unit whose class lookup raises paints the swatch, and nothing raises
- style: a dress that raises still clears its class color, and the error reaches the caller
- style: a dress that raises hands the error handler the failing styler's stack
- style: a dress that raises a non-string value hands that value on unchanged
- style: buttons of one look share one formatter and curve; a new color builds a new curve
- style: the Solid border is registered with the media library as the flat white texture
- style: a media key resolves through the media library; an unknown, empty, odd or broken one draws the fallback
- style: a font the client refuses falls back to the built-in font at the same size and flags
- style: each outline setting reaches the font as the client's flag string
- style: a font shadow is a one-pixel black drop when on, and no offset when off
- style: a text's corner, offsets and justification come from its block, the template filling what is missing
- style: a text given a box is as wide as the box less its offset, so its justification has room to show
- style: a missing text block leaves its font string untouched
- style: a text's color is its own swatch, or the dress's class when its companion is on
- style: a missing color paints opaque white rather than raising
- style: a border is hidden when off, styled None, or without a positive size
- style: a frame dressed as a bar, then as an icon, builds icon regions and hides the bar's
- style: hiding the other style's regions never hides the element itself
- style: a text element takes its size from its own block, and a missing leaf from the template
- style: a text container's class color is looked for in its text block, the font included
- style: a duration run's text format has its format string and one component per token, built once
- style: a duration run binds its format and binding, recolored only when asked, blinking only when asked
- style: a placeholder's seconds are written by the format's formatter, else as whole seconds
- style: a client that refuses the percent rule's step gets the plain "%d" rule, never none (feedback #5)
- style: no format Aura Master itself authors carries a leading or trailing space (feedback #5)

### test_style_borders.lua (23)

- style: a Solid border is four strips between the frame's corners, never a backdrop (B2-3)
- style: a tint edge lays the Solid border's four strips, white, untinted and hidden, for the engine to show (DB-1)
- style: a Solid border takes the class color through its companion (B2-3)
- style: a Solid border under a secret size draws and never raises (B2-3)
- style: another style draws a backdrop on a frame of its own, with its edge, size and color (B2-3)
- style: another style applies its backdrop once per edge and size, and again when either moves (B2-3)
- style: another style under a secret size keeps its last backdrop and only recolors (B2-3)
- style: a backdrop frame first made under a secret size applies nothing until its size reads plain (B2-3)
- style: a Solid border moved to another style under a secret size keeps its strips, never drawing nothing
- style: switching between Solid and another style hides the other drawing (B2-3)
- style: another style on a client without the backdrop mixin draws nothing and never raises
- style: a binding the client lacks is skipped, and one it refuses costs that binding alone
- style: a class color is looked for only in the active style's block, text blocks included
- style: a dispel color map holds a color per stored type, and nothing for a leaf that is not a color
- style: a dispel color map's None entry is the surface's own color, and every entry opaque (feedback #7, item 4)
- style: tooltips and click-through decide whether a button takes the mouse at all
- style: right-click cancel reaches the player's buffs and their enchant slots, never the player's debuffs, and never when turned off
- style: the tooltip anchor and in-combat hiding come from settings, the template filling a missing anchor
- style: the time text gets the engine's formatter for its format, and the expiring color at its threshold
- style: a placeholder's time text is what its format's formatter writes, the one the engine is handed (B-5)
- style: a placeholder running out takes the running-out color, as the engine's curve paints a live one (B-5)
- style: at the default threshold one placeholder is running out, so turning the color on shows (B-5)
- style: a style leaf left nil draws the template's value, never a literal of its own

### test_castaura.lua (7)

- castaura: an id the table has never heard of is stored exactly as typed
- castaura: a trigger-derived id is rewritten to its aura, and the player is told
- castaura: a name-derived id is NOT rewritten — the candidates are offered
- castaura: a stored entry that can never match carries a note
- castaura: an absent or empty table says nothing about any id
- castaura: the help lines come with a severity — red for never-matches, the caller's for its own line
- castaura: a non-number is not resolved

### test_timedspells.lua (22)

- timed: nothing is needed until a container shows only timeless auras
- timed: it hears UNIT_AURA only while needed and readable
- timedspells: UNIT_AURA is registered for player and pet only, on the module's own frame
- timedspells: disable unregisters the unit frame and enable reuses it
- timed: UNIT_AURA for another unit schedules nothing
- timed: combat drops UNIT_AURA and its end restores it with a scan
- timed: a scan queued before combat is dropped in combat, and the gate reopening scans again
- timed: secret auras out of combat keep UNIT_AURA unregistered until the restriction lifts
- timed: learning a spell is announced on the bus to every receiver, and the manager re-applies
- timed: a readable scan learns every timed buff once, and skips permanent ones
- timed: while auras are secret nothing is read
- timed: what was learned reaches the filter as excluded ids, and Forget clears it
- timed: Forget traces what it cleared
- timed: the pet's timed buffs are learned too
- timed: an aura read that raises ends that unit's scan, not the other unit's
- timed: a secret spell id or a secret duration is never learned
- timed: a burst of the player's aura changes queues one scan
- timed: Forget is announced as the player's own change, and the next readable scan learns again
- timed: a scan tick the gate drops is never bracketed; one that reads is, once
- timed: a disabled container, or one showing debuffs, needs no scan
- timed: a client without the aura API learns nothing and raises nothing
- timed: a client that refuses UNIT_AURA leaves TimedSpells not listening, and the rest loads

### test_style_bars.lua (64)

- bars: the element takes its configured size, and a left icon is a square of the bar's height
- bars: a right icon pins to the right edge and the bar stops short of it by the icon and its gap
- bars: without an icon the bar fills the whole element and the icon is hidden
- bars: the background sits under the bar area, never under the icon
- bars: the icon zoom crops the texture evenly from every side
- bars: an icon zoom below the library's crop draws at the crop, a looser one stands (R11)
- bars: draining left, the fill runs from the bar's start to the timer's edge and the spark rides its right end
- bars: draining right, the fill runs from the timer's edge to the bar's end and the spark rides its left end
- bars: the spark shows unless turned off, twice the bar's height, in its own width and color
- bars: with the timeless spark off, the live spark rides a clip frame bounded by the elapsed region
- bars: draining right, the clipped spark sits wholly on the elapsed side of the right-hand edge
- bars: with the timeless spark on, and in every preview, nothing is clipped and the spark stays centered
- bars: with the timeless spark off, the live clipped spark stays additive
- bars: the spark's blend never depends on sparkTimeless or engine
- bars: the spark art is desaturated so its hue is the player's sparkColor
- bars: the neutral additive spark leaves the player's own spark color alone
- bars: a missing timeless-spark setting reads the template's
- bars: a timeless preview aura hides its spark when the option is off; a timed one keeps it
- bars: the texts sit above the spark's clip frame, which sits above the bar
- bars: a shown icon border frames the icon's box and the art insets by its size
- bars: a right-hand icon insets from the right edge
- bars: an icon border turned off, styled None or with no icon draws nothing and insets nothing
- bars: the icon border takes the class color through its own companion, and a missing size the template's
- bars: class colors paint the fill, background, spark and border with the dress's class, keeping each alpha
- bars: the class companions left off paint every surface its stored swatch
- bars: a missing bar opacity paints the template's, never a number restated in the composer
- bars: a missing border size paints the template's, so a border turned on still shows
- bars: a bar border shows only when turned on, with its style, size and color
- bars: the refresh-window highlight takes the pandemic color, never a class color
- bars: the name stops short of the time text, and runs to the bar's end when the time is hidden
- bars: each text shows or hides on its own setting
- bars: the stack count sits on the icon, or on the bar when there is no icon
- bars: the name and time are laid against the bar, in their configured corners
- bars: each text is boxed to its host less its offset: the bar area, or the icon for the stacks on it
- bars: beside the name the time is boxed to its format's widest string, so its justify shows and the name keeps its room
- bars: beside the name the time is boxed to the measured width of its format's widest string (B4)
- bars: a measurer answering no width, refusing the font or raising gives the ems budget and caches nothing
- bars: where nothing can be measured the time keeps its ems budget
- bars: the engine drives the timer bar by elapsed time, eased only when smoothing is on
- bars: a hidden region is never handed to the engine
- bars: every shown region is bound to its own engine field
- bars: dispel coloring tints the fill through the engine with the stored dispel colors
- bars: Color by dispel type on the background tints it through the engine, no type keeping the background color (feedback #7)
- bars: a dispel-colored background carries its opacity times its color's alpha on the region, the map opaque
- bars: a dispel-colored fill carries its opacity times its color's alpha on the region
- bars: a static background and fill keep the opacity on the region and the color's alpha on the color
- bars: switching Color by from dispel type back to static paints the bar's own color again
- bars: back to static on a button holding no aura, the fill the engine hid shows again
- bars: in dispel mode the engine's tint stays the fill's last color
- bars: switching Color by from dispel type back to static on the background paints the background's own color again (feedback #7)
- bars: back to static on a button holding no aura, the background the engine hid shows again (feedback #7)
- bars: the refresh-window highlight is bound only when turned on, and always cleared first
- bars: with the time's class color on, the running-out curve returns to the class color, one curve per container
- bars: a live re-dress with both borders on under secret geometry draws them and re-binds everything (B2-3)
- bars: a border the client refuses costs that border alone: every binding still runs, and it is reported (B2-3)
- bars: a preview fill is the remaining fraction of the bar area, net of the icon and its gap
- bars: a preview with a missing icon gap measures the template's gap, as the layout does
- bars: a missing icon size is the template's, in the layout and in the preview alike
- bars: a timeless preview aura draws a full bar with no time text, and an expired one keeps one pixel
- bars: preview text shows the name, whole seconds left, and stacks only above one
- bars: a preview fill drains from the configured side, spark at its leading edge
- bars: a dispel-colored placeholder paints its own type's palette color, and one with no type the surface's (TD-4)
- bars: an untyped dispel-colored placeholder keeps the container's class snapshot, not the player's (TD-4)
- bars: filling a preview element that was never dressed does nothing and raises nothing

### test_style_icons.lua (32)

- icons: the art sits inside a shown border, inset by the border's size
- icons: a hidden border, or the None style, leaves the art edge to edge
- icons: a square icon is zoomed evenly from every side
- icons: a wide icon is cropped top and bottom, a tall one left and right, never squashed
- icons: a stored zoom below the library's crop draws at the crop, a looser one stands (R11)
- icons: the border takes its style, size and color, and the dress's class when asked
- icons: a missing border size paints the template's, so the border and the art's inset still show
- icons: the cooldown draws a swipe in the configured opacity, its edge and direction on their settings
- icons: the cooldown turned off hides the swipe and never binds it to the engine
- icons: Blizzard's countdown numbers show only when asked for
- icons: the time and stack texts are laid against the icon's frame and show on their own settings
- icons: the time and stack texts are boxed to the icon's width less their offsets
- icons: a hidden text is never handed to the engine; a shown one is, as its own region
- icons: the dispel border is our four strips, tinted by the engine (PreserveAsset), on harmful auras only (DB-1)
- icons: the dispel border keeps Blizzard's own colors; Dispel colors drive bars only (G-3, DB-2)
- icons: our border draws above the swipe, the dispel border above ours, the texts above all (I-1)
- icons: the dispel strips take our Solid border's exact shape and thickness (DB-1)
- icons: the dispel strips follow Border thickness on every dress (DB-1)
- icons: a hidden border, the None style or 0 thickness draws the dispel edge at 1 px (DB-2)
- icons: a non-Solid border style still takes flat dispel strips at its thickness (DB-2)
- icons: the dispel border turned off is hidden and never bound
- icons: turning the dispel border off on a live button keeps it hidden (B-4)
- icons: the refresh-window highlight is bound only when on, in the pandemic color
- icons: an icon's buttons get the shared mouse behavior
- icons: a restyle re-dresses the regions it built, and builds none
- icons: a live re-dress with the border on under secret geometry re-binds the highlight and the time color (B2-3)
- icons: a border the client refuses costs the border alone: every binding still runs, and it is reported (B2-3)
- icons: a live resize under secret geometry runs no backdrop arithmetic (B2-3)
- icons: a preview icon's cooldown starts as long ago as its placeholder has run
- icons: a timeless preview icon clears its cooldown and shows no time
- icons: filling a preview icon that was never dressed does nothing and raises nothing
- icons: a debuff placeholder tints its dispel strips in Blizzard's color for its type; a buff, an untyped one or the option off shows none (TD-4, DB-1)

### test_style_text.lua (48)

- text style: the element takes its size; clip, animation and text-area frames nest inside it
- text style: Left lays the first piece at the area's left and each next piece against the previous one
- text style: Right lays the last piece at the area's right and each earlier piece against the next
- text style: the vertical justify picks the top, middle or bottom anchor points
- text style: each chained piece is pulled back over the previous one by the measured padding (item 8)
- text style: a padding that cannot be measured chains at 0, and is measured again later (item 8)
- text style: the padding is measured once per font, size and flags (item 8)
- text style: every measure resolves its font through Style.FontKey, the one ApplyFont sets (#24)
- text style: every piece is justified to its side of the chain; a stacked row is centered (item 8)
- text style: Center centers a one-piece template as one line, exactly as before (feedback #1)
- text style: Center stacks a multi-piece template, each field a row centered under the last; literals are not drawn (feedback #1)
- text style: a stacked line's element grows to its rows; Left and Right keep the stored height (feedback #1)
- text style: the vertical justify places the stack at the top, middle or bottom of a taller box (feedback #1)
- text style: a line moved off Center draws its literals again (feedback #1)
- text style: every piece takes the line's font; a literal takes its text
- text style: each engine piece is bound to its own field, a literal to none
- text style: stacks bind a rule formatter that hides one stack and folds the bracket text
- text style: dispel type binds a text map of every type in the bracket text, nothing without a type
- text style: the duration run binds its format, components and a prebuilt binding that writes nothing when timeless
- text style: blink binds the blinking curve and a 0.1 s refresh; off, neither
- text style: with the font's class color on, the running-out curves return to the class color, one curve per container
- text style: a class snapshot that changes in place builds a new curve, never reuses the old class's
- text style: a loop setter that raises cannot cost the engine bindings: the fields are bound first
- text style: two buttons of one container get distinct prebuilt duration bindings
- text style: a live re-dress for a new shape binds the new chain's strings, not the parked chain's
- text style: a template without a duration token binds no duration text
- text style: a preview dress binds nothing
- text style: the three loops are built once, looping as each effect needs, and None plays none
- text style: each effect plays its own loop with the speed, fade and height set
- text style: a refused stored template draws the default one and logs it once
- text style: a template edit that keeps the shape re-dresses the same strings; a new shape swaps chains
- text style: the structure key carries the template's shape, so a live shape change gets new buttons
- text style: Style.Element dresses a text container through Style.Text, bound and unbound, without raising
- text style: bars, then text, then bars again keeps each style's regions, hidden while the other draws
- text style: a placeholder fills each piece as the engine would
- text style: a stacked line previews as its field rows, one per line, without its literals (feedback #1)
- text style: a placeholder's percent is the nearest whole number, as the engine's step rule rounds it (feedback #5)
- text style: a placeholder hides a single stack, a missing dispel type and a timeless duration with their bracket text
- text style: a placeholder running out takes the running-out color on its duration piece only
- text style: Color the dispel type writes each word in its palette color inside the bracket text (feedback #7)
- text style: a colored dispel map is built once per look, and a new palette color rebuilds it (feedback #7)
- text style: the dispel tint map is built once per look, and a new palette color rebuilds it too (feedback #7, fix round 1)
- text style: the dispel backdrop fills the text area and is tinted through the engine, for a typed aura only (feedback #7)
- text style: the dispel edge is four strips of its thickness around the text area, each tinted through the engine (feedback #7)
- text style: a placeholder with a dispel type shows the backdrop and edge in its palette color; one without shows neither (feedback #7)
- text style: an Enrage aura shows no visible backdrop or edge, live or in the preview (fix round 1, feedback #7)
- text style: a placeholder's and the Preview box's dispel word take its palette color when the option is on (feedback #7)
- text style: a debuff placeholder's dispel word and tints follow its own type, and the untyped one shows neither (TD-4)

### test_style_text_icon.lua (8)

- text style: an icon on the left sits on the animated frame and the text area starts after it and its gap
- text style: on a stacked Center, icon size 0 is ONE ROW's height, not the whole stack (fix round 1, feedback #1)
- text style: an icon on the right insets the area's right edge; none hides it and binds nothing
- text style: a left icon with its border on draws the border at its edge size and color, the art inset inside it (item 6)
- text style: an icon border the client refuses on a live re-dress costs the icon, never the text, and is reported
- text style: an icon whose SetSize is refused on a live re-dress costs the icon, never the text, and is reported
- text style: the same refusal on every re-dress reaches the error handler once, and the debug log once
- text style: a live re-dress with the icon border on under secret geometry draws the border and reports nothing (B2-3)

### test_style_text_autosize.lua (18)

- autosize: off, the element keeps its stored size, and a stacked Center still grows (AS-3)
- autosize: the template turns it on; a new container reads the template's true (AS-1, AS-3)
- autosize: on, the width is the widest placeholder line plus |x| and 2, the height the font plus padding (AS-2)
- autosize: the width is clamped to the Width row's range
- autosize: a debuff container measures the debuff placeholders, a buff one the buffs
- autosize: a placeholder's name is the client's own when it has one
- autosize: the worst case carries the longest dispel type word, not only the ones the placeholders show
- autosize: the worst-case duration is measured, not only the placeholders' short ones
- autosize: an icon beside the line sets the height at its size and widens the box by it and its gap
- autosize: bounce headroom follows the vertical justify, and a line-height icon is inset by the FINAL height
- autosize: a stacked Center is its rows tall and as wide as its widest ROW
- autosize: a measure that fails keeps the stored size, is not remembered, and a later one autosizes
- autosize: the size is remembered per style signature; a changed font size measures again
- autosize: the dressed element, the flow layout and the preview offset all take the autosized size
- autosize: on, a live name longer than the budget draws in full at its justify point (TX-1, E8)
- autosize: a stacked Center's long name row is not cut either
- autosize: a placeholder with the long name is not cut in test mode
- autosize: off, a hand-set width still cuts a long line at the box, and a toggle re-dress follows it

### test_style_text_glow.lua (27)

- text glow: every leaf sits in the text template at its addendum default, the glow off
- text glow: the old radius, blend and falloff are gone, leaves, tables and rows (TG-09)
- text glow: the twins' ring is eight unit directions, four twins under shadow pairing (TG-09)
- text glow: a container stored without the glow leaves is backfilled with the glow off
- text glow: a stored glow left on survives the backfill (savedvariables-§5)
- text glow: GlowFont paints the glow color with its alpha times the intensity
- text glow: GlowFont drops the outline and keeps MONOCHROME, in the font's own face and size
- text glow: under pairing, copy k's shadow is the glow color at -2 x thickness x d_k
- text glow: with pairing off, a copy draws no shadow
- text glow: a twin is laid out as its main: the same size and the same piece points
- text glow: a twin's chain is pulled back by the padding of the un-outlined font it draws
- text glow: a twin's icon is laid out but hidden and never bound; the main's is bound
- text glow: a twin takes no dispel tints and a dispel word with no color escape
- text glow: a twin's duration is bound with no time color and the plain binding, in the same format
- text glow: a twin takes no mouse, cancels nothing and binds no tooltip
- text glow: a twin's pieces wear the glow (class color from the snapshot), a literal its text, the loop the main's
- text glow: a main button keeps the font's outline and shadow with the glow on, and builds no copies
- text glow: a placeholder gets a ring of copies per piece on anim's BACKGROUND, under the icon
- text glow: copy j sits on its piece's rect moved by thickness x d_j + (X, Y), dressed as twin j
- text glow: copies take their piece's text, the dispel word uncolored, never the run color
- text glow: copies are hidden while off, on an engine button, past the pieces and on a stacked literal
- text glow: a new template shape re-anchors the copies to the new chain's strings
- text glow: a container with only the glow's class-color companion on is class-colored
- text glow: the docs name every glow leaf on the Text tab row and the twins' limits
- text glow: no living doc still describes the removed glow textures
- text glow: docs/midnight-quirks.md records the 12.1 glow probe
- text glow: the glyph glow's smoke checks are written and signed off by the owner

### test_preview.lua (38)

- preview: every placeholder aura is drawn, each where Preview.Offset puts it against the anchor
- preview: the per-group cap limits the placeholders
- preview: a container showing only Weapon enchants previews one placeholder per enchant slot, and its extent agrees (feedback #6)
- preview: a shown preview with nothing applied is left alone; an applied one is dressed again in the same frames
- preview: a lower cap hides the extra placeholders rather than leaving them drawn
- preview: Hide releases every placeholder, and the next Show dresses them again
- preview: a container whose settings are gone draws nothing and raises nothing
- preview: placeholders paint with the container's class snapshot, as its real buttons do
- preview: a vertical layout wraps into a new column one element's width plus the line spacing across
- preview: a missing layout block grows down and right from the top left with no spacing
- preview: switching Color by from dispel type back to static leaves no dispel tint on a placeholder (B-4)
- preview: a background colored by dispel type paints each placeholder's own type, its alpha on the region (feedback #7, item 4; TD-4)
- preview: switching a previewed container from bars to icons re-dresses without error
- preview: switching a previewed container from icons to bars re-dresses without error
- preview: a bar container duplicated in test mode, then switched to icons, re-dresses (the owner's steps)
- preview: each style keeps its own pool, and a switch parks the other style's placeholders
- preview: a placeholder holds the mouse's hover as its container's buttons do, so no world tooltip shows through (L-3)
- preview: the extent covers the placeholder block from the corner it starts at, sized by Preview.Offset (L-4)
- preview: a real container's extent is a frame of ours under its anchor, kept when the preview hides (L-4)
- preview: under lockdown a placed extent stands, and one never placed is placed once (L-4)
- preview: a text container's placeholders read its template, each bracket's text hidden with its value
- preview: a glowing text container's placeholders carry shown copies, and a non-glowing one's carry none (TG-10)
- preview: a HARMFUL container draws the debuff placeholders, a HELPFUL one the buffs (TD-1)
- preview: Preview.AurasFor answers the set for the aura type, and the buffs for anything else (TD-1)
- preview: switching a previewed container's aura type re-dresses it with the other set (TD-1)
- preview: a placeholder's name and icon come from its spell id when the client answers, the literals when not (TD-3)
- preview: the debuff set covers every dispel type plus one with none, and runs out, stacks and lasts forever (TD-2)
- preview: a container showing only Weapon enchants previews the enchant set, one per slot (SEP-4)
- preview: a Text container's Size to fit measures the enchant names too, so an enchant placeholder fits its box
- preview: every placeholder set flags exactly one placeholder in the pandemic window, the running-out one (TS-3)
- preview: the bars placeholder in the window shows the pandemic wash in its color while the option is on, and none while off (TS-3)
- preview: the icons placeholder in the window shows the pandemic wash in its color while the option is on, and none while off (TS-3)
- preview: the full set is the default set repeated in order to 16, the same table on every ask (TS-4)
- preview: the full set past the default set carries two-digit stacks and a two-hour timer, and an icon draws the 12 (TS-5)
- preview: a LOCKED test mode draws its placeholders with no TEST marker over them
- preview: an UNLOCKED test mode keeps the TEST tag on the strip, and locking again adds no marker
- preview: a parked container hides its placeholders
- preview: test mode and the unlocked strips never draw the player's real name or realm (LibKa0s#138)

### test_preview_stepped.lua (10)

- preview stepped: test mode on dresses one slice in its frame and the rest a step a frame
- preview stepped: a queued container already has its extent, so what hangs from it is placed at once
- preview stepped: test mode off cancels what is still queued, and nothing is dressed after it
- preview stepped: FULL fills in the same steps, a FULL set over two
- preview stepped: a part-dressed FULL container shows only once its last placeholder is placed
- preview stepped: the four starters still dress in the switch's own frame
- preview stepped: a stand-down cancels the stepper
- preview stepped: a queued container's strips span its placeholder block, in the pass and once dressed
- preview stepped: a container that raises in a visibility pass still closes the pass
- preview stepped: the switch's own frame dresses at most SYNC_CONTAINERS containers

### test_preview_warm.lua (5)

- preview warm: the idle moment builds every container's placeholder pool, in steps
- preview warm: test mode on after the warm builds no placeholder
- preview warm: combat holds the warm, and it goes on when combat ends
- preview warm: a container already previewing is left alone, and a stand-down cancels the warm
- preview warm: a step builds at most STEP_SLICE placeholders

### test_preview_currency.lua (3)

- preview currency: each client's placeholder sets and text samples name spells that client has, with its own name and icon
- preview currency: the running client draws its own sets, through Preview.AurasFor and the text sample
- preview currency: the check is falsifiable, a planted missing id, a wrong name and a wrong icon are caught

### test_render_coverage.lua (3)

- coverage: every Bars row reaches a drawn region, on a live button and on the preview
- coverage: every Icons row reaches a drawn region, on a live button and on the preview
- coverage: every Text row reaches a drawn region, on a live button and on the preview

### test_blizzardframes.lua (8)

- blizzard: hiding moves the frame under a hidden parent of ours; restoring puts back the parent it had
- blizzard: applying twice remembers the first parent, so a restore never lands on our hidden frame
- blizzard: buffs and debuffs are hidden and restored independently
- blizzard: a frame the setting never hid is left where it is, whoever moved it
- blizzard: a frame that had no parent is restored to UIParent
- blizzard: a client without the frame, or a global that is not one, is skipped without raising
- blizzard: in combat nothing moves and Apply says it has to wait; with no profile, nothing is waiting
- blizzard: a profile switch applies the new profile's choice

### test_framepicker.lua (16)

- picker: the screen and the world are never a target, and the walk ends there
- picker: the walk climbs past one of this addon's own frames to a named frame above it
- picker: the walk gives up after thirty-two unnamed frames
- picker: hovering a named frame outlines it and names it beside the cursor
- picker: the label follows the cursor at the UI's scale
- picker: over nothing named the outline hides and the label says what to do
- picker: a frame the outline may not anchor to hides the outline instead of raising
- picker: the outline over a frame of secret size draws strips and never raises
- picker: the outline carries the template that lets it outline an aura container
- picker: a right-click cancels, and nothing is picked
- picker: a left-click over nothing named keeps the pick going
- picker: Escape keeps its key from the game for that press only, and cancels
- picker: any other key passes through and the pick continues
- picker: a new pick waits for the buttons to be released again before it can pick
- framepicker: PickFor refuses in combat, refuses with no container, and makes exactly the two attach writes
- framepicker: the stand-down stops only this addon's pick, never another addon's on the shared picker

### test_layers.lua (8)

- layers: one table, NS.Constants.LAYERS, with the standard's tier keys and this addon's bands
- layers: no literal strata and no absolute level in core, modules or settings (frame-layering-§3, §5)
- layers: an unlocked container's chrome sits at its named bands over the anchor; the strip ignores the container's alpha
- layers: a bar's fill, spark, borders and texts each sit at their own band over the element (AUR-Z02)
- layers: an icon's swipe, border, dispel edge and texts each sit at their own band over the element (AUR-Z02)
- layers: the frame picker's overlay is in the cursor tier
- layers: the drag-time snap highlight is in the popup tier, under tooltips (AUR-Z05)
- layers: the Strata row's tooltip is the library's O.StrataTooltip over the row's own values (AUR-Z07)

### test_disabled.lua (23)

- disabled: enabled, the addon registers a non-empty set
- disabled: every registration the addon owns is UNREGISTERED, not gated
- disabled: TimedSpells' private unit frame is in the census while enabled and gone when disabled
- disabled: the preset picker, once opened, leaves nothing registered (AM-52, AM-55)
- disabled: a preset picker still fading out leaves nothing registered (AM-52)
- disabled: what MUST survive does — the dispatcher, the panel, AceDB and the launcher
- disabled: nothing is left armed, and nothing arms itself afterwards
- disabled: a queued apply and a queued scan are canceled, not left armed
- disabled: the skin notice's combat retry and the login skin offer are canceled, and write nothing
- disabled: every frame that was shown is hidden, at the source
- disabled: firing every baseline event writes nothing, says nothing and shows nothing
- disabled: every reserved verb answers, and the bare /am opens the panel
- disabled: this addon's own feature verbs refuse on one line and reach no write seam
- disabled: the launcher's left-click opens the panel and its menu grays every feature toggle
- disabled: the panel's Test mode row refuses to start while disabled and prints one refusal line
- disabled: the Presets tab's picks and Apply refuse on one line and preview nothing (AM-53)
- disabled: Layout's Pick a frame... refuses on one line and starts no overlay (AM-53)
- disabled: re-enabling restores the registration set, from the settings as they are NOW
- disabled: releasing one hold does not stand up an addon the other still holds down
- disabled: a profile switch to an enabled profile stands the addon back up
- disabled: a disabled login builds no container frame
- disabled: a profile switch while disabled builds nothing until enable
- disabled: a profile switch while down, then a stand-up in combat, keeps a reused id parked

### test_slash.lua (34)

- slash: every command is a positional {name, desc, fn} triple
- slash: the reserved verbs are all present
- slash: NS.COMMANDS carries 27 verbs, skin right after config, profile right after resetall, preset right after delete, redraw right after forgettimed, diagnostics right after debug, and no diag verb
- slash: /am new creates the described container and selects it
- slash: /am new text creates a text-style container
- slash: /am new gives the new container the Fill its style suits (B5)
- slash: /am new with a word it does not know creates nothing and says why
- slash: /am select takes an id or a name; /am containers marks the selection
- slash: /am set writes the selected container through the seam
- slash: lock and unlock drive the same setting the panel does
- slash: /am preview is an unknown verb; /am test switches test mode and leaves the lock alone (B1)
- slash: /am help and the landing page list test, and not preview (B1)
- slash: /am disable and /am enable write the master switch through the seam and say so
- slash: /am disable in combat is not refused; the master switch is a visibility write
- slash: /am enable prints the seam's error instead of the success line
- slash: enable and disable are listed by /am help and on the landing page
- slash: the degraded stub's /am disable and /am enable store the switch through writeThrough
- slash: the degraded stub's /am lock and /am unlock store the lock through writeThrough
- slash: the degraded stub prints a plain help row, `/am verb  desc` (slash-commands-§1, AM-A-07)
- slash: /am delete removes a container by id
- slash: a name two containers share is refused, not guessed
- slash: /am delete in combat refuses in gray and keeps the container
- slash: /am resetall in combat resets the profile and parks what it drops (options-ui-§12)
- slash: /am new in combat refuses in gray and creates nothing
- slash: /am pick starts the frame picker for the selected container
- slash: /am resetall and the General reset print the same line
- slash: /am debug on and off flip the session flag; it never reaches the profile
- slash: the dispatcher's isEnabled is NS.EnabledStored
- slash: /am profile with no name lists every profile, the current one marked, and switches nothing
- slash: /am profile <name> switches to an existing profile and the profile handler runs once
- slash: /am profile keeps the name's case and spaces and strips one pair of quotes
- slash: /am profile with an unknown name is refused with the list and creates nothing
- slash: /am profile in combat refuses and switches nothing
- slash: /am profile answers while disabled, and the switch re-reads the new profile's enabled flag

### test_slash_verbs.lua (64)

- slash verbs: /am help prints the alias header, then one row per NS.COMMANDS verb in order
- slash verbs: the landing page's rows are /am help's rows without the chat indent
- slash verbs: /am and /auramaster both reach the one dispatcher
- slash verbs: /am options is an alias of /am config, and both open the settings panel
- slash verbs: a bare or whitespace-only /am opens the settings panel through config; /am help prints the list
- slash verbs: in combat a bare /am prints the same refusal /am config does
- slash verbs: /am version prints the version on its own line
- slash verbs: get, set and reset with no path print a usage line naming /am
- slash verbs: an unknown path, or one in the wrong case, is not found and nothing is written
- slash verbs: a global row reads with no note; a container row names the container it read
- slash verbs: with no containers, get and list read a container row as nil and note nothing
- slash verbs: set clamps a number to the row's range and echoes what was stored
- slash verbs: set refuses what the row's type cannot take, and stores and announces nothing
- slash verbs: set writes a color in the stored {r, g, b, a} shape; get decodes a partial one channel by channel
- slash verbs: a value the parser takes but the seam refuses prints the refusal and no echo of the unchanged value
- slash verbs: /am set with a refused value prints INVALID and the row's reason once each, and does not echo the unchanged value
- slash verbs: /am reset container.name prints the library's no-default line once
- slash verbs: /am reset with no container prints the seam's reason, not the no-default line
- slash verbs: set and reset reach a session row, which never lands in the profile
- slash verbs: reset restores the selected container's row only, and its echo carries no note
- slash verbs: set on a global row writes the profile through the seam
- slash verbs: /am list prints every row once, grouped by page in page order, noting container rows
- slash verbs: /am resetall resets the profile once, with no popup, and says so
- slash verbs: /am resetall without the settings helpers says it cannot, and resets nothing
- slash verbs: the Reset-all confirmation is options-ui-§12's wording, a Yes/No pair that waits
- slash verbs: /am lock and /am unlock go through the seam: unlocked shows the handle, and live auras keep drawing (B1)
- slash verbs: /am enable, /am disable, /am lock, /am unlock echo the stored value in the set shape
- slash verbs: /am test in combat refuses on one gray line and starts nothing (B1)
- slash verbs: /am test full fills a container to 16 placeholders under its cap, wrapping at Per line; /am test puts the default set back (TS-4)
- slash verbs: /am test full in combat refuses on the one gray line and holds nothing (TS-4)
- slash verbs: /am pick with no containers, or in combat, never starts the picker
- slash verbs: /am pick attaches the container selected when it began, even if the selection moves
- slash verbs: /am set on a free-text row stores every word typed after the path
- slash verbs: a right-click cancels /am pick, says so, and attaches nothing
- slash verbs: /am perf prints every line the harness returns, tagged, and hands it the rest of the line
- slash verbs: a bare /am debug toggles the window and leaves the flag; /am debug ON is read in any case
- slash verbs: /am containers writes its list to the debug console, marking the selection and a disabled container
- slash verbs: /am containers with none says so in chat and writes nothing to the console
- slash verbs: /am select matches a name in any case, and a miss moves nothing
- slash verbs: /am new reads its words in any case, and a later word overrides an earlier one
- slash verbs: /am delete matches a name in any case and names what it deleted; a miss deletes nothing
- slash verbs: /am delete 3 refuses when one container is named '3' and another is #3, and deletes nothing
- slash verbs: /am delete #3 deletes container #3 even when another container is named '3'
- slash verbs: /am select 7 selects the container named '7' when no container is #7
- slash verbs: a bare number no container is named resolves by id, and one container answering both is that one
- slash verbs: /am resetposition and /am forgettimed do their act and say so
- slash verbs: /am get global.minimap.shown answers true while the button shows; /am set global.minimap.shown false stores hide = true
- slash verbs: the old path global.minimap.hide is not a setting, and nothing is written
- slash verbs: a legacy store's minimap.hide reads through the renamed path with no migration
- slash verbs: without the library each schema verb names what is missing, and writes nothing
- slash verbs: without the library /am set on a composed row or a writeThrough path prints the one line and writes nothing
- slash verbs: without the library a bare /am still runs config, help prints the list, aliases route, and an unknown verb says so
- slash verbs: without the library /am containers streams its list to chat, with no pointer
- slash verbs: without the library the host verbs keep working
- slash verbs: without the library the stub's CliProfile and ProfileSwitch name what is missing and switch nothing
- slash verbs: while disabled every feature verb refuses on ONE line naming /am enable, and acts on nothing
- slash verbs: while disabled the live set still answers — settings stay readable and repairable
- slash verbs: the disabled gate is ONE decision over the whole verb table, not a per-verb guard
- slash verbs: /am new enchants makes a player buff container showing only Weapon enchants (feedback #6)
- slash verbs: /am preset opens the preset picker, whatever the latch says
- slash verbs: /am preset simple icons add applies after the confirm
- slash verbs: /am preset advanced replaces after naming the count
- slash verbs: /am preset with an unknown name prints the usage line
- slash verbs: /am preset in combat is refused with the combat line

### test_diagnostics.lua (50)

- diag: /am diagnostics writes the report to the console ungated, opens it, and says so once
- diag: /am diagnostics answers while the addon is disabled, and the state line says so
- diag: /am debug diagnostics writes the report to the console ungated, opens it, and says so once
- diag: /am debug diagnostics answers while the addon is disabled, and the state line says so
- diag: /am debug diag no longer runs the report; it falls through to the window toggle
- diag: bare /am debug and /am debug on|off keep their meaning; the forms are read in any case
- diag: without LibKa0s both forms print the unavailable line and raise nothing
- diag: the module writes sections only; the buffer, markers, cap and Run are the library's
- diag: the library's identity header leads, then the addon's state
- diag: the header names version, schema, profile, state, holds and the apply queue
- diag: the profile section lists non-default rows only, with no color escape
- diag: auras on the player are dumped per filter with every field
- diag: a secret aura field prints as secret, never compares, and is left out of predictions
- diag: while auras are secret no aura API is called and no button is touched
- diag: a raising aura read is reported and the containers still report
- diag: absent units read none, and a pet that exists is dumped
- diag: every container gets a line and a full filter block, lists sorted and named
- diag: a container's non-default rows are listed, with no color escape, untouched rows absent
- diag: a row scoped to an aura type is not listed for a container of the other type
- diag: the plan verdict reads in sync, PENDING, DRIFT or not built
- diag: plan groups report the engine's frame and shown counts, or ? when unreadable
- diag: shown buttons are identified by instance, then by our own regions, else id=?
- diag: predictions come from ExplainSpell over the unit's readable auras
- diag: predictions apply the cast-by and duration gates before the category verdict
- diag: a secret duration or source passes its gate instead of guessing
- diag: an engine button whose IsShown is secret out of combat costs no section
- diag: a partly secret group counts the readable buttons and the unknowable ones apart
- diag: a raising button probe costs one line, never the predictions
- diag: a plan group that raises keeps later groups and the warnings
- diag: [Cfg] lists only the settings in use; the rest go on an inert line
- diag: [Cfg] prints no attach.edge: v11 made it two points, and no row stores it (batch 11 G4)
- diag: [Cont] prints both points in effect, whether each is automatic, and the classification (batch 11 G7)
- diag: [Cont] counts a container's text glow twins, 0 while the glow is off (TG-11)
- diag: a failing section is reported and the next container still reports
- diag: the report is capped below the console buffer and says it was truncated
- diag: predictions stop at the id cap and the report says it was truncated
- diag: a report's aura reads are its own, even when a spec passes the sections
- diag: QueueSnapshot hands out copies, never the live queue
- diag: a disabled login says so in the header, and each [Plan] not built line says why
- diag: a stood-down addon names its holds; built containers read hidden, not unbuilt
- diag: a container with no instance while running is not built for want of one
- diag: the width fields are gone: no widths on a bars [Shown] line, no cached-widths line
- diag: the fonts primed line reads none primed and the refresh idle on the starter profile
- diag: the fonts primed line lists each primed file, size and flags, and the refresh state
- diag: the fonts primed line reads state only: it primes nothing and arms nothing
- diag: the fonts primed line prints while stood down and while auras are secret
- diag: the fonts primed line tells a priming waiting for the world from the world refresh
- diag: the loading screen line shows when the world was entered and when the loading screen ended
- diag: the fonts primed line lists each refused file, size and flags after refused=
- diag: the fonts primed list stops at MAX_IDS and flags the cap; the count stays whole

### test_diagnostics_situations.lua (4)

- diag: each container's spell-list mode, the view its engine holds and the situation behind it
- diag: a swap that keeps the view still names the new situation
- diag: an ordinary setting write keeps the situation the view was chosen for
- diag: each plan group prints the filters of the view the engine holds, and a stale view says so

### test_bulklog.lua (20)

- bulklog: a container page's Defaults is one [Set] line counting the rows it changed
- bulklog: General's Defaults is one [Set] line counting the rows it changed
- bulklog: Reset all, from /am resetall or the General popup, is one line in total — the profile handler's
- bulklog: the degraded build's Reset all is one line in total, too
- bulklog: Slash's CliResetAll, handed the same pair, is one [Set] reset all line
- bulklog: a profile reset and a profile copy are one [Set] line each; a switch keeps its trace
- bulklog: CopyFrom is one [Set] line counting the rows it changed, and no [Containers] summary
- bulklog: a refused CopyFrom writes no row and logs one line naming the refused key
- bulklog: ResetPositions is one [Set] line counting the rows it changed
- bulklog: a bracket inside a bracket logs once, summed, when the outer one closes
- bulklog: a -0 stored over 0 is not a change, so a settled ResetPositions counts none
- bulklog: a bulk act that raises still logs its one line, marked, and the seam logs again
- bulklog: a stray bulkEnd with no bracket open logs nothing, and the next bracket still counts itself
- bulklog: a spell set written in a bracket counts once when it changed and not at all when it did not
- bulklog: a section written in a bracket counts each row and spell set under it that changed, and its own line is muted
- bulklog: a session row written in a bracket is counted through its own get
- bulklog: each act starts its own count and its own error mark
- bulklog: an error inside a nested bracket marks the outer act's one line
- bulklog: Bulk.Run stays silent only when its act sets info.profileReset, the profile reset's signal
- bulklog: a library Defaults a row's onChange stops counts the write it stored

### test_debug_coverage.lua (11)

- coverage: a held apply is traced once while the hold lasts, however many edges flush it (quiet steady state)
- coverage: with logging off a hold builds and records nothing, so turning logging on traces it
- coverage: a container apply that raises is one [Apply] line per distinct error, naming the container
- coverage: every combat refusal writes one line naming the guard
- coverage: the checkbox's test-mode start refused while disabled names the guard
- coverage: a Blizzard-frame toggle held by combat writes its flush line once combat ends, and only then
- coverage: test mode switched outside the seam says who switched it; the checkbox's row does not repeat its [Set] line
- coverage: the FULL state's flips while on are switches too: a line and a VISIBILITY_CHANGED each (TS-4)
- coverage: the stand-down and the stand-up are one [Lifecycle] line each, the library's, naming the holds
- coverage: a stand-down combat holds says so, and its finish after combat is traced
- coverage: the [Init] line names a missing optional library and a stand-down, once per enable

### test_debug_coverage_flows.lua (25)

- coverage: a container that cannot attach says what it waits for and why, once, and where it lands
- coverage: a loop, a frame closed to add-ons and an ordinary placement read as what they are
- coverage: placing containers with logging off builds no text for the log
- coverage: with logging off no debug line's arguments are turned into text on the way
- coverage: a container that hides or shows says so once, with the rule that did it
- coverage: one rule that hides every container is said once, not once per container
- coverage: the unit type gate names the units it keeps, and speaks again when the target answers
- coverage: nothing is asked for the log's sake while logging is off, and nothing said while stood down
- coverage: the report says why a container is hidden and where it is when that is not where it belongs
- coverage: the report lists the Situations settings that differ, and none for a container at defaults
- coverage: a settings stamp that is not the code's shows both, in the report and in [Init]
- coverage: a new account's ladder is one line, however many steps it climbs
- coverage: an old account's ladder says which steps changed something, and drops none
- coverage: a step that failed at login names its error after [Init]
- coverage: what login settles before logging can be on is held for it
- coverage: a preview's snapshot put back at login is in the log of that login
- coverage: a weapon-enchant slot the engine refuses is one line per slot and reason
- coverage: a preset that is refused or fails says which one and why
- coverage: a preset is one line with the ids it made, never a line per container
- coverage: a preview's end is one line, whatever it puts back
- coverage: work combat holds is said when it is held and when it is let go
- coverage: a typed command the addon turns away names the word and the reason
- coverage: a frame pick that is canceled says so
- coverage: a container's setting names the container, a color its fields and a spell list its size
- coverage: a pass drawn in steps is one [Apply] line, and says how far it got when combat cuts it

### test_debug_library_lines.lua (11)

- library lines: an unknown verb is one [Cmd] refusal line in this addon's log
- library lines: the disabled gate's refusal is one [Cmd] line, and no host line beside it
- library lines: a get / set usage refusal names the verb and the guard
- library lines: a stand-down and a stand-up are one [Lifecycle] line each, and no [State] edge line
- library lines: a call that moves no edge writes no [Lifecycle] line
- library lines: a write the combat lock refuses is one [Cfg] line per combat
- library lines: the Launcher's dependency line, written at OnEnable with logging off, lands when logging is turned on, once
- library lines: a caught error is said once, and again after a Clear
- library lines: with logging off a caught error is not spent, so it is said once logging is on
- library lines: the apply queue's hold trace is re-armed by a Clear (the onClear hook)
- library lines: a screen fallback is said again after a Clear

### test_optionssetup.lua (22)

- options: NS.Helpers IS the library instance
- options: General and Containers register, in TOC order; the former sub-pages do not, and Profiles opts out without AceDBOptions
- options: the Profiles page SHOWS the container AceConfigDialog fills, even a pooled (hidden) one
- options: every page renders without a reported error
- options: the General page leads with Master controls, in canonical order, then its two extras
- options: the Filters page offers the Overrides tab only for a buff or debuff container, never an unknown type
- options: a container page's tabs are its schema groups, with a bespoke tab placed where it asks; a stale tab falls back
- options: the banner is the picker — choosing a container retargets every page
- options: the Containers page's New button creates and selects a container
- options: a page's Defaults button restores only the selected container
- options: Reset all settings resets the active profile whole, and nothing else (options-ui-§12)
- options: opening a page in combat refuses with the canonical gray line
- options: the Delete popup refuses in combat
- options: the Background block is composed in canonical order, and its tooltips name the background
- options: a wrapped tab strip reserves the same band and places every tab at the same y for every selection
- options: the degraded stub completes the load — every page's rows still register
- options: the library-absent schema is the full one minus exactly the composed rows (options-ui-§1)
- options: the descriptor names the addon's folder as addonName, from the file's first vararg
- options: the info art the descriptor routes to is declared on the LibKa0s icons line and vendored on disk
- options: a Filters Overrides help mark draws the library's info art, not the client glyph
- options: a General spell-categories help mark draws the library's info art, not the client glyph
- options: a composed row's tooltip says its default once

### test_options_descriptor.lua (20)

- options descriptor: a rendered widget reads the selected container and writes it through the seam
- options descriptor: a color swatch shows the stored color and stores the picker's in the {r, g, b, a} shape
- options descriptor: a page's Defaults resets the page's session rows too
- options descriptor: Reset all writes only session rows through the seam and resets only the active profile
- options descriptor: Reset all never writes a Profiles-page row, live or degraded
- options descriptor: the degraded Reset all resets the profile whole and walks no profile-backed row
- options descriptor: the banner lists every container by name and ignores a re-pick of the selection
- options descriptor: Containers' picker sits in the chrome block above the strip and selects (feedback #2)
- options descriptor: every page's Container picker sorts by name, case-insensitively, the id breaking a tie (B2-2)
- options descriptor: a container page draws its intro, then the bespoke tabs its container's type admits
- options descriptor: with no containers a per-container page draws nothing past its banner, and no intro (#23)
- options descriptor: RenderPage draws no banner; a banner hook draws the container band first
- options descriptor: an addon-wide tabbed page draws every tab with no container, and a bespoke tab keyed by a group takes its place
- options descriptor: a bespoke tab with `before` is drawn ahead of the tab it names, else last
- options descriptor: RenderWarnings draws one orange line per thing the engine will not do
- options descriptor: the orange warnings are followed by a gap before the first section, and only when drawn
- options descriptor: panel refreshes asked for in one frame are one refresh, on the next frame
- options descriptor: OpenOptionsPage opens a registered page's category, a section's through Containers, and falls back to the panel otherwise
- options descriptor: every stub composer answers an empty row list
- options descriptor: on a kept page a tab with onLeave opts out of keeping, the rest defer (#160)

### test_pages_general.lua (38)

- general: the Enable checkbox writes the master switch through the seam
- general: the four show-or-hide master rows are visibility passes; Master scale re-applies
- general: the visibility dropdown offers the four states in order and stores the one chosen
- general: the Debug console checkbox shows the window and writes nothing to the profile
- general: the Test mode checkbox shows the placeholders without unlocking, and reads the mode back (B1)
- general: a Test mode start in combat is refused and the checkbox reads false again (B1)
- general: combat starting ends test mode, and Reset all settings ends it too (B1)
- general: the Test mode row's default is the composer's, not a host patch (OptionsComposeMaster minor 2)
- general: Hide Blizzard buffs reparents BuffFrame away, and back to where it was
- general: the Blizzard-frame rows draw on Master controls, after Test mode and before the reset pair, under no heading
- general: the Blizzard-frame rows re-apply no container
- general: Reset position puts every container back on the screen
- general: Reset all settings asks first and resets nothing until the answer
- general: the Reset-all tooltip names the equivalence with Profiles -> Reset Profile
- general: the Reset-all popup carries options-ui-§12's wording and cannot be clicked through
- general: Defaults restores the General rows of the profile and no container setting, now that Containers is its own page
- general: the page's Defaults tooltip no longer mentions a container's identity (N-1: Containers is its own page)
- general: the tab strip reads Master controls, Presets, Spell categories, Dispel colors, Window, Skin — Containers is gone from it
- general → spell categories: the list is ordered by name, case-insensitively, ids the client cannot name last (owner 2026-09-20)
- general → spell categories: the list draws two columns, filled row-major, in the by-name order (owner 2026-09-20)
- general → spell categories: a dropdown of the fifteen spell categories plus Weapon enchants, opening on the first
- general → spell categories: every Category entry is prefixed with the aura type it filters (issue #10)
- general → spell categories: with the Scope cleared the aura type mark takes the skin's token
- general → spell categories: the markers are padded so every name starts at the same column (issue #10)
- general → spell categories: the closed dropdown shows the marked label too (issue #10)
- general → spell categories: a section heading separates the picker from the spell list (2026-09-20)
- general → spell categories: every starter is listed with an X on its left, and no checkbox (B2)
- general → spell categories: adding by id writes categorySpells whole through the seam, and its X takes it off
- general → spell categories: a name resolves through the candidates — any category's starter, or a learned timed spell
- general → spell categories: choosing Weapon enchants draws slot toggles, not a spell list
- general → spell categories: the Weapon enchants entry explains the all-slots fallback
- general → spell categories: unticking a weapon slot writes the profile, one row at a time
- general: Select moves the Spell categories tab onto the given category, and ignores a key it cannot draw
- general: Select accepts the enchant key too, and lands the tab on it
- general → spell categories: the tab and Dispel colors are drawn with no container at all
- general → dispel colors: five profile-wide swatches, no None, no class-color companion, under a line saying they drive bars and text
- general → dispel colors: a swatch writes its own type's color and re-applies every container
- general → dispel colors: the page's Defaults restores them

### test_skinsetup.lua (21)

- Skin seam: the owner is the folder name, and NS.Skin is its facade
- Skin seam: the read answers the client's default skin before the profile store exists
- Skin seam: every owner token draws today's color on Ka0s Default, and follows a library role
- Skin seam: the owner tokens draw on Ka0s Default the pixels the surfaces drew before AM-02
- Skin seam: SkinEscape rounds a token back to the byte the markup wrote
- Skin seam: PanelEscape is the skin's escape, and Ka0s Default's while the settings panel is ignored
- Skin seam: every settings page colors its markup through PanelEscape, never the skin's escape
- Skin seam: the cast-id suggestion tag follows the settings panel's Ignore, not the skin alone
- Skin seam: the skin keys default to the client's skin, as skip-render rows of General's Appearance group
- Skin seam: the skin row's values are every registered skin, in the library's order
- Skin seam: /am set refuses a skin that is not registered and applies one that is
- Skin seam: /am set reaches an exception and an override, each only its own half
- Skin seam: another addon's copy to every Ka0s addon repaints AuraMaster once
- Skin seam: General's Skin tab is last (the page has no Keybindings tab)
- Skin seam: one tab pick is one effective SetChoice, one repaint and no reload
- Skin seam: the profile's stored skin, exceptions and overrides are applied at login
- Skin seam: a profile switch, copy and reset each apply that profile's skin
- Skin seam: NS.ApplySkin hands the library this addon's owner
- Skin seam: the drag strip is built for this addon's owner
- Skin seam: a notice asked in combat arms one retry, which claims it once combat ends
- Skin seam: the notice's retry is the library's SkinNoticeArm, asked through the stand-down predicate

### test_skin_surfaces.lua (6)

- skin surfaces: a skin switch repaints each strip's own edge in the new skin's handle.edge
- skin surfaces: the strip label's attached gray and TEST tag are the new skin's
- skin surfaces: the strip and close-mark tooltips draw the skin's gtip colors on each hover
- skin surfaces: the unlocked outline is repainted in the new skin's guide color
- skin surfaces: the drag-to-attach mark's colors are the skin's, refreshed in place on a switch
- skin surfaces: the frame picker paints its outline, name and hint from this addon's skin at each start

### test_skin_hud.lua (12)

- skin hud: every font block and both bar textures follow the skin by default, the borders too
- skin hud: each companion is a schema row defaulting on, and its picker shows the skin's value while it is on
- skin hud: while fonts are ignored a ticked face picker previews the stored face, a texture picker the skin's
- skin hud: the name label's face picker dims for the label off or the skin's face on
- skin hud: a font block draws the skin's hud.font while its companion is on, its own face when off
- skin hud: Ignore fonts keeps every font block on its stored face, over the skin and a font override
- skin hud: a bar's fill and background draw the skin's bar.texture while each companion is on
- skin hud: without the library's facade answering, a pick draws the stored key
- skin hud: a skin switch primes the fonts, then asks one system apply of every container, and rewrites nothing
- skin hud: v13 puts every stored pick back on the skin in every profile, keeping each pick
- skin hud: v13 runs once, so a player's later pick survives the next load
- skin hud: the v13 body seeds each companion before ResetToSkin, and sets them itself without it

### test_skin_flip.lua (32)

- skin flip: every listed companion is a bool row defaulting on, in the template and on the row
- skin flip: no swatch carries disabledIf, and a class color has no companion
- skin flip: the picks' defaults moved to the Ka0s picks; size, Show border and Scope did not
- skin flip: the borders' thickness goes on the skin through the composer, the icon's on our token
- skin flip: Ka0s Default keeps this addon's pixels, stored defaults or skin alike
- skin flip: a skin switch changes every flipped surface
- skin flip: the name label reads hud.label, a text line hud.text
- skin flip: a stored background, border and glow color lose to the skin's token while followed
- skin flip: a running-out curve returns to the skin's color on an icon and a text line
- skin flip: a placeholder's run takes the skin's color, the live curve's own fallback
- skin flip: a running-out curve follows the skin, and two skins never share one curve
- skin flip: a class color comes first, whatever the companion says
- skin flip: a class that does not resolve follows the skin; its toggle stays stored
- skin flip: a dispel-colored bar's no-type color is the skin's, on the engine's map and a placeholder
- skin flip: an icon's inset and dispel edge take the skin's thickness, not the stored one
- skin flip: the icon beside a bar or a text line draws the icon family, not the bar's
- skin flip: a live switch to a skin whose icon border is art keeps a laid-out icon's border drawn, flat
- skin flip: a player's own values draw with the companions off, under any skin
- skin flip: a shadow follows the skin and goes when the skin's goes, on a string already drawn
- skin flip: with the shadow's companion off the stored shadow draws under every skin
- skin flip: the shadow lands on a font object where the client has CreateFont
- skin flip: [FB-AM-01] High Contrast draws a bar's text with a 1 px shadow
- skin flip: a skin switch re-dresses a shown container through the one listener
- skin flip: with no library a followed value is the stored one, the owner tokens included
- skin flip: v16 sets every listed companion in every profile and keeps each stored value
- skin flip: v16 writes no sentinel but the flags and makes no stray skin table
- skin flip: a second run writes nothing, and a companion turned off afterwards stays off
- skin flip: every Defaults path keeps the record
- skin flip: a profile reset runs the step against defaults, which writes nothing a player sees
- skin flip: the step is the same write with the library absent, and creates only the skin table
- skin flip: v16 on a stored profile with no skin table keeps the record, so the step runs once
- skin flip: the ladder walks every stored profile, and a new profile takes the step on load

### test_defaults_v17.lua (7)

- v17: the text glow's color does not follow the skin by default (SF-AM-1)
- v17: MigrateV17 moves an old default and keeps a pick
- v17: a bar has a dark background and a black border whatever the skin (SF-AM-2)
- v17: MigrateV17 moves a bar's old background and border defaults, not a pick
- v17: bar fill, Text font and icon border colors stay off the skin by default (SF-AM-3)
- v17: a new profile keeps the new defaults through the one-time follow step
- v17: MigrateV17 moves the old fill, text font and icon border defaults

### test_defaults_v22.lua (7)

- v22: the six colors default off the skin, in the template and on the rows (owner 2026-11-22)
- v22: every preset, in each look, stores the six off the skin
- v22: a default bar draws blue on a dark background under WoW Forever's skin
- v22: an account still at v20 is never put on the skin, in any profile
- v22: a profile v21 moved gets its six back, active or parked
- v22: only what v21 could have written moves back, and once
- v22: a profile v21 never reached keeps the player's ticks

### test_skin_border.lua (10)

- bar border: a skin's None hands Show border on, the stored style and the stored thickness back
- bar border: a skin's None leaves Show border off off
- bar border: a real style wins, with Show border off and over the stored thickness
- bar border: with the companion off the stored three stand under a real style
- beside icon: a skin's None defers on a bar and on a text line, and the art's inset agrees
- beside icon: Show border off stays off under a real style, so Ka0s Default keeps its pixels
- icon element: a skin's None stays no border: the rule is the bars' and the beside icons'
- HUD icon edges: Ka0s Default draws them black, never the window outline
- HUD icon edges: a skin's color is its icon.border, never its icon.outline
- degraded: S.BarBorder answers the stored three, so a stored border still draws

### test_skin_fix.lua (7)

- gloss: Glass shines the bar that lies over the drawn fill; Ka0s Default and a player's texture do not
- gloss: the sheen is a clear, full bar anchored to the visible fill, never the engine's elapsed bar
- tooltip line: a spell list's overlap line takes gtip.line, and the client's color on an ignored panel
- typed colors: Unit, Aura type and Style values keep today's bytes on Ka0s Default and on an ignored panel
- typed colors: with the Scope cleared a skin switch rewrites each value's escape, the label kept
- frame picker: the label goes through the skin's Font, so a face and Ignore fonts reach it
- skin gate: every allow row names a cause of the run's SKIN_CAUSES.md, or MC

### test_skin_flags.lua (7)

- skin flags: every font block's setting is the minimum set, its flags led by From skin
- skin flags: /am set takes From skin and a picked flag, and the HUD draws each
- skin flags: v14 moves the old default OUTLINE onto From skin in every profile, keeping each pick
- skin flags: v14 runs once, so an OUTLINE the player picks afterwards stays OUTLINE
- skin flags: the v14 body leaves an absent block and an absent flag alone
- skin flags: a block on the skin's face stored at 12 draws at 13 under Obsidian; its own face, and Ignore fonts, at 12
- skin flags: a stacked Text block on the skin's face lays its rows out at the scaled size under Obsidian

### test_skin_glow_restore.lua (6)

- glow restore: v15 takes the owner's Ka0s Kait picks off the skin's face in every profile
- glow restore: the Text container then draws Kait at its stored size, and the glow follows it
- glow restore: the skin's own HUD face is the profile's skin's, not Ka0s Default's
- glow restore: v15 runs once, so the companion ticked again afterwards stays on
- glow restore: the v15 body leaves absent blocks alone and answers how many blocks moved
- glow restore: a face the payload deleted (D-03) stays on the skin, so it never draws the client fallback

### test_skin_outline.lua (12)

- outline: a fresh profile stores HUD text only, the library's default, and applies it
- outline: before the profile store exists the mode is the library's default, nil-safely
- outline: a stored All text stays what it is; the new default never migrates a choice
- outline: the schema row offers the library's three modes, in its order, drawn by the Skin tab
- outline: the write seam stores media.outline, and leaves it alone when it is nil
- outline: another addon's copy reaches the store through WriteChoice
- outline: the row's write applies the mode live, and the HUD's From skin flags follow it
- outline: /am set refuses a mode the library does not know
- outline: the stored mode is applied at load
- outline: a profile switch applies the incoming profile's mode, and back
- outline: without LibKa0s the apply is a quiet no-op and From skin draws OUTLINE
- outline: a Font outline change re-measures Size to fit on a From skin block

### test_skin_verb.lua (6)

- skin verb: the row sits right after config, with the library's help words
- skin verb: /am skin shows the picker on a profile that has closed it
- skin verb: NS.RunSkinVerb hands O.SkinVerb this addon's first-run spec
- skin verb: in combat every call prints the library's gray line and shows nothing
- skin verb: refused while the addon is disabled, and no picker shows
- skin verb: without LibKa0s the verb prints the library-absent line

### test_skin_picker.lua (29)

- Skin picker: the spec names this owner, its seams, General's Skin tab and the eye
- Skin picker: an unseen profile shows it; a seen one does not
- Skin picker: the first world entry arms one two-second start; later entries arm none
- Skin picker: a profile that has closed it arms nothing at the world entry
- Skin picker: in combat a start waits for PLAYER_REGEN_ENABLED, once
- Skin picker: a held start is dropped by HideSkinPicker
- Skin picker: never while the addon is switched off
- Skin picker: a new profile and a reset profile show it again; a seen one does not
- Skin picker: the player's close marks it seen; this addon's own hide does not
- Skin picker: a new profile closed by the close control with no choice wears the client's default skin
- Skin picker: a new profile closed by Escape with no choice wears the client's default skin
- Skin picker: the stand-down takes a shown picker down, unmarked
- Skin picker: a profile that has seen it takes a shown picker down, unmarked
- Skin picker: opened with test mode off, test mode turns on through the write seam
- Skin picker: the eye toggles test mode, lit while it is on
- Skin picker: closing by the close control turns off the test mode it turned on
- Skin picker: closing by Escape turns off the test mode it turned on
- Skin picker: closing by Apply turns off the test mode it turned on
- Skin picker: closing by Apply to all turns off the test mode it turned on
- Skin picker: closing by the gear turns off the test mode it turned on
- Skin picker: closing by HideSkinPicker turns off the test mode it turned on
- Skin picker: a test mode already on is left alone, and the eye's stop is put back
- Skin picker: the eye in combat starts nothing, and the close undoes nothing
- Skin widgets: a hand-built dropdown is painted for this owner
- Skin widgets: SkinPaintAce paints a widget acquired past the proxy, for this owner
- Skin widgets: with the settings panel ignored (the new-profile default) nothing is painted
- Skin widgets: the release chain runs the host's work and the skin's restore
- Skin widgets: the Profiles page paints the dialog's tree after every open
- Skin widgets: without the library nothing is painted, and release work takes the callback

### test_glyphs.lua (1)

- glyphs: display strings use only characters every shipped skin face draws

### test_pages_general_categories.lua (32)

- general → spell categories: the picker and the new name each own their row, with no Create button (owner 2026-09-22; options-ui-§36)
- general → spell categories: the create form makes a category, shows it, and it is usable at once
- general → spell categories: the name box renames without moving the key, and keeps the container's Show/Hide
- general → spell categories: a shipped category draws no controls, no heading and no sentence (owner 2026-09-21)
- general → spell categories: the rename and the Delete sit directly under the picker (owner 2026-09-21)
- general → spell categories: Delete asks first, and the confirmation's act is what refuses a shipped key
- general → spell categories: a category the player made is drawn no Restore, and the act refuses one
- general → spell categories: Weapon enchants is promised no spell list, Restore or add/remove
- general → spell categories: a category the player made says so, without moving the name column
- general → spell categories: the rename box and the create box cannot be mistaken for each other
- general → spell categories: every act of the block answers in the panel, not only in chat
- general → spell categories: a saved record the sync cannot read can be forgotten from the panel
- general → spell categories: an id another category already claims is marked in the list and reported at the add
- general → spell categories: the answer line dies with the profile it was said in
- general → spell categories: the answer line ends when the page leaves the screen
- general → spell categories: Weapon enchants has a lead-in, and its slots have a heading of their own
- general → spell categories: a claimed-by tooltip says when the other category is one the player made
- general → spell categories: the mark's color says which of the two things it has to say
- general → spell categories: two other claimants are both named, in the mark and the tooltip
- general → spell categories: one unreadable record reads in the singular
- general → spell categories: a profile that refuses the sweep is said out loud, not only logged
- general → spell categories: typing lists the candidates — the profile's edits, every container's overrides, the learned timed buffs
- general → spell categories: the add box still offers a spellbook spell that is on NO list of this addon
- general → spell categories: a host kind with a base keeps its own entry tooltip AND its base's suggestions
- general → spell categories: a name only the candidates know resolves — another category's added spell, a spell on any container's overrides
- general → spell categories: picking a suggestion adds it through the one writer, exactly once
- general → spell categories: a name two ranks share lists both, labeled; Enter without a pick adds neither
- general → spell categories: the add line's tooltip and its refusal say where a name can come from
- general → spell categories: a starter's X stores false and drops it from the list; adding it again drops the edit (B2)
- general → spell categories: choosing another category lists its starters, by name where the client knows them
- general → spell categories: Restore sits above the Add line and clears that category's edits and no other's (B2)
- general → spell categories: Restore sits on the Category dropdown's line, to its right (feedback #3)

### test_save_boxes.lua (33)

- save boxes: Name: typing, leaving, closing and a redraw store nothing and keep the text
- save boxes: Name: Enter and the Save button store the text, green through the redraw that follows
- save boxes: Name: Escape puts the stored text back and lets go of the keys
- save boxes: Name: unsaved text stays with its subject, and is there when that one is picked again
- save boxes: Name: a profile switch drops the unsaved text, there and back
- save boxes: Name: in combat a save is refused and the text stays
- save boxes: Frame name: typing, leaving, closing and a redraw store nothing and keep the text
- save boxes: Frame name: Enter and the Save button store the text, green through the redraw that follows
- save boxes: Frame name: Escape puts the stored text back and lets go of the keys
- save boxes: Frame name: unsaved text stays with its subject, and is there when that one is picked again
- save boxes: Frame name: a profile switch drops the unsaved text, there and back
- save boxes: Frame name: in combat a save is refused and the text stays
- save boxes: Custom template: typing, leaving, closing and a redraw store nothing and keep the text
- save boxes: Custom template: Enter and the Save button store the text, green through the redraw that follows
- save boxes: Custom template: Escape puts the stored text back and lets go of the keys
- save boxes: Custom template: unsaved text stays with its subject, and is there when that one is picked again
- save boxes: Custom template: a profile switch drops the unsaved text, there and back
- save boxes: Custom template: in combat a save is refused and the text stays
- save boxes: Rename this category: typing, leaving, closing and a redraw store nothing and keep the text
- save boxes: Rename this category: Enter and the Save button store the text, green through the redraw that follows
- save boxes: Rename this category: Escape puts the stored text back and lets go of the keys
- save boxes: Rename this category: unsaved text stays with its subject, and is there when that one is picked again
- save boxes: Rename this category: a profile switch drops the unsaved text, there and back
- save boxes: Rename this category: in combat a save is refused and the text stays
- save boxes: Name: an empty name is refused and stays unsaved; a taken one is stored made unique
- save boxes: Defaults keeps unsaved text in Name, which it never resets, and drops it in a box it does reset
- save boxes: Custom template: a template the parser refuses stays in the box, with the reason in chat
- save boxes: Rename this category: a name with nothing left in it is refused, said on the page, and stays unsaved
- save boxes: Rename this category: a name the store tidies back to its own is saved
- save boxes: New category's name: an add box, which holds unsaved text until it makes the category and is then empty
- save boxes: New category's name: a refused name stays unsaved; Escape and a profile switch empty the box
- save boxes: every EditBox the settings files make is a save box, but the read-only Preview
- save boxes: the older smoke steps for the two category boxes describe the boxes drawn now

### test_pages_general_spells_page.lua (4)

- claim index: FC.ClaimIndex answers what FC.ClaimingCategories answers, for every id of both aura types
- spell categories: one draw walks the category set once, not once per entry
- spell categories: a long category draws one page of entries and a Show more button
- spell categories: another category starts at one page again, and an add shows the whole list

### test_pages_containers.lua (35)

- containers: registers its own top-level Blizzard category, its General section one General tab (N-1, options-ui-§14)
- containers: Name, Unit, Aura type and Style sit under Name and what it shows; Enable leads unheaded and alone
- containers: Enable this container draws first, then the heading, then Name and Unit
- containers: NS.OpenOptionsPage('containers') opens its own category, not the main one (N-3)
- containers: the picker and New container sit in the band above the strip, drawn before it (feedback #2)
- containers: the picker retargets the tab and every page
- containers: New container creates a container and selects it
- containers: New container takes the Fill its style suits (B5)
- containers: a created container with its own Fill keeps it; Create with only a style takes the style's
- containers: Delete keeps the band's picker and New through both refreshes, and the picker lists what remains (C-3)
- containers: with no containers the page draws the band's picker and New, and one line instead of the rows
- containers: the Name box renames the selected container, trimmed, and no other
- containers: /am reset container.name says a name has no default and changes nothing
- containers: a blank name is refused and the container keeps its name
- containers: a rename re-lists every picker and re-applies no container
- containers: the Unit dropdown offers the four units in order and writes the selected container
- containers: changing the aura type redraws an open Filters page for the new type, on the next frame
- containers: Unit, Aura type and Style draw every value in a color of its own
- containers: the addon's dropdown is the stock one in a pool of its own, justified LEFT on acquire
- containers: the addon's dropdown type is painted by the skin as a stock Dropdown (AM-G1)
- containers: Aura type offers Buffs and Debuffs only; the retired Weapon enchants type is refused (feedback #6)
- containers: the Style dropdown offers bars, icons and text and writes the selected container
- containers: a new Style resets Fill to the one it suits and leaves the grow directions (B5)
- containers: re-choosing the same Style keeps a Fill set by hand (B5)
- containers: /am set container.style resets Fill the same way, one apply and one rebuild (B5)
- containers: a duplicate and a copy-from keep the source's Fill (B5)
- containers: in combat the library refuses Duplicate and New container; nothing is created
- containers: Duplicate copies the selected container and selects the copy
- containers: Delete asks first, naming the container, and deletes it only on Yes
- containers: the copy block offers every other container and copies only the chosen section
- containers: copying Everything takes what the source is, never its name or position
- containers: the acts and the copy choice name what they act on (AUR-L-new5, AUR-L30, AUR-L22)
- containers: with one container the page offers Duplicate and Delete but no copy block
- containers: Defaults restores Enabled, Unit, Aura type and Style, and never the name
- containers: the page's Defaults tooltip names the section on screen and the kept name

### test_pages_filters.lua (40)

- filters: Cast by writes the selected container's filter and no other
- filters: a buff container's Categories tab offers the weapon-enchant rows; a debuff container's does not
- filters: hidePermanentEnchants draws right under the Spell categories grid, tied to Weapon enchants by name, ahead of the Uncategorized note (T-3)
- filters: Sort by, Direction and Maximum auras each say in one sentence that they work per engine group, and point at the note
- filters: the engine-group note is drawn once, after the Order and cap rows and before the priority block
- filters: General opens with What to show, then Order and cap (AUR-L02)
- filters: a max-duration preset writes the same path as the slider
- filters: a stored max-duration matching no preset leaves the preset dropdown blank
- filters: the max-duration description says there is no minimum
- filters: a buff container's Categories tab is two grids, Blizzard categories then Spell categories, each once
- filters: a debuff container's Categories tab is Blizzard categories, Spell categories, Dispel types and Who cast it, each once
- filters: the Dispel types grid draws no 4th cell, blank or otherwise
- filters: a category the player made is marked as theirs in the grid, and its schema row is not (owner 2026-09-21)
- filters: every grid's columns are Show and Hide, then the category (schema v3)
- filters: the Spell categories grid opens with a line naming where its lists live (F-2)
- filters: the 'these are the lists' line draws wherever the grid holds an editable list — both aura types since the CC lists (T-2)
- filters: a debuff container's Categories tab says its spell lists only match on a target or focus you can't assist (A3)
- filters: the Uncategorized cost note draws only where the engine is certain to honor spell ids (A2)
- filters: the Spell categories NOTE names where spell categories are not applied, per unit (SV-04)
- filters: no Spell categories NOTE on a buff container on the player or the pet (SV-04)
- filters: a spells-kind row's See spells link selects that category on the General page > Spell categories and lands there; a token row gets an info icon instead (F-3/N-3/N-4/N-5)
- filters: the priority order (spec §6) is stated on the General tab, highest rank first
- filters: the priority block is stated once — not on Categories, not on Overrides (batch 8)
- filters: the priority block is a heading, a lead-in and five separate rank lines (T-2, batch 8)
- filters: the priority block is drawn under the General rows, not above them (batch 8)
- filters: the priority ranks read at the same size as the Overrides notes (2026-09-20)
- filters: the four tabs read General, Categories, Overrides, Situations (batch 8, SI-05, AUR-L02)
- filters: the retired 'Only these categories' row is gone — no such control on the Categories tab
- filters: a grid checkbox stores show or hide for the selected container and re-syncs its line
- filters: /am get and /am list print a category's state as Show or Hide
- filters: every category row is skipRender and names its grid
- filters: no aura type is offered a Spell lists tab; the lists live on General → Spell categories
- filters: Show all and Hide all head every Categories section, one pair each (feedback #10, B11-T10)
- filters: Show all / Hide all on Dispel types and Who cast it set exactly their own section, for this container only (B11-T10)
- filters: Hide all on Blizzard categories hides exactly that section, as one [Set] line and one apply (feedback #10)
- filters: Show all on Spell categories shows exactly that section, whatever Blizzard categories say (feedback #10)
- filters: a click back onto Categories re-shows the kept tab, no widget made (LibKa0s#160)
- filters: a kept tab is drawn anew when the container's unit moved under it (keepKey)
- filters: a kept tab is drawn anew when a setting its notes read moved (keepKey)
- filters: a click back onto Situations re-shows it, and another container's is its own

### test_pages_flush_notes.lua (6)

- flush notes: General > Presets has no flush note
- flush notes: General > Spell categories has none, for a shipped category, one of yours and Weapon enchants
- flush notes: General > Dispel colors leaves a row gap under the last bullet, not the bullets' hairline
- flush notes: Filters > Categories and Overrides have none, on your buffs, your debuffs and a target's
- flush notes: Layout > Position and growth has none under either Growth note, and no doubled gap
- flush notes: Text > General has none under the Justify note or the Size to fit note

### test_pages_stray_rows.lua (2)

- stray rows: every General tab draws no row under another subsection's heading
- stray rows: every Containers section draws none, for a container drawn as bars, icons and text

### test_settings_refuse_combat.lua (7)

- refuse in combat: Delete container refuses on the press and on the accept, in the library's words
- refuse in combat: the attach confirmation's accept writes nothing
- refuse in combat: Delete this category refuses on the press and on the accept
- refuse in combat: Forget unreadable categories refuses on the press and on the accept
- refuse in combat: Reset all settings refuses on the press and on the accept; /am resetall does not
- refuse in combat: the Presets tab refuses on the press, and its confirm's accept; /am preset's keeps Apply's own
- refuse in combat: out of combat every act runs, and nothing is refused

### test_pages_filters_overrides.lua (19)

- filters: Overrides replaces Always / never, with a Whitelist and a Blacklist section
- filters: the Overrides NOTE heads the tab on every container whose spell lists can be off (SV-04)
- filters: Overrides adds to one list at a time by id or by name, and Remove takes an id off
- filters: the Overrides lists pack two entries to a row, row-major
- filters: an Overrides name the game cannot find adds nothing and says why on the add line
- filters: an Overrides list suggests the profile's edits and the other list; a keyboard pick writes that list once
- filters: an Overrides name two ranks share is refused until one is picked, and the tooltip says where names come from
- filters: every tab opens with what the engine will not honor here, in orange
- filters: a plain whitelist entry with nothing to disagree has no note
- filters: a spell on both lists gets a note on its blacklist entry saying the whitelist wins
- filters: a spell on both lists gets a note on its whitelist entry naming the blacklist too
- filters: a blacklisted spell in a Show category names that category as overridden
- filters: a whitelisted spell every one of its categories would hide names them as overridden
- filters: a blacklisted spell a Hide category would also hide gets no note
- filters: an entry with a verdict keeps its place in the two-column grid
- filters: an uncategorized blacklisted spell warns that no category hides it
- filters: a whitelisted spell no category claims, on a buff container, names Uncategorized instead of the generic rank-5 wording
- filters: a click back onto Overrides after a category moved redraws the verdict (LibKa0s#160)
- filters: a click back onto Overrides with nothing moved re-shows the kept tab

### test_pages_situations.lua (12)

- situations tab: the Filters strip reads General, Categories, Overrides, Situations
- situations tab: a target or focus buff container draws its unit line, On NPCs and On players, and the honor line at the top of Categories
- situations tab: a target debuff container names units you can assist
- situations tab: a player or pet debuff container draws one dropdown, the players setting, relabeled
- situations tab: a player or pet buff container says spell lists always apply, and draws no dropdown
- situations tab: the player and pet debuff dropdown carries its own tooltip, not the On players one
- situations tab: the timeless note keys on the effective mode, timeless buffs only
- situations tab: Show in draws the six zone checkboxes in order, all ticked, each writing its zone
- situations tab: On NPCs writes the npcs setting
- situations tab: Which units is the first section, with Unit type and Reaction on a target or focus, then Show in and Combat
- situations tab: a player or pet container says it is always your own character or pet, with no Unit type dropdowns
- situations: the subsection headings come from their rows' subgroup, each drawn once (LibKa0s#135 AuraMaster S-3)

### test_pages_layout.lua (53)

- layout: the tabs are Scale and strata, Position and growth, Mouse, Label, in that order (AUR-L09, AUR-L10)
- layout: the Label tab reads Show name label, then Font, then Placement with Justify and the offsets
- layout: the Label rows write the selected container's label, dimmed while it is off but the swatch (NL-4)
- layout: Label > Justify shows the justify in effect with no pick, stores a pick, and Defaults clears it (B9 LJ-1)
- layout: the Label Justify row is dimmed while the label is off
- layout: the Anchor tab draws only the chosen mode's subsections, each under its heading (feedback #4)
- layout: Pick a frame sits beside Frame name in Named frame, and there is no Attach to the screen
- layout: in screen mode only the subsections that apply are drawn (feedback #4)
- layout: in container mode only the subsections that apply are drawn (feedback #4)
- layout: in frame mode only the subsections that apply are drawn (feedback #4)
- layout: changing Attach to redraws the tab on the next frame with the chosen subsections (feedback #4)
- layout: Attach to writes the mode and redraws an open page on the next frame
- layout: the Container dropdown offers None and every other container, never the selected one
- layout: a target that would close a loop is refused; any other, or None, is stored
- layout: Frame name stores the typed name for the selected container
- layout: Pick a frame in combat refuses in gray and starts nothing
- layout: a pick attaches the container selected when it began, and reopens the page
- layout: a Growth write re-applies only the selected container
- layout: Strata offers the five layers in order and stores the one chosen
- layout: the Mouse tab's rows write the selected container's behavior
- layout: Defaults restores the selected container's placement and arrangement, and not its look
- layout: after the banner moves, the page draws the newly selected container's values
- layout: an attached container's Fill and growth are dimmed and show its parent's
- layout: a screen or frame container's growth rows are its own and live, with no follow line
- layout: the follow line is dim gold, says why, and has a gap below it (F6)
- layout: the follow line is drawn under the Growth heading only, above the first Growth row
- layout: Another container names the derived points and the container it is attached to
- layout: the attachment line names the points in effect, picked or Automatic (batch 11 G2)
- layout: Another container draws the two anchor-point dropdowns, each Automatic (<in effect>) then the nine points (G1)
- layout: an anchor-point pick stores the point, any pair is allowed, and Automatic stores nil (G1, G2)
- layout: a picked point's Automatic entry still names what Automatic would give, not the pick (G2)
- layout: /am set takes the nine point names in any case or auto; attach.edge is no longer a path (G7)
- layout: a write to either anchor point re-places the container on its parent (G1)
- layout: every Point and Relative point row places the first aura, since the container's full size is secret
- layout: the facing-growth hint shows exactly when Point's side and the growth point at each other
- layout: the hint names the growth to pick instead, one line per facing axis
- layout: the hint is Named frame's alone — the screen has no frame to grow over, and a follower's points are derived
- layout: choosing a facing Point redraws the tab with the hint on the next frame
- layout: the Container row's help names no Side row, which batch 11 retired (G1)
- layout: a Container pick whose chain flows differently asks first and stores nothing (GC-1)
- layout: accepting the attach popup attaches and keeps the child's own Growth settings (E3)
- layout: canceling the attach popup stores nothing, and accepting it in combat is refused
- layout: the attach popup counts the containers attached to the child
- layout: no popup when the flow matches, for None, or outside container mode
- layout: switching Attach to into container mode with a differing target stored asks first
- layout: /am set attaches without asking and prints one line; a differing detach prints one
- layout: a chain root's Growth tab says how many containers follow its fill and growth
- layout: Named frame reads Named frame anchor point on the left and This container anchor point on the right (owner, 2026-09-26)
- layout: the facing-growth hint sits after the attach rows and above the Growth subsection it points down at (AUR-L09)
- layout: a growth pick redraws the tab, so the hint beside it cannot go stale (AUR-L09)
- layout: Screen mode reads Screen anchor point, This container anchor point, then X position, Y position (AUR-L08)
- layout: Mouse opens on Click-through, unheaded, then Tooltips and Clicks (AUR-L11)
- layout: Scale and strata names the container and says what multiplies it (AUR-L-new3, AUR-L-new4, AUR-L25)

### test_pages_bars.lua (16)

- bars: the Icon tab holds the icon's four rows, then the composed icon-border block (B-1)
- bars: with Icon position Hidden every Icon row but the position is dropped, and comes back (options-ui-§22)
- bars: the Bar tab's Spark subsection turns the spark off on auras without a duration (B-3)
- bars: the six tabs are drawn in order, whatever the container shows (settings rework: Background and border folded into Bar)
- bars: the Bar tab reads Size, Fill, Background, Border, then Spark, its Spark rows after the Border block
- bars: Bar opens on Size (Width, Height) ahead of Fill, with paths unchanged (S-1)
- bars: Width writes the selected container, and the page re-reads after the banner moves
- bars: a confirmed fill color is stored on the selected container, as a table of its own
- bars: Pandemic carries no dispel swatches, and Color by points at the General page > Dispel colors (B-6)
- bars: the Pandemic tab holds the time color and the highlight, in pandemic-window words, paths unchanged (B2-1)
- bars: the Bar tab's Background offers Color by beside the background, writing bgColorMode (feedback #7)
- pages: every Border style row says Solid redraws at once and another texture after a /reload (B2-3)
- bars: Defaults restores the selected container's bar look and leaves its icon look alone
- pages: every text-element tab opens on its Show switch, alone and unheaded, ahead of the Font block (AUR-L12, AUR-L13)
- bars: the Name text tab draws Show above the Font heading, with no heading over it (AUR-L12)
- bars: the rows under Show spark, Show and Glow behind the text say what they need, and Spark width dims (LibKa0s#135 AuraMaster S-4)

### test_pages_icons.lua (7)

- icons: the five tabs are drawn in order, General first as on Bar style and Text style (AUR-L15)
- icons: the Border tab's rows carry no subsection and draw under no heading
- icons: General holds Size, then Cooldown, each under its heading (AUR-L15, AUR-L16)
- icons: Width on the Icons page writes the icon width, never the bar width
- icons: the Cooldown rows write the selected container's swipe
- icons: the Pandemic tab holds the time color and the highlight, in pandemic-window words, paths unchanged (B2-1)
- icons: Defaults restores the selected container's icon look and leaves its bar look alone

### test_pages_text.lua (35)

- text page: the five tabs are drawn in order, Pandemic before Animation (B2-1)
- text page: the Text tab reads Font, Glow, Dispel type; the Icon tab Size and position, then Border
- text page: General holds Size, the Template dropdown, box, Time format and Preview, then Placement, then the cheat sheet (AUR-L17, AUR-L19)
- text page: the section is named Text template (Task 20, owner: rename this section)
- text page: the Preview is a disabled EditBox labeled Preview, PrettyChat's own shape (Task 20)
- text page: the Preview box wears the skin's text color, the swatch with the companion off
- text page: the Preview box refreshes after a template change (Task 20)
- text page: the cheat sheet has a Tokens heading, a Rules heading and one bullet per token (Task 20)
- text page: a valid template is stored; a refused one is not, and the panel prints why
- text page: /am set refuses a bad template with the parser's reason, indented under the refusal
- text page: a gray note under Justify says what Center does and why, whatever the justify (item 3)
- text page: Center on a multi-piece template draws the note naming its rows (feedback #1)
- text page: each loop row is drawn only for the effects that use it, and comes back (options-ui-§22)
- text page: without a duration token the pandemic-window rows dim, except the swatch, under a note
- text page: the Pandemic tab holds the time color and the blink, in pandemic-window words, paths unchanged (B2-1)
- text page: with Icon position Hidden every Icon row but the position is dropped, under a note, and comes back (options-ui-§22)
- text page: Icon position and Effect redraw an open page on the next frame, through the library's watch
- text page: the blink row is engine-only, and the Text tab carries the composed font block, Glow and Dispel type
- text page: Defaults restores the selected container's text look and nothing else
- text page: the Template dropdown lists the aura type's built-ins, then Custom (feedback #5)
- text page: picking a built-in writes its template, and the centered one Center; the box stays hidden (feedback #5)
- text page: picking a built-in that also moves Justify writes and applies once (final review)
- text page: Custom reveals the box with the current template; an unmatched template reads as Custom (feedback #5)
- text page: the Preview box renders the sample aura, brackets filled and empty ones hidden (feedback #5)
- text page: the centered built-in's Preview joins its two rows with a visible separator (final review)
- text page: the Preview and the cheat sheet read the same when the page is drawn disabled; the dim path is gone (#23)
- text page: a literal | in a custom template is doubled in the Preview box, not left to break it (final review)
- text page: an already-doubled || in a custom template still doubles each pipe (final review)
- text page: a colored dispel word's |cff...|r run survives escapeStrayPipes intact (final review)
- text page: Text carries the three dispel-type options, all off, each dimmed until it can show (feedback #7, item 5)
- text page: Size to fit leads Size; while it is on Width and Height dim under a note, and say why
- text page: /am set container.text.autoSize reaches the same seam
- text page: Text carries the Glow subgroup between the font block and Countdown, in order (TG-03)
- text page: the glow's rows dim while it is off, the toggle and the color pair excepted (TG-03)
- text page: /am set container.text.glow... reaches every glow row through the one seam (TG-03)

### test_pages_tabs.lua (6)

- tabs: every page and section draws its tab keys and labels in order
- tabs: a container switch that takes the active tab away heals the strip to its first tab
- tabs: the Filters page draws the engine's warnings above the tab's rows
- tabs: with no containers General keeps its tabs and Containers offers its General section alone
- tabs: the Containers page's band holds the picker and New container, out of the tab body
- tabs: re-rendering Filters and Containers ten times each leaves the live Dropdown and Button counts flat

### test_pages_rail.lua (20)

- sections: each style section's gate is derived from its style, on both builds (Diagnostics' inert split)
- rail: Containers draws General, Filters, Layout and the selected container's own style, in that order
- rail: every section draws a tooltip on its entry
- rail: the page opens on General, its one General tab under the band, beside a 120px rail
- rail: the draw order is PageBanner, NavRail, TabStrip
- rail: a rail click draws that section's strip and rows under the same band
- rail: each section keeps its own tab: Filters, Categories, Layout, back to Filters lands on Categories (smoke PANEL-12)
- rail: a Style change heals an active style section to the new style's entry; other sections stay (smoke PANEL-11)
- rail: choosing a container of another style in the band moves Bars to Icons
- rail: with no containers the rail lists General alone, which says how to make one
- rail: a former sub-page key opens Containers on that section, drawn on the next show (smoke LAYOUT-6)
- rail: a style key the container is not drawn in opens Containers and moves nothing; Containers keeps the section
- rail: SelectTab on a section key selects the section and its tab; on the General page it is the library's
- rail: selecting a section is refused in combat and moves nothing
- rail: Defaults restores only the active section's rows for the selected container (smoke PANEL-13)
- rail: the Defaults tooltip names the section on screen and the kept name
- new container: from Bars -> Time text, New container lands on General/General on the new container
- new container: the section left keeps its tab: back to Bars reopens Time text
- new container: with no containers, New container lands on General/General on the one it made
- new container: /am new with the page on screen lands on General/General too, and opens nothing

### test_pages_about.lua (3)

- about: the landing page lists every slash command, in /am help's own words
- about: the Notes line is read from this addon's TOC when the page is drawn
- about: the logo is this addon's own art, shipped as a texture the client can load

### test_pages_profiles.lua (3)

- profiles: the page registers this database's AceDBOptions table under its own app name
- profiles: every render re-opens the dialog into the one container it built
- profiles: without AceConfigDialog the page opts out instead of failing on first show

### test_envsetup.lua (4)

- env: NS.Meta reads this addon's own manifest, by its folder name, on both arms
- env: the version is the TOC's where it can be read, and the fallback constant where not
- env: an empty TOC version falls back like an absent one, on both arms
- env: the version is never nil — '?' when neither the TOC nor the constant answers

### test_poolsetup.lua (4)

- pool: the live seam is the library's own pool, not the fallback
- pool: the fallback carries every member the preview calls
- pool: a released placeholder is reused rather than made again, on both arms
- pool: a re-dressed preview gets every placeholder back in the slot it held, on both arms

### test_defaults.lua (31)

- defaults: every starter container is a valid container whose every override the template knows
- defaults: every category carries what its kind needs, and a label and description
- defaults: IsSpellCategory names exactly the spells-kind categories of BOTH aura types
- defaults: every shipped category answers its own aura type through AuraTypeOf, by def and by key
- defaults: AuraTypeOf is total — nil for an unknown key and for anything that is not a definition
- defaults: CC Loss of Control, CC Root and CC Snare ship as non-empty HARMFUL spell lists of positive integer ids
- defaults: the CC lists are declared ABOVE crowdControl, the Blizzard token they refine
- defaults: uncategorized is declared LAST in both Cat.HELPFUL and Cat.HARMFUL (U-1, fix round 3)
- defaults: every leaf of the container template is edited by a settings row or is a spell set
- defaults: every profile default is a settings row, a spell set or the registry's own bookkeeping
- defaults: every dropdown's default is one of its choices
- defaults: every slider's default lies inside its range
- defaults: the dispel palette covers every dispel type, and the profile holds its own copy
- defaults: spell lists and dispel colors are profile-wide, never a container's (schema v2)
- defaults: one Healing category holds both retired healing lists, where Core healing was
- defaults: a container draws in the Medium strata, the default UI's own layer (X-3)
- defaults: the global schema stamp defaults to 0, never the current version
- defaults: StatesShowing hides every buff category but the ones named, and leaves the debuff ones at Show
- defaults: no shipped category key sits in the reserved 'user' namespace
- defaults: SanitizeUserName strips the escape character and control characters, trims and caps
- defaults: NewUserKey is namespaced and terminates against a generator that always collides
- defaults: the key generator is the client's own, not the shared unseeded math.random
- defaults: a user category materializes among the spell lists, above Weapon enchants, Uncategorized still last
- defaults: schema order tracks Cat.For order per aura type, user categories included
- defaults: a user category's name is unrouted by design, and its description is not
- defaults: a sync canonicalizes a stored user name in the store, not only at the draw
- defaults: a corrupt user record is skipped and left on disk, never coerced
- defaults: a record outside the reserved namespace cannot hijack a shipped category
- defaults: a user category's name is shown as typed even when it is a shipped locale key
- defaults: userCategoryOrder is reconciled the way containerOrder is
- defaults: the RAID-token row says it means castable OR dispellable, as Blizzard defines it

### test_presets_data.lua (27)

- presets: counts
- presets: advanced matches its source
- presets: every category key exists on this client
- presets: placement at 768/1080/1440 x 16:9, 16:10, 21:9, 4:3, 5:4
- presets data: side stacks sit on the lower base
- presets data: side stacks grow up from their base
- presets data: both towers in the owner's 2026-11-23 order
- presets data: the corner group ends the cluster, Player buffs at least 10 in
- presets data: the call-outs are centered and colored like the owner's
- presets data: the call-out block takes the largest font that fits under the picker's top
- presets data: the call-out rect is what the applied containers fill in test mode, unlocked
- presets: members chain
- presets: advanced stacks follow the mockup
- presets: the layout narrows across only on a narrow screen
- presets: scale fallback
- presets: icons variant
- presets: names follow the data
- presets: intermediate's target cooldowns merge Advanced's two
- presets: healer's category states (spec 3.1)
- presets: a build is a fresh copy
- presets: a role that shows only some categories hides the player's own
- presets data: the call-outs carry the owner's glow exactly
- presets data: focus roles form their own screen-placed stack
- presets data: no bars container is laid out horizontally after Apply
- presets data: the focus stack stays clear of the far stack beyond twice the snap radius
- presets data: the focus, far and Player debuffs left edges line up
- presets data: the focus stack's snap range holds only the recorded targets

### test_presets_cluster.lua (13)

- presets data: Player debuffs attaches by its top right to Player buffs' top left
- presets data: the target column sits 104 left of the focus column
- presets data: the target stack's base is on the far stack's bottom line and its test-mode top near Player debuffs' top
- presets data: bars are 240 wide on every screen
- presets data: the far pair hangs Target debuffs (all) under Target buffs (all)
- presets data: Realize refuses a forward attach whose parent took another id
- presets data: every bar container is as wide as Player cooldowns
- presets data: the call-out block's overlap with the target column is the recorded one
- presets data: the player column reaches 14 into the call-out column
- presets data: the target column mirrors the player column where the cluster fits
- presets data: the cluster moves left just enough to fit on narrower screens
- presets data: the call-out block starts at about the picker's top
- presets data: Advanced on the owner's screen is their SmokeTest profile

### test_presets_look.lua (5)

- presets data: built debuff bars color by dispel type, owner-colored roles by one color
- presets data: owner one-color roles stay static after Apply, other debuff bars stay dispel
- presets data: Player buffs, short keeps the template's blue
- presets data: bar backgrounds are 50% opaque
- presets data: names are numbered 1..N in the owner's order

### test_database_restack.lua (13)

- v23: the frozen names are the v22 builder's, and the new order the current builder's
- v23: a v22 Advanced, Intermediate, Healer and Simple become what the presets build now
- v23: the frozen v22 placement is the v22 builder's on every screen
- v23: a head the player moved stays where they put it
- v23: the far pair re-anchors only while it is the v22 pair
- v23 alone is the step a v23 build ran; v24 finishes from there
- v23: a profile the current presets built is left as it is
- v23: what the player changed stays, field by field
- v23: a width written on another screen, or with no screen to read, stays
- v23: a tower the player rebuilt keeps its order and its numbers
- v23: an untouched seed stays untouched for the first-run picker
- v23: the ladder runs it over every stored profile on the parent's size
- v24: an account a v23 build already stamped runs v24 alone

### test_preset_icon_time.lua (7)

- preset icon time: every icon container a preset builds hides its time text
- preset icon time: applied, the far pair stores Show off; a hand-made icon container keeps it on
- v25: hides the time text on every icon container an older preset wrote
- v25: matches the v22 builder's numbering
- v25: matches the first numbered builder's names, one digit and two
- v25: leaves bars, hand-made, renamed and explicitly hidden containers alone
- v25: idempotent, and the ladder runs it once over every stored profile

### test_presets_apply.lua (11)

- apply: replace simple
- apply: replace empty
- apply: add empty refused
- apply: an unknown preset, style or mode is refused and changes nothing
- apply: add mode chains to new ids
- apply: advanced creates two categories
- apply: advanced re-apply reuses categories
- apply: advanced hides a second category of the same name where it hides the others
- apply: ResolveCustom reuses only a category of the same aura type, by name in any case
- apply: refused in combat
- apply: only the registry writers write

### test_presets_batch.lua (4)

- presets batch: Apply of the Advanced preset syncs, primes and announces once
- presets batch: a preview's swap restores and writes as one change each
- presets batch: a write that fails part-way still announces what it did
- presets batch: ContainerManager.Batch nests, raises through, and announces at the outer end

### test_presets_preview.lua (20)

- preview: snapshot and restore exact
- preview: swap keeps the first snapshot
- preview: keep after swap carries only the kept preset's categories
- preview: keep replace drops snapshot and test mode off
- preview: keep add restores then adds
- preview: an apply over a preview ends it first, and the applied preset survives
- preview: an apply over a preview is refused whole in combat
- preview: an unknown preset is refused before a snapshot is taken
- preview: refused in combat, and ending it waits for combat
- preview: stale snapshot restores at login
- preview: a stale snapshot in a profile not in use is restored at login too
- preview: profile change restores the old profile first
- preview: a profile reached with a stale snapshot restores it
- preview: combat ends preview with restore
- preview: combat under secrecy keeps the preview until combat ends
- preview: categories the preview created are removed
- preview: RestoreSnapshot is the registry writer's, and the preset module writes no registry field
- preview: the category half of a restore is the category registry's writer
- preview: an in-play restore puts the spell edits back through the seam, exactly
- preview: a category restore into a profile not in use writes it and syncs nothing

### test_presets_seed.lua (8)

- seed: new profile gets simple
- seed: the seeded containers are what applying Simple (Bars) writes
- seed: PrepareProfile seeds Simple from the profile's own counter
- seed: the retired starter set is gone
- seed: migrated profile marked seen
- seed: fresh install not marked seen
- seed: the v19 step is idempotent and keeps a stored false on an unseeded profile
- seed: the account latch needs no migration step

### test_presetpicker.lua (54)

- picker: due on new profile only
- picker: the latch is a settings row, written through the seam
- picker: shows before skin picker
- picker: the footer names the General page's Presets tab, and the body says the skin picker is next
- picker: every footer line the window can show fits the footer's single line
- picker: the footer is the library's W.Footer, FOOTER.HEIGHT tall, the buttons ending above it
- picker: a profile that has seen it arms the skin picker's start as before
- picker: an existing profile sees the picker once per account
- picker: closing it by any route marks it shown for every profile
- picker: a brand-new install does not see it twice
- picker: combat holds it until it can show
- picker: an existing player's containers stay unless they apply and confirm
- picker: the account latch is a global row, written through the seam
- picker: the window is a movable, clamped DIALOG, closed by Escape
- picker: pick previews, close restores, latch set
- picker: Escape restores like Not now
- picker: apply keeps
- picker: Apply with nothing picked keeps what the profile holds
- picker: empty previews an empty screen and applies no containers
- picker: Not now after an Empty preview puts the player's containers back
- picker: every pick turns test mode on and unlocks, whatever the buttons were set to
- picker: refused in combat holds
- picker: on demand it asks before replacing the player's containers
- picker: a profile event takes it down with a restore, then offers it to the new profile
- picker: HidePresetPicker restores, unmarked
- picker: a first-run Apply asks once the player has made a container
- picker: an edited seed asks too, and an untouched one survives a reload
- picker: a profile with no seed record always asks
- picker: /am preset simple with the first-run window up is the player's close
- picker: /am preset with the window up offers the skin picker on a Cancel too
- picker: /am preset with the window down leaves the latch alone
- picker: showing re-raises a shown StaticPopup
- picker: a pick made under the confirm still applies what the confirm named
- picker: combat under the confirm restores, and the answer still applies
- picker: Not now under the confirm takes the confirm down with it
- picker: a profile event takes an open preset confirm down unanswered
- picker: opens where the skin picker does
- picker: the call-out block starts at the picker's top for every preset
- picker: opening unlocks and remembers the lock
- picker: the lock button flips the lock
- picker: the test button flips test mode, and turning it off ends a preview
- picker: its two buttons follow a switch made elsewhere, on every showing (AM-52)
- picker: apply leaves containers locked and test mode off
- picker: not now, close and escape put the lock back and test mode off
- picker: /am preset opens unlocked too
- picker: opening unlocks and turns test mode on, the first-run showing and /am preset alike
- picker: a hide this addon makes puts the lock back and test mode off
- picker: a profile switch puts the lock back in the profile it opened on
- picker: a profile reset under the window keeps the reset's lock
- picker: /am preset <name> with the window up puts the lock back and test mode off
- picker: a container dragged under the preview keeps its drop on Apply
- picker: a logout with the window up writes back the lock it found
- picker: after a /reload with the window up, Not now leaves the containers locked
- picker: every close prints the unlock hint once

### test_fade.lua (17)

- fade: General draws the Window tab after Dispel colors and before Skin
- fade: the Window tab's three fade rows write general.fade, fadeIn and fadeOut, on, 0.2 s and 0.2 s
- window tab: Tool window scale is the fourth row, 0.5 to 2, default 1
- window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale
- window tab: a new Tool window scale reaches the open debug console at once
- fade: the library reads this profile's Window settings, and the sliders gray while the fade is off
- fade: the General page's Defaults puts the Window rows back
- fade: the preset picker fades in to full alpha
- fade: a close fades the preset picker out, then hides it, and the close runs once
- fade: showing the preset picker while it fades out reverses the fade, and a later Escape still closes it
- fade: 0 s and the fade switched off show and hide the preset picker at once
- fade: a container hides at once on the stand-down and fades in to its opacity on the stand-up
- fade: an opacity change during a container's fade-in moves where it ends, not where it is
- fade: a container is not shown or faded under combat lockdown, and its stand-up waits for the end
- fade: /am test fades each container's placeholders in through their holder, under the anchor (TS2-1)
- fade: test mode off hides the placeholders at once, mid-fade, and a new start fades in from nothing (TS2-1)
- fade: test mode held across a stand-down comes back with the stand-up's fade, once, at its opacity (TS2-3)

### test_presetpicker_titlebar.lua (12)

- preset picker title bar (ka0s): every control has a tooltip, in gtip.title, above it
- preset picker title bar (ka0s): the settings mark rests in icon.tint and lights text.link
- preset picker title bar (ka0s): the close rests in icon.tint and lights close.hot
- preset picker title bar (azeroth): every control has a tooltip, in gtip.title, above it
- preset picker title bar (azeroth): the settings mark rests in icon.tint and lights text.link
- preset picker title bar (azeroth): the close rests in icon.tint and lights close.hot
- preset picker title bar: Azeroth's close colors differ from Ka0s Default's, so the cases above can tell them apart
- preset picker title bar: the marks are HeaderButtons', left to right settings · close, in the corner
- preset picker title bar: the settings mark closes the picker as Not now does, then opens the settings
- preset picker title bar: the client's OnHide on the settings click closes the picker once
- preset picker title bar: the settings mark leaves the skin picker due, and Not now still offers it
- preset picker title bar: a Core with no close still gets both marks on HeaderButtons, not overlapping

### test_presetpicker_selected.lua (3)

- preset picker selected: under every shipped skin the selected preset paints W.SelectedColor, gold, apart from the rest
- preset picker selected: Azeroth's selection is Ka0s Default's gold, and it follows a new pick
- preset picker selected: the picker's rows carry no value color for the selection to fight

### test_presetpicker_loading.lua (7)

- picker loading: a pick shows the loading state until the preview has landed
- picker loading: Apply while the preview lands keeps it, and the containers still finish
- picker loading: picks faster than the debounce fold into one trailing preview of the last
- picker loading: a pick after the debounce window previews at once
- picker loading: closing the window drops a pending pick
- picker loading: four picks 0.1 s apart build the first and the last only
- picker loading: four picks 0.25 s apart build the first and the last only

### test_timing.lua (5)

- timing: NS.OpenTimer judges a label's first time as an open, later ones as transitions
- timing: the picker's open and a pick each write a timing line
- timing: test mode on, FULL and off, and a preset Apply each write a timing line
- timing: a test-mode call that switches nothing writes no line
- timing: the long-frame watch is wanted and the diagnostics report carries a timing section

### test_pages_presets.lua (12)

- presets tab: listed on the General page after Master controls
- presets tab: gone from the Containers page
- presets tab: drawn with no containers too
- presets tab: no empty option
- presets tab: pick previews
- presets tab: apply replace confirms and keeps
- presets tab: add keeps player containers
- presets tab: apply with nothing previewed applies the selection
- presets tab: leaving the tab restores
- presets tab: panel hide restores
- presets tab: a preview the tab did not start is not its to end
- presets tab: refused in combat

### test_perf.lua (8)

- perf: every declared bucket is reached by a real bracket
- perf: a dormant probe notes nothing
- perf: suspend makes the addon inert without a reload, and resume restores it
- perf: suspend holds a queued apply until resume
- perf: the buckets are declared in report order, and only the per-container apply nests
- perf: suspend and resume log to the console whatever the debug flag says
- perf: resume re-registers exactly the lifecycle events suspend took away
- perf: without the library, /am perf answers one honest line

### test_debuglogsetup.lua (9)

- debuglog: enabling logging writes the [Init] summary — name, version, schema, profile and container count
- debuglog: the flag is NS.State.debug itself — the sink and IsEnabled read it live
- debuglog: the chat acknowledgment goes through the addon's tagged printer; the console brackets both ends
- debuglog: showing or hiding the console refreshes open panels, so the Master controls row follows it
- debuglog: the Debug console row shows and hides the window and never touches the logging flag
- debuglog: Reset all closes an open console, because the console row carries a default
- debuglog: without the library, SetEnabled still flips the flag and acks, and says once that the window is gone
- debuglog: without the library the diagnostics members answer with one honest line and write nothing
- debuglog: without the library the console row is honest — never checked, and its tooltip says why

### test_locale.lua (10)

- locale: every L[...] subscript in the source is defined in enUS.lua
- locale: every key enUS.lua defines is used somewhere in the source
- locale: no key is defined twice in enUS.lua
- locale: every enUS value is its own key, so the English build shows the source string
- locale: every string routed by value has its key — Constants labels, categories, filter warnings
- locale: every value is ASCII, the em dash and the ellipsis excepted (T-1, widened 2026-10-24)
- locale: T-1 allows only the em dash and the ellipsis, nothing else non-ASCII
- locale: the three buttons that open a confirmation end in the ellipsis (options-ui-§21)
- locale: no library-missing line joins a routed fragment
- locale: no string a player reads names a retired sub-page; they are sections now (#23)

### test_docs.lua (7)

- README.md carries no angle-bracket argument placeholders
- every Tier 2 documentation-map row agrees with docs/
- every .md under docs/ appears in the documentation map
- docs: every file:line citation names an existing file and a non-blank line inside it
- docs: no file:line citation lands on a comment-only or blank line
- docs: every file:line citation sits within 3 lines of a name its own sentence gives in backticks
- docs: schema.md's `text` section names every leaf of NS.CONTAINER_TEMPLATE.text

### test_sample_names.lua (2)

- sample names: the scan is falsifiable, a planted Sample or Mock person is caught
- sample names: no Sample or Mock person literal lives outside tests/ (libs/ and frozen docs aside)

### test_prose.lua (19)

- prose: no authored file carries a British spelling from localization-§5's published list
- prose: the gate carries localization-§5's two lists whole, and nothing of its own
- prose: the exclusions this repository declared suppressed 27 of 335 tracked authored file(s), by: docs/spell-research/ [skipDirs in tests/prose_waivers.lua] (27): docs/spell-research/2026-09-20/ANALYSIS.md, docs/spell-research/2026-09-20/DIFF.md, docs/spell-research/2026-09-20/SOURCES.md, and 24 more (list bounded)
- prose: no path this repository narrows the gate by is loaded by a TOC
- prose: every path this repository narrows the gate by is one .pkgmeta keeps out of the zip
- prose self-test: the carve-out suppresses the named generated folder, and only it
- prose self-test: a path the carve-out does not name is not covered by one that looks like it
- prose self-test: a carve-out that is not a set of path strings is a failure, not a silence
- prose self-test: a TOC's file lines are read as paths, and its directives and comments are not
- prose self-test: a .pkgmeta's ignore block is read, and the keys around it are not
- prose self-test: an ignore entry covers a path exactly, by folder, and by wildcard
- prose self-test: the carve-out admits a generated dump and refuses a file the TOC loads
- prose self-test: a waiver-file exclusion meets the same two refusals as the carve-out
- prose self-test: each list is refused on the matching rule its own scan uses
- prose self-test: the scan and the refusals read the added exclusions through one reader
- prose self-test: a narrowing is refused by what it suppresses, not by how it is written
- prose self-test: the disclosure names what each entry suppressed, and says when it is bounded
- prose self-test: the seed-research, test-sim and settings-rework bundles are skipped, docs/testing.md is not
- prose self-test: a malformed waived is a failure, not a silence

### test_surface_parity.lua (12)

- parity: the Core stub publishes everything core/CoreSetup.lua publishes live
- parity: the DebugLog stub carries every member the addon calls
- parity: the Options stub carries every helper the host calls, off the load path as a no-op
- parity: the Bus stub carries every LibKa0s-Bus-1.0 member the addon calls
- parity: the Compat arms carry every LibKa0s-Compat-1.0 member the addon wires
- parity: the Slash stub carries every dispatcher member the addon calls
- parity: the Slash stub's refusal line is the library's own format, byte for byte
- parity: the degraded Skin facade answers every name the live facade carries
- parity: the degraded facade's Escape writes the live facade's bytes for every owner color token
- parity: each host-copy skin token is the live library's Ka0s Default value
- parity: the Skin seam publishes the same NS members on both paths
- parity: the degraded facade answers the owner tokens' Ka0s Default values

### test_vendor_sync.lua (3)

- libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles
- tests/_kit is the test kit that shipped with that release
- the automated-test runner is recorded executable (100755)

### test_lintconfig.lua (5)

- lintconfig: .luacheckrc sets no top-level ignore
- lintconfig: .luacheckrc switches no warning class off wholesale
- lintconfig: every files[...] ignore is narrowed to a file or a name
- lintconfig: no source file carries a bare inline luacheck ignore
- lintconfig: every read_globals name is referenced as a global by some authored file

### test_eol.lua (2)

- eol: every tracked file carries the terminator .gitattributes declares for it
- eol: .gitattributes is line-endings-§5's canonical body for this repo kind

### test_layout_cap.lua (13)

- layoutcap: every authored file over the 1500-line cap is named in the census
- layoutcap: no census row outlives the breach it records
- layoutcap: every over-cap census row carries one of layout-§1's three terminal states
- layoutcap: the census and the exempt set agree about which paths were exempted
- layoutcap: an empty census is written as a result rather than left standing empty
- layoutcap self-test: the parser reads the census nested under the register, and stops there
- layoutcap self-test: a census outside its register, or at the wrong level, is not read
- layoutcap self-test: an over-cap file missing from the census is reported, and an exempt one is not
- layoutcap self-test: a census row that outlives its breach is reported
- layoutcap self-test: an over-cap row that names no terminal state is reported
- layoutcap self-test: the census and the exempt set are held to naming the same paths
- layoutcap self-test: a census that states nothing is told apart from one that states none
- layoutcap self-test: the exempt set takes folders as well as paths

### test_diagnostics_contract.lua (9)

- diagnostics contract: both forms run the report
- diagnostics contract: the debug word is matched in any case
- diagnostics contract: both markers carry the brand and the end counts the report
- diagnostics contract: the report appends after what the console already holds
- diagnostics contract: the report lands with logging off and turns it on for the session
- diagnostics contract: an addon that opts out lands the report and leaves logging off (skipped: this addon keeps the default (Kit.diagnostics.enablesLogging is not false), so its report turns logging on; the case above holds it)
- diagnostics contract: with logging already on, the report writes no second enable line
- diagnostics contract: both forms run while the addon is disabled
- diagnostics contract: no other name runs the report

### test_lizard_sighted.lua (9)

- lizard sighted: every hazard lizard loses a function over is neutralized
- lizard sighted: fields, strings, comments and look-alike names come through unchanged
- lizard sighted: a method definition is rewritten to its dot form with self
- lizard sighted: no line is added or removed, CRLF included
- lizard sighted: a multi-line loop header keeps its line count
- lizard sighted: countFunctions counts the keyword, not strings, comments or longer names
- lizard sighted: listedCounts reads the per-file table, once per file
- lizard sighted: parity names every file whose counts differ, and only those
- lizard sighted: lizard lists every function of a hazard fixture once it is sanitized

### test_skin_values.lua (3)

- skin values: every host row carries its file, substring, why and a cause id or kit row category
- skin values: no typed value outside the kit's categories and the host's rows
- skin values: the check is falsifiable, a planted value of each shape is reported

### test_skin_switch.lua (46)

- skin switch: the check is falsifiable, a surface that redraws a literal is reported
- skin switch: the check is falsifiable, a bar whose texture never moves is reported
- skin switch: a bar's fill changes
- skin switch: a bar's background changes
- skin switch: a bar's border, Show border on changes
- skin switch: a bar's border, Show border off changes
- skin switch: a bar's name changes
- skin switch: a bar's time changes
- skin switch: a bar's stacks changes
- skin switch: the icon beside a bar's border changes
- skin switch: an icon's border changes
- skin switch: an icon's time changes
- skin switch: an icon's stacks changes
- skin switch: the icon beside a text line's border changes
- skin switch: a bar's gloss changes
- skin switch: a text line's pieces changes
- skin switch: a text line's glow changes
- skin switch: a text line's glow changes with the Scope ignored
- skin switch: the name label changes
- skin switch: the name label changes with the Scope ignored
- skin switch: a drag strip's edge changes
- skin switch: a drag strip's edge changes with the Scope ignored
- skin switch: a drag strip's tooltip changes
- skin switch: a drag strip's tooltip changes with the Scope ignored
- skin switch: a drag strip's TEST tag changes
- skin switch: a drag strip's TEST tag changes with the Scope ignored
- skin switch: the unlocked outline changes
- skin switch: the unlocked outline changes with the Scope ignored
- skin switch: the frame picker's outline and name changes
- skin switch: the frame picker's outline and name changes with the Scope ignored
- skin switch: the preset picker window changes
- skin switch: the preset picker window changes with the Scope ignored
- skin switch: the drag-to-attach mark changes
- skin switch: the drag-to-attach mark changes with the Scope ignored
- skin switch: the Unit dropdown's values changes
- skin switch: a settings page's muted note changes
- skin switch: a plan warning's line changes
- skin switch: the Filters section's link changes
- skin switch: a settings tooltip's line changes
- skin switch: the Aura type dropdown's values changes
- skin switch: the Style dropdown's values changes
- skin switch: a spell category's (yours) mark changes
- skin switch: the Layout page's attached note changes
- skin switch: the Layout and Text pages' gray changes
- skin switch: the Text page's gold changes
- skin switch: the add box's not-an-aura tag changes

### test_client_globals.lua (3)

- client globals: no call of a global a client lacks
- client globals: every allowlist row has a reason and a finding to excuse
- client globals: the check is falsifiable, a planted bare call is flagged for both clients

### test_toc_paths.lua (2)

- toc paths: every core/modules/settings path a TOC comment names exists
- toc paths: the check is falsifiable, a planted stale path fails and a live one passes

### test_foreverdb_loads.lua (3)

- foreverdb loads: no addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself
- foreverdb loads: every allowlist row has a path, a reason and a load to excuse
- foreverdb loads: the check is falsifiable, a planted load is flagged and a comment is not

## Totals

| Suite | Cases |
|-------|------:|
| test_loadorder.lua | 10 |
| test_setups.lua | 16 |
| test_launcher.lua | 30 |
| test_launcher_skin_entry.lua | 1 |
| test_database.lua | 56 |
| test_database_steps.lua | 17 |
| test_database_categories.lua | 28 |
| test_migrations.lua | 32 |
| test_schema.lua | 38 |
| test_schema_paths.lua | 38 |
| test_settings_pin.lua | 1 |
| test_settings_words.lua | 10 |
| test_filtercompiler.lua | 62 |
| test_filtercompiler_uncategorized.lua | 23 |
| test_filtercompiler_categories.lua | 9 |
| test_filterviews.lua | 14 |
| test_filterviews_situations.lua | 13 |
| test_situations_settings.lua | 11 |
| test_unitfilter_settings.lua | 7 |
| test_container.lua | 52 |
| test_container_views.lua | 21 |
| test_container_situations.lua | 16 |
| test_container_zones.lua | 8 |
| test_container_unitfilter.lua | 14 |
| test_container_visibility.lua | 6 |
| test_container_twins.lua | 32 |
| test_containermanager.lua | 42 |
| test_containermanager_queue.lua | 13 |
| test_containermanager_slices.lua | 5 |
| test_compat.lua | 35 |
| test_clients.lua | 9 |
| test_categories_clients.lua | 12 |
| test_secrets.lua | 6 |
| test_bus.lua | 8 |
| test_state.lua | 2 |
| test_lifecycle.lua | 19 |
| test_anchors.lua | 51 |
| test_anchors_handle.lua | 29 |
| test_anchors_tooltip.lua | 5 |
| test_anchors_seam.lua | 10 |
| test_anchors_edges.lua | 14 |
| test_anchors_hang.lua | 11 |
| test_emptywatch.lua | 32 |
| test_fontprimer.lua | 32 |
| test_enchantreset.lua | 23 |
| test_redraw.lua | 14 |
| test_anchors_close.lua | 6 |
| test_anchors_settings.lua | 5 |
| test_anchors_label.lua | 23 |
| test_anchors_strip.lua | 7 |
| test_anchors_teststrip.lua | 10 |
| test_anchors_place.lua | 13 |
| test_anchors_column.lua | 21 |
| test_anchors_points.lua | 18 |
| test_anchors_steady.lua | 8 |
| test_anchors_collapse.lua | 9 |
| test_anchors_width.lua | 11 |
| test_anchors_snap.lua | 31 |
| test_anchors_drag.lua | 21 |
| test_anchors_attach.lua | 22 |
| test_anchors_mark.lua | 8 |
| test_anchors_drop.lua | 25 |
| test_texttemplate.lua | 26 |
| test_style.lua | 38 |
| test_style_borders.lua | 23 |
| test_castaura.lua | 7 |
| test_timedspells.lua | 22 |
| test_style_bars.lua | 64 |
| test_style_icons.lua | 32 |
| test_style_text.lua | 48 |
| test_style_text_icon.lua | 8 |
| test_style_text_autosize.lua | 18 |
| test_style_text_glow.lua | 27 |
| test_preview.lua | 38 |
| test_preview_stepped.lua | 10 |
| test_preview_warm.lua | 5 |
| test_preview_currency.lua | 3 |
| test_render_coverage.lua | 3 |
| test_blizzardframes.lua | 8 |
| test_framepicker.lua | 16 |
| test_layers.lua | 8 |
| test_disabled.lua | 23 |
| test_slash.lua | 34 |
| test_slash_verbs.lua | 64 |
| test_diagnostics.lua | 50 |
| test_diagnostics_situations.lua | 4 |
| test_bulklog.lua | 20 |
| test_debug_coverage.lua | 11 |
| test_debug_coverage_flows.lua | 25 |
| test_debug_library_lines.lua | 11 |
| test_optionssetup.lua | 22 |
| test_options_descriptor.lua | 20 |
| test_pages_general.lua | 38 |
| test_skinsetup.lua | 21 |
| test_skin_surfaces.lua | 6 |
| test_skin_hud.lua | 12 |
| test_skin_flip.lua | 32 |
| test_defaults_v17.lua | 7 |
| test_defaults_v22.lua | 7 |
| test_skin_border.lua | 10 |
| test_skin_fix.lua | 7 |
| test_skin_flags.lua | 7 |
| test_skin_glow_restore.lua | 6 |
| test_skin_outline.lua | 12 |
| test_skin_verb.lua | 6 |
| test_skin_picker.lua | 29 |
| test_glyphs.lua | 1 |
| test_pages_general_categories.lua | 32 |
| test_save_boxes.lua | 33 |
| test_pages_general_spells_page.lua | 4 |
| test_pages_containers.lua | 35 |
| test_pages_filters.lua | 40 |
| test_pages_flush_notes.lua | 6 |
| test_pages_stray_rows.lua | 2 |
| test_settings_refuse_combat.lua | 7 |
| test_pages_filters_overrides.lua | 19 |
| test_pages_situations.lua | 12 |
| test_pages_layout.lua | 53 |
| test_pages_bars.lua | 16 |
| test_pages_icons.lua | 7 |
| test_pages_text.lua | 35 |
| test_pages_tabs.lua | 6 |
| test_pages_rail.lua | 20 |
| test_pages_about.lua | 3 |
| test_pages_profiles.lua | 3 |
| test_envsetup.lua | 4 |
| test_poolsetup.lua | 4 |
| test_defaults.lua | 31 |
| test_presets_data.lua | 27 |
| test_presets_cluster.lua | 13 |
| test_presets_look.lua | 5 |
| test_database_restack.lua | 13 |
| test_preset_icon_time.lua | 7 |
| test_presets_apply.lua | 11 |
| test_presets_batch.lua | 4 |
| test_presets_preview.lua | 20 |
| test_presets_seed.lua | 8 |
| test_presetpicker.lua | 54 |
| test_fade.lua | 17 |
| test_presetpicker_titlebar.lua | 12 |
| test_presetpicker_selected.lua | 3 |
| test_presetpicker_loading.lua | 7 |
| test_timing.lua | 5 |
| test_pages_presets.lua | 12 |
| test_perf.lua | 8 |
| test_debuglogsetup.lua | 9 |
| test_locale.lua | 10 |
| test_docs.lua | 7 |
| test_sample_names.lua | 2 |
| test_prose.lua | 19 |
| test_surface_parity.lua | 12 |
| test_vendor_sync.lua | 3 |
| test_lintconfig.lua | 5 |
| test_eol.lua | 2 |
| test_layout_cap.lua | 13 |
| test_diagnostics_contract.lua | 8 |
| test_lizard_sighted.lua | 9 |
| test_skin_values.lua | 3 |
| test_skin_switch.lua | 46 |
| test_client_globals.lua | 3 |
| test_toc_paths.lua | 2 |
| test_foreverdb_loads.lua | 3 |
| Skipped | 1 |
| **Total** | **2818** |
