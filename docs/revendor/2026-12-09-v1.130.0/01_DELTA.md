Delta: LibKa0s v1.129.0 -> v1.130.0

Recorded for the re-vendor commit, before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools` (tag object `aef8b29e`, commit `b59690cd`; `git -C ../LibKa0s ls-remote --tags origin v1.130.0` prints `aef8b29e... refs/tags/v1.130.0`, so the tag is pushed). Run under Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/` (the P4 re-vendor follow-up its v1.130.0 CHANGELOG block names): Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive. The run lead's rulings decide the interview. Every candidate GAPS.md names for PrettyChat in a consumer list is adopted, and so is any other candidate whose value clearly beats its cost. The rest are declined with a reason here. A decline worth tracking goes to the run's `plan-data/side-findings/PrettyChat.md`, never to a GitHub issue: this run makes no GitHub writes.

## Step 0 pre-flight

Run for this addon: the newest single-tag bundle is `docs/revendor/2026-12-08-v1.129.0`, with line 1 `Delta: LibKa0s v1.124.1 -> v1.129.0`. The provenance line before its re-vendor commit `78b3e7d` named v1.124.1, so the check reads `ok`. No base correction is owed.

## 3a Base

- `grep -n 'Bundles' CLAUDE.md` -> `48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).` before the roll.
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = `78b3e7d`, whose CLAUDE.md names v1.129.0. `git log --format='%h %s' 78b3e7d..HEAD -- CLAUDE.md` prints nothing. They agree.
- Payload check: `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` with `diff -rq --strip-trailing-cr`. The only differences are the pruned undeclared icons and `media/sounds/callout` under `libs/`, and the kit matches. So the payload is v1.129.0.
- Range: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` is 26 commits (LG-01 to LG-13, LG-REL, and the v1.129.0 census follow-ups). `git -C ../LibKa0s diff --stat v1.129.0 v1.130.0 -- LibKa0s testkit` reports 18 files changed, 506 insertions and 82 deletions. No tag lies between the two.

## 3b/3c Per-file minors (old = this addon, new = v1.130.0)

The claimed tag (v1.129.0) and the actual minors agree (`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua`). The 3c loop over the tag's `LibKa0s.xml` prints these moves and nothing else:

```
Callout.lua 7 -> 8                 WaypointArrow.lua 3 -> 4
Options.lua 40 -> 41               OptionsWidgets.lua 47 -> 48
OptionsFlow.lua 3 -> 4             OptionsHeader.lua 1 -> 2
OptionsCompose.lua 21 -> 22        OptionsComposeMaster.lua 1 -> 2
Sim.lua 7 -> 8                     SimPanel.lua 12 -> 13
SimPanelRender.lua 5 -> 6
```

The version keys, from the tag's CHANGELOG v1.130.0 *Versions in this block* line, are: Options 41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2, Sim 8.3.13.6, Callout 8.1.1.7 and WaypointArrow 4.3. `Schema.lua` and `SimTimeline.lua` differ by comments only, and their minors do not move. No file is new, none is removed and none is behind, so there is no cross-major skew. No `NEEDS_*` floor rises.

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` lists the eleven moved files plus `Schema.lua` and `SimTimeline.lua`, which changed in comments only. It also lists 216 `Only in <extract>/LibKa0s/media/...` lines, which are the undeclared icons and the `media/sounds/callout` packs the last prune removed. `<extract>/testkit` against `tests/_kit` shows `README.md`, `framework.lua`, `prose_lists.lua`, `prose_selftests.lua` and `secrets.lua` differing. Neither payload has an `Only in libs/LibKa0s` or an `Only in tests/_kit` line, so nothing is deleted.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'`, outside `libs/` and `tests/`, finds these lookups:

