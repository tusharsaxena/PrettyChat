Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK of Ka0sAddonsCommonTasks run `feat/2026-12-24-pre-release-remediation`. A non-interactive
run: the owner pre-approved taking this command's own recommendations; no GitHub issue is filed here.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.1/01_DELTA.md` line 1 states `v1.140.0 -> v1.140.1`; the provenance
line at the parent of the v1.140.1 re-vendor commit (`3a5d450^`) named v1.140.0. Result: `ok`. No base
correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 49: Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).

The last payload commit (`3a5d450`, LN-RV2) left the line at v1.140.1. Before the copy,
`diff -rq --strip-trailing-cr` of both payloads against `git archive v1.140.1 LibKa0s testkit` showed
only `Only in <extract>` lines for the declared-pruned icons and sounds and the eight Forever-only
files (payload-matches). Base: **v1.140.1**.

    git -C ../LibKa0s log --oneline v1.140.1..v1.141.0
    -> 93ce128f LK-TOY-REC: v1.141.0's release record (...)
       e26471e9 LK-TOY-REL: v1.141.0
       efb3c099 LK-TOY-1: ForeverDB.IsToy (ForeverDB 11), with the world-to-map peel (...)
       df4c0da9 Merge branch 'feat/2026-12-23-load-notices' (...)
    git -C ../LibKa0s diff --stat v1.140.1 v1.141.0 -- LibKa0s testkit
    -> LibKa0s/ForeverDB.lua | 313 +-, LibKa0s/ForeverDBSpots.lua | 324 + (new),
       LibKa0s/LibKa0sForever.xml | 1 +

Tag v1.141.0 is pushed (`git ls-remote --tags origin v1.141.0` -> `10822a12 refs/tags/v1.141.0`;
commit `93ce128f`).

## 3b. Actual version

The vendored minors matched v1.140.1 file for file (payload-matches above). No claim/fact disagreement.

## 3c. Per-file minor delta

    ForeverDB.lua       old: ForeverDB-1.0 10   new: 11
    ForeverDBSpots.lua  old: (absent)           new: SPOTS_MINOR 1 (new file)

Every other file listed by the tag's `LibKa0s.xml` is at its v1.140.1 minor. Both moved files load only
through `LibKa0sForever.xml`, which this addon's TOC does not list. No cross-major skew.

## 3d. Both diffs

Before the prune: `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` and the same for
`testkit` vs `tests/_kit` printed nothing (content clean). After the prune `git status` shows no change
under `libs/` or `tests/_kit/`: the shipped payload is byte-identical to the v1.140.1 one, because every
file that moved in this range is a Forever-only file this addon prunes.

## 3e. Consumption map

No addon file (outside `libs/` and `tests/`) looks up `LibKa0s-ForeverDB-1.0`; the only lookup is the
library's own `DebugLogDiagnostics.lua:342`, guarded with `true` and absent here.

## 3f. Kit revision

    Kit.VERSION = 81 (tag) / 81 (vendored)

Unchanged. Both payloads still move together (copied whole).

## 3g. Contract delta

The majors that moved (ForeverDB, ForeverDBSpots) are not consumed by this addon. No `__Attach*` member
is affected. **Blockers: none.**

## 3h. Unrecorded vendored tags

Every tag vendored since the store's first bundle has a bundle. No span bundle.

## 3i. Icon declaration

Kept unchanged (decided: no new catalog name drawn):
`LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move,
reset, settings, volume-high.` Provenance line ends its line; no split.

## 3j. Tests assuming the whole icon folder

    grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
    -> tests/prose_waivers.lua:26 (comment), tests/test_libka0s.lua:546-558 (opens declared info.tga)

Both narrow to declared names. No blocker.

## 3k. Forever declaration

`LibKa0s forever: no.` (kept). `grep -rnE 'ForeverDB|Recipes|GatherNodes'` over addon Lua outside
`libs/` and `_kit/` finds only `GlobalStrings/*.lua` string values ("Recipes"), not library members.
`grep -n LibKa0s PrettyChat.toc` -> line 35 `libs\LibKa0s\LibKa0s.xml`; no `LibKa0sForever.xml` line,
none to add. The tag's list (pruned by `tools/prune-icons.lua`, which reads the line):
ForeverDB.lua, ForeverDBCreatures.lua, ForeverDBLoad.lua, ForeverDBSpots.lua, Recipes.lua,
RecipesForever.lua, GatherNodes.lua, plus LibKa0sForever.xml itself.
