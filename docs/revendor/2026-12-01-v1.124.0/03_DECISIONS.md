# 03 Decisions

No interview and no issue filed: the run (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`) takes its rulings upfront, and declines are recorded here and in that bundle's `plan-data/declined.tsv` only (owner rulings of 2026-11-06 and 2026-12-01).

## Owner and lead rulings that touch PrettyChat

The owner's themed rulings (DragHandle place spec, TooltipBlock, icon chooser rows, new icon settings, header mark badges, Skin Tester samples) name no PrettyChat item. The remaining theme, "clear-win adoptions: the lead decides, every candidate both discovery passes rated `adopt`", covers PrettyChat's one candidate, which both passes rated `skip`.

## Per candidate

| Candidate | Decision | Reason |
|---|---|---|
| tooltipshowlines (Tooltip 2 `ShowLines` / `HideFor`, Categories list hover) | **Declined** (`declined.tsv`: skip) | Re-verified on the v1.124.0 tree. `ShowLines` would move this one hover to `PlaceBeside` placement and read its title from `gtip.title` and its string lines from `gtip.body`, where the addon uses `gtip.value` and `gtip.line` (keeping the body color needs a table line with `token = "gtip.line"`). That makes this hover differ from every other control tooltip on the same page, all of which go through `O.AttachTooltip`, still `ANCHOR_RIGHT` with `gtip.value` / `gtip.line` at v1.124.0. The saving is about 8 lines. `HideFor` alone changes nothing a player can see. If tooltip placement should change, it belongs in `O.AttachTooltip` in the library, not in this addon. |

Not applicable surfaces are listed in `02_CANDIDATES.md` section C. No adoption was invented in place of the declined candidate.
