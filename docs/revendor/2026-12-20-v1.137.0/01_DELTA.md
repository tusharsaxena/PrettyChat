Delta: LibKa0s v1.135.0 -> v1.137.0

Recorded for the re-vendor commit. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit tools` (tag object `19be9735`, commit `3a37d229`). `git -C ../LibKa0s ls-remote --tags origin v1.137.0` prints nothing: the tag is local and unpushed, and this addon has never carried it, so this is a first re-vendor of the tag, not a refresh. v1.136.0 (pushed) lies inside the range; PrettyChat never vendored it, so it needs no record of its own. The run is a workflow subagent (item PL-RV-PrettyChat of Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, `M4_REVENDOR_STEP.md`) on `feat/2026-12-19-perf-loads-windows`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2) non-interactively: no interview, adoption deferred to PL-R-PrettyChat, no GitHub issues filed.

## Step 0 pre-flight

Run for this addon only (the run's other addons are other workers' items). The newest single-tag bundle is `docs/revendor/2026-12-16-v1.135.0`, whose line 1 reads `Delta: LibKa0s v1.134.0 -> v1.135.0`; its re-vendor commit `e0d785b` (R8B-RV1) rolled the provenance line from v1.134.0 (`git show e0d785b^:CLAUDE.md`). The check reads `ok`.

## 3a Base

- `CLAUDE.md:49` read `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0 (MIT).` before the roll.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `e0d785b` (R8B-RV1), whose `CLAUDE.md` names v1.135.0. The two agree. One later `CLAUDE.md` commit (`08e4028`, SD-FIN-09) left the line alone.
- Payload check: `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit`, diffed with `diff -rq --strip-trailing-cr` against `libs/LibKa0s` and `tests/_kit`: only `Only in <claimed>/LibKa0s/media…` lines (undeclared icons and the sound packs), and the kit matches. The base is **v1.135.0**.
- Range: `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0` (41 commits, 39 without merges). `git -C ../LibKa0s diff --stat v1.135.0 v1.137.0 -- LibKa0s testkit tools` reports 33 files, 5520 insertions and 417 deletions.

## 3b/3c Per-file minors

Produced by Step 3c's loop over the tag's `LibKa0s.xml` (only the files that moved are listed; every other file keeps its v1.135.0 minor):

| File | v1.135.0 | v1.137.0 |
|---|---|---|
| `Stepper.lua` | (new) | `MINOR` 1 (new major `LibKa0s-Stepper-1.0`) |
| `ForeverDB.lua` | `MINOR` 6 | 8 |
| `ForeverDBCreatures.lua` | (new) | `CREATURES_MINOR` 2 |
| `ForeverDBLoad.lua` | (new) | `LOAD_MINOR` 1 |
| `VerdictScore.lua` | `SCORE_MINOR` 1 | 3 |
| `VerdictGear.lua` | `GEAR_MINOR` 2 | 4 |
| `FeedPreview.lua` | `PREVIEW_MINOR` 3 | 4 |
| `Skin.lua` | `MINOR` 19 | 20 |
| `Widgets.lua` | `MINOR` 33 | 34 |
| `WidgetsSearchBox.lua` | (new) | `SEARCH_MINOR` 1 |
| `WidgetsLoading.lua` | (new) | `LOADING_MINOR` 1 |
| `WidgetsVirtualList.lua` | (new) | `VLIST_MINOR` 1 |
| `DebugLog.lua` | `MINOR` 25 | 26 |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR` 17 | 18 |
| `DebugLogTiming.lua` | (new) | `TIMING_MINOR` 1 |
| `Options.lua` | `MINOR` 41 | 42 |
| `OptionsTabbed.lua` | `TABBED_MINOR` 3 | 4 |
| `OptionsScroll.lua` | `SCROLL_MINOR` 13 | 14 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR` 14 | 15 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR` 3 | 4 |
| `OptionsMedia.lua` | `MEDIA_MINOR` 5 | 6 |
| `IconBrowserSources.lua` | `MINOR` 1 | 2 |
| `IconBrowser.lua` | `BROWSER_MINOR` 5 | 6 |

