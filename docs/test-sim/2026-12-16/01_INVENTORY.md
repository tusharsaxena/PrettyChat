# Test and sim mode re-look — 01 Inventory (2026-12-16)

Frozen bundle written by `/dev-copilot:wow-test-sim-mode-data`, Phase 1 (research) and Phase 2a
(propose), for the release that carries everything on `master` since the `2.0.0-release` tag. Nothing
under `core/`, `modules/`, `settings/`, `defaults/` or `locales/` was edited by this run. Files 01 to 03
are frozen from the owner's approval on; only a later `04_PLAN.md` ledger moves.

| Input | Value |
|---|---|
| Addon | Ka0s Pretty Chat (`PrettyChat`), TOC `## Version: 2.0.0`, `## Interface: 120107, 16001` |
| Branch | `feat/2026-12-16-pre-release` |
| Focus area | Everything the coming release adds: `git log 2.0.0-release..HEAD` (below). The whole-addon inventory and the standards check still cover the whole addon |
| Standard fetched | **v2.134.0 (2026-12-16)**, `standards/STANDARDS.md` and every section its Sections list names that the command reads, fetched from raw GitHub `master` into the session scratchpad |
| Sections read | preview-mode (whole), and options-ui, launcher, slash-commands, skinning, standalone-windows, frame-layering, compat, clients, client-quirks, forever-quirks, events-frames-taint, localization, savedvariables, library-stack, testing, automated-tests, documentation, anti-patterns |
| LibKa0s vendored | **v1.135.0** (root `CLAUDE.md:48`). Vendored minors `Sim.lua` 9, `SimTimeline.lua` 3, `SimPanel.lua` 13, `SimPanelRender.lua` 8, so the Sim document is `docs/api/Sim/version-9.3.13.8-docs.md` at that tag (`git -C ../LibKa0s show v1.135.0:docs/api/Sim/version-9.3.13.8-docs.md`). It binds nothing: PrettyChat ships no simulator (C, below) |
| Clients value | `retail+forever` (`scripts/roster_clients.py PrettyChat`) |
| Earlier `docs/test-sim/` bundles | `2026-12-09/` (TS-1, TS-2, both landed); `2026-12-14/` (TS-1 to TS-4 landed, `91b2e70`, `e99637c`, `d400b11`, `9602e2b`; **TS-5 deferred**, carried below) |
| Newest `ANALYSIS.md` with `## Preview and simulation data` | `docs/automated-tests/20261210-234155/ANALYSIS.md` (the 2.0.0 release), answer **Refreshed** |
| `## Documented deviations` read | yes (`docs/ARCHITECTURE.md:330`); no row touches preview-mode |

## What the release carries (`git log 2.0.0-release..HEAD`)

| Commit(s) | Change | Player-visible | Re-looked |
|---|---|---|---|
| `c123bfe` PC-20 | The Categories gate notice, drawn only while a master gate is closed | yes | 2026-12-14 bundle, R10-R14; TS-2 landed |
| `d9ad606` PC-21 | A disabled category's tab drawn muted | yes | 2026-12-14, R15-R17 |
| `8a37b6d` PC-22 | **Test this category** beside each *Enable <Category>* | yes | 2026-12-14, R18-R23; TS-3, TS-4 landed |
| `56fe33f` PC-23 | Fifteen new rewritten progression lines (skill-up, recipe, discovery, exploration, learning, six collection adds) | yes | 2026-12-14, R1-R8; TS-1 landed (`PLAIN_SLOTS`) |
| `91b2e70`..`9602e2b` TS-1..TS-4 | The 2026-12-14 re-look's fixes: a skill or zone slot previews as plain text; smoke rows; doc lines | yes (Preview color) | this bundle, R7 and R25 |
| `4597b32` FF-1 | Re-vendor LibKa0s v1.134.0: the library's windows (the debug console, its copy window) fade in and out; `W.Fold`'s folded marker | yes (console) | **this bundle** |
| `e652266` FF-2 | **General ▸ Window tab**: *Fade windows and displays*, *Fade-in duration (s)*, *Fade-out duration (s)* (`window.*`, `settings/SchemaWindow.lua`), wired by `W.RegisterFade` (`core/PrettyChat.lua:52-53`) | yes | **this bundle** |
| `e0d785b` R8B-RV1 | Re-vendor LibKa0s v1.135.0: a locked window's grip hidden; the console's grip unchanged | no change for PrettyChat (RV-135) | this bundle, F9 |
| `dba2a78`, `8350156`, `f538b8b` | Re-vendors v1.132.0, v1.133.0; `/pc test` pinned under the kit's real-name check | no | 2026-12-14 |
| `d96304c`, `25cce06` | Test inventory regenerated; smoke rows since the tag owner-marked passed | no | — |

