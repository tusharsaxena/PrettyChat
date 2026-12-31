# Analysis — 20270101-022644

- **Addon:** PrettyChat 2.2.0 → 2.3.0 (release run)
- **Verdict:** green
- **Commit:** b2939a0 (feat/2026-12-30-pre-release)
- **Previous run:** 20261226-134644 (the 2.2.0 release run)

## Headline

The release gate for 2.3.0 passed on a clean tree, and the headless suite also passed under the Forever profile. The
suite grew by 40 cases since 2.2.0 and no function is above CCN 15. The two files over 1000 lines have both grown;
the owner has ruled that their split waits until after this release.

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 77 files |
| Tests | PASS | 0 failed of 821 |
| Perf | PASS | 19 of 19 frame budgets within; 0 timed scenarios |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | `blindFiles` 0, `crashedFiles` 0 |
| Forever tests | PASS | 0 failed of 821 (console, no bundle) |

Every figure but the last row's comes from [`manifest.json`](manifest.json).

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-134644 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 77 files | [`lint.txt`](lint.txt) | none |
| tests | pass | 820 passed, 1 skipped, 0 failed, 821 total (Retail); the Forever profile gave the same four figures (console, no bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +40 passed |
| perf | pass | 0 scenarios, budgets 19/19 | [`perf.txt`](perf.txt) | the same 19 checks; two ceilings raised, below |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | larger; averages near level |

| Metric | Value |
|---|---|
| Total NLOC | 65853 |
| Functions | 1949 |
| Avg NLOC / function | 7.3 |
| Avg CCN | 2.1 |
| Max CCN | 15 |
| Avg tokens / function | 61.6 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 2 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The one skipped case is the diagnostics contract's opt-out case. It does not apply, because this addon's report keeps
the default and turns logging on; [`tests.txt`](tests.txt) gives the reason. It was skipped in the previous run too.

Perf has no timed scenarios because the addon has no combat path (the performance-§12 row in
`docs/ARCHITECTURE.md`). Its frame budgets (performance-§13) cover the settings pages, the reports and the skin
picker's sample. Each check also holds byte, API-call and frame counts, and most hold widget or line counts. The
largest time was `reportDiagnostics` at 3.262 ms against 32.

## What moved

- **lint**: unchanged, 77 files and nothing reported.
- **tests**: 781 → 821 cases. The largest growth is in `test_debug_coverage.lua` (23 → 42), for the new debug lines.
  The rest covers the delayed skin picker, Tool window scale, plain-text sample names and the General visibility
  line in the Test report.
- **perf**: `reportDiagnostics` went from 261886 to 290493 bytes, 66 to 78 API calls and 59 to 69 lines, mostly because the
  report now lists page drawing times. Its ceilings were raised for that, and the `tabCurrency` byte ceiling went from
  187700 to 191600 for the new Enable rule; `tests/perf.lua` gives the reason beside each. No time budget changed.
  Times are lower than last run in 18 of 19 checks; `tabTradeskill` rose from 0.724 to 1.347 ms. One run each way
  does not show why.
- **complexity**: NLOC 63710 → 65853 and functions 1841 → 1949. Average CCN stayed at 2.1 and the maximum at 15; average
  NLOC went from 7.2 to 7.3 and average tokens from 60.8 to 61.6. The code grew without getting more branched.
- **files over 1000 lines**: the same two, `settings/Panel.lua` 1158 → 1171 and `tests/test_panel_categories.lua`
  1135 → 1208.

## Complexity watch list

### Functions `lizard` warned on

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `settings/Panel.lua` | 1171 | **Already tracked as `LAYOUT:settings/Panel.lua+tests/test_panel_categories.lua`.** Owner: Tushar Saxena, who ruled "not now" on 2026-12-31. Split after 2.3.0. |
| 1000–1500 (on notice) | `tests/test_panel_categories.lua` | 1208 | **Already tracked under the same id,** same owner and ruling. Past its old 1150 re-check trigger. |

The question told the owner that neither file had grown since 2.1.1. That was true when he answered. They have since
grown by 13 and 73 lines, and both remain under the 1500-line cap.

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`, from `docs/test-sim/2026-12-31-3/`, made for this release
- **Files reviewed:** the one-shot previews, which the pre-release looked at anyway:
  - Sample data: `modules/Override.lua`
  - Simulator scenarios: none
  - Suites: `test_render`, `test_defaults`, `test_override_report`, `test_panel_categories`, `test_skin_preview`,
    `test_skin_picker`, `test_window_tab`, `test_disabled`, `test_sample_names`, `test_menu_sim_scope`, and
    `tests/perf.lua`
- **Commits since `2.2.0-release` touching them:** 15, merges left out
- **Note:** the addon draws no positionable display. Its own `CreateFrame` calls are a combat event watcher
  (`modules/Override.lua:240`) and a size watcher inside the settings page (`settings/Panel.lua:796`), and no TOC file
  uses `LibKa0s-Sim-1.0`. The pre-release's looks did improve the previews: names and sums of money now show in the
  format's own color (03e7404), and the Test report says when General visibility holds messages back (75fb7f5). The
  newest look found nothing to fix, and no P1, P2 or P3 row is open.

## Actions

1. After 2.3.0, move the Categories page out of `settings/Panel.lua` and the message editor's cases out of
   `tests/test_panel_categories.lua` (the `LAYOUT` id above).
2. New here, for LibKa0s: `tests/_kit/run-automated-tests.sh:1151` links a `perf.json` in `RESULTS.md` even when
   `tests/perf.lua` writes none, as in this bundle and the previous one. The link leads nowhere; the figures are in
   [`perf.txt`](perf.txt).
