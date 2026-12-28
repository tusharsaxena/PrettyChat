# Summary: LibKa0s v1.145.0 -> v1.148.0

- **Base:** v1.145.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 82 -> 83.
- **For free:** composed rows say their default at the hover.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept. The prune removed the undeclared icons and sounds and the ten Forever
  files (ForeverDB, ForeverDBCreatures, ForeverDBLoad, ForeverDBSources, ForeverDBSpots, ForeverDBStore, GatherNodes,
  Recipes, RecipesForever and `LibKa0sForever.xml`). No TOC line and no README credit changed.
- **Adopted:** Tool window scale (`window.toolScale`), in the re-vendor's own commit.
- **Later items:** none. Nothing declined, so no issue was filed.
- **Owed in game:** PANEL-33 and PANEL-34, not run yet.
- **Gate:** `lua tests/run.lua` 784 passed, 0 failed, 1 skipped on Retail; the same on WoW Forever; the same with `--jobs`.
  `luacheck` 0/0. Complexity: 0 over CCN 15 (max 15). `tools/seeds`: 21 passed.
- **Offline perf** (recorded, not a commit gate): 19 checks on each kit profile. One byte ceiling moved in `tests/perf.lua`, `reportDiagnostics`, for the library's own
  4,423 bytes. After that, all are within.
