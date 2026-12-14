# Test and sim mode re-look — 03 Fix list (2026-12-14)

Ranked by priority. **No P1**: no MUST finding on a preview surface, no broken read, no currency error
(02, the standards check). PrettyChat is frameless and ships no simulator, so no row adds a test-mode
data set, a held state word or a scenario: the fixes are to the one-shot previews' data, the suites,
the smoke sheet and the docs.

## Owner approval

The owner's instruction in this conversation, 2026-12-14: **"add test mode/sim mode data for all the
new features you added - e.g. in AbsorbTracker, add sim mode data for the new heal absorbs"**. Under it,
and as the run lead relayed it, every P1 row and every P2 or P3 row that closes a gap on one of the
2026-12-13 batch's features (the restyled skill-up and progression lines, the per-category Test button,
the grayed tab of a disabled category, the gate notice) is **APPROVED**. Rows about older features are
**DEFERRED** for the owner to choose later.

| ID | Priority | Status | Feature |
|---|---|---|---|
| TS-1 | P2 | **APPROVED** | the skill-up and progression lines (PC-23) |
| TS-2 | P3 | **APPROVED** | the gate notice (PC-20) |
| TS-3 | P3 | **APPROVED** | Test this category and its category-off note (PC-22) |
| TS-4 | P3 | **APPROVED** | Test this category (PC-22), doc line |
| TS-5 | P2 | DEFERRED | older strings' plain-text slots (pre-batch) |

## The fix list

### TS-1 (P2, APPROVED) — a skill or zone slot previews in link green, not in the player's color

