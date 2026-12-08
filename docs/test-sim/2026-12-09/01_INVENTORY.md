# Test and sim mode re-look — 01 Inventory (2026-12-09)

Frozen bundle written by `/dev-copilot:wow-test-sim-mode-data`, Phase 1 (research) and Phase 2a
(propose). Nothing under `core/`, `modules/`, `settings/`, `defaults/` or `locales/` was edited by
this run. Files 01 to 03 are frozen from the owner's approval on; only a later `04_PLAN.md` ledger
moves.

| Input | Value |
|---|---|
| Addon | Ka0s Pretty Chat (`PrettyChat`), TOC `## Version: 1.7.0`, `## Interface: 120105, 16001` |
| Branch | `feat/2026-12-09-addon-polish` |
| Standard fetched | v2.128.0 (2026-12-08), `standards/STANDARDS.md` and the sections it lists, fetched from raw GitHub `master` |
| Sections read whole | preview-mode, options-ui, launcher, slash-commands, skinning, standalone-windows, frame-layering, compat, clients, client-quirks, forever-quirks, events-frames-taint, localization, savedvariables, library-stack, testing, automated-tests, documentation, anti-patterns |
| LibKa0s vendored | v1.129.0 (root `CLAUDE.md` provenance line); `libs/LibKa0s/Sim.lua` minor 7, so the Sim document at that tag is `docs/api/Sim/version-7.3.12.5-docs.md` (read from `../LibKa0s` at tag `v1.129.0`) |
| Clients value | `retail+forever` (`scripts/roster_clients.py PrettyChat`) |
| Skin picker preview (roster) | `console` (the debug console, filled with `/pc test` sample lines), `standards/ADDONS.md` |
| Earlier `docs/test-sim/` bundle | none; this is the first |
| Newest `ANALYSIS.md` with `## Preview and simulation data` | none. The last release, 1.7.0, was tagged 2026-10-09, before the rule's v2.87.0 (2026-10-23) commencement, so no bundle owes the section (preview-mode, *Kept current at every release*: "Release bundles frozen earlier are not backfilled"). The next bump is the first that owes it. |
| `## Documented deviations` read | yes; no row touches preview-mode. The rows on options-ui-§6 and options-ui-§13 shape the Categories editor that holds the Preview box, and are not re-graded here. |

## The shape of this addon, in one paragraph

