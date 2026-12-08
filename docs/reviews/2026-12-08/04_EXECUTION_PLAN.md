# AuraMaster — execution plan, 2026-12-08

## Milestones

| # | Milestone | Done when |
|---|---|---|
| M1 | Release gate clear | Complexity run shows 0 warnings; the suite is green on both profiles; the inventory and badge match |
| M2 | Runtime hardening | C-02 through C-05 are in; the suite is green on both profiles; luacheck is 0/0; the inventory and badge match |
| M3 | Re-vendor (cross-repo, with the collection sweep) | The re-vendor commit is in. Cross-addon class 2 prints one line, and class 3 prints nothing beyond the media prune |

## Tasks

| Task | Role | Implements | Files |
|---|---|---|---|
| T1 | test-author | C-01 (F-001, F-006) | `tests/test_presets_look.lua`, `tests/test_presets_data.lua`, `docs/test-cases.md`, `README.md` (badge) |
| T2 | lua-refactorer | C-02 (F-002) | `core/Database.lua`, `tests/test_database_steps.lua`, `docs/test-cases.md`, `README.md` |
| T3 | perf-hygiene | C-03 (F-003) | `modules/Container.lua`, `tests/perf.lua`, `docs/performance.md` |
| T4 | taint-hardening | C-04 (F-004) | `modules/EmptyWatch.lua`, `core/Secrets.lua`, a new or existing suite (`tests/test_emptywatch.lua`), `docs/test-cases.md`, `README.md` |
| T5 | lua-refactorer | C-05 (F-005) | `modules/ContainerManager.lua`, `tests/test_containermanager.lua` |
| T6 | revendor | C-06 (F-007) | `libs/LibKa0s/`, `tests/_kit/`, `CLAUDE.md`, `DEPENDENCIES.md` (through `/dev-copilot:wow-revendor-libka0s`) |

## Critical path and concurrency

- **T1, T2 and T4** each touch `docs/test-cases.md` and the README badge, so they **serialize**.
  Regenerate the inventory once per commit, last.
- **T3** touches `modules/Container.lua`, `tests/perf.lua` and `docs/performance.md`. Those are
  disjoint from the rest, so it is **parallelizable** with T1, T2, T4 and T5.
- **T5** touches `modules/ContainerManager.lua` and `tests/test_containermanager.lua`. Disjoint,
  so **parallelizable**. If it adds a case, it joins the inventory serialization.
- **T6** replaces `tests/_kit/` and `libs/LibKa0s/` whole. It runs **alone, last**, after M2 is
  green. The kit it brings may move counts or lint, so re-run the full battery after it.

## Checkpoints

1. After T1: re-run the complexity suite into scratch (`--no-bundle`) and confirm 0 warnings. The
   owner looks before M2.
2. After T2: the owner reads the transactional-runner diff (it touches every future migration),
   then runs the C-02 smoke against a backed-up SavedVariables.
3. Before T6: confirm the collection sweep's target tag with the owner.

## Commits (one per task)

- `T1: split the two CCN-warned preset cases along their claims (F-001, F-006)`
- `T2: a schema step that raises leaves every profile as it found it (F-002)`
- `T3: build the [Filter] view line only behind the debug gate (F-003)`
- `T4: ask IsSecret before comparing a dispel name or a key (F-004)`
- `T5: CM.UniqueName never answers a taken name (F-005)`
- `T6: re-vendor LibKa0s <tag> (F-007)`

Each commit carries the inventory and badge if its count moved. Nothing is pushed or tagged
without the owner's instruction.
