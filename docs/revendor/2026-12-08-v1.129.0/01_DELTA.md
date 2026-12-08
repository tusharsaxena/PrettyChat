Delta: LibKa0s v1.124.1 -> v1.129.0

Recorded for the re-vendor commit, before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools` (tag object `a47890cf`, commit `1e8cca11`; `git -C ../LibKa0s ls-remote --tags origin v1.129.0` shows it pushed). Run under Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` (milestone M6), item RV-PrettyChat: Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive. The run's bundle pre-decides the mandated adoptions (PCS-10, PCS-25) and the lead's standing rules decide the rest; declines go to the run's `DECLINES.md` register, never to a GitHub issue (owner ruling, 2026-12-08).

## Step 0 pre-flight

Run for this addon: newest single-tag bundle `docs/revendor/2026-12-02-v1.124.1`, line 1 `Delta: LibKa0s v1.124.0 -> v1.124.1`; the provenance line before its re-vendor commit `e135610` named v1.124.0: `ok`. No base correction is owed.

## 3a Base

- `grep -n 'Bundles' CLAUDE.md` -> `48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).` before the roll.
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = `e135610` (RV1241-PC), whose CLAUDE.md names v1.124.1. They agree.
- Payload check: `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` with `diff -rq --strip-trailing-cr` differs only by the pruned undeclared icons and `media/sounds/callout`: the payload is v1.124.1.
- Range: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` is 69 commits, spanning v1.125.0, v1.126.0, v1.127.0, v1.128.0 and v1.129.0, none of which this addon vendored. `git -C ../LibKa0s diff --stat v1.124.1 v1.129.0 -- LibKa0s testkit`: 56 files changed, 3727 insertions, 610 deletions.

## 3b/3c Per-file minors (old = this addon, new = v1.129.0)

Claimed (v1.124.1) and actual minors agree (`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua`). The 3c loop over the tag's `LibKa0s.xml` prints these moves (`new` = a file new in this range):

```
Core.lua 20 -> 21                CorePixel.lua 2 -> 3
TooltipBlock.lua 1 -> 2          Lifecycle.lua 3 -> 4
Bus.lua 2 -> 3                   Schema.lua 3 -> 4
ForeverDB.lua 4 -> 6             Recipes.lua new -> 2
RecipesForever.lua new -> 1      GatherNodes.lua new -> 1
Verdict.lua 3 -> 4               VerdictSettings.lua 2 -> 3
Toast.lua 4 -> 5                 Feed.lua 4 -> 5
FeedModel.lua 6 -> 8             FeedRow.lua 5 -> 8
FeedRowFit.lua 2 -> 3            FeedPreview.lua 2 -> 3
CalloutSettings.lua 6 -> 7       Charts.lua 3 -> 4
Skin.lua 18 -> 19                SkinAce.lua 9 -> 10
Widgets.lua 31 -> 32             WidgetsDragHandle.lua 18 -> 19
WidgetsCopyWindow.lua 7 -> 8     WidgetsHeader.lua 3 -> 4
WidgetsDragPlace.lua 2 -> 3      Export.lua new -> 1
ExportWindow.lua new -> 1        DebugLog.lua 23 -> 24
DebugLogDiagnostics.lua 15 -> 17 DebugLogGates.lua 1 -> 2
Slash.lua 23 -> 24               Launcher.lua 11 -> 12
Options.lua 39 -> 40             OptionsWidgets.lua 46 -> 47
OptionsAppearance.lua 7 -> 8     OptionsSkinPickerQueue.lua 1 -> 2
OptionsMedia.lua 4 -> 5          OptionsIconChooser.lua 1 -> 2
IconBrowser.lua 3 -> 4           IconBrowserLease.lua new -> 1
Perf.lua 16 -> 17                Sim.lua 6 -> 7
SimPanel.lua 11 -> 12            SimPanelRender.lua 4 -> 5
```

Version keys per the tag's CHANGELOG v1.129.0 *Versions in this block* line: Core 21.3, Slash 24.2, Options 40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2, Skin 19.1.28.11.20.19.2.1.21.1.4.10, DebugLog 24.17.2.5, Launcher 12, Lifecycle 4, Schema 4. No file is behind; no cross-major skew. No `NEEDS_*` floor rises.

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` lists the 41 moved files above, `LibKa0s.xml`, `media/fonts/FONTS.md`, the six new files (`Only in <extract>`: `Export.lua`, `ExportWindow.lua`, `GatherNodes.lua`, `IconBrowserLease.lua`, `Recipes.lua`, `RecipesForever.lua`), and the undeclared icons and `media/sounds/callout` packs the last prune removed. `<extract>/testkit` against `tests/_kit`: `README.md`, `framework.lua`, `mock_base.lua`, `mock_foreverdb.lua`, `mock_paint.lua`, `mock_record.lua` differ; `flush_notes.lua` and `mock_recipes.lua` are new. No `Only in libs/LibKa0s` or `Only in tests/_kit` line, so nothing is deleted.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'`, outside `libs/` and `tests/`: Core (`core/CoreSetup.lua:41`), DebugLog (`core/DebugLogSetup.lua:69`, `core/SkinSetup.lua:300`, `settings/Panel.lua:118`), Env (`core/EnvSetup.lua:60`), Launcher (`core/LauncherSetup.lua:99`), Lifecycle (`core/LifecycleSetup.lua:69`), Media (`core/MediaSetup.lua:42`), Skin (`core/SkinSetup.lua:79`), Options (`settings/OptionsSetup.lua:17`), Schema (`settings/Schema.lua:620`), Slash (`settings/Schema.lua:729`, `settings/Slash.lua:164`). The same ten majors as the v1.124.0 bundle. Moved and consumed: Core, DebugLog, Launcher, Lifecycle, Skin, Options, Schema, Slash. Unadopted majors in the payload (class C, Step 5): the rest, including the new Export, Recipes and GatherNodes.

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua`: 68 -> 72. Both payloads are copied whole in one commit (the pairing rule is satisfied by construction). `grep -rn 'KIT_VERSION' tests --include='*.lua' | grep -v _kit` finds no suite pinning the kit revision.

## 3g Contract delta

Read for the consumed moved majors in the CHANGELOG blocks v1.125.0 to v1.129.0 and their API docs (`docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md`, `docs/api/Slash/version-24.2-docs.md`, `docs/api/Core/version-21.3-docs.md`, `docs/api/DebugLog/version-24.17.2.5-docs.md`):

- Options: `O.TextRow{gapBelow}`, `O.Section{gapAbove}`, function tooltips, `lib.CreateMediaPicker` and `O.SkinNoticeArm` are additive and opt-in; each block's *What a consumer owes* says nothing unless adopted. The one tightened sentence is for a host test hard-coding `type(row.tooltip) == "string"`: `grep -rn 'type(.*tooltip' tests settings` finds none here.
- Slash 24: `isPerfHeld` is an optional descriptor field; absent, the dispatcher is unchanged. A new instance member `Sl:PerfHeldLine()` arrives; this addon's library-absent Slash stub is checked by `tests/test_surface_parity.lua`, so the gate decides whether the stub owes it (see *After the copy*).
- Core 21 / CorePixel 3: `Core.PixelStop`, `Core.RefreshPixels` and `Footer{pixelStopAt}` are opt-in; `positive` asks `issecretvalue` first (class A).
- DebugLog 24: `unchangedSuffix` is opt-in. Lifecycle 4, Schema 4, Launcher 12, Skin 19: hygiene and additive members only (`Skin.Escape`), no host-supplied member reshaped.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: no host-supplied member.
- Suites pinning an exact minor or version key of a moved major: none (`tests/test_harness.lua:88` asserts only a positive MINOR). The harness derives its load list from `LibKa0s.xml` (`tests/loader.lua:43`), so the six new files need no hand-typed list.

No blocker found before the copy.

## 3h Span

The Step 3h listing (horizon 2026-08-25) prints nothing: every tag this addon vendored has a bundle. No span bundle is owed. Tags v1.125.0 to v1.128.0 were never vendored here, so they need no record of their own.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 49, directly under the provenance line, kept as written (12 names: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high). No `LibKa0s sounds:` line, which reads as none. The tag's `docs/releasing.md` table *Library-drawn icons are the host's to declare* is unchanged from v1.124.1 (`diff` of the section is empty). The new Export window draws `spreadsheet`, but this addon does not consume Export. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_libka0s.lua:558` opens `info.tga` and `tests/test_skin_preview.lua:223` opens `eye.tga`, both declared; `tests/test_mediasetup.lua:75` reads the `Media.ICONS` name list (no file open) and `:101` opens only declared names. No change owed.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: none.

