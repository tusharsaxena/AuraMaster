# AuraMaster — principal review, 2026-12-08

**Verdict: minor issues.** Nothing blocks a session. Two Medium findings: the release tag is
blocked by two test functions above CCN 15, and the schema runner's failure message promises
something it cannot keep. Five Low findings.

**Resolved scope:** `all`, the whole repository at `cd2c50e` on `feat/2026-12-08-collection-sweep`
(clean tree). All authored source (`core/`, `defaults/`, `modules/`, `settings/`, `locales/`), the
TOC, `tests/` (the suites, not `tests/_kit/`), `tools/spell-research`, and the live docs. Vendored
`libs/` and `tests/_kit/` were checked by vendor-sync diff only, not reviewed line by line.
Detected repo profile: `profile=wow kind=addon`, Clients `retail+forever` (`roster_clients.py`).

## Measurement run

Every suite was re-run from scratch today. Output went to a scratch directory outside the repo,
and no committed artifact was touched.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**, 0 warnings / 0 errors in 239 files | `ka0s-bounded luacheck .` |
| Headless suite, Retail profile | **pass**, 2618 passed, 0 failed, 1 skipped, 2619 total (16 shards) | `ka0s-bounded lua5.1 tests/run.lua` |
| Headless suite, Forever profile | **pass**, 2617 passed, 0 failed, 2 skipped, 2619 total (16 shards) | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/run.lua` |
| Inventory, Retail | Total 2618, Skipped 1. **Byte-identical** to the committed `docs/test-cases.md` once CRs are stripped (`diff` printed nothing). README badge `Tests-2618/2618_passing` agrees | `ka0s-bounded lua5.1 tests/run.lua --list` → scratch |
| Inventory, Forever | Total 2617, Skipped 2 (the extra skip is the Retail-data v12 case) | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/run.lua --list` → scratch |
| Seed-contract tests | **pass**, 458 passed, 6 subtests passed (41.25 s, no network) | `timeout 300 python3 -m pytest -q tools/spell-research -p no:cacheprovider` |
| Offline perf, Retail | **ran** (exit 0). `compile` 4136.0 B/iter; `applyPass` 30.0 API, 107059.0 B/iter; `restyle` 50667.6 B; `restyleText` 32067.6 B; `restyleTextGlow` 144963.6 B; `visibilityPass` 8.0 API, 384.0 B; `unitSwap` 1.0 API, 0.0 B; `probeOverheadOff` 9.0 API, 384.0 B, against `probeAbsent` 9.0 API, 384.0 B (the dormant bracket allocates nothing extra); `unitAuraFiltered` and `emptyWatchAura` 0.0 B | `ka0s-bounded lua5.1 tests/perf.lua` |
| Offline perf, Forever | **ran** (exit 0), the same scenario set | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/perf.lua` |
| Complexity (sighted, kit revision 68) | **pass** (recorded, non-gating): **2 warnings**, max CCN **17**, 66877 NLOC / 7063 funcs, avg CCN 2.4. The console line reports no blind or crashed files. Warned functions (found by re-running the runner's shadow plus `lizard -w` in scratch): `tests/test_presets_look.lua:28` (anonymous, CCN 17) and `tests/test_presets_data.lua:527` (anonymous, CCN 16) | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| `make test` | **not applicable**: the repo has no root `Makefile` | — |
| Vendor sync, `libs/LibKa0s` | **clean** against `git archive v1.124.1 LibKa0s` (the tag in CLAUDE.md's Bundles line), compared with `diff -rq --strip-trailing-cr`. The only differences are this consumer's prune: a `media/icons` subset matching CLAUDE.md's icons line, and no `media/sounds/callout` | `diff -rq --strip-trailing-cr <archive>/LibKa0s libs/LibKa0s` |
| Vendor sync, `tests/_kit` | **clean** against `testkit/` at v1.124.1 | `diff -rq --strip-trailing-cr <archive>/testkit tests/_kit` |
| Cross-addon, 4 classes | Run from `../`. The roster has 21 rows. Measured at v1.124.1, the tag 19 consumers vendor; **LootHistory vendors v1.128.0 and TradeCraft v1.127.0** (a re-vendor sweep is in progress). **Class 1: clean.** 40 roots, no duplicate token, no raw `SLASH_*` in loaded source; AuraMaster owns `am` and `auramaster`. **Class 2: split, 2 lines.** 19 addons have `Feed:4 … ForeverDB:4`; LootHistory and TradeCraft have `Feed:5 … ForeverDB:5 … Recipes:1`. **Class 3** (reference AbsorbTracker, 202 files): files differ only in LootHistory and TradeCraft, and every differing file carries a higher per-file minor there (see F-007). CombatTrail alone ships `media/sounds/callout`. **Class 4: clean.** Retail slot `120105` and Forever slot `16001` are uniform; AuraMaster's `120105, 16001` is the right shape for `retail+forever`. Library rows at v1.124.1: 29 majors, kit revision 68, 6390 payload files at the tag (202 in each consumer after the prune) | the four loops of the cross-addon pass |

**Committed artifacts that disagree with today's run:**

- `docs/automated-tests/RESULTS.md`: its newest row is bundle `20261115-144535`, which measured
  `acb5545`, **113 commits behind HEAD** (as the runner reports). That row has max CCN 15, 0
  warnings, 63807 NLOC / 6723 funcs and tests 2519/1/2520. Today's run has max CCN 17, 2 warnings,
  66877 / 7063 and 2618/1/2619. The record is stale, which is expected between releases and is
  not a finding. Its drift is F-001.
- `docs/test-cases.md`, the README badge and `docs/performance.md`'s bucket citations all agree
  with today's run. `docs/performance.md` cites `modules/ContainerManager.lua:358-366` and `:385`,
  `modules/Container.lua:597-644` and `modules/Style.lua:738-749`; each still resolves to its
  bracket.

**Standards cross-check:** standard **v2.127.0** (2026-12-07), fetched over the network from
`raw.githubusercontent.com/tusharsaxena/WowAddonStandards/master`. All 32 section files the
Sections list names were fetched, and `diff -rq` against the sibling checkout's
`standards/standards/` was empty.

**No issues filed.** Per the owner's standing instruction, this review files nothing on GitHub. It
raised no adoption declines, so there is nothing to add to the declines list the owner reviews.

---

## Medium

### F-001: Two test functions sit above CCN 15, so the release tag is blocked `[complexity]`

- **Where:**
  - `tests/test_presets_look.lua:28`: `test("presets data: debuff bars color by dispel type", function()`, CCN 17.
  - `tests/test_presets_data.lua:527`: `test("presets data: side stacks grow up from their base", function()`, CCN 16.
- **Problem:** the fresh sighted complexity run reports 2 functions above CCN 15. The newest
  committed record had 0.
- **Impact:** the tag is gated on `suites.complexity.warnings == 0` (automated-tests-§3, *The
  release gate*), so `/dev-copilot:bump-version` refuses the next release until both are under 15.
- **Reachability:** only the maintainer, at the next tag. No player-facing effect, and commits are
  not gated (testing-§4).
- **Evidence:** today's `run-automated-tests.sh --suite complexity` printed
  `2 warnings … (max 17)`. Both functions arrived after `acb5545`: the first is from the
  2026-11-23 preset restack (`4438da5`, APR-02). The CCN comes from dense `and`/`elseif` chains
  across many per-role assertions, not tangled control flow.

### F-002: A failed schema step tells the player their settings were untouched, which may be false `[error-handling]`

- **Where:**
  - `core/Database.lua:623-627`: `local ok, err = pcall(step.apply, NS.db)` … `NS.Printf(NS.L["%s: migration to schema v%s failed; your settings were left as they were. %s"], …)`.
  - `locales/enUS.lua:22`: the same string.
  - `core/Database.lua:330-344`: `Database.EachProfile`, which every profile-scoped step walks.
- **Problem:** a step mutates the stored profiles in place, one profile after another, with no
  rollback. If it raises in profile *k*, profiles 1..*k*-1 (and part of *k*) are already changed.
  The stamp stays put, so the next login re-runs the step over profiles it already rewrote. The
  ladder's own contract (`core/Database.lua:352-354`) promises idempotency only "against a fresh
  default profile", not against a partially migrated store.
- **Impact:** the chat line is a false assurance on exactly the path where the player most needs
  an accurate one. A step that is not idempotent over its own output (for example one that moves a
  value relative to where it found it) would apply twice to the profiles that ran before the raise.
- **Reachability:** only a player whose SavedVariables holds a shape some step raises on (a
  hand-edited file, or residue of an earlier bug). The damage only shows with two or more stored
  profiles, or a raise partway through one. That is a rare path, but a real install reaches it.
- **Coverage:** `tests/test_migrations.lua` and `tests/test_database_steps.lua` cover each step's
  output. No case raises partway through a multi-profile step and then checks what was left or
  what the retry does. **Unverified** whether any shipped step actually double-applies; the
  finding is the missing guarantee and the untrue message.

## Low

### F-003: The `[Filter]` view line builds its arguments with logging off, on the target-swap path `[perf]`

- **Where:** `modules/Container.lua:370-372`: `local cfg = self:Cfg()` /
  `NS.Debug("Filter", "%s: spell lists %s", cfg and cfg.name or ("#" .. tostring(self.id)), viewReason(view, situation, unit, auraType))`.
- **Problem:** `NoteView` runs a registry lookup (`self:Cfg()`), `viewReason`'s string
  concatenation and an `IdsMode` call before `NS.Debug` checks its gate. It is reached from
  `ContainerClass:ApplyView` (`:381-405`), which `CM.ApplyViews` calls inside the `unitSwap` bracket
  (`core/AuraMaster.lua:209-219`) on every target or focus swap that moves a view. The addon's
  other traces build only behind `NS.State.debug` (`traceHold`, `modules/ContainerManager.lua:233-239`;
  `traceEvent`, `core/AuraMaster.lua:103-116`), as debug-logging-§4 asks.
- **Impact:** a few short-lived strings per moving container per swap, every swap between an
  assistable unit and a hostile one, with logging off. Garbage, not a frame-time cost.
- **Reachability:** any player with a target or focus container whose spell lists switch view
  (FC.IdsMode `dynamic`), on swaps that cross the assist boundary.
- **Evidence:** today's `unitSwap` scenario reads 0.0 B/iter, but that scenario does not move a
  view. The cost is **unmeasured**, and no offline scenario covers a view-moving swap.

### F-004: Two secret guards compare before they check secrecy `[taint]`

- **Where:**
  - `modules/EmptyWatch.lua:79-81`: `local d = aura.dispelName` /
    `if d == nil or d == "" then return not include end`, and only after that,
    `if not NS.Secrets.IsSafeKey(d) then return nil end`.
  - `core/Secrets.lua:83-85`: the degraded arm of `IsSafeKey`, `if v == nil then return false end` /
    `return not Secrets.IsSecret(v)`. The library body it says it re-implements
    (`libs/LibKa0s/Compat.lua:219-222`) checks `isSecret(v)` first and then `v ~= nil`.
- **Problem:** both compare a possibly secret value before asking whether it is secret. The file's
  own header (`core/Secrets.lua:13`) lists comparing a secret among the things that raise. The
  kit's simulator cannot catch either: `tests/_kit/secrets.lua`'s header says `==` against a
  non-table is "answered false by the VM without consulting `__eq`".
- **Impact:** none today. Each is one refactor away from a combat-time raise: a change to
  EmptyWatch's gate, or a load where LibKa0s-Compat is absent on a 12.x client.
- **Reachability:** nobody today. `EW.Predict` returns `nil` before any match while
  `secretsGate()` holds (`modules/EmptyWatch.lua:47-49`, `:237`), and the `IsSafeKey` stub runs
  only when LibKa0s-Compat fails to load. **Unverified** whether the client raises on `secret == nil`
  in particular. It does raise on a secret string compared with `""`, per the header's own rule.

### F-005: `CM.UniqueName` hands back a taken name after 998 collisions `[correctness]`

- **Where:** `modules/ContainerManager.lua:596-600`: `for n = 2, 999 do … end` / `return base`.
- **Problem:** once `base` through `base (999)` are all taken, the function returns `base`, which is
  already in use. It is documented as answering "a name no other container is using".
- **Impact:** two containers share a name, and `/am select|delete <name>` (case-insensitive) picks
  whichever comes first.
- **Reachability:** effectively nobody: it needs a thousand containers with the same base name.

### F-006: A test's name and its second source of truth have drifted from what it asserts `[tests]`

- **Where:** `tests/test_presets_look.lua:28`: `test("presets data: debuff bars color by dispel type", …)`.
  The post-Apply block (`:56-69`) re-encodes the owner's one-color roles as localized names
  (`env.L["Target special (mine)"]`, …), apart from the `OWNER_BAR_COLOR` table (`:21-24`) the
  first half reads.
- **Problem:** since APR-07 most of the case asserts that the owner's roles are **one color**. The
  name says the opposite. The two role lists are kept by hand in two shapes, so a role added to
  one and not the other narrows what the case checks without turning it red.
- **Impact:** a failure reads as a dispel-color regression when it is a role-color one. This is the
  same function as F-001, so the split that fixes F-001 fixes this too.
- **Reachability:** only the test inventory. The shipped code is correct.

### F-007: Collection split mid-sweep, so AuraMaster runs newer library minors than it ships when LootHistory or TradeCraft is loaded `[cross-addon]`

- **Where:** CLAUDE.md's `Bundles [LibKa0s](…) v1.124.1`, against LootHistory (`v1.128.0`) and
  TradeCraft (`v1.127.0`).
- **Problem:** cross-addon class 2 prints two lines and class 3 prints differing files. Every
  differing file carries a **higher** per-file minor in the newer consumers:
  - `DIAG_MINOR` 15 → 16 and `HEADER_MINOR` 3 → 4;
  - `MODEL_MINOR` 6 → 8 and `ROW_MINOR` 5 → 7;
  - `PREVIEW_MINOR` 2 → 3 and `FIT_MINOR` 2 → 3;
  - majors `Feed` and `ForeverDB` 4 → 5, plus a new `Recipes` major.

  LibStub keeps the highest minor, whatever the load order.
- **Impact:** in a shared session AuraMaster runs DebugLog diagnostics and header-widget code that
  its own suite never exercised. There is **no equal-minor byte divergence**: the hazard is latent,
  not live.
- **Reachability:** any player running AuraMaster together with LootHistory or TradeCraft, every
  session, until AuraMaster is re-vendored.
- **Fix direction:** re-vendor the whole `libs/LibKa0s` and `tests/_kit` folders to the sweep's
  target tag as their own commit (`/dev-copilot:wow-revendor-libka0s`). This is not an edit to
  either side.

## Upstream findings

None. No defect was found in `libs/` or `tests/_kit/`, and both are byte-identical to the
LibKa0s v1.124.1 tag apart from the documented media prune.

## Checked and not a finding

- **Disabled state (anti-pattern #85, slash-commands-§7).** `standDown`
  (`core/LifecycleSetup.lua:116-135`) unregisters every lifecycle event through one list
  (`core/AuraMaster.lua:61-95`). It also stops TimedSpells' and EmptyWatch's hand-registered unit
  frames, cancels the apply, enchant and pass timers, stops the frame picker's OnUpdate, and keeps
  only the permitted `PLAYER_REGEN_ENABLED` while a secure half is owed. `CM.RequestApply` and
  `CM.RequestEnchantReset` refuse to arm while stood down (`modules/ContainerManager.lua:182`,
  `:503`). `tests/test_disabled.lua` asserts on the kit's registration multiset and carries 14
  `-- red under:` notes.
- **Frame picker in combat.** The overlay's keyboard propagation is protected under lockdown
  (`libs/LibKa0s/OptionsKeybinds.lua:37`). `onUpdate` ends a pick the first frame
  `InCombatLockdown()` is true (`modules/FramePicker.lua:76-80`), and `FP.PickFor` refuses in
  combat (`:170-174`). That leaves only a one-frame window.
- **Secret values on the data path.** Live buttons are drawn by Blizzard's `AuraContainer`. The
  `aura.duration > 0` comparisons in `modules/Style*.lua` are on preview placeholders only
  (`Style.PreviewTime`, `Icons.FillPreview`). `TimedSpells.Scan` and `Diagnostics.leftOf` guard
  before they compare. `/am diagnostics` refuses to dump auras while they are secret.
- **Single write path.** The only direct `profile.*` writes outside the schema seam are the
  registry writers' own (`modules/ContainerManager.lua:691-692`, `modules/Presets.lua:199`, `:442-443`).
- **Frame layering.** One `LAYERS` table. The Strata knob's `DIALOG` value predates
  frame-layering-§1 and is tooltipped with `H.StrataTooltip(C.STRATA)` (`settings/Layout.lua:387`).
  The two sibling-relative levels are a ratified deviation row.
- **Docs.** `docs/test-cases.md`, the README badge, the perf bucket citations, the TOC's
  load-bearing notes (enforced by `test_loadorder`, `test_toc_paths`) and CLAUDE.md's gate
  commands all match today's tree.
- **Files in layout-§1's on-notice band (1000-1500 LOC)**, measured by
  `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | tr '\n' '\0' | xargs -0 wc -l | awk '$1>=1000 && $2!="total"'`
  (default scope: tracked authored Lua, `tests/` included):
  - `tests/test_presets_data.lua` 1394, `modules/Anchors.lua` 1332, `core/Database_Migrations.lua` 1298;
  - `tests/test_presetpicker.lua` 1193, `modules/Anchors_Snap.lua` 1164, `tests/test_slash_verbs.lua` 1083;
  - `modules/Container.lua` 1025, `settings/Schema.lua` 1025, `settings/Filters.lua` 1018;
  - `defaults/Presets.lua` 1009, `modules/ContainerManager.lua` 1000.

  None is over the cap. Recorded for orientation, not filed.
