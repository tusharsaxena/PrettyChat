# Settings rework 2026-12-09: inventory and diagnosis

Phase 1 of `/dev-copilot:wow-settings-rework`, read-only on addon code. Written on branch
`feat/2026-12-09-addon-polish` at `684c59b`.

- **Standard:** Ka0s WoW Addon Standard **v2.128.0 (2026-12-08)**, fetched from
  `raw.githubusercontent.com/tusharsaxena/WowAddonStandards/master/standards/STANDARDS.md`, then the
  `options-ui`, `skinning`, `preview-mode`, `launcher`, `savedvariables`, `localization`, `testing`,
  `documentation` and `anti-patterns` section files reached through its Sections list.
- **Library:** LibKa0s **v1.129.0**, vendored (`CLAUDE.md` provenance line). The renderer rules in 1.2
  are read from `libs/LibKa0s/OptionsTabbed.lua` (TABBED_MINOR 3), `libs/LibKa0s/OptionsFlow.lua` and
  `libs/LibKa0s/OptionsComposeMaster.lua` (MASTER_MINOR 1).
- **Earlier bundle:** none. There is no `docs/settings-rework/` before this one. The nearest earlier
  work is the collection's **item 020 (settings layout)** of 2026-10-24
  (`Ka0sAddonsCommonTasks/docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/inputs/layout/PrettyChat.md`). Its
  accepted items PRC-L01, L03, L04, L05, L07, L08, L09, L13, L14, L15 and L-new1 have shipped
  (`0a4292d` and its siblings). PRC-L16 (rename *Categories* to *Messages*) and PRC-L19 (*Test* to
  *Test messages*) were proposed at 45% confidence and fell under that run's 50% bar, so they did not
  land. PRC-L02, L06, L11 and L12 were moved out to issues PrettyChat#19 to #22. This bundle builds
  on that work and does not redo it.
- **Audit input:** `docs/audits/2026-12-08/02_DEVIATIONS.md`. Its two settings-adjacent findings are
  closed in the code already: PC-112 (the `HookScript` on the pooled scroll, now an addon-owned
  watcher frame, `settings/Panel.lua:632-637`) and PC-110 (the fired `options-ui-§15` register row,
  no longer in `docs/ARCHITECTURE.md` → `## Documented deviations`).
- **Deviations register** (`docs/ARCHITECTURE.md` → `## Documented deviations`) rows that touch the
  panel: `options-ui-§6` (the category tab is a TreeGroup, not the 50/50 grid), `options-ui-§13` (the
  string list is a vertical TreeGroup, not a secondary strip) and `localization-§1` (English-only; it
  quotes the exact text of the two routed category strings `Enable %s` and
  `Rewrite %s messages. When off, …`).

## 1.1 The row inventory

The schema is `settings/Schema.lua` (the composed Master controls block, the category rows and the
string rows) and `settings/SchemaSkin.lua` (the `skin.*` rows). **178 rows**: 4 composed Master
controls rows, 8 skin rows, 8 category switches and 79 strings × 2. Item 020 counted 170 before the
skin rows arrived.

### General page (`page = "General"`)

| Path | Page | Tab (`group`) | Subsection | Type | solo / skipRender / disabledIf / shownWhen | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|
| `General.enabled` | General | Master controls | — | bool | composed (`H.MasterControls`, `settings/Schema.lua:124-197`) | `core/PrettyChat.lua` `IsAddonEnabled`; `NS.Lifecycle` latch (`settings/Schema.lua:228-235`); `modules/Override.lua:387` | the whole addon: stand-down (latch), every chat string restored |
| `General.visibility` | General | Master controls | — | string enum (*Always* / *Only in combat* / *Only out of combat* / *Never*) | composed | `modules/Override.lua:133-139` `GetVisibility` / `IsVisible`; `SyncCombatWatch` (`:214`, `:234`) | a decision: whether chat strings are rewritten now; the combat watcher's registration |
| `state.debugConsole` | General | Master controls | — | bool, session-only | composed (`debugConsolePath`) | `NS.DebugLog:IsShown/Show/Hide` | a window: the debug console |
| `global.minimap.shown` | General | Master controls | — | bool, stored inverted at `db.global.minimap.hide` | composed (`minimapPath`) | `NS.Launcher:SetShown` (`core/LauncherSetup.lua`) | a frame: the minimap button |
| *Test* (button, not a row) | General | Master controls | — | composer `leadButton` (`settings/Schema.lua:192-196`) | left half of the closing pair (frameless) | `PrettyChat:TestToConsole` (`settings/Panel.lua:164-172`) | a window: a report written to the debug console |
| *Reset all settings* (button) | General | Master controls | — | composer reset (`onResetAll`) | right half of the closing pair | `PrettyChat:ConfirmResetAll` → `ResetAll` (`db:ResetProfile()`) | the active profile |
| `skin.source` | General | Appearance (tab label *Skin*) | — | string enum | skipRender (drawn by `H.AppearanceTab`) | `core/SkinSetup.lua` `NS.ApplySkinChoice` | the look of the settings panel and the debug console |
| `skin.skin` | General | Appearance | — | string enum | skipRender | same | same |
| `skin.ignorePanel` | General | Appearance | — | bool | skipRender | `NS.ApplySkinIgnore` | same (settings panel only) |
| `skin.ignoreFonts` | General | Appearance | — | bool | skipRender | `NS.ApplySkinIgnore` | same (fonts only) |
| `skin.font` | General | Appearance | — | string (LSM key) | skipRender | `NS.ApplySkinOverride` | same |
| `skin.texture` | General | Appearance | — | string (LSM key) | skipRender | `NS.ApplySkinOverride` | same |
| `skin.outline` | General | Appearance | — | string enum | skipRender | `NS.ApplySkinOutline` | same |
| `skin.pickerSeen` | General | Appearance | — | bool | skipRender, drawn by nothing | the first-run skin picker (`core/SkinSetup.lua`) | a decision: whether the first-run picker opens |

### Categories page (`page = "Categories"`, `Schema.CATEGORY_PAGE`)

The eight category switches, one per tab, drawn full width above the tree by `H.RenderField`
(`settings/Panel.lua:547`):

| Path | Page | Tab (`group`) | Subsection | Type | solo / skipRender / disabledIf / shownWhen | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|
| `Loot.enabled` | Categories | Loot | — | bool | full width (no flow engine) | `PrettyChat:IsCategoryEnabled`; `modules/Override.lua` ApplyStrings | the chat strings of one category |
| `Currency.enabled` | Categories | Currency | — | bool | same | same | same |
| `Money.enabled` | Categories | Money | — | bool | same | same | same |
| `Reputation.enabled` | Categories | Reputation | — | bool | same | same | same |
| `Experience.enabled` | Categories | Experience | — | bool | same | same | same |
| `Honor.enabled` | Categories | Honor | — | bool | same | same | same |
| `Tradeskill.enabled` | Categories | Tradeskill | — | bool | same | same | same |
| `Misc.enabled` | Categories | Misc | — | bool | same | same | same |

The 79 strings, each a pair of rows edited in the TreeGroup's content pane (`buildStringRow`,
`settings/Panel.lua:294-405`). The *Rewrite this message* tick writes `.enabled`, the *New* box writes
`.format`, and the *Original* and *Preview* boxes are read-only. Listed in `defaults/Defaults.lua`
order; the panel orders them by the curated `order` field (`NS.SortedStringNames`, PRC-L01). In the
editor the tick is disabled while the addon or the category is off, and *New* while the tick is off
too (`settings/Panel.lua:394-397`).

