# Summary: LibKa0s v1.145.0 -> v1.148.0

- **Base:** v1.145.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 82 -> 83.
- **For free:** composed rows say their default at the hover.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept. The prune removed the undeclared icons and sounds and the ten Forever
  files (ForeverDB, ForeverDBCreatures, ForeverDBLoad, ForeverDBSources, ForeverDBSpots, ForeverDBStore, GatherNodes,
  Recipes, RecipesForever and `LibKa0sForever.xml`). No TOC line and no README credit changed.
- **Adopted:** Tool window scale (`general.toolScale`), in the re-vendor's own commit.
- **Restamped:** rows whose words this addon replaces after the composer now carry `defaultAfter`, so they say their default.
- **Later items:** none. Nothing declined, so no issue was filed.
- **Owed in game:** FADE-12 and FADE-13, not run yet.
- **Gate:** `lua tests/run.lua` 2737 passed, 0 failed, 1 skipped on Retail; 2736, 0, 2 on WoW Forever; the same with `--jobs`.
  `luacheck` 0/0. Complexity: 0 over CCN 15 (max 15). `tools/spell-research`: 458 passed.
- **Offline perf** (recorded, not a commit gate): 76 checks on each kit profile, all within their ceilings; no ceiling moved.
