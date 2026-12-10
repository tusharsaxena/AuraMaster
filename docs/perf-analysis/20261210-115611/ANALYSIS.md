# Analysis — 20261210-115611

- **Addon:** Aura Master 1.1.0 (record schema 2, client interface 16001 — WoW Forever)
- **Record validated:** dump `addon` = `AuraMaster`, the repository this bundle sits in; dump
  `version` = `1.1.0`, matching `AuraMaster.toc:5` (`## Version: 1.1.0`); dump `schema` = 2, matching
  the vendored `libs/LibKa0s/Perf.lua:54` (`lib.SCHEMA = 2`); dump `interface` 16001 is the Forever
  half of the TOC's `## Interface: 120105, 16001` (`AuraMaster.toc:1`). Both arms have frames (2984
  and 4368), so the delta was computed rather than zeroed. Every rounded figure in
  [`report.md`](report.md) reconciles with the four-decimal figure in [`dump.json`](dump.json): the
  arms (23.3520 → 23.4 s, 127.7835 → 127.8 fps, 7.8257 → 7.83 ms/frame; 29.9580 → 30.0 s,
  145.8041 → 145.8 fps, 6.8585 → 6.86 ms/frame), the delta (0.9672 → +0.97), and both bucket rows
  (`unitSwap` 0.0839 → 0.08 ms, 0.0839 / 23.352 = 0.0036 → 0.004 ms/s, 0.0177 → 0.018 max;
  `visibilityPass` 0.3650 → 0.37 ms, 0.3650 / 23.352 = 0.0156 → 0.016 ms/s, 0.2048 → 0.205 max).
  Nothing failed. The lead session that split the paste ran these checks first; they were re-run
  for this write-up.
