Delta: LibKa0s v1.131.1 -> v1.132.0

Recorded for the re-vendor commit, before the copy. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools` (tag object `438b3a2b`, commit `0c70eaf4`, which carries the LK-REV review fixes `af5e44a2`). `git -C ../LibKa0s ls-remote --tags origin v1.132.0` prints nothing: the tag is local and unpushed, and this addon has never carried it, so this is a first re-vendor of the tag, not a refresh. The run is a workflow subagent (item RV-PC of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`) on `feat/2026-12-13-issue-batch`, following Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0) non-interactively. There is no owner interview: the executor decides adoption, and declines are recorded in this bundle with no GitHub issue.

## Step 0 pre-flight

Run for this addon. Its newest single-tag bundle is `docs/revendor/2026-12-10-v1.131.0`, whose line 1 reads `Delta: LibKa0s v1.130.1 -> v1.131.0`. The provenance line before its re-vendor commit `607c5b3` named v1.130.1, so the check reads `ok` and no base correction is owed. The other roster rows are other repos' business in this sweep.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` prints `48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1 (MIT).` before the roll.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `ae11af6` (RV-1311), whose `CLAUDE.md` names v1.131.1. The two agree.
- Payload check: `git -C ../LibKa0s archive v1.131.1 LibKa0s testkit`, diffed with `diff -rq --strip-trailing-cr` against `libs/LibKa0s` and `tests/_kit`. The only lines are `Only in <claimed>/LibKa0s/media/icons…` (the undeclared icons) and `Only in <claimed>/LibKa0s/media/sounds: callout` (no `LibKa0s sounds:` line, read as none). The kit matches. The base is **v1.131.1**.
- Range: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` lists 10 commits: `173ca1e1` LK-138, `a5e713a3` LK-137, `b517dfd6` LK-136, `3f6c5604` LK-135, `8a432870` LK-FP, `534096c5` LK-TABS, `05ef2fc2` LK-EUI, `af5e44a2` LK-REV, `9371f3da` and `0c70eaf4` LK-TAG. `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit` reports 11 files, 1047 insertions and 29 deletions. No tag lies between the two.

## 3b/3c Per-file minors (old = this addon, new = v1.132.0)

The claimed tag (v1.131.1) and the actual minors agree (`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua`, 113 files).

The 3c loop over the tag's `LibKa0s/LibKa0s.xml` (114 files) prints a difference on seven:

| File | Old | New |
|---|---|---|
| `SkinEUI.lua` | `EUI_MINOR` 4 | 5 |
| `WidgetsHeader.lua` | `HEADER_MINOR` 4 | 5 |
| `WidgetsFramePick.lua` | (new file) | `FRAMEPICK_MINOR` 1 |
| `OptionsTabs.lua` | `TABS_MINOR` 18 | 19 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR` 2 | 3 |
| `Perf.lua` | `MINOR` 18 | 19 |
| `Sim.lua` | `MINOR` 8 | 9 |

Every other file keeps its v1.131.1 minor. One file is new (`WidgetsFramePick.lua`, loaded after `WidgetsDragPlace.lua`), none is removed and none is behind, so there is no cross-major skew. No `NEEDS_*` floor rises. This matches the CHANGELOG v1.132.0 *Versions in this block* line.

## 3d Diffs

Before the copy, `diff -rq <extract>/LibKa0s libs/LibKa0s` lists the six changed Lua files and `LibKa0s.xml` as differing, `Only in <extract>/LibKa0s: WidgetsFramePick.lua`, plus the `Only in <extract>/LibKa0s/media/icons…` and `media/sounds: callout` lines, which are the declaration working, not a fork. `diff -rq <extract>/testkit tests/_kit` lists `README.md` and `framework.lua` as differing and `Only in <extract>/testkit: real_name.lua`. Neither payload has an `Only in libs/LibKa0s` or an `Only in tests/_kit` line, so nothing is deleted.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'` finds the same ten majors as the v1.131.0 bundle: Core (`core/CoreSetup.lua:41`), DebugLog (`core/DebugLogSetup.lua:69`, `core/SkinSetup.lua:300`, `settings/Panel.lua:145`), Env (`core/EnvSetup.lua:60`), Launcher (`core/LauncherSetup.lua:99`), Lifecycle (`core/LifecycleSetup.lua:69`), Media (`core/MediaSetup.lua:42`), Skin (`core/SkinSetup.lua:79`), Options (`settings/OptionsSetup.lua:17`), Schema (`settings/Schema.lua:626`) and Slash (`settings/Schema.lua:735`, `settings/Slash.lua:164`).

Moved and consumed: **Options** (OptionsTabs 19, OptionsComposeMaster 3) and **Skin** (SkinEUI 5). Widgets moved too (WidgetsHeader 5, WidgetsFramePick 1); PrettyChat reaches Widgets only through the library's own windows (the debug console, the skin picker), never by a lookup of its own. Perf and Sim are not looked up: no `tests/perf.lua` (the `performance-§12` exemption, `docs/ARCHITECTURE.md`) and no sim (`tests/test_menu_sim_scope.lua`).

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua` reads 75 against 74. Both payloads are copied whole in one commit, so the pairing rule (kit revision 11 or newer with LibKa0s v1.9.0 or newer) holds by construction. `grep -rnE 'MODULES|KIT_VERSION' tests --include='*.lua' | grep -v _kit` finds no pin, so nothing in this addon's suites re-pins.

## 3g Contract delta

Read for the two consumed majors that moved.

- **Options.** `docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2-docs.md` supersedes the `…9.18.3.2.4.22.2.13…` document (v1.131.0 to v1.131.1). OptionsTabs 19 adds `muted` to a tab spec, an addition (`Since`), so class B. OptionsComposeMaster 3 rewords the `lockIsPreview` *Lock frame* tooltip. `grep -rn 'lockIsPreview\|LOCK_PREVIEW' core settings modules tests --include='*.lua'` finds nothing: PrettyChat has no movable frame and no *Lock frame* row (its roster row's Sim mode checkbox column reads none), so no suite or smoke row pins the old sentence.
- **Skin.** SkinEUI 5 hands EllesmereUI's `Checkbox` the caller's `borderInset` and `hover`. PrettyChat offers the `eui` source (`core/SkinSetup.lua:172`) but calls no `S.Checkbox` of its own (`grep -rn 'S.Checkbox' core settings modules --include='*.lua'` is empty); its checkboxes are the library's settings rows, which reach the change on the copy (class A).

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` finds no site.

### Blockers

None.

## 3h Span

The Step 3h listing (horizon 2026-08-25) prints `v1.131.1`: `ae11af6` (RV-1311, the 2026-12-12 hotfix sweep) vendored it and wrote no bundle. One consolidated span bundle is written beside this one: `docs/revendor/2026-12-13-v1.131.1-v1.131.1/`.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` gives line 49, directly under the provenance line, kept as written: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high (12 Open Iconic names). No `LibKa0s sounds:` line, read as none. The tag's library-drawn set grows by `minimise` and `expand`, but only for a host that passes `HeaderButtons` a `spec.minimize`, which PrettyChat (no window of its own) does not; the frame picker draws no catalog art. Nothing in this range draws a new name here. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), so the owner's in-client smoke stays the backstop.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds `tests/test_libka0s.lua:558` (info.tga), `tests/test_skin_preview.lua:223` (eye.tga) and `tests/test_mediasetup.lua:75-101`, all narrowed to declared names by earlier re-vendors. No blocker.

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing: no dead stub mirror.
