# Perf analysis — the in-game capture store

**In-game captures only.** A person runs `/am perf` in a live client and copies the result out; no
script can produce one (performance-§8). Offline scenario runs of `tests/perf.lua` are a different
measurement: the vendored runner writes them into that run's bundle under
[`../automated-tests/`](../automated-tests/README.md) (automated-tests-§7). An offline figure says
nothing about frame time and an in-game capture says nothing about allocation, so never read one as
the other.

The store is standing and cumulative, not tied to one investigation, so captures compare across
addon versions. How to read the numbers: [`../performance.md`](../performance.md).

## Bundle naming

```
docs/perf-analysis/<YYYYMMDD-HHMMSS>/
```

One directory per capture, stamped in **local time from the record's own timestamp** — when the
capture happened, not when it was written up. Bundles are **frozen once written** and never pruned;
this README is the one file in the store that is rewritten. If a reading turns out wrong, the next
capture's analysis says so.

## The three artifacts

| File | What it is |
|---|---|
| `report.md` | What the client printed: the `/am perf report` summary and the run's lifecycle lines |
| `dump.json` | The record, **byte for byte as the client emitted it** — one line, keys as sorted, figures as encoded. Never pretty-printed or edited |
| `ANALYSIS.md` | The write-up, following the uniform prompt in the standards repo's `PERF_ANALYSIS.md` playbook, every claim citing a file in the same bundle |

## Schema summary

The record shape belongs to `LibKa0s-Perf-1.0`, versioned in the library; the record carries its own
`schema` field and the canonical field-by-field contract lives in the LibKa0s repo
([docs/record-schema.md](https://github.com/tusharsaxena/LibKa0s/blob/master/docs/record-schema.md)).
In outline: the emitting addon (`AuraMaster`) and its version, the client interface, a timestamp and
label, a `context` block (character, class, spec, level, zone, group), a `buckets` map — per bucket
`calls`, `totalMs`, `maxMs`, the declared `within` and, where a call site passed one, the observed
parent — and an `fps` block with the active arm, the suspended arm and their per-frame delta.

This addon's buckets are `unitSwap`, `applyPass`, `applyContainer` (within `applyPass`),
`visibilityPass`, `styleElement`, `timedScan` and `emptyPass` (`core/PerfSetup.lua`). Never sum a parent and its children; a
bucket that never fired is absent, not zero.

## Taking a capture

```
/am perf                    status, and the step panel
/am perf start [label]      out of combat: begins the run, records character, spec, zone, group
/am perf measure a          arm A — addon active; pull, the arm records while combat lasts
/am perf measure b          arm B — addon suspended for you; reset and pull again
/am perf finish             end the run and save it to the ring (prints nothing)
/am perf report             print the summary and the JSON line
```

Then use the debug console's **Copy** button to lift the report and the JSON out. The same record is
on disk after a `/reload`, in the capture ring `AuraMasterPerfDB` inside
`WTF/Account/ACCOUNT/SavedVariables/AuraMaster.lua` under the client's folder (`_retail_/` for
Retail, `_forever_/` for WoW Forever). The ring is a separate top-level global
from `AuraMasterDB`, so a profile copy, reset or switch never touches it (performance-§5).

## Capture index

| Stamp | Addon version | Label | What it measured | Bundle |
|---|---|---|---|---|
| 20260927-012035 | 0.1.0 | `2026-09-27 01:17` | Two ~52 s combat arms in a five-player party in Murder Row; 0.120 ms of addon Lua per second of combat, 92% `styleElement`; frame-time delta +0.38 ms/frame, unresolved | [20260927-012035](20260927-012035/ANALYSIS.md) |
| 20260927-013510 | 0.1.0 | `2026-09-27 01:32` | A second reading on a Beast Mastery Hunter, same dungeon and party; two ~35 s arms; 0.336 ms of addon Lua per second of combat, 86% `styleElement`; frame-time delta +0.63 ms/frame, not resolved on arms this short | [20260927-013510](20260927-013510/ANALYSIS.md) |
| 20260927-214132 | 1.0.0 (post-release build) | `2026-09-27 21:38` | Protection Paladin again, same dungeon and party; 54.5 s / 46.1 s arms with two loading screens between them; 0.262 ms of addon Lua per second of combat, 94% `styleElement`; frame-time delta −0.85 ms/frame, backwards, so the environment moved | [20260927-214132](20260927-214132/ANALYSIS.md) |
| 20261210-115611 | 1.1.0 | `2026-12-10 11:54` | First capture on **WoW Forever** (interface 16001). Solo level-48 hunter in Desolace, three player bar containers; 23.4 s / 30.0 s arms; 0.0192 ms of addon Lua per second of combat, only `unitSwap` and `visibilityPass` fired — **`styleElement` never ran**, so button creation is unmeasured on Forever; frame-time delta +0.97 ms/frame, not attributable (about 6,400 times the bucket total, on arms shorter than the floor was calibrated on) | [20261210-115611](20261210-115611/ANALYSIS.md) |
