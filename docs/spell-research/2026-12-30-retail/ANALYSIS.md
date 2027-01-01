# Analysis — Retail re-validation, 2026-12-30 (build 12.1.7.71586)

The second run of `tools/spell-research/retail.py`, after `docs/spell-research/2026-11-15-retail/`
(build 12.1.5.70783). It re-checks every Retail seed list in `defaults/Categories_Retail.lua`, and
`defaults/CastToAura.lua`, against the live Retail build on wago.tools (product `wow`). The bundle was
frozen on 2026-12-30 and its eight new candidates went to the owner, who ruled on them on 2026-12-31.
`RULINGS.md` beside this file lists each ruling with its reason. **Nothing new ships, and nothing
shipped is removed.**

## What changed in the game between the two builds

| Check | 12.1.5.70783 | 12.1.7.71586 |
| --- | --- | --- |
| CC buckets (`hardCC` / `ccRoot` / `ccSnare`) | 215 / 40 / 172 | 216 / 40 / 172: Rapture 1256851 is new, nothing left |
| Coverage gate | PASS, 71 sentinels | PASS, 71 sentinels |
| Shipped ids the build does not name, or names differently | 0 | 0 |
| Shipped ids with no aura of their own | 1 (35546 Fatal Flourish, issue #15) | the same 1 |
| Player reach (pool + racials + derived CC) | 8241 | 8547: 306 added, 0 removed |

Most of the added reach is the Traveler, a separate class id with its own ability set, together with
its potions, fittings and talent entries. A group of old bandage and First Aid spells also joined the
pool. None of these belongs to the 13 classes the lists cover.

## What the run proposed

554 candidates and 1 flag:

| Source | Count | Ruled |
| --- | --- | --- |
| `bridge` + `cc-mechanic` (the CC buckets) | 309 | all rejected; 1 is new |
| `db2-effect` (sid_seeds.DB2_RULES) | 245 | all rejected; 7 are new |
| `shipped:no-aura` flag (35546) | 1 | kept, as before |

The other 546 candidates carry the rulings of 2026-11-15 and earlier. Thirteen keys of the last run are no longer
proposed, because the ten ids accepted then now ship (three of the keys were rejected proposals of the
same ids in another category).

### The eight new candidates: all rejected by the owner

| Category | Id | Spell | Why |
| --- | --- | --- | --- |
| Movement | 1217201 | Evade | A Traveler dash |
| Movement | 1224039 | Sprint | The Traveler's Sprint; the rogue Sprint ships |
| Movement | 1246688 | Effervescent Brew | A talent effect filed under `ALL`; its link to the Traveler is inferred from the ids around it |
| Movement | 1249435 | Unburdened Step | A passive proc of the Traveler, like Felfire Haste |
| Stances | 1282885 | Feline Communion | A short attack ability of the Traveler, not a stance |
| Racials | 1253989 | Chosen Identity | A Traveler-only copy of 360022, which ships |
| Racials | 1254008 | Visage | An always-on passive, for the Traveler alone |
| CC Loss of Control | 1256851 | Rapture | A real stun, but of the Traveler's kit |

The 2026-09-24 combat logs predate this build and hold no Traveler rows, so these rulings rest on
the build data alone.

## The cast table

`defaults/CastToAura.lua` was regenerated from this bundle. The rewrites go from 58 to 62: Shrapnel
Round 1224105, Purify 1256150, Brewing Storm 1289204 and Condemn 1290151. The name-only choices go
from 590 to 607, and some existing rows gain a candidate (Purify 527, Obliterate 49020, Visage 351239
and others).

## What a later run should re-check

- **The Traveler.** If the owner wants the addon to cover it, the eight ids above are where to
  start, Rapture first: it is a real stun on enemies. A changed ruling is needed, because a recorded one is never
  asked again.
- **Combat logs.** They end on 2026-09-24. Until `/aura-spells-review` runs again, a new ability has
  no log evidence.
- **The two notes carried from 2026-11-15**: the proc-shaped accepts (Stormkeeper, Malevolence) and
  the hero-talent cooldowns (Takedown, Malevolence).

## Reproducing this run

```sh
python3 tools/spell-research/retail.py check --bundle docs/spell-research/2026-12-30-retail
python3 tools/spell-research/research.py --replay docs/spell-research/2026-12-30-retail --emit-cast-aura --date 2026-12-30
```
