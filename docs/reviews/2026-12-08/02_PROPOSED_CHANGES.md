# AuraMaster — proposed changes, 2026-12-08

**Standard resolved:** v2.127.0 (2026-12-07), fetched over the network from
`raw.githubusercontent.com/tusharsaxena/WowAddonStandards/master`. All 32 section files were
fetched, and `diff -rq` against the sibling checkout was empty. Every change below was checked
against it, and none introduces a new deviation.

## HLD

### Theme A: Clear the release gate without relocating decisions (F-001, F-006)

Two test bodies are above CCN 15. The fix splits each case along what it actually asserts, into
named helpers or separate `test(...)` cases, so each piece reads as one claim. The split also
fixes F-006's misleading name and its hand-kept second role list.

- *Rejected:* a helper called `checkRest` or `part2` (anti-pattern #52). It moves decisions
  rather than removing them.
- *Rejected:* raising the threshold or excluding `tests/`. The release gate's scope is the whole
  authored tree (automated-tests-§3), and layout-§1 keeps `tests/` in.
- *Trade-off:* the case count may move, by +1 or +2 if the split adds cases. If it does,
  `docs/test-cases.md` and the README badge move **in the same commit** (testing-§7).

### Theme B: A schema step either finishes or leaves the store as it found it (F-002)

savedvariables-§1 already says the stamp moves only past a step that returned. The gap is what a
raising step leaves behind. The proposal makes the runner transactional per step: deep-copy every
stored profile (and `global`) the step can touch before `step.apply`, and on a raise restore the
copies before printing. Restoring makes the message true as written.

- *Alternative considered:* keep the mutation and reword the message ("some profiles may already
  have been migrated; the step runs again at the next login"), then prove each step is idempotent
  over its own output with a run-twice test. Rejected as the primary fix: it leaves every future
  step one oversight away from double-applying. It stays as the fallback if a copy turns out too
  costly. It will not: the runner runs once, at OnInitialize, and only when a step is due.
- *Rejected:* a per-profile `pcall` that lets the step "succeed" for the profiles that ran. That
  would advance the stamp past a step that did not return cleanly, which savedvariables-§1 forbids.

### Theme C: Build trace arguments only behind the gate (F-003)

`NoteView` gains the same `NS.State.debug` guard `traceHold` and `traceEvent` use
(debug-logging-§4). The state writes before the guard (`self.view`, `self.auraType`,
`self.situation`) stay unconditional. Only the line is gated.

### Theme D: Ask "is it secret?" before any comparison (F-004)

Reorder the two guards so the secrecy question comes first. `IsSafeKey`'s degraded arm takes the
library's exact order. Its comment calls it a deliberate copy of the library body
(library-stack-§7's guard exception), so the copy should match that body.

### Theme E: Small correctness (F-005)

`CM.UniqueName` keeps counting until it finds a free suffix. The loop ends because the number of
taken names is finite.

### Theme F: Re-vendor with the collection (F-007)

This is not a code change in this repo's own files. AuraMaster rejoins the sweep's target tag
through `/dev-copilot:wow-revendor-libka0s`, as its own commit. It is listed here because it is
the remedy, and it is planned as its own milestone in `04_EXECUTION_PLAN.md`.

## Upstream change-set

None. No `[upstream]` finding was raised. F-007 is a re-vendor **into** this addon, with no
change in LibKa0s. No entry in this document targets `libs/` or `tests/_kit/`.

## LLD

### C-01: Split the two CCN-warned test bodies (F-001, F-006)

- **Files:** `tests/test_presets_look.lua`, `tests/test_presets_data.lua`.
- **`tests/test_presets_look.lua:28`.** Split it into:
  1. `presets data: the owner's colored roles fill one color, off the skin and class color`,
     looping `OWNER_BAR_COLOR`, with a helper `assertOwnerColor(o, want, what)` that holds the
     seven assertions now inline;
  2. `presets data: every other debuff bar colors by dispel type`, the `HARMFUL` branch plus its
     `n > 0` guard;
  3. `presets data: Apply stores the built fill mode`, the post-Apply loop. Instead of the
     localized `colored` list, it compares each stored container with the mode `P.Build` gave its
     spec. Build the expectation from `P.Build("advanced", "bars", W, H)` keyed by
     `spec.overrides.name`, so there is one source of truth.

  Keep every existing `-- red under:` note with the assertion it guards.
- **`tests/test_presets_data.lua:527`.** Read the body first, then hoist the per-stack geometry
  checks into a named helper (for example `assertStackGrowsUp(spec, where)`), keeping each
  assertion's message. The neighboring helper at `:520-523` shows the existing shape.
- **Risk:** low, tests only. Each new case must be shown red under the mutation its comment names,
  before it is committed.
- **Inventory:** if cases are added, regenerate `docs/test-cases.md` with
  `lua tests/run.lua --list > docs/test-cases.md` and move the README badge in the same commit. The
  renamed case changes one inventory line even if the count does not move.
- **Watch list:** the next release's regeneration should show max CCN ≤ 15 and 0 warnings. That is
  a note for the release; nothing is run now.

### C-02: Make a schema step transactional (F-002)

- **File:** `core/Database.lua`, `climbLadder` (`:617-634`). Plus a new case in
  `tests/test_database_steps.lua` (or `tests/test_migrations.lua`).
- **Sketch:**

  ```lua
  -- before: local ok, err = pcall(step.apply, NS.db)
  local saved = snapshotStore(NS.db)          -- deep copy of db.sv.profiles (or db.profile) and db.global
  local ok, err = pcall(step.apply, NS.db)
  if not ok then
      restoreStore(NS.db, saved)               -- put every table back, contents and identity of the roots
      NS.Printf(NS.L["%s: migration to schema v%s failed; your settings were left as they were. %s"], NS.name, step.to, err)
      return false
  end
  ```

  `snapshotStore` and `restoreStore` are file locals. They walk the same set `Database.EachProfile`
  walks, so the two cannot drift (the comment at `:322-327` explains why there is one walk).
  Restoring writes the copied contents back **into** the existing root tables. It never swaps the
  tables, because AceDB holds references to `db.profile`.
- **Test:** a two-profile store, and a step whose `apply` changes profile A, then raises on
  profile B. Assert that both profiles equal their pre-step deep copy, the stamp is unchanged, and
  exactly one chat line was printed.
  `-- red under: drop the restoreStore call`.
- **Risk:** medium. The copy must handle the store's shapes (plain tables only, no cycles: a
  SavedVariables tree cannot hold either). It runs once per due step at login.
- **Locale:** the string is unchanged, because it now tells the truth. No new key.
- **Inventory:** +1 case. Move `docs/test-cases.md` and the badge in the same commit.

### C-03: Gate the `[Filter]` view line (F-003)

- **File:** `modules/Container.lua`, `ContainerClass:NoteView` (`:366-373`).
- **After:**

  ```lua
  if was == view then return end
  if not (NS.State and NS.State.debug) then return end
  local cfg = self:Cfg()
  NS.Debug("Filter", "%s: spell lists %s", cfg and cfg.name or ("#" .. tostring(self.id)),
      viewReason(view, situation, unit, auraType))
  ```

- **Evidence to add:** a `tests/perf.lua` scenario `unitSwapView` that swaps between an
  assistable target and a hostile one, so the view moves, with logging off. Expected: bytes/iter
  drops to the level of today's `unitSwap` (0.0) once the gate is in. The scenario is not a test
  case and moves no count (testing-§7). Update `docs/performance.md`'s scenario table in the same
  change.
- **Risk:** low. `tests/test_debug_coverage.lua` may assert that the `[Filter]` line is written
  with logging on, and that must stay green.

### C-04: Ask about secrecy first (F-004)

- **Files:** `modules/EmptyWatch.lua` (`matchDispel`, `:79-86`) and `core/Secrets.lua` (`:83-86`).
- **After:**

  ```lua
  -- EmptyWatch.matchDispel
  local d = aura.dispelName
  if NS.Secrets.IsSecret(d) then return nil end
  if d == nil or d == "" then return not include end
  local listed = set[d] == true
  ```

  ```lua
  -- core/Secrets.lua, the degraded arm, in the library's order (LibKa0s Compat.lua:219-222)
  Secrets.IsSafeKey = CompatLib and CompatLib.IsSafeKey or function(v)
      if Secrets.IsSecret(v) then return false end
      return v ~= nil
  end
  ```

- **Test:** one case per guard that installs `Kit.installSecretValue()` and hands a `Kit.secret("")`
  dispel name to the prediction (with the gate forced open), and asserts `nil`. Note that the kit
  cannot trap `secret == ""` (see its header), so the case pins the **order** by asserting
  `IsSecret` was consulted first through a spy. Say so in the case's comment.
  `-- red under: the comparison moved back above the IsSecret check`.
- **Inventory:** +2 cases, and the badge moves with them.

### C-05: `CM.UniqueName` never returns a taken name (F-005)

- **File:** `modules/ContainerManager.lua:596-600`.
- **After:**

  ```lua
  local n = 2
  while taken[("%s (%d)"):format(base, n):lower()] do n = n + 1 end
  return ("%s (%d)"):format(base, n)
  ```

- **Test:** extend the existing UniqueName case with a stubbed registry holding `base` and
  `base (2)` … `base (999)`. Assert `base (1000)`.

### C-06: Re-vendor LibKa0s to the sweep's tag (F-007)

- **Files:** `libs/LibKa0s/`, `tests/_kit/` (whole-folder copy by the re-vendor skill),
  CLAUDE.md's Bundles line, and `DEPENDENCIES.md`'s tag line.
- **How:** `/dev-copilot:wow-revendor-libka0s` to the tag the collection sweep settles on
  (LootHistory is at v1.128.0). This is never a hand edit inside `libs/`.
- **Exit:** cross-addon class 2 prints one line and class 3 prints nothing beyond the documented
  media prune.

## Standards conformance (per change)

| Change | Conformance |
|---|---|
| C-01 | automated-tests-§3 (the release gate it clears); testing-§7 (inventory and badge in the same change); anti-pattern #52 avoided by naming each helper for its claim |
| C-02 | savedvariables-§1: the stamp still moves only past a step that returned. The per-profile-pcall alternative was rejected because it would advance past a partial step |
| C-03 | debug-logging-§4 (lines built only behind the gate); performance-§9 (the evidence is an offline scenario, outside the gate) |
| C-04 | events-frames-taint-§8 (no comparison on a secret); library-stack-§7's guard exception (the degraded arm stays a deliberate copy, now matching the library body) |
| C-05 | none shaped it; no deviation |
| C-06 | library-stack-§5 (vendored copies are never edited in place, only re-vendored whole) |
