Delta: LibKa0s v1.132.0 -> v1.133.0

Recorded for the re-vendor commit. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools` (tag object `3607ab4c`, commit `07813e50`). `git -C ../LibKa0s ls-remote --tags origin v1.133.0` prints nothing: the tag is local and unpushed, and this addon has never carried it, so this is a first re-vendor of the tag, not a refresh. The run is a workflow subagent (item RV133-PC of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, the M6 minimize rollout in `M6_MINIMIZE_ROLLOUT.md`) on `feat/2026-12-13-issue-batch`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0) non-interactively. There is no owner interview.

## Step 0 pre-flight

The newest single-tag bundle is `docs/revendor/2026-12-13-v1.132.0`, whose line 1 reads `Delta: LibKa0s v1.131.1 -> v1.132.0`, and its re-vendor commit `8350156` rolled the provenance line from v1.131.1. The check reads `ok`.

## 3a Base

- `CLAUDE.md:48` read `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.132.0 (MIT).` before the roll.
- `git log -1 -- libs/LibKa0s tests/_kit` gives `8350156` (RV-PC), which names v1.132.0. The two agree.
- Payload check: `git -C ../LibKa0s archive v1.132.0 LibKa0s testkit`, diffed with `diff -rq --strip-trailing-cr` against `libs/LibKa0s` and `tests/_kit`: only the `Only in <claimed>/LibKa0s/media…` lines (undeclared icons and the sounds). The base is **v1.132.0**.
- Range: `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0` lists four LK-139 commits (`183b1cdf`, `cd765532`, `39231f1e`, `07813e50`). `git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit tools` reports one file, `LibKa0s/DebugLogWindow.lua`, 93 insertions and 10 deletions. No tag lies between the two.

## 3b/3c Per-file minors

One file moved: `DebugLogWindow.lua`, `WINDOW_MINOR` 5 -> 6 (the `LibKa0s-DebugLog-1.0` key becomes 24.17.2.6). Every other file keeps its v1.132.0 minor. No file is added or removed, there is no cross-major skew, and no `NEEDS_*` floor rises. This matches the CHANGELOG v1.133.0 *Versions in this block* line.

## 3d Diffs

Before the copy, `diff -rq <extract>/LibKa0s libs/LibKa0s` lists `DebugLogWindow.lua` alone (plus the `Only in <extract>/LibKa0s/media…` lines, which are the declaration working); `diff -rq <extract>/testkit tests/_kit` is empty. After the copy and before the prune both are empty. Nothing is deleted.

## 3e Consumption map

DebugLog is consumed (`core/DebugLogSetup.lua`, `core/SkinSetup.lua`, `settings/Panel.lua`). The moved file is the console window itself, which PrettyChat builds through `NS.DebugLog` and the first-run picker's console eye.

## 3f Kit revision

`Kit.VERSION` is 75 on both sides; the kit did not move. Both payloads are copied whole in one commit, so the pairing rule holds by construction.

## 3g Contract delta

Read `docs/api/DebugLog/version-24.17.2.6-docs.md`. The console's title bar now reads Copy, Clear, minimize, settings, close, and the window folds to its title bar for the session (two new frame fields, `f.fold` and `f.minimizeButton`). The CHANGELOG's *What a consumer owes* names three kinds of pin: `titleBarOffsets`, the console's title-bar order or minimum width, and `MODULES.DebugLogWindow` 5. `grep -rn 'titleBarOffsets\|DebugLogWindow\|MODULES' tests --include='*.lua' | grep -v _kit` finds only comments (`tests/test_surface_parity.lua:137`, about the `_frameForTest` seams on the DebugLog object, untouched); nothing re-pins. The surface-parity stub list is unaffected: the new fields sit on the window frame, not on the DebugLog object.

### Blockers

None.

## 3h Span

No tag between v1.132.0 and v1.133.0, and v1.132.0 has its bundle. No span bundle is owed.

## 3i Icon declaration

`CLAUDE.md:49` keeps its twelve names and adds `expand` and `minimise`, the minimize mark's two faces (WidgetsHeader's `setArt(self, down and "expand" or "minimise")`), which the console now draws. Without them the prune would remove the art and the mark would fall back to its bare glyph. The re-run prune reports `14 icon(s) declared; kept 16 file(s)` (the 14 plus `CREDITS.txt` and the license) and removes every sound file (no `LibKa0s sounds:` line). The catalog name is British-spelled, so `tests/prose_waivers.lua` waives the one stem in `CLAUDE.md` only; `docs/ARCHITECTURE.md` and `docs/testing.md` describe the name without spelling it.

## 3j Whole-folder icon tests

None new: `tests/test_libka0s.lua`, `tests/test_skin_preview.lua` and `tests/test_mediasetup.lua` name declared icons only, as at v1.132.0.
