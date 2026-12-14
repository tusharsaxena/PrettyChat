# Test and sim mode re-look — 01 Inventory (2026-12-14)

Frozen bundle written by `/dev-copilot:wow-test-sim-mode-data`, Phase 1 (research) and Phase 2a
(propose), with the focus area the 2026-12-13 issue batch (merged 2026-12-14). Nothing under `core/`,
`modules/`, `settings/`, `defaults/` or `locales/` was edited by this run. Files 01 to 03 are frozen
from the owner's approval on; only a later `04_PLAN.md` ledger moves.

| Input | Value |
|---|---|
| Addon | Ka0s Pretty Chat (`PrettyChat`), TOC `## Version: 2.0.0`, `## Interface: 120107, 16001` |
| Branch | `feat/2026-12-14-test-sim` |
| Focus area | The 2026-12-13 batch: the restyled skill-up and other progression lines (PC-23, `56fe33f`, issue #23); the per-category **Test this category** button (PC-22, `8a37b6d`, #22); the grayed tab of a disabled category (PC-21, `d9ad606`, #21); the gate notice drawn only while a master gate is closed (PC-20, `c123bfe`, #20) |
| Standard fetched | v2.132.0 (2026-12-14), `standards/STANDARDS.md` and the sections its Sections list names, fetched from raw GitHub `master` into the session scratchpad |
| Sections read | preview-mode (whole), and options-ui, launcher, slash-commands, skinning, standalone-windows, frame-layering, compat, clients, client-quirks, forever-quirks, events-frames-taint, localization, savedvariables, library-stack, testing, automated-tests, documentation, anti-patterns |
| LibKa0s vendored | v1.133.0 (root `CLAUDE.md` provenance line); `libs/LibKa0s/Sim.lua` minor 9, so the Sim document at that tag is `docs/api/Sim/version-9.3.13.7-docs.md` (`git -C ../LibKa0s ls-tree v1.133.0 docs/api/Sim/`). It binds nothing here: PrettyChat ships no simulator (C, below) |
| Clients value | `retail+forever` (`scripts/roster_clients.py PrettyChat`) |
| Earlier `docs/test-sim/` bundle | `2026-12-09/`: TS-1 (each `%s` previews as `\|cff1eff00Sample\|r`) and TS-2 (smoke FOREVER-16) both landed (`79ed991`, `ff35ffd`); nothing was deferred |
| Newest `ANALYSIS.md` with `## Preview and simulation data` | `docs/automated-tests/20261210-234155/ANALYSIS.md`, answer **Refreshed** (the 2.0.0 release, citing the 2026-12-09 bundle) |
| `## Documented deviations` read | yes; no row touches preview-mode. The options-ui-§6 and options-ui-§13 rows shape the Categories editor and are not re-graded here |

## The shape of this addon, in one paragraph

Unchanged since the 2026-12-09 bundle. PrettyChat draws nothing positionable: its display is the chat
text the client prints from Blizzard's global format strings, which it rewrites
(`modules/Override.lua`, `ApplyStrings`). So the preview-mode test-mode MUST does not reach it
("Utility addons with no positionable display: **N/A**"), it ships no simulator (the MAY is not
taken; `tests/test_menu_sim_scope.lua` holds the absence), and its sample data is the **one-shot
previews** that render each format string with typed placeholder arguments. The batch added data to
those previews (fifteen strings) and three settings-panel surfaces whose states are the player's own
settings, not sample data.

## 1.1 What the addon draws (focus area)

### Surfaces the batch added or changed

| # | Surface | Where it is drawn | Source |
|---|---|---|---|
| B1 | Fifteen new rewritten chat lines: Tradeskill `SKILL_RANK_UP`, `ERR_SKILL_UP_SI`, `ERR_SKILL_GAINED_S`, `ERR_LEARN_RECIPE_S`, `ERR_PROFESSIONS_RECIPE_DISCOVERY_S` (orders 9-13); Misc `ERR_ZONE_EXPLORED`, `ERR_LEARN_SPELL_S`, `ERR_LEARN_ABILITY_S`, `ERR_LEARN_PASSIVE_S`, and the six collection adds `ERR_LEARN_MOUNT_S`, `_COMPANION_S`, `_TOY_S`, `_HEIRLOOM_S`, `_TRANSMOG_S`, `_WARBAND_SCENE_S` (orders 3-12). 94 strings in all, 208 schema rows | the client's chat frames | `defaults/Defaults.lua:432-521` |
| B2 | The same fifteen in every one-shot preview: the Categories **Preview** box, the list hover, the `/pc test` report, the skin picker's console eye | settings panel, GameTooltip, debug console | `settings/Panel.lua:435,523`; `modules/Override.lua:700-718` (`printStringRow`) |
| B3 | The Tradeskill and Misc tabs' lists and tab tooltips naming the new rows | settings panel | `settings/Panel.lua` (`TAB_TOOLTIPS`), `locales/enUS.lua` |
| B4 | **Test this category**, the right half of each tab's Enable line; its click writes `/pc test category <name>`'s report to the debug console | settings panel; debug console | `settings/Panel.lua:580-614`; `settings/Panel.lua:191-199` (`TestToConsole`) |
| B5 | The report's category-off note, `(Enable <cat> is off — these formats aren't being applied to live chat)`, under the header of a category whose own Enable is off | debug console (chat on a degraded load) | `modules/Override.lua:727-731` |
| B6 | The muted (grayed) tab of a category whose Enable is off, through OptionsTabs minor 19's `muted` | Categories tab strip | `settings/Panel.lua:858-869` |
| B7 | The gate notice: one line in `pc.warn` above the controls, drawn only while Enable PrettyChat is off or General visibility is not Always; Enable off wins | Categories page, every tab | `settings/Panel.lua:811-827,892-896`; `core/SkinSetup.lua:116` |
| B8 | The page's redraw when the notice or the muted set no longer matches the settings | Categories page | `settings/Panel.lua:1054-1059` (`NS.Config.RefreshCategoriesPage`); `settings/Schema.lua:790-803` |

### Options that change what the focus surfaces draw

| Option | Path | Read by | Draws differently |
|---|---|---|---|
| Enable PrettyChat | `General.enabled` | B7 (`gateState`), B4 (through `IsStoodDown`), the report's stood-down line | B7's `disabled` line; B4 grayed; the report's second line |
| General visibility | `General.visibility` | B7 | `never`, `inCombat`, `outOfCombat` each its own line; `always` none |
| Enable <Category> | `<Category>.enabled` | B5, B6 | the note under the header; the muted tab |
| The format of each new string | `<Category>.<GLOBAL>.format` | B1, B2 | every value its own line |
| Skin | `skin.*` | B7 (`pc.warn` follows `sem.warn`), B4 (painted by `NS.SkinPaintAceTree`), B6 (the library's dim), B2's report labels | per skin |

### States walked per surface

- **Amount.** B2: the report with all 94 strings, one category (Tradeskill now 13, Misc 12), one string.
  B7: absent, one line (never more: one gate line, Enable off winning). B6: none, one, all eight muted.
- **Values.** B1/B2: each new string's conversions are `%s` (all fifteen) and `%d` (the two skill-up
  keys). **What a `%s` carries live differs by string**: a plain-text skill name
  (`SKILL_RANK_UP`, `ERR_SKILL_UP_SI`, `ERR_SKILL_GAINED_S`) or zone name (`ERR_ZONE_EXPLORED`), against
  a hyperlink with its own color and reset (a spell, an ability, a recipe, an appearance). The skill rank
  `%d` previews as 42; live it runs 1 to the profession's cap (300 for Forever's First Aid), which
  nothing PrettyChat draws changes width for.
- **Variety.** The eight categories; the fifteen keys split Tradeskill / Misc as the owner ruled (option
  B); the collection adds that Forever holds as strings but whose systems may never fire them (OVR-12).
- **Time.** None: no timer, aging or history.
- **Mode.** Enabled, stood down (B4 grays; the report gains its stood-down line); a category off (B5,
  B6); each gate (B7); every skin; a degraded load without LibKa0s (the report to chat; no panel page to
  carry B4, B6, B7).
- **Client.** One string list on both clients (`docs/ARCHITECTURE.md`, *Per-client features*). The
  fifteen keys exist with identical conversions on Retail (the shipped `GlobalStrings/` dump) and Forever
  (the 2026-11-15 frozen wago table), per PC-23's commit; FOREVER-9 re-reads all 94 on Forever. The
  default skin differs (`NS.DEFAULT_SKIN`), so B7's `pc.warn` resolves against a different skin's
  `sem.warn` on each client's first run.
- **Combat and restriction.** B7 reports the **setting**, never the live combat state, so a combat edge
  redraws nothing (PANEL-10). No focus surface receives a secret value (1.5).

### Event-driven features (focus area)

| Feature, in the player's words | Event | Could a scenario step exercise it? |
|---|---|---|
| "My skill-up, recipe, discovery, exploration, learning and collection lines read in my layout" | none of the addon's: the client formats its own `CHAT_MSG_SYSTEM`/`CHAT_MSG_SKILL` lines from the globals | No. The addon handles no chat event, so there is no handler to deliver a simulated one to; the line is the client's `string.format` over the global, which the previews already run (2026-12-09, 01 §1.1, unchanged). |
| "The gate notice and the grayed tabs follow my settings, open or hidden page" | none: a settings write through `Schema.NotifyPanelChange` | No event, no scenario: a settings write is the trigger, and the player makes it. Covered headless and in game (02, R10-R17). |

## 1.2 The inventory of test and sim data

Discovery ran both of the command's greps over tracked files outside `libs/`, `tests/_kit/` and
`docs/`. Unchanged from 2026-12-09 in kind: the name grep finds only test fixtures
(`tests/mock_menu.lua`, `tests/panel_fixture.lua`, `tests/test_menu_sim_scope.lua`,
`tests/test_sample_names.lua`, `tests/test_skin_preview.lua`, `tests/wow_mock.lua`,
`tools/seeds/fixtures/GlobalStrings-tiny.csv`) and `GlobalStrings/GlobalStrings.lua` (a false match, the
game's own string table, recorded as such in the 2.0.0 `ANALYSIS.md`); the switch grep finds no test
mode, strip or Sim use in shipped code. **The batch added no sample data and no builder**: PC-23's
commit says so ("/pc test and the Preview render them through the generic sample walk, so no sample
code was needed"), and the code agrees.

### A. Test mode

**None, by rule** (frameless; `settings/Schema.lua:167-170`). The one-shot data set is the
**sample-argument builder**, unchanged by the batch:

| Item | Detail |
|---|---|
| Builder | `buildSampleArgs(fmt)`, `modules/Override.lua:614-628`, over the one conversion walk `NS.ConversionSequence` |
| Data | `CLASS_SAMPLE = { string = "\|cff1eff00Sample\|r", int = 42, float = 1.5 }` (`:538-542`, TS-1 of 2026-12-09); `TYPE_SAMPLE = { c = 65, C = 65 }` (`:547`); `"?"` for an unknown class |
| Per-string input | **none**: `NS.RenderSample(fmt)` (`:635`) takes the format alone, so every `%s` of every string gets the same link-colored placeholder whatever the slot carries live |
| Deterministic | yes: constants |
| Store | none; nothing in SavedVariables |
| Readers | the Preview (`settings/Panel.lua:435`), the list hover (`:523`), the report (`modules/Override.lua:647`, `renderOrError`), the diagnostics render check (`modules/Diagnostics.lua:242`), the write gate (`NS.SampleArgs`, `settings/Schema.lua`) |
| Drivers | `/pc test [all \| category <name> \| formatstring <NAME>]`; General ▸ Master controls ▸ **Test messages** (ungated); **new:** each Categories tab's **Test this category** (B4, gated: grayed while stood down) |
| State words | none: no test mode to hold a state in |

### B. The unlock preview

**None.** No lock row, no movable frame.

### C. The simulator

**None.** No `LibKa0s-Sim-1.0` use, no `sim` verb, no *Sim mode* row, no launcher `toggleSim`;
`tests/test_menu_sim_scope.lua` holds the absence. The batch added no event stream a scenario could
replay (1.1, *Event-driven features*).

### D. One-shot previews and showcases

| Preview | What it draws of the focus area | Source |
|---|---|---|
| Categories ▸ **Preview** box | each new string's stored format with the sample arguments | `settings/Panel.lua:435` |
| Categories list hover | each new string's Blizzard original with the sample arguments | `settings/Panel.lua:523` |
| `/pc test`, **Test messages**, **Test this category** | the report: the new strings in their curated order; the category-off note (B5); the stood-down line | `modules/Override.lua:700-808`; `settings/Panel.lua:191-199,596-600` |
| The skin picker's console eye | `TestToConsole(nil, true)`: the whole report, quiet, so the new strings and any category-off note | `core/SkinSetup.lua:312` |

The gate notice (B7) and the muted tabs (B6) are **not previews**: they draw the player's live settings
inside the settings panel's canvas, which preview-mode's marker rule names as outside it ("a preview
drawn only inside the settings panel's own canvas, which is not a display").

### E. Sample people

**None named.** The batch's strings put the same type-class placeholder in a skill, zone, spell or
collectible slot. Standard v2.132.0 now rules this shape directly (preview-mode, *Sample characters*,
*What the rules name, and what they do not*, "A type-class placeholder ... names nobody, so it is not a
sample person"), which closes the 2026-12-09 bundle's upstream standard gap. `tests/test_sample_names.lua`
still guards the tree.

### F. Suites (focus area)

| Suite | Cases on the focus features | Would it go red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_defaults.lua` | every shipped default renders through `NS.RenderSample` (the fifteen included); signatures match Blizzard's; `PC-23: the skill-up line is rewritten under both of its keys, with one default` (`:388`) | yes |
| `tests/test_override_report.lua` | curated order with the fifteen (`:320-332`); `Test notes a category whose Enable is off, under its header, and still previews` (`:189`) | yes. **No case** runs the note under a `formatstring` filter, or beside the stood-down line |
| `tests/test_panel_categories.lua` | the Enable line's shape, widths, tooltip, the click's filter, live with the category off, grayed while stood down (`:150-195`); the muted tabs through a TabStrip spec spy (PC-21 cases); the gate notice: absent, each gate's line in `pc.warn`, Enable-off wins, hidden page on next show, a notify that moves no gate redraws nothing (`:728` on); tab partition counts and tooltips | yes |
| `tests/test_skin_surfaces.lua`, `tests/skin_surfaces.lua` | the gate notice in `pc.warn` per skin, a gate closed to see it | yes |
| `tests/test_render.lua` | 13 cases on the builder, `a %s brings its own color and reset, as a live link does (TS-1)` (`:67`) | yes. **No case** renders a slot that live carries plain text |
| `tests/settings_snapshot.lua`, `tests/test_schema.lua`, `tests/test_locale.lua` | the new keys in the snapshot, the row counts, the tab tooltips' keys | yes |

