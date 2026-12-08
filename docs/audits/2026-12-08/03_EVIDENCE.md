# 03 — Evidence (Ka0s Pretty Chat)

**Run date:** 2026-12-08 · **Standard:** v2.127.0 (sibling checkout `969d90b`) · **HEAD:** `11af0e6`, clean.

Every citation below was re-read in the tree at `11af0e6` before it was written, and the cited text is
quoted beside it. Every count was produced by the command printed with it, and that command's
**scope** is stated. Commands ran from the repo root. Lint and the suite ran through
`~/.claude/dev-copilot/bin/ka0s-bounded`.

---

## E1 — Standard source and repo kind

```
$ git -C ../WowAddonStandards status --porcelain          # (empty)
$ git -C ../WowAddonStandards rev-parse HEAD
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
$ git -C ../WowAddonStandards ls-remote origin refs/heads/master
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f	refs/heads/master
$ head -1 ../WowAddonStandards/standards/STANDARDS.md
# Ka0s WoW Addon Standard (v2.127.0, 2026-12-07)
$ dev-copilot-profile
profile=wow
kind=addon
```

`standards/ADDONS.md:34` reads: `| Ka0s Pretty Chat | ../../PrettyChat/ | https://github.com/tusharsaxena/PrettyChat | Retail · Forever | Enabled | console (the debug console, filled with /pc test sample lines) | none |`.

## E2 — Lint

```
$ ka0s-bounded luacheck .
Total: 0 warnings / 0 errors in 72 files          (exit 0)
```

Scope: `.luacheckrc:20-27` has `exclude_files = { "Libs", "libs", "GlobalStrings", "docs/audits", "docs/reviews", "tests/_kit/" }`.
`tests/` is linted. There is no top-level `ignore`. `.luacheckrc:29` reads "NO TOP-LEVEL `ignore`, and
none is coming back". The 72 files are the 100 tracked authored Lua files less the 28 in `GlobalStrings/`
and less `tests/_kit/`: `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/|GlobalStrings/)' | wc -l` prints **72**, and `diff` against the file list luacheck printed is empty. (`GlobalStrings/` holds 28 tracked `.lua`: the dump plus 27 chunks.)

## E3 — Headless suite, both kit profiles

```
$ ka0s-bounded lua tests/run.lua                         (exit 0)
712 passed, 0 failed, 1 skipped, 713 total
$ KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua (exit 0)
712 passed, 0 failed, 1 skipped, 713 total
$ lua tests/run.lua --list | diff --strip-trailing-cr - docs/test-cases.md   # (empty: inventory current)
```

The one skip: `diagnostics contract: an addon that opts out lands the report and leaves logging off — this addon keeps the default …`.
`README.md:7` reads `![Tests](https://img.shields.io/badge/Tests-712%2F712_passing-green)`. That matches
the inventory, which counts passes and lists the skip separately (`testing-§5`).

## E4 — Vendored LibKa0s, at the tag `CLAUDE.md` names

