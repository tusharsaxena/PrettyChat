Delta: LibKa0s v1.113.0 -> v1.124.0

Recorded for the re-vendor commit, before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools` (commit d77d4858, pushed). Run under Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, item RV124-PC: Steps 0 to 4 of `/dev-copilot:wow-revendor-libka0s`. Candidates and adoptions (Steps 5 to 7) are that run's milestone M2, decided upfront by the owner; this bundle's 02 to 04 land with M2.

## Step 0 pre-flight

Newest single-tag bundle `docs/revendor/2026-11-20-v1.108.0`, line 1 `Delta: LibKa0s v1.107.0 -> v1.108.0`; the provenance line before its re-vendor commit `228446d` named v1.107.0: `ok`. No base correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.113.0 (MIT).` before the roll.
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = `dd470e7` (FB2-PC-01; the re-cut followed in `27db05f`); its CLAUDE.md names v1.113.0. They agree. The one CLAUDE.md commit since (`bee6f2b`, the seed gate) leaves the line alone.
- Payload before the copy equalled the library at v1.113.0: `diff -rq --strip-trailing-cr` of a `git -C ../LibKa0s archive v1.113.0 LibKa0s testkit` extract against `libs/LibKa0s` printed only the undeclared icons and the pruned `media/sounds/callout` packs, and against `tests/_kit` printed nothing.
- Range: `git -C ../LibKa0s log --oneline v1.113.0..v1.124.0` is 93 commits. `git -C ../LibKa0s diff --stat v1.113.0 v1.124.0 -- LibKa0s testkit`: 46 files changed, 13288 insertions, 242 deletions.

## 3b/3c Per-file minors (old = this addon, new = v1.124.0)

Claimed (v1.113.0) and actual minors agree. Moved:

```
CorePixel.lua             1 -> 2
Tooltip.lua               1 -> 2
Media.lua                13 -> 14
Widgets.lua              30 -> 31
WidgetsDragHandle.lua    17 -> 18
WidgetsHeader.lua         2 -> 3
DebugLogDiagnostics.lua  11 -> 15
Options.lua              38 -> 39
OptionsTabs.lua          17 -> 18
OptionsSwitch.lua         1 -> 2
IconBrowser.lua           2 -> 3
Sim.lua                   5 -> 6
```

New in the range (empty `old:` column), in `LibKa0s.xml` order: `TooltipBlock.lua` 1, `ForeverDB.lua` 4, `Verdict.lua` 3, `VerdictConstants.lua` 1, `VerdictClassData.lua` 1, `VerdictTierTokens.lua` 1, `VerdictEvaluate.lua` 1, `VerdictReads.lua` 1, `VerdictCollect.lua` 1, `VerdictFacts.lua` 1, `VerdictScore.lua` 1, `VerdictGear.lua` 2, `VerdictSettings.lua` 2, `Feed.lua` 3, `FeedModel.lua` 5, `FeedRow.lua` 4, `FeedRowFit.lua` 1, `FeedInput.lua` 2, `FeedPreview.lua` 1, `WidgetsDragPlace.lua` 1, `OptionsIconChooser.lua` 1. No file removed. No cross-major skew. Command: the 3c loop over `git -C ../LibKa0s show v1.124.0:LibKa0s/LibKa0s.xml`.

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` lists the twelve moved files, the XML, the 21 new files, the undeclared icons and the sound packs; `<extract>/testkit` against `tests/_kit` lists README.md, bindings_xml.lua, client_globals_forever.lua, framework.lua, inventory.lua, run-automated-tests.sh and vendor_sync.lua as differing, and mock_foreverdb.lua, test_toc_paths.lua and toc_paths.lua as new. No `Only in libs/LibKa0s` or `Only in tests/_kit` line. After the copy and before the prune, both content diffs are empty (recorded below).

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`: Core (`core/CoreSetup.lua:41`), DebugLog (`core/DebugLogSetup.lua:69`, `core/SkinSetup.lua:299`, `settings/Panel.lua:101`), Env (`core/EnvSetup.lua:60`), Launcher (`core/LauncherSetup.lua:98`), Lifecycle (`core/LifecycleSetup.lua:68`), Media (`core/MediaSetup.lua:42`), Skin (`core/SkinSetup.lua:79`), Options (`settings/OptionsSetup.lua:17`), Schema (`settings/Schema.lua:611`), Slash (`settings/Schema.lua:720`, `settings/Slash.lua:163`). Unchanged from the v1.108.0 bundle. The new majors (TooltipBlock, ForeverDB, Verdict, Feed) have no lookup here.

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua`: 60 -> 68. Both payloads are copied whole in one commit (the pairing rule is met by construction).

## 3g Contract delta

Consumed majors that moved a minor: Core (CorePixel 2: `Core.PixelSize`), Media 14, DebugLog (DebugLogDiagnostics 15), Options (Options 39, OptionsTabs 18, OptionsSwitch 2). `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds no host-supplied member, so no moved call site reaches a host callback. The tag's CHANGELOG, v1.123.0 *Re-vendor notes (REL-01)*, says every change in the range is additive and no `NEEDS_*` floor rises; a host that adopts nothing owes the copy, the kit suite entry and the re-pins. PrettyChat pins no minor exactly and lists no library file by hand (`tests/loader.lua` and `tests/test_harness.lua` read `LibKa0s.xml`).

