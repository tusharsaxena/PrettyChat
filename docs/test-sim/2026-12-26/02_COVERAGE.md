# Test and sim mode re-look — 02 Coverage (2026-12-26)

Rows are `01_INVENTORY.md` 1.1's S1 to S7; earlier rows are carried by reference with their Phase 2b moves.
Columns: P (a one-shot preview draws it), K (suites), M (smoke). No test mode, unlock preview or simulator,
so T, U and S are omitted. The client pair is shown where a row differs; every row here is the same path on
both clients and its smoke row says "on both clients".

| # | Row | P | K | M (R and F) |
|---|---|---|---|---|
| S1 | the Test report fills in steps, pointer "N to come" | `P` (P1) | `K:test_panel` (header in the click's frame), `tests/perf.lua` reportTestFill | `M:TEST-13` |
| S2 | a report asked while another fills | `P` | library queue suites | `M:TEST-16` |
| S3 | the eye's sample lands after the picker | `P` (P3) | `K:test_skin_preview:99`, `K:test_skin_picker:97` | `M:TEST-14` |
| S4 | Copy, a report, diagnostics drain the sample first | `P` | `K:test_skin_preview:239` | `M:TEST-16` |
| S5 | Clear or the stand-down stops a fill | `P` | `K:test_disabled:273` | `M:TEST-15` |
| S6 | a string select redraws the editor and its Preview alone | `P` (P2) | `K:test_panel_categories:1082` | `M:PANEL-31` |
| S7 | the launcher's *Open skin selector* opens the picker (and P3) | `P` | `K:test_launcher_skin_entry:41,51` | launcher rows |

## Event-driven features with no scenario step

None: no simulator, and none of S1 to S7 is driven by a game event.

## Totals

| | 2026-12-16 after | new | **now** (each client) |
|---|---|---|---|
| New-row count | — | 7 | 7 |
| `P` (seen before met) | — | 7 | **7** |
| `K` or `M` only | — | 0 | **0** |
| `—` | — | 0 | **0** |

The 2026-12-16 matrix's one open cell, R25's record (TS-2 there, TEST-12), is still empty in substance (03,
side findings); its TS-3 stays Deferred.

## Standards check

Against the fetched v2.142.0. Each rule compliant unless stated.

| Rule | Where | Verdict |
|---|---|---|
| preview-mode, *Utility addons with no positionable display: N/A* (no test mode owed) | frameless | not applicable |
| preview-mode, the marker rule's scope: a preview drawn only inside the settings panel's own canvas is outside it | P2 | not applicable |
| preview-mode, the console report as a marked preview | P1, P3 in the library's debug console; the report labels itself in its header and every line's `Test` tag | as ruled in the 2026-12-09, 12-14 and 12-16 bundles (not a finding; an owner overrule would be a standard question) |
| preview-mode, *A type-class placeholder* | the bare word, never a person shape | compliant |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | no id in any preview | compliant |
| preview-mode, *Kept current at every release*: Coverage | S1 to S7 drawn by the previews themselves | compliant |
| preview-mode, *Kept current*: Currency | client-held format strings; Interface unchanged | compliant |
| preview-mode, *Kept current*: Fidelity | `PrettyChat:Test`, `NS.RenderSample`, `PLAIN_SLOTS` unchanged; the stepped write still lands every line (tests drain the fill and read the lines) | compliant |
| performance-§13 (the frame budget the STEP change answers) | `tests/perf.lua` four scenarios | compliant (not a preview rule; recorded for context) |
| testing-§5 (inventory and badge) | README badge 780/780, matching the baseline | current |