| Field | Value |
|---|---|
| Closes | 02, R7 (`—` on both clients) |
| Evidence | `modules/Override.lua:538-542` (`CLASS_SAMPLE.string = "\|cff1eff00Sample\|r"`) and `:614-628` (one placeholder per class, no per-string input); `NS.RenderSample(fmt)` (`:635`) takes the format alone. The Skill Up default wraps its slot as `\|cfff6b26b%s\|cffffffff` (`defaults/Defaults.lua:432-441`), so the Preview reads `\|cfff6b26b\|cff1eff00Sample\|r\|cffffffff`: `Sample` in green. Live, the client passes the skill name as plain text, so the line reads `First Aid` in the default's orange. The same on `ERR_SKILL_GAINED_S` (`+ %s`, white) and `ERR_ZONE_EXPLORED` (`\|cffcccccc%s`). README.md:44 tells the player the Preview shows "what color your text picks up after the slot", which is true of a link slot and false of these. |
| What the player meets | They recolor the skill name in the Preview, the Preview keeps it green, and the first live skill-up draws it in their color: the one preview of a line they cannot trigger at will draws the slot wrong. |
| Fix kind | **data** (a per-string plain-slot hint for the sample builder), **smoke**, **doc** |
| Claude's call: the data | A table `PLAIN_SLOTS` beside `CLASS_SAMPLE` in `modules/Override.lua`, keyed by global name, listing the conversion indexes whose argument arrives live as plain text: `SKILL_RANK_UP = { 1 }`, `ERR_SKILL_UP_SI = { 1 }`, `ERR_SKILL_GAINED_S = { 1 }`, `ERR_ZONE_EXPLORED = { 1 }`. A plain slot gets the **bare word `Sample`** with no escape, so it draws in whatever color the format sets before it. `NS.RenderSample(fmt, globalName)` gains the optional name; a nil name (the write gate's `NS.SampleArgs`, the diagnostics count) renders exactly as today. The names are passed by the Preview (`settings/Panel.lua:435`), the list hover (`:523`) and the report (`printStringRow`, `modules/Override.lua:700-718`, both Original and Formatted). |
| Claude's call: which keys | Only the four whose `%s` is certainly plain text live (a skill name, a zone name). The other eleven new keys carry a spell, recipe, ability or collectible that may arrive as a hyperlink with its own color and reset, which the link-green placeholder already models; which of them arrive plain is not known offline, so TEST-9 records it, and a key it shows plain joins the table in a later change. |
| Characterization test | `tests/test_render.lua`, `a plain-text slot previews in the format's own color (TS-1 of 2026-12-14)`: `NS.RenderSample(NS.Defaults.Tradeskill.strings.SKILL_RANK_UP.default, "SKILL_RANK_UP")` contains `\|cfff6b26bSample\|cffffffff` and no `\|cff1eff00`. `-- red under:` the builder ignoring the name (today's `\|cfff6b26b\|cff1eff00Sample\|r`). Seen red before the table lands. Two guards beside it: a link-slot key (`ERR_LEARN_RECIPE_S`) and a nil name still render `\|cff1eff00Sample\|r` (the 2026-12-09 case stays green); every `PLAIN_SLOTS` key is a shipped default and each listed index is a `%s` of its default's conversion sequence. One panel case in `tests/test_panel_categories.lua`: the Preview of Tradeskill ▸ *Skill Up* reads the plain word. |
| Smoke owed | **TEST-9** (Retail) and **FOREVER-18** (Forever), Results blank: on Categories ▸ Tradeskill ▸ *Skill Up*, the Preview shows `Sample` in the orange the default gives the skill name, not green; set New's slot color to green (`\|cff00ff00%s`) and the Preview follows; skill up and compare the live line. Then, for each other new line met live (a spell, recipe, discovery, mount, pet, toy, heirloom, appearance or campsite), record whether its name arrived in a link's color or as plain text. **Fail:** the Preview's slot color and the live line's disagree. |
| Docs | `README.md:44` (a skill or zone name previews in your color, a link in the link's), `docs/testing.md:247-248` (the placeholder's two forms), `docs/ARCHITECTURE.md:140` (`NS.RenderSample`'s name argument and its readers), `docs/test-cases.md` and the README badge regenerated |
| Clients | both (the four keys exist on both; the data names no game content) |
| Test churn | No existing expectation moves: every current case renders without a name, or renders a key not in the table. The case count grows by the new cases. |

### TS-2 (P3, APPROVED) — the gate notice has no Forever smoke row

| Field | Value |
|---|---|
| Closes | 02, R11 and R13, the Forever `M` cells |
| Evidence | PANEL-10 and PANEL-27 are Retail rows (`docs/smoke-tests.md`, *Before you start*: every check outside the WoW Forever section runs on Retail); the WoW Forever section (FOREVER-1 to 17) names neither. A Forever first run picks the WoW Forever skin (`NS.DEFAULT_SKIN`, FOREVER-12), whose `sem.warn` the notice's `pc.warn` follows (`core/SkinSetup.lua:116`), and no row reads the notice there. |
| Fix kind | **smoke** |
| Files | `docs/smoke-tests.md` (the WoW Forever section, its index row, the pending sign-off list) |
| Characterization test | none owed: one code path for both clients, and `tests/test_panel_categories.lua`'s PC-20 cases and `tests/test_skin_surfaces.lua` run green under `KA0S_KIT_CLIENT=forever`. This is the in-game read only. |
| Smoke owed | **FOREVER-19**, Results blank: on Forever with the WoW Forever skin, open Categories with both gates open (no line); untick *Enable PrettyChat* (the Enable line, in the skin's warning color, readable on its background); tick it and set General visibility to Never, Only in combat, Only out of combat in turn (each one's line); back to Always (gone). `/pc set General.visibility never` with the page open → the line appears without a click. **Fail:** a missing or stale line, a color that does not read as a warning on the WoW Forever skin, or a Lua error. |
| Clients | Forever |

### TS-3 (P3, APPROVED) — two states of the category-off note with no case or row

| Field | Value |
|---|---|
| Closes | 02, R21 and R22 (`K` and `M` both `—`) |
| Evidence | `printCategoryBlock` writes the note for every filter (`modules/Override.lua:727-731`), so `/pc test formatstring <NAME>` for a string of an off category prints it, and **Test messages** while stood down with a category off prints the stood-down line (`:784-786`) and then the note. `tests/test_override_report.lua:189` runs the category filter only; `:176-178` runs the stood-down line with every category on. |
| Fix kind | **suite-only** cases and **smoke** |
| Files | `tests/test_override_report.lua`; `docs/smoke-tests.md` (TEST section) |
| Characterization tests | (a) `the category-off note follows a formatstring filter into its one block`: `Loot.enabled = false`, `Test({kind="formatstring", value="LOOT_ITEM_SELF"})` → the line after `Category: Loot` holds `(Enable Loot is off`, and one `Name:` line. (b) `stood down with a category off, both notes print, the addon's first`: `/pc disable` path (`Schema.Set("General.enabled", false)`) and `Loot.enabled = false`, `Test({kind="category", value="Loot"})` → line 2 is the stood-down line and the line after the Loot header is the category-off note. `-- red under:` the note gated on the `category` filter kind, or written above the header. Both describe shipped behavior, so they pass on arrival; each is shown red by temporarily breaking the condition it pins (`testing-§12`), then restored. |
| Smoke owed | **TEST-10** (Retail), Results blank: untick *Enable Loot*, `/pc test formatstring LOOT_ITEM_SELF` → the Loot header, the category-off line, the one block. Then `/pc disable` and General ▸ **Test messages** → the stood-down line second, and the Loot block opens with its category-off line. `/pc enable`, tick *Enable Loot*. **Fail:** a missing note, the two notes in the other order, or a Lua error. |
| Clients | both (the cases run under both kit profiles; the row is Retail, the code path is shared) |

### TS-4 (P3, APPROVED) — the slash reference does not name the button that runs `/pc test category`

| Field | Value |
|---|---|
| Closes | 01, H: `docs/slash-dispatch.md:81` |
| Evidence | The row for `/pc test category <name>` names the filter and its lookup, not the Categories tab's **Test this category**, which runs the same act through `TestToConsole` (`settings/Panel.lua:598-600`), nor the category-off note the report now writes. `README.md:46` and `docs/settings-panel.md` already describe the button. |
| Fix kind | **doc** |
| Files | `docs/slash-dispatch.md` |
| Characterization test | none (doc only); `tests/test_doc_structure.lua` stays green |
| Smoke owed | none |
| Clients | both |

### TS-5 (P2, DEFERRED) — older strings' plain-text slots preview in link green too

| Field | Value |
|---|---|
| Closes | the same shape as R7 on strings the batch did not add: Reputation's faction name, Experience's creature name, `ERR_ZONE_EXPLORED_XP`'s zone, the `_OTHER` strings' player names, Money's coin string |
| Why deferred | These strings predate the 2026-12-13 batch, so under the owner's instruction they wait for the owner's choice. TS-1's `PLAIN_SLOTS` table is the mechanism; extending it is a data change per key, best done once TEST-9 has recorded which slots arrive plain live. |
| Fix kind | **data**, **smoke** |
| Clients | both |

## Claude's calls on the open decisions

The command's open decisions were answered without a question, as the run lead instructed:

- **Which P2 and P3 rows to take now:** every row on a batch feature (TS-1 to TS-4); TS-5 deferred.
- **Scenario names and state words:** none. PrettyChat has no test mode and no simulator, so there is no
  state word to spell and no scenario to name. The approved data change is a hint table, named
  `PLAIN_SLOTS`, and its placeholder is the bare word `Sample`.
- **Smoke IDs:** TEST-9 and FOREVER-18 (TS-1), FOREVER-19 (TS-2), TEST-10 (TS-3). If TS-1 is dropped, TS-2's
  row takes FOREVER-18.
- **Which new keys are plain:** the four certain ones only (TS-1, *Claude's call: which keys*).

## Considered and not proposed

- **A test mode, a held state word or a scenario for the gate notice or the muted tabs.** They draw the
  player's live settings inside the settings panel's canvas, outside preview-mode's marker rule, and
  flipping the setting is the cheapest way to see each state (02, the note above the matrix).
- **A preview of the link-carrying new keys in their own link color** (spell blue for
  `ERR_LEARN_SPELL_S`, an appearance's quality). The green placeholder models a link's own color and
  reset, which is what the player's format has to live with; the hue was ruled in the 2026-12-09 bundle
  (TS-1 there, option (a)).
- **R8, the skill rank's extremes.** Nothing PrettyChat draws changes with the width of a value.
- **A Forever row for the muted tabs or Test this category.** PANEL-28 and PANEL-29 already run on both
  clients.

## Trade-offs

| Trade-off | Choice and why |
|---|---|
| One data set against many states | One builder, one new input (the global name). A per-string hint keeps every other string's preview exactly as it is. |
| Overflow without noise | Not applicable: the report scrolls in the console; nothing PrettyChat lays out fills or overflows. |
| Determinism | Kept: constants and a static table. |
| A scenario against a suite case | No scenario (no handler to deliver to). TS-3 is two cheap cases plus one smoke row. |
| Per-client scenarios | Not applicable; TS-1's keys exist on both clients and name no game content. |
| Test churn | TS-1 adds cases and moves none; TS-3 adds two; `docs/test-cases.md` and the README badge regenerate once for the run. |

## Side findings (reported, left alone)

- **The report says nothing about a closed visibility gate.** `PrettyChat:Test` writes the stood-down
  line when Enable PrettyChat is off (`modules/Override.lua:784-786`) but no line when General
  visibility is Never, Only in combat or Only out of combat, while the gate notice directly above the
  Test this category button does say so. A player who reads only the report can conclude their formats
  are live. A behavior call for the owner, not test data.
- **The two Test buttons differ while stood down.** General's **Test messages** is ungated by design and
  its report says the addon is off; **Test this category** grays (`settings/Panel.lua:612`). PC-22's
  commit records this as deliberate. Noted only so a later reader does not take it for drift.
- **Carried from 2026-12-09, still open:** `docs/ARCHITECTURE.md:140` lists only the per-string Preview
  as `NS.RenderSample`'s reader; the list hover, the report and the diagnostics count read it too. TS-1
  touches that row and corrects it in passing.

## Upstream items

- **Standard:** none new. The 2026-12-09 bundle's gap (a type-class placeholder in a person slot) is
  ruled by preview-mode, *Sample characters*, *What the rules name, and what they do not* (v2.129.0).
- **Library:** none. Nothing the library owns (the strip, the step panel, `Sim.SAMPLE`, the crowd, the
  kit's secret simulator, OptionsTabs' `muted` dim) needs a change for these rows.

## Deferred carry-overs

None from earlier bundles: both 2026-12-09 rows landed, and the 2.0.0 release answered Refreshed. TS-5
is this bundle's own deferral.