- Core (`core/CoreSetup.lua:41`)
- DebugLog (`core/DebugLogSetup.lua:69`, `core/SkinSetup.lua:300`, `settings/Panel.lua:118`)
- Env (`core/EnvSetup.lua:60`)
- Launcher (`core/LauncherSetup.lua:99`)
- Lifecycle (`core/LifecycleSetup.lua:69`)
- Media (`core/MediaSetup.lua:42`)
- Skin (`core/SkinSetup.lua:79`)
- Options (`settings/OptionsSetup.lua:17`)
- Schema (`settings/Schema.lua:626`)
- Slash (`settings/Schema.lua:735`, `settings/Slash.lua:164`)

These are the same ten majors as the v1.129.0 bundle. Only one of them is both moved and consumed: **Options**. Sim, Callout and WaypointArrow moved, but this addon does not look them up (class C, settled).

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua` reads 72 -> **73**. Both payloads are copied whole in one commit, so the pairing rule is satisfied by construction. `grep -rnE 'KIT_VERSION' tests --include='*.lua' | grep -v _kit` finds no suite pinning the kit revision, so nothing re-pins to 73.

## 3g Contract delta

Read for Options, the one consumed major that moved. Sources are the tag's CHANGELOG v1.130.0 block (LG-03 to LG-09) and the two API documents, `docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md` (old) and `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (new; *What changed at this version* sections from line 17).

- **OptionsComposeMaster 2 (LG-03).** The composed *Test mode* row now declares `default = false`. PrettyChat composes `MasterControls` with no `testModePath` (`settings/Schema.lua:167-170` says why: it is frameless and has no preview), so the row is never emitted here. The degraded `MasterControls` stub (`settings/OptionsSetup.lua:200-242`) emits no test-mode leaf either. Nothing moved under this addon.
- **OptionsCompose 22 (LG-04, LG-05).** `needs` is opt-in, and the skin-tooltip rewording reaches only `FontGroup` and `BarGroup` rows. PrettyChat composes neither (`tests/test_surface_parity.lua:171-189` lists both as live-only for that reason). No smoke row quotes the old tooltip (`grep -rn "Skin tab" docs/smoke-tests.md` finds no composed-tooltip quote).
- **OptionsHeader 2 (LG-06).** `layout` is opt-in. The degraded `PageHeader` stub (`settings/OptionsSetup.lua:105`) stays shape-compatible, because a builder without `layout` still gets two arguments.
- **OptionsWidgets 48 (LG-08).** `O.Section{ parent }` is opt-in, and without `parent` nothing changes.
- **Options 41 (LG-07).** This adds the new public member `O.RefuseInCombat`. That changes the instance surface `Kit.assertSurfaceParity` compares against the library-absent Options stub (`tests/test_surface_parity.lua`). See *Blockers*.
- **OptionsFlow 4 (LG-09).** This is the one changed behavior under an unchanged signature: the flow engine now calls `geterrorhandler` for a drawn no-`subgroup` row that follows a subsection in the same group. Signatures stay put, and a page with such a row still draws, but it now raises an error report on open. Whether any PrettyChat page carries one is checked after the copy, with every page rendered headless under a recording `geterrorhandler` (see *After the copy*).
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds no site, so no host-supplied member was reshaped.
- Suites pinning an exact minor of a moved file: `grep -rnE 'MODULES\.(Options|OptionsCompose|OptionsComposeMaster|OptionsFlow|OptionsHeader|OptionsWidgets|Sim|Callout|WaypointArrow)' tests --include='*.lua' | grep -v _kit` finds none. The harness derives its load list from `LibKa0s.xml` (`tests/loader.lua:43`).

### Blockers

- **The Options stub lacks `RefuseInCombat`.** `Kit.assertSurfaceParity` reads the live instance's public members, and Options minor 41 adds one (old document: no `RefuseInCombat`; new document, *What changed at this version, too: `O.RefuseInCombat`*). The fix ships in the re-vendor commit. `RefuseInCombat` joins the Options case's live-only list in `tests/test_surface_parity.lua`, with this reason: the only callers are the two reset popups' press and accept (`settings/Panel.lua`, adopted below), which are reached only from settings pages, and a library-absent load builds none (`CreateOptionsPanel` is a no-op there, and the stub's `MasterControls` closing hook is a no-op). A stub copy would claim a combat lock that does not exist.