## After the copy

- `cp -r <extract>/LibKa0s/. libs/LibKa0s/` and `cp -r <extract>/testkit/. tests/_kit/`; then `diff -r --strip-trailing-cr` and `diff -rq` of both payloads against the extract were empty (content and bytes), before the prune. Nothing was deleted inside `libs/` or `tests/_kit/` by hand.
- Provenance line rolled to v1.129.0 at `CLAUDE.md:48`; the icons line under it (`:49`) is unchanged.
- `lua <extract>/tools/prune-icons.lua .` removed the 5828 undeclared icon files and the 362 callout sound files the copy restored; a second run printed `12 icon(s) declared; kept 14 file(s), removed 0` and `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 0`. All 12 declared names are Open Iconic. README credits unchanged.

### Blockers the gate found (fixed in the re-vendor commit)

The first gate after the copy was 720 passed, 3 failed: three library-absent stubs checked by `Kit.assertSurfaceParity` lacked a public member this release added. Each is the 3g class (the bytes are right, the host stub is not), so each is fixed beside the payload:

- `tests/test_surface_parity.lua`, *the Slash stub carries the whole live surface*: `PerfHeldLine is missing`. Slash minor 24's new instance member (`docs/api/Slash/version-24.2-docs.md`). Listed in the case's `ignore` with its reason: a stub may carry exactly one library string, `DISABLED_LINE_FORMAT` (slash-commands-§1), and the degraded dispatcher has no perf harness to take the hold. The M3 hand-off names this choice ("must add it or list it in ignore").
- Same file, *the Options stub carries the whole live surface*: `SkinNoticeArm is missing`. OptionsSkinPickerQueue minor 2's new member. Listed in `ignore`: no degraded caller reaches it (the PCS-25 adoption asks for it behind a type check).
- `tests/test_skinsetup.lua`, *the degraded facade answers every name the live facade carries*: `Escape is missing`. Skin minor 19 put `S.Escape(token, text)` on every owner facade (LIB-TC-35). That case ignores nothing by design, so `core/SkinSetup.lua`'s degraded facade gains `S.Escape`, the library's `|cffRRGGBB<text>|r` from the Ka0s Default copy and `tostring(text)` for a token with no copy. A new case, *the degraded Escape wraps text as the live facade does*, pins its bytes against the live facade.

### Docs naming the bundled version as current

Moved to v1.129.0: `docs/ARCHITECTURE.md` (the vendored list), `docs/debug.md` (DebugLog 24, DebugLogDiagnostics 17, DebugLogGates 2), `docs/module-map.md` (the XML load order gains Recipes, RecipesForever, GatherNodes, Export, ExportWindow and IconBrowserLease), `docs/testing.md` (kit revision 72, the kit's new `flush_notes.lua` and `mock_recipes.lua`). `docs/performance-sweep.md:8` records the tree its sweep was taken on and stays at v1.124.1.

### Gate

`ka0s-bounded luacheck .` 0 warnings / 0 errors in 73 files; `ka0s-bounded lua tests/run.lua` 724 passed, 0 failed, 1 skipped (725); `KA0S_KIT_CLIENT=forever` the same; `python3 -m pytest -q tools/seeds` 21 passed. `docs/test-cases.md` regenerated (724) and the README `Tests` badge moved 723 -> 724.
