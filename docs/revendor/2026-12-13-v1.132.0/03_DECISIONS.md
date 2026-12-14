# 03 Decisions

A non-interactive run: the batch's executor decided on the owner's behalf (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, item RV-PC). Declines are recorded here and filed as no GitHub issue.

| # | Item | Decision | Reason | Source |
|---|---|---|---|---|
| A1 | SkinEUI 5 `borderInset` / `hover` | delivered (class A) | the library's settings rows carry it; no pin | CHANGELOG v1.132.0, LK-EUI |
| A2 | OptionsComposeMaster 3 Lock frame sentence | delivered (class A), nothing owed | no Lock frame row, no pin | CHANGELOG v1.132.0, LK-135 |
| B1 | OptionsTabs `muted` on the Categories tabs | adopt, in batch item PC-21 | the changelog names PrettyChat#21 as the adopter; built by its own item on this branch | CHANGELOG v1.132.0, LK-TABS; `items.tsv` PC-21 |
| B2 | LibKa0s#138 sample "you" | adopt the check only | nothing draws the player, so no `SampleYouAs` call; `/pc test` pinned under `T.assertNoRealName` | owner ruling on LibKa0s#138; RV-PC item text |
| C1 | `W.FramePick`, `W.Fold`, the minimize mark | declined | no window or anchored frame in this addon | CHANGELOG v1.132.0, LK-FP and LK-137 |
| C2 | Perf `client:` line | declined (settled) | Perf not consumed, `performance-§12` exemption | `docs/ARCHITECTURE.md` |
| C3 | Sim minor 9 | declined (settled) | no sim | `tests/test_menu_sim_scope.lua` |

No contract blocker was found (01_DELTA 3g). No candidate was skipped or left unreached.

## LibKa0s#135 rows for this addon

| Row | State | Evidence |
|---|---|---|
| PrettyChat S-1: the 1.7.0 Version History row shows `/pc profile <name>` | already done | `README.md:105` reads `` `/pc profile name` switches to one``; `grep -c '/pc profile <name>' README.md` is 0; fixed by `63ec01f` (CRT-05 + CRT-06) |

No other #135 row names PrettyChat.
