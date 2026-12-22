# 02 Candidates

From `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0` and the CHANGELOG v1.138.0 block (*What a consumer owes* / *To adopt* lines), against the majors this addon consumes (01_DELTA 3e).

| # | Candidate | Class | Evidence | Note |
|---|---|---|---|---|
| 1 | Icon crop API (`Core.ICON_CROP`, `CropIcon`, `SetIcon`, `IconFloor`, `W.IconText` at 0.08) | B | CHANGELOG v1.138.0 *The icon crop at 0.08* | Addon code has no hand-written crop of game icon art (`grep -rn "TexCoord\|0\.07\|0\.08"` outside libs/tests finds none); check at IR-R. |
| 2 | #154 stepped diagnostics report | A/B | CHANGELOG v1.138.0 *The diagnostics report fills a step a frame* | Already `stepReports = true` (`core/DebugLogSetup.lua:248`); the check (and any performance.md deviation) is IR-R's. |
| 3 | #160 kept bodies across every switch, first visit above the fold | A | CHANGELOG v1.138.0 *Kept tab bodies* | Reaches the addon through the library; the profile-change `O.ViewSwitch` wiring is IR-R's check. |
| 4 | #140 bounded header title, `S.Font` role (#143) | A | CHANGELOG v1.138.0 | Delivered on the copy. |
| 5 | #142 TooltipBlock roles, #141 waypoint provider, #155-#158 ForeverDB/Recipes, #159 stepped export, #161 ReorderPool, #162 VirtualBand | B/C | CHANGELOG v1.138.0 | Not in this addon's adoption-matrix row. |
