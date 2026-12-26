# Analysis — 20261226-134644

- **Addon:** PrettyChat 2.1.1 → 2.2.0 (release run)
- **Verdict:** green
- **Commit:** ddeeee2 (master)
- **Previous run:** 20261226-111059 (the 2.1.1 release run)

## Headline

This is the release run for 2.2.0 (`release` is `2.2.0` in [`manifest.json`](manifest.json)), and all six
release gates passed on a clean tree: lint 0/0 over 77 files, 780 of 781 cases passed with 1 skip and 0
failures, perf passed with 19 of 19 frame-budget checks within budget, no function above CCN 15,
`blindFiles` 0 and `crashedFiles` 0. The addon is `Retail · Forever`, so the headless suite also ran under
`KA0S_KIT_CLIENT=forever` and passed: 780 passed, 0 failed, 1 skipped, 781 total (console, no bundle).

The release ships the same code as the 2.1.1 run. The owner ruled on 2026-12-26 that every addon ships as
2.2.0, so the untagged 2.1.1 is re-versioned to 2.2.0. The only commits since the previous run are the 2.1.1
bump itself (f470087) and the pre-release record (ddeeee2). Perf still has no timed scenarios
(`scenarios` 0), because the addon has no combat path (performance-§12); the 19 budgets cover the settings
pages, the Test report and the picker sample.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-111059 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 77 files | [`lint.txt`](lint.txt) | none |
| tests | pass | 780 passed, 1 skipped, 0 failed, 781 total (Retail); Forever profile 780 passed, 1 skipped, 0 failed, 781 total (console, no bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | none |
| perf | pass | 0 scenarios; frame budgets 19 of 19 within | [`perf.txt`](perf.txt) | none |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | none |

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

The single `tests` skip is the same kit-contract case as in the previous runs, a pre-existing condition, not
a regression.

## What moved

The range is `5eec0c0..ddeeee2`: the 2.1.1 version bump and the pre-release record, no code change.

- **lint**: 77 files, 0 warnings / 0 errors, unchanged.
- **tests**: 781 total, 780 passed, 1 skipped, unchanged under both profiles.
- **perf**: the same 19 frame-budget checks, all within budget.
- **complexity**: every figure unchanged (NLOC 63710, 1841 functions, max CCN 15, 0 warnings, 0 over-cap,
  blind or crashed files); the 1000–1500 band still holds the same two files at the same sizes.

## Complexity watch list

### Functions `lizard` warned on

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `settings/Panel.lua` | 1158 | **Unchanged since the 2.1.1 run; still on its second acceptance.** 2.2.0 re-versions the untagged 2.1.1 with no code change, so this run does not count as a third Accepted release run. The Categories page split is still owed before the next release that changes code. Trigger 1250. |
| 1000–1500 (on notice) | `tests/test_panel_categories.lua` | 1135 | **Unchanged since the 2.1.1 run; still on its second acceptance,** for the same reason. A third Accepted release run owes the split or a tracked deviation id. |

## Preview and simulation data

- **Answer:** Current (carried from the 2.1.1 release run the same day, nothing has changed since)
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the lead, who
  recorded Current from the re-look bundle)
- **Files reviewed:**
  - Test-mode data: `GlobalStrings/GlobalStrings.lua`, `modules/Override.lua`, `settings/Panel.lua`,
    `tests/test_sample_names.lua`, `tests/test_skin_preview.lua`
  - Simulator: `tests/test_menu_sim_scope.lua` (the launcher menu's sim scope; the addon has no simulator)
  - Suites: `tests/test_menu_sim_scope.lua`, `tests/test_skin_preview.lua`
  - Dropped from the name match: `media/screenshots/showcase/social-preview.png` (an image, not data).
- **Commits since `2.1.0-release` touching them:** 3 (352b8c6, 3a14dd5, f84956d: how the sample and the
  editor are drawn, no data change), against 8 that touched `core/`, `modules/` or `settings/` (the 8th is
  the 2.1.1 version bump).
- **Note:** the 2026-12-26 re-look (`docs/test-sim/2026-12-26/`, committed in 21aae8a) found no P1, P2 or
  P3 row and supports Current. The re-version adds no display element, so the re-look stands.

## Showcase

Showcase: captured at 147a538 (2026-12-13), 16 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

`settings/Panel.lua` is still past its 1150 re-check trigger on its second acceptance; plan the Categories
page split before the next release that changes code.
