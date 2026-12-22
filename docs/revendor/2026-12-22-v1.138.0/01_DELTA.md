Delta: LibKa0s v1.137.0 -> v1.138.0

Recorded for the re-vendor commit. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit tools` (tag object `7faae3b1`, commit `7ad5fbc1`). `git -C ../LibKa0s ls-remote --tags origin v1.138.0` prints nothing: the tag is local and unpushed, and this addon has never carried it, so this is a first re-vendor of the tag, not a refresh. The run is a workflow subagent (item IR-RV-PrettyChat of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, M3) on `feat/2026-12-21-is-redesign-lk140`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2) non-interactively: no interview, adoption in this run's IR-R item, no GitHub issues filed. The installed skill predates the `LibKa0s forever:` rule (dev-copilot 2.32.0, IR-DC-153), so that rule was applied by hand from the tag's `tools/prune-icons.lua` and `testkit/vendor_sync.lua`.

## Step 0 pre-flight

Run for this addon only. The newest single-tag bundle is `docs/revendor/2026-12-20-v1.137.0`, whose line 1 reads `Delta: LibKa0s v1.135.0 -> v1.137.0`; its re-vendor commit `2a5585c` (PL-RV-PrettyChat) rolled the provenance line from v1.135.0 (`git show 2a5585c^:CLAUDE.md`). The check reads `ok`.

## 3a Base

- `CLAUDE.md:49` read `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.137.0 (MIT).` before the roll.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `2a5585c`, whose `CLAUDE.md` names v1.137.0. The two agree.
- Payload check: `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit`, diffed with `diff -rq --strip-trailing-cr`: only `Only in <claimed>/LibKa0s/media/icons…` (undeclared icons) and `media/sounds: callout` (no sounds line), and the kit matches. The base is **v1.137.0**.
- Range: `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0` (22 commits). `git -C ../LibKa0s diff --stat v1.137.0 v1.138.0 -- LibKa0s testkit`: 42 files, 4992 insertions, 1255 deletions.

## 3b/3c Per-file minors

Step 3c's loop over the tag's `LibKa0s.xml` and `LibKa0sForever.xml` (only files that moved; every other file keeps its v1.137.0 minor). No file in the addon was ahead of or behind its claimed tag: no cross-major skew.

| File | v1.137.0 | v1.138.0 |
|---|---|---|
| `CoreIcon.lua` | new | 1 |
| `TooltipBlock.lua` | 3 | 4 |
| `TooltipBlockRoles.lua` | new | 1 |
| `FeedModel.lua` | 8 | 9 |
| `FeedRow.lua` | 8 | 9 |
| `WaypointArrowProvider.lua` | new | 1 |
| `SkinPaintExtras.lua` | 19 | 20 |
| `SkinPaintTitle.lua` | new | 1 |
| `SkinPaintControls.lua` | 21 | 22 |
| `SkinEUI.lua` | 5 | 6 |
| `Widgets.lua` | 34 | 35 |
| `WidgetsReorder.lua` | 7 | 8 |
| `WidgetsAutocomplete.lua` | 8 | 9 |
| `WidgetsHeader.lua` | 7 | 8 |
| `WidgetsReorderPool.lua` | new | 1 |
| `WidgetsVirtualBand.lua` | new | 1 |
| `Export.lua` | 1 | 2 |
| `ExportWindow.lua` | 2 | 3 |
| `DebugLog.lua` | 26 | 27 |
| `DebugLogDiagnostics.lua` | 18 | 19 |
| `Options.lua` | 42 | 43 |
| `OptionsFlow.lua` | 4 | 5 |
| `OptionsIdSuggest.lua` | 2 | 3 |
| `OptionsIdList.lua` | 9 | 10 |
| `OptionsTabbed.lua` | 4 | 5 |
| `OptionsScroll.lua` | 14 | 15 |
| `OptionsNav.lua` | 7 | 8 |
| `OptionsIconChooser.lua` | 2 | 3 |
| `IconBrowserWindow.lua` | 3 | 4 |
| `ForeverDB.lua` | 8 | 10 |
| `ForeverDBCreatures.lua` | 2 | 3 |
| `ForeverDBLoad.lua` | 1 | 2 |
| `Recipes.lua` | 2 | 3 |
| `RecipesForever.lua` | 1 | 2 |

The six Forever data files (`ForeverDB*.lua`, `Recipes*.lua`, `GatherNodes.lua`) now load from the second aggregate `LibKa0sForever.xml` and are pruned here (3k).

## 3d Diffs

After the whole-folder copy and before the prune: `diff -rq --strip-trailing-cr` and `diff -rq` of `<scratch>/LibKa0s` vs `libs/LibKa0s` and `<scratch>/testkit` vs `tests/_kit` are all empty (content and bytes). Nothing removed upstream survived (no `Only in libs/LibKa0s` line).

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '^./libs/' | grep -v '^./tests/'` finds the same majors as at v1.137.0 (Core, Options, Skin, Widgets, Media, DebugLog, Slash, Schema, Compat, Tooltip, Pool, Perf, Sim, Stepper, Callout, Charts, Env, Export, Feed, IconBrowser, Item, Launcher, Lifecycle, Role). No ForeverDB, Recipes, Verdict or WaypointArrow lookup in addon code, so `LibKa0s forever: no.`

## 3f Kit revision

`grep -n 'Kit.VERSION'`: tag 81, addon 78 before the copy. Both payloads move together in one commit (the pairing rule).

## 3g Contract delta (Blockers)

The CHANGELOG v1.138.0 *What a consumer owes* lines were read for every major this addon looks up. One blocker hit this addon:

- **Options `KeepProbe`** (OptionsTabbed minor 5; CHANGELOG v1.138.0 *Kept tab bodies across every switch*: "a host stub of the instance answering `Kit.assertSurfaceParity` adds `KeepProbe`"). `tests/test_surface_parity.lua:145` went red. Fixed in the re-vendor commit: `settings/OptionsSetup.lua`'s degraded Options stub gains a no-op `KeepProbe`.

No suite here pins a minor, `KIT_VERSION`, a 0.07 crop or `IconText`'s old coords. `tests/loader.lua` derives its list from `LibKa0s.xml` (`Loader.xmlFiles`), so the Forever split needs no loader change. No `__Attach*` site in addon code.

## 3h Span

`vendored.txt` minus `recorded.txt` (Step 3h's walk) names v1.15.0 and v1.30.0, which are recorded by the undated-tag bundles `docs/revendor/2026-08-25` and `docs/revendor/2026-09-12` (line 1 of each names the tag). Nothing unrecorded: no span bundle.

## 3i Icon declaration

Kept: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.` (`CLAUDE.md:50`). No sounds line (sounds none). Hand lists have drifted before; the owner's in-client smoke is the backstop.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests` finds only declared-name assertions (`info.tga`, `eye.tga`) and the existing declared-subset check in `tests/test_mediasetup.lua`. No blocker.

## 3k Forever data opt-in (v1.138.0, LibKa0s#153)

`LibKa0s forever: no.` written directly under the icons line. The tag's `tools/prune-icons.lua` removed `LibKa0sForever.xml`, `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `GatherNodes.lua`, `Recipes.lua` and `RecipesForever.lua` ("forever no; kept 0 file(s), removed 7"). `PrettyChat.toc` lists only `libs\LibKa0s\LibKa0s.xml`, never `LibKa0sForever.xml`.
