# Summary: LibKa0s v1.151.0 -> v1.151.1

- **Base:** v1.151.0, from the provenance line. Four file minors moved: Options 44 to 45, OptionsWidgets 50 to 51,
  OptionsSaveBox 1 to 2, WidgetsSaveBox 1 to 2. The test kit stays at revision 84.
- **For free, on the New format box:** the green look keeps its two seconds when the box is drawn again after a save, as
  when another message is picked and the first one picked back; and a refresh that changes nothing makes no garbage.
  Reset message drops the text of its own message by place, which is what it did here already.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept. The prune left the same files as before, and removed the ten Forever files
  the copy brought: ForeverDB, ForeverDBCreatures, ForeverDBLoad, ForeverDBSources, ForeverDBSpots, ForeverDBStore,
  GatherNodes, Recipes, RecipesForever and `LibKa0sForever.xml`. No TOC line, README credit or stub changed.
- **Adopted:** nothing. **Declined:** nothing. **Unreached:** nothing.
- **Smoke:** no new row. PANEL-36 and PANEL-37, still without a result, are to be run on this version.
- **The v1.151.0 bundle has no summary.** Its adoption, the New format box, is `aa33b57`.
- **Gate:** `lua tests/run.lua` 801 passed, 0 failed, 1 skipped on Retail and on WoW Forever, with `--jobs 1` and with
  `--jobs 4`. `luacheck` 0/0 in 79 files. `tools/seeds`: 21 passed.