No other blocker was found before the copy.

## 3h Span

The Step 3h listing (horizon 2026-08-25) prints nothing, because every tag this addon vendored has a bundle. No span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 49, directly under the provenance line, kept as written. It names 12 icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high. There is no `LibKa0s sounds:` line, which reads as none. The tag's `docs/releasing.md` table *Library-drawn icons are the host's to declare* matches v1.129.0's (the section `diff` is empty). WaypointArrow's new `sampleStrip` draws a TestStrip, but this addon does not consume WaypointArrow, and no adoption below draws a new catalog name. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`). The owner's in-client smoke is the backstop.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds four sites:

- `tests/test_libka0s.lua:558` opens `info.tga`, which is declared.
- `tests/test_skin_preview.lua:223` opens `eye.tga`, which is declared.
- `tests/test_mediasetup.lua:75` reads the `Media.ICONS` name list without opening a file.
- `tests/test_mediasetup.lua:101` opens declared names only.

No change is owed.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds none.

## After the copy

- `cp -r <extract>/LibKa0s/. libs/LibKa0s/` and `cp -r <extract>/testkit/. tests/_kit/` ran first. Then `diff -r --strip-trailing-cr` and `diff -rq` of both payloads against the extract came back empty (content and bytes), before the prune. Nothing inside `libs/` or `tests/_kit/` was deleted by hand.
- The provenance line rolled to v1.130.0 at `CLAUDE.md:48`. The icons line under it (`:49`) is unchanged.
- `lua <extract>/tools/prune-icons.lua .` removed the undeclared icon files and the 362 callout sound files the copy restored. A second run printed `12 icon(s) declared; kept 14 file(s), removed 0` and `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 0`. All 12 declared names are Open Iconic, so the README credits are unchanged.

### Blockers the gate confirmed (fixed in the re-vendor commit)

The first gate after the copy reported 732 passed, 1 failed, 1 skipped. The failure was *the Options stub carries the whole live surface*: `RefuseInCombat is missing (live: function)`. This is the 3g blocker recorded above. `RefuseInCombat` joins that case's live-only list in `tests/test_surface_parity.lua`, with its reason.

### OptionsFlow 4 stray-row check

Every page was rendered headless under a recording `geterrorhandler` on the loader env: General with both of its tabs, Categories with all eight of its tabs, and Profiles. The mock env defines none, so the library's guard skips the report unless one is installed. The result was **zero reports**. A non-vacuity probe, one synthetic stray row rendered into the General ctx, produced exactly one report naming the row and its subsection. So no page carries a row the new report would name, and the re-vendor needs no fix for it. The check is kept as a suite in the G-39 adoption commit (03_DECISIONS).

### Docs naming the bundled version as current

These moved to v1.130.0:

- `docs/ARCHITECTURE.md:402` (the vendored list)
- `docs/debug.md:14` (the DebugLog set is unchanged; only the tag moves)
- `docs/module-map.md:186` (the XML load order is unchanged)
- `docs/testing.md:22` and `:139` (kit revision 73)

Lines that record the release a feature arrived in ("since LibKa0s v1.129.0", `docs/performance-sweep.md`, `docs/performance.md`, `docs/slash-dispatch.md`, `docs/settings-panel.md`) stay as written. `docs/smoke-tests.md` gains RV-130, *A clean load on LibKa0s v1.130.0*, with its owed line.

### Gate

- `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 73 files.
- `ka0s-bounded lua tests/run.lua`: 733 passed, 0 failed, 1 skipped (734).
- `KA0S_KIT_CLIENT=forever`: the same.
- `python3 -m pytest -q tools/seeds`: 21 passed.

The count moved 732 -> 733 because of the kit's new prose self-test (*the seed-research, test-sim and settings-rework bundles are skipped*). `docs/test-cases.md` was regenerated and the README `Tests` badge moved to 733.