| Path | Page | Tab (`group`) | Subsection | Type | solo / skipRender / disabledIf / shownWhen | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|
| `Loot.BATTLE_PET_LOOT_RECEIVED.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.BATTLE_PET_LOOT_RECEIVED` chat string (data source of chat text) |
| `Loot.LOOT_CURRENCY_REFUND.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_CURRENCY_REFUND` chat string (data source of chat text) |
| `Loot.LOOT_DISENCHANT_CREDIT.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_DISENCHANT_CREDIT` chat string (data source of chat text) |
| `Loot.LOOT_ITEM.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_BONUS_ROLL.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_BONUS_ROLL` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_BONUS_ROLL_MULTIPLE.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_BONUS_ROLL_MULTIPLE` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_BONUS_ROLL_SELF.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_BONUS_ROLL_SELF` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_BONUS_ROLL_SELF_MULTIPLE.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_BONUS_ROLL_SELF_MULTIPLE` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_MULTIPLE.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_MULTIPLE` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_PUSHED.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_PUSHED` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_PUSHED_MULTIPLE.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_PUSHED_MULTIPLE` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_PUSHED_SELF.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_PUSHED_SELF` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_PUSHED_SELF_MULTIPLE.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_PUSHED_SELF_MULTIPLE` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_REFUND.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_REFUND` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_REFUND_MULTIPLE.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_REFUND_MULTIPLE` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_SELF.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_SELF` chat string (data source of chat text) |
| `Loot.LOOT_ITEM_SELF_MULTIPLE.enabled` / `.format` | Categories | Loot | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_SELF_MULTIPLE` chat string (data source of chat text) |
| `Currency.CURRENCY_GAINED.enabled` / `.format` | Categories | Currency | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.CURRENCY_GAINED` chat string (data source of chat text) |
| `Currency.CURRENCY_GAINED_MULTIPLE.enabled` / `.format` | Categories | Currency | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.CURRENCY_GAINED_MULTIPLE` chat string (data source of chat text) |
| `Currency.CURRENCY_GAINED_MULTIPLE_BONUS.enabled` / `.format` | Categories | Currency | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.CURRENCY_GAINED_MULTIPLE_BONUS` chat string (data source of chat text) |
| `Currency.CURRENCY_LOST_FROM_DEATH.enabled` / `.format` | Categories | Currency | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.CURRENCY_LOST_FROM_DEATH` chat string (data source of chat text) |
| `Money.LOOT_MONEY.enabled` / `.format` | Categories | Money | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_MONEY` chat string (data source of chat text) |
| `Money.LOOT_MONEY_REFUND.enabled` / `.format` | Categories | Money | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_MONEY_REFUND` chat string (data source of chat text) |
| `Money.LOOT_MONEY_SPLIT.enabled` / `.format` | Categories | Money | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_MONEY_SPLIT` chat string (data source of chat text) |
| `Money.YOU_LOOT_MONEY.enabled` / `.format` | Categories | Money | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.YOU_LOOT_MONEY` chat string (data source of chat text) |
| `Money.YOU_LOOT_MONEY_GUILD.enabled` / `.format` | Categories | Money | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.YOU_LOOT_MONEY_GUILD` chat string (data source of chat text) |
| `Money.YOU_LOOT_MONEY_MOD.enabled` / `.format` | Categories | Money | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.YOU_LOOT_MONEY_MOD` chat string (data source of chat text) |
| `Money.GENERIC_MONEY_GAINED_RECEIPT.enabled` / `.format` | Categories | Money | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.GENERIC_MONEY_GAINED_RECEIPT` chat string (data source of chat text) |
| `Money.ERR_QUEST_REWARD_MONEY_S.enabled` / `.format` | Categories | Money | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.ERR_QUEST_REWARD_MONEY_S` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_CHANGED.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_CHANGED` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_CHANGED_GUILD.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_CHANGED_GUILD` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_CHANGED_GUILDNAME.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_CHANGED_GUILDNAME` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_DECREASED.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_DECREASED` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_DECREASED_GENERIC.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_DECREASED_GENERIC` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_INCREASED.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_INCREASED` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_INCREASED_ACH_BONUS.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_INCREASED_ACH_BONUS` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_INCREASED_ACH_PART.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_INCREASED_ACH_PART` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_INCREASED_BONUS.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_INCREASED_BONUS` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_INCREASED_DOUBLE_BONUS.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_INCREASED_DOUBLE_BONUS` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_INCREASED_GENERIC.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_INCREASED_GENERIC` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_INCREASED_GUARDIAN.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_INCREASED_GUARDIAN` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_INCREASED_REFER_PART.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_INCREASED_REFER_PART` chat string (data source of chat text) |
| `Reputation.FACTION_STANDING_INCREASED_REST_PART.enabled` / `.format` | Categories | Reputation | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.FACTION_STANDING_INCREASED_REST_PART` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_EXHAUSTION1.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_EXHAUSTION1` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_EXHAUSTION1_GROUP.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_EXHAUSTION1_GROUP` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_EXHAUSTION1_RAID.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_EXHAUSTION1_RAID` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_EXHAUSTION2.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_EXHAUSTION2` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_EXHAUSTION2_GROUP.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_EXHAUSTION2_GROUP` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_EXHAUSTION2_RAID.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_EXHAUSTION2_RAID` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_EXHAUSTION4.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_EXHAUSTION4` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_EXHAUSTION4_GROUP.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_EXHAUSTION4_GROUP` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_EXHAUSTION4_RAID.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_EXHAUSTION4_RAID` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_EXHAUSTION5.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_EXHAUSTION5` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_EXHAUSTION5_GROUP.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_EXHAUSTION5_GROUP` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_EXHAUSTION5_RAID.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_EXHAUSTION5_RAID` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_FIRSTPERSON.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_FIRSTPERSON` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_FIRSTPERSON_GROUP.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_FIRSTPERSON_GROUP` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_FIRSTPERSON_RAID.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_FIRSTPERSON_RAID` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED_GROUP.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED_GROUP` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED_RAID.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED_RAID` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPGAIN_QUEST.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPGAIN_QUEST` chat string (data source of chat text) |
| `Experience.COMBATLOG_XPLOSS_FIRSTPERSON_UNNAMED.enabled` / `.format` | Categories | Experience | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_XPLOSS_FIRSTPERSON_UNNAMED` chat string (data source of chat text) |
| `Honor.COMBATLOG_DISHONORGAIN.enabled` / `.format` | Categories | Honor | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_DISHONORGAIN` chat string (data source of chat text) |
| `Honor.COMBATLOG_HONORAWARD.enabled` / `.format` | Categories | Honor | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_HONORAWARD` chat string (data source of chat text) |
| `Honor.COMBATLOG_HONORGAIN.enabled` / `.format` | Categories | Honor | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_HONORGAIN` chat string (data source of chat text) |
| `Honor.COMBATLOG_HONORGAIN_EXHAUSTION1.enabled` / `.format` | Categories | Honor | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_HONORGAIN_EXHAUSTION1` chat string (data source of chat text) |
| `Honor.COMBATLOG_HONORGAIN_NO_RANK.enabled` / `.format` | Categories | Honor | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_HONORGAIN_NO_RANK` chat string (data source of chat text) |
| `Honor.COMBATLOG_HONORGAIN_NO_RANK_EXHAUSTION1.enabled` / `.format` | Categories | Honor | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.COMBATLOG_HONORGAIN_NO_RANK_EXHAUSTION1` chat string (data source of chat text) |
| `Tradeskill.CREATED_ITEM.enabled` / `.format` | Categories | Tradeskill | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.CREATED_ITEM` chat string (data source of chat text) |
| `Tradeskill.CREATED_ITEM_MULTIPLE.enabled` / `.format` | Categories | Tradeskill | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.CREATED_ITEM_MULTIPLE` chat string (data source of chat text) |
| `Tradeskill.LOOT_ITEM_CREATED_SELF.enabled` / `.format` | Categories | Tradeskill | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_CREATED_SELF` chat string (data source of chat text) |
| `Tradeskill.LOOT_ITEM_CREATED_SELF_MULTIPLE.enabled` / `.format` | Categories | Tradeskill | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.LOOT_ITEM_CREATED_SELF_MULTIPLE` chat string (data source of chat text) |
| `Tradeskill.TRADESKILL_LOG_FIRSTPERSON.enabled` / `.format` | Categories | Tradeskill | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.TRADESKILL_LOG_FIRSTPERSON` chat string (data source of chat text) |
| `Tradeskill.TRADESKILL_LOG_THIRDPERSON.enabled` / `.format` | Categories | Tradeskill | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.TRADESKILL_LOG_THIRDPERSON` chat string (data source of chat text) |
| `Tradeskill.OPEN_LOCK_OTHER.enabled` / `.format` | Categories | Tradeskill | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.OPEN_LOCK_OTHER` chat string (data source of chat text) |
| `Tradeskill.OPEN_LOCK_SELF.enabled` / `.format` | Categories | Tradeskill | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.OPEN_LOCK_SELF` chat string (data source of chat text) |
| `Misc.ERR_QUEST_REWARD_EXP_I.enabled` / `.format` | Categories | Misc | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.ERR_QUEST_REWARD_EXP_I` chat string (data source of chat text) |
| `Misc.ERR_ZONE_EXPLORED_XP.enabled` / `.format` | Categories | Misc | — | bool / string (TreeGroup editor: *Rewrite this message*, *New*) | bespoke editor, not the flow engine; `.format` has `validate` | `modules/Override.lua` ApplyStrings | the `_G.ERR_ZONE_EXPLORED_XP` chat string (data source of chat text) |

