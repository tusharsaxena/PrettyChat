# 05: Execution plan (Ka0s Pretty Chat)

**Run date:** 2026-12-31. **Standard:** v2.153.1. This plan replaces the open rows of the 2026-12-30 plan and
keeps their row numbers. Before each commit, run the green gate in root `CLAUDE.md`.

**Tally being closed:** 5 roots (High 0, Medium 0, Low 4, Info 1), 0 dependents. None blocks a release.

| Row | Deviation | Rule | Strength | Grade | Owner's answer |
|---|---|---|---|---|---|
| S1-1 to S1-3 | PC-117 | `performance-§13` | MUST | Low | yes, 2026-12-31 |
| S2-1 | PC-116 | `slash-commands-§7` | MUST | Low | yes, 2026-12-31 |
| S3-1 | PC-104 | `documentation-§5` | MUST | Low | yes, 2026-12-31 |
| S3-3 | PC-119 | `documentation-§5` | MUST | Low | not asked before this run |
| S4-1 | PC-118 | `audit-review-history` | observation | Info | the owner's, on GitHub |

## Sprint 1: the login frame (code)

- [ ] **S1-1 (PC-117).** Queue the first-run ask in `PrettyChat:OnEnable` through `Stepper.WhenIdle`, with the
  direct call as the fallback.
- [ ] **S1-2 (PC-117).** Update the suites that expect the picker at load, and add a case: no picker and no
  console at the end of `OnEnable`, both at the idle moment, nothing when disabled before it.
- [ ] **S1-3 (PC-117).** Update `docs/skins.md`, `docs/settings-panel.md` and `docs/performance.md`, and add a
  smoke row with a blank Result. Run `lua tests/perf.lua`.

## Sprint 2: the conformance suite (tests)

- [ ] **S2-1 (PC-116).** Strengthen steps 5 and 8 of `tests/test_disabled.lua` as designed. Falsify each once.

## Sprint 3: documents and comments

- [ ] **S3-1 (PC-104).** Correct the four places in `03_EVIDENCE.md` E6. Re-take the sweep last, since the other
  steps of this pre-release can move its line numbers.
- [ ] **S3-3 (PC-119).** Correct the *New* bullet under *The Categories page* in `README.md`.

## Sprint 4: GitHub (owner)

- [ ] **S4-1 (PC-118).** Relabel #25 `state:done`; comment on #5; decide #24.

## Watch at the release

- Before this addon is released, the LibKa0s tags v1.151.0 and v1.151.1 must be pushed, and the rule
  `options-ui-§36` must be on the standard's `master`.
- `settings/Panel.lua` and `tests/test_panel_categories.lua` reach a third acceptance at the 2.3.0 release run,
  which owes the split or a tracked ID. The split was answered "not now".
