# Test and sim mode re-look — 02 Coverage and standards check (2026-12-09)

Rows are 01's features and states; columns are the data sources 01 found. PrettyChat has **no test
mode, no unlock preview and no simulator**, so the `T`, `U` and `S` columns are `n/a` throughout
(frameless: preview-mode, "Utility addons with no positionable display: **N/A**"; the simulator is a
MAY not taken). The visible coverage is `P`, the one-shot previews:

- **P1** the Categories **Preview** box, **P2** the list hover, **P3** the `/pc test` report (and the
  **Test messages** button), **P4** the skin picker's console eye.
- **K** a headless case, run under both kit profiles. **M** a smoke row.

Cover is the same on Retail and WoW Forever for every row (one string list, one code path, 01 §1.4)
except where the **M** cell names a client.

## The matrix

| # | Feature or state | P1 | P2 | P3 | P4 | K | M | Note |
|---|---|---|---|---|---|---|---|---|
| R1 | Each category's rewritten line (79 strings, 8 categories) | P | — | P | P | `K:test_defaults.lua:every default renders`; `K:test_apply.lua` | `M:OVR-1`–`10`, `M:FOREVER-3`–`7` | P3 renders all 79 on both clients |
| R2 | Blizzard's original line | — | P | P | P | `K:test_override_report.lua:101`; `K:test_panel_categories.lua:425` | `M:PANEL-23`, `M:FOREVER-9` | the Original box beside P1 is read-only text, rendered by P2/P3 |
| R3 | A global this client never defined (`(original not available)`) | — | K | K | K | `K:test_override_report.lua:127,138`; `K:test_panel_categories.lua:425` | — | `K` only, and **not a gap**: all 79 globals resolve on both shipped clients at the TOC's `## Interface:` (FOREVER-9; Retail is the dump's source), so no player meets it |
| R4 | A master, category or string switch off (the line is Blizzard's) | — | — | P | — | `K:test_override.lua`; `K:test_override_report.lua:173` | `M:OVR-1`–`3`, `M:TEST-3`, `M:FOREVER-8` | P3 shows the original beside the format and says the toggles are ignored, so "off" is the Original line on screen |
| R5 | General visibility `inCombat` / `outOfCombat` / `never` | n/a | n/a | n/a | n/a | `K:test_override.lua` (20 cases' worth of `inCombat`/`outOfCombat`); `K:test_debug_coverage.lua:46` | `M:OVR-4`–`6`, `M:STATE-5`–`6` | combat-only state: `K` and `M` at best (1.5); no secret reaches the path |
| R6 | Stood down | — | — | P | — | `K:test_override_report.lua:173`; `K:test_disabled.lua` | `M:STATE-4`, `M:TEST-2` | the report's stood-down line, through the ungated Test messages button; `/pc test` is refused |
| R7 | Color escapes in the format | P | — | P | P | `K:test_render.lua:85` | `M:PANEL-15` | |
| R8 | Positional `%n$` | P | P | P | P | `K:test_render.lua:15` | — | WoW's `string.format` honors it in game; stock Lua degrades, which the case pins. No shipped enUS default uses it |
| R9 | `%c` | P | P | P | P | `K:test_render.lua:35,50` | — | rendered as `A`, not `*`; no shipped default uses it |
| R10 | An unrenderable stored format | P | — | P | — | `K:test_panel_categories.lua:570`; `K:test_override_report.lua:185` | — | reachable from a profile stored before the write gate |
| R11 | A blank or lone-`%` format, refused | n/a | n/a | n/a | n/a | `K:test_schema.lua:101`; `K:test_slash.lua:278` | `M:PANEL` (the blank-format refusal row) | a write refusal, not a drawn state |
| R12 | The report's filters: all, category, format string | — | — | P | — | `K:test_override_report.lua:154,302,334` | `M:TEST-4`, `M:TEST-5` | |
| R13 | Bad filter, no match | — | — | P | — | `K:test_override_report.lua:164`; `K:test_slash.lua` | `M:TEST-6` | |
| R14 | Footer singular and plural, `, %d errored` | — | — | P | — | `K:test_override_report.lua:55,185` | `M:TEST-5` | singular via a format-string filter |
| R15 | **A `%s` slot that live carries a link or a pre-colored value** (an item or currency link in its quality color, closed by its own `\|r`; a coin-textured money string; a name) | — | — | — | — | — | — | **Gap.** Every `%s` previews as the bare word `Sample` in the format's own color. Live, a link arrives in its own color and closes with its own `\|r`, so the color of text a player writes after `%s` without restating one is the client's answer to that reset, not the format's; the shipped defaults restate `\|cffffffff` after each `%s` (`defaults/Defaults.lua:19-35`), the hedge against exactly this. No preview shows the link's color or its reset, and no smoke row measures what each client draws after it. TS-1 |
| R16 | The largest plausible integer, a long or two-word name | n/a | n/a | n/a | n/a | — | `M:FOREVER-3` (a two-word name live) | nothing PrettyChat draws changes with value width: the chat frame wraps and P1 is a full-width box |
| R17 | The report's colors per skin | — | — | P | P | `K:test_override_report.lua:382,397,410,419,429` | `M:SKIN-35` | |
| R18 | The skin picker's eye (open with the sample, toggle, restore) | n/a | n/a | n/a | P | `K:test_skin_preview.lua` (11 cases) | `M:SKIN-34` Retail; **Forever —** | Forever's first-run picker opens on its own default skin (`NS.DEFAULT_SKIN`), and no row runs the eye there. TS-2 |
| R19 | A load without LibKa0s (the report to chat) | — | — | P | — | `K:test_override_report.lua:429` | `M:DEGRADED-6` | |
| R20 | The report's one pointer line, logging off and on | n/a | n/a | n/a | n/a | `K:test_panel.lua:315`; `K:test_slash.lua:459` | `M:TEST-7` | chat reply, not a preview |
| R21 | The Preview re-syncs on commit, Reset and `/pc set` | P | — | — | — | `K:test_panel_categories.lua:541,631` | `M:PANEL-16` | |
| R22 | The list hover | — | P | — | — | `K:test_panel_categories.lua:182` | `M:PANEL-23` | |
| R23 | The launcher tooltip | n/a | n/a | n/a | n/a | `K:test_launcher.lua` | `M:LAUNCH-4` | live state only; no sample data |
| R24 | `/pc diagnostics` | n/a | n/a | n/a | n/a | `K:test_diagnostics.lua` | `M:COMBAT-4`, `M:FOREVER-14` | live state only |
| R25 | A protected value reaching the debug sink or the diagnostics report | n/a | n/a | n/a | n/a | `K:test_debuglog.lua:156`; `K:test_diagnostics.lua:259` | — | hand-rolled metatable, not `Kit.secret`; covered as it stands (03, *Considered and not proposed*) |

`T`, `U` and `S` are omitted as columns: every cell would read `n/a` (frameless, no simulator).

### Totals (each client)

| | Rows | `P` (visible) | `K` only, or `K` + `M` | `—` | `n/a` |
|---|---|---|---|---|---|
| Retail | 25 | 16 (R1, R2, R4, R6–R10, R12–R14, R17–R19, R21, R22) | 5 (R3, R5, R11, R20, R25) | 1 (R15) | 3 (R16, R23, R24) |
| Forever | 25 | 16 (the same) | 5 (the same) | 1 (R15), plus R18's missing smoke row | 3 (the same) |

### Event-driven features with no scenario step

| Feature | Step that would exercise it, or why not |
|---|---|
| The client prints a rewritten line | Why not: the addon handles no chat event, so a scenario has no handler to deliver to; the line is the client's `string.format` over the global PrettyChat wrote, which P1 and P3 already run with typed arguments. |
| Combat-scoped visibility switching at combat edges | Why not: PrettyChat ships no simulator, and a simulator refuses in combat (preview-mode). `K` and `M` cover it (R5). |

## The standards check

Against standard v2.128.0 as fetched. Every citation exists in the fetched files.

### preview-mode, the test mode

| Rule | Verdict |
|---|---|
| A test mode on a positionable display (preview-mode, the second bullet) | **Not applicable.** No positionable display (`settings/Schema.lua:167-170`); "Utility addons with no positionable display: **N/A**". |
| Master controls *Test mode* row (options-ui-§15) | **Compliant by omission.** The frameless packing; "A frameless addon, which draws no positionable display" omits the row. The composer is told frameless (no `testModePath`). |
| Launcher *Test mode* entry (launcher-§2, preview-mode) | **Compliant by omission**: the entry is "where the addon has a test mode" (`core/LauncherSetup.lua:203`). |
| The marker and the strip (anti-patterns #97, #118) | **Not applicable**: no display draws placeholder data as a mode. The report is labeled as a sample in its own first line (`modules/Override.lua:768`). |
| The one-shot verb (options-ui-§15: "A one-shot test action ... MAY stay beside it as a verb or the composer's `leadButton`") | **Compliant**: `/pc test` and the **Test messages** `leadButton`. |
| *Test <thing>* and *Preview* naming (options-ui-§21, *Test and Preview*) | **Compliant**: *Test messages* (`settings/Schema.lua:193-196`); *Preview* is a drawn preview (P1). |
| The skin picker's preview (skinning-§10) | **Compliant**: mode `console`, the fourth in the order and the roster's recorded value; enter and exit through the console's own show and hide; every close restores (`tests/test_skin_preview.lua`). |
| The same render path (preview-mode, the **SHOULD** to feed the preview through the live path) | **Compliant**: `NS.RenderSample` is the client's own `string.format` over the stored format. |

### preview-mode, the simulator

**Not applicable.** No simulator (MAY not taken). Anti-patterns #112 and #126 have no subject; the
absence is held by `tests/test_menu_sim_scope.lua:82`. The Sim document's host contract (H1 to H10,
`docs/api/Sim/version-7.3.12.5-docs.md` at LibKa0s `v1.129.0`) binds nothing here.

### preview-mode, *Sample characters*

| Rule | Verdict |
|---|---|
| Rules 1 to 5 | **No named sample identity is shipped**, so nothing to grade. |
| Rule 6 and anti-pattern #128 (binds at the re-vendor of LibKa0s v1.113.0; the addon is on v1.129.0) | **Compliant as the addon reads it**: no sample-name list and no person literal outside `tests/` (`tests/test_sample_names.lua:77`). |
| The bare `Sample` placeholder in a person slot | **The standard is silent.** In a string such as `%s receives loot: %s.` the preview reads `Sample receives loot: Sample.` (`tests/test_sample_names.lua:92-98`), so the first `Sample` sits where a person's name sits. Rule 1's shape is "one capitalized word of 2 to 12 letters ... that starts `Sample` or `Mock`", which the bare word meets, and rule 6 says every named sample person "in a preview" comes from the library. The addon's reading, that a type-class placeholder filling every `%s` names nobody, is recorded in its suite, not in the standard. Filed as a standard gap for P4 (03, *Upstream items*), not graded. |

### preview-mode, *Kept current at every release*

| Count | Result |
|---|---|
| Applicability | "A frameless addon, with no positionable display and no simulator, owes only the *Not applicable* answer." The next bump (the first after v2.87.0; 1.7.0 predates it) records **Not applicable** under `## Preview and simulation data`. This bundle's inventory is the files-reviewed list. |
| Coverage | R1 to R25 above: one visible gap (R15), one missing Forever smoke row (R18). |
| Currency | Nothing to age: the sample data is three type-class constants and names no game content. The 79 globals are the seed contract's (`docs/validate-seeds.md`). |
| Fidelity | Every field the builder feeds is read: `NS.RenderSample` is called by P1, P2, P3 and the diagnostics report, and `NS.SampleArgs` by the write gate. No option, verb or control the previews name is gone (the suites in 01 F are green under both profiles). |

### Neighbors

| Rule | Verdict |
|---|---|
| slash-commands-§7 (the disabled state is total) | **Compliant**: `/pc test` is a feature verb the gate refuses while stood down (`settings/Slash.lua:122-131`, STATE-4); the panel's button is not a verb and its report says the addon is off. |
| events-frames-taint-§11 (chat sent as the player) | **Not applicable**: nothing is sent; the report prints locally. |
| localization (labels through `L`, names never) | **Compliant**: the report's labels and footer are routed (`modules/Override.lua:697-737` (`Name: ` to the footer at `:732-733`)); the placeholder is data. The English-only shipping decision is the ratified `localization-§1` row. |
| savedvariables (session-only stores) | **Compliant**: the builder keeps nothing; the eye's `sampled` flag is a file local (`core/SkinSetup.lua:290`). |
| testing-§5 (the case inventory and badge), testing-§12 (a test that cannot fail) | **Compliant**: every preview case asserts rendered content (01 F); `docs/test-cases.md` is generated. |
| automated-tests-§5, documentation-§3 | The re-look's record is this bundle; `docs/test-sim/` is registered in the Documentation map at Phase 2b's first commit, as a directory. |
