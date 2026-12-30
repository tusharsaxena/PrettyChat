# Test and sim mode re-look: 02 Coverage (2026-12-30)

`P` a preview draws it, `K` a headless case, `M` a smoke row. There is no test mode, unlock preview or simulator, so `T`,
`U` and `S` are left out. Both clients share one path, so one column stands for both. Rows of earlier bundles are
carried.

| # | Row | P | K | M |
|---|---|---|---|---|
| T1 | a console at another scale | `P` (P1, P3) | `K:test_window_tab` (the open console resizes) | `M:PANEL-33` |
| T2 | a name or a sum of money in the format's color | **`—`** before; `P` (P1, P2, P3) after TS-1 | `—` before; `K:test_defaults` (three cases) after | `—` before; `M:TEST-17` after |
| T3 | the report says that visibility is holding messages back | **`—`** (TS-2) | `—` | `—` |

T2 before: 52 of the 94 messages had a slot drawn in an item link's green that chat does not draw that way.

## Event-driven features with no scenario step

None: there is no simulator, and no event-driven feature was added.

## Totals, per client

| | before | after |
|---|---|---|
| Rows | 3 | 3 |
| `P` | 1 | 2 |
| `K` only | 0 | 0 |
| `—` | 2 | 1 |

## Standards check (v2.153.1)

| Rule | Verdict |
|---|---|
| `preview-mode`, *Utility addons with no positionable display: N/A* | no test mode owed |
| `preview-mode`, *Kept current at every release* | a frameless addon owes only *Not applicable*; the three counts were run on the previews anyway. Coverage: T2, T3. Currency: strings held by the client, unchanged. Fidelity: T2, fixed; every hint is now checked against Blizzard's own signature |
| `preview-mode`, a preview inside the settings panel's canvas owes no marker | P2, not applicable |
| `preview-mode`, the marker on the console report | as ruled in the earlier bundles: the report names itself in its header and in each line's `Test` tag |
| `preview-mode`, *A type-class placeholder* | compliant, still one bare word |
| `testing-§5`, the inventory and the badge | regenerated: 788 |
