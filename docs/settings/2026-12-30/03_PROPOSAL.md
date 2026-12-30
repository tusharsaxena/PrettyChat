# Settings review 2026-12-30: proposal

## The target panel

The pages, the tabs and their order stay. No row moves and none is added. Words change in three places, one switch is
grayed when it has no effect, and `docs/settings-panel.md` gains its fixed-by-design register.

| Page > tab | Change |
|---|---|
| General > Master controls | two tooltips (D-2) |
| General > Window, Skin | none |
| Categories > every tab | five tooltips and the page's Defaults tooltip; *Enable <Category>* grays with the addon (D-3) |
| Categories > Misc | a new name on screen (D-4) |
| Profiles | none |

Paths, defaults and saved values stay as they are in every decision.

## Decisions

### D-1: adopt the fixed-by-design register (SC-1)

- **Question id:** `SETTINGS:gap:docs/settings-panel.md:fixed-by-design`
- **Now:** nothing written says which looks and behaviors are fixed on purpose.
- **Proposed:** `docs/settings-panel.md` gains `## Fixed by design` with the 9 rows drafted below.
- **Consequences:** documentation only. Later reviews stop asking about these rows until their *Re-open when* happens.
- **Recommendation:** adopt all 9.

### D-2: General > Master controls wording (SR-1, SR-2)

- **Question id:** `SETTINGS:words:General/Master controls`

| Control | Now | Proposed |
|---|---|---|
| Test messages | Write a sample of every active format string to the debug console, so you can see what real loot/currency/XP messages will look like. `/pc test` writes the same report there. | Write a sample of every message this addon covers to the debug console, switched on or not, so you can see what real loot, currency and XP lines look like. `/pc test` writes the same report there. |
| General visibility | When this addon's display is shown at all. Default: Always. | When this addon's display is shown at all. This addon has no display: here it sets when messages are rewritten. Default: Always. |

- **Consequences:** two texts. The second goes through the library's `notes.visibility`, which adds a sentence after
  its own words and cannot replace them.
- **Recommendation:** yes.

### D-3: Categories > every tab, wording and one grayed switch (SR-3 to SR-7)

- **Question id:** `SETTINGS:words:Categories/every tab`

| Control | Now | Proposed |
|---|---|---|
| Enable Loot (each category) | Rewrite Loot messages. When off, every Loot message uses Blizzard's original wording, whatever the switches below say. Needs Enable PrettyChat (General > Master controls). | Rewrite Loot messages. While it is off, every Loot message uses Blizzard's original wording, whatever the switches below say. Default: on. Needs Enable PrettyChat (General > Master controls). |
| Rewrite this message | Rewrite this message. When off, Blizzard's original wording is used. Needs Enable Loot. | Show this message in the format below. While it is off, Blizzard's original wording is used. Default: on. Needs Enable Loot. |
| New | Your rewritten format. Type `\|\|` for a literal `\|` (color codes use this). Needs Rewrite this message. | Your format for this message. Press Enter to save it. Type `\|\|` for a literal `\|` (color codes use this). Default: PrettyChat's own format. Needs Rewrite this message. |
| Reset message | Restore this string to its default. | Put this message back to PrettyChat's own format, and tick Rewrite this message again. |
| Test this category | Write a sample of every Loot format string to the debug console. `/pc test category Loot` writes the same report there. With Enable Loot off, the report marks its strings as inactive. | Write a sample of every Loot message to the debug console. `/pc test category Loot` writes the same report there. With Enable Loot off, the report marks its messages as inactive. |
| Defaults (page header) | Restore every category tab to its defaults: each category's Enable switch, and every message's Rewrite this message tick and format. | Restore every Categories setting on this profile to its default: each category's Enable switch, and every message's Rewrite this message tick and format. |

- **Also:** *Enable <Category>* is grayed while *Enable PrettyChat* is off, as the editor under it already is.
- **Consequences:** while the addon is off, a category can no longer be switched on the page (`/pc set` still can). The
  `localization-§1` row in `docs/ARCHITECTURE.md` quotes two of these texts and is updated with them.
- **Recommendation:** yes.

### D-4: a name for the Misc tab (SR-8)

- **Question id:** `SETTINGS:words:Categories/Misc`
- **Now:** the tab is *Misc*, and its switch is *Enable Misc*.
- **Proposed:** the tab reads *Discoveries* and its switch *Enable Discoveries*. The Experience tooltip then ends
  "Quest-reward and exploration XP lines are under Discoveries."
