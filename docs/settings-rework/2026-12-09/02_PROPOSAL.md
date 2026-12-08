# Settings rework 2026-12-09: proposal

Phase 2a of `/dev-copilot:wow-settings-rework`. Checked against the Ka0s WoW Addon Standard
**v2.128.0** and LibKa0s **v1.129.0**, as `01_INVENTORY.md` records. Nothing in the addon is edited
by this bundle. Phase 2b runs only after the owner approves.

**Headline.** The panel's structure is right and stays as it is. No row moves page, tab or
subsection, and no schema path moves. Item 020 (2026-10-24) already did the structural work. What is
left is four word fixes, two of them standard MUSTs, plus two owner calls. One of those calls is a
rename and the other recommends no change.

## 1. What is confusing now

| # | Point | Row and tab | Surface it actually changes |
|---|---|---|---|
| D1 | A bare **Test** button sits on the Master controls tab, where every other Ka0s addon has a *Test mode* checkbox. | the composer's `leadButton`, General > Master controls (`settings/Schema.lua:192-196`) | a one-shot report written to the debug console, which is not a mode |
| D2 | The Categories footnote points at "**General page > Master controls**", a location shape the standard does not use. | the footnote on every Categories tab (`locales/enUS.lua:50`, `settings/Panel.lua:780-782`) | none: it is wording that points at the two master gates |
| D3 | The Categories **Defaults** says it resets "the strings". It also turns every *Enable <Category>* switch and every *Rewrite this message* tick back on. | the Categories header Defaults and its popup (`settings/Panel.lua:73`, `:891`) | all 166 category rows (`modules/Override.lua:422-431`) |
| D4 | Grayed rows do not say why. The tick is grayed while *Enable <Category>* is off, and *New* is grayed while the tick is off. The category switch does nothing while *Enable PrettyChat* is off. | the editor's tick and *New* box (`settings/Panel.lua:313-314`, `:350-351`); `<Category>.enabled` (`settings/Schema.lua:421-422`) | the category's strings and each message's format |
| D5 | The sidebar reads *General · Categories · Profiles*. "Categories" says how messages are grouped, not that this is where they are edited. | the page title `L["Categories"]` (`settings/Panel.lua:885`, `:920`) | the page that edits every chat message |
| D6 | Two XP messages live under **Misc**, and a player looks for them under **Experience**. | `Misc.ERR_QUEST_REWARD_EXP_I.*` and `Misc.ERR_ZONE_EXPLORED_XP.*` (`defaults/Defaults.lua:434-446`) | the chat text of those two messages |

## 2. The proposed layout

Every page, tab and row stays where it is. `«»` marks words that change.

```
Ka0s Pretty Chat (landing page)          unchanged (options-ui-§5): logo, tagline, Slash Commands

General  (key "General")                 unchanged structure
  Defaults (header)                      unchanged: the global reset, H.ResetAllTooltip()
  [Master controls]                      composed, unchanged (frameless packing)
    [Enable PrettyChat]   [General visibility]
    [Debug console]       [Minimap button]
    [btn «Test messages»] [btn Reset all settings]        P1: host leadButton text only
  [Skin]                                 library's AppearanceTab, unchanged

«Messages»  (key stays "Categories")     P5, owner decision A (recommended)
  Defaults (header)  «tooltip and popup name every category switch, tick and format»   P3
  Strip: Loot | Currency | Money | Reputation | Experience | Honor | Tradeskill | Misc  unchanged (P6: decision B)
    footnote  "... allows it («General > Master controls»)."                           P2
    [Enable <Category>]  «tooltip ends: Needs Enable PrettyChat (General > Master controls).»   P4
    TreeGroup: string list | editor
      [Rewrite this message] «tooltip ends: Needs Enable <Category>.»                  P4
      Original (read-only)
      New                     «tooltip ends: Needs Rewrite this message.»              P4
      Preview (read-only)
      [Reset message]

Profiles                                 unchanged (AceDBOptions, options-ui-§3)
```

### The changes, one by one

- **P1. *Test* → *Test messages*.** Only the `leadButton.text` changes (`settings/Schema.lua:193`). The
  tooltip and `/pc test` stay as they are. Fixes D1 under `options-ui-§21`, *Test and Preview*
  (MUST): a one-shot test button is *Test <thing>*, never a bare *Test*. The button is the host's act
  in the composer's free cell, so its words are the host's. `options-ui-§15` and anti-pattern #106
  cover only the rows and buttons the composer writes.
- **P2. The footnote's location.** "(General page > Master controls)" becomes
  "(General > Master controls)". Fixes D2 under `options-ui-§21`, *Location strings* (MUST). The
  *the General page > …* form is only for an addon that also has a General tab or rail entry, and
  PrettyChat has neither.
