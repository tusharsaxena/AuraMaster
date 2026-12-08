# Forever probes — Ka0s Aura Master

The in-game facts the WoW Forever port leaves open: whether each Blizzard **token** and aura **flag**
category ever matches an aura on WoW Forever (design §3.4 under owner ruling 4,
`docs/superpowers/specs/2026-11-14-auramaster-forever-port-design.md`). The aura engine and its
documentation are the same on both clients, but the tokens are engine strings the documentation does
not list, so the answer can be seen only in game (`docs/known-limitations.md`, *On WoW Forever the
token and flag categories are unmeasured*). Each probe says what to do, what to read and **what the
code assumes today**, so a different answer is a finding and not a surprise.

Run them on the WoW Forever client (build 1.60.1 or later) and record the answer on the probe's
`Result:` line with the date and the client build. These are the owner's to run; an agent never fills
a result. The steps are the smoke checks FOREVER-6 to FOREVER-10 (`docs/smoke-tests.md`, *WoW
Forever*), and one session answers both: the smoke check's `Result:` records the run, and the line
here records what each category matched. An answered entry stays on this sheet as its record.

**The safe default, for every probe.** Every category stays on both clients: none is gated to Retail
until a probe shows it never matches. A category that never matches costs nothing but an empty row,
since it draws no aura; gating it is a data change (`clients = { "retail" }` on the category in
`defaults/Categories.lua`, through `ForClient`, clients-§4) made as a follow-up with the `Result:`
line below as its evidence. A result that contradicts the default becomes a finding in
`docs/forever-quirks.md` → *AuraMaster-specific quirks* (forever-quirks-§1).

There is no probe verb: each probe is a container set to one category alone, read by eye. Make the
container with `/am new` (`player buffs`, `player debuffs`, `target debuffs` or `target buffs`), and on
its Filters → Categories set every category to Hide but the one under test.

## Player buffs

**P1. Big defensives and External defensives (`BIG_DEFENSIVE`, `EXTERNAL_DEFENSIVE`; FOREVER-6).** On
a player buff container set only **Big defensives (Blizzard)** to Show. On a warrior pop Shield Wall;
on a paladin Divine Shield; on a mage Ice Block. Then set only **External defensives (Blizzard)** to
Show and have a paladin cast Blessing of Protection or Blessing of Sacrifice on you. Read: for each
spell, whether it draws. **Assumes:** both tokens match on Forever as on Retail; both rows stay on
both clients. Result:

**P2. Important (`IMPORTANT`; FOREVER-7).** On a player buff container and a target debuff container,
set only **Important (Blizzard)** to Show, and play through a few pulls and a dungeon boss. Read:
every aura it ever drew, or that it drew none. **Assumes:** the token matches on Forever; the row
stays on both clients. Result:

## Target debuffs

**P3. Crowd control (`CROWD_CONTROL`; FOREVER-8).** On a target debuff container set only **Crowd
control** (the Blizzard token row, not the CC spell categories) to Show. Polymorph a mob on a mage,
Hammer of Justice it on a paladin, Fear it on a warlock. Then the same with **CC Loss of Control**
alone on Show, for comparison. Read: for each spell, whether each row draws it. **Assumes:** the
token matches on Forever; the row stays on both clients, and the spell category CC Loss of Control,
which Forever's own lists fill, covers crowd control whatever the answer. Result:

## Player debuffs

**P4. Boss, Role and Priority debuffs (`isBossAura`, `isRoleAura`, `isPriorityAura`; FOREVER-9).** In
a dungeon with a boss that debuffs the party, on a player debuff container set only **Boss debuffs**
to Show, then only **Role debuffs**, then only **Priority**. Read: for each row, whether anything
drew during the boss fight, and what. **Assumes:** Forever's aura data sets the three fields; the
rows stay on both clients. Result:

**P5. The dispel, raid and source rows (`RAID`, `RAID_IN_COMBAT`, `RAID_PLAYER_DISPELLABLE`,
`DISPELLABLE`, `CANCELABLE`, `isStealable`, `isFromPlayerOrPlayerPet`; FOREVER-10).** On a player
debuff container, grouped with a healer, have a dispellable debuff put on you (a magic debuff from a
caster mob, a poison or a curse). Read: which of **Raid (you can dispel)**, **Raid in combat**,
**Dispellable by your group**, **Dispellable by anyone** and **Has a dispel type** draw it, each set
alone to Show. On the same container read **From non-players** against **From any player**, each set
alone to Show, on a debuff from a mob and on one from a player (a duel, such as a warlock's curse).
On a target buff container on a mob with a buff, read **Stealable / purgeable** and
**Castable/Dispellable by you** (a priest's Dispel Magic or a shaman's Purge as the class to test
with). On a player buff container, read **Cancelable** on any self buff. **Assumes:** every token and
field matches on Forever; every row stays on both clients. Result:
