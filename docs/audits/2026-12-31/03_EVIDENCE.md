# 03: Evidence (Ka0s Pretty Chat)

**Run date:** 2026-12-31, on `29fd129`. Every census starts from `git ls-files`. "Authored Lua" means
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`.

## E1. Gates

```
$ ka0s-bounded luacheck .                                     0 warnings / 0 errors in 79 files
$ ka0s-bounded lua tests/run.lua --jobs 4                     801 passed, 0 failed, 1 skipped, 802 total (4 shards)
$ KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua --jobs 4
                                                              801 passed, 0 failed, 1 skipped, 802 total (4 shards)
$ ka0s-bounded lua tests/perf.lua                             19 checks, 0 over (factor 2)
$ ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
                                                              pass, 0 warnings, 65438 NLOC, 1919 functions, max CCN 15
$ python3 -m pytest -q tools/seeds                            21 passed
$ lua tests/run.lua --list | diff docs/test-cases.md -        (empty, CR stripped)
```

The newest bundle, `docs/automated-tests/20261226-134644/`, measured `ddeeee2` for 2.2.0, 39 commits behind HEAD.
The checkpoint is the release. Drift since then: no function over CCN 15; `settings/Panel.lua` 1158 to 1174 and
`tests/test_panel_categories.lua` 1135 to 1134 lines; no file entered the band.

## E2. Vendored payload

Compared with LibKa0s `v1.151.1` (local tag, commit `9c69504`), the tag root `CLAUDE.md` names:

```
$ diff -rq <tag>/LibKa0s libs/LibKa0s | grep -v media/icons
Only in <tag>: ForeverDB.lua, ForeverDBCreatures.lua, ForeverDBLoad.lua, ForeverDBSources.lua,
  ForeverDBSpots.lua, ForeverDBStore.lua, GatherNodes.lua, LibKa0sForever.xml, Recipes.lua, RecipesForever.lua
Only in <tag>/media/sounds: callout
$ diff -rq <tag>/testkit tests/_kit          (empty)
```

`LibKa0s forever: no.` declares the first ten away, and no `sounds` line declares the pack. Under `media/icons` every
declared icon is present and nothing differs. `git ls-remote --tags origin 'v1.151*'` in `../LibKa0s` prints
nothing, so the tag is not pushed. The two-listing re-vendor check: 102 tags vendored, none unrecorded.

## E3. Line endings and packaging

The `line-endings-§7` byte count over the whole tracked set, with no exclusion: 0 of 1133 files disagree with
the pin (`.gitattributes:26`, `* text=auto eol=crlf`; both shebang carve-outs at `:36-37`). The `.pkgmeta`
entry checks print nothing.

## E4. The disabled state, measured again

Scope: the TOC-derived load list, 26 authored files.

```
modules/Override.lua:252   traceWatch(true, NS.Util.SafeRegisterEvents(combatWatcher, WATCH_EVENTS, nil, NS.RejectedEvents))
modules/Override.lua:248   combatWatcher:UnregisterAllEvents()
```

- No `hooksecurefunc`, `HookScript`, `OnUpdate`, ticker or message is used. The three `RegisterCallback` calls
  (`core/PrettyChat.lua:79-81`) are AceDB's profile callbacks, which are setup.
- The two `C_Timer.After(0, …)` calls (`settings/Panel.lua:829`, `settings/Profiles.lua:161`) are
  settings-surface redraws, which `slash-commands-§7` lets survive.
- A headless probe on a fresh profile, with the combat-scoped visibility stored:

```
OnEnable end:  picker true   console true   sample pending true    timers 1
disabled:      picker false  console false  sample pending false   timers 0   events registered 0
```

- The same probe sent, while disabled: the bare `/pc`, `help`, `config`, `version`, `debug`, `diagnostics`,
  `debug diagnostics`, `get`, `set`, `list`, `reset` and `disable`. Each answered normally. `test` and `skin` each
  printed the one refusal line. The addon stayed disabled throughout.

## E5. PC-119, the README's Preview claim

- `README.md:48`: "Write your version in **New**. The **Preview** box updates as you type."
- `settings/Panel.lua:528`: `previewInput:SetText(rendered or tostring(err))`, inside `refresh()`, which renders
  `NS.Schema.Get(formatPath)`, the stored value.
- A probe through `tests/save_box_bench.lua`:

```
typed;   preview unchanged: true
entered; preview unchanged: false   CHANGED |cff1eff00Sample|r
```

- `docs/smoke-tests.md:429` (PANEL-36) expects "orange edge, lit **Save**, the Preview unchanged" after typing.
- `git log -S'updates as you type' -- README.md`: last written in `b8681d9`, 2026-12-12.
- No line of `## Usage` names Enter or the Save button.

