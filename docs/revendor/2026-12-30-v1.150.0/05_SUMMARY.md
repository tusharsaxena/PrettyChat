# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. The one file minor that moved, ForeverDBCreatures 5 to 6, is pruned here.
- **For free:** test kit 83 to 84. Nothing the player sees, so no smoke row.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept. The prune left the same files as before, and removed the ten Forever files
  the copy brought: ForeverDB, ForeverDBCreatures, ForeverDBLoad, ForeverDBSources, ForeverDBSpots, ForeverDBStore,
  GatherNodes, Recipes, RecipesForever and `LibKa0sForever.xml`. No TOC line or README credit changed.
- **Adopted:** nothing. **Declined:** nothing. **Unreached:** nothing.
- **Gate:** `lua tests/run.lua` 785 passed, 0 failed, 1 skipped on Retail and on WoW Forever, the same with `--jobs auto`.
  `luacheck` 0/0 in 77 files. `tools/seeds`: 21 passed.
