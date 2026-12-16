# Test and sim mode re-look — 02 Coverage and standards check (2026-12-16)

Rows are 01's release features and states; columns are the data sources 01 found. PrettyChat has
**no test mode, no unlock preview and no simulator**, so `T`, `U` and `S` would read `n/a` in every
cell (frameless: preview-mode, "Utility addons with no positionable display: **N/A**"; the simulator is
a MAY not taken) and are omitted as columns. The visible sources are the one-shot previews:

- **P1** the Categories **Preview** box, **P2** the list hover, **P3** the report (`/pc test`, **Test
  messages**, **Test this category**), **P4** the skin picker's console eye.
- **K** a headless case, run under both kit profiles. **M** a smoke row (client as 01, G says).

The Window tab (F1) and the console's own fade (F2-F5, F8, F9) are the library's windows and the
settings panel drawing the player's **live settings**, not previews: their P cells are `n/a`, and the
player reaches each state by moving the setting and opening the console. Their cover is `K` and `M`.

## The matrix

### Rows carried from 2026-12-14, re-read at HEAD

The 2026-12-14 matrix (R1-R24 there) after its fixes landed. Rows not listed are unchanged from that
bundle and fully covered there.

| # | Feature or state | P1 | P2 | P3 | P4 | K | M | Note |
|---|---|---|---|---|---|---|---|---|
| R7 | A `%s` that live carries plain text (a skill name, a zone name) previews in the format's own color | P | P | P | P | `K:test_render.lua` (plain-slot cases), `K:test_panel_categories.lua:633` | `M:TEST-9`, `M:FOREVER-18` | closed by TS-1 of 2026-12-14 (`PLAIN_SLOTS`) |
| R11, R13 | The gate notice's lines and its `pc.warn` on Forever | n/a | n/a | n/a | n/a | `K:test_panel_categories.lua`, `K:test_skin_surfaces.lua` | `M:PANEL-10`, `M:FOREVER-19` | closed by TS-2 of 2026-12-14 |
| R21, R22 | The category-off note under a `formatstring` filter; beside the stood-down line | — | — | P | — | `K:test_override_report.lua:219`, `:238` | `M:TEST-10` | closed by TS-3 of 2026-12-14 |
| R25 | **The eleven link-slot PC-23 lines (`ERR_SKILL_UP_SI`'s siblings: learned spell, ability, passive, recipe, discovery, the six collection adds): does the live name arrive as a link (the green placeholder is right) or as plain text (the Preview draws the wrong color)?** | P | P | P | P | n/a (the client's argument cannot be read offline) | **—**: TEST-9 asks for the record, and its Result is signed with none written | **Gap.** Whether P1-P4 draw these slots as the live line does is unknown on either client. TS-2 |

### Rows new since 2026-12-14: the fade (FF-1, FF-2) and the v1.135.0 grip

| # | Feature or state | P1 | P2 | P3 | P4 | K | M | Note |
|---|---|---|---|---|---|---|---|---|
| F1 | The Window tab: three rows, defaults, order, sliders grayed while off, reload, profile switch, reset | n/a | n/a | n/a | n/a | `K:test_window_tab.lua` (`:46`-`:127`) | `M:PANEL-30`, `M:PANEL-7`, `M:FOREVER-20` | live panel |
| F2 | The console fades in and out at the tab's durations | n/a | n/a | n/a | n/a | `K:test_window_tab.lua:141`, `:160` | `M:DIAG-29`, `M:FOREVER-20` | |
| F3 | A show mid fade-out reverses; the checkbox reads the logical state | n/a | n/a | n/a | n/a | `K:test_window_tab.lua:160` (by `NS.DebugLog:Show`) | `M:DIAG-30`, `M:FOREVER-20` | |
| F4 | 0 s and the fade off act at once | n/a | n/a | n/a | n/a | `K:test_window_tab.lua:183` | `M:DIAG-31`, `M:DIAG-32`, `M:FOREVER-20` | |
| F5 | The copy window fades the same way | n/a | n/a | n/a | n/a | the library's suite | `M:DIAG-33`, `M:FOREVER-20` | library-owned |
| F6 | **A report (`/pc test`, Test messages, Test this category) opens the console through the fader: a fade-in from closed, and a fade-out reversed when asked mid fade-out, its lines landed at full strength** | — | — | P | — | **—**: no case drives `TestToConsole` under the live fade mode | **—**: DIAG-29..33 open the console with `/pc debug` only | **Gap.** The report is the preview the player reads; its reveal now runs through `D:IsShown()`/`D:Show()` (`libs/LibKa0s/DebugLogDiagnostics.lua:646`) and nothing pins the pairing in this addon. TS-1 |
| F7 | **The picker's eye toggles the console through the fader: `exit` reads closed from the start of the fade-out; `enter` during it reverses with no second sample** | — | — | — | P | **—**: `tests/test_skin_preview.lua` runs under the kit's `instant` mode, so no fade-out is ever in flight | **—**: SKIN-34 and FOREVER-16 were signed before the fade | **Gap.** TS-1 |
| F8 | The folded console | n/a | n/a | n/a | n/a | the library's suite | `M:RV-133` (its fold) | no test mode, so no `spec.marker` and no mode word to carry |
| F9 | The console's grip on v1.135.0 | n/a | n/a | n/a | n/a | the library's suite | `M:RV-135` | the console is not lockable |

### Totals (each client)