### Blockers

Verified against Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json` (entry PrettyChat), each fixed in the re-vendor commit:

1. **Kit suite entry.** Kit revision 68 ships `tests/_kit/test_toc_paths.lua`, and the kit's inventory raises on a vendored suite the consumer does not declare. `tests/run.lua` gains `{ name = "test_toc_paths", dir = "tests/_kit/" }` beside `test_layout_cap` (both read the repository, not the addon). Every path `PrettyChat.toc`'s comments name exists, so the suite passes as declared.
2. **Options surface parity.** `OptionsIconChooser.lua` (Options 39's partner) attaches `O.IconChooser`, `O.IconChooserLease`, `O.IconChooserStandDown`, `O.IconChooserStandUp` and `O.IconChooserIsStoodDown` to every Options instance (v1.124.0 `LibKa0s/OptionsIconChooser.lua:215-231, 448`). The degraded Helpers stub (`settings/OptionsSetup.lua`) has none, and `grep -rn IconChooser core settings modules` is empty: the schema has no icon setting. `tests/test_surface_parity.lua`'s Options case lists the five names as live-only, with that reason.
3. **Icon prune.** The full payload restores the whole catalog and the sound packs; the tag's `tools/prune-icons.lua` cuts them back to the declaration (3i).

## 3h Span

Tags this addon vendored and never recorded (the Step 3h listing; horizon 2026-08-25): v1.109.0 (`51cbc9e`), v1.112.0 (`b0628d2`), v1.113.0 (`dd470e7`). One span bundle is owed and written beside this one: `../2026-12-01-v1.109.0-v1.113.0/`.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 48, directly under the provenance line, kept as written (12 names: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high). No `LibKa0s sounds:` line, which reads as none. No new library-drawn icon reaches this addon in the range (no IconChooser, header badge or DragHandle use). Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop, because a pruned icon still resolves to a path and draws blank.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_libka0s.lua:558` (info.tga, declared), `tests/test_mediasetup.lua:75` (a name lookup, no file open), `:101` (declared names only), `tests/test_skin_preview.lua:223` (eye.tga, declared). None opens an undeclared file. No change owed.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: none.

## After the copy

- `cp -r <extract>/LibKa0s/. libs/LibKa0s/` and `cp -r <extract>/testkit/. tests/_kit/`; then `diff -r --strip-trailing-cr` and `diff -rq` of both payloads against the extract were empty (content and bytes), before the prune.
- Provenance line rolled to v1.124.0 at `CLAUDE.md:47`; the icons line under it is unchanged.
- `lua <extract>/tools/prune-icons.lua .` removed every undeclared icon and the 362 callout sound files the copy restored; a second run printed `12 icon(s) declared; kept 14 file(s), removed 0` and `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 0`. The 14 files are the 12 declared TGAs, `LICENSE-open-iconic.txt` and `CREDITS.txt`, new at this tag (it credits the library-drawn `dash.tga`, which is not shipped here). README credits unchanged: only Open Iconic marks ship.
- Gate: `ka0s-bounded luacheck .` 0 warnings / 0 errors in 72 files; `ka0s-bounded lua tests/run.lua` 712 passed, 0 failed, 1 skipped (713; the skip is the pre-existing diagnostics opt-out case); `KA0S_KIT_CLIENT=forever` the same; `python3 -m pytest -q tools/seeds` 21 passed. The kit's `test_layout_cap` (the 1500-line cap) is green.
