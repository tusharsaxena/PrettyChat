# Analysis — 20261226-111059

- **Addon:** PrettyChat 2.1.0 → 2.1.1 (release run)
- **Verdict:** green
- **Commit:** 5eec0c0 (master)
- **Previous run:** 20261217-221938 (the 2.1.0 release run)

## Headline

This is the release run for 2.1.1 (`release` is `2.1.1` in [`manifest.json`](manifest.json)), and all six
release gates passed on a clean tree: lint 0/0 over 77 files, 780 of 781 cases passed with 1 skip and 0
failures, perf passed with 19 of 19 frame-budget checks within budget, no function above CCN 15,
`blindFiles` 0 and `crashedFiles` 0. The addon is `Retail · Forever`, so the headless suite also ran under
`KA0S_KIT_CLIENT=forever` and passed: 780 passed, 0 failed, 1 skipped, 781 total (console, no bundle).

One change in how the release was verified: at 2.1.0 the perf suite was skipped (no `tests/perf.lua`,
under the performance-§12 exemption). Since 9fd6f86 the addon ships frame-budget checks, so perf ran here
and passed. It still has no timed scenarios (`scenarios` 0), because it still has no combat path; the
budgets cover the settings pages, the Test report and the picker sample.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-221938 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 77 files | [`lint.txt`](lint.txt) | files 76 → 77 |
| tests | pass | 780 passed, 1 skipped, 0 failed, 781 total (Retail); Forever profile 780 passed, 1 skipped, 0 failed, 781 total (console, no bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 771 → 781 (+10); skip count unchanged at 1 |
| perf | pass | 0 scenarios; frame budgets 19 of 19 within | [`perf.txt`](perf.txt) | skip → pass (frame budgets added in 9fd6f86) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC +402, functions +61; max CCN unchanged at 15 |

| Metric | Value |
|---|---|
| Total NLOC | 63710 |
| Functions | 1841 |
| Avg NLOC / function | 7.2 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 60.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt`) | 0.00 |
| Files in the 1000–1500 band | 2 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Complexity is sighted (`blindFiles` 0) and fully measured (`crashedFiles` 0). The NLOC total includes the
generated `GlobalStrings/GlobalStrings.lua`, which the layout cap exempts.

The single `tests` skip is the same kit-contract case as in the previous run, a pre-existing condition, not
a regression.

## What moved

The range is `6ecdcf1..5eec0c0`.

- **lint**: 76 → 77 files, 0 warnings / 0 errors as before.
- **tests**: 771 → 781 total, 770 → 780 passed. The new cases came with the frame-budget suite (9fd6f86),
  the stepped Test report and picker sample (352b8c6, f84956d), the editor-pane redraw (3a14dd5) and the
  diagnostics queue (b139da8).
- **perf**: skip → pass, with 19 frame-budget checks and no timed scenario.
- **complexity**: NLOC 63308 → 63710 and functions 1780 → 1841. Avg NLOC 7.3 → 7.2, avg CCN unchanged at
  2.1, max CCN unchanged at 15. Warnings, over-cap files, blind files and crashed files stayed at 0; the
  1000–1500 band still holds two files.

## Complexity watch list

### Functions `lizard` warned on

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `settings/Panel.lua` | 1158 | **Past its 1150 re-check trigger; Accepted a second time.** +99 since 2.1.0 from the stepped report and sample (352b8c6, f84956d) and the editor-pane redraw (3a14dd5). Seam unchanged (the Categories page lifts out whole). A third Accepted release run owes the split or a tracked deviation id (anti-pattern #53). New trigger 1250. |
| 1000–1500 (on notice) | `tests/test_panel_categories.lua` | 1135 | **Under its 1150 trigger; Accepted a second time.** A third Accepted release run owes the split or a tracked deviation id. |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the lead, who
  recorded Current from the re-look bundle)
- **Files reviewed:**
  - Test-mode data: `GlobalStrings/GlobalStrings.lua`, `modules/Override.lua`, `settings/Panel.lua`,
    `tests/test_sample_names.lua`, `tests/test_skin_preview.lua`
  - Simulator: `tests/test_menu_sim_scope.lua` (the launcher menu's sim scope; the addon has no simulator)
  - Suites: `tests/test_menu_sim_scope.lua`, `tests/test_skin_preview.lua`
  - Dropped from the name match: `media/screenshots/showcase/social-preview.png` (an image, not data).
- **Commits since `2.1.0-release` touching them:** 3 (352b8c6, 3a14dd5, f84956d: how the sample and the
  editor are drawn, no data change), against 7 that touched `core/`, `modules/` or `settings/`.
- **Note:** the 2026-12-26 re-look (`docs/test-sim/2026-12-26/`, committed in 21aae8a) found no P1, P2 or
  P3 row and supports Current.

## Showcase

Showcase: captured at 147a538 (2026-12-13), 15 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

`settings/Panel.lua` crossed its re-check trigger and was accepted a second time; plan the Categories page
split before the next release.
