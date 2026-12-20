# 02 Candidates

Sources: the tag's CHANGELOG blocks v1.136.0 and v1.137.0, and the `Since` markers in `docs/api/DebugLog/version-26.18.2.6.1-docs.md`, `docs/api/Options/version-42.5.48.4.7.2.9.19.4.2.4.22.4.14.7.5.8.9.15.4.1.2.6.2-docs.md`, `docs/api/Widgets/` (minor 34) and `docs/api/Stepper/` (minor 1). The run's bundle (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md` §5 *PrettyChat* and §6) pre-decides the adoptions, so nothing is interviewed.

## A. Delivered on the copy (no host change)

- **The settings pages' hidden-page contract is stated** (Options 42): `RefreshAllPanels` already skips a hidden page; nothing to change.
- **A skin change paints what is shown** (Skin 20): a hidden library frame repaints on its next show, so a skin switch costs less with the console closed.
- **The skin picker's face list is kept while a face is missing** (OptionsSkinPickerQueue 4), and its first open warms in steps (OptionsSkinPicker 15) when a host opts in.
- **The diagnostics header names Stepper** among the running majors (DebugLogDiagnostics 18).

## B. Host change required (candidates)

| Candidate | Evidence | Would touch | Recommendation | Blast radius |
|---|---|---|---|---|
| `stepReports = true` + `D:CancelReport()` in standDown (X-9) | DebugLog doc lines 60-74; CHANGELOG v1.137.0 *A long report fills a step a frame* ("PrettyChat's row 1") | `core/DebugLogSetup.lua`, the stand-down | adopt: PL-R-PrettyChat (audit §5 row 1, STEP) | additive |
| `D:OpenTimer` around each open and transition, `D:WatchLongFrames(true)`, `{ "timing", D.TimingSection }` (LibKa0s#149) | DebugLog doc lines 25-53 | `core/DebugLogSetup.lua`, `settings/Panel*.lua` | adopt: PL-R-PrettyChat (audit §6, budgets measurement) | additive |
| `fontPreload = "idle"`, `skinPickerWarm = "idle"` (X-7, X-8, S-2) | CHANGELOG v1.137.0 *The font preload runs in idle time*, *The skin picker's first open* | `settings/OptionsSetup.lua` descriptor, suites counting PEW timers | adopt: PL-R-PrettyChat (audit §6 X-7/X-8; never in the login frame) | additive |
| `keep = true` on tabbed pages, `O.ViewSwitch`, `O.ForgetTabs` (X-1) | Options doc lines 28-35 | `settings/Panel*.lua` | adopt: PL-R-PrettyChat (audit §5 row 2, CACHE: a tab click re-feeds the existing view) | additive, page behaviour |
| `tests/perf.lua` with `perf_budget.lua` (kit 78) | CHANGELOG v1.137.0 *Frame-budget helpers* | `tests/perf.lua` (new) | adopt: PL-R-PrettyChat (audit §5 row 3, MEASURE) | additive |
| `Stepper` for long builds (LibKa0s#149) | Stepper docs | Test report / skin picker eye sample | adopt: PL-R-PrettyChat if row 1 needs more than `stepReports` | additive |
| `W.SearchBox` (clear mark, debounce), `W.VirtualList`, `W.LoadingState` | Widgets 34 docs | none today | deferred, out of scope for this run (PrettyChat has no search box, no virtual list and no waiting view) | n/a |

## C. Whole-module adoption

- **ForeverDB (and its load scheduler), Verdict, Feed, IconBrowser:** PrettyChat rewrites chat strings and reads no item, creature or quest data, judges no gear and shows no feed or icon chooser. Not offered: deferred, out of scope for this run.
