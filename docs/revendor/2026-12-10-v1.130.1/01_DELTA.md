Delta: LibKa0s v1.130.0 -> v1.130.1

Recorded for the re-vendor commit, before the copy. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools` (tag object `871239e8`, commit `0fb3ee3e`). `git -C ../LibKa0s ls-remote --tags origin v1.130.1` prints `871239e8... refs/tags/v1.130.1`, so the tag is pushed and this is an ordinary re-vendor, not a refresh. The run is a workflow subagent on `feat/2026-12-10-side-findings`, following Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.13.1) non-interactively. The subagent decides on the owner's behalf. It makes no GitHub writes: a decline worth filing would be recorded in this bundle instead.

## Step 0 pre-flight

Run over the roster in `../WowAddonStandards/standards/ADDONS.md`. For this addon the newest single-tag bundle is `docs/revendor/2026-12-09-v1.130.0`, whose line 1 reads `Delta: LibKa0s v1.129.0 -> v1.130.0`. The provenance line before its re-vendor commit `cb13b3d` named v1.129.0, so the check reads `ok` and no base correction is owed.

Fourteen siblings print `MISMATCH` with an empty `vendored-before` and git's `fatal: Needed a single revision`. Each of them already holds a `2026-12-10-v1.130.1` bundle folder, but no commit yet rolls its provenance line to v1.130.1: these are the same re-vendor running in those repos at this moment, with the commit not landed. That is an artifact of the timing, not a misstated base, and it is not this addon's to correct. The other rows (LibKa0sSkinTester, MultiMeters, QuickComms, RangeMaster, CharacterLedger, TradeCraft, WhatGroup) read `ok`.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` prints `48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0 (MIT).` before the roll.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `cb13b3d`, whose `CLAUDE.md` names v1.130.0. `git log --format='%h %s' cb13b3d..HEAD -- CLAUDE.md` prints nothing. The two agree.
- Payload check: `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit`, diffed against `libs/LibKa0s` and `tests/_kit` with `diff -rq`. The only lines are `Only in <claimed>/LibKa0s/media/icons` (the undeclared icons the last prune removed) and `Only in <claimed>/LibKa0s/media/sounds: callout` (no `LibKa0s sounds:` line, which reads as none). The kit matches. So the payload is v1.130.0, and the base is **v1.130.0**.
- Range: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` lists 4 commits: `0fb3ee3e` (the release record), `8fbfb952` (v1.130.1), `67f4cb8f` (kit revision 74) and the merge `97540632`. `git -C ../LibKa0s diff --stat v1.130.0 v1.130.1` reports 22 files changed. Under the two payload folders only `testkit/README.md`, `testkit/framework.lua` and `testkit/run-automated-tests.sh` move. No tag lies between the two.

## 3b/3c Per-file minors (old = this addon, new = v1.130.1)

The claimed tag (v1.130.0) and the actual minors agree: `grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` lists the v1.130.0 set (Core 21, Options 41, OptionsWidgets 48, Skin 19, Slash 24 and so on).

The 3c loop over the tag's `LibKa0s/LibKa0s.xml` prints `old` equal to `new` on every one of its 113 files. **No LibStub minor moves.** No file is new, none is removed and none is behind, so there is no cross-major skew. No `NEEDS_*` floor rises. This matches the tag's CHANGELOG v1.130.1 *Versions in this block* line: "every file at its v1.130.0 minor, and the test kit at revision **74**. No payload file changes".

## 3d Diffs

Before the copy:

- `diff -r --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` and `diff -rq <extract>/LibKa0s libs/LibKa0s`: the only lines are `Only in <extract>/LibKa0s/media/icons…` and `Only in <extract>/LibKa0s/media/sounds: callout`. That is the declaration working, not a fork. Content and bytes are otherwise clean.
- `diff -rq --strip-trailing-cr <extract>/testkit tests/_kit` and the byte diff both list `README.md`, `framework.lua` and `run-automated-tests.sh`, the three files kit revision 74 changed.

Neither payload has an `Only in libs/LibKa0s` or an `Only in tests/_kit` line, so nothing is deleted.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'` finds the same ten majors as the v1.130.0 bundle: Core (`core/CoreSetup.lua:41`), DebugLog (`core/DebugLogSetup.lua:69`, `core/SkinSetup.lua:300`, `settings/Panel.lua:145`), Env (`core/EnvSetup.lua:60`), Launcher (`core/LauncherSetup.lua:99`), Lifecycle (`core/LifecycleSetup.lua:69`), Media (`core/MediaSetup.lua:42`), Skin (`core/SkinSetup.lua:79`), Options (`settings/OptionsSetup.lua:17`), Schema (`settings/Schema.lua:626`) and Slash (`settings/Schema.lua:735`, `settings/Slash.lua:164`). The DebugLog lookup in `settings/Panel.lua` sits at line 145 now (118 in the last bundle), because the B1 adoption added lines above it. It is the same site.