PrettyChat draws nothing positionable. Its display is the chat text the client prints, which it changes
by rewriting Blizzard's global format strings (`modules/Override.lua`, `ApplyStrings`). The settings
code says so where the Master controls are declared: "this addon is frameless and its display is the
chat text it rewrites, so it has no preview to put a switch on" (`settings/Schema.lua:167-170`). So
the preview-mode test-mode MUST does not reach it ("Utility addons with no positionable display:
**N/A**", preview-mode), it ships no simulator (the MAY is not taken: `tests/test_menu_sim_scope.lua:5-8`),
and what it has instead is a family of **one-shot previews** that render each format string with
typed placeholder arguments. Those previews are this re-look's subject.

## 1.1 What the addon draws

### Surfaces

| # | Surface | Where it is drawn | Source |
|---|---|---|---|
| D1 | The rewritten chat line: 79 format strings in 8 categories (Loot, Currency, Money, Reputation, Experience, Honor, Tradeskill, Misc) | the client's chat frames, by the client, from the globals PrettyChat wrote | `defaults/Defaults.lua:14,104,129,174,249,354,389,434`; `modules/Override.lua` `ApplyStrings` |
| D2 | Categories ▸ string editor: **Original** (read-only), **New**, **Preview** (read-only, rendered) | settings panel, Categories page | `settings/Panel.lua:357-363,391-404` |
| D3 | Categories ▸ string list hover: label, GLOBALNAME, Blizzard's original rendered with sample values | GameTooltip over the TreeGroup list | `settings/Panel.lua:477-497` |
| D4 | The `/pc test` report: per category a header, then per string `Name:`, `Original:`, `Formatted:`, then a counted footer | the debug console as a `D:Report`; chat on a load without `LibKa0s-DebugLog-1.0` | `modules/Override.lua:765-792`, `settings/Panel.lua:164-172` |
| D5 | The skin picker's eye, mode `console`: the debug console opened with D4's sample, quiet | the debug console | `core/SkinSetup.lua:269-321` |
| D6 | The launcher tooltip (`Enabled: Yes/No`, the version) | minimap button / broker | `core/LauncherSetup.lua` |
| D7 | `/pc diagnostics` report | the debug console | `modules/Diagnostics.lua` |
| D8 | Chat replies of the slash verbs (usage, refusals, the report's one pointer line) | chat | `settings/Slash.lua:603-649` |

### Options that change rendering

| Option | Path | What a render path reads | Draws differently |
|---|---|---|---|
| Enable PrettyChat | `General.enabled` | `ApplyStrings`, the editor's disabled state, the report's stood-down note | on: rewritten lines; off: Blizzard's lines, the report's second line |
| General visibility | `General.visibility` (`always`, `inCombat`, `outOfCombat`, `never`) | `ApplyStrings` on the combat watcher's edges (`modules/Override.lua:170-184`) | each value decides when the rewrite is in force; `inCombat` and `outOfCombat` change it at combat edges |
| Enable <Category> | `<Category>.enabled` | `ApplyStrings`; the editor grays | off: the category's lines are Blizzard's |
| Rewrite this message | `<Category>.<GLOBAL>.enabled` | `ApplyStrings`; the New box grays | off: that line is Blizzard's |
| The format | `<Category>.<GLOBAL>.format` | `ApplyStrings`, D2's Preview, D4's `Formatted:` | every value is its own line |
| Skin, font, outline | `skin.*` | D2/D3 notes, D4's labels and header (`pc.reportLabel`, `pc.reportHead`, `pc.note`), the console | per skin; chat output keeps the chat palette |

### States walked per surface

- **Amount:** D4 all strings (79), one category, one string (`formatstring`), no match (`(no matching strings)`), the footer's singular and plural forms and its `, %d errored` tail.
- **Values:** a conversion per class (`%s` string, `%d` family int, `%f` family float), `%c` (rendered as `A`), positional `%n$`, a `%%` escape, color escapes in the format, a lone `%` (refused by the write gate), a blank format (refused), an unrenderable stored format (an error line), a global this client never defined (`(original not available)`), **a `%s` slot that live carries an item or currency link, a coin-textured money string or a name**, a very large integer.
- **Variety:** the 8 categories; own character against a group member (the `_SELF` and other-player strings).
- **Time:** none. No timer, aging or expiry; the addon keeps no history.
- **Mode:** enabled, stood down; skin per the nine skins; the console shown or hidden when the picker opens; logging on or off for the report's pointer; a degraded load without LibKa0s. No lock, no test mode, no simulation (frameless).
- **Client:** one string list on both clients (`docs/ARCHITECTURE.md`, *Per-client features*: "All features serve both clients"); the only per-client difference is the default skin (`NS.DEFAULT_SKIN`). FOREVER-9 confirms all 79 originals resolve on Forever.
- **Combat and restriction:** `General.visibility`'s combat-scoped values; `/pc config` refused in combat; a settings page opened in combat is covered. No render path receives a secret value (below, 1.5).

### Event-driven features

| Feature, in the player's words | Event | Could a scenario step exercise it? |
|---|---|---|
| "My loot, money, currency, reputation, XP, honor and crafting lines read in my layout" | none of the addon's: the client formats its own chat lines from the globals | No. The addon handles no chat event, so there is no handler to deliver a simulated one to; a scenario would have to print a line the client would print, which is the preview itself. |
| "With visibility set to combat-only, the layout switches on when I pull and off when I drop combat" | `PLAYER_REGEN_DISABLED` / `PLAYER_REGEN_ENABLED` (`modules/Override.lua:171`) | Only as a simulated combat edge through a seam, and PrettyChat has no simulator; a simulator's own refusals include combat (preview-mode). Covered headless and in game instead (matrix row R5). |

## 1.2 The inventory of test and sim data

Discovery ran both of the command's greps over tracked files outside `libs/`, `tests/_kit/` and
`docs/`. The name grep finds only test fixtures (`tests/mock_menu.lua`, `tests/panel_fixture.lua`,
`tests/test_menu_sim_scope.lua`, `tests/test_sample_names.lua`, `tests/test_skin_preview.lua`,
`tests/wow_mock.lua`, `tools/seeds/fixtures/GlobalStrings-tiny.csv`). The switch grep finds no test
mode, no strip and no Sim use in shipped code; its hits are the sample builder in
`modules/Override.lua:530-539` and comments stating the absence (`core/LauncherSetup.lua:53,203`,
`settings/Schema.lua:167`).

### A. Test mode

**None, by rule.** No `testModePath` (`settings/Schema.lua:167-170`), no `isTestMode` /
`toggleTestMode` on the launcher (`core/LauncherSetup.lua:203`: "no test mode: `/pc test` is a verb"),
no strip. The one-shot verb `/pc test` is not a test mode (options-ui-§15 lets a one-shot test action
stand as a verb or the composer's `leadButton`). It is a report, D4, and its data set is the
**sample-argument builder**:

| Item | Detail |
|---|---|
| Builder | `buildSampleArgs(fmt)`, `modules/Override.lua:606-615`, reading the one conversion walk `NS.ConversionSequence` (`:552-577`) |
| Data | `CLASS_SAMPLE = { string = "Sample", int = 42, float = 1.5 }` (`:530-534`); `TYPE_SAMPLE = { c = 65, C = 65 }` (`:539`); `"?"` for an unknown class (`:612`) |
| Size | one argument per conversion slot, gaps from a bare `%3$s` filled (`:610-614`) |
| Deterministic | yes: constants, no `math.random` |
| Store | none: computed per render, nothing kept, nothing in SavedVariables |
| Read path | `NS.RenderSample(fmt)` (`:627-632`), the same `string.format` the client applies to a live line, under `pcall` |
| Readers | D2 Preview (`settings/Panel.lua:402`), D3 hover (`:490`), D4 (`modules/Override.lua:692-711`), D7 (`modules/Diagnostics.lua:242`), and the write gate (`NS.SampleArgs`, `modules/Override.lua:620`, read by `settings/Schema.lua:373`) |
| Drivers | `/pc test [all \| category <name> \| formatstring <NAME>]` (`settings/Slash.lua:603-649`), refused while stood down by the slash gate (`:122-131`); General ▸ Master controls ▸ **Test messages** (`settings/Schema.lua:193-199`, the composer's `leadButton`, ungated by design, `settings/Slash.lua:127-130`) |
| What turns it off | nothing to turn off: one report per act |

### B. The unlock preview

**None.** No lock row and no movable frame of the addon's own; the combat watcher frame is
"not a display frame and never becomes one" (`modules/Override.lua:162-163`).

### C. The simulator

**None.** No `LibKa0s-Sim-1.0` use, no `sim` verb, no *Sim mode* row, no launcher `toggleSim`;
`tests/test_menu_sim_scope.lua:82` holds the absence ("PrettyChat runs no simulation, so no start path
owes the step panel"). The reason recorded there: "it rewrites chat lines the client prints and has no
event stream to replay" (`:5-7`). The Sim document's host contract (H1 to H10) and descriptor table bind
no part of this addon.

### D. One-shot previews and showcases

| Preview | What it draws | Source |
|---|---|---|
| Categories ▸ **Preview** box | the stored format rendered with the sample arguments, re-synced on every commit, Reset and `/pc set` | `settings/Panel.lua:357-363,391-404` |
| Categories list hover | Blizzard's original (this client's snapshot) rendered with the sample arguments | `settings/Panel.lua:477-497` |
| `/pc test` / **Test messages** | D4, every string's original and configured format rendered, enable toggles ignored, a stood-down note when disabled | `modules/Override.lua:765-792` |
| The skin picker's eye | D4 written quietly into the console when the picker opens with the console hidden; the eye hides and shows it; every close restores | `core/SkinSetup.lua:299-321` |

### E. Sample people

**No named sample person is drawn.** The one string placeholder is the bare word `Sample` in every
`%s` slot, whichever of a player, an item, a faction or a money string the slot carries live
(`modules/Override.lua:530-534`). No person literal of the convention's shape, no realm and no
`Name-Realm` pair lives in shipped code; `tests/test_sample_names.lua:77` guards the tree and `:92`
pins the placeholder as "the bare word, naming nobody". `Sim.Sample` and `Sim.SampleCrowd` are not
called. See the standards check (02, preview-mode *Sample characters*) for why the bare word sits on
an edge the standard does not address.

### F. Suites

| Suite | Cases on the previews | Would it go red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_render.lua` | 12: each class typed, upper-case conversions, flags and width, `%%`, positional degrade, empty and non-string formats, a real default | yes: each asserts the rendered string |
| `tests/test_defaults.lua:149-155` | every shipped default renders through `NS.RenderSample` | yes |
| `tests/test_override_report.lua` | 20 on D4: header, blocks and footer; the sink; the snapshot original; the never-defined global; both filters; no match; stood-down note; error line; the `[PC]` printer; curated order; skin tokens for labels, head, note; the chat palette kept on a degraded load | yes: line content asserted |
| `tests/test_panel_categories.lua` | the editor's Original / New / Preview order (`:396`), the Preview renders the live format (`:541`), surfaces an unrenderable one (`:570`), the hover renders the original (`:182`), re-sync on slash writes (`:631`) | yes |
| `tests/test_skin_preview.lua` | 11 on D5: the spec, the mode's reads, the sample on open, the eye, the gear, the restore, the next showing | yes |
| `tests/test_sample_names.lua` | 3: the guard, the tree scan, the bare placeholder | yes |
| `tests/test_menu_sim_scope.lua` | 3: no simulation, no selection-painted menu | yes (falsified by its own `:73` case) |
| `tests/test_debuglog.lua:156`, `tests/test_diagnostics.lua:259` | a protected value through the debug sink and the diagnostics report | yes, but with a hand-rolled metatable rather than the kit's `Kit.secret` (1.5) |

### G. Smoke rows

`docs/smoke-tests.md`, all with Results signed off unless noted:

| ID | Client | What it checks | Result |
|---|---|---|---|
| TEST-1 | Retail | `/pc test` writes to the console, one pointer | signed (amended AD-79-PC) |
| TEST-2 | Retail | the Test messages button, the stood-down note | pending (amended) |
| TEST-3 – 6 | Retail | toggles ignored, the category and format-string filters, bad filters | pass |
| TEST-7 | Retail | the pointer, logging off and on | pending |
| STATE-4 | Retail | `/pc test` refused while disabled | signed |
| PANEL-15, 16, 23 | Retail | the Preview renders color, re-renders on Enter; the list hover | signed |
| SKIN-34, 35 | Retail | the picker's console eye; the report's labels per skin | signed |
| DEGRADED-6 | Retail | `/pc test` on a load without LibKa0s | signed |
| FOREVER-9 | Forever | `/pc test`, 79 originals, none missing | passed (owner, 2026-11-08) |
| FOREVER-10 | Forever | the panel and its Preview | passed |
| OVR-1 – 10, STATE-5 – 6, FOREVER-3 – 8 | both | the live lines, the enable layers, General visibility | signed |

No smoke row runs the picker's eye on Forever.

### H. Docs

`README.md:30,32,56` (the Preview box, `/pc test`, the FAQ "How do I preview my edits"),
`docs/scope.md:11`, `docs/slash-dispatch.md:50,80-82,131`, `docs/debug.md:6,73,98-99`,
`docs/skins.md:19,47,60-66`, `docs/testing.md:242`, `docs/ARCHITECTURE.md:139-140,255-258`.

## 1.4 The client split

`retail+forever`. **Nothing exists on one client only**: one string list, no `ForClient`, `IsRetail`
or `IsForever` anywhere in `core/`, `modules/`, `settings/` or `defaults/`. **What differs** is the
default skin (`NS.DEFAULT_SKIN`, `core/SkinSetup.lua:23`), which recolors D2 to D5 and nothing in
chat. **Currency of game content:** the sample data names no item, spell, encounter, instance,
currency or affix id; it is three type-class constants. The 79 globals themselves are checked per
client by the seed contract (`docs/validate-seeds.md`) and in game by FOREVER-9; nothing here
re-derives them. So every matrix row carries the same cover on both clients except where a smoke row
exists on one (row R18).

## 1.5 Secret values and combat

- **Which values arrive secret:** none on any render path. PrettyChat handles no chat event and reads
  no unit, spell or aura; the client formats its own chat lines from the globals PrettyChat wrote. The
  `docs/ARCHITECTURE.md` LibKa0s paragraph records Compat declined for this reason: "the addon reads no
  spell, specialization or secret value".
- **Paths that could meet one:** the debug sink's format arguments and the diagnostics report's reads of
  the store and `_G`, both guarded by `Util.SafeToString` / `IsConcatSafe` (`core/CoreSetup.lua:56-66`)
  and a `rawequal` (`modules/Diagnostics.lua:169-170`). Their cases (`tests/test_debuglog.lua:156`,
  `tests/test_diagnostics.lua:259`) feed a hand-rolled table that raises on `..` and `tostring`. The
  kit's `tests/_kit/secrets.lua` (kit revision 38) also traps `==` between wrappers, indexing and
  arithmetic, which the hand-rolled table does not.
- **The combat transition:** no test mode to end and no simulation to refuse. The combat-scoped
  visibility's edges are covered headless (`tests/test_override.lua`, 20 `inCombat`/`outOfCombat`
  references; `tests/test_debug_coverage.lua:46`) and in game (OVR-4 – 6, STATE-5 – 6). `/pc config`
  refused in combat (`tests/test_lifecycle.lua:102`, COMBAT-1); a page opened in combat is covered
  (`tests/test_libka0s.lua:463`, COMBAT-2).
- **Restriction model:** none. The addon sends nothing (events-frames-taint-§11 does not reach it).

## 1.7 The baseline

Run once before any proposal, through `~/.claude/dev-copilot/bin/ka0s-bounded`, output to the
session scratchpad:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 73 files |
| `lua tests/run.lua` (Retail profile) | 731 passed, 0 failed, 1 skipped, 732 total |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 731 passed, 0 failed, 1 skipped, 732 total |
| `python3 -m pytest -q tools/seeds` | 21 passed |

Green. Phase 2 is not blocked on the baseline.
