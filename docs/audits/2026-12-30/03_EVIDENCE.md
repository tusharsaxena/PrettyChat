# 03: Evidence (Ka0s Pretty Chat)

**Run date:** 2026-12-30, on `eb6d8ed`. Every census starts from `git ls-files`. "Authored Lua" means
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`.

## E1. Gates

```
$ ka0s-bounded luacheck .                                     0 warnings / 0 errors in 77 files
$ ka0s-bounded lua tests/run.lua --jobs auto                  785 passed, 0 failed, 1 skipped, 786 total (16 shards)
$ KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua --jobs auto
                                                              785 passed, 0 failed, 1 skipped, 786 total (16 shards)
$ ka0s-bounded lua tests/perf.lua                             19 budget checks, 0 over
$ ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
                                                              pass, 0 warnings, 63781 NLOC, 1849 functions, max CCN 15
$ python3 -m pytest -q tools/seeds                            21 passed
```

The newest bundle, `docs/automated-tests/20261226-134644/`, measured `ddeeee2` for 2.2.0. HEAD is 21 commits
later, which is expected: the checkpoint is the release.

## E2. Vendored payload

Compared with the LibKa0s `v1.150.0` tag, the tag `CLAUDE.md:49` names
("Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.150.0 (MIT)."):

```
$ diff -rq <tag>/LibKa0s libs/LibKa0s | grep -v media/icons
Only in <tag>: ForeverDB.lua, ForeverDBCreatures.lua, ForeverDBLoad.lua, ForeverDBSources.lua,
  ForeverDBSpots.lua, ForeverDBStore.lua, GatherNodes.lua, LibKa0sForever.xml, Recipes.lua, RecipesForever.lua
