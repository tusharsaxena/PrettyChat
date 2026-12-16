Delta: LibKa0s v1.134.0 -> v1.135.0

Recorded for the re-vendor commit. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools` (tag object `9a7e646f`, commit `ec4c6d03`). `git -C ../LibKa0s ls-remote --tags origin v1.135.0` prints nothing: the tag is local and unpushed, and this addon has never carried it, so this is a first re-vendor of the tag, not a refresh. The run is a workflow subagent (item R8B-RV1 of Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`) on `feat/2026-12-16-owner-feedback-r8b`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2) non-interactively. There is no owner interview: the run's grip brief (`plan-data/grip-brief.md`) decides the adoption.

## Step 0 pre-flight

The newest single-tag bundle is `docs/revendor/2026-12-15-v1.134.0`, whose line 1 reads `Delta: LibKa0s v1.133.0 -> v1.134.0`, and its re-vendor commit `4597b32` (FF-1) rolled the provenance line from v1.133.0. The check reads `ok`.

## 3a Base

- `CLAUDE.md:48` read `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.134.0 (MIT).` before the roll.
- `git log -1 -- libs/LibKa0s tests/_kit` gives `4597b32` (FF-1), whose `CLAUDE.md` names v1.134.0. The two agree.
- Payload check: `git -C ../LibKa0s archive v1.134.0 LibKa0s testkit`, diffed with `diff -rq --strip-trailing-cr` against `libs/LibKa0s` and `tests/_kit`: only the `Only in <claimed>/LibKa0s/media…` lines (undeclared icons and the sounds). The base is **v1.134.0**.
- Range: `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0` lists `c6f27cd2` (R8B-LK1), `07386942` and `ec4c6d03` (R8B-LK2), plus the merge `a4124ae9`. `git -C ../LibKa0s diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit tools` reports 4 files, 103 insertions and 41 deletions. No tag lies between the two.

## 3b/3c Per-file minors

| File | v1.134.0 | v1.135.0 |
|---|---|---|
| `Core.lua` | `MINOR` 21 | 22 |
| `Widgets.lua` | `MINOR` 32 | 33 |
| `WidgetsHeader.lua` | `HEADER_MINOR` 6 | 7 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR` 3 | 4 |

Produced by Step 3c's loop over the tag's `LibKa0s.xml`. Every other file keeps its v1.134.0 minor. No file is added or removed, no `NEEDS_*` floor rises, no cross-major skew. This matches the CHANGELOG v1.135.0 *Versions in this block* line.

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` lists the four moved files (plus the `Only in <extract>/LibKa0s/media…` lines, the declaration working); the kit diff is empty in both modes. After the copy and before the prune, both content diffs and both byte diffs are empty. Nothing is deleted.

## 3e Consumption map

Consumed majors (`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` outside `libs/` and `tests/`): Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Schema, Skin, Slash, Widgets. Of the moved majors, Core, Widgets and Options are consumed.

## 3f Kit revision

`Kit.VERSION` 76 -> 76 (`grep -n 'Kit.VERSION'`): the kit did not move. Both payloads are copied whole in one commit regardless.

## 3g Contract delta

Read the tag's CHANGELOG block `## v1.135.0 — 2026-12-16`, `docs/releasing.md` step 8's v1.135.0 paragraph, and `docs/api/Core/version-22.3-docs.md` against `version-21.3-docs.md`.

- **`MakeResizable` without `isLocked` is minor 21's.** PrettyChat calls `MakeResizable` nowhere (`grep -rn MakeResizable core modules settings` finds nothing); the debug console's grip is the library's own and the console has no lock, so it is unchanged.
- **`W.Footer` gives a hidden grip's corner back.** PrettyChat builds no footer.
- **The *Lock frame* tooltip sentence moved.** PrettyChat composes no *Lock frame* row (it is frameless: no `lockFrame` in `settings/`), and no suite quotes the old sentence (`grep -rn "Stop the frame being dragged" tests` finds nothing).
- **Re-pins.** No suite pins Core 21, Widgets 32, WidgetsHeader 6 or OptionsComposeMaster 3 (`grep -rnE "MINOR|KIT_VERSION" tests --include='*.lua' | grep -v _kit` finds no minor pin of these files).
- **Core stub and `SyncResizeGrips`.** `core/CoreSetup.lua`'s degraded arm stubs the addon's own `NS`/`Util` seam, not the Core library table, and `tests/test_surface_parity.lua` compares it against the live arm's `NS` surface (`coreSurface`), not against `LibKa0s-Core-1.0`'s manifest. So nothing is owed: the gate below is green without a stub member.

### Blockers

None.

## 3h Span

No tag between v1.134.0 and v1.135.0, and v1.134.0 has its bundle. No span bundle is owed.

## 3i Icon declaration

`CLAUDE.md:49` keeps its fourteen names. v1.135.0 adds no icon. The tag's prune removed every sound file (no `LibKa0s sounds:` line) and no icon: `kept 0 file(s), removed 362` is its sounds line, and `git status` shows no change under `libs/LibKa0s/media/icons`.

## 3j Whole-folder icon tests

None new.
