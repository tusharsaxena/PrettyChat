# Test and sim mode re-look: 02 Coverage (2026-12-31, third run)

`P` a preview draws it, `K` a headless case, `M` a smoke row. There is no test mode, unlock preview or simulator, so `T`,
`U` and `S` are left out. Both clients share one path, so one column stands for both. W1 to W3 of the last bundle did
not change and are carried.

| # | Row | P | K | M |
|---|---|---|---|---|
| X1 | login with the addon on, picker not yet seen | `P` (P3) | `K:test_skin_picker` (shown at the idle moment, sample filled, nothing left armed) | `M:FOREVER-16` |
| X2 | login with the addon off | n/a: nothing is drawn | `K:test_skin_picker` (nothing shown), `K:test_disabled` 4d and 4e (nothing stored) | `M:STATE-9` |

## Event-driven features with no scenario step

None: there is no simulator, and no event-driven feature was added.

## Totals, per client

| | count |
|---|---|
| Rows | 2 |
| `P` | 1 |
| n/a | 1 |
| `K` only | 0 |
| no source at all | 0 |
| rows with no headless case | 0 |

## Standards check (v2.154.0)

| Rule | Verdict |
|---|---|
| `preview-mode`, *Utility addons with no positionable display: N/A* | no test mode owed |
| `preview-mode`, *Kept current at every release* | a frameless addon owes only *Not applicable*; the three counts were run on the previews anyway. Coverage: no gap. Currency: the strings are the client's own, unchanged. Fidelity: compliant, the previews and their renderer are untouched |
| `preview-mode`, the sample people | compliant, still one bare word |
