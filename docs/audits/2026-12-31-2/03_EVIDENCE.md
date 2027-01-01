# 03: Evidence (Ka0s Pretty Chat)

**Run date:** 2026-12-31, second run, on `a0683b2`. Every census starts from `git ls-files`. "Authored Lua" means
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`. "The load list" is the TOC's 26 authored `.lua` files.

## E1. Gates

```
$ ka0s-bounded luacheck .                                     0 warnings / 0 errors in 77 files
$ ka0s-bounded lua tests/run.lua --jobs 4                     818 passed, 0 failed, 1 skipped, 819 total (4 shards)
$ KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua --jobs 4
                                                              818 passed, 0 failed, 1 skipped, 819 total (4 shards)
$ ka0s-bounded lua tests/perf.lua                             19 checks, 0 over (factor 2)
$ ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
                                                              pass, 0 warnings, 65823 NLOC, 1945 functions, max CCN 15
$ python3 -m pytest -q -p no:cacheprovider tools/seeds        21 passed
$ lua tests/run.lua --list | diff docs/test-cases.md -        (empty, CR stripped)
```

The skip is the diagnostics contract's opt-out case, which does not apply here.

The newest bundle, `docs/automated-tests/20261226-134644/`, measured `ddeeee2` for 2.2.0, 61 commits behind HEAD.
The checkpoint is the release. Drift since: no function over CCN 15; `settings/Panel.lua` 1158 to 1171 and
`tests/test_panel_categories.lua` 1135 to 1200 lines; no file entered the band.

Two ceilings in `tests/perf.lua` were raised since `29fd129`, each with its reason beside it: `tabCurrency` bytes
187,700 to 191,600, and `reportDiagnostics` bytes 271,700 to 296,600, api 69 to 80, lines 62 to 71.

## E2. Vendored payload

Compared with LibKa0s `v1.152.0` (commit `dab58d1d`), the tag root `CLAUDE.md:49` names. `git ls-remote --tags
origin 'v1.152*'` in `../LibKa0s` prints that tag, so it is published.

```
$ diff -rq <tag>/LibKa0s libs/LibKa0s | grep -v media/icons
Only in <tag>: ForeverDB.lua, ForeverDBCreatures.lua, ForeverDBLoad.lua, ForeverDBSources.lua,
  ForeverDBSpots.lua, ForeverDBStore.lua, GatherNodes.lua, LibKa0sForever.xml, Recipes.lua, RecipesForever.lua