| | Rows | `P` (visible) | `K` + `M` only (`n/a` for previews) | of which carry a `—` | `n/a` |
|---|---|---|---|---|---|
| Retail | 13 (R7, R11/R13, R21/R22, R25, F1-F9) | 5 (R7, R21/R22, R25, F6, F7) | 8 (R11/R13, F1-F5, F8, F9) | 3 (R25, F6, F7) | 0 |
| Forever | 13 | 5 (the same) | 8 (the same) | 3 (the same) | 0 |

Before this bundle's fixes, three rows a player can see (R25, F6, F7) carry a `—`. Every other release
row is covered by a case and an owner-marked smoke row on both clients.

### Event-driven features with no scenario step

| Feature | Step that would exercise it, or why not |
|---|---|
| The client prints one of the fifteen PC-23 lines | Why not: the addon handles no chat event, so a scenario has no handler to deliver to (2026-12-14, unchanged). |
| The console fades in or out | Why not: no event. A show or hide the player asks for is the trigger. |

## The standards check

Against standard **v2.134.0** as fetched. Every citation exists in the fetched files.

### preview-mode, the test mode and the previews

| Rule | Verdict |
|---|---|
| A test mode on a positionable display (preview-mode, the test-mode bullet) | **Not applicable**: frameless. The release added no display. |
| *A display fades in and out* (preview-mode, MUST from the re-vendor of `LibKa0s v1.134.0`, v2.133.0; anti-pattern #134) | **Not applicable to an own display** (none). The library windows PrettyChat shows fade through the library, configured by the Window tab (standalone-windows, *Fading in and out*); the eye's toggle reads the fader's logical state (`core/SkinSetup.lua:297-300` → `D.IsShown` → `W.FadeShown`), as the rule asks of a toggle. **Compliant**; TS-1 pins it. |
| *A minimized window keeps a marker, and from `LibKa0s v1.134.0` the marker is the fold's own* | **Not applicable**: PrettyChat has no test or sim mode, so the console's fold has no mode to answer. |
| The marker on a one-shot preview drawn in a window (preview-mode, *A preview that is not the test mode wears the test strip*, v2.129.0) | **Not applicable, Claude's call carried from 2026-12-09 and 2026-12-14**: the console is the library's debug-logging surface (debug-logging), not a display of the addon's; the report opens with its own title line and each line carries the console's `Test` tag (`settings/Panel.lua:191-199`; `modules/Override.lua:809`). Recorded in 03 so the owner can overrule it. |
| options-ui-§15, the *Test mode* row; options-ui-§21, *Test and Preview* naming | **Compliant by omission** (frameless) and **compliant** (*Test messages*, *Test this category*), unchanged. |
| The same render path (preview-mode, the **SHOULD**) | **Compliant** for R7 since TS-1 of 2026-12-14; **unknown for R25** until TEST-9's record exists (03, TS-2). |
| No invented game-content id (preview-mode, v2.129.0) | **Compliant**: no id. |
| skinning-§10, the picker's preview | **Compliant**: mode `console`; the eye now opens and closes a fading console (F7). |

### preview-mode, the simulator

**Not applicable.** No simulator. Anti-patterns #112 and #126 have no subject; the Sim document's host
contract (`docs/api/Sim/version-9.3.13.8-docs.md` at LibKa0s `v1.135.0`) binds nothing.

### preview-mode, *Sample characters*

**Compliant**: no named sample person; `tests/test_sample_names.lua` guards the tree; the bare word
`Sample` is a type-class placeholder (*What the rules name, and what they do not*).

### preview-mode, *Kept current at every release*

| Count | Result |
|---|---|
| Applicability | A frameless addon with no simulator "owes only the *Not applicable* answer". The 2.0.0 release answered **Refreshed**, citing the 2026-12-09 bundle. The next bump may answer **Refreshed** citing this bundle's and the 2026-12-14 bundle's commits, or **Not applicable**; the owner chooses at `/dev-copilot:bump-version` Step 1b. |
| Coverage | Every release feature the previews draw appears in them (the fifteen strings, the plain slots, the category-off note). Gaps: R25 (an unrecorded live check), F6 and F7 (a preview path through the new fade with no case or row). |
| Currency | Nothing to age: the sample data names no game content. |
| Fidelity | Every field the builder feeds is still read; every driver calls `TestToConsole`; the eye's `isActive` reads the logical state. |

### Neighbors

| Rule | Verdict |
|---|---|
| slash-commands-§7 (the disabled state is total) | **Compliant**, unchanged: `/pc test` refused while stood down; Test this category grays; Test messages ungated by design. |
| standalone-windows, *Fading in and out*; debug-logging | **Compliant**: the console and its copy window are routed by the library; PrettyChat registers its fade config once (`core/PrettyChat.lua:52-53`). |
| events-frames-taint-§11 | **Not applicable**: nothing is sent. |
| localization | **Compliant**: the Window tab's words are the library's `WINDOW_STRINGS` (FF-2's recorded call; PrettyChat ships enUS only). |
| savedvariables | **Compliant**: `window.*` is profile-scoped and additive, no schema step (FF-2). The eye's `sampled` flag is session state. |
| testing-§5, testing-§12 | **Compliant**: the inventory and badge stand at 768 (`docs/test-cases.md`, README). TS-1's cases must be shown red by breaking what they pin. |
| automated-tests-§5, documentation | This bundle is the re-look's record; `docs/test-sim/` is already registered in the Documentation map. |
