# AuraMaster — final summary (projected), 2026-12-08

*Written on the assumption that `03_SMOKE_TESTS.md` passed in full and every task in
`04_EXECUTION_PLAN.md` landed. Until then this is a projection, not a record.*

## Headline

This cycle clears AuraMaster's release gate: two over-complex test bodies are split into cases
that each check one thing. It makes the schema migration runner honest: a step that fails now
leaves every profile exactly as it found it, so the "your settings were left as they were" line is
true. It also tidies three small runtime spots: a debug line built with logging off on the
target-swap path, two secret guards that compared before they asked, and a name generator that
could repeat a name. Last, it brings AuraMaster level with the rest of the collection's LibKa0s
copy. Nothing a player sees changes, apart from what happens after a failed migration.

## Counts

Critical fixed: 0, High fixed: 0, Medium fixed: 2, Low fixed: 5. Nothing deferred.

## Changes by theme

### A: Release gate (C-01; F-001, F-006)

- **What changed:** the bar-color preset case and the side-stack case were split along their
  claims, with named helpers and one source of truth for the owner's colored roles.
- **Why it mattered:** `/dev-copilot:bump-version` blocks a tag while any function is above CCN 15.
- **Files touched:** `tests/test_presets_look.lua`, `tests/test_presets_data.lua`,
  `docs/test-cases.md`, `README.md`.

### B: Transactional schema step (C-02; F-002)

- **What changed:** `climbLadder` snapshots the stored profiles and `global` before each due step
  and restores them if the step raises.
- **Why it mattered:** a failed step used to leave some profiles migrated and others not, while
  telling the player nothing had changed.
- **Files touched:** `core/Database.lua`, `tests/test_database_steps.lua`, `docs/test-cases.md`,
  `README.md`.

### C: Debug gate (C-03; F-003)

- **What changed:** the `[Filter]` view line is built only while logging is on.
- **Why it mattered:** strings were built and thrown away on target swaps with logging off.
- **Files touched:** `modules/Container.lua`, `tests/perf.lua`, `docs/performance.md`.

### D: Secret guards (C-04; F-004)

- **What changed:** `EmptyWatch.matchDispel` and the degraded `Secrets.IsSafeKey` ask `IsSecret`
  before any comparison.
- **Why it mattered:** each was one refactor away from a combat-time raise.
- **Files touched:** `modules/EmptyWatch.lua`, `core/Secrets.lua`, a suite, `docs/test-cases.md`,
  `README.md`.

### E: Unique names (C-05; F-005)

- **What changed:** `CM.UniqueName` keeps counting past 999.
- **Files touched:** `modules/ContainerManager.lua`, `tests/test_containermanager.lua`.

### F: Re-vendor (C-06; F-007)

- **What changed:** `libs/LibKa0s` and `tests/_kit` were re-vendored to the collection's tag.
- **Why it mattered:** sessions with LootHistory or TradeCraft ran newer library minors than
  AuraMaster had tested.
- **Files touched:** `libs/LibKa0s/`, `tests/_kit/`, `CLAUDE.md`, `DEPENDENCIES.md`.

## API / behavior changes

- No slash, schema, default, or locale-key changes.
- One behavior change: after a failed migration, stored profiles are rolled back instead of left
  partly migrated.

## Saved-variable / migration notes

No schema bump. The runner change affects only how a failing step is handled.

## Deprecated-API migrations

None.

## Performance impact

To be filled from the new `unitSwapView` offline scenario, before and after C-03 (bytes/iter).
Until it is measured, no figure is claimed here.

## Test and complexity movement

- **Before:** 2618 passed / 1 skipped (Retail), 2617 / 2 (Forever).
- **After:** about +3 to +5 cases (C-01's split, C-02, C-04, possibly C-05). `docs/test-cases.md`
  and the README badge move in each commit that moves the count.
- **Expected at the next release regeneration:** max CCN ≤ 15 and 0 warnings in `RESULTS.md`.

## Known follow-ups

- The WoW Forever weapon-enchant check under hidden Blizzard buffs (`03_SMOKE_TESTS.md`, last
  section) was not verifiable in this review.

## Verification evidence

- `03_SMOKE_TESTS.md` with its sign-off table filled in.
- The commit range T1 through T6 on the owner's chosen branch.

## Suggested commit message / PR description

```
AuraMaster: review 2026-12-08 follow-ups (F-001..F-007)

- Split the two CCN-warned preset cases along their claims; release gate clear (F-001, F-006)
- A schema step that raises restores every profile it touched (F-002)
- Build the [Filter] view line only behind the debug gate (F-003)
- Ask IsSecret before comparing a dispel name or a key (F-004)
- CM.UniqueName never answers a taken name (F-005)
- Re-vendor LibKa0s to the collection's tag (F-007)
```
