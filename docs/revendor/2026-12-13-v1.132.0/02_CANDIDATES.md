# 02 Candidates

Range: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` lists 10 commits in one CHANGELOG block, v1.132.0 (LK-138, LK-137, LK-136, LK-135, LK-FP, LK-TABS, LK-EUI, LK-REV, LK-TAG). Sources:

- that block (LibKa0s@v1.132.0 `CHANGELOG.md`, `## v1.132.0 — 2026-12-13`), with its seven *What a consumer owes* lines;
- the API documents new in the range: `docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2-docs.md`, `docs/api/Widgets/version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md`, `docs/api/Skin/version-19.1.28.11.20.19.2.1.21.1.5.10-docs.md`, `docs/api/Sim/version-9.3.13.7-docs.md`, `docs/api/Perf/version-19.1.1.14-docs.md` and `docs/api/testkit/version-75-docs.md`;
- the batch's consumer notes (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/plan-data/m1-adoption-notes.md`).

The changelog names PrettyChat as the adopter of one surface: OptionsTabs' `muted` (LK-TABS, for PrettyChat#21).

## Class A: reached the addon on the re-vendor alone (delivered, not offered)

- **EllesmereUI checkboxes keep their inset and hover** (LK-EUI, SkinEUI 5). PrettyChat offers the `eui` source (`core/SkinSetup.lua:172`) and draws its checkboxes through the library's settings rows, so the change reaches it on the copy. No `MODULES.SkinEUI` pin to move.
- **The Lock frame preview sentence** (LK-135, OptionsComposeMaster 3). PrettyChat has no *Lock frame* row and no suite or smoke row quoting the sentence (`grep -rn 'lockIsPreview\|LOCK_PREVIEW'` is empty outside `libs/`). Nothing owed.
- **Kit revision 75's real-name check** (LK-138). Arrives with the kit copy and is used by the class B item below.

## Class B: host change required (candidates)

- **B1. OptionsTabs `muted` on each Categories tab** (LK-TABS). Options document, the `muted` row of the tab spec (`Since` OptionsTabs 19). Files: `settings/Panel.lua`. Additive. This is batch item **PC-21** (PrettyChat#21), a separate M3 item on this branch, so it is not built here.
- **B2. The sample "you" and `T.assertNoRealName`** (LK-138, owner ruling on LibKa0s#138: the player's real class and spec, a sample name and realm). Grep: `grep -rnE 'UnitName\("player"\)|UnitFullName|GetRealmName|GetNormalizedRealmName|CharacterKey|RealmKey' --include='*.lua' . | grep -v '/libs/' | grep -v '/_kit/'` is empty. PrettyChat's one test mode, `/pc test` (and the skin picker's console sample, the same report), renders every `%s` as the placeholder word `Sample` (`modules/Override.lua:538-547`, `CLASS_SAMPLE`), so it names nobody; there is no sim. Nothing draws the player, so `Sim.SampleYouAs` has no call site. Additive: one case in `tests/test_override_report.lua` that wraps both sinks of `/pc test` in `T.assertNoRealName`, so a later change that names the player goes red.

## Class C: whole-module adoption

- **Widgets FramePick and Fold, the minimize mark** (LK-FP, LK-137). PrettyChat has no window of its own and no frame to anchor, so neither has a use here.
- **Perf** (minor 19, the `client:` line): not looked up. Settled by the `performance-§12` exemption (`docs/ARCHITECTURE.md`, no `tests/perf.lua`).
- **Sim** (minor 9): not looked up; PrettyChat has no sim (`tests/test_menu_sim_scope.lua`).

GitHub was not queried, because this run makes no GitHub writes.
