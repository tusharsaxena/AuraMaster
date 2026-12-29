# Summary: LibKa0s v1.148.0 -> v1.149.0

- **Base:** v1.148.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 83, unchanged.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept; the prune left no file more or fewer than before.
- **Adopted:** the scale tooltip names 4 windows and Master scale (LibKa0s#179).
- **Declined:** nothing.
- **Owed in game:** FADE-14, not run yet.
- **Gate:** `lua tests/run.lua --jobs 3` 2738 passed, 0 failed, 1 skipped on Retail; 2737, 0, 2 on WoW Forever. `luacheck` 0/0.
  `tools/spell-research`: 458 passed. Offline perf: no byte, API or frame ceiling moved.