## E6. PC-104, what is left

| Where | What it says | What the tree says |
|---|---|---|
| `modules/Override.lua:48-49` | "there is no tests/perf.lua, by exemption" | `tests/perf.lua` is tracked and runs |
| `.luacheckrc:46`; `tests/test_lintconfig.lua:21` | "The FIVE that remain"; "the five that remain are receivers" | four `212/self` stanzas (`.luacheckrc:131`, `:144`, `:153`, `:162`); `:117`: "is now off in four" |
| `.luacheckrc:149` | "core/PrettyChat.lua:75 registers it BY NAME" | `core/PrettyChat.lua:84`: `self:RegisterChatCommand("pc", "OnSlashCommand")` |
| `docs/performance-sweep.md:40` | "forty-seven lines across thirteen files" | the page's own command prints 49 in 14: `tests/save_box_bench.lua:79` and `:101` are new, and `settings/Panel.lua` 809, 812, 813 are now 825, 828, 829 |

Sweep scope: the 24 live `.md` files and the comments of the authored Lua and `.luacheckrc`. The frozen stores,
`libs/` and `tests/_kit/` were left out. In the live docs, no in-repo `path:line` citation stands outside the
sweep's printed output.

## E7. PC-116, the conformance suite

| Step | Asserted at | Verdict |
|---|---|---|
| 1 | `tests/test_disabled.lua:201` | met |
| 2 | the seam, in the suite's `disable` helper (`:196`) | met |
| 3 | `:216` | met, falsified at `:217` |
| 4 | `:237`, `:252`, `:273` | met |
| 5 | `:296-318` | **partial**: `t.truthy(wasShown[f], …)` and `t.truthy(#F_off < #F_on, …)` |
| 6 | `:322` | met, falsified at `:323`; `__fireUnconditional` asserted at 1 per event |
| 7 | `:386`, `:426`, `:461`, `:485`, `:499`, `:529` | met |
| 8 | `:553-583` | **partial**: panel, menu, live *Enabled*, zero writes, no refusal; no shown-frame check, no grayed entry |
| 9 | `:587`, `:597` | met |
| 10 | `:620`, `:644`, `:664` | met, falsified at `:621` |

The probe counted 155 shown flags before the disable and 145 after. The rest are the client's own frames, font
objects and children of hidden windows, so the fix names the windows the addon opened.
`tests/test_launcher_skin_entry.lua` pins the grayed entry outside the suite.

## E8. PC-117, the login frame

- `core/PrettyChat.lua:290`: `if NS.MaybeShowSkinPicker then NS.MaybeShowSkinPicker() end`, in `OnEnable`.
- `core/SkinSetup.lua:379`: `return O.SkinPicker(NS.SkinPickerSpec())`, with `preview = NS.SkinPreview` at `:347`.
- The E4 probe's first line: picker, console and collected sample exist at the end of `OnEnable`.
- `../KickCD/core/KickCD.lua:105-106` queues the same ask through `Stepper.WhenIdle`.
- `libs/LibKa0s/Stepper.lua:462` is the vendored `WhenIdle`.

## E9. Issue store

`gh issue list --state all`: 26 issues, open #2, #3, #6, #19 and #24. #25 is CLOSED with labels `bug`,
`state:untriaged`, `severity:low`. The closed `state:will-not-do` issues decline optional majors or MAYs, or
have a register row, so none owes a new one.

## E10. Greps with nothing to file

Over the load list: no atlas or `SetTexCoord` call, no game icon art, no direct `MakeCloseButton` call past the
one wrapper (`core/CoreSetup.lua:162-163`), no chat send, no `WOW_PROJECT_*` or `GetBuildInfo` read, no ForeverDB
read, no strata or level call, no `LSM30_*`, no `Ka0s_` message. The quirks blocks were compared as text with
`client-quirks.md` and `forever-quirks.md` at `2a41941`; each is contained verbatim. The standard's `master`
holds no `options-ui-§36` (`git grep '§36' master -- standards` is empty); its branch
`feat/2026-12-31-save-boxes` does.
