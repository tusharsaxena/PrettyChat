# 05 Summary

- **Tag:** v1.138.0 -> v1.139.0 (base from `CLAUDE.md:49`, agreeing with the last payload commit `7c589bc`). Kit revision 81 -> 81 (unchanged). Per-file minors in 01_DELTA 3c: TooltipBlock 5, TooltipBlockRoles 2, WidgetsReorder 9, WidgetsReorderPool 2, WidgetsVirtualBand 2, ExportWindow 4, ExportChat 1 (new), OptionsTabbed 6; no skew.
- **Span bundle:** none needed. **Base correction:** none (Step 0 ok).
- **Delivered free (class A):** the VirtualBand re-entrant redraw fix (FU-LK-VB) and tooltip role fonts surviving another addon's `OnShow` (FU-LK-TIPFONT); neither is drawn by this addon.
- **Blocker:** the Options degraded stub lacked `KeepOwn` and `KeepDefer` (`tests/test_surface_parity.lua:145` red); fixed in the re-vendor commit in `settings/OptionsSetup.lua`.
- **Icons:** `LibKa0s icons:` line kept (14 names, all Open Iconic); README credits unchanged. No sounds line. `LibKa0s forever: no.` kept; 7 Forever files pruned; the TOC does not list `LibKa0sForever.xml`.
- **Dead stub mirrors:** none (`__releaseChrome` absent).
- **Adopted:** none. **Declined:** none filed; FU-LK-POOL, FU-LK-KEEP host adoption and FU-LK-163 deferred, out of scope.
- **Gate:** `lua tests/run.lua` 780 passed / 0 failed / 1 skipped (781), the same under `KA0S_KIT_CLIENT=forever` and both with `--jobs auto` (16 shards); `ka0s-bounded luacheck .` 0/0 in 77 files; `tests/perf.lua` exit 0 (19 checks, 0 over); `pytest -q tools/seeds` 21 passed.