- `CLAUDE.md:47` reads `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
- `CLAUDE.md:48` reads `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.`
- `grep -n 'Bundles \[LibKa0s\]' README.md` finds nothing. There is no `LibKa0s sounds:` line.

```
$ git -C ../LibKa0s archive v1.124.1 LibKa0s testkit | tar -x -C $S/lk
$ diff -r $S/lk/LibKa0s libs/LibKa0s | grep -v media/icons
Only in $S/lk/LibKa0s/media/sounds: callout
$ diff -r $S/lk/LibKa0s libs/LibKa0s | grep media/icons | grep -v "^Only in $S"   # (empty)
$ diff -r $S/lk/testkit tests/_kit                                                # (empty, exit 0)
$ ls libs/LibKa0s/media/icons
CREDITS.txt LICENSE-open-iconic.txt chevron-down.tga chevron-up.tga clear.tga close.tga confirm.tga
copy.tga eye.tga info.tga move.tga reset.tga settings.tga volume-high.tga
```

Reading of the output:
- The `callout` line is the undeclared sound pack, which is compliant.
- Every icon line is `Only in <LibKa0sRepo>`, which means undeclared icons, also compliant.
- The 12 declared icons are present, along with Open Iconic's license.
- There is no #45 drift and no #48 partial vendoring.
- `tests/_kit/framework.lua:20` reads `Kit.VERSION = 68`.

## E5 — Line endings

```
$ tr -d '\r' < .gitattributes | grep -n '^\* text=auto eol=\(crlf\|lf\)$'
26:* text=auto eol=crlf
$ tr -d '\r' < .gitattributes | grep -nE '^\*\.(sh|py) text eol=lf$'
36:*.sh text eol=lf
37:*.py text eol=lf
$ tr -d '\r' < .gitattributes | grep -c ' binary$'
20
$ tr -d '\r' < .gitattributes | head -84 | diff - <canonical client-bound body, line-endings.md:164-247>
(empty — BODY-IDENTICAL; file is 84 lines, no tail)
$ <working-tree check (e), as printed in the agent brief: git ls-files -z | xargs -0 sh -c '…'>
0
$ git ls-files | wc -l
818
```

Scope: the whole tracked set, with no exclusions. The kit gate is `{ name = "test_eol", dir = "tests/_kit/" }` (`tests/run.lua:214`), and it is green.

## E6 — Complexity (sighted) and the record

```
$ ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle   (exit 0)
  complexity  pass  — 0 warnings (fun rate 0.00), 62016 NLOC / 1645 funcs, avg NLOC 7.2, avg CCN 2.1 (max 15) …
  record:  newest bundle 20261104-042351 measured f092704, 71 commit(s) behind HEAD
$ git rev-list --count f092704..HEAD
71
```

- `docs/automated-tests/20261104-042351/manifest.json` has `"release": null`, `git.dirty: false`, and in
  its complexity block `"maxCcn": 15, "nloc": 59910, "functions": 1604, "bandFiles": 0, "blindFiles": 0, "crashedFiles": 0`.
- The watch list in `docs/automated-tests/RESULTS.md` under *Functions `lizard` warned on* and *Files by
  `layout-§1` band* reads "None." under both, so there is no Accepted entry and no anti-pattern #53 case.
- `"release": "1.7.0"` is in `20261009-191724/manifest.json`. The release predates v2.87.0
  (`CHANGELOG.md`: "v2.87.0 (2026-10-23)"), so no `## Preview and simulation data` is owed.
- `tests/run.lua:224` declares `{ name = "test_lizard_sighted", dir = "tests/_kit/" }`.

## E7 — The stand-down census (PC-107, PC-114)

Scope: the TOC-derived load list. That is the 25 authored `.lua` files the root TOC lists, with no
`libs/` and no `tests/`.

```
$ loadlist | xargs grep -nE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent|RegisterCallback|EventRegistry|AddTooltipPostCall|hooksecurefunc|HookScript'
core/CoreSetup.lua:114-142   Util.SafeRegister* bodies and binds (wrappers; no subscription of their own)
core/PrettyChat.lua:70-72    self.db.RegisterCallback(self, "OnProfileChanged"|"OnProfileCopied"|"OnProfileReset", …)
modules/Override.lua:251     traceWatch(true, NS.Util.SafeRegisterEvents(combatWatcher, WATCH_EVENTS, nil, NS.RejectedEvents))
settings/Panel.lua:614       frame:HookScript("OnSizeChanged", function() fitTree(ctx) end)
$ loadlist | xargs grep -nE 'Unregister(All)?Events?|UnregisterMessage|UnregisterBucket|CancelTimer|CancelAllTimers|:Cancel\(|SetScript\("OnUpdate", *nil\)'
modules/Override.lua:247         combatWatcher:UnregisterAllEvents()
$ loadlist | xargs grep -nE 'C_Timer|NewTicker|NewTimer|ScheduleTimer|OnUpdate'
core/SkinSetup.lua:403-405  if why == "combat" and not noticeWaiting … _G.C_Timer.After(NOTICE_RETRY, function()
settings/Panel.lua:634      C_Timer.After(0, function() fitTree(ctx) end)
settings/Profiles.lua:161   C_Timer.After(0, redrawNextFrame)
```