### G. Smoke rows (focus area)

| ID | Client | What it checks | Result |
|---|---|---|---|
| OVR-11 | both | live skill-up line under each key, new skill, recipe, discovery; records which skill-up key the client fires | blank |
| OVR-12 | both (collection on Retail) | live exploration, learning and collection lines | blank |
| FOREVER-17 | Forever | a First Aid skill-up, the key check recorded | blank |
| FOREVER-9 | Forever | `/pc test`, 94 originals, none missing | pending (amended at PC-23) |
| SLASH-3, SLASH-5 | Retail | the counts (208 rows, 94 strings) | pending (amended) |
| PANEL-10 | Retail | the gate notice: absent, each gate's line, Enable-off wins, combat ignored, a non-default skin | pending (rewritten at PC-20) |
| PANEL-27 | Retail | the notice follows a slash write, open or hidden page, and a profile switch | blank |
| PANEL-28 | both | a disabled category's grayed tab, selected and not, slash writes, hidden page, skins | blank |
| PANEL-29 | both | Test this category: shape, tooltip, click, category off, stood down, skin | blank |
| TEST-3 | Retail | the report's category-off line and stood-down line | pending (amended at PC-22) |

**No Forever row runs the gate notice** (PANEL-10 and PANEL-27 are Retail rows; the WoW Forever
section does not name them), so the notice's `pc.warn` has never been read under the WoW Forever skin
that a Forever first run picks. **No row compares a skill or zone slot's Preview color with the live
line** (TEST-8 and FOREVER-15 compare a looted item's link slot only).

### H. Docs

`README.md:44` (the Preview, "Each `%s` previews as the word *Sample* in a green item link's color, so
you can see what color your text picks up after the slot"), `README.md:46` (Test this category),
`docs/slash-dispatch.md:81` (`/pc test category <name>`, which does not name the panel button that runs
the same act), `docs/settings-panel.md`, `docs/testing.md:247-248` (the placeholder),
`docs/smoke-tests.md` (above).

## 1.4 The client split

`retail+forever`. **Nothing in the focus area exists on one client only**: one string list, no
`ForClient`, `IsRetail` or `IsForever` in the batch's code. **What differs:** the default skin, which
`pc.warn` (B7) and B4's paint resolve against; and live firing, not presence, of the collection adds on
Forever (OVR-12 names it not a failure). **Currency of game content:** the sample data names no item,
spell, zone or other id; the fifteen globals are the seed contract's (`docs/validate-seeds.md`), checked
on both clients by PC-23 and re-read in game by FOREVER-9. Nothing here re-derives them.

## 1.5 Secret values and combat

- **Values that arrive secret:** none on any focus path. The previews render constants; the gate notice
  and muted tabs read the stored profile (`IsAddonEnabled`, `GetVisibility`, `IsCategoryEnabled`), never
  a unit, aura or combat value.
- **The combat transition:** the gate notice deliberately ignores the live combat state (`gateState`
  reads the setting, `settings/Panel.lua:818-827`); PANEL-10 enters and leaves combat with the page open.
  The settings panel's combat refusal and cover are unchanged (COMBAT-1, COMBAT-2).
- **Restriction model:** none. Nothing is sent.

## 1.7 The baseline

Run once before any proposal, through `~/.claude/dev-copilot/bin/ka0s-bounded`, output to the session
scratchpad:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 74 files |
| `lua tests/run.lua` (Retail profile) | 753 passed, 0 failed, 1 skipped, 754 total |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 753 passed, 0 failed, 1 skipped, 754 total |
| `python3 -m pytest -q tools/seeds` | 21 passed |

Green. Phase 2 is not blocked on the baseline.
