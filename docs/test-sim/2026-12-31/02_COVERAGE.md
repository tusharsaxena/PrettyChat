# Test and sim mode re-look: 02 Coverage (2026-12-31)

`P` a preview draws it, `K` a headless case, `M` a smoke row. There is no test mode, unlock preview or simulator, so `T`,
`U` and `S` are left out. Both clients share one path, so one column stands for both. Rows of earlier bundles are
carried.

| # | Row | P | K | M |
|---|---|---|---|---|
| V1 | the Preview after a save | `P` (P2) | `K:test_save_boxes` (Enter stores the format) | `M:PANEL-36` |
| V2 | the Preview while New holds unsaved text | `P` (P2) | **`—`** before; `K:test_save_boxes` after TS-1 | `M:PANEL-36` |
| V3 | the report names General visibility | `P` (P1, P3) | `K:test_override_report` (two cases) | `M:TEST-18` |
| V4 | the report on Discoveries with its Enable off | `P` (P1, P3) | `K:test_panel_categories` | `M:PANEL-40` |
| V5 | the first-run picker's sample | `P` (P3) | `K:test_skin_picker` (idle moment, combat, disabled) | `M:SKIN-36` |

T3 of 2026-12-30, the one open row there, is V3 and is closed.

## Event-driven features with no scenario step

None: there is no simulator, and no event-driven feature was added.

## Totals, per client

| | before | after |
|---|---|---|
| Rows | 5 | 5 |
| `P` | 5 | 5 |
| `K` only | 0 | 0 |
| no source at all | 0 | 0 |
| rows with no headless case | 1 | 0 |

## Standards check (v2.153.1)

| Rule | Verdict |
|---|---|
| `preview-mode`, *Utility addons with no positionable display: N/A* | no test mode owed |
| `preview-mode`, *Kept current at every release* | a frameless addon owes only *Not applicable*; the three counts were run on the previews anyway. Coverage: V2 lacked a case. Currency: the strings are the client's own, unchanged. Fidelity: compliant, every preview still reads the stored format through the one renderer |
| `preview-mode`, a preview inside the settings panel's canvas owes no marker | P2, not applicable |
| `preview-mode`, the marker on the console report | as ruled in the earlier bundles: the report names itself in its header and in each line's `Test` tag |
| `preview-mode`, *A type-class placeholder* | compliant, still one bare word |
| `testing-§5`, the inventory and the badge | unchanged at 831: no case added or renamed |