- **Captured:** 2026-12-10 11:56 local (the record's `timestamp`, which is when the run finished),
  label `2026-12-10 11:54`
- **Who / where:** Traxex (realm blank in the record), level 48 Hunter (spec recorded as `Hunter`) ·
  Desolace (no subZone) · solo
- **Delta:** +0.97 ms/frame — **nominally above the 0.5 line, and not attributable to the addon's
  Lua** (see The arms)
- **Previous capture:** [20260927-214132](../20260927-214132/ANALYSIS.md)

## Headline

The first capture of Aura Master on WoW Forever, and the first on 1.1.0. The addon's bracketed Lua
cost **0.0192 ms per second of combat** (0.4489 ms over the 23.352 s active arm,
[`dump.json`](dump.json)). That is the smallest reading in this store, because the run exercised
very little of the addon: only target/pet swaps (`unitSwap`, 5 calls) and the combat-edge show
ladder (`visibilityPass`, 2 calls) fired. **`styleElement`, 94% of the previous capture's cost, never
ran**, so no aura button was dressed in either arm. The +0.97 ms/frame delta is about 6,400 times
the bucket total per frame, on arms a third to a half the length the floor was calibrated on, so it
says the two fights differed, not what the addon costs. The actionable result is coverage: the
Forever baseline has no button-creation work in it.

## The arms

Both figures come from [`dump.json`](dump.json)'s `fps` block; the rounded forms are in
[`report.md`](report.md).

| Arm | Seconds | Frames | Avg fps | ms/frame |
|---|---|---|---|---|
| active (addon running) | 23.3520 | 2984 | 127.7835 | 7.8257 |
| suspended (addon inert) | 29.9580 | 4368 | 145.8041 | 6.8585 |
| **delta** (active − suspended) | −6.606 | −1384 | −18.0206 | **+0.9672** |

The magnitude clears the ~0.5 ms/frame line at which `performance-§8` says a delta begins to carry
information, but it is **not attributable** to the addon's Lua:

1. **The buckets account for almost none of it.** The addon's bracketed Lua cost 0.00015 ms/frame in
   arm A (0.4489 ms over 2984 frames). The delta is about 6,400 times that.
2. **The arms are short and unequal.** The ±0.3 ms/frame run-to-run floor was calibrated on 60–80 s
   arms; these ran 23.4 s and 30.0 s, so on this pair the floor is wider by an amount no capture has
   measured. Arm B ran 28% longer than arm A. Arms of this length are the most the owner can take on
   Forever, so the delta has to be judged against an uncalibrated floor rather than retaken longer.
3. **Arm B was not perfectly inert.** The suspend landed after the pull began (see What the capture
   did not hold constant), so the stand-down disabled the aura engines but held the anchor half until
   combat ended.

What suspend removes that the buckets cannot see is the Blizzard aura engine's own work for three
bar containers: it handles each container's `UNIT_AURA` and animates its bars in its own code
(`core/PerfSetup.lua:42-47`). That engine cost is exactly what the frame-time arms exist to measure,
and with four helpful auras on the player (post-run diagnostics) some of the delta may be real engine
drawing. This capture cannot separate that from the 16 s gap and the different pull: an 18 fps
difference between two solo fights in the same zone is within what changing the mob alone can do.

## The buckets — what the addon actually cost

Every figure from [`dump.json`](dump.json)'s `buckets`; `ms/s` is `totalMs` over the **active** arm's
23.3520 s, as [`report.md`](report.md) computes it. Buckets nest — **do not sum the column**.

| Bucket | Calls | Total ms | ms/s | Max ms | Parent |
|---|---|---|---|---|---|
| `unitSwap` | 5 | 0.0839 | 0.0036 | 0.0177 | none declared — a root (`core/PerfSetup.lua:51`) |
| `applyPass` | — | — | — | — | none declared (`core/PerfSetup.lua:54`); **absent: never fired** |
| `applyContainer` | — | — | — | — | declares `within: applyPass` (`core/PerfSetup.lua:56`); **absent**, so its containment was neither observed nor contradicted |
| `visibilityPass` | 2 | 0.3650 | 0.0156 | 0.2048 | none declared — a root (`core/PerfSetup.lua:58`) |
| `styleElement` | — | — | — | — | none declared (`core/PerfSetup.lua:61`); **absent: never fired** |
| `timedScan` | — | — | — | — | none declared (`core/PerfSetup.lua:64`); **absent: never fired** |
| `emptyPass` | — | — | — | — | none declared (`core/PerfSetup.lua:67`); **absent: never fired** |

**Total accounted cost: 0.0192 ms per second of combat.** Both buckets that fired are roots, so they
are disjoint and add: 0.0839 + 0.3650 = 0.4489 ms over 23.3520 s. That is 0.00015 ms per frame
against a 7.8257 ms frame (0.002%). The only declared nesting (`applyContainer` within `applyPass`)
did not fire, so there is nothing to subtract and no `observedMixed` bound to state. `visibilityPass`
is 81% of the total and `unitSwap` 19%.

The ratios that survive a change of combat duration:

- **`unitSwap`: 0.0168 ms per call, 12.8 calls per minute of combat.** It is bracketed in two places:
  `OnUnitSwap` for `PLAYER_TARGET_CHANGED` / `PLAYER_FOCUS_CHANGED`, and `OnUnitPet` for `UNIT_PET`
  on the player (`core/AuraMaster.lua:208-227`). All three of this profile's containers watch the
  player (post-run diagnostics: player buffs, weapon enchants and player debuffs). So a target swap
  walks the three instances in `CM.ApplyViews`, `CM.RefreshUnit` and `CM.ApplyUnitGate`
  (`modules/ContainerManager.lua:404-455`), matches none of them, and refreshes no engine. That is
  why it costs about a fifth of what it did on a profile with target containers. The five calls are
  consistent with arm A alone: the stand-down unregisters every event in the addon's list
  (`core/AuraMaster.lua:61-80`, `core/LifecycleSetup.lua:116-138`), so no swap reached the handler in
  arm B.
- **`visibilityPass`: 0.1825 ms per pass; the two passes were 0.2048 ms and 0.1602 ms.** One pass is
  `CM.ApplyVisibility` (`modules/ContainerManager.lua:376-386`): every container's show ladder,
  engine enable, alpha, hang, label, handle and anchor placement (`modules/Container.lua:907-935`),
  plus `EmptyWatch.Sync`. The record is one aggregate for the whole run, so which arm each pass fell
  in is inference from the run log and the code, not a measurement. The likeliest reading: the
  sampler sets `P.on` on the first in-combat frame (`libs/LibKa0s/PerfSampler.lua:222-238`), after
  `PLAYER_REGEN_DISABLED` has already run its pass (logged at 11:54:54, before `RECORDING`), and
  clears it on the first frame out of combat, after `PLAYER_REGEN_ENABLED` has run its pass (logged
  at 11:55:18, before `ENDED`). That puts one pass at arm A's end. The second fits arm B's end: the
  stand-down's deferred anchor half runs on `PLAYER_REGEN_ENABLED` through `applySecure`
  (`core/LifecycleSetup.lua:78-104`), and its `[State] stand-down finished after combat` line is at
  11:56:04, before `Experiment B ENDED`. `P.Note` does not check `suspended`
  (`libs/LibKa0s/Perf.lua:689-718`), so a pass the stood-down addon runs during arm B is still
  counted. If that reading is right, about half of `visibilityPass` is stand-down cleanup, not
  addon-active work.
- **Worst single call anywhere: 0.2048 ms** (`visibilityPass`), 2.6% of one 7.83 ms frame.

### What the run did not exercise

Five of the seven declared buckets never fired. Each one is a statement about the run:

- **`styleElement`**: it dresses a button when the engine creates one (`ContainerClass:InitFrame`,
  `modules/Container.lua:164-167`) or on a restyle (`modules/Style.lua:737-748`). It never ran, so no
  aura button was created during arm A: the player's buffs were up before the pull, and nothing new
  needed a button the engine did not already hold. On Retail it was 86–94% of every earlier capture's
  cost, which is why this reading is so much lower.
- **`applyPass` and `applyContainer`**: no setting changed during an arm. The `[Apply] applied 3
  container(s)` line at 11:56:09 is the stand-up after `run finished`, when `P.on` was already off.
  The combat-edge flushes (`OnCombatChanged` and `OnRestrictionChanged`, `core/AuraMaster.lua:176`
  and `:235`) found an empty queue and returned before the bracket
  (`modules/ContainerManager.lua:345-357`).
- **`timedScan`**: the scan runs only when no combat lockdown is in force and auras are not secret
  (`modules/TimedSpells.lua:95-110`), and a tick queued before the gate closed is dropped. Both arms
  were combat. The post-run diagnostics report `aurasSecret=false` on this client, so out of combat
  it can run on Forever.
- **`emptyPass`**: only while a container is unlocked, out of test mode and out of combat
  (`core/PerfSetup.lua:65-66`, `modules/EmptyWatch.lua:265-271`). None of those held.

## What the capture did not hold constant

From the context block and run log in [`report.md`](report.md), plus post-run diagnostics the lead
recorded beside the paste. Those diagnostics describe the addon's state after the run, not perf.

- **Arm length.** A ran 23.352 s, B ran 29.958 s (28% longer). Both are well short of the 60–80 s
  the floor was calibrated on.
- **The suspend landed after the pull.** `PLAYER_REGEN_DISABLED` is at 11:55:33 and `addon SUSPENDED`
  at 11:55:34, so the addon was active for about a second of arm B's fight before the arm armed and
  began recording. The stand-down then logged `hiding held until combat ends`. It disables each aura
  engine with the combat-legal `SetEnabled` and holds only the anchor's show/hide, which lockdown
  forbids (`modules/Container.lua:899-919`). The post-run diagnostics note that AuraMaster's frames
  stayed shown through arm B; by the code, what stayed shown is the containers' anchors, with the
  engines off. The held half ran at 11:56:04 (`stand-down finished after combat`), inside arm B.
- **The pulls.** Two separate fights, 16 s apart (`Experiment A ENDED` 11:55:18, `Experiment B
  RECORDING` 11:55:34). Nothing ties them to the same mob type.
- **No `/reload` and no loading screen between the arms.** One `run started` banner and no world
  transition in the log; the diagnostics record a loading screen 7.76 s *before* the run. The
  `where:` line is taken once, at 11:54:27, so arm B's zone is inferred from the absence of a
  transition.
- **Solo, open world, both arms**, in a quiet zone, as `performance-§7` asks.
- **Debug logging was on during the run.** The addon's `[Event]` trace lines in arm A (11:54:54 and
  11:55:18) are unbracketed Lua that arm B mostly did not run, because its events were unregistered.
  It is a few lines per arm and cannot account for the delta, but it is a difference between the
  arms.
