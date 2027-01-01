# Settings review 2026-12-30: inventory

- **Addon:** Ka0s Pretty Chat 2.2.0 (`PrettyChat.toc`), branch `feat/2026-12-30-pre-release`, read at `6005197`.
- **Vendored LibKa0s:** v1.150.0 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.153.1
- **Standard's source:** the sibling checkout `../WowAddonStandards`, clean, at `2a41941`, equal to
  `origin/master`.
- **Clients:** `retail+forever` (`scripts/roster_clients.py`).
- **Follows:** `docs/settings-rework/2026-12-09/` (layout, finished). No coverage or words pass was ever run here,
  so everything was read. `docs/settings-panel.md` has no `## Fixed by design` section yet.
- **How it was read:** the row table comes from the live schema (`NS.Schema.AllRows()`) of a headless load through the
  suite's own loader, once per client. The editor's words come from `settings/Panel.lua`. Elements come from the code
  and from the visual and timing greps.
- **Requests:** open issues #2 *Custom replacements* (triaged, not now), #19 mark switched-off and changed messages
  in the list (untriaged), #24 an automated GlobalStrings check (tooling). #3 and #6 record known limits. CurseForge
  has no comment on record.

## The renderer's rules, as read in v1.150.0

- General is a `RenderTabbedSchema` page: one tab per `group` in declaration order, with *Skin* (key `Appearance`)
  as a library host tab in that group's slot, last. Its eight stored rows are `skipRender`; the tab draws seven of them
  itself and `skin.pickerSeen` is never drawn.
- Categories is drawn by the host: one tab per category, in a fixed order, then the category switch, a list of the
  category's messages and an editor for the one selected (`settings/Panel.lua`). This is the documented `options-ui-§6`
  and `options-ui-§13` deviation. A gate notice comes first while the addon or its visibility gate stops the rewriting.
- A tab whose category is off is drawn grayed (`muted`), and still opens.
- A composed row carries `defaultAfter`, and the hover inserts *Default: <value>.* there
  (`libs/LibKa0s/OptionsDefaultLine.lua:122`). A host row gets no such sentence.

## Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua` | 785 passed, 0 failed, 1 skipped | 785 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 77 files | the same run |
| `lua tests/perf.lua` | 19 checks, 0 over | not run by this step |

## Density (options-ui-§34) and the two-line floor (options-ui-§13)

| Page | Tab | Sections | Drawn at once | Schema rows | Lines or more |
|---|---|---|---|---|---|
| General | Master controls | 1 | 4 rows, *Test messages*, *Reset all settings* | 4 | 3 |
| General | Window | 1 | 4 rows | 4 | 2 |
| General | Skin | 5, the library's | 7 settings and the library's buttons | 8 | 2 |
| Categories | Loot | 1 | the switch and the 2 rows of the selected message | 35 | over 2 |
| Categories | Currency | 1 | the switch and the 2 rows of the selected message | 9 | over 2 |
| Categories | Money | 1 | the switch and the 2 rows of the selected message | 17 | over 2 |
| Categories | Reputation | 1 | the switch and the 2 rows of the selected message | 29 | over 2 |
| Categories | Experience | 1 | the switch and the 2 rows of the selected message | 41 | over 2 |
| Categories | Honor | 1 | the switch and the 2 rows of the selected message | 13 | over 2 |
| Categories | Tradeskill | 1 | the switch and the 2 rows of the selected message | 27 | over 2 |
| Categories | Misc | 1 | the switch and the 2 rows of the selected message | 25 | over 2 |

No tab passes 12 rows a section or 6 sections. The schema counts of the category tabs are large because every message
has two rows, but the page draws the two rows of one message. General has 3 tabs and Categories 8, the ceiling.

## Settings rows

The same rows on both clients (212 in all: 16 on General, 8 category switches, 188 message rows). Only the default of
`skin.skin` differs. "Label chars" is the drawn length; the longest is 38, inside the 40 of options-ui-§35. No row has
a `solo` or `shownWhen`.

| Page | Tab (`group`) | Section (`subgroup`) | Path | Type | Label | Label chars | Tooltip | Default (AceDB) | min/max/step or values | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| General | Master controls | - | `General.enabled` | bool | Enable PrettyChat | 17 | Turn the addon off without unloading it. Default: on. | true | - | - | `MasterControls` | `PrettyChat:IsAddonEnabled` | whether any message is rewritten |
| General | Master controls | - | `General.visibility` | string | General visibility | 18 | When this addon's display is shown at all. Default: Always. | `always` | - | - | `MasterControls` | the gate in `modules/Override.lua` | when messages are rewritten |
| General | Master controls | - | `state.debugConsole` | bool | Debug console | 13 | Show this session's developer log window. Default: off. | false | - | sessionOnly | `MasterControls` | the debug console | the console window |
| General | Master controls | - | `global.minimap.shown` | bool | Minimap button | 14 | Show this addon's button on the minimap. Default: on. | true | - | - | `MasterControls` | the launcher (stored as `global.minimap.hide`) | the minimap button |
| Categories | Loot | - | `Loot.enabled` | bool | Enable Loot | 11 | Rewrite Loot messages. When off, every Loot message uses Blizzard's original wording, whatever the switches below say. Needs Enable PrettyChat (General > Master controls). | true | - | - | host row | `PrettyChat:IsCategoryEnabled` | every message of the tab |
| Categories | Currency | - | `Currency.enabled` | bool | Enable Currency | 15 | Rewrite Currency messages. When off, every Currency message uses Blizzard's original wording, whatever the switches below say. Needs Enable PrettyChat (General > Master controls). | true | - | - | host row | `PrettyChat:IsCategoryEnabled` | every message of the tab |
| Categories | Money | - | `Money.enabled` | bool | Enable Money | 12 | Rewrite Money messages. When off, every Money message uses Blizzard's original wording, whatever the switches below say. Needs Enable PrettyChat (General > Master controls). | true | - | - | host row | `PrettyChat:IsCategoryEnabled` | every message of the tab |
| Categories | Reputation | - | `Reputation.enabled` | bool | Enable Reputation | 17 | Rewrite Reputation messages. When off, every Reputation message uses Blizzard's original wording, whatever the switches below say. Needs Enable PrettyChat (General > Master controls). | true | - | - | host row | `PrettyChat:IsCategoryEnabled` | every message of the tab |
| Categories | Experience | - | `Experience.enabled` | bool | Enable Experience | 17 | Rewrite Experience messages. When off, every Experience message uses Blizzard's original wording, whatever the switches below say. Needs Enable PrettyChat (General > Master controls). | true | - | - | host row | `PrettyChat:IsCategoryEnabled` | every message of the tab |
| Categories | Honor | - | `Honor.enabled` | bool | Enable Honor | 12 | Rewrite Honor messages. When off, every Honor message uses Blizzard's original wording, whatever the switches below say. Needs Enable PrettyChat (General > Master controls). | true | - | - | host row | `PrettyChat:IsCategoryEnabled` | every message of the tab |
| Categories | Tradeskill | - | `Tradeskill.enabled` | bool | Enable Tradeskill | 17 | Rewrite Tradeskill messages. When off, every Tradeskill message uses Blizzard's original wording, whatever the switches below say. Needs Enable PrettyChat (General > Master controls). | true | - | - | host row | `PrettyChat:IsCategoryEnabled` | every message of the tab |
| Categories | Misc | - | `Misc.enabled` | bool | Enable Misc | 11 | Rewrite Misc messages. When off, every Misc message uses Blizzard's original wording, whatever the switches below say. Needs Enable PrettyChat (General > Master controls). | true | - | - | host row | `PrettyChat:IsCategoryEnabled` | every message of the tab |
| General | Window | - | `window.fade` | bool | Fade windows and displays | 25 | Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once. Default: on. | true | - | - | `FadeRows` | the library's tool windows | the console, copy and picker windows |
| General | Window | - | `window.fadeIn` | number | Fade-in duration (s) | 20 | How long a window or display takes to fade in, in seconds. 0 shows it at once. Default: 0.2 seconds. | 0.2 | 0 / 1 / 0.05 | disabledIf | `FadeRows` | the library's tool windows | the console, copy and picker windows |
| General | Window | - | `window.fadeOut` | number | Fade-out duration (s) | 21 | How long a window or display takes to fade out, in seconds. 0 hides it at once. Default: 0.2 seconds. | 0.2 | 0 / 1 / 0.05 | disabledIf | `FadeRows` | the library's tool windows | the console, copy and picker windows |
| General | Window | - | `window.toolScale` | number | Tool window scale | 17 | Scales this addon's debug console, copy and skin picker windows. Default: 1. | 1 | 0.5 / 2 / 0.05 | - | `FadeRows` | the library's tool windows | the console, copy and picker windows |
| General | Skin (`Appearance`) | - | `skin.source` | string | Skin source | 11 | Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI. | `ka0s` | Ka0s skins; EllesmereUI | skipRender | host rows, drawn by `AppearanceTab` | `core/SkinSetup.lua` | windows and settings pages |
| General | Skin (`Appearance`) | - | `skin.skin` | string | Skin | 4 | The Ka0s skin this addon wears. Changes its settings pages and the debug console right away. | `ka0s` on Retail, `forever` on WoW Forever | Ka0s Default; Obsidian; Azeroth; Glass; High Contrast; Ember; WoW Default; WoW Midnight; WoW Forever | skipRender | host rows, drawn by `AppearanceTab` | `core/SkinSetup.lua` | windows and settings pages |
| General | Skin (`Appearance`) | - | `skin.ignorePanel` | bool | Ignore settings panel | 21 | Keep this addon's settings panel in the game's own look. The debug console still wears the skin. | true | - | skipRender | host rows, drawn by `AppearanceTab` | `core/SkinSetup.lua` | windows and settings pages |
| General | Skin (`Appearance`) | - | `skin.ignoreFonts` | bool | Ignore fonts | 12 | Keep every font in this addon as the game draws it. The skin still colors the text. | false | - | skipRender | host rows, drawn by `AppearanceTab` | `core/SkinSetup.lua` | windows and settings pages |
| General | Skin (`Appearance`) | - | `skin.font` | string | Font | 4 | The font this addon's text uses, over the skin's own. Empty keeps the skin's. | empty | - | skipRender | host rows, drawn by `AppearanceTab` | `core/SkinSetup.lua` | windows and settings pages |
| General | Skin (`Appearance`) | - | `skin.texture` | string | Texture | 7 | The texture this addon's bars use, over the skin's own. Empty keeps the skin's. | empty | - | skipRender | host rows, drawn by `AppearanceTab` | `core/SkinSetup.lua` | nothing here draws a bar (U-1) |
| General | Skin (`Appearance`) | - | `skin.outline` | string | Font outline | 12 | Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere. | `hud` | All text; HUD text only; Off | skipRender | host rows, drawn by `AppearanceTab` | `core/SkinSetup.lua` | windows and settings pages |
| General | Skin (`Appearance`) | - | `skin.pickerSeen` | bool | Skin picker seen | 16 | Whether the first-run skin picker was closed on this profile. | false | - | skipRender | host rows, drawn by `AppearanceTab` | `core/SkinSetup.lua` | whether the first-run picker opens |

The Skin tab draws the library's own labels and tooltips over these rows. The texts above are what `/pc` shows.

### The message rows

Every message has two rows, `<Category>.<GLOBALNAME>.enabled` (bool, default on) and `<Category>.<GLOBALNAME>.format`
(string, default in `defaults/Defaults.lua`). They are drawn by the editor, not by the flow engine:

| Control | Label | Tooltip | Grayed while | Line |
|---|---|---|---|---|
| check box | Rewrite this message | Rewrite this message. When off, Blizzard's original wording is used. Needs Enable <Category>. | the addon or the category is off | `settings/Panel.lua:425` |
| edit box | Original | Blizzard's original format. Read-only. | always | `settings/Panel.lua:451` |
| edit box | New | Your rewritten format. Type `\|\|` for a literal `\|` (color codes use this). Needs Rewrite this message. | the addon, the category or the message is off | `settings/Panel.lua:462` |
| edit box | Preview | Your rewritten format, rendered with sample values. Hover the entry in the list to see Blizzard's original rendered the same way. | always | `settings/Panel.lua:470` |
| button | Reset message | Restore this string to its default. | never | `settings/Panel.lua:490` |
| button | Test this category | Write a sample of every <Category> format string to the debug console. `/pc test category <Category>` writes the same report there. With Enable <Category> off, the report marks its strings as inactive. | never | `settings/Panel.lua:677` |

| Tab | Global | Label in the list | Label chars |
|---|---|---|---|
| Loot | `LOOT_ITEM_SELF` | Item Looted (Self) | 18 |
| Loot | `LOOT_ITEM_SELF_MULTIPLE` | Item Looted Multiple (Self) | 27 |
| Loot | `LOOT_ITEM` | Item Looted (Other) | 19 |
| Loot | `LOOT_ITEM_MULTIPLE` | Item Looted Multiple (Other) | 28 |
| Loot | `LOOT_ITEM_PUSHED_SELF` | Item Pushed (Self) | 18 |
| Loot | `LOOT_ITEM_PUSHED_SELF_MULTIPLE` | Item Pushed Multiple (Self) | 27 |
| Loot | `LOOT_ITEM_PUSHED` | Item Pushed (Other) | 19 |
| Loot | `LOOT_ITEM_PUSHED_MULTIPLE` | Item Pushed Multiple (Other) | 28 |
| Loot | `LOOT_ITEM_BONUS_ROLL_SELF` | Bonus Roll (Self) | 17 |
| Loot | `LOOT_ITEM_BONUS_ROLL_SELF_MULTIPLE` | Bonus Roll Multiple (Self) | 26 |
| Loot | `LOOT_ITEM_BONUS_ROLL` | Bonus Roll (Other) | 18 |
| Loot | `LOOT_ITEM_BONUS_ROLL_MULTIPLE` | Bonus Roll Multiple (Other) | 27 |
| Loot | `BATTLE_PET_LOOT_RECEIVED` | Battle Pet Loot | 15 |
| Loot | `LOOT_DISENCHANT_CREDIT` | Disenchant Credit | 17 |
| Loot | `LOOT_ITEM_REFUND` | Item Refund | 11 |
| Loot | `LOOT_ITEM_REFUND_MULTIPLE` | Item Refund (Multiple) | 22 |
| Loot | `LOOT_CURRENCY_REFUND` | Currency Refund | 15 |
| Currency | `CURRENCY_GAINED` | Currency Gained | 15 |
| Currency | `CURRENCY_GAINED_MULTIPLE` | Currency Gained Multiple | 24 |
| Currency | `CURRENCY_GAINED_MULTIPLE_BONUS` | Currency Gained Multiple (Bonus) | 32 |
| Currency | `CURRENCY_LOST_FROM_DEATH` | Currency Lost (Death) | 21 |
| Money | `YOU_LOOT_MONEY` | Money Looted (Self) | 19 |
| Money | `LOOT_MONEY` | Money Looted (Other) | 20 |
| Money | `YOU_LOOT_MONEY_MOD` | Money Looted (Modifier) | 23 |
| Money | `YOU_LOOT_MONEY_GUILD` | Money Looted (Guild Bank) | 25 |
| Money | `LOOT_MONEY_SPLIT` | Money Split | 11 |
| Money | `LOOT_MONEY_REFUND` | Money Refund | 12 |
| Money | `ERR_QUEST_REWARD_MONEY_S` | Money Gained (Quest Reward) | 27 |
| Money | `GENERIC_MONEY_GAINED_RECEIPT` | Money Gained (Generic) | 22 |
| Reputation | `FACTION_STANDING_INCREASED` | Standing Increased | 18 |
| Reputation | `FACTION_STANDING_INCREASED_GENERIC` | Standing Increased (Generic) | 28 |
| Reputation | `FACTION_STANDING_INCREASED_ACH_BONUS` | Standing Increased (Achievement Bonus) | 38 |
| Reputation | `FACTION_STANDING_INCREASED_ACH_PART` | Standing Increased (Achievement Part) | 37 |
| Reputation | `FACTION_STANDING_INCREASED_DOUBLE_BONUS` | Standing Increased (Double Bonus) | 33 |
| Reputation | `FACTION_STANDING_INCREASED_GUARDIAN` | Standing Increased (Guardian) | 29 |
| Reputation | `FACTION_STANDING_INCREASED_REST_PART` | Standing Increased (Rested Part) | 32 |
| Reputation | `FACTION_STANDING_INCREASED_BONUS` | Standing Increased (RAF Bonus) | 30 |
| Reputation | `FACTION_STANDING_INCREASED_REFER_PART` | Standing Increased (RAF Part) | 29 |
| Reputation | `FACTION_STANDING_DECREASED` | Standing Decreased | 18 |
| Reputation | `FACTION_STANDING_DECREASED_GENERIC` | Standing Decreased (Generic) | 28 |
| Reputation | `FACTION_STANDING_CHANGED` | Standing Changed | 16 |
| Reputation | `FACTION_STANDING_CHANGED_GUILD` | Standing Changed (Guild) | 24 |
| Reputation | `FACTION_STANDING_CHANGED_GUILDNAME` | Standing Changed (Guild Name) | 29 |
| Experience | `COMBATLOG_XPGAIN_EXHAUSTION1` | XP Gain (Rested) | 16 |
| Experience | `COMBATLOG_XPGAIN_EXHAUSTION1_GROUP` | XP Gain (Rested, Group) | 23 |
| Experience | `COMBATLOG_XPGAIN_EXHAUSTION1_RAID` | XP Gain (Rested, Raid) | 22 |
| Experience | `COMBATLOG_XPGAIN_EXHAUSTION2` | XP Gain (Normal) | 16 |
| Experience | `COMBATLOG_XPGAIN_EXHAUSTION2_GROUP` | XP Gain (Normal, Group) | 23 |
| Experience | `COMBATLOG_XPGAIN_EXHAUSTION2_RAID` | XP Gain (Normal, Raid) | 22 |
| Experience | `COMBATLOG_XPGAIN_EXHAUSTION4` | XP Gain (Tired) | 15 |
| Experience | `COMBATLOG_XPGAIN_EXHAUSTION4_GROUP` | XP Gain (Tired, Group) | 22 |
| Experience | `COMBATLOG_XPGAIN_EXHAUSTION4_RAID` | XP Gain (Tired, Raid) | 21 |
| Experience | `COMBATLOG_XPGAIN_EXHAUSTION5` | XP Gain (Exhausted) | 19 |
| Experience | `COMBATLOG_XPGAIN_EXHAUSTION5_GROUP` | XP Gain (Exhausted, Group) | 26 |
| Experience | `COMBATLOG_XPGAIN_EXHAUSTION5_RAID` | XP Gain (Exhausted, Raid) | 25 |
| Experience | `COMBATLOG_XPGAIN_FIRSTPERSON` | XP Gain (Kill, No Bonus) | 24 |
| Experience | `COMBATLOG_XPGAIN_FIRSTPERSON_GROUP` | XP Gain (Kill, No Bonus, Group) | 31 |
| Experience | `COMBATLOG_XPGAIN_FIRSTPERSON_RAID` | XP Gain (Kill, No Bonus, Raid) | 30 |
| Experience | `COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED` | XP Gain (No Source) | 19 |
| Experience | `COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED_GROUP` | XP Gain (No Source, Group) | 26 |
| Experience | `COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED_RAID` | XP Gain (No Source, Raid) | 25 |
| Experience | `COMBATLOG_XPGAIN_QUEST` | XP Gain (Quest) | 15 |
| Experience | `COMBATLOG_XPLOSS_FIRSTPERSON_UNNAMED` | XP Loss | 7 |
| Honor | `COMBATLOG_HONORGAIN` | Honor Gain | 10 |
| Honor | `COMBATLOG_HONORGAIN_EXHAUSTION1` | Honor Gain (Rested) | 19 |
| Honor | `COMBATLOG_HONORGAIN_NO_RANK` | Honor Gain (No Rank) | 20 |
| Honor | `COMBATLOG_HONORGAIN_NO_RANK_EXHAUSTION1` | Honor Gain (No Rank, Rested) | 28 |
| Honor | `COMBATLOG_HONORAWARD` | Honor Award | 11 |
| Honor | `COMBATLOG_DISHONORGAIN` | Dishonorable Kill | 17 |
| Tradeskill | `LOOT_ITEM_CREATED_SELF` | Created Item (Self) | 19 |
| Tradeskill | `LOOT_ITEM_CREATED_SELF_MULTIPLE` | Created Item Multiple (Self) | 28 |
| Tradeskill | `CREATED_ITEM` | Created Item (Other) | 20 |
| Tradeskill | `CREATED_ITEM_MULTIPLE` | Created Item Multiple (Other) | 29 |
| Tradeskill | `TRADESKILL_LOG_FIRSTPERSON` | Tradeskill Log (Self) | 21 |
| Tradeskill | `TRADESKILL_LOG_THIRDPERSON` | Tradeskill Log (Other) | 22 |
| Tradeskill | `OPEN_LOCK_SELF` | Open Lock (Self) | 16 |
| Tradeskill | `OPEN_LOCK_OTHER` | Open Lock (Other) | 17 |
| Tradeskill | `SKILL_RANK_UP` | Skill Up | 8 |
| Tradeskill | `ERR_SKILL_UP_SI` | Skill Up (Alternate) | 20 |
| Tradeskill | `ERR_SKILL_GAINED_S` | Skill Gained | 12 |
| Tradeskill | `ERR_LEARN_RECIPE_S` | Recipe Learned | 14 |
| Tradeskill | `ERR_PROFESSIONS_RECIPE_DISCOVERY_S` | Recipe Discovered | 17 |
| Misc | `ERR_QUEST_REWARD_EXP_I` | Quest Reward XP | 15 |
| Misc | `ERR_ZONE_EXPLORED_XP` | Zone Explored XP | 16 |
| Misc | `ERR_ZONE_EXPLORED` | Zone Explored | 13 |
| Misc | `ERR_LEARN_SPELL_S` | Spell Learned | 13 |
| Misc | `ERR_LEARN_ABILITY_S` | Ability Learned | 15 |
| Misc | `ERR_LEARN_PASSIVE_S` | Passive Learned | 15 |
| Misc | `ERR_LEARN_MOUNT_S` | Mount Collected | 15 |
| Misc | `ERR_LEARN_COMPANION_S` | Pet Collected | 13 |
| Misc | `ERR_LEARN_TOY_S` | Toy Collected | 13 |
| Misc | `ERR_LEARN_HEIRLOOM_S` | Heirloom Collected | 18 |
| Misc | `ERR_LEARN_TRANSMOG_S` | Appearance Collected | 20 |
| Misc | `ERR_LEARN_WARBAND_SCENE_S` | Campsite Collected | 18 |

## Elements and knobs

Marks: `R:` a settings row, `T:` a skin token, `L:` a library row or spec, `K:` a color kept in the suite's
`Kit.skinValues` list with its cause, `F:` fixed by design, `/` a slash command only, `—` nothing reaches it, `n/a`
not applicable. There is no `F:` yet, because there is no register. Nothing here runs per frame except the *Test*
report, so no knob is `hot`.

| Element | Knob | Mark | Where |
|---|---|---|---|
| A rewritten chat line | whether it is rewritten | `R:<Category>.enabled`, `R:<Category>.<GLOBALNAME>.enabled` | `modules/Override.lua:398` |
| | its text and colors | `R:<Category>.<GLOBALNAME>.format` | `modules/Override.lua:400` |
| | when it is rewritten | `R:General.visibility`, `R:General.enabled` | `modules/Override.lua` |
| | which chat frame or channel shows the new text | — (one global string serves them all) | `modules/Override.lua:400` |
| | which formats are refused | — | `settings/Schema.lua:388` |
| The 94 messages covered | which messages | — (issue #2) | `defaults/Defaults.lua` |
| The list | order of tabs and messages | — | `settings/Panel.lua:866`, `modules/Override.lua:72` |
| | width and height | — | `settings/Panel.lua:352`, `:374` |
| | a mark for switched-off or changed messages | — (issue #19) | `settings/Panel.lua:723` |
| The editor | field widths and gaps | — | `settings/Panel.lua:383`, `:389` |
| | sample name, number and decimal | — | `modules/Override.lua:543` |
| | note colors | `T:pc.note`, `T:pc.tipNote`, `T:pc.warn` | `core/SkinSetup.lua` |
| The *Test* report | what it covers | `/pc test` with a category or a string, *Test messages*, *Test this category* | `modules/Override.lua:811` |
| | where it is written | L: the debug console | `modules/Override.lua` |
| | lines written per frame | — | `settings/Panel.lua:201` |
| | its colors | `T:pc.reportLabel`, `T:pc.reportHead`, `T:pc.note` | `core/SkinSetup.lua` |
| The addon's own chat lines | the `[PC]` tag | — | `core/Constants.lua:46` |
| | their colors | `K:` | `core/Constants.lua:46` |
| Minimap button | shown | `R:global.minimap.shown` | launcher |
| Debug console, copy window, skin picker | fade | `R:window.fade`, `R:window.fadeIn`, `R:window.fadeOut` | `settings/SchemaWindow.lua` |
| | scale | `R:window.toolScale` | `settings/SchemaWindow.lua` |
| | look and font | `R:skin.source`, `R:skin.skin`, `R:skin.font`, `R:skin.outline`, `R:skin.ignoreFonts` | the Skin tab |
| | place on screen | L: dragged, and kept by the library | the library |
| | bar texture | n/a: no bar is drawn (U-1) | `docs/skins.md:83` |
| First-run skin picker | when it opens | — (`/pc skin` opens it again) | `core/SkinSetup.lua` |
| Settings pages | their look | `R:skin.ignorePanel` | the Skin tab |
| | Profiles page inset | — | `settings/Profiles.lua:94` |
| A sound, an alert, an on-screen display | any | n/a: the addon has none | |

## Per client

The same elements, rows, labels and defaults on Retail and WoW Forever, apart from the first skin. 79 of the 94
globals were checked on both clients on 2026-11-15 (`docs/seed-research/2026-11-15-forever/ANALYSIS.md:14`). The 15
added on 2026-12-14 are newer than that check; see *For another part* in `02_FINDINGS.md`.
