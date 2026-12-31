# Performance

**Ka0s Pretty Chat brackets nothing: it costs nothing measurable while you play.** It holds the
`performance-§12` no-combat-path exemption in [`## Documented deviations`](./ARCHITECTURE.md#documented-deviations).

## It brackets nothing

PrettyChat overrides `_G[GLOBALNAME]` and lets WoW's own chat code read it. It registers no chat
filter, hooks no chat frame, and has no `OnUpdate` handler and no ticker. Its whole runtime:

| When | What runs |
|---|---|
| Login (`OnInitialize`, `OnEnable`) | AceDB, migrations, one snapshot of Blizzard's originals, one `ApplyStrings` pass |
| About 5 s after the world loads, out of combat, on a profile that has not closed the skin picker | the first-run skin picker and the debug console its eye opens, built once by `LibKa0s-Stepper-1.0`'s idle queue and not in the login frame (PC-117) |
| A settings change, or a combat boundary while `General.visibility` is `inCombat` / `outOfCombat` | one `ApplyStrings` pass (a boundary: at most twice per fight) |
| A settings-panel category render, panel open | one AceGUI tree build and **one** `C_Timer.After(0, …)` layout fit |
| A Test report longer than 100 lines, or the skin picker's eye sample | a one-run `LibKa0s-Stepper-1.0` fill, 50 console lines a frame (eight frames for the full 394-line report), canceled at stand-down and by the console's Clear; it steps in combat too (`combat = "run"`), because the player asked for the report, and it is never armed by a combat event |
| A profile switch, copy or reset, Profiles page open | **one** `C_Timer.After(0, …)` and one AceConfigDialog redraw a frame later |
| The account's skin notice is pending and the library answers `combat` | **one** 5 s one-shot at a time, armed by the library's `O.SkinNoticeArm` (LibKa0s v1.129.0) and canceled at stand-down, asking again until combat ends; ruled not a combat path by the owner on 2026-11-06 ([performance-sweep.md](./performance-sweep.md)) |
| Every other moment, combat included | **nothing** |

## Which of (b) and (c) applies: both

- **(b)** Every declared bucket would read `0.000` by construction: no code runs in a capture window.
- **(c)** `suspend` would flip the player's chat formatting back to Blizzard's mid-fight, for a capture
  that can only report zero. Reasoned at length as [`LIBKA0S-12`](https://github.com/tusharsaxena/PrettyChat/issues/10).

## Where the sweep lives

[performance-sweep.md](./performance-sweep.md) holds the committed whole-repo sweep that proves
criterion (a) (command, verbatim result, every hit's disposition) and the one load-time cost measured
and removed (PC-R-05). Re-run the sweep before trusting this page.

The exemption drops `core/PerfSetup.lua`, `PrettyChatPerfDB`, the `perf` verb registration and
`docs/perf-analysis/`; `perf` stays reserved and `libs/LibKa0s/` stays whole. It covers the **combat
harness only**. It used to drop `tests/perf.lua` too, and the vendored kit runner recorded the skip
reason from the register row; since standard v2.136.0 the file ships carrying the frame-budget
scenarios below, and the runner runs it.

## Frame budgets (performance-§13)

"Nothing measurable in combat" says nothing about a settings page's first open, which happens out of
combat. The Categories page is of this addon's own building (a host-built tab strip, string list and
per-string editor), so `performance-§13`'s budgets apply and `tests/perf.lua` measures them through the
kit's `tests/_kit/perf_budget.lua`, on both kit profiles, with ceilings on bytes, client API calls,
AceGUI widgets, frames and report lines:

| Surface | Scenarios |
|---|---|
| Categories page | first open; a click on each of the eight category tabs; a string selected in the list (redraws the editor pane alone); a category's Enable toggle (redraws the muted tabs); an in-place format edit |
| General page | first open (library-drawn from the schema, so it owes no scenario; measured as the page a player meets first) |
| `/pc list` | the full listing, every row's stored value, to chat (222 lines) |
| `/pc diagnostics` | the report into an emptied console (69 lines headless) |
| `Test messages` report | the lines written in the caller's frame (the header alone), then the fill a frame at a time (8 steps of at most 50 lines) |
| The skin picker's eye sample | the lines written in the caller's frame (none), then the fill a frame at a time (8 steps) |

### The Test report fills a step a frame (PL-R-PrettyChat STEP)

The `Test messages` report (`/pc test`, the General page's lead button, `Test this category`) wrote 394
console lines in one frame; the 2026-12-19 audit estimated it at 15-40 ms in the client, over the 16 ms
frame budget. Collecting the lines is cheap; the console's per-line append is the cost.

- **The report** is the library's stepped report: `core/DebugLogSetup.lua` passes `stepReports = true`
  (DebugLog 26). A report of 100 lines or fewer, header included, still writes in the caller's frame. A
  longer one writes its header and the one chat pointer there (`test: N lines going to the debug console,
  K still to write.`), and the rest 50 lines a frame through `LibKa0s-Stepper-1.0`.
- **The eye's quiet sample** has no header for the library to write, so `settings/Panel.lua` steps it on its
  own stepper: the lines are collected in the caller's frame and written from the next frame on, 50 a step.
  This mattered most at a first login: the first-run picker showed in `OnEnable`, and its eye's enter used to
  put all 394 lines in the login frame (performance-§13, S-2 of the audit). Since PC-117 the picker itself
  waits for the idle moment, so the login frame builds neither window. With logging on, the fill ends on
  one `[TIMING] PrettyChat sample: <n> steps, ...` line.
- **Stand-down and Clear.** `PrettyChat.StandDown` calls `D:CancelReport()` (one `<n> report line(s) not
  written: stopped` line) and `NS.CancelSample()`; the console's Clear drops both (its `onClear`).
- **Copy and reports while the sample fills.** The library flushes its own report fill before Copy and
  before the diagnostics report, and queues reports so they never interleave, but the sample's stepper is
  not in that queue. So `settings/Panel.lua` wraps the live console's `ShowCopy`, `Report` and
  `RunDiagnostics`: each writes the rest of the sample first, in its own frame. Copy carries the whole
  sample, and a Test report started mid-sample lands after it rather than in alternating blocks
  (PL-R-PrettyChat review; `tests/test_skin_preview.lua`). A trace line (`Add`, `Debug`) landing mid-fill
  can still sit between two sample lines, as it can between two report lines.

Before and after, offline (`tests/perf.lua`, both kit profiles): `reportTest` lines in the caller's frame
395 -> 1, client API calls 401 -> 8, bytes 323238 -> 185380; `sampleQuiet` lines in the caller's frame
394 -> 0, API calls 400 -> 7, bytes 325093 -> 125730. Each fill takes 8 steps, the largest about 0.6 ms.

### The diagnostics report and the settings pages on LibKa0s v1.138.0 (IR-R-PrettyChat)

- **#154, the diagnostics report.** DebugLogDiagnostics 19 steps `RunDiagnostics` on a `stepReports`
  console, which this one is. Alone, the ~70-line report is under `REPORT_SYNC_LINES` (100) and still writes
  in the verb's frame, so the `/pc diagnostics` scenario above does not move. Started while the Test report
  fills, it now queues behind the fill instead of flushing the rest of the Test report in the verb's frame,
  and chat reads `Diagnostics: N lines written, M to come` (`tests/test_panel.lua`). This addon never
  recorded a "RunDiagnostics not stepped" deviation, so there is none to drop.
- **#160, first visits.** OptionsTabbed 5 draws a tabbed page's first visit above the fold and steps the rest.
  No page here passes `keep`, so the kept-body half (profile, skin and rail switches re-showing a body) has
  no subject, and `PrettyChat:OnProfileChanged` needs no `O.ViewSwitch`. The Categories page is host-built
  (its tree and editor are not schema rows), so its numbers above stand; the General page is library-drawn.

### A string select redraws the editor pane alone (PL-R-PrettyChat CACHE + GC)

A select in the Categories list used to release and redraw the whole page. It now releases only the
TreeGroup's children (the editor) and draws the new string's editor in their place: bytes 186743 ->
88079 and AceGUI acquires 14 -> 9 a click (`stringSelect`). Under budget before and after; the gain is
garbage.

### [TIMING] lines on the Categories page (PL-R-PrettyChat review)

The audit's rollout step 4 asks for an `OpenTimer` on every own window's open and on the heavy
transitions. PrettyChat builds no window, but the Categories page is its own building, so it carries the
timers: with `/pc debug on`, the page's first render writes `[TIMING] categories:<tab> (first): <ms> ms ...`
against the 50 ms open budget, every later render (a tab click, a gate or Enable redraw) a
`categories:<tab>` line against the 16 ms transition budget, and a string select a `categories:select`
line against the same. This is how the audit's estimated rows 2 and 3 are confirmed in game (PANEL-32).
The General page is the library's schema renderer and the Profiles page AceConfigDialog's, so neither
carries a host timer. Each timer reads the clock twice, which is the `api` +2 on the Categories rows'
ceilings in `tests/perf.lua`.

**Not done: the tab click's re-feed** (the audit's optional second half). A tab click changes the strip's
selection, the Enable row, the Test button's category and the editor as well as the list, so re-feeding
the existing TreeGroup would save one AceGUI acquire of 14. The tab click stays a full redraw: about
0.6 ms offline and 14 acquires, well under its 16 ms budget.

The Profiles page is AceConfigDialog's, and the debug console and the skin picker are the library's,
measured in LibKa0s's own `tests/perf.lua`. PrettyChat has no large load and no search box
(DEPENDENCIES.md, *Large data: none*).

## What re-arms the wiring

**The first `OnUpdate` handler, repeating ticker, or event handler that runs DURING combat rather
than at its boundary re-arms the full `performance-§12` wiring MUST.** Ask of every new sweep hit:
*can this run while the player is fighting?*
