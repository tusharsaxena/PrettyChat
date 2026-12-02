# 05 Summary

Written 2026-12-01 by RV124-PC, the copy half of the run (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`). Milestone M2 adds `02_CANDIDATES.md`, `03_DECISIONS.md` and `04_EXECUTION_PLAN.md` to this folder, and extends this summary, with the repo's first M2 commit or, if PrettyChat has no M2 item, as the run records it.

- Tag moved v1.113.0 -> v1.124.0, base taken from the CLAUDE.md provenance line. Kit revision 60 -> 68. Twelve payload files moved a minor and 21 are new (01_DELTA 3c); no file removed.
- Span bundle: `../2026-12-01-v1.109.0-v1.113.0/` (v1.109.0, v1.112.0, v1.113.0 were vendored without a bundle). Base correction: none.
- Blockers fixed in the re-vendor commit: the `test_toc_paths` kit suite entry in `tests/run.lua`, and the five `O.IconChooser*` members listed as live-only in `tests/test_surface_parity.lua`'s Options case. No contract change binds a host member.
- LibKa0s icons: line kept as written (12 names). The prune removed the undeclared icons and the sounds the copy restored; a second run removed 0. README credits unchanged. No provenance split, no dead stub mirror.
- Docs naming the vendored version (`docs/testing.md`, `docs/debug.md`, `docs/module-map.md`) still name v1.113.0; the run's sync-docs milestone (M3) moves them.
- Gate: 712 passed, 0 failed, 1 skipped under both clients; luacheck 0/0 in 72 files; seed tests 21 passed.
- Smoke owed (owner): a clean load on the new payload.

## M2 (RV124-PC, docs only)

- Candidates: one, `tooltipshowlines` (Tooltip 2 `ShowLines` / `HideFor` on the Categories list hover). Re-verified on the v1.124.0 tree and declined: it would make that hover differ in anchor and color tokens from every `O.AttachTooltip` hover on the same page, for a saving of about 8 lines. Recorded in `03_DECISIONS.md` and the run's `plan-data/declined.tsv`; no issue filed.
- Every other v1.124.0 surface is not applicable (`02_CANDIDATES.md` section C).
- No M2 code change, so no test, gate or smoke change. Smoke owed by this item: none.
