# 05 Summary

Written 2026-12-09 under Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/` (the P4 re-vendor follow-up): Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive.

- **Tag:** v1.129.0 -> v1.130.0. The base came from the CLAUDE.md provenance line, and Step 0 read `ok`. The kit moved from revision 72 to 73. Eleven payload files moved a minor: Options 41, OptionsWidgets 48, OptionsFlow 4, OptionsHeader 2, OptionsCompose 22, OptionsComposeMaster 2, Sim 8, SimPanel 13, SimPanelRender 6, Callout 8 and WaypointArrow 4. `Schema.lua` and `SimTimeline.lua` changed in comments only. No file was added or removed, there is no cross-major skew, and no `NEEDS_*` floor rose.
- **Span bundle and base correction:** none owed.
- **Free (class A):** the kit's prose gate now skips `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`, and adds one self-test (732 -> 733). The secret installers and `Kit.expose` members arrived opt-in, with nothing here to clean up. Two items do not apply here: G-11's Test mode default (no `testModePath`) and G-47's tooltip wording (no composed font or bar group).
- **Contract blocker:** one, the library-absent Options stub lacked Options 41's `RefuseInCombat` (`Kit.assertSurfaceParity`). It is listed live-only with its reason in the re-vendor commit `cb13b3d`. OptionsFlow 4's new stray-row report was checked with a headless walk of every page and tab under a recording `geterrorhandler`: zero reports, so no row needed a fix.
- **LibKa0s icons:** the line was kept as written (12 Open Iconic names). The prune removed the undeclared icons and the 362 callout sound files the copy restored, and a second run removed 0. README credits unchanged. No provenance split, no dead stub mirror.
- **Adopted:**
  - B1 `O.RefuseInCombat` on both reset popups' press and accept (`5aab0e3`, G-37, options-ui-§2).
  - B2 the OptionsFlow 4 page walk as a suite (`744be8d`, G-39).
  - B3 `docs/settings-rework/` named in the Documentation map (`98f61b3`, G-23).
- **Declined:**
  - B4 `needs`: this addon composes no group.
  - B5 `PageHeader{ layout }`: there is no hand-built band.
  - B6 `Section{ parent }`: the editor draws no heading.

  None is worth tracking, so there is no side-findings row and no GitHub issue (this run makes no GitHub writes).
- **No change owed:** G-14 and G-41 are standards rulings that close this addon's audit rows.
- **Skipped or unreached:** none.
- **Gates:**
  - After the re-vendor: 733 passed, 0 failed, 1 skipped.
  - After B1: 734 passed.
  - After B2 and B3: 736 passed.

  Every count is the same under `KA0S_KIT_CLIENT=forever`. luacheck was 0/0 throughout, over 73 files before B2 and 74 after. The seed tests passed (21). `docs/test-cases.md` and the README badge tracked each count.
- **Smoke owed (owner):** RV-130 (a clean load on v1.130.0, every page with no error report) and RESET-14 (a reset popup left open into a pull resets nothing). Both are new and their `Result:` lines are left empty.
