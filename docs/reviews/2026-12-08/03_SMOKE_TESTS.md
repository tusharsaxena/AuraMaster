# AuraMaster — in-client smoke tests, 2026-12-08

Only what needs the game client goes here. The headless battery was run in the measurement block
of `01_FINDINGS.md`. After the changes land, re-run the gate once as pre-flight:
`lua tests/run.lua && KA0S_KIT_CLIENT=forever lua tests/run.lua && ~/.claude/dev-copilot/bin/ka0s-bounded luacheck . && python3 -m pytest -q tools/spell-research`.

## Pre-flight

- Interface `120105` (Retail) and `16001` (WoW Forever). Run every section on Retail, then repeat
  the sections marked **[both]** on Forever.
- Type `/console scriptErrors 1`. Keep BugSack installed if available.
- Turn on `/am debug` for the sections that read the console.
- Use a character with a target dummy nearby and at least two stored AceDB profiles.

## C-01: Test split (F-001, F-006)

Nothing to verify in the client: tests only. **Pass** when the pre-flight gate is green and the
README badge equals `docs/test-cases.md`'s Total.

## C-02: Transactional schema step (F-002) [both]

- **Setup:** back up `WTF/Account/<acct>/SavedVariables/AuraMaster.lua`. Keep two profiles
  (`Default`, `Alt`).
- **Steps:**
  1. Log out. In the file, set `["global"]["schemaVersion"] = 24`.
  2. In profile `Alt` only, set one preset icon container's `icons` to a string (`"x"`). This is a
     shape step v25 does not expect.
  3. Log in. Read chat.
- **Expected:** if v25 raises, exactly one line reads
  `Ka0s Aura Master: migration to schema v25 failed; your settings were left as they were. …`, and
  after `/reload` the file shows `Default`'s preset icon `time.show` values **unchanged** from the
  backup. If v25 does not raise on that shape, record "no raise", and the headless case from C-02
  stands as the evidence.
- **Pass/Fail:** pass when no profile changed on the failing login. Restore the backup afterward.

## C-03: Gated `[Filter]` line (F-003) [both]

- **Setup:** a target-buffs container with a spell list (the Advanced preset's Target cooldowns
  container will do).
- **Steps:**
  1. `/am debug` on. Target a friendly player, then a hostile NPC. Expect one `[Filter]` line, and
     it names the view.
  2. `/am debug` off (logging disabled). Repeat ten swaps.
  3. `/am debug` on again and open the console.
- **Expected:** step 1 logs the view change. The swaps in step 2 left no `[Filter]` lines and no
  errors, and the container still switched what it shows on each swap.
- **Pass/Fail:** pass when the container behavior is unchanged and lines appear only while logging
  is on.

## C-04: Secret guards (F-004)

- **Steps:** unlocked, with a Target debuffs container that uses a dispel-type list. Target a
  dummy carrying a Magic debuff (a hunter or priest friend can apply one), and watch the chain
  placeholder.
- **Expected:** the placeholder hides when the debuff is present and shows when it is absent, with
  no Lua error.
- **Pass/Fail:** pass when nothing errors. The secret path itself is covered headless.

## C-05: Unique names (F-005)

Nothing to verify in the client (a thousand containers is not a smoke scenario).

## C-06: Re-vendor (F-007), plus the cross-addon half [both]

- **Setup:** after the re-vendor, enable AuraMaster, LootHistory and TradeCraft together.
- **Steps:**
  1. `/reload`. Type `/am`, `/auramaster`, then each other roster addon's root, and confirm each
     reaches its own addon.
  2. Open Settings → AddOns. Confirm each addon appears exactly once, and each of AuraMaster's pages
     appears once.
  3. `/am diagnostics`. Confirm the report lands in the console with no error.
- **Pass/Fail:** pass when all three hold.

## Unverified in this review: hiding Blizzard's buffs on WoW Forever [Forever]

- **Steps:** General → hide Blizzard buffs on. Apply a weapon enchant (oil or poison).
- **Expected:** Blizzard's buff icons are gone, including the weapon-enchant icon.
  `modules/BlizzardFrames.lua:9` assumes enchants live inside `BuffFrame`, which this review could
  not confirm for Forever.
- **Pass/Fail:** record what Forever shows. A stray enchant icon becomes a finding in the next
  review.

## Regression

1. `/reload` cleanly on both clients. Check the login → `ADDON_LOADED` → `PLAYER_LOGIN` →
   `PLAYER_ENTERING_WORLD` order with no error.
2. Enter and leave combat with every container visible. Check that no `Interface action failed
   because of an AddOn` line appears.
3. `/am disable`, enter combat, leave, then `/am enable`. Containers come back from the current
   settings.
4. Switch profile (`/am profile Alt`), then switch back.
5. Open the settings panel and toggle one row on each page.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-01 | | | |
| C-02 | | | |
| C-03 | | | |
| C-04 | | | |
| C-05 | | | |
| C-06 | | | |
| Forever BuffFrame check | | | |