Only in <tag>/media/sounds: callout
$ diff -rq <tag>/testkit tests/_kit          (empty)
```

`LibKa0s forever: no.` leaves out the first ten, and no `sounds` line means no pack. Under `media/icons` nothing
differs, nothing extra is present, and the 14 declared icons are all there. The two-listing re-vendor check: 103 tags vendored,
none unrecorded.

## E3. Line endings and packaging

The `line-endings-§7` byte count over the whole tracked set, with no exclusion: 0 of 1151 files disagree with
the pin (`.gitattributes:26`, `* text=auto eol=crlf`; the carve-outs at `:36-37`). The `.pkgmeta` entry checks
print nothing.

## E4. The disabled state, and PC-120

Registrations over the load list, and where they are undone:

```
modules/Override.lua:253   traceWatch(true, NS.Util.SafeRegisterEvents(combatWatcher, WATCH_EVENTS, nil, NS.RejectedEvents))
modules/Override.lua:249   combatWatcher:UnregisterAllEvents()
```

- No `hooksecurefunc`, `HookScript` call, `OnUpdate`, ticker or message is used. The four `RegisterCallback` calls
  (`core/PrettyChat.lua:80-83`) are AceDB's profile callbacks, which are setup.
- The two `C_Timer.After(0, ...)` calls (`settings/Panel.lua:820`, `settings/Profiles.lua:161`) redraw the
  settings page, which `slash-commands-§7` lets survive.

A headless probe through `tests/loader.lua`:

```
end of OnEnable (fresh profile):  picker false   console false
after the idle moment:            picker true    console true    sample pending true    timers 1
disabled:                         picker nil     console false   sample pending false   timers 0   registrations 0
```

While disabled, the bare `/pc`, `help`, `config`, `version`, `debug`, `diagnostics`, `debug diagnostics`, `get`,
`set`, `list`, `reset`, `profile` and `disable` each answered normally. `test` and `skin` each printed the one
refusal line. The addon stayed stood down throughout.

**PC-120.** The same loader, a store with no notice record, the notice claimed by another addon, and the addon
disabled after login but before the idle moment:

```
idle job ran: true   stood down: true   skinNotice: nil -> 1   SavedVariables writes: 1
```

The path, each line quoted as it stands:

- `core/PrettyChat.lua:326`: `queueFirstRunPicker()`, in `OnEnable`, with no check on the latch.
- `core/PrettyChat.lua:269`: `Stepper.WhenIdle(NS.FIRST_RUN_IDLE_KEY, function() NS.MaybeShowSkinPicker(true) end)`.
- `core/SkinSetup.lua:455`: `local frame, why = NS.MaybeShowSkinNotice()`.
- `libs/LibKa0s/OptionsSkinPickerQueue.lua:325`: `O.SkinNotice(nil, store, true)`, the stood-down branch.
- `core/SkinSetup.lua:422`: `if g then g.skinNotice = v end`.

Why the suite is green: `tests/test_disabled.lua:172` runs the job before each case's disable, and
`tests/test_skin_picker.lua:117` (*disabled before the idle moment, the queued ask shows nothing*) checks only what is
shown. `disabled/4b` pins the combat retry, not this job.

Ka0s Range Master had the same finding (RM-26, Medium). Its fix returns while stood down, before the library is asked.

## E5. The conformance suite, step by step

| Step | Case in `tests/test_disabled.lua` | Verdict |
|---|---|---|
| 1 baseline | *disabled/1*, non-empty asserted | met |
| 2 the seam | the `disable` helper, `NS.Schema.Set` | met |
| 3 registrations | *disabled/3*, by count and by name, `-- red under:` | met |
| 4 timers | *disabled/4*, *4b*, *4c* | met for its baseline; PC-120 adds a case |
| 5 frames | *disabled/5*, the picker and console by name | met |
| 6 unconditional fires | *disabled/6*, reach asserted at 1 per event, `-- red under:` | met for the watcher's events |
| 7 slash surface | the six *disabled/7* cases | met |
| 8 launcher | *disabled/8*, shown set, live *Enabled*, grayed entries | met |
| 9 re-enable | both *disabled/9* cases | met |
| 10 the latch | the three *disabled/10* cases, both orders, `-- red under:` | met |

## E6. PC-119

- `README.md:48`: "Write your version in **New**. The **Preview** box updates as you type."
- `settings/Panel.lua:513`: `previewInput:SetText(rendered or tostring(err))`, inside the refresh, which renders the
  stored value.
- `settings/Panel.lua:459`: `newInput:SetCallback("OnEnterPressed", function(_, _, value)`, the only write.

## E7. Save boxes

`grep -nE '"EditBox"|InputBoxTemplate|OnEditFocusLost|OnEnterPressed|SaveBox|DropSaveDrafts'` over the load list finds
the three AceGUI boxes (`settings/Panel.lua:439`, `:456`, `:467`), the one `OnEnterPressed`, two comments, the skin stub's
member list and two hidden schema rows. No save box.

## E8. Issue store

`gh issue list --state all`: open #2, #3, #6, #19 and #24. #25 is CLOSED with `bug`, `state:untriaged`,
`severity:low`. #24 is open with `state:untriaged`. #5's newest comment is from 2026-10-01, before the port.

## E9. Checks with nothing to file

- The `performance-§12` sweep's command prints 47 lines in 13 files, equal line for line to `docs/performance-sweep.md`.
- Over the load list: no atlas or `SetTexCoord` call, no direct `MakeCloseButton` call past the one wrapper
  (`core/CoreSetup.lua:162-163`), no chat send, no `WOW_PROJECT_*` or `GetBuildInfo` read, no ForeverDB read, no
  strata or level call, no `LSM30_*`, no `Ka0s_` message.
- Both quirks blocks were compared as text with the fetched `client-quirks.md` and `forever-quirks.md`: each is
  contained word for word.
- In the live docs, `path:line` citations stand only in the sweep's printed output.
- `README.md` holds no numbered list, no font credit and no bundled-library inventory.