How each hit was classified:
- **The watcher is compliant.** `modules/Override.lua` `PrettyChat:SyncCombatWatch` computes
  `local wanted = (not self:IsStoodDown()) and COMBAT_SCOPED[self:GetVisibility()] and true or false`
  and runs `combatWatcher:UnregisterAllEvents()` (`:247`) when it is not wanted.
- **The AceDB callbacks are compliant, by rule.** `slash-commands.md:226` reads: "The AceDB handle, the
  single write seam, and AceDB's `OnProfileChanged` / `OnProfileCopied` / `OnProfileReset` callbacks …
  The addon **MUST** re-evaluate the switch on those callbacks while disabled, which means it cannot drop
  them." That matches `core/PrettyChat.lua:106-107`
  (`NS.Lifecycle:Set(NS.HOLD_DISABLED, not self:IsAddonEnabled())`, `NS.Lifecycle:Reevaluate()`).
- **`settings/Panel.lua:614` is not a stand-down survivor.** It is a settings-surface layout hook. It is
  graded under `options-ui-§19` instead (E8, PC-112).
- **The skin-notice retry is PC-107.**
  - `core/SkinSetup.lua:379`: "In combat nothing is claimed; it asks again every NOTICE_RETRY seconds until combat ends."
  - `:380`: `local NOTICE_RETRY = 5`.
  - `:396-399`: `if NS.IsStoodDown and NS.IsStoodDown() then … O.SkinNotice(nil, noticeStore, true) … return nil, "standdown"`.
  - `:405`: `_G.C_Timer.After(NOTICE_RETRY, function()`.
  - `:388-391`: `local noticeStore = { … set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end, }`.
  - Library behavior, cited only to show what the stood-down branch reaches and not as addon code:
    `libs/LibKa0s/OptionsSkinPicker.lua:1342-1344` reads
    `if lib.__noticeClaimed and lib.__noticeClaimed >= v then store.set(v) return nil, "claimed" end`,
    reached before `if recordOnly then return nil, "standdown" end` (`:1345`).
  - Rule: `slash-commands.md:216`: "A callback that can fire after a stand-down **MUST** be armed on a
    cancelable timer … The skin notice's combat retry in the per-addon `core/SkinSetup.lua` … is the
    measured case … Those copies are audit debt, filed against this bullet."
- **The two `C_Timer.After(0)` calls are PC-114 (Info), not findings.** Both are settings-page layout
  passes. `settings/Profiles.lua:161` runs after a profile event that can itself stand the addon down.
  Neither body writes SavedVariables or prints. Classified as setup.

## E8 — Pooled-widget hook (PC-112)

- `settings/Panel.lua:611-614` reads `local frame = scroll.frame` /
  `if not ctx.__pcTreeHooked and frame and frame.HookScript then` / `ctx.__pcTreeHooked = true` /
  `frame:HookScript("OnSizeChanged", function() fitTree(ctx) end)`.
- `settings/Panel.lua:501` reads `local scroll = ctx.scroll`.
- Library context, not addon code: `libs/LibKa0s/Options.lua:808-816` reads
  `function O.EnsureScroll(ctx) if ctx.scroll then return ctx.scroll end … local scroll = AceGUI:Create("ScrollFrame") … ctx.scroll = scroll`.
- `grep -n 'OnRelease' settings/*.lua core/*.lua modules/*.lua` returns only `settings/Panel.lua:775`, a
  comment (`-- and AceGUI POOLS that group's frame. Without an OnRelease that hides the`).

## E9 — Diagnostics, debug sinks, launcher, skinning, layering (compliance)

**Diagnostics.**
- `grep -n '"diagnostics"' settings/*.lua core/*.lua` returns `settings/Slash.lua:82`
  (`{"diagnostics", L["Write a diagnostics report …"]`), `:548`
  (`if arg:match("^(%S*)") == "diagnostics" then`) and `core/DebugLogSetup.lua:184` (the stub's word
  match).
- The alias grep `grep -rniE '"(diag|dump|dx)"' settings core modules` is empty.
- `grep -n diagnosticsEnablesLogging core/*.lua` is empty, so the default holds.

**Library sinks.**
- `core/LauncherSetup.lua:168` reads `debug = function(tag, message) NS.Debug(tag, "%s", message) end,`
  and `:174` reads `debugAtEnable = function(tag, message) NS.DebugLog.DebugAtEnable(tag, "%s", message) end,`.
