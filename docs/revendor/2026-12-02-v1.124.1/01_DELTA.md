Delta: LibKa0s v1.124.0 -> v1.124.1

Recorded for the re-vendor commit, before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools` (commit 2189d2e0, tag pushed). Run under Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`, item RV1241-PC: Steps 0 to 4 and 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive. The release adds no surface, so Steps 5 to 7 have nothing to work on and this bundle has no 02 to 04.

## Step 0 pre-flight

Newest single-tag bundle `docs/revendor/2026-12-01-v1.124.0`, line 1 `Delta: LibKa0s v1.113.0 -> v1.124.0`; the provenance line before its re-vendor commit `185c2ab` named v1.113.0: `ok`. No base correction is owed.

## 3a Base

- `grep -n 'Bundles' CLAUDE.md` -> `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).` before the roll.
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = `185c2ab` (RV124-PC), whose CLAUDE.md names v1.124.0. They agree.
- Range: `git -C ../LibKa0s log --oneline v1.124.0..v1.124.1` is 6 commits (two of them the SD124-LK docs sync and its merge). `git -C ../LibKa0s diff --stat v1.124.0 v1.124.1 -- LibKa0s testkit`: 8 files changed, 63 insertions, 18 deletions.

## 3b/3c Per-file minors (old = this addon, new = v1.124.1)

Claimed (v1.124.0) and actual minors agree. Moved:

```
WidgetsDragPlace.lua   1 -> 2
Feed.lua               3 -> 4
FeedModel.lua          5 -> 6
FeedRow.lua            4 -> 5
FeedRowFit.lua         1 -> 2
FeedInput.lua          2 -> 3
FeedPreview.lua        1 -> 2
Callout.lua            6 -> 7
```

Version keys: Widgets 31.4.7.18.3.8.8.7.3.2.2, Feed 4.6.5.2.3.2, Callout 7.1.1.6. No file added or removed; `LibKa0s.xml` is unchanged. No cross-major skew.

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` lists exactly the eight files above, plus the undeclared icons and the `media/sounds/callout` packs the last prune removed. `<extract>/testkit` against `tests/_kit` prints nothing. No `Only in libs/LibKa0s` or `Only in tests/_kit` line.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`: Core (`core/CoreSetup.lua:41`), DebugLog (`core/DebugLogSetup.lua:69`, `core/SkinSetup.lua:299`, `settings/Panel.lua:101`), Env (`core/EnvSetup.lua:60`), Launcher (`core/LauncherSetup.lua:98`), Lifecycle (`core/LifecycleSetup.lua:68`), Media (`core/MediaSetup.lua:42`), Skin (`core/SkinSetup.lua:79`), Options (`settings/OptionsSetup.lua:17`), Schema (`settings/Schema.lua:611`), Slash (`settings/Schema.lua:720`, `settings/Slash.lua:163`). Unchanged from the v1.124.0 bundle. None of the three moved majors (Widgets, Feed, Callout) is looked up by this addon.

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua`: 68 -> 68. Both payloads are copied whole in one commit.

## 3g Contract delta

The moved files change only their private `finite` number readers, which now ask `issecretvalue` before comparing (the hotfix for the WidgetsDragPlace 1 secret compare; LibKa0s CHANGELOG v1.124.1). No member is added, removed or reshaped, and no `NEEDS_*` floor rises. `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds no host-supplied member. Tests pinning an exact minor or version key of Widgets, WidgetsDragPlace, Feed or Callout: none (`tests/test_harness.lua:88` asserts only a positive MINOR). No blocker.

## 3h Span

The Step 3h listing (horizon 2026-08-25) prints nothing: every tag this addon vendored has a bundle. No span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 48, directly under the provenance line, kept as written (12 names: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high). No `LibKa0s sounds:` line, which reads as none. The release touches no icon.

## 3j Tests that assume the whole icon folder

No icon changed in the range, and the v1.124.0 bundle's listing found no test opening an undeclared file. No change owed.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: none.

## After the copy

- `cp -r <extract>/LibKa0s/. libs/LibKa0s/` and `cp -r <extract>/testkit/. tests/_kit/`; then `diff -r --strip-trailing-cr` and `diff -rq` of both payloads against the extract were empty (content and bytes), before the prune.
- Provenance line rolled to v1.124.1 at `CLAUDE.md:47`; the icons line under it is unchanged.
- `lua <extract>/tools/prune-icons.lua .` removed the 5828 undeclared icon files and the 362 callout sound files the copy restored; a second run printed `12 icon(s) declared; kept 14 file(s), removed 0` and `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 0`. After the prune the only payload difference from the extract is under `media/icons` and `media/sounds`. README credits unchanged.
- Gate: `ka0s-bounded luacheck .` 0 warnings / 0 errors in 72 files; `ka0s-bounded lua tests/run.lua` 712 passed, 0 failed, 1 skipped (713); `KA0S_KIT_CLIENT=forever` the same; `python3 -m pytest -q tools/seeds` 21 passed. The kit's `test_layout_cap` (the 1500-line cap) is green.
