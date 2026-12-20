# Performance

**Ka0s Pretty Chat brackets nothing: it costs nothing measurable while you play.** It holds the
`performance-§12` no-combat-path exemption in [`## Documented deviations`](./ARCHITECTURE.md#documented-deviations).

## It brackets nothing

PrettyChat overrides `_G[GLOBALNAME]` and lets WoW's own chat code read it. It registers no chat
filter, hooks no chat frame, and has no `OnUpdate` handler and no ticker. Its whole runtime:

| When | What runs |
|---|---|
| Login (`OnInitialize`, `OnEnable`) | AceDB, migrations, one snapshot of Blizzard's originals, one `ApplyStrings` pass |
| A settings change, or a combat boundary while `General.visibility` is `inCombat` / `outOfCombat` | one `ApplyStrings` pass (a boundary: at most twice per fight) |
| A settings-panel category render, panel open | one AceGUI tree build and **one** `C_Timer.After(0, …)` layout fit |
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
| Categories page | first open; a click on each of the eight category tabs; a string selected in the list; a category's Enable toggle (redraws the muted tabs); an in-place format edit |
| General page | first open (library-drawn from the schema, so it owes no scenario; measured as the page a player meets first) |
| `/pc list` | the full listing, every row's stored value, to chat (221 lines) |
| `/pc diagnostics` | the report into an emptied console (60 lines) |

The `Test messages` report (`/pc test`, the General page's lead button, `Test this category`, the skin
picker's eye) writes 394 console lines in one frame; the 2026-12-19 audit estimates it at 15-40 ms in
the client, over the 16 ms frame budget. Its scenario lands with its fix. The Profiles page is
AceConfigDialog's, and the debug console and the skin picker are the library's, measured in LibKa0s's
own `tests/perf.lua`.

## What re-arms the wiring

**The first `OnUpdate` handler, repeating ticker, or event handler that runs DURING combat rather
than at its boundary re-arms the full `performance-§12` wiring MUST.** Ask of every new sweep hit:
*can this run while the player is fighting?*