- `core/LifecycleSetup.lua:143`, `settings/Slash.lua:311` and `settings/OptionsSetup.lua:311` each pass a
  `debug` forwarder onto `NS.Debug`.

**Launcher.**
- `core/LauncherSetup.lua:148` reads `label = "Ka0s Pretty Chat",`.
- `:187` reads `isEnabled = function() return NS:IsAddonEnabled() end,`, and `:192` is `setEnabled`.
- There is no `isLocked`, `isTestMode` or `onTooltipShow`; `:198-205` explains why. That matches the
  ADDONS.md column `Enabled`.

**Report seam.** `settings/Panel.lua:154` reads
`NS.DebugLog:Report("Test", testTitle(filter), function(out) PrettyChat:Test(filter, out) end)`. The stub
has `Report` and `Serialize` (`core/DebugLogSetup.lua:163`, `:176`). `DevTools_Dump` has no hit.

**Skinning.**
- The literal grep
  `grep -rnE 'Set(TextColor|ColorTexture|VertexColor|BackdropColor|BackdropBorderColor|Gradient|Font|FontObject)\(' core modules settings`,
  outside `core/SkinSetup.lua`, is empty.
- `EllesmereUIDB` and `stockDefault` have no hit.
- `core/SkinSetup.lua:340` reads `preview = NS.SkinPreview,` and there is no `onPreview`. ADDONS.md says
  `console`.
- `settings/OptionsSetup.lua:168-178` stubs `AppearanceTab`, `AppearanceRows`, `SkinPicker`,
  `HideSkinPicker` and `SkinVerb`.

**Layering, close button, glyphs.**
- `SetFrameStrata`, `SetFrameLevel`, `SetToplevel` and `Raise` have no addon hit. `tests/test_layers.lua`
  pins the frameless shape.
- `MakeCloseButton(`: the addon hits are only `core/CoreSetup.lua:99` (the stub) and `:163`
  (`return lib.MakeCloseButton(parent, onClick, addonName)`).
- Non-ASCII literals (an em dash and `→` as `\226\134\146`) are vouched for by the kit's glyph guard
  (`test_glyphs`, green). Per `AUDIT.md`, that call is the guard's to make.

**Other greps.**
- `WOW_PROJECT_|GetBuildInfo` in `core modules settings defaults locales`: empty.
- `SendChatMessage|macrotext`: empty.
- `(Send|Register)Message\("Ka0s_`: empty, so the bus rule does not apply.
- `SettingsPanel|HideUIPanel|ToggleGameMenu|OpenToCategory`: only a comment (`core/PrettyChat.lua:293`).
- `media/logos/prettychat.logo.128.tga` header (`od -An -tu1 -N18`): byte 2 = `2`, bytes 12-15 =
  `128 0 128 0`, byte 16 = `32`.

## E10 — Re-vendor bundles (closes PC-103)

```
$ horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)      # 2026-08-25
$ <AUDIT.md's two-listing loop, verbatim, into vendored.txt / recorded.txt>
$ wc -l < vendored.txt ; wc -l < recorded.txt
78
78
$ grep -vxF -f recorded.txt vendored.txt          # (empty)
```

The newest bundles are `2026-12-01-v1.124.0` and `2026-12-02-v1.124.1`.

## E11 — Register rows, triggers and evidence ids

- The register is `docs/ARCHITECTURE.md:409-453`, holding the eight rows `:428`–`:435`.
- Evidence-id resolution (`grep -rl -- <id> docs/audits docs/reviews`):
  - `PC-49` → `docs/audits/2026-08-04/01_CURRENT_STATE.md`
  - `LIBKA0S-06` / `LIBKA0S-01` / `LIBKA0S-12` → `docs/audits/2026-08-04/03_EVIDENCE.md`
  - `PC-61` → `docs/audits/2026-09-07/`
  - `PC-52` → `docs/audits/2026-08-04/`
  - `PC-88`, `PC-83` → `docs/audits/2026-09-23/`
  - `PC-73` → `docs/audits/2026-09-08/02_DEVIATIONS.md`
  - `F-005` / `F-006` → `docs/reviews/2026-08-05/01_FINDINGS.md`
  - Issues #7, #9, #10 and #14 exist (E12).
