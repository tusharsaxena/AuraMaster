# Analysis — WoW Forever re-validation, 2026-12-30 (build 1.60.1.71619)

The first re-run since the lists were derived on 2026-11-14 (`docs/spell-research/2026-11-14-forever/`,
build 1.60.1.70938). The bundle was frozen on 2026-12-30 and its open candidates went to the owner, who
ruled on them on 2026-12-31. Every ruling and its reason is in `RULINGS.md` (generated) and
`tools/spell-research/forever_rulings.json`. **The shipped ids are unchanged: 452, across the 15
`spells` categories.** `NS.CategorySeedsForever.EMPTY` is still empty, so no category is gated.

## What changed between the two builds

| Check | 1.60.1.70938 | 1.60.1.71619 |
| --- | --- | --- |
| CC buckets (`hardCC` / `ccRoot` / `ccSnare`) | 113 / 36 / 80 | identical: the same ids |
| Player pool | 4488 | 4489 |
| Candidates | 710 | 715 |
| Accepted / rejected | 452 / 258 | 452 / 263 |
| Retail entries with no Forever candidate | 266 | 276 |

The ten extra unmapped Retail entries are the ten ids Retail gained on 2026-11-15. Two belong to
Retail-only classes and seven have no Forever spell of that name. The tenth, Frenzied Regeneration, is
listed only for Forever's 22845, which applies no aura; its 22842 is mapped and ships.

## The five new candidates: all rejected

| Category | Id | Spell | Why |
| --- | --- | --- | --- |
| Offensive cooldowns | 10060 | Power Infusion | Ruled before this bundle was applied; it ships in Support |
| Defensive cooldowns | 428708 | Frenzied Regeneration | Granted only by a bracer rune (431458, then 431389). Runes are excluded (owner ruling of 2026-11-14). It is proposed now because Retail gained 22842 |
| Raid cooldowns | 1250468 | Tranquility | An NPC or unused copy: no skill line, talent, trigger or override gives it to a druid, it has no rank, and it heals 5 per tick against 87 for rank 1 |
| Healing | 1250468 | Tranquility | The same copy; the four real ranks ship in Raid cooldowns |
| Stances | 1250468 | Tranquility | The same copy, and a heal channel is not a stance |

No WoW Forever combat logs exist (issue #26), so these rest on the build data alone.

## The emitted files

- `defaults/Categories_Forever.lua`: the header, and the source note on 22842, which is now mapped
  from Retail's own entry instead of added by hand. No id moved.
- `defaults/CastToAura_Forever.lua`: the 134 rewrites keep their count, and the name-only choices go from 477 to 499.
  The new rows are mostly resurrection spells (Redemption, Ancestral Spirit, Revive, Resurrection). Windfury Totem now
  offers 8515, 10609 and 10612; the ids it offered before (8516, 10608, 10610) are casts in this build's table.

## Tool change in this run

`forever.py emit` did not write the last line of `defaults/CastToAura_Forever.lua`,
`NS.CastToAuraForever = nil`, which had been added to the file by hand on 2026-12-20 so that the client that
does not use the table can collect it. A re-emit would have dropped it. The emitter now writes the
line and its comment, and `test_forever.py` pins it.

## What a later run should re-check

- Everything the 2026-11-14 bundle's `ANALYSIS.md` lists for issue #26's combat-log run. None of it
  has been measured yet.
- **Tranquility 1250468.** If a later build gives it a skill line or a rank, it is a player spell and
  the ruling needs another look.

## Reproducing this run

```sh
python3 tools/spell-research/forever.py emit --bundle docs/spell-research/2026-12-30-forever --date 2026-12-30
```
