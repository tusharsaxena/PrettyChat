# 03 Decisions

This was a non-interactive run: a workflow subagent decided under the lead's adoption rule (adopt what names this addon as an adopter, or what is a MUST or a *What a consumer owes* obligation; decline the rest here, filing no issue). No item met the adopt bar with work left to do, so nothing was implemented.

| # | Item | Decision | Reason | Source |
|---|---|---|---|---|
| A1 | PF-LK-04 picker close settles an empty store on `DefaultSkin()` | delivered (class A) | `get` already answers `DefaultSkin()`; no `MODULES` pin to re-pin | CHANGELOG v1.131.0; Options document lines 24-31 |
| A2 | OptionsFlow minor 4 report over every page | checked, clean | `tests/test_flow_report.lua` passes | lead's rule |
| D1 | TooltipBlock `perfParent` (PF-LK-02) | declined | TooltipBlock is not consumed; the changelog names Item Search, Loot History and Trade Craft only; settled at v1.124.0 | CHANGELOG v1.131.0; `docs/revendor/2026-12-01-v1.124.0/02_CANDIDATES.md:27` |
| D2 | Perf `(no bucket fired)` (PF-LK-01) | declined | Perf is not consumed, under the `performance-§12` exemption | CHANGELOG v1.131.0; `docs/ARCHITECTURE.md:66` |

No GitHub issue was filed (the lead's rule records declines here). No contract blocker was found (01_DELTA 3g). No candidate was skipped or left unreached.
