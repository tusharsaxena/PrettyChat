Delta: LibKa0s v1.149.0 -> v1.150.0

Step `libka0s` of the pre-release run of 2026-12-30. The payload comes from the tag:
`git -C ../LibKa0s archive v1.150.0 LibKa0s testkit tools`.

## Base

`grep -n '[Bb]undles' CLAUDE.md` names v1.149.0, and so does `CLAUDE.md` at `da6ca18`, the last commit that touched either
payload (`git log -1 -- libs/LibKa0s tests/_kit`). The provenance before it was v1.148.0, which is the base the
`2026-12-29-v1.149.0` bundle states, so nothing needs correcting. Every tag this addon vendored has its bundle, so no span
bundle is owed.

## Payload before the copy

`diff -rq` of the v1.149.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons and sounds and the ten
Forever files are missing here. Nothing had forked.

## Per-file minors

`diff -rq` of the two tags' `LibKa0s/` folders names one file.

| File | Old | New | Here |
|---|---|---|---|
| `ForeverDBCreatures.lua` | 5 | 6 | Pruned under `forever: no` |

So `libs/LibKa0s/` is byte for byte what it was.

## Test kit

Revision 83 to 84 (`grep -n 'Kit.VERSION' tests/_kit/framework.lua`). `degradation.lua` holds a ForeverDB stub's
`RecipeTaught` to nil. This addon has no ForeverDB stub, and no suite here pins the kit revision.

## Majors this addon looks up

Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Schema, Skin, Slash, Stepper, Widgets. None of them moved.

## Blockers

None. The one major that moved (ForeverDB) is not looked up here. The suites that open files under `media/icons/`
(`tests/test_libka0s.lua:558`, `tests/test_mediasetup.lua:101`, `tests/test_skin_preview.lua:284`) name declared icons only.

## Declarations

- **Icons:** the line is kept, fourteen Open Iconic names. No file that draws one moved.
- **Forever:** `no.` is kept. `grep -rnE 'ForeverDB|Recipes|GatherNodes'` outside `libs/` and `tests/_kit/` finds only game
  strings in `GlobalStrings/`, a comment in `tests/run.lua` and the load frame `tests/test_disabled.lua` excludes. No TOC
  names `LibKa0sForever.xml`.
- **Sounds:** no line, so none.
- **Dead mirrors:** none (`grep -rn '__releaseChrome'`).
