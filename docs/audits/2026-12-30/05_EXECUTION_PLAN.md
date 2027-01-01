# 05: Execution plan (Ka0s Pretty Chat)

**Run date:** 2026-12-30. **Standard:** v2.153.1. Each step names its deviation. Before each commit, run the
green gate: `ka0s-bounded luacheck .`, both suite profiles (`lua tests/run.lua --jobs auto`, and again with
`KA0S_KIT_CLIENT=forever`), and `python3 -m pytest -q tools/seeds`.

**Tally being closed:** 5 roots (High 0, Medium 0, Low 4, Info 1), 0 dependents. None blocks a release.

## Sprint 1: the login frame (code)

- [ ] **S1-1 (PC-117).** Queue the first-run ask in `PrettyChat:OnEnable` through `Stepper.WhenIdle`, with
  the direct call as the fallback.
- [ ] **S1-2 (PC-117).** Update the suites that expect the picker at load, and add a case: no picker and no
  console at the end of `OnEnable`, both at the idle moment, nothing when disabled before it.
- [ ] **S1-3 (PC-117).** Update `docs/skins.md`, `docs/settings-panel.md` and `docs/performance.md`, and add a
  smoke row with a blank Result. Run `lua tests/perf.lua`.

## Sprint 2: the conformance suite (tests)

- [ ] **S2-1 (PC-116).** Strengthen steps 5 and 8 of `tests/test_disabled.lua` as designed. Falsify each once.

## Sprint 3: documents and comments

- [ ] **S3-1 (PC-104).** Correct the ten places in `03_EVIDENCE.md` E5. Re-take the sweep after Sprint 1, since
  that sprint can move its line numbers.
- [ ] **S3-2 (PC-115).** Name `docs/pre-release-checklist/` in the documentation map.

## Sprint 4: GitHub (owner)

- [ ] **S4-1 (PC-118).** Relabel #25 `state:done`; comment on #5.

## Watch at the next release run

`settings/Panel.lua` (1158) and `tests/test_panel_categories.lua` (1135) have been Accepted twice. A third
acceptance owes the split or a tracked ID.