- **P3. The Categories Defaults says what it resets.** The tooltip becomes "Restore every category
  tab to its defaults: each category's Enable switch, and every message's Rewrite this message tick
  and format." The popup becomes "Restore every category tab to its defaults? Each category's
  Enable switch, and every message's Rewrite this message tick and format, go back to how they
  shipped." Fixes D3 under `options-ui-§13`, which says a Defaults tooltip says what it resets. The
  blast radius does not change.
- **P4. Dependent-row tails.** These follow `options-ui-§21`, *Dependent rows* (SHOULD). The
  category switch's tooltip gains "Needs Enable PrettyChat (General > Master controls).", because its
  parent is on another page. The tick's tooltip gains "Needs Enable <Category>." on the same tab;
  the category name is interpolated, like the existing `Enable %s`. The *New* box's tooltip gains
  "Needs Rewrite this message.". The `disabledIf` behavior does not change: the editor's
  `SetDisabled` calls stay as they are.
- **P5. Rename the page title *Categories* → *Messages* (decision A).** Only the title and the sidebar
  name change (`L["Categories"]` at `settings/Panel.lua:885` and `:920`). The page key
  `Schema.CATEGORY_PAGE = "Categories"`, every row's `page`, the tab labels (which are path segments,
  see the `localization-§1` register row) and the CLI's `category` word all stay. Fixes D5.
- **P6. Misc (decision B).** Recommended: **no change**. The two XP messages stay under Misc, and the
  tab tooltips keep pointing at them (PRC-L09). Moving them means moving paths, which
  `savedvariables` treats as a migration, and this command does not do migrations.

## 3. Why it stays inside the standard

| Check | Rule | Result |
|---|---|---|
| Landing page | `options-ui-§5` | Not touched. It is the library's `BuildLandingPage` with the host's spec. |
| General page, first tab, canonical set | `options-ui-§15`, anti-pattern #68 | The first tab stays *Master controls*. Frameless packing applies: [Enable PrettyChat][General visibility] / [Debug console][Minimap button], then the closing pair. P1 renames only the host's `leadButton`, never a composed word (anti-pattern #106). No *Test mode* row, because the addon is frameless (`preview-mode`: *Not applicable*), and no *Sim mode* row, because it has no simulator (anti-pattern #112 does not apply). |
| Keybindings tab | `options-ui-§20`, anti-pattern #98 | Not applicable. There is no `Bindings.xml` and the addon binds no key. |
| Profiles page | `options-ui-§3` | Not touched. It is still excluded from the global reset (`Schema.VetoedFromResetAll`, `settings/Schema.lua:44-47`). |
| Tab strip | `options-ui-§13`, anti-pattern #69 | General has 2 tabs and Categories has 8, which is at the eight-label ceiling and not over it. Every row carries a `group`. The Defaults buttons stay page-wide (P3 changes words only). The active tab stays session state (`ctx.activeTab`, `ctx.activeSubTab`). |
| Subsection headings | `options-ui-§7`, anti-pattern #71 | Nothing changes. No tab covers more than one subject, so no `subgroup` is needed. The master switch leads its tab unheaded. |
| Sub-page count | `options-ui-§4` | Three sub-pages (General, Categories, Profiles), below the five that call for a load-on-demand options addon. P5 renames one and adds none. |
| Labels | `options-ui-§21` | P1 (*Test and Preview*), P2 (*Location strings*) and P4 (*Dependent rows*) bring the host's words into line. Tab labels stay sentence case. The page title *Messages* is Title Case, as a sidebar name should be. Nothing uses "+", "&" or an "alpha" label. |
| Hidden sections | `options-ui-§22` | Not applicable. No selector picks a group of rows. |
| Color swatches | `options-ui-§17` | Not applicable. The panel has no color picker. |
| Ordered lists | `options-ui-§18`, anti-pattern #75 | Not applicable. The string order is curated data (PRC-L01), not a player setting. |
| Skin tab | `skinning-§3` | Not touched. It stays the library's tab, labeled *Skin*, last on General (no Keybindings tab). |
| Test mode switch | `preview-mode`, `options-ui-§15` | Not applicable (frameless). P1 is the reason the one-shot button must not read as one. |
| Default keys | `launcher` | Not touched. No `Bindings.xml`. The minimap row stays the composed `global.minimap.shown` (`launcher-§3`). |
| Defaults | `savedvariables` | No path, default or stored shape changes, so nothing migrates. P6 is the one change that would migrate, which is why it is not proposed. |
| Case inventory and badge | `testing-§5` | Phase 2b changes assertions, not case names. If a case is added (the strip-order pin the command asks for), `docs/test-cases.md` and the README badge are regenerated in the same commit. |
| Doc homes | `documentation-§3` | The changes land in `docs/settings-panel.md`, `docs/smoke-tests.md` and `README.md`, plus the `localization-§1` row of `docs/ARCHITECTURE.md` → `## Documented deviations` for P4's interpolated string. |

