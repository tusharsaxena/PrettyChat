Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK of Ka0sAddonsCommonTasks pre-release remediation round 2
(`feat/2026-12-25-pre-release-remediation-2`). A non-interactive run: the owner pre-approved taking the
pre-release check's remediations. The run adopts no new surface and files no GitHub issue.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-24-v1.141.0/01_DELTA.md` line 1 states `v1.140.1 -> v1.141.0`. The provenance
line before the v1.141.0 re-vendor named v1.140.1. Result: `ok`, so no base correction is needed.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 49: Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.141.0 (MIT).

Before the copy, `diff -rq --strip-trailing-cr` of both payloads against
`git -C ../LibKa0s archive v1.141.0 LibKa0s testkit` printed only `Only in <extract>` lines: the icons
and the `callout` sound pack this addon does not declare, and the eight Forever-only files
(payload-matches). Base: **v1.141.0**.

    git -C ../LibKa0s log --oneline v1.141.0..v1.142.0
    -> 19 commits, PIL-COV-LK / PIL-BLD-LK (723da3cb .. 5c3c73b7), the library's settings coverage pass
    git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit
    -> Callout.lua 53, CalloutSettings.lua 22, Feed.lua 8, FeedInput.lua 12, FeedModel.lua 7,
       Toast.lua 59, WaypointArrow.lua 25, WaypointArrowSettings.lua 17
       (8 files, 177 insertions, 26 deletions; testkit unchanged)

Tag v1.142.0 is pushed (`git ls-remote --tags origin v1.142.0` -> `fbbd6953 refs/tags/v1.142.0`;
commit `5c3c73b7`).

## 3b. Actual version

The vendored minors matched v1.141.0 file for file (payload-matches above), so the claim and the
bytes agree.

## 3c. Per-file minor delta

    Callout.lua                old: Callout-1.0 8        new: 9
    CalloutSettings.lua        old: SETTINGS_MINOR 7     new: 8
    Feed.lua                   old: Feed-1.0 5           new: 6
    FeedInput.lua              old: INPUT_MINOR 3        new: 4
    FeedModel.lua              old: MODEL_MINOR 9        new: 10
    Toast.lua                  old: Toast-1.0 5          new: 6
    WaypointArrow.lua          old: WaypointArrow-1.0 5  new: 6
    WaypointArrowSettings.lua  old: SETTINGS_MINOR 3     new: 4

Every other file listed by the tag's `LibKa0s.xml` stays at its v1.141.0 minor. No file is new and
no file was removed. No cross-major skew.

## 3d. Both diffs

Before the prune, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` and the same for
`testkit` against `tests/_kit` printed nothing: content clean. After the prune the only differences
are the undeclared icons and sound pack and the eight Forever-only files, and
`tests/test_vendor_sync.lua` passes.

## 3e. Consumption map

The addon's own Lua (outside `libs/` and `tests/`) looks up Slash, Schema, Options and Stepper. No
addon file looks up `LibKa0s-Callout-1.0`, `LibKa0s-Feed-1.0`, `LibKa0s-Toast-1.0` or
`LibKa0s-WaypointArrow-1.0`.

## 3f. Kit revision

    Kit.VERSION = 81 (tag) / 81 (vendored)

The kit revision is unchanged. Both payloads still move together because they are copied whole.

## 3g. Contract delta

Every major that moved (Callout, Feed, Toast, WaypointArrow) is unconsumed here. Each change is
additive and defaults to the old draw (the tag's `CHANGELOG.md` `## v1.142.0`). No `__Attach*` site
hands any of them a member. **Blockers: none.**

## 3h. Unrecorded vendored tags

Every tag vendored since the store's first bundle has a bundle, so no span bundle is needed.

## 3i. Icon declaration

Kept unchanged (no new catalog name drawn):
`LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move,
reset, settings, volume-high.` The provenance line ends its line, so no split is needed.

## 3j. Tests assuming the whole icon folder

As at v1.141.0, only `tests/prose_waivers.lua:26` (a comment) and `tests/test_libka0s.lua` (opens the
declared `info.tga`) match. Both are narrowed to declared names. No blocker.

## 3k. Forever declaration

`LibKa0s forever: no.` (kept). `PrettyChat.toc` loads `libs\LibKa0s\LibKa0s.xml` and has no
`LibKa0sForever.xml` line, and none is needed. The tag's `tools/prune-icons.lua` reads the line and
removed the tag's list: ForeverDB.lua, ForeverDBCreatures.lua, ForeverDBLoad.lua, ForeverDBSpots.lua,
GatherNodes.lua, Recipes.lua, RecipesForever.lua and LibKa0sForever.xml.