- **The `options-ui-§15` row (PC-110).** `docs/ARCHITECTURE.md:435` has the trigger cell "An `options-ui`
  revision that names a place for host-owned page-wide acts, or `Test` moving off the panel entirely".
  The standard now says:
  - `options-ui.md:420`: "A one-shot test action (a sample line printed, a flow run once, a value held
    for a few seconds) MAY stay beside it as a verb or the composer's `leadButton`, but does not replace it."
  - `options-ui.md:434`: "It **MUST** be addon-wide. A setting of one instance stays on that instance's
    page, … and a one-shot act is the composer's `leadButton`, not an extra."
- **The `testing-§1` row.** `tests/_kit/loader.lua:36` reads `__newindex = function(_, k, v) _G[k] = v end,`.
- **The `options-ui-§6` row.** `libs/LibKa0s/OptionsFlow.lua:39` reads `local HALF = 0.5`.

## E12 — Issue store

```
$ gh issue list --state all --limit 200 --json number,title,state,labels
25 OPEN  bug,state:untriaged,severity:low  tests/run.lua: stale comments at lines 109 and 119
 8 CLOSED state:will-not-do,severity:low    Expose per-character or per-realm profile scoping
11,12,13,16,17 CLOSED state:will-not-do     LibKa0s-{Widgets,Item,Pool,Compat,Bus}: declined …
10,14 CLOSED state:will-not-do              perf exemption (row :428)
(25 issues; every one carries one state: and one severity: label; no [status] prefix)
```

No `docs/pending/` exists (`git ls-files docs/pending` is empty).

## E13 — Documentation shape (PC-104, PC-105, PC-109, PC-113)

```
$ wc -l docs/ARCHITECTURE.md
522 docs/ARCHITECTURE.md
$ awk '/^## /{if(h)print h, NR-s; h=$0; s=NR} END{print h, NR-s+1}' docs/ARCHITECTURE.md
## Overview 26 · ## Module Map 53 · ## Per-client features 30 · ## Namespace publishing pattern 36 ·
## Invariants 13 · ## Settings Schema 21 · ## Message Bus 10 · ## Slash Commands 4 ·
## Event Subscriptions 15 · ## The disabled state is total 14 · ## Frame layering 4 · ## Skins 94 ·
## Taint Notes 8 · ## Known Limitations 12 · ## Documentation map 64 · ## Documented deviations 93 ·
## External dependencies 10 · ## Testing 4 · ## Working environment 7
```

**Documentation map.**
- Conditional rows (`:381-388`): slash-dispatch, midnight-quirks, forever-quirks, message-bus,
  compat-layer, profiles, debug, perf-analysis/README.
- Absent: `known-limitations.md`, `taint.md` and `forever-probes.md`. None of the three has its file.
- `:382` reads `| midnight-quirks.md | Present | Always (documentation-§3): the vendored client-quirks catalog …`.
- Every `.md` under `docs/` outside the frozen stores is registered exactly once.
- The quirks blocks equal the standard, blank lines aside:
  - `diff` of the `<!-- BEGIN VENDORED` … `<!-- END VENDORED` body against `client-quirks.md`: 0 lines.
  - The same diff against `forever-quirks.md`: 0 lines.
  - Both stamps read `v2.127.0`.

**Named state.**
- `docs/ARCHITECTURE.md:180` reads: "**Named non-setting state (architecture-§5): none.** … No vendored
  library is handed an addon table to write into; …".
- `grep -rn skinNotice docs/*.md` is empty.

**Drift (PC-104).**
- `tests/run.lua:109` reads `-- The 1500-line cap gate (layout-§1), the kit's since revision 25 (vendored: 31). Beside`.
- `tests/run.lua:119-120` reads `-- The "no blanket suppression" gate (lint.md, M4-11). Third of the three` /
  `-- repository-reading gates …`.
- `tests/run.lua:118` reads `{ name = "test_toc_paths", dir = "tests/_kit/" },`.
- `docs/ARCHITECTURE.md:506` reads "… because the folder is copied whole and never file by file, except
  `media/icons/`, which is pruned to the `LibKa0s icons:` declaration …".
