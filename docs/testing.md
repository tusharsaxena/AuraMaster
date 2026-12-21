# Testing

How to verify Ka0s Aura Master (testing-§6). What to install first is root `DEPENDENCIES.md`; this
page is how to run it. Every command runs from the repo root.

## The green commit gate

Every gating check below must pass before **every** commit (testing-§4):

| Check | Command | Expected |
|---|---|---|
| Headless suite | `lua tests/run.lua` | every suite green; exits non-zero on any failure |
| Headless suite, as WoW Forever | `KA0S_KIT_CLIENT=forever lua tests/run.lua` | the same, under the kit's `forever` profile. The addon serves Retail and WoW Forever, so both runs gate (clients-§6). Cases that pin a client's seed lists assert against the active profile, so each profile's run checks its own client's lists (`tests/test_categories_clients.lua`, `tests/test_defaults.lua`, `tests/test_database_categories.lua`), and the kit's `test_client_globals` suite checks the tracked source against both clients' API sets |
| Headless suite, sharded | `lua tests/run.lua --jobs auto` | the same totals as the serial run (`-j 1`); every suite stands on its own (see [Suite order and `--jobs`](#suite-order-and---jobs)) |
| Headless suite, sharded, as WoW Forever | `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto` | the same, under the `forever` profile |
| Lint | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | `0 warnings / 0 errors` |
| Seed-contract tests | `python3 -m pytest -q tools/spell-research` | every case passed. The spell-research tools' own tests (`tools/spell-research/test_*.py`), which pin the seed contract `docs/validate-seeds.md` runs; offline, no network |
| Syntax-check one file | `luac -p path/to/file.lua` | no output |

`tests/_kit/run-automated-tests.sh --suite lint --suite tests --no-bundle` runs lint and the Retail
suite and writes nothing; `KA0S_KIT_CLIENT=forever tests/_kit/run-automated-tests.sh --suite tests --no-bundle`
runs the suite as WoW Forever. The runner passes the environment through, so `KA0S_KIT_CLIENT` picks
the kit profile for its `tests` suite. Together they may stand in for the Lua rows above (the
runner's `tests` suite is the same sharded-by-default `lua tests/run.lua`); the runner does not run
pytest, so the seed-contract tests stay a command of their own.

`lua tests/run.lua` is **sharded by default** (`jobs = "auto"` in `tests/run.lua`, testing-§14):
contiguous slices of the suite list run in parallel workers and their output is relayed in suite
order. `lua tests/run.lua -j 1` is the serial run. Measured on a WSL2 `/mnt` checkout (1,348
cases): serial 13.4–17.0 s wall at about 60% CPU, sharded (16 workers) 5.6–7.1 s. The rule: the
sharded run MUST match the serial one — the same pass/fail/skip totals, the same case transcript
and the same exit code (the sharded totals line only adds `(N shards)`). A suite that passes only
serially depends on state an earlier suite left behind, and that is the bug to fix, not a reason
to drop back to `-j 1`.

## The four out-of-game suites and their checkpoints

There are two checkpoints — the run and the commit it gates, and the release tag — and a suite's
answer differs between them (automated-tests-§3):

| Suite | Command | Run + commit | Release tag |
|---|---|---|---|
| `lint` | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | **gates** | **gates** |
| `tests` | `lua tests/run.lua`, then `KA0S_KIT_CLIENT=forever lua tests/run.lua` | **gates**, both profiles | **gates**, both profiles |
| `perf` | `lua tests/perf.lua` (the combat scenarios, then the frame budgets of `tests/perf_budgets.lua`; exits 1 on a failed assertion or a budget breach) | does not gate — recorded | **gates** — must be `pass` |
| `complexity` | `bash tests/_kit/run-automated-tests.sh --suite complexity` (lizard over the kit's sighted shadow) | does not gate — recorded | **gates** — `pass` with zero functions above CCN 15 |

`perf` and `complexity` never fail a run and never block a commit (performance-§9, performance-§10);
a threshold that fails a run teaches everyone to reach for `--no-verify`. The **tag** is a separate
checkpoint: the release is cut only when the release run's `manifest.json` shows all four suites at
`pass` and `suites.complexity.warnings` at `0`. A **skip** there is **not evaluated**, never a pass —
install the missing tool and run again. The release command reads the manifest; the runner's own exit
code is unchanged. Recording those runs is `docs/automated-tests/README.md`.

**The complexity suite is sighted.** lizard 1.24.0 reads Lua through a reader that is not a Lua
reader and loses whole functions without a word: a `#` reads as a C preprocessor line, and the bare
words `it`, `class`, `module`, `begin` and `unless` open Ruby-like blocks. The runner therefore never
runs lizard over the tree: it measures a sanitized shadow built by the vendored
`tests/_kit/lizard_sighted.lua`, and compares each file's `function` tokens with the functions lizard
lists. A mismatch means lizard was blind there, and the suite is `fail` with `blindFiles` above 0 in
the manifest (automated-tests-§3). The kit's own `test_lizard_sighted` suite pins the sanitizer.
This repo's former length-operator scanner in `tests/test_lintconfig.lua` is retired, superseded by
that gate.

## What the headless suite is

`tests/run.lua` loads the vendored LibKa0s files in `LibKa0s.xml` order, then the addon's own files
straight from `AuraMaster.toc` (testing-§9), on the mock from `tests/wow_mock.lua` — a thin extender
over the kit's `mock_base.lua` whose aura engine is an ordered call recorder. It then mirrors the
in-game lifecycle (`OnInitialize`, `OnEnable`, the first coalesced apply) and runs the declared suite
list through `Kit.run`, which fails the run on a suite on disk but not declared, or declared but
missing.

The harness proves what can be proved without a client: the filter compiler's plans, the registry and
its migrations, the schema and its write seam, the engine call order, the slash surface, the setup
files' descriptors, and the documentation gates. It cannot see real aura data, secrecy, taint or
drawn frames — that is the smoke suite.

Suites worth knowing by name:

- **`tests/test_bulklog.lua`**: debug-logging-§10, act by act. A page's Defaults, Reset all (live
  and degraded), `CliResetAll`, `CopyFrom` and `ResetPositions` each log one `[Set]` line whose N
  counts only the rows that changed (a `-0` over a `0` is no change), and no per-row line. A profile
  reset or copy logs one line, from its handler; the reset's carries no count. A nested bracket logs
  once. An act an error stops logs its line once, marked ` (stopped by an error)`, counting the writes
  it stored.
- **`tests/test_disabled.lua`**: the stand-down conformance suite slash-commands-§7 requires. Every
  negative assertion reads the kit's recording mock (`__registrations`, `__timers()`,
  `__shownFrames()`, `__svWrites()`, the printed lines), never a handler's return value, because an
  early return is exactly what a draw gate does. Disabling through the write seam unregisters the
  addon's events, messages and timers and hides its frames at the source; re-enabling rebuilds from
  the settings as they are then; the `disabled` and `perf` holds release independently. The slash
  step walks every entry in `NS.COMMANDS`: the reserved verbs, the schema CLI, `containers`,
  `select`, `diagnostics`, `profile` and the bare `/am` (which opens the panel) answer normally, and
  only the feature verbs refuse on the collection's one line with no SavedVariables write. The launcher's left-click still
  opens the panel; its right-click menu grays *Locked* and *Test mode*, and a grayed entry clicked
  anyway writes nothing. The negative steps carry testing-§12
  falsification comments.
- **`tests/test_settings_pin.lua`** — the settings-layout guard (item 020). Every schema row's stored
  path, type, default, range and choice keys, and every leaf of the shipped profile defaults and the
  container template, must equal `tests/settings_pin.lua`, a snapshot `tests/settings_pin_snapshot.lua`
  renders. A layout pass moves, regroups and relabels rows and changes none of these. A change that
  means to (a migration, a new setting) regenerates the snapshot in its own commit.
- **`tests/test_docs.lua`** — no angle-bracket placeholder in `README.md` (CurseForge strips them),
  US spelling in every authored file against localization-§5's published lists, and the
  `## Documentation map` agreeing with `docs/` in both directions, and every `file:line` citation in
  `docs/*.md`, `DEPENDENCIES.md` and `README.md` naming an existing file and a non-blank line. Each
  citation must also still point at what its sentence names: the sentence gives at least one name in
  backticks (a table row is one sentence; a line in a fenced block names everything on it), and one
  of those names sits within 3 lines of the cited range. A line that moved under a citation fails
  this, where existence alone passes. It is a heuristic, not a proof: whether the cited code still
  does what the prose says is still for review to decide.
- **`tests/test_sample_names.lua`** — no `Sample…` or `Mock…` person literal in any tracked file
  outside `libs/`, `tests/` and the frozen bundles (preview-mode *Sample characters*, rule 6): every
  named sample person comes from LibKa0s-Sim-1.0's `Sim.Sample` and `Sim.SampleCrowd`. Aura Master
  draws none today, and this keeps a list of its own from arriving unseen.
- **`tests/test_preview_currency.lua`** — every test-mode placeholder and Text sample names a spell its
  client has, with that client's own name and icon (preview-mode, *Kept current at every release*;
  clients-§5). Each client's sets in `core/Constants.lua` are read against the newest
  `docs/spell-research/<date>-<client>/raw/` bundle's `SpellName` and `SpellMisc`, so both clients'
  sets are checked on either kit profile, and the running client must publish its own. A planted
  missing id, wrong name and wrong icon prove the scan can fail.
- **`tests/test_lintconfig.lua`** — `.luacheckrc` carries no blanket suppression, so `0/0` is a
  statement about the code, and every `read_globals` name is one some authored file reads as a
  global, so a retired API (anti-pattern #10) cannot be declared back into lint-clean.
- **`tests/test_vendor_sync.lua`** — `libs/LibKa0s/` and `tests/_kit/` are byte-identical to the
  LibKa0s tag named in `CLAUDE.md`. With no `../LibKa0s` checkout beside this repo it records a
  **skip with its reason**, not a pass (testing-§11).
- **`tests/_kit/test_eol.lua`** — the working tree agrees with `.gitattributes`, and `.gitattributes`
  is line-endings-§5's canonical body.
- **`tests/_kit/test_layout_cap.lua`** — every authored `.lua` over layout-§1's 1500-line cap is in
  the `### Files over the 1500-line cap` census in `docs/ARCHITECTURE.md`, with a terminal state,
  and no census row outlives its breach.
- **`tests/_kit/test_toc_paths.lua`** — every `core\`, `modules\` or `settings\` path a comment
  line of `AuraMaster.toc` names resolves to a tracked file, or to a folder one sits in (kit
  revision 68, toc-file-§5). A stale path in a load-order note fails the suite.
- **`tests/_kit/test_foreverdb_loads.lua`** — no addon file loads ForeverDB, ForeverDB_Full or
  ForeverDB_Locales itself (kit revision 78, performance-§14): the library's load scheduler is the
  one loader. AuraMaster reads no ForeverDB data and carries no allowlist file.
- **`tests/_kit/test_diagnostics_contract.lua`** — the shared debug-logging-§14 diagnostics contract,
  run against this addon's own slash dispatcher through `Kit.diagnostics` in `tests/run.lua`: both
  forms, both while disabled, append, ungated, the branded markers, logging turned on for the
  session (no second enable line when it is already on), and no `diag` or `dx`.
- **`tests/test_fade.lua`** — the window fade (LibKa0s#98). The kit (revision 76) sets
  `LIBKA0S_FADE_MODE = "instant"`, so every fade completes inside its show or hide call and every
  other suite asserts end states unchanged. This suite switches the library to `W.FadeMode("live")`
  for a case, advances it with `W.FadeStep(seconds)` or `W.FadeFinish()`, and restores it with
  `W.FadeMode(nil)`. The kit's base mock answers `GetAlpha` with the frame and does not fire `OnHide`
  from `Hide`, so the suite gives the frames it watches an alpha recorder and a client-like `Hide`.
  Test mode's placeholder holder (TS2-1) is read through its fader's own `Alpha()`, since the holder
  is built inside the switch, after any recorder could be put on it.

### Suite order and `--jobs`

`lua tests/run.lua --jobs N` (or `--jobs auto`, this runner's default) fans the suites out to N
child runs, each started with `--shard I/N`. Every shard loads every suite file, so what a suite
publishes at load time is there everywhere, but runs only its own contiguous slice of the suite
list in `tests/run.lua`. `auto` picks N from the machine and from its free memory, so the slice
boundaries move from one machine, and one moment, to the next: **every suite has to stand on its
own**. It may not lean on state an earlier suite left behind, and it must not leave behind state
that would trip a later one. A suite that moves a shared setting (a skin, a profile value, test
mode, a fade mode) puts it back before it ends; a suite that needs a state sets it up itself.

What every shard does share is the boot in `tests/run.lua`, which runs before any suite: the
starters fixture, `OnInitialize`, the picker baseline, `OnEnable`, the first coalesced apply and
Ka0s Default worn on both kit profiles. A suite may rely on that, and on nothing a sibling suite
did. No helper is needed beyond it today.

To check one suite alone, run it as its own shard: `lua tests/run.lua --shard I/N`, where N is the
number of entries in the suite list in `tests/run.lua` and I the suite's place in it (add
`KA0S_KIT_CLIENT=forever` for the other client). Sweeping every I on both clients, and
`--jobs 2`, `3`, `4`, `5`, `7` and `auto`, found no order dependency on 2026-12-17. The green
gate's `--jobs auto` rows are what catch a new one.

## The degraded environment

`tests/degraded_env.lua` builds a second, complete environment from the TOC with **LibKa0s left
out**, so every setup file takes its real degradation stub — the options stub has to complete the
load, the slash stub has to answer, the perf stub has to carry every member the addon calls
(testing-§8). Suites compare that environment against the live one; nothing hand-stubs a namespace
member to test it. `tests/fresh_env.lua` builds an isolated, fully loaded environment for any suite
that mutates state, so suite order cannot change a result. Its first profile, and the shared
environment's, hold `tests/starters_fixture.lua`'s four containers (the starter set a new profile got
before schema v19, which most suites read as their furniture: an icon row at id 2, a target container
at 3, a text container at 4), written just before the first `PrepareProfile`; every later preparation
seeds the real Simple preset, and `fresh_env({ simple = true })` keeps the real first-run seed
(`tests/test_presets_seed.lua`). Both builders reuse the runner's one
`Loader`, mock builder and load lists (`AM_TEST.Loader`, `AM_TEST.buildMocks`,
`AM_TEST.loadedLibFiles` / `loadedAddonFiles`): a build re-RUNS the cached chunks and never re-reads
a file, which is what keeps the gate fast (testing-§14). A builder that `dofile`s its own
`tests/_kit/loader.lua` gets an empty chunk cache and re-parses the whole tree per environment.

## The case inventory and the badge

`docs/test-cases.md` is the authoritative list and pass count, **generated**, never hand-written
(testing-§5):

```sh
lua tests/run.lua --list > docs/test-cases.md
```

Whenever a case is added, removed or renamed, or the pass count moves, regenerate it and update the
README's `Tests` badge (`Tests-X%2FY_passing`) in the same change. A skip is shown as a skip, never
folded into either figure. This page quotes no count, so there is nothing here to drift.

## In-game

`docs/smoke-tests.md` is the in-game suite, run before a release, after an `## Interface:` bump and
after a re-vendor, on each client the TOC declares (its FOREVER theme is the WoW Forever pass). It covers what only a live client can: the engine drawing real auras, secrecy and
the deferral path, taint, dragging, the frame picker and the settings panel.
