# Execution plan

One commit, RV-PC.

1. The payload whole, the provenance line, the prunes by `tools/prune-icons.lua`.
2. Tests first, red without the row: `tests/test_window_tab.lua` (the fourth row, its default, a write through the
   addon's seam, `W.ToolScale`, and an open console resized at once) and `tests/test_panel.lua` (a composed row
   says its default once).
3. `toolScale = true` in `settings/SchemaWindow.lua`, `toolScale = 1` in `defaults/Profile.lua`. An added key, so no schema step.
4. The pins `01_DELTA.md` lists, docs, and smoke rows PANEL-33 and PANEL-34.
5. The offline perf ceilings the payload and the row move.