- **Profile.** Post-run diagnostics: profile `PerfTest`, three bar containers (player buffs, weapon
  enchants attached to it, player debuffs attached to it), visibility `always`, four helpful auras on
  the player and none harmful at the time of the diagnostics.

## What moved

Compared against [20260927-214132](../20260927-214132/dump.json) on `ms/s` and per-call ratios. The
comparison is **weak** and should be read as context, not as a trend: different client (Forever
16001 against Retail 120100), different addon version (1.1.0 against post-release 1.0.0), different
character and class (level-48 hunter against a level-90 Protection Paladin), solo against a
five-player dungeon party, and a three-container profile against one whose stand-up applied 16
containers (that bundle's run log).

| Figure | 20260927-214132 | 20261210-115611 | Movement |
|---|---|---|---|
| Accounted cost | 0.262 ms/s | 0.0192 ms/s | −93% |
| `styleElement` calls | 30 | absent | the path did not run |
| `unitSwap` ms per call | 0.0781 | 0.0168 | −79% |
| `unitSwap` calls per minute of combat | 9.9 | 12.8 | +30% |
| `visibilityPass` ms per call | 0.2064 | 0.1825 | −12% |
| `visibilityPass` calls | 1 | 2 | +1 |
| worst single call | 0.6843 ms | 0.2048 ms | −70% |
| frame-time delta | −0.85 ms/frame | +0.97 ms/frame | neither attributable |

- **The −93% is not an improvement.** It is `styleElement` not running: that capture's 13.36 ms of
  button dressing is simply absent here.
- **`unitSwap` per call fell because the swaps found no target container to refresh**, not because
  the code got faster.
- **`visibilityPass` per call barely moved** (0.2064 against 0.1825 ms) on a profile about a fifth
  the size. On one and two calls, across two clients, that is not a figure to read much into. If the
  pass scales with container count, Forever's per-container cost is higher than Retail's; if fixed
  work (`EmptyWatch.Sync`, anchor placement) dominates, it is not. This capture cannot tell.
- **Did not move:** `applyPass`, `applyContainer`, `timedScan` and `emptyPass` are absent, as in all
  three earlier captures.
- **20260927-214132's Action 1** (watch `styleElement` ms per call on the Paladin) could not be
  checked: `styleElement` did not fire and the character is different. It stays open.

## Actions

1. **Make a Forever run exercise `styleElement`.** During arm A, take an aura the engine has not yet
   made a button for this session (a fresh debuff from a mob, or a buff let lapse and recast), so the
   Forever baseline includes the button-creation path that dominated every Retail capture
   (`modules/Container.lua:164-167`, `modules/Style.lua:737-748`). Until then the store has no
   Forever reading for the addon's most expensive path. **New here.**
2. **Suspend before the pull on arm B.** Run `/am perf measure b` out of combat and wait for the
   `addon SUSPENDED` line before pulling, so the stand-down finishes in full (anchors hidden as well
   as engines disabled) and no deferred `visibilityPass` lands inside arm B. Here the suspend landed a
   second into the fight. **New here.**
3. **Judge Forever deltas against an uncalibrated floor.** Arms of 20–40 s are the most the owner can
   take on Forever, so a Forever delta near 1 ms/frame is not a finding on its own. It becomes one
   only if it repeats in the same direction across several captures with matching arms. **New
   here.** The 60–80 s-arm action carried by all three Retail bundles stays open for Retail captures
   only.
4. **Watch `styleElement` ms per call on the Protection Paladin** (0.445 ms against 0.289 ms under
   0.1.0). Needs a Retail capture on that character. **Carried forward** from 20260927-214132's
   Action 1; not tracked anywhere.
5. **Optional: per-arm bucket attribution is a library question, not an addon one.** The record's
   single aggregate `buckets` object leaves the arm-B `visibilityPass` reading above as inference.
   Worth raising against LibKa0s only if a later capture turns on it. **New here.**

**Baseline for Forever (solo, three player containers, no button creation):** 0.0192 ms/s accounted
cost, 0.0168 ms per `unitSwap`, 0.1825 ms per `visibilityPass`, 0.2048 ms worst call.
