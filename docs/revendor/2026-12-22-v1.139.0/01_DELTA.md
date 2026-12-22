Delta: LibKa0s v1.138.0 -> v1.139.0

Recorded for the re-vendor commit. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.139.0 LibKa0s testkit tools` (tag object `d0373e9b`, commit `d4f23162`). `git -C ../LibKa0s ls-remote --tags origin v1.139.0` prints nothing: the tag is local and unpushed, and this addon has never carried it, so this is a first re-vendor of the tag, not a refresh. The run is a workflow subagent (item FU-RV-PrettyChat of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`, M2) on `feat/2026-12-22-ir-followups`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2) non-interactively: no interview, no GitHub issues filed. The `LibKa0s forever:` rule is applied from the tag's `tools/prune-icons.lua`.

## Step 0 pre-flight

Run for this addon only. The newest single-tag bundle is `docs/revendor/2026-12-22-v1.138.0`, whose line 1 reads `Delta: LibKa0s v1.137.0 -> v1.138.0`; its re-vendor commit `7c589bc` (IR-RV-PrettyChat) rolled the provenance line from v1.137.0 (`git show 7c589bc^:CLAUDE.md`). The check reads `ok`.

## 3a Base

- `CLAUDE.md:49` read `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.138.0 (MIT).` before the roll.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `7c589bc`, whose `CLAUDE.md` names v1.138.0. The two agree.
- Payload check: `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit`, diffed with `diff -rq --strip-trailing-cr`: only the seven pruned Forever files (`forever: no`), `media/sounds: callout` (no sounds line) and the undeclared icons; the kit matches. The base is **v1.138.0**.
- Range: `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0` (10 commits, FU-LK-VB, FU-LK-POOL, FU-LK-KEEP, FU-LK-163, FU-LK-TIPFONT, FU-LK-REV, FU-LK-REL). `git -C ../LibKa0s diff --stat v1.138.0 v1.139.0 -- LibKa0s testkit`: 9 files, 2153 insertions, 186 deletions.

## 3b/3c Per-file minors

Step 3c's loop over the tag's `LibKa0s.xml` and `LibKa0sForever.xml` (only files that moved; every other file keeps its v1.138.0 minor, and the addon's minors equalled v1.138.0's before the copy: no cross-major skew).

| File | v1.138.0 | v1.139.0 |
|---|---|---|
| `TooltipBlock.lua` | 4 | 5 |
| `TooltipBlockRoles.lua` | 1 | 2 |
| `WidgetsReorder.lua` | 8 | 9 |
| `WidgetsReorderPool.lua` | 1 | 2 |
| `WidgetsVirtualBand.lua` | 1 | 2 |
| `ExportWindow.lua` | 3 | 4 |
| `ExportChat.lua` | new | 1 |
| `OptionsTabbed.lua` | 5 | 6 |

`LibKa0s.xml` gains `ExportChat.lua` after `ExportWindow.lua`.

## 3d Diffs

After the whole-folder copy and before the prune: `diff -rq --strip-trailing-cr` and `diff -rq` of `<scratch>/LibKa0s` vs `libs/LibKa0s` and `<scratch>/testkit` vs `tests/_kit` are all empty (content and bytes). Nothing removed upstream survived (no `Only in libs/LibKa0s` line). After the prune, the only differences are the undeclared icons, `media/sounds: callout` and the seven Forever files.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs --exclude-dir=tests`: Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Schema, Skin, Slash, Stepper, Widgets (the addon's other majors are reached through these seams, as at v1.138.0). Of the moved majors the addon consumes Options (OptionsTabbed 6) and Widgets (Reorder 9, ReorderPool 2, VirtualBand 2); it draws no reorder list, pooled list or band. No Export or TooltipBlock lookup. No ForeverDB, Recipes, Verdict or WaypointArrow lookup in addon code, so `LibKa0s forever: no.` stands.

## 3f Kit revision

`grep -n 'Kit.VERSION'`: tag 81, addon 81. The kit did not move in this range; both payloads are still copied whole in one commit (the pairing rule).

## 3g Contract delta (Blockers)

The CHANGELOG v1.139.0 *What a consumer owes* lines were read for every major this addon looks up. One blocker hit this addon:

- **Options `KeepOwn` and `KeepDefer`** (OptionsTabbed minor 6; CHANGELOG v1.139.0 *A kept tab body carries the host's own objects*: "a degraded stub checked by `Kit.assertSurfaceParity` adds `KeepOwn` and `KeepDefer`"; `docs/api/Options/version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md` against `version-43.5.48.5.7.3.10.19.5.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md`). `tests/test_surface_parity.lua:145` ("the Options stub carries the whole live surface") went red after the copy. Fixed in the re-vendor commit: `settings/OptionsSetup.lua`'s degraded Options stub gains `KeepOwn` (answers `false`, records nothing, as the live one outside a recorded draw) and `KeepDefer` (answers a `part` that runs the fill and answers `true`, a no-op `done` and `false`, the live one's no-body shape, `libs/LibKa0s/OptionsTabbed.lua:845`).

No suite here pins a minor, `MODULES`, `KIT_VERSION` or a hand-typed library file list (`tests/loader.lua` derives its list from `LibKa0s.xml`). No `__Attach*` site in addon code.

## 3h Span

`vendored.txt` minus `recorded.txt` (Step 3h's walk, horizon 2026-08-25) is empty. No span bundle.

## 3i Icon declaration

Kept: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.` (`CLAUDE.md:50`), directly under the provenance line. No sounds line (sounds none). Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds only declared-name assertions and the existing declared-subset check in `tests/test_mediasetup.lua`, as at v1.138.0. No blocker.

## 3k Forever data opt-in

`LibKa0s forever: no.` kept (`CLAUDE.md:51`). The tag's `tools/prune-icons.lua` removed `LibKa0sForever.xml`, `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `GatherNodes.lua`, `Recipes.lua` and `RecipesForever.lua` ("forever no; kept 0 file(s), removed 7"). `PrettyChat.toc` lists only `libs\LibKa0s\LibKa0s.xml`.