- `docs/ARCHITECTURE.md:519` reads "**`.gitattributes`** forces CRLF on disk for all text files".
- `docs/testing.md:288` reads `| perf | lua tests/perf.lua | no — recorded only | **yes** |`.
- `git ls-files tests/perf.lua` is empty.
- Chunk count: `git ls-files 'GlobalStrings/GlobalStrings_*.lua' | wc -l` prints **27**. `docs/ARCHITECTURE.md:429` reads "holding 26 machine-generated chunks", `:497` ends "The 26" and `:498` continues "generated chunks are deliberately cut by entry count", and `.pkgmeta:32` reads "# Generated reference data — the WHOLE folder, source dump and 26 chunks". `docs/global-strings.md:11` and `docs/performance-sweep.md:235-236` cite 26 inside a dated load-time measurement, which is exempt.

**Counts (PC-113).** Scope: the live docs, meaning `git ls-files 'docs/*.md' README.md CLAUDE.md DEPENDENCIES.md`
less `docs/{audits,reviews,revendor,superpowers,seed-research,automated-tests}/`.

```
$ … | xargs grep -noiE '\b([0-9]+|two|…|fifteen) (files|modules|suites|schema rows|rows|strings|verbs|cases|tabs|pages|lines)\b' | wc -l
80        (candidates; per file: smoke-tests 19, ARCHITECTURE 12, testing 9, module-map 8, slash-dispatch 6, …)
$ … | xargs grep -nE '[A-Za-z_]+\.(lua|toc|md|py|luacheckrc):[0-9]+' | grep -v performance-sweep | wc -l
0         (no bare in-repo path:line in a live doc)
```

Confirmed undated instances:
- `docs/ARCHITECTURE.md:7`: "(79 strings, 178 schema rows — 166 of them the categories', …)"
- `:381`: "15 verbs in the command table"
- `docs/slash-dispatch.md:70`: "(188 lines) … With 178 rows the output is long"
- `docs/testing.md:72`: "so the figure now covers 72 fi[les]"

**The sweep page.** Re-run of `docs/performance-sweep.md`'s command (scope as the page states: repo less
`.git libs _kit GlobalStrings docs`): 45 lines over 13 files, with content equal to the dated block once
line numbers are stripped (`diff` empty). The block is dated 2026-11-06, so it is exempt under
`documentation-§6`.

## E14 — Census over the cap

Scope: `layout-§1`'s default, tracked authored Lua.

```
$ git ls-files '*.lua' | grep -v -e '^libs/' -e '^tests/_kit/' | xargs wc -l | sort -rn | head -4
  70659 total
  24736 GlobalStrings/GlobalStrings.lua        (declared exempt: census row + tests/run.lua:61)
   1003 tests/test_override.lua                (1000–1500 band; not in the 20261104 record)
    944 tests/test_libka0s.lua
```

The exemption's three conditions still hold:
- Generated: `tools/split_globalstrings.py`.
- Loaded by nothing: no `GlobalStrings\` line in `PrettyChat.toc`.
- Not packaged: `.pkgmeta` has `- GlobalStrings`.

## E15 — Packaging, README, CLAUDE.md

- The packaging checks (a), (b) and (c), run as `AUDIT.md` writes them, printed nothing.
- Ignored entries (from `.pkgmeta`): `.luacheckrc`, `.gitignore`, `.gitattributes`, `docs`, `tests`,
  `_dev`, `.pkgmeta`, `.claude`, `CLAUDE.md`, `DEPENDENCIES.md`, `GlobalStrings`, `tools`,
  `media/screenshots`.
- README checks:
  - `README.md:6`: `![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)` (bare).
  - `:3`: `![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.5_and_Forever_1.60.1-purple)`.
  - `:9` opens "Supports Retail and WoW Forever."
  - The numbered-list, font/OFL, library-heading and logo greps are all empty.
  - `:36` names `/pc skin`.
  - `:72-78` is the verbatim `## Reporting a bug`.
  - `:100-101` credits "[Open Iconic](https://github.com/iconic/open-iconic) by Waybury, licensed under the MIT License."
