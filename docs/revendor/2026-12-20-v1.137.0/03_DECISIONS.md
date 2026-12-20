# 03 Decisions

Decided by the run's bundle, not by interview (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, `M4_REVENDOR_STEP.md` and `01_AUDIT.md` §5 *PrettyChat*). No GitHub issue is filed for any row.

| Candidate | Decision |
|---|---|
| `stepReports` + `CancelReport` (X-9) | adopt: PL-R-PrettyChat |
| `OpenTimer` / `WatchLongFrames` / `TimingSection` | adopt: PL-R-PrettyChat |
| `fontPreload = "idle"`, `skinPickerWarm = "idle"` | adopt: PL-R-PrettyChat |
| Kept tabs (`keep`, `ViewSwitch`, `ForgetTabs`) | adopt: PL-R-PrettyChat |
| `tests/perf.lua` on `perf_budget.lua` | adopt: PL-R-PrettyChat |
| `Stepper` for the Test report / eye sample | adopt: PL-R-PrettyChat (as row 1 needs) |
| `W.SearchBox`, `W.VirtualList`, `W.LoadingState` | deferred, out of scope for this run |
| ForeverDB, Verdict, Feed, IconBrowser modules | deferred, out of scope for this run |
