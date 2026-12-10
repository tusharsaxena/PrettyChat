# Analysis — 20261210-234155

- **Addon:** PrettyChat 1.7.0 → 2.0.0 (release run, `--release 2.0.0`)
- **Verdict:** green
- **Commit:** 13ccad1 (feat/2026-12-10-release-2.0.0)
- **Previous run:** 20261209-185017

## Headline

The 2.0.0 release run is green on every suite that ran: lint 0/0 over 74 files, 736 of 737 cases passed with 1 skip and 0 failures, and no function above CCN 15 with `blindFiles` 0 and `crashedFiles` 0 ([`manifest.json`](manifest.json)). Perf was skipped under the addon's ratified `performance-§12` no-combat-path exemption, so the release gate covered three measured suites plus that recorded exemption. Nothing moved since 20261209-185017; the 13 commits between the two runs were a LibKa0s re-vendor, the Interface bump to 120107 and README edits. The headless suite was also run under the Forever kit profile (`KA0S_KIT_CLIENT=forever`, no bundle) and returned 736 passed, 0 failed, 1 skipped, 737 total. Nothing to act on.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-185017 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 74 files | [`lint.txt`](lint.txt) | No |
| tests | pass | 736 passed, 1 skipped, 0 failed, 737 total (Retail profile); Forever profile 736 passed, 1 skipped, 0 failed, 737 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | No |
| perf | skip | 0 scenarios: `performance-§12` no-combat-path exemption (ratified; `docs/ARCHITECTURE.md` → Documented deviations) | none (skipped) | No (skip on every run) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | No |

| Metric | Value |
|---|---|
| Total NLOC | 62490 |
| Functions | 1711 |
| Avg NLOC / function | 7.2 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 60.4 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 0 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**perf (skip).** This is the second of the two sanctioned reasons: the addon holds a recorded `performance-§12` no-combat-path exemption, cited to its `## Documented deviations` row, and brackets nothing by design. It is a standing fact, not a tooling gap. Runtime cost was not measured on this run.

**tests (1 skip).** The skipped case is the diagnostics-contract opt-out case, which does not apply because this addon keeps the default `Kit.diagnostics.enablesLogging` (see [`tests.txt`](tests.txt)). It is counted in the total and not in `passed`.

## What moved

- **lint:** unchanged at 0/0 over 74 files.
- **tests:** unchanged at 736/1/737.
- **perf:** skip on both runs, same reason.
- **complexity:** every footer figure identical to 20261209-185017 (62490 NLOC, 1711 functions, avg NLOC 7.2, avg CCN 2.1, max CCN 15, avg tokens 60.4, 0 warnings, 0 band files, 0 blind, 0 crashed). The commits since the previous run touched `libs/`, `tests/_kit/`, the TOC and docs, none of which `lizard` counts in this addon's tree.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|

None.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:**
  - test-mode data: `modules/Override.lua` (`CLASS_SAMPLE` and `TYPE_SAMPLE` placeholder tables behind `NS.RenderSample`, the `/pc test` report and the per-string Preview)
  - simulator scenarios: none. The addon has no simulator; `tests/test_menu_sim_scope.lua` is the guard that holds it so
  - suites: `tests/test_sample_names.lua`, `tests/test_skin_preview.lua`, `tests/test_menu_sim_scope.lua`
  - dropped from the discovery list: `GlobalStrings/GlobalStrings.lua`, a false match on the placeholder-table pattern (the game's own string table, generated non-shipping data, `Kit.layoutCap.exempt`)
- **Commits since the previous release touching them:** 11 since `1.7.0-release` (against 61 that touched `core/`, `modules/` or `settings/`)
- **Note:** refreshed by the 2026-12-09 test-sim pass, [`docs/test-sim/2026-12-09/`](../../test-sim/2026-12-09/). Its fix commit that touched the discovered files is `79ed991` (TS-1: each `%s` in a preview renders `|cff1eff00Sample|r`, in a link's color with its own reset, in `modules/Override.lua`). Its other fix, `ff35ffd` (TS-2, smoke row FOREVER-16), changed only `docs/smoke-tests.md` and touched none of the discovered files. That pass's inventory had expected this release to record *Not applicable*; the owner answered Refreshed, and that is the answer recorded.

## Actions

None.