**Flags.** P4 adds a third routed string with an English category name interpolated:
`Rewrite this message. When off, Blizzard's original wording is used. Needs Enable %s.` The
`localization-§1` register row quotes the existing two by their exact text, so its *What differs* cell
has to name the third, and it has to quote the reworded `Rewrite %s messages. …` tooltip as changed.
That is an edit to a ratified row's evidence, not a new deviation. It is flagged so the owner sees it.
No proposed change breaks a rule.

## 4. The trade-offs

| Trade-off | Choice | Why |
|---|---|---|
| Page count against the load-on-demand threshold | No page is added. | The panel has three sub-pages and the threshold is five (`options-ui-§4`). |
| What each Defaults resets | Unchanged. P3 only says it out loud. | Moving the category switches off the Categories page would make Defaults reset less. Item 020 rejected that (PRC-L17), because it splits each switch from the list it governs. |
| Cross-addon consistency | P1 matches XC-29, now `options-ui-§21`. P5 is PrettyChat's alone. | No sibling addon shares this page. |
| Library-owned words | None changed. | Every Master controls row and the Skin tab keep the library's words. P1 touches only the `leadButton`, which is the host's. |
| Tabs against subsections | No change. | Each category tab holds one subject, and the TreeGroup already gives the long ones (Experience, 20 messages) their own scroll. |
| Test churn | Small. | P1: three assertions in `tests/test_panel.lua` (`:146`, `:204`, `:308`). P2: `tests/test_panel_categories.lua:670`. P3: `tests/test_panel.lua:494`, `:509`. P5: `tests/test_panel.lua:60`, `:91` (title). No case only ever exercised the first tab, because no row moves. A strip-order pin for General and for Categories is added, as Phase 2b requires. |
| Smoke records | Rewritten rows owe a new sign-off; the rest keep theirs. | **Rewritten:** PANEL-7 (the General layout row, P1) and PANEL-10 (the footnote, P2), plus RESET-3 if it quotes the tooltip (P3). Under P5, every step path *Open Categories* / *Categories ▸ …* becomes *Messages ▸ …*. That is a large edit to step paths only, and those rows keep their sign-off. The TEST-2 and LOC-4 step paths read *General ▸ Test messages*. |
| Translation surface | P4 adds one interpolated English name. | It follows the pattern the `localization-§1` row already ratifies for `Enable %s`. The alternative, a tail without the category's name, would break `options-ui-§21`'s *exact row label*. |

## 5. Side findings

Existing issues noticed along the way. They are reported here only and are not changed unless the
owner says so.

- **S1 (standard gap, filed upstream).** `options-ui-§21` says a button that opens a confirmation ends
  in "…", and names *Reset all settings* as its only exception (`options-ui.md:561`). But
  `options-ui-§5` mandates a header **Defaults** button (`:136`), and `options-ui-§12` makes the General
  page's Defaults the confirmed global reset (`:315`). So every addon's General Defaults, PrettyChat's
  included (`settings/Panel.lua:866-879`), opens a confirmation without the "…". PrettyChat's
  Categories Defaults is the same case (PC-R-03, `:911-917`). The label is the library's, so nothing
  changes here. It is recorded as a standard gap for v2.129.0.
- **S2.** Issues PrettyChat#19 to #22 (PRC-L02 list-state marks, L06 conditional footnote, L11 gray
  tab label for an off category, L12 *Test this category*) are still open from item 020. D4's tails are
  the part of L06/L11 that needs no new behavior. The issues stay as filed.
- **S3.** The *Original* box and the GLOBALNAME caption still cannot be copied (PRC-L21, rejected as
  out of scope in item 020). This is a usability gap, not a layout one.

## 6. Open decisions

For the owner. Each has a recommendation, and everything else above is decided.

- **A. Rename the *Categories* page to *Messages*?** Recommended: **yes**. The sidebar would read
  *General · Messages · Profiles*, which says where messages are edited. Only the title changes: the
  key, the rows, the tab labels and `/pc … category` stay. Against it: the docs and smoke rows have to
  follow (step paths only), and the CLI keeps the word "category" while the page no longer does.
  Item 020 had this at 45%.
- **B. Move the two XP messages out of *Misc* into *Experience*?** Recommended: **no**. It moves
  `Misc.*` paths, which is a `savedvariables` migration (a new `NS.SCHEMA_VERSION` step that carries
  any stored edits across). That belongs to its own change, not to a settings rework. Item 020 rejected
  the cheaper display-label route (PRC-L10) and the reorder (PRC-L20). If you want the move, it gets
  filed as an issue.
