# Analysis — 20261209-185017

- **Addon:** PrettyChat 1.7.0
- **Verdict:** green
- **Commit:** 7168d35 (feat/2026-12-09-addon-polish)
- **Previous run:** 20261104-042351

## Headline

Green. Lint and tests pass, perf is skipped under the ratified performance-§12 no-combat-path exemption, and complexity is clean with 0 functions above CCN 15. The suite grew from 691 to 737 cases and the code from 59910 to 62490 NLOC since the previous run. Both complexity averages held, so the addon got bigger without getting denser. PrettyChat is `Retail · Forever`, and the headless suite run a second time under `KA0S_KIT_CLIENT=forever` also showed 736 passed, 0 failed, 1 skipped, 737 total. Nothing needs action.

This is not a release run (`manifest.json` `release: null`), so the `## Preview and simulation data` section is left out: automated-tests-§5 says that section is release-only. The preview-mode re-look (*Kept current at every release*) is owed at the next version bump.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261104-042351 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 74 files | [`lint.txt`](lint.txt) | files 70 → 74; still 0/0 |
| tests | pass | 736 passed, 1 skipped, 0 failed, 737 total (Retail profile); Forever profile: 736 passed, 1 skipped, 0 failed, 737 total (console only, no bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 691 → 737 (+46); passed 690 → 736; skipped 1 → 1 |
| perf | skip | 0 scenarios: performance-§12 no-combat-path exemption (ratified; docs/ARCHITECTURE.md → Documented deviations) | none (skipped) | unchanged, same skip reason |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | see What moved |

**Complexity is reported in full** ([`manifest.json`](manifest.json) `suites.complexity`, footer of [`complexity.txt`](complexity.txt)):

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

The manifest has `blindFiles` and `crashedFiles` fields, both 0, so this run measured complexity with full visibility and `lizard` did not raise on any file.

**perf (skip).** The skip comes from a standing ratified exemption, not a tooling gap. The addon brackets no combat path by design. The reason is recorded in `docs/ARCHITECTURE.md` → `## Documented deviations` and cited in the manifest's `skipReason`. Runtime cost is not measured offline because there is nothing on the combat path to measure. The release gate treats this skip as NOT EVALUATED, not as a pass.

**tests (1 case skipped).** One case reports `SKIP` with its reason ([`tests.txt`](tests.txt) line 707): *diagnostics contract: an addon that opts out lands the report and leaves logging off*. It does not apply because this addon keeps the default (`Kit.diagnostics.enablesLogging` is not false), and the case before it covers that behavior. The same case was skipped in the previous run (its `tests.txt` line 667). This is a pre-existing condition, not a regression. It counts in neither passed nor failed.

## What moved

- **lint:** files in scope went from 70 to 74. The result stayed 0 warnings / 0 errors.
- **tests:** 691 → 737 total (+46), 690 → 736 passed, still 1 skipped and 0 failed. The Forever profile run matches the Retail count exactly.
- **perf:** unchanged. Still skipped under the same performance-§12 exemption.
- **complexity:** NLOC 59910 → 62490 (+2580) and functions 1604 → 1711 (+107). Avg NLOC per function held at 7.2, avg CCN at 2.1 and max CCN at 15. Avg tokens per function went from 60.0 to 60.4. Warnings stayed at 0, and there are still 0 files in the band and 0 over the cap. The totals grew because the addon grew; the density averages did not move.
- **record staleness:** the previous bundle measured `f092704`, 116 commits behind this run's HEAD (runner console). This run brings the record current.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|

None.

## Actions

None.
