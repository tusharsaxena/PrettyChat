# 02 Candidates

From `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0` and the CHANGELOG v1.139.0 block (*What a consumer owes* lines), against the majors this addon consumes (01_DELTA 3e).

| # | Candidate | Class | Evidence | Note |
|---|---|---|---|---|
| 1 | FU-LK-VB: VirtualBand never redraws inside its own pass (WidgetsVirtualBand 2) | A | CHANGELOG v1.139.0 *The band is never redrawn inside its own pass* | Delivered on the copy; this addon draws no band. |
| 2 | FU-LK-TIPFONT: tooltip role fonts survive another addon's `OnShow` (TooltipBlock 5, Roles 2) | A | CHANGELOG v1.139.0 *A tooltip's role fonts survive* | Delivered; no TooltipBlock lookup here. |
| 3 | FU-LK-POOL: pooled reorder list kinds, heights, headings, host widgets, stepped build (WidgetsReorder 9, WidgetsReorderPool 2) | B | CHANGELOG v1.139.0 *The pooled reorder list takes kinds…* | This addon has no reorder list. |
| 4 | FU-LK-KEEP: `O.KeepOwn` / `O.KeepDefer` for kept tab bodies (OptionsTabbed 6) | B | CHANGELOG v1.139.0 *A kept tab body carries the host's own objects* | The stub half is the 3g blocker, already fixed; host adoption is not named for this addon. |
| 5 | FU-LK-163: ExportWindow chat, host rows, memory; ExportChat (ExportWindow 4, ExportChat 1) | C | CHANGELOG v1.139.0 *The export window prints to chat* | This addon consumes no Export major. |
