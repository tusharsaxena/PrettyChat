Delta: LibKa0s v1.133.0 -> v1.134.0

Recorded for the re-vendor commit. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools` (tag object `e977ef52`, commit `a7d4b3a8`). `git -C ../LibKa0s ls-remote --tags origin v1.134.0` prints nothing: the tag is local and unpushed, and this addon has never carried it, so this is a first re-vendor of the tag, not a refresh. The run is a workflow subagent (item FF-1 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`) on `feat/2026-12-15-fade-fold-marker`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0) non-interactively. There is no owner interview: the run's plan (calls C1-C8) decides the adoption.

## Step 0 pre-flight

The newest single-tag bundle is `docs/revendor/2026-12-14-v1.133.0`, whose line 1 reads `Delta: LibKa0s v1.132.0 -> v1.133.0`, and its re-vendor commit `f538b8b` (RV133-PC) rolled the provenance line from v1.132.0. The check reads `ok`.

## 3a Base

- `CLAUDE.md:48` read `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.133.0 (MIT).` before the roll.
- `git log -1 -- libs/LibKa0s tests/_kit` gives `f538b8b` (RV133-PC), whose `CLAUDE.md` names v1.133.0. The two agree.
- Payload check: `git -C ../LibKa0s archive v1.133.0 LibKa0s testkit`, diffed with `diff -rq --strip-trailing-cr` against `libs/LibKa0s` and `tests/_kit`: only the `Only in <claimed>/LibKa0s/media…` lines (undeclared icons and the sounds). The base is **v1.133.0**.
- Range: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0` lists `dad7f028` (LK-FOLD), `0605e005` (LK-FADE), `c3d7a6a8` (LK-REV), `fda63234`, `c80e28ef` and `a7d4b3a8` (LK-REL), plus the v1.133.0 docs commit `dae90103` and the merge `c0f12ea0`. `git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s testkit tools` reports 15 files, 932 insertions and 44 deletions. No tag lies between the two.

## 3b/3c Per-file minors

| File | v1.133.0 | v1.134.0 |
|---|---|---|
| `WidgetsFade.lua` | (new) | `FADE_MINOR` 1 |
| `WidgetsCopyWindow.lua` | `COPY_MINOR` 8 | 9 |
| `WidgetsHeader.lua` | `HEADER_MINOR` 5 | 6 |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR` 8 | 9 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR` 13 | 14 |
| `DebugLog.lua` | `MINOR` 24 | 25 |
| `ExportWindow.lua` | `WINDOW_MINOR` 1 | 2 |
| `PerfPanel.lua` | `PANEL_MINOR` 14 | 15 |
| `SimPanelRender.lua` | `RENDER_MINOR` 7 | 8 |
| `IconBrowser.lua` | `BROWSER_MINOR` 4 | 5 |
| `WaypointArrow.lua` | `MINOR` 4 | 5 |

Produced by Step 3c's loop over the tag's `LibKa0s.xml`. Every other file keeps its v1.133.0 minor. One file is added (`WidgetsFade.lua`, after `WidgetsFramePick.lua` in the XML), none removed, no `NEEDS_*` floor rises, no cross-major skew. This matches the CHANGELOG v1.134.0 *Versions in this block* line.

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` lists the eleven moved files, `LibKa0s.xml` and `Only in <extract>/LibKa0s: WidgetsFade.lua` (plus the `Only in <extract>/LibKa0s/media…` lines, the declaration working); the kit lists `README.md`, `framework.lua` and `mock_base.lua`. After the copy and before the prune, both content diffs and both byte diffs are empty. Nothing is deleted.

## 3e Consumption map

Consumed majors (`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` outside `libs/` and `tests/`): Core, DebugLog (`core/DebugLogSetup.lua`, `core/SkinSetup.lua`, `settings/Panel.lua`), Env, Launcher, Lifecycle, Media, Options, Schema, Skin, Slash. Of the moved majors, DebugLog and Options are consumed. Widgets is not looked up by this addon's own code at the base; FF-2 of this run adopts it for the fade config (`W.RegisterFade`).

## 3f Kit revision

`Kit.VERSION` 75 -> 76 (`grep -n 'Kit.VERSION'`). Revision 76's `mock_base.lua` sets `LIBKA0S_FADE_MODE = "instant"`. Both payloads are copied whole in one commit, so the pairing rule holds by construction.

## 3g Contract delta

Read `docs/api/DebugLog/version-25.17.2.6-docs.md` against `version-24.17.2.6-docs.md`, and `docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2-docs.md`. Two contract moves under unchanged signatures reach this addon:

- **`D:IsShown()` is logical** (DebugLog minor 25): false from the start of a fade-out. PrettyChat reads it in the `state.debugConsole` row's `get` (`settings/Schema.lua`), the skin picker eye's `isShown` (`core/SkinSetup.lua`) and the diagnostics `ui:` line (`modules/Diagnostics.lua`). Each wants the logical answer (the checkbox clears when the window starts to go), so none changes.
- **`D:Show()` on a console already shown is a no-op**, as in the client. `tests/test_schema.lua`'s *a session-only write refreshes the panel* counted four General refreshes, one of which was the repo mock's `Show` re-firing `OnShow` on a console a previous case had left open. The case now closes the console first, so the Show is a real transition; the count stays four. Fixed in the re-vendor commit.
- **The Options stub must carry `FadeRows`**: `tests/test_surface_parity.lua` (*the Options stub carries the whole live surface*) failed on the new `O.FadeRows` member. The degraded stub in `settings/OptionsSetup.lua` gains `FadeRows`, answering an empty list in this commit. Fixed in the re-vendor commit.

No suite pins `KIT_VERSION` or a `MODULES` minor (`grep -rn "KIT_VERSION\|MODULES" tests --include='*.lua' | grep -v _kit` finds nothing).

### Blockers

The two test-side items above (the Options stub member and the console-show count), both fixed in the FF-1 commit.

## 3h Span

No tag between v1.133.0 and v1.134.0, and v1.133.0 has its bundle. No span bundle is owed.

## 3i Icon declaration

`CLAUDE.md:49` keeps its fourteen names. Neither the fader nor the fold's marker draws a catalog icon. The tag's prune removed every sound file (no `LibKa0s sounds:` line) and no icon: `kept 0 file(s), removed 362` is its sounds line, and `git status` shows no change under `libs/LibKa0s/media/icons`.

## 3j Whole-folder icon tests

None new.