**What is new since the 2026-12-14 re-look:** the fade (FF-1, FF-2) and the v1.135.0 grip. PrettyChat
builds no window or display of its own (`settings/SchemaWindow.lua`'s header; FF-2's commit), so the
fade reaches the player through the two library windows it shows: the debug console and its copy
window. The console is where every one-shot preview report lands (`/pc test`, **Test messages**,
**Test this category**, the skin picker's eye), so the fade now sits on the preview path.

## The shape of this addon, in one paragraph

Unchanged. PrettyChat draws nothing positionable: its display is the chat text the client prints from
Blizzard's global format strings, which it rewrites (`modules/Override.lua`, `ApplyStrings`). So
preview-mode's test-mode MUST does not reach it ("Utility addons with no positionable display: **N/A**"),
the fade MUST on a positionable display (preview-mode, *A display fades in and out*) has no display to
bind, it ships no simulator (the MAY is not taken; `tests/test_menu_sim_scope.lua` holds the absence),
and its sample data is the **one-shot previews** that render each format string with typed placeholder
arguments.

## 1.1 What the addon draws

### Whole addon, unchanged surfaces

The 2026-12-09 bundle's whole-addon rows (R1-R25 there) and the 2026-12-14 bundle's focus rows (R1-R24
there) stand; re-read against the code at HEAD, none moved except as the table above says. In short:
the rewritten chat lines (94 strings, eight categories); the Categories editor (list, hover, **New**,
**Preview**, per-string and per-category enable, reset, the gate notice, the muted tabs, Test this
category); the General page (Master controls, Window, Skin); the `/pc test` report in the debug console
(chat on a degraded load); the skin picker and its console eye; the launcher tooltip; the `[Set]` lines
and the slash help.

### Surfaces added since the 2026-12-14 re-look

| # | Surface | Where it is drawn | Source |
|---|---|---|---|
| F1 | General ▸ **Window** tab, between Master controls and Skin: a checkbox and two sliders (0-1 s, 0.05 steps, default 0.2), the sliders grayed while the fade is off | settings panel | `settings/SchemaWindow.lua` (85 lines, from `O.FadeRows`); `settings/Schema.lua` (install order); `defaults/Profile.lua:70-76` |
| F2 | The debug console fading in on open and out on close, at the tab's durations; Escape at once | screen | library `DebugLog` minor 25 through `W.RegisterFade(addonName, …)` (`core/PrettyChat.lua:52-53`) |
| F3 | A second open during the fade-out reversing it; the *Debug console* checkbox reading the logical state | screen, General page | library (`D.IsShown` → `W.FadeShown`, `libs/LibKa0s/DebugLog.lua:671-675`) |
| F4 | 0 s and the fade off acting at once | screen | library |
| F5 | The console's copy window fading the same way | screen | library `WidgetsCopyWindow` minor 9 |
| F6 | **The preview report opening the console through the fader**: `/pc test [all \| category \| formatstring]` (`settings/Slash.lua:606,628,646`), **Test messages** (`settings/Schema.lua:198`), **Test this category** (`settings/Panel.lua:599`) all call `TestToConsole` (`settings/Panel.lua:191-199`), whose report path reveals the console with `if not D:IsShown() then D:Show() end` (`libs/LibKa0s/DebugLogDiagnostics.lua:646`), so a report asked for during the console's fade-out reverses the fade and lands its lines | console | as cited |
| F7 | **The skin picker's console eye through the fader**: `isActive`/`isShown` read `NS.DebugLog:IsShown()` (`core/SkinSetup.lua:297-300`), the logical state; `exit` hides (a fade-out), `enter` shows again or writes the quiet sample (`:304-321`) | console, picker | as cited |
| F8 | The folded (minimized) console | console | library `W.Fold`; PrettyChat passes no `spec.marker` (no test mode, so no mode word) |
| F9 | A locked window's grip hidden (v1.135.0) | console | library; the console is not lockable, RV-135 checks its grip unchanged |

### Options that change what these surfaces draw

| Option | Path | Read by | Draws differently |
|---|---|---|---|
| Fade windows and displays | `window.fade` | F2-F7 (through `W.FadeConfig("PrettyChat")`) | off: every show and hide at once; the sliders grayed |
| Fade-in duration (s) | `window.fadeIn` | F2, F3, F5-F7 | 0 (at once) to 1 s |
| Fade-out duration (s) | `window.fadeOut` | F2-F7 | 0 (at once) to 1 s; the window reads closed from the start of the fade-out |
| Skin | `skin.*` | F1 (painted with the page), the console's chrome | per skin |

### States walked per surface

- **Amount.** F6: a report of one string, one category, all 94; F7: the quiet sample once per showing.
- **Values.** The slider extremes 0 and 1, the default 0.2.
- **Time.** A fade at its start, mid-way and its end; a reversal mid fade-out; a second report during a
  fade-in.
- **Mode.** The fade on and off; the addon stood down (the General page's **Test messages** stays
  ungated, **Test this category** grays, `/pc test` refuses); the picker's eye shown and hidden; a
  degraded load without LibKa0s (no console, no fade: the report goes to chat, `settings/Panel.lua:192`).
- **Client.** One code path on both; the Window tab's rows and the fader are the library's, the same on
  both clients. The default skin differs (`NS.DEFAULT_SKIN`), which paints the tab.
- **Combat and restriction.** The console has no combat refusal (`core/SkinSetup.lua:287-288`); nothing in
  F1-F9 reads a unit, aura or combat value.

### Event-driven features

| Feature, in the player's words | Event | Could a scenario step exercise it? |
|---|---|---|
| "My skill-up, recipe, discovery, exploration, learning and collection lines read in my layout" | none of the addon's: the client formats its own lines from the globals | No (2026-12-14, unchanged): no handler to deliver to; the previews already run the client's own `string.format`. |
| "The console fades when I open or close it, or when a report opens it" | none: a show or hide the player asks for | No event: the player's click or verb is the trigger, and pressing it is the cheapest way to see each state. |

## 1.2 The inventory of test and sim data

Discovery ran both of the command's greps over tracked files outside `libs/`, `tests/_kit/` and
`docs/`. The name grep finds the test fixtures (`tests/mock_menu.lua`, `tests/panel_fixture.lua`,
`tests/test_database.lua`, `tests/test_menu_sim_scope.lua`, `tests/test_sample_names.lua`,
`tests/test_skin_preview.lua`, `tests/wow_mock.lua`, `tools/seeds/fixtures/GlobalStrings-tiny.csv`),
the showcase media (`media/screenshots/showcase*`, gallery images, not sample data) and
`GlobalStrings/GlobalStrings.lua` (a false match: the game's own string table). The switch grep finds
the README's showcase images and two comments in `core/LauncherSetup.lua:53,203` recording that there is
no `isTestMode`. **No shipped test mode, strip or Sim use. The release added no sample data and no
builder** beyond TS-1's `PLAIN_SLOTS` hint (2026-12-14).

### A. Test mode

**None, by rule** (frameless). The one-shot data set is the sample-argument builder:

| Item | Detail |
|---|---|
| Builder | `buildSampleArgs(fmt, globalName)`, `modules/Override.lua:631`, over `NS.ConversionSequence` |
| Data | `CLASS_SAMPLE` (`:539`): `string = "\|cff1eff00Sample\|r"`, `int = 42`, `float = 1.5`; `TYPE_SAMPLE = { c = 65, C = 65 }` (`:564`); `"?"` for an unknown class |
| Per-string input | `PLAIN_SLOTS` (`:552-558`, TS-1 of 2026-12-14): `SKILL_RANK_UP`, `ERR_SKILL_UP_SI`, `ERR_SKILL_GAINED_S`, `ERR_ZONE_EXPLORED`, slot 1 each, take the bare word `Sample` |
| Deterministic | yes: constants and a static table |
| Store | none; nothing in SavedVariables |
| Readers | the Preview, the list hover, the report, the diagnostics render check, the write gate (2026-12-14, A) |
| Drivers | `/pc test [all \| category <name> \| formatstring <NAME>]`; **Test messages** (ungated); **Test this category** (gated); the skin picker's eye (quiet) |
| State words | none: no test mode to hold a state in |

### B. The unlock preview

**None.** No lock row, no movable frame.

### C. The simulator

**None.** No `LibKa0s-Sim-1.0` use, no `sim` verb, no *Sim mode* row, no launcher `toggleSim`;
`tests/test_menu_sim_scope.lua` holds the absence.

### D. One-shot previews and showcases

| Preview | What it draws | Source | New since 2.0.0 |
|---|---|---|---|
| Categories ▸ **Preview** box | the stored format with the sample arguments | `settings/Panel.lua:435` | the fifteen PC-23 strings; plain slots (TS-1) |
| Categories list hover | Blizzard's original with the sample arguments | `settings/Panel.lua:523` | as above |
| The report | `/pc test`, **Test messages**, **Test this category** into the console | `settings/Panel.lua:191-199`; `modules/Override.lua:807` (`PrettyChat:Test`) | Test this category; the category-off note; **the console now fades in** |
| The skin picker's console eye | the quiet report | `core/SkinSetup.lua:297-327` | **the console now fades in and out under the eye** |

### E. Sample people

**None named.** The bare word `Sample` in a link or plain slot names nobody (preview-mode, *Sample
characters*, *What the rules name, and what they do not*). `tests/test_sample_names.lua` guards the tree.

### F. Suites (release scope)

| Suite | Cases on the release's features | Would it go red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_window_tab.lua` | nine cases (FF-2): defaults equal `FadeDefaults`, the rows are `O.FadeRows`, the strip order, `RegisterFade` wiring, sliders disabled while off, profile reset, the console's fade-out timing and logical `IsShown` (`:141`), fade-in and a show mid fade-out reversing it (`:160`), off and 0 s at once (`:183`) | yes, for the console driven by `NS.DebugLog:Show`/`Hide`. **No case drives the console's fade from a report** (`TestToConsole`, F6) **or from the picker's eye** (F7) under the live fade mode |
| `tests/test_skin_preview.lua` | eleven cases on the eye (`:52-211`) | yes, under the kit's `instant` fade mode only: a fade-out never runs, so the eye's logical read mid fade-out is not exercised |
| `tests/test_render.lua`, `tests/test_panel_categories.lua:633` | the plain-slot cases (TS-1 of 2026-12-14) | yes |
| `tests/test_override_report.lua:219,238` | the category-off note under a filter, and beside the stood-down line (TS-3 of 2026-12-14) | yes |
| `tests/test_defaults.lua`, `tests/test_schema.lua`, `tests/settings_snapshot.lua`, `tests/test_panel.lua` | the counts and the snapshot with the three `window.*` paths; the General strip | yes |

### G. Smoke rows (release scope)

Every row added or changed since `2.0.0-release` was owner-marked passed on 2026-12-16 (`25cce06`).

| ID | Client | What it checks | Result |
|---|---|---|---|
| PANEL-30, PANEL-7 | both | the Window tab, its rows, the slider gray, reload, profile switch, reset; the three-tab General strip | pass (owner-marked) |
| DIAG-29 to DIAG-33 | both | the console's fade in and out, reversal, 0 s, off, the copy window — **each opened with `/pc debug`** | pass (owner-marked) |
| FOREVER-20 | Forever | PANEL-30 and DIAG-29..33 on the WoW Forever skin | pass (owner-marked) |
| RV-134, RV-135 | Retail | a clean load and the console's fade; the console's grip unchanged | pass (owner-marked) |
| TEST-9, FOREVER-18 | Retail, Forever | a skill name previews as plain text; **and a record of which other new lines arrive plain** | pass (owner-marked), **with no record written** |
| TEST-10, FOREVER-19 | Retail, Forever | the category-off note's two states; the gate notice on Forever | pass (owner-marked) |
| SKIN-34, FOREVER-16 | Retail, Forever | the picker's console eye | pass, signed before the fade |

**No row opens the console by a report or by the eye with the fade slowed** (F6, F7). **TEST-9's
recording step is unfilled**: the row asks which of the eleven link-slot PC-23 lines arrive plain, and
its Result carries no answer, so whether their Preview color matches the live line is still unknown
(02, R25).

### H. Docs

`docs/debug.md:47-50` (the console's fade, the checkbox, a second `/pc debug` reversing),
`docs/settings-panel.md` (the Window tab), `docs/testing.md:49,258-270` (`test_window_tab.lua` and the
kit's fade modes), `README.md:73` (the console FAQ), `docs/slash-dispatch.md` (`/pc test`),
`docs/smoke-tests.md` (above). No doc says that a report opens the console through the fade.

## 1.4 The client split

`retail+forever`. **Nothing in the release exists on one client only**: the Window tab and the fader
are the library's on both; no `ForClient`, `IsRetail` or `IsForever` in FF-2's code. **What differs:** the
default skin. **Currency:** the sample data names no game id; the PC-23 globals are the seed contract's
(`docs/validate-seeds.md`), re-read by FOREVER-9.

## 1.5 Secret values and combat

- **Values that arrive secret:** none on any release path. The previews render constants; the Window
  tab and the fader read the profile and a timer.
- **The combat transition:** the console has no combat refusal and nothing hides it on combat; the
  settings panel's combat cover is unchanged (COMBAT-1, COMBAT-2).
- **Restriction model:** none. Nothing is sent.

## 1.7 The baseline

Run once before any proposal, through `~/.claude/dev-copilot/bin/ka0s-bounded`, output to the session
scratchpad:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 76 files |
| `lua tests/run.lua` (Retail profile) | 768 passed, 0 failed, 1 skipped, 769 total |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 768 passed, 0 failed, 1 skipped, 769 total |

Green. Phase 2 is not blocked on the baseline.
