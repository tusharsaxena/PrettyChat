# 05 Summary

Written 2026-12-02 by RV1241-PC (Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`), Steps 0 to 4 and 8 of `/dev-copilot:wow-revendor-libka0s`.

- Tag moved v1.124.0 -> v1.124.1, base taken from the CLAUDE.md provenance line. Kit revision 68 -> 68. Eight payload files moved a minor (WidgetsDragPlace 2, Feed 4, FeedModel 6, FeedRow 5, FeedRowFit 2, FeedInput 3, FeedPreview 2, Callout 7); no file added or removed.
- Span bundle: none owed. Base correction: none.
- Free (class A): the secret-safe `finite` readers. PrettyChat looks up none of Widgets, Feed or Callout itself, so the fix reaches it only through the shared library copy that loads first in the client.
- Contract blockers: none. No member changed and no `NEEDS_*` floor rose. No test pins an exact minor or version key of the moved majors.
- LibKa0s icons: line kept as written (12 names). The prune removed the 5828 undeclared icon files and 362 sound files the copy restored; a second run removed 0. README credits unchanged. No provenance split, no dead stub mirror.
- Docs naming the bundled version as current moved to v1.124.1: `docs/ARCHITECTURE.md:504`, `docs/debug.md:14`, `docs/module-map.md:185`, `docs/testing.md:22` and `:139`. Lines that record where something first arrived (`docs/testing.md:168`, `tests/run.lua:115`, `tests/test_surface_parity.lua:202`) stay at v1.124.0.
- Candidates: none. The release adds no surface, so nothing was adopted, declined or filed.
- Gate: 712 passed, 0 failed, 1 skipped under both clients (totals unchanged, so `docs/test-cases.md` and the README badge are untouched); luacheck 0/0 in 72 files; seed tests 21 passed.
- Smoke owed (owner): a clean load on the new payload.