Only in <tag>/media/sounds: callout
$ diff -rq <tag>/testkit tests/_kit          (empty)
```

`LibKa0s forever: no.` declares the first ten away, and no `sounds` line declares the pack. No `differ` line
anywhere, icons included.

## E3. Line endings and packaging

The `line-endings-§7` byte count over the whole tracked set, with no exclusion: 0 of 1085 files disagree with
the pin. The two `.pkgmeta` checks print nothing. The re-vendor two-listing check: 100 tags vendored, none
unrecorded.

## E4. The disabled state

Scope: the TOC-derived load list, 26 authored files.

```
modules/Override.lua:252   traceWatch(true, NS.Util.SafeRegisterEvents(combatWatcher, WATCH_EVENTS, nil, NS.RejectedEvents))
modules/Override.lua:248   combatWatcher:UnregisterAllEvents()
```

- `modules/Override.lua:332-344`, `PrettyChat.StandDown`: cancels the notice retry, the report and the
  sample, re-applies (which puts every original back) and hides the picker.
- No `hooksecurefunc`, `OnUpdate`, ticker or message in the load list.
- A headless probe on a fresh profile: the console the picker's eye opened is shown before the disable and
  hidden after it. A console the player opened stays up (see *Checked and not filed* in `02`).
- `/pc skin` and `/pc test` each refuse on one line (`tests/test_disabled.lua:499`, `:426`).

## E5. PC-104, the ten drifts

| Where | What it says | What the tree says |
|---|---|---|
| `docs/ARCHITECTURE.md:413` | "v1.145.0" | `CLAUDE.md:49`: v1.150.0 |
| `docs/testing.md:24`, `:154` | "kit revision 82, LibKa0s v1.145.0"; "v1.145.0 (kit revision 82)" | `tests/_kit/framework.lua:20`: `Kit.VERSION = 84` |
| `docs/testing.md:24` and the list under it | no `degradation.lua` | `git ls-files tests/_kit` lists `tests/_kit/degradation.lua` |
| `docs/testing.md:9` | "the ten adopted LibKa0s seams" | twelve distinct `LibStub("LibKa0s-…")` majors in the load list; `docs/ARCHITECTURE.md:415` says twelve |
| `docs/debug.md:14` | "DebugLog 27 … DebugLogWindow 6 … is the vendored set, from LibKa0s v1.138.0" | `libs/LibKa0s/DebugLog.lua:61`: 28; `libs/LibKa0s/DebugLogWindow.lua:88`: 7 |
| `docs/performance-sweep.md:61-63` | `settings/Panel.lua` 788, 791, 792 | the re-run prints 809, 812, 813; still 47 lines in 13 files |
| `docs/ARCHITECTURE.md:351` | "last re-taken in PCS-1's commit, 2026-12-08" | `docs/performance-sweep.md:8`: "last re-taken on 2026-12-20" |
| `modules/Override.lua:48-49` | "there is no tests/perf.lua, by exemption" | `tests/perf.lua` is tracked and runs |
| `.luacheckrc:46`, `:149` | "The FIVE that remain"; "core/PrettyChat.lua:75 registers it" | four `212/self` stanzas (`:131`, `:144`, `:153`, `:162`); the registration is `core/PrettyChat.lua:84-85` |
| `docs/settings-panel.md:9`, `:17` | the *Window* text covers fades only; "`Window` (3)", "15" | a probe over `Schema.AllRows()` counts General/Window 4, and 4 + 4 + 8 = 16; `docs/settings-panel.md:180` documents the fourth row |

Drift sweep scope: the live tracked `.md` files and comments of authored Lua. The frozen stores, `libs/` and
`tests/_kit/` were left out.

## E6. PC-115, the documentation map

```
$ git ls-files docs/pre-release-checklist
docs/pre-release-checklist/2026-12-26/00_SUMMARY.md
docs/pre-release-checklist/2026-12-26/01_CHECKLIST.md
docs/pre-release-checklist/2026-12-26/02_OWED.md
docs/pre-release-checklist/2026-12-26/03_VERSION.md
docs/pre-release-checklist/2026-12-26/facts.json
$ grep -n 'pre-release-checklist' docs/ARCHITECTURE.md      (nothing)
```

`docs/ARCHITECTURE.md:269`: "generated directories are named once each and never enumerated per run". The
list there names audits, reviews, automated-tests, revendor, superpowers, seed-research, test-sim and
settings-rework. Every live `.md` otherwise has exactly one row.

## E7. PC-116, the conformance suite

| Step | Asserted at | Verdict |
|---|---|---|
| 1 | `tests/test_disabled.lua:201` | met |
| 2 | the seam, in the suite's `disable` helper | met |
| 3 | `:216` | met, falsified at `:217` |
| 4 | `:237`, `:252`, `:273` | met |
| 5 | `:296-318` | **partial**: `t.truthy(wasShown[f], …)` and `t.truthy(#F_off < #F_on, …)` |
| 6 | `:322` | met, falsified at `:323` |
| 7 | `:386`, `:426`, `:461`, `:485`, `:499`, `:529` | met |
| 8 | `:553-583` | **partial**: panel, menu, live *Enabled*, zero writes, no refusal; no shown-frame count, no grayed entry |
| 9 | `:587`, `:597` | met |
| 10 | `:620`, `:644`, `:664` | met, falsified at `:621` |

The probe counted 156 shown flags before the disable and 145 after. The remaining 145 include the client's
own frames and font objects, and child regions whose parent is hidden, so the fix names the windows the addon opened
rather than asserting an empty set.

`tests/test_launcher_skin_entry.lua:57`: `t.eq(b.enabled, false, "but grayed, as the disabled gate refuses …")`.

## E8. PC-117, the login frame

- `core/PrettyChat.lua:287`: `if NS.MaybeShowSkinPicker then NS.MaybeShowSkinPicker() end`, in `OnEnable`.
- `core/SkinSetup.lua:379`: `return O.SkinPicker(NS.SkinPickerSpec())`, with `preview = NS.SkinPreview` at `:347`.
- A probe that loads the addon on a fresh profile and fires no timer:

```
sample pending: true    console shown: true    pickerSeen: false
shown at the end of the login frame: 155    timers: 1
```

So the picker, the console and the collected sample exist before the next frame, and one stepper is armed to
write the lines. `docs/performance.md` records that the writing was moved out of the login frame on purpose.
- `../KickCD/core/KickCD.lua:101-107` queues the same ask through `Stepper.WhenIdle`.
- `libs/LibKa0s/Stepper.lua:462` is the vendored `WhenIdle`.

## E9. Issue store

`gh issue list --state all`: 26 issues, open #2, #3, #6, #19 and #24. #25 is CLOSED with labels `bug`,
`state:untriaged`, `severity:low`. The closed `state:will-not-do` issues decline optional majors or MAYs, or
have a register row, so none owes a new one.

## E10. Greps with nothing to file

Over the load list: no `UIPanelCloseButton`, atlas or `SetTexCoord` call, no game icon art, no `S.Card`, no
chat send, no bare `WOW_PROJECT_*`, no ForeverDB read. The quirks blocks were compared as text with
`client-quirks.md` and `forever-quirks.md` at `2a41941`; each is contained verbatim.