No major moved, so none is both moved and consumed.

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua` reads 73 -> **74**. Both payloads are copied whole in one commit, so the pairing rule (kit revision 11 or newer with LibKa0s v1.9.0 or newer, in the same commit) holds by construction. `grep -rnE 'KIT_VERSION|Kit\.VERSION' tests --include='*.lua' | grep -v _kit` finds no suite pinning the revision, so there is nothing to re-pin.

## 3g Contract delta

No consumed major moved a minor (3c intersected with 3e is empty), so there is no library API document to diff. The one contract that moved is the kit's: `docs/api/testkit/version-74-docs.md` (header *Supersedes* row, and *What changed*) says that `run-automated-tests.sh`'s perf suite now counts and tables a scenario row with more than five columns when every field after the count is a number, and that "A five-column table renders byte for byte as before". `ls tests/perf.lua` fails here, because PrettyChat has no perf harness under its recorded `performance-§12` exemption (`docs/ARCHITECTURE.md:66`), so the runner's perf suite is skipped and the changed predicate never runs.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` finds no site.

### Blockers

None.

## 3h Span

The Step 3h listing (horizon 2026-08-25) prints nothing: `vendored.txt` and `recorded.txt` both hold 80 tags, and every tag this addon vendored has a bundle. No span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` gives line 49, directly under the provenance line, kept as written. It names 12 icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high. There is no `LibKa0s sounds:` line, which reads as none. The tag's `docs/releasing.md` section *Library-drawn icons are the host's to declare* is unchanged from v1.130.0 (the section `diff` is empty), and nothing in this range draws a new catalog name. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), so the owner's in-client smoke stays the backstop. The client payload is byte-identical to v1.130.0, though, so this re-vendor owes no new smoke row.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds the same four sites as last time: `tests/test_libka0s.lua:558` (`info.tga`, declared), `tests/test_skin_preview.lua:223` (`eye.tga`, declared), `tests/test_mediasetup.lua:75` (name list only) and `tests/test_mediasetup.lua:101` (declared names only). No change is owed.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds none.

## README

`grep -n -i 'bundles\|LibKa0s' README.md` finds no provenance line, only the credits sentence at line 106. All 12 declared names are Open Iconic, the same set as before, so the credits are unchanged.

## After the copy

- `cp -r <extract>/LibKa0s/. libs/LibKa0s/` and `cp -r <extract>/testkit/. tests/_kit/` ran first. Then `diff -r --strip-trailing-cr` and `diff -rq` of both payloads against the extract came back empty, content and bytes, before the prune. Nothing inside `libs/` or `tests/_kit/` was deleted by hand.
- A first extract sat in a scratch folder another process cleared during the copy, so its diffs failed with `No such file or directory`. The extract was taken again from the tag into a fresh folder, both payloads were copied again whole, and the clean diffs above come from that second copy.
- The provenance line rolled to v1.130.1 at `CLAUDE.md:48`. The icons line under it (`:49`) is unchanged, and no provenance split was needed.
- `lua <extract>/tools/prune-icons.lua .` removed the undeclared icon files and the 362 callout sound files the copy restored. A second run printed `12 icon(s) declared; kept 14 file(s), removed 0` and `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 0`. After the prune `git status` shows nothing under `libs/`, so the shipped payload is byte-identical to v1.130.0's. Under `tests/_kit/` the three changed kit files are the only difference.
- README credits are unchanged: all 12 declared names are Open Iconic.

### Docs naming the bundled version as current

These moved to v1.130.1:

- `docs/ARCHITECTURE.md:406` (the vendored list)
- `docs/debug.md:14` (the DebugLog set is unchanged; only the tag moves)
- `docs/module-map.md:186` (the XML load order is unchanged)
- `docs/testing.md:22` and `:141` (kit revision 74)

Lines that record the release a feature arrived in stay as written, for example "LibKa0s v1.130.0" for `O.RefuseInCombat` and OptionsFlow 4 in `docs/settings-panel.md`, `docs/ARCHITECTURE.md:246`, `docs/module-map.md:285` and `docs/testing.md:48`. No smoke row is added, because nothing that loads in the client changed.

### Gate

- `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 74 files. `.luacheckrc` excludes `libs` and the vendored kit, and the seams this addon owns (`core/`, `settings/`) are inside the checked set.
- `ka0s-bounded lua tests/run.lua`: 736 passed, 0 failed, 1 skipped (737), including `tests/test_vendor_sync.lua`.
- `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua`: the same.
- `ka0s-bounded python3 -m pytest -q tools/seeds`: 21 passed.

The count did not move (736 before and after), so `docs/test-cases.md` and the README `Tests` badge stay at 736.
