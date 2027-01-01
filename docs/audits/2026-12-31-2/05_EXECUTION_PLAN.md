# 05: Execution plan (Ka0s Pretty Chat)

**Run date:** 2026-12-31, second run. **Standard:** v2.154.0. This plan replaces the open rows of
`docs/audits/2026-12-31/05_EXECUTION_PLAN.md` and keeps their row numbers. Before each commit, run the green gate in root
`CLAUDE.md`.

**Tally being closed:** 3 roots (High 0, Medium 1, Low 1, Info 1), 0 dependents. PC-120 blocks a release: it is a
failed MUST graded Medium.

| Row | Deviation | Rule | Strength | Grade | Owner's answer |
|---|---|---|---|---|---|
| S1-4 | PC-120 | `slash-commands-§7` | MUST | Medium | not asked before this run |
| S3-3 | PC-119 | `documentation-§5` | MUST | Low | yes, 2026-12-31 |
| S4-1 | PC-118 | `audit-review-history` | observation | Info | the owner's, on GitHub |

## Sprint 1: the disabled state (code)

- [ ] **S1-4 (PC-120).** Return from the queued first-run job while the addon is stood down, on both routes. Add the
  case to `tests/test_disabled.lua` and prove it red once. Update `docs/ARCHITECTURE.md` and the comment, and add a
  smoke row with a blank Result.

## Sprint 3: documents

- [ ] **S3-3 (PC-119).** Correct the *New* bullet under *The Categories page* in `README.md`. Say **Okay**, not Save.

## Sprint 4: GitHub (owner)

- [ ] **S4-1 (PC-118).** Relabel #25 `state:done`; comment on #5; decide #24.

## Watch at the release

- `settings/Panel.lua` and `tests/test_panel_categories.lua` reach a third acceptance at the next release run, which
  owes the split or a tracked ID. The split was answered "not now".
