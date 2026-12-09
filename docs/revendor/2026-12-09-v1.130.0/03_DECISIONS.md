# 03 Decisions

This was a non-interactive run (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, P4 re-vendor follow-up), and the run lead's rulings decide each candidate. Every candidate GAPS.md names for PrettyChat in a consumer list is adopted, and so is any other candidate whose value clearly beats its cost. The rest are declined, with the reason given here. This run makes no GitHub writes. A decline worth tracking would be a row in the run's `plan-data/side-findings/PrettyChat.md`. None of the declines below is worth tracking: each one names a surface this addon has nothing to apply it to. So no side-findings row was written, and no issue numbers appear.

| # | Candidate | Decision | Source | Record |
|---|---|---|---|---|
| B1 | `O.RefuseInCombat` on the two reset popups | adopt | GAPS.md G-37 ("the rest of the roster"); options-ui-§2 MUST at this re-vendor | commit `5aab0e3` |
| B2 | OptionsFlow 4 page walk, kept as a suite | adopt | GAPS.md G-39 ("every addon that vendors LibKa0s-Options") | commit `744be8d` |
| B3 | `docs/settings-rework/` in the Documentation map | adopt | GAPS.md G-23 (PrettyChat by name) | commit `98f61b3` |
| B4 | OptionsCompose `needs` | decline | lead: no composed group | this file |
| B5 | `O.PageHeader{ layout }` | decline | lead: no hand-built band | this file |
| B6 | `O.Section{ parent }` | decline | lead: no editor heading | this file |
| A | G-11: composed Test mode `default = false` | not applicable | GAPS.md G-11 (PrettyChat by name) | no `testModePath`, so no row, no bound set and no reset case to add (`settings/Schema.lua:167-170`) |
| A | G-47: skin tooltip wording | not applicable | GAPS.md G-47 ("every skin-adopted addon that composes FontGroup or BarGroup") | composes neither; no smoke row quotes the old words |
| A | G-23 library half: kit prose skip list | delivered | kit revision 73 | the re-vendor commit `cb13b3d` |
| — | G-14: preview-mode *Sample characters* | no change owed | GAPS.md G-14: "already compliant … Close its row" | a standards ruling; the next audit closes the row |
| — | G-41: header Defaults ellipsis exception | no change owed | GAPS.md G-41: "drop the finding at its next audit; no code change" | a standards ruling; the next audit drops the finding |

The re-vendor's one contract blocker, the Options stub's `RefuseInCombat`, was not offered as a candidate. It was resolved in the re-vendor commit `cb13b3d` (01_DELTA *Blockers*). No candidate was skipped or left unreached.
