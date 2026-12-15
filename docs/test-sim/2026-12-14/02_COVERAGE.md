# Test and sim mode re-look — 02 Coverage and standards check (2026-12-14)

Rows are 01's focus-area features and states; columns are the data sources 01 found. PrettyChat has
**no test mode, no unlock preview and no simulator**, so `T`, `U` and `S` would read `n/a` in every
cell (frameless: preview-mode, "Utility addons with no positionable display: **N/A**"; the simulator
is a MAY not taken) and are omitted as columns. The visible sources are the one-shot previews:

- **P1** the Categories **Preview** box, **P2** the list hover, **P3** the report (`/pc test`, **Test
  messages**, and from PC-22 **Test this category**), **P4** the skin picker's console eye.
- **K** a headless case, run under both kit profiles. **M** a smoke row, Retail unless it says both or
  Forever.

The rows on the gate notice, the muted tabs and the button's own chrome (R9-R18, R23) are the settings
panel drawing the player's **live settings** in its own canvas. They are not previews and owe no
placeholder (preview-mode, the marker bullet: "a preview drawn only inside the settings panel's own
canvas, which is not a display"), so their P cells are `n/a`, and the player reaches each state by
flipping the setting, which costs nothing. Their cover is `K` and `M`.

The whole-addon matrix of 2026-12-09 (R1-R25 there) is not re-drawn: nothing the batch changed moves
any of its rows except that its R1 now counts 94 strings, not 79, and its R12 gains a third driver (B4).

## The matrix (focus area)

| # | Feature or state | P1 | P2 | P3 | P4 | K | M | Note |
|---|---|---|---|---|---|---|---|---|
| R1 | Skill Up line under both keys (`SKILL_RANK_UP`, `ERR_SKILL_UP_SI`), one default | P | P | P | P | `K:test_defaults.lua:388`; every default renders | `M:OVR-11` both, `M:FOREVER-17` | |
| R2 | Skill gained, recipe learned, recipe discovered | P | P | P | P | `K:test_defaults.lua` (renders, signatures) | `M:OVR-11` both | |
| R3 | Zone explored (`ERR_ZONE_EXPLORED`) | P | P | P | P | `K:test_defaults.lua` | `M:OVR-12` both | |
| R4 | Learned spell, ability, passive | P | P | P | P | `K:test_defaults.lua` | `M:OVR-12` both | |
| R5 | The six collection adds | P | P | P | P | `K:test_defaults.lua` | `M:OVR-12` (Retail live; Forever may never fire them) | the previews draw them on both clients, which is the only way a Forever player sees them |
| R6 | The fifteen originals on each client | — | P | P | P | `K:test_override_report.lua` (snapshot seeded per global by `tests/loader.lua`) | `M:FOREVER-9` (94, pending re-sign) | |
| R7 | **A `%s` that live carries plain text (a skill name, a zone name) previews in the format's own color** | — | — | — | — | — | — | **Gap.** Every `%s` previews as `\|cff1eff00Sample\|r` (01, A). The Skill Up default wraps its slot in its own color, `\|cfff6b26b%s\|cffffffff`, so the Preview draws `Sample` in uncommon green where the live line draws `First Aid` in the default's orange: the placeholder's escape overrides the color the player chose for the slot. The same on `ERR_SKILL_GAINED_S` and `ERR_ZONE_EXPLORED` (`\|cffcccccc%s`). P1 to P4 all draw the wrong color, so the cell is `—`, not `P`. TS-1 |
| R8 | The skill rank at its extremes (1, the cap) | n/a | n/a | n/a | n/a | — | `M:OVR-11` | nothing PrettyChat draws changes with the width of the value; 42 stands in |
| R9 | Tradeskill and Misc lists and tab tooltips name the new rows | n/a | n/a | n/a | n/a | `K:test_panel_categories.lua` (partition counts, tooltips); `K:test_locale.lua` | `M:OVR-11`, `M:OVR-12`, `M:PANEL-24` | live panel |
| R10 | Gate notice absent with both gates open | n/a | n/a | n/a | n/a | `K:test_panel_categories.lua` (PC-20 cases) | `M:PANEL-10` | |
| R11 | Each of the four gate lines; Enable off wins | n/a | n/a | n/a | n/a | `K:test_panel_categories.lua` (each gate's line, first, in `pc.warn`; Enable-off wins) | `M:PANEL-10` Retail; **Forever —** | TS-2 |
| R12 | The notice follows a write: open page, hidden page on next show, a profile switch | n/a | n/a | n/a | n/a | `K:test_panel_categories.lua` (hidden page redraws on next show; a notify that moves no gate redraws nothing) | `M:PANEL-27` | |
| R13 | The notice in `pc.warn` per skin | n/a | n/a | n/a | n/a | `K:test_skin_surfaces.lua` (a gate closed to see it) | `M:PANEL-10` (one non-default skin, Retail); **Forever —** | Forever's first run picks the WoW Forever skin, whose `sem.warn` the notice follows; no row reads it there. TS-2 |
| R14 | The notice reports the setting, not the live combat state | n/a | n/a | n/a | n/a | `K:test_panel_categories.lua` (`gateState` reads `GetVisibility`) | `M:PANEL-10` (combat edge with the page open) | |
| R15 | A category's tab muted while its Enable is off | n/a | n/a | n/a | n/a | `K:test_panel_categories.lua` (PC-21 cases, TabStrip spec spy) | `M:PANEL-28` both | the alpha and font are the library's, pinned in its suite |
| R16 | A selected muted tab keeps the selected look | n/a | n/a | n/a | n/a | `K:test_panel_categories.lua` | `M:PANEL-28` both | |
| R17 | Muted on a hidden page's next show; a category reset restores | n/a | n/a | n/a | n/a | `K:test_panel_categories.lua` | `M:PANEL-28` both | |
| R18 | Test this category: half-width line, label, tooltip, skin | n/a | n/a | n/a | n/a | `K:test_panel_categories.lua:150` | `M:PANEL-29` both | |
| R19 | Its click writes only that category's report, with the header and one pointer | — | — | P | — | `K:test_panel_categories.lua:169` | `M:PANEL-29` both | |
| R20 | The report's category-off note under the header | — | — | P | P | `K:test_override_report.lua:189` | `M:TEST-3`, `M:PANEL-29` both | P4 shows it when the picker opens with a category off |
| R21 | The category-off note under a `formatstring` filter (one string of an off category) | — | — | P | — | **—** | **—** | `printCategoryBlock` writes the note for any filter (`modules/Override.lua:727-731`); no case or row pins it. TS-3 |
| R22 | The category-off note beside the stood-down line (**Test messages** while disabled, a category off) | — | — | P | — | **—** | **—** | both notes print, the stood-down line first; no case or row pins the pair or its order. TS-3 |
| R23 | Test this category grayed while stood down, live with the category off | n/a | n/a | n/a | n/a | `K:test_panel_categories.lua:181` | `M:PANEL-29` both | |
| R24 | The console eye's sample carries the new strings | — | — | — | P | `K:test_skin_preview.lua` (the eye runs the report's act) | `M:SKIN-34`, `M:FOREVER-16` (signed before the batch; the act is unchanged) | |

### Totals (each client)

| | Rows | `P` (visible) | `K` + `M` only (`n/a` for previews) | `—` | `n/a` |
|---|---|---|---|---|---|
| Retail | 24 | 11 (R1-R6, R19-R22, R24) | 11 (R9-R18, R23) | 1 (R7) | 1 (R8) |
| Forever | 24 | 11 (the same) | 11, of which R11 and R13 have **no Forever smoke row** | 1 (R7) | 1 (R8) |

Of the 11 visible rows, two (R21, R22) are drawn by P3 with **no** case or row behind them.

### Event-driven features with no scenario step

| Feature | Step that would exercise it, or why not |
|---|---|
| The client prints one of the fifteen new lines | Why not: the addon handles no chat event, so a scenario has no handler to deliver to; the line is the client's `string.format` over the global, which P1 to P4 already run with typed arguments. |
| The gate notice and the muted tabs follow a settings write | Why not: no event. The player's settings write is the trigger, and flipping the setting is the cheapest way to see each state. |

## The standards check

Against standard v2.132.0 as fetched. Every citation exists in the fetched files.

### preview-mode, the test mode and the previews

| Rule | Verdict |
|---|---|
| A test mode on a positionable display (preview-mode, test-mode bullet) | **Not applicable**: frameless; "Utility addons with no positionable display: **N/A**". The batch added no display. |
| options-ui-§15, the *Test mode* row; a one-shot test action as a verb or `leadButton` | **Compliant by omission** (frameless packing). **Test this category** is a one-shot test action on the Categories page; §15's sentence places one beside the mode as a verb or the composer's `leadButton`, and a per-category act on its category's own tab is outside the Master-controls row the paragraph governs. |
| options-ui-§21, *Test and Preview* naming | **Compliant**: *Test this category* is *Test <thing>*, never a bare *Test*. *Preview* still names only the drawn Preview box. |
| The marker (anti-patterns #97, #118) | **Not applicable**: the report labels itself in its own first line (`modules/Override.lua:784`); the gate notice and the muted tabs are the panel canvas drawing live settings. |
| The same render path (preview-mode, the **SHOULD**) | **Compliant in mechanism, not in result, for R7**: `NS.RenderSample` is the client's own `string.format`, but its one `%s` argument carries a color the live argument does not carry on a plain-text slot, so the Preview no longer draws what the live line draws there. Not a MUST finding; ranked P2 (03, TS-1). |
| No invented game-content id (preview-mode, v2.129.0) | **Compliant**: the sample data names no id. |
| skinning-§10, the picker's preview | **Compliant**: mode `console`; the eye's sample now carries the new strings through the same act (R24). |

### preview-mode, the simulator

**Not applicable.** No simulator. Anti-patterns #112 and #126 have no subject; the Sim document's host
contract (`docs/api/Sim/version-9.3.13.7-docs.md` at LibKa0s `v1.133.0`) binds nothing.

### preview-mode, *Sample characters*

| Rule | Verdict |
|---|---|
| Rules 1 to 6, anti-pattern #128 | **Compliant**: no named sample person; `tests/test_sample_names.lua` guards the tree. |
| *What the rules name*, a type-class placeholder (v2.129.0) | **Compliant**: the bare word `Sample`, never a person's shape. TS-1's plain slot keeps the bare word, so it stays inside this paragraph. The 2026-12-09 bundle's upstream standard gap is closed by this paragraph. |

### preview-mode, *Kept current at every release*

| Count | Result |
|---|---|
| Applicability | The 2.0.0 release answered **Refreshed** (`docs/automated-tests/20261210-234155/ANALYSIS.md`). The next bump owes the section again; this bundle and its Phase 2 commits are its evidence. |
| Coverage | R1-R24: every new string draws in every preview; one visible fidelity gap (R7); two drawn states with no case or row (R21, R22); two missing Forever smoke rows (R11, R13). |
| Currency | Nothing to age in the sample data. The fifteen globals are the seed contract's, present with identical conversions on both clients (PC-23), re-read in game by FOREVER-9. |
| Fidelity | Every field the builder feeds is still read; the new driver B4 calls the same `TestToConsole` act. R7 is a fidelity shortfall of the data, not a broken read. |

### Neighbors

| Rule | Verdict |
|---|---|
| slash-commands-§7 (the disabled state is total) | **Compliant**: `/pc test` is refused while stood down; **Test this category** grays (`settings/Panel.lua:612`); **Test messages** stays ungated by design and its report says the addon is off. The two buttons differ on purpose (01, side finding in 03). |
| events-frames-taint-§11 | **Not applicable**: nothing is sent. |
| localization | **Compliant**: the four gate lines, the button's label and tooltip, the category-off note and the tab tooltips go through `L` (`settings/Panel.lua:596,601,811-816`; `modules/Override.lua:730`). The placeholder is data. |
| savedvariables | **Compliant**: the ctx's `__pcGate` and `__pcMuted` are session state on the page's context. |
| testing-§5, testing-§12 | **Compliant**: the inventory and badge were regenerated for the batch (`d96304c`, 753 cases); the PC-21 cases assert the spec's `muted` flag, which goes red if the host stops passing it. |
| automated-tests-§5, documentation | This bundle is the re-look's record; `docs/test-sim/` is already registered in the Documentation map. |
