# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. One minor moved, `ForeverDBCreatures.lua` 5 -> 6, in a file this addon
  prunes. The full table is in `01_DELTA.md`. No span bundle and no base correction were owed.
- **What changed here:** the test kit only, revision 83 -> 84 (`framework.lua`, `degradation.lua`). `libs/LibKa0s/` is
  unchanged after the prune, so nothing a player sees moves and no smoke row is owed.
- **Delivered by the copy:** the kit's degradation check knows `RecipeTaught`. No suite here stubs ForeverDB.
- **Contract blockers:** none.
- **Declarations:** the icons and forever lines are kept. `tools/prune-icons.lua` removed 5824 icon files, the 362 files of
  the `callout` sound packs, and the ten Forever files: `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
  `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`, `Recipes.lua`,
  `RecipesForever.lua` and `LibKa0sForever.xml`. All of them came with this copy; none was tracked here before.
- **TOC, README credits, stub mirrors:** nothing to change.
- **Adopted, declined, unreached:** nothing. There was no candidate, so there is no `04_EXECUTION_PLAN.md`.
- **Gate:** `lua tests/run.lua`, plain and with `--jobs auto`: 2738 passed, 0 failed, 1 skipped on Retail; 2737, 0, 2 on
  WoW Forever. `luacheck` 0/0 in 252 files. `tools/spell-research`: 458 passed.