Seven files are new; none is removed; no `NEEDS_*` floor rises; no cross-major skew (3b's grep of the vendored minors matched the v1.135.0 claim before the copy). This matches the CHANGELOG v1.136.0 and v1.137.0 *Versions in this block* lines.

## 3d Diffs

After the copy and before the prune, `diff -rq --strip-trailing-cr` and `diff -rq` of `<extract>/LibKa0s` against `libs/LibKa0s`, and of `<extract>/testkit` against `tests/_kit`, are all empty. No `Only in libs/LibKa0s` line: nothing is deleted outside the prune.

## 3e Consumption map

Consumed majors (`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` outside `libs/` and `tests/`): Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Schema, Skin, Slash, Widgets. Of the moved majors, DebugLog, Options, Skin and Widgets are consumed; Stepper, ForeverDB, Verdict, Feed and IconBrowser are not.

## 3f Kit revision

`Kit.VERSION` 76 -> 78 (`grep -n 'Kit.VERSION'`). Both payloads are copied whole in one commit (the pairing rule). The kit adds `perf_budget.lua`, `foreverdb_loads.lua` and the suite `test_foreverdb_loads.lua`.

## 3g Contract delta

Read the tag's CHANGELOG blocks `## v1.136.0 — 2026-12-18` and `## v1.137.0 — 2026-12-19` (each section's *What a consumer owes*), `docs/api/DebugLog/version-26.18.2.6.1-docs.md` (lines 25-74) and `docs/api/Options/version-42.5.48.4.7.2.9.19.4.2.4.22.4.14.7.5.8.9.15.4.1.2.6.2-docs.md` (lines 28-35). `grep -rn '__Attach' --include='*.lua'` outside `libs/` and `_kit/` finds no host-supplied member.

- **`lib.SearchBox` debounces `onChange`.** PrettyChat builds no search box (`grep -rn SearchBox` outside `libs/` and `_kit/` finds nothing). Not reached.
- **`Skin:Repaint` paints only shown frames.** PrettyChat calls no `Repaint` of its own and measures no hidden frame in an `OnLooksChanged` pass; the kit's `test_skin_switch` cases stay green on both profiles. Not reached.
- **Font preload idle, skin picker first open, kept tabs:** opt-in (`fontPreload`, `skinPickerWarm`, `keep`); not passed, so nothing moves.
- **`vendorInfo` / ForeverDB, Verdict scorer TTL:** not consumed.
- **Re-pins.** No suite pins a moved minor or `KIT_VERSION` (`grep -rnE "MINOR|KIT_VERSION" tests --include='*.lua' | grep -v _kit` finds only `test_harness.lua`'s positive-minor check).

### Blockers (fixed in the re-vendor commit, to get green)

1. **The kit's new suite must be declared** (CHANGELOG v1.137.0, *Frame-budget helpers and the ForeverDB load gate in the kit*). `tests/run.lua` gains `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }`; without it the suite inventory refuses to run. PrettyChat reads no ForeverDB, so its three cases pass with no allowlist row.
2. **Degraded stub parity** (`Kit.assertSurfaceParity`). The DebugLog stub in `core/DebugLogSetup.lua` gains `CancelReport` (answers 0), `OpenTimer` (a timer whose `Mark` and `Done` do nothing, `Done` answering nil), `TimingNote`, `Timings` (answers `{}`), `TimingSection` and `WatchLongFrames` (DebugLog doc lines 25-52, 67, 74). The Options stub in `settings/OptionsSetup.lua` gains `ViewSwitch` (runs the host's `fn(ctx)`) and `ForgetTabs` (a no-op) (Options doc lines 28-29, 35).
3. **A library-owned frame joined the registration census.** `ForeverDBLoad.lua` makes one frame for every copy at file load and registers `PLAYER_ENTERING_WORLD` on it (`lib.__loadFrame`), so `tests/test_disabled.lua` counted three registrations where the addon owns two (disabled/1, /3, /4, /6, /7 x2, /9 x2, /10 x2 failed). The suite already left out the Skin library's `__euiEventFrame` by identity; it now leaves out `LibKa0s-ForeverDB-1.0.__loadFrame` and `LibKa0s-Stepper-1.0.__idleFrame` / `__combatFrame` the same way (the Stepper frames are made only on a first job, which PrettyChat does not queue today). A registration on a frame of the addon's own is still counted.

## 3h Span

`vendored.txt` minus `recorded.txt` is empty: every tag this addon vendored has its bundle. No span bundle is owed.

## 3i Icon declaration

`CLAUDE.md:50` keeps its fourteen names (`chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high`), the next non-blank line after the provenance line. v1.137.0 adds no library-drawn icon PrettyChat wires. The tag's prune: `prune-icons: .: sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362` (every sound file, as at v1.135.0), and `git status` shows no change under `libs/LibKa0s/media/icons`. The owner's in-client smoke stays the backstop for a name the host forgot to declare.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` lists `test_libka0s.lua:558` (`info.tga`), `test_mediasetup.lua:101` (declared names only) and `test_skin_preview.lua:223` (`eye.tga`): each opens a declared icon only. Not a blocker.
