# Test and sim mode re-look: 02 Coverage (2026-12-31, second run)

`P` a preview draws it, `K` a headless case, `M` a smoke row. There is no test mode, unlock preview or simulator, so `T`,
`U` and `S` are left out. Both clients share one path, so one column stands for both. V1 to V5 of the last bundle are
carried; V1 and V2 are W1 and W2 here.

| # | Row | P | K | M |
|---|---|---|---|---|
| W1 | the Preview after Enter or Okay | `P` (P2) | `K:test_panel_categories` | `M:PANEL-16` |
| W2 | the Preview while New holds text not yet stored | `P` (P2) | **`—`** before; `K:test_panel_categories` after TS-1 | `—`, see 03 |
| W3 | New after a refused text | n/a: the box, not a preview | `K:test_panel_categories` | `M:SLASH-9`, `M:SLASH-11` |

## Event-driven features with no scenario step

None: there is no simulator, and no event-driven feature was added.

## Totals, per client

| | before | after |
|---|---|---|
| Rows | 3 | 3 |
| `P` | 2 | 2 |
| n/a | 1 | 1 |
| `K` only | 0 | 0 |
| no source at all | 0 | 0 |
| rows with no headless case | 1 | 0 |

## Standards check (v2.154.0)

| Rule | Verdict |
|---|---|
| `preview-mode`, *Utility addons with no positionable display: N/A* | no test mode owed |
| `preview-mode`, *Kept current at every release* | a frameless addon owes only *Not applicable*; the three counts were run on the previews anyway. Coverage: W2 lacked a case. Currency: the strings are the client's own, unchanged. Fidelity: compliant, the Preview still reads the stored format through the one renderer |
| `preview-mode`, the sample people | compliant, still one bare word |
| `testing-§5`, the inventory and the badge | unchanged at 818: no case added or renamed |