### Library drop-ins

- **Master controls** is `H.MasterControls` (`settings/Schema.lua:124-197`, installed from
  `settings/OptionsSetup.lua`). Its `page` is the host's (`"General"`); the group is the library's
  `MASTER_GROUP`; all of its words are the composer's except the `leadButton`'s text and tooltip, which
  are the host's (`NS.L["Test"]` and its tooltip, `settings/Schema.lua:193-194`).
- **The Skin tab** is `H.AppearanceTab({ owner, get, set })` (`settings/Panel.lua:197-199`), a host tab
  keyed `Appearance` that replaces that group's tab and is labeled `Skin` by the library. Every word on
  it is the library's.
- **The Profiles page** is AceDBOptions through AceConfigDialog (`settings/Profiles.lua`), outside the
  flow engine.
- **The landing page** is `H.BuildLandingPage` with the host's `LANDING_SPEC`
  (`settings/Panel.lua:839-845`).

### Host tabs and hooks

| Page | `opts.tabs` | `afterGroup` | `afterSubgroup` | `beforeClear` | Defaults tooltip | Registers without an optional library? |
|---|---|---|---|---|---|---|
| General | `H.AppearanceTab` (no `before`, so last) | `{ [H.MASTER_GROUP] = generalAfterGroup }` (the composer's closing pair) | none | none | `H.ResetAllTooltip()` (the global reset, `settings/Panel.lua:870`) | yes; LibKa0s is required, and the degradation stub answers |
| Categories | none; the strip is `H.TabStrip` drawn by the host (`settings/Panel.lua:760-769`), one tab per message category, each with a host tooltip (`TAB_TOOLTIPS`, `:718-727`) | n/a | n/a | n/a | "Reset the strings on every category tab to their defaults." (`:891`) | yes |
| Profiles | n/a (AceConfigDialog) | n/a | n/a | n/a | n/a | **no**, and correctly: the builder returns nil without AceDBOptions, AceConfig, AceConfigDialog or AceGUI (`settings/Profiles.lua:81`), and the page holds no host rows |

### Duplicates

None. No control is drawn on two pages. PrettyChat binds no key, so there is no Keybindings tab
anywhere (`settings/Panel.lua:195`). The *Test* report is reachable from the button and from
`/pc test`, which is a verb and its button, not two settings.

### Location strings

`grep -rn ' > ' locales/` finds one location string in the settings, the Categories footnote:

- `locales/enUS.lua:50`, drawn at `settings/Panel.lua:780-782`: "Messages are rewritten only while
  Enable PrettyChat is on and General visibility allows it (**General page > Master controls**)."

No dependent-row tail ("Needs <label>.") exists anywhere in the locale table.

## 1.2 The renderer's rules, read from the vendored library

- **Tab order.** `OptionsTabbed.lua:44-55` `partition` buckets a page's rows by `group` in declaration
  order; `collectTabs` (`:92-116`) emits one tab per group, then places host tabs. On General that is
  the composed block (spliced at the head of `rows` by `Schema.InstallMasterControls`) and then the
  `Appearance` group (`Schema.InstallSkinRows` at `settings/Schema.lua:510`), so the strip reads
  *Master controls*, *Skin*. The TOC order of `settings/SchemaSkin.lua` before `settings/Schema.lua`
  does not decide it: the skin rows are added from inside `Schema.lua`, after the category rows.
- **Subsection headings.** `OptionsFlow.lua:107-112` `startSubgroup` draws `O.Section` whenever
  `row.subgroup` differs from the last one, so a subgroup that comes back after another draws its
  heading twice. No row in this addon carries a `subgroup`.
- **Rows with no `subgroup`** draw no heading (the same function returns early). On a tabbed page the
  group heading is suppressed (`noHeadings`), so the Master controls rows lead their tab unheaded.
- **Hooks.** `afterGroup` fires once per render after the group's last row is flushed;
  `afterSubgroup` (`OptionsFlow.lua:181-193`) after a subgroup's last row, keyed by group and name.
  The composer's closing pair is an `afterGroup` on `MASTER_GROUP`.
- **Host tabs** go after every schema tab unless `before` names a tab (`OptionsTabbed.lua:82-87`). A host
  tab keyed by a group's name takes that group's place (`:104-106`), which is how `Appearance` becomes
  *Skin* without a second tab.
- **The Categories strip is not `RenderTabbedSchema`.** It is `H.TabStrip` (OptionsTabs) driven by the
  host, because a tab body is one row plus a TreeGroup the flow engine cannot express (the
  `options-ui-§6` register row). Every category row still declares `page` and `group`
  (`settings/Schema.lua:399-411`).

## 1.3 Diagnosis

Item 020 already fixed most of what a player tripped on: the string list order, the jargon labels, the
tab tooltips, the footnote, *Rewrite this message* and *Reset message*. What is left is small, and it
is mostly words.

| # | Pattern | Evidence | What the player meets |
|---|---|---|---|
| D1 | A one-shot button that reads as a mode switch | *Test*, the composer's `leadButton` (`settings/Schema.lua:193`, `locales/enUS.lua:39`) | A bare *Test* on a Master controls tab, where every other Ka0s addon has a *Test mode* checkbox. It writes one report to the console; it is not a mode. `options-ui-§21` (*Test and Preview*, MUST) now says a one-shot test button is *Test <thing>*. Item 020 had this as PRC-L19 at 45%, before XC-29 became that rule in v2.88.0. |
| D2 | A location string in a shape the standard does not use | `locales/enUS.lua:50` | "(General page > Master controls)". `options-ui-§21` (*Location strings*, MUST) allows two shapes: *General > Master controls*, or *the General page > …* in an addon that also has a General tab or rail entry. PrettyChat has neither, so the string should be *General > Master controls*. |
| D3 | A Defaults tooltip that undersells what it resets | `settings/Panel.lua:891`; popup text `:73`; body `modules/Override.lua:422-431` | The Categories Defaults says it resets "the strings". `ResetCategoriesPage` resets every row in the eight categories: each *Enable <Category>* switch, each message's *Rewrite this message* tick, and each format. A player who turned *Enable Honor* off and presses Defaults to undo a format edit finds Honor back on. `options-ui-§13`: "Its tooltip says what it resets." |
| D4 | Dependent rows that do not say what they depend on | the *Rewrite this message* tooltip (`settings/Panel.lua:313-314`), the *New* tooltip (`:350-351`) and the `Enable %s` tooltip (`settings/Schema.lua:421-422`) | The tick is grayed while *Enable <Category>* is off, and *New* is grayed while the tick is off. Neither tooltip says why. The category switch is inert while *Enable PrettyChat* is off; the footnote says so, but the row's own tooltip does not. `options-ui-§21` (*Dependent rows*, SHOULD). |
| D5 | A page named for how the content is grouped, not for what it edits | the sidebar title `L["Categories"]` (`settings/Panel.lua:885`, `:920`) | The sidebar reads *General · Categories · Profiles*. What the page edits is chat messages; "categories" is how they are grouped. A new player has to open the page to learn it is where the messages are. This was PRC-L16 at 45% and did not land. |
| D6 | A tab whose rows a player looks for on another tab | `Misc` holds two XP strings (`defaults/Defaults.lua:434-446`: *Quest Reward XP*, *Zone Explored XP*), while `Experience` holds *XP Gain (Quest)* | A player looking for quest XP goes to *Experience*. The tab tooltips point the way (PRC-L09, `settings/Panel.lua:723`, `:726`). Fixing it properly moves the paths `Misc.<G>.*` to `Experience.<G>.*`, which is a migration and outside this command. Item 020 rejected the display-label and reorder routes (PRC-L10, PRC-L20). |

Checked and found clean:

- **No surface's tab holds rows that change something else.** Master controls changes the whole addon,
  Skin changes the panel and the console, and each category tab changes that category's strings.
- **No decision's inputs are split across pages** apart from the two master gates, which `options-ui-§15`
  fixes on General and which the footnote names on every Categories tab.
- **No name collides.** *Rewrite this message* and *Enable <Category>* are told apart (PRC-L08), and
  so are *Reset message* and *Reset all settings* (PRC-L14).
- **No duplicate control** (above).
- **No overloaded tab.** Experience lists 20 strings, in the tree's own scroll (the `options-ui-§13`
  register row).
- **No page named for a code module.** *General* is the standard's name. *Categories* is the case in D5,
  which names a grouping rather than a module.