- **Consequences:** a name on screen only. The saved path and the typed word stay `Misc` (`/pc test category Misc`,
  `/pc set Misc.enabled`), so the panel and the commands differ for this one tab; the tab's tooltip would end "In
  commands this category is called Misc." *Quest Reward XP* is the one message the new name does not describe well.
- **Alternatives:** *Learned and collected* (leaves out zones), or keep *Misc* and record why.
- **Recommendation:** yes, *Discoveries*.

### D-5: tell the library about the texture row (U-1)

- **Question id:** `SETTINGS:gap:LibKa0s:texture row without bars`
- **Now:** the Skin tab always shows *Texture* and *Reset texture*, also in an addon that draws no bar.
- **Proposed:** LibKa0s lets an addon say it draws no bar, and the tab and the skin picker leave the two controls out.
- **Consequences:** nothing changes in this addon until a later library version. skinning-§3 lists the row, so the
  standard changes with it.
- **Recommendation:** yes, as a low-priority library item.

## The standards check

| Topic | Rule | Verdict |
|---|---|---|
| Tab names | options-ui-§31, #145 | D-4 removes the one catch-all |
| Row definition | options-ui-§32 | D-2 and D-3 bring the tooltips to description, default, needs |
| Glossary | options-ui-§33, #147 | D-3 uses the Enable and Defaults patterns |
| Density | options-ui-§34 | no tab over a ceiling |
| Tabs per page | options-ui-§13 | 3 and 8, unchanged |
| Dependent rows | options-ui-§21 | D-3 grays the category switch with the addon |
| Fixed values | options-ui-§27 | D-1 creates the register |
| Saved paths | savedvariables | none changes, nothing migrates |
| Texts | localization-§1 | every changed text stays routed through `NS.L` |

## Trade-offs

- **D-3's graying** keeps the page honest, at the cost of not preparing categories while the addon is off.
- **D-4** gives a readable tab, at the cost of one name that differs between the panel and the commands. Changing the
  path instead would move every saved *Misc* setting, which this review does not do.

## Mockups

Categories, with the new tab name (D-4):

```
[Loot] [Currency] [Money] [Reputation] [Experience] [Honor] [Tradeskill] [Discoveries]

[x] Enable Discoveries                      [ Test this category ]

+----------------------+  [x] Rewrite this message   ERR_ZONE_EXPLORED
| Ability Learned      |  Original  ...
| Zone Explored      < |  New       ...
| ...                  |  Preview   ...
+----------------------+  [ Reset message ]
```

Categories > Loot while *Enable PrettyChat* is off (D-3); parentheses mark a grayed control:

```
Messages are not rewritten while Enable PrettyChat is off (General > Master controls).

([x] Enable Loot)                           [ Test this category ]
```

## Fixed-by-design draft

Every row is `pending` until D-1 is ruled.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Editor and list size | `settings/Panel.lua:352`, `:374`, `:383` | a 200 px list, 260 to 380 px tall, beside half-width fields | The list has to fit the longest name and the panel's fixed width. | A message name no longer fits, or the panel becomes resizable. | pending |
| Order of tabs and messages | `settings/Panel.lua:866`, `modules/Override.lua:72` | a fixed tab order and a fixed message order in each tab | The page, `/pc list` and `/pc test` agree. | A player asks for another order. | pending |
| Sample values | `modules/Override.lua:543` | *Sample*, 42 and 1.5 | One sample serves the preview, the hover and the report, so they always match. | A new message needs another kind of value. | pending |
| The `[PC]` tag | `core/Constants.lua:46` | on every chat line the addon prints for itself | It tells the addon's own lines from game messages. | The standard changes its tag rule. | pending |
| Refused formats | `settings/Schema.lua:388` | a blank format, a placeholder added or changed, or a lone % sign is not saved | The game fills the placeholders in; a wrong one raises an error in Blizzard's code. | The client stops raising on them. | pending |
| Reach of a rewrite | `modules/Override.lua:400` | every chat frame and every addon sees the new text | The game has one global string for each message. | The client offers one per chat frame. | pending |
| Report speed | `settings/Panel.lua:201` | 50 lines a frame | A full report at once would stall the game. | The report takes noticeably long. | pending |
| First-run skin picker | `core/SkinSetup.lua` | opens once per profile; `/pc skin` opens it again | skinning-§3 | The standard changes it. | pending |
| Profiles page inset | `settings/Profiles.lua:94` | 8 px on each side | It lines the page up with the library's pages. | The library draws the page itself. | pending |
