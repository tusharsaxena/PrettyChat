# Analysis — 20261217-221938

- **Addon:** PrettyChat 2.0.0 → 2.1.0 (release run, `--release 2.1.0`; [`manifest.json`](manifest.json) `addonVersion` reads 2.0.0 because the run gates the tree before the bump is written)
- **Verdict:** green
- **Commit:** `6ecdcf1` (feat/2026-12-17-release-2.1.0)
- **Previous run:** `20261210-234155` (the 2.0.0 release run)

## Headline

The 2.1.0 release run is green on every suite that ran: lint 0/0 over 76 files, 770 of 771 cases passed with 1 skip and 0 failures, and no function above CCN 15 with `blindFiles` 0 and `crashedFiles` 0 ([`manifest.json`](manifest.json)). Perf was skipped under the addon's ratified `performance-§12` no-combat-path exemption, so the release gate covered three measured suites plus that recorded exemption. The headless suite was also run under the Forever kit profile (`KA0S_KIT_CLIENT=forever`, no bundle) and returned 770 passed, 0 failed, 1 skipped, 771 total. Two files newly crossed into the 1000–1500 band and carry their first disposition; nothing else is owed.

## Suites

| Suite | Status | Result | Artifact | Moved since `20261210-234155` |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 76 files | [`lint.txt`](lint.txt) | 74 → 76 files, still 0/0 |
| tests | pass | 770 passed, 1 skipped, 0 failed, 771 total (Retail profile); Forever profile 770 passed, 1 skipped, 0 failed, 771 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +34 passed, +34 total (736/1/737 before) |
| perf | skip | 0 scenarios: `performance-§12` no-combat-path exemption (ratified; `docs/ARCHITECTURE.md` → Documented deviations) | none (skipped) | No (skip on every run) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | +818 NLOC, +69 functions; see What moved |

| Metric | Value |
|---|---|
| Total NLOC | 63308 |
| Functions | 1780 |
| Avg NLOC / function | 7.3 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 61.4 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 2 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**perf (skip).** This is the second of the two sanctioned reasons: the addon holds a recorded `performance-§12` no-combat-path exemption, cited to its `## Documented deviations` row, and brackets nothing by design. It is a standing fact, not a tooling gap. Runtime cost was not measured on this run, and the README's 2.1.0 Version History row says so, as the 2.0.0 row did.

**tests (1 skip).** The skipped case is the diagnostics-contract opt-out case, which does not apply because this addon keeps the default `Kit.diagnostics.enablesLogging` (see [`tests.txt`](tests.txt)). It is counted in the total and not in `passed`.

**complexity.** 0 functions above CCN 15; the one at the limit is `listSettings` (`settings/Slash.lua`:377–436, [`complexity.txt`](complexity.txt)).

## What moved

- **lint:** 0/0, now over 76 files (74 before): `settings/SchemaWindow.lua` and `tests/test_window_tab.lua` are new.
- **tests:** 737 → 771 cases, 736 → 770 passed, skip unchanged at 1. The 33 commits (25 without merges) since `2.0.0-release` carry the Categories page work (PC-20 gate notice, PC-21 muted tabs, PC-22 Test this category), the fifteen progression strings (PC-23), the General > Window fade rows (FF-2), two test/sim passes (TS, TS2) and four LibKa0s re-vendors (v1.132.0 to v1.135.0).
- **perf:** skip on both runs, same reason.
- **complexity:** 62490 → 63308 NLOC and 1711 → 1780 functions; avg NLOC 7.2 → 7.3, avg tokens 60.4 → 61.4, avg CCN 2.1 and max CCN 15 unchanged, warnings 0. Band files 0 → 2 (both newly crossed, below); over-cap, blind and crashed files 0. `GlobalStrings/GlobalStrings.lua` stays out of the band count as generated non-shipping data (`Kit.layoutCap.exempt`).
- **Forever profile:** 736/1/737 → 770/1/771, the same as Retail.

**The first gate run.** The collection's first release-gate run on 2026-12-17 was refused in 15 of 21 addons. This addon's own first run (`20261217-215101`, same commit `6ecdcf1`) was green on every gate, with no CCN warning; its record is in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/PrettyChat/`. No REL-FIX commit was needed here. This bundle is the release run taken with the rest of the collection afterwards.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `settings/Panel.lua` | 1059 | **Newly crossed; Accepted.** 956 at 2.0.0. The Categories page work (PC-20 to PC-22, TS-1). Seam: the Categories page (`buildStringRow` to `buildCategoriesBody`) lifts out whole into a sibling. Re-check trigger 1150. |
| 1000–1500 (on notice) | `tests/test_panel_categories.lua` | 1076 | **Newly crossed; Accepted.** 785 at 2.0.0. Case growth for PC-20 to PC-23 and TS-1. Seam: the per-string editor cases lift out into a sibling suite. Re-check trigger 1150. |

The full dispositions are in [`RESULTS.md`](../RESULTS.md).

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21 addons)
- **Files reviewed:**
  - test-mode data: `modules/Override.lua` (`CLASS_SAMPLE` and `TYPE_SAMPLE` placeholder tables behind `NS.RenderSample`, the `/pc test` report and the per-string Preview; since TS-1 also the `PLAIN_SLOTS` hint)
  - simulator scenarios: none. The addon has no simulator; `tests/test_menu_sim_scope.lua` is the guard that holds it so
  - suites: `tests/test_sample_names.lua`, `tests/test_skin_preview.lua`, `tests/test_menu_sim_scope.lua`
  - dropped from the discovery list: `GlobalStrings/GlobalStrings.lua`, a false match on the placeholder-table pattern (the game's own string table, generated non-shipping data), and `media/screenshots/showcase/social-preview.png` (the showcase's social card)
- **Commits since `2.0.0-release` touching them:** 2 (`8a37b6d`, `91b2e70`), against 7 that touched `core/`, `modules/` or `settings/`
- **Note:** refreshed by the 2026-12-16 pre-release test/sim pass, [`docs/test-sim/2026-12-16/`](../../test-sim/2026-12-16/): `698c5bb` (TS2-0, the re-look), `bd951ae` (TS2-1, the preview report and the picker's eye through the console's fade, smoke TEST-11) and `f655716` (TS2-2, which link-slot PC-23 lines arrive plain, smoke TEST-12). Before it, the 2026-12-14 pass ([`docs/test-sim/2026-12-14/`](../../test-sim/2026-12-14/)) added `91b2e70` (TS-1, a skill or zone slot previews as plain text), the one of these commits that touched `modules/Override.lua`.

## Showcase

Showcase: captured at `147a538` (2026-12-13), 7 UI commits since. Re-run `/dev-copilot:wow-screenshot-showcase` to refresh the screenshots.

## Actions

None.
