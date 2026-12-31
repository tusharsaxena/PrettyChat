# Settings review 2026-12-31: inventory

- **Addon:** Ka0s Pretty Chat 2.2.0 (`PrettyChat.toc`), branch `feat/2026-12-30-pre-release`, read at `eec0e75`.
- **Vendored LibKa0s:** v1.151.1 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.153.1
- **Standard's source:** the sibling checkout `../WowAddonStandards`, clean, at `2a41941`, equal to
  `origin/master`.
- **Clients:** `retail+forever` (`scripts/roster_clients.py`).
- **Follows:** `docs/settings/2026-12-30/`, closed on this date with its five decisions done. Its inventory is the
  start of this one: only what the commits since then can affect was read again, and everything not named here
  stands as written there.
- **How it was read:** the rows come from the live schema (`NS.Schema.AllRows()`) of a headless load, once per
  client; the editor's words, the elements and the timings come from the code.
- **Requests:** the same open issues as on 2026-12-30: #2 (messages of the player's own), #19 (a mark for
  switched-off or changed messages), #24 (tooling), #3 and #6 (known limits). No new comment is on record.

## What changed since the last inventory

| Change | Commit | What a player meets | Read again |
|---|---|---|---|
| *New* is a save box | `aa33b57`, `29fd129` | text is stored on Enter or **Save**, and the box shows whether it is stored | the editor |
| Plain sample values | `03e7404` | names and sums in the preview take the format's own color | samples |
| First-run skin picker waits | `2516769` | the picker opens a few seconds after login | the picker |
| The report names General visibility | `75fb7f5` | one more line on top of the Test report | the report |
| The register, the reworded tooltips, *Discoveries* | `66ad617`, `efe0607`, `5ff385b`, `eec0e75` | the rulings of 2026-12-30 | every changed row |

## Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua` | 810 passed, 0 failed, 1 skipped | 810 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 79 files | the same run |
| `lua tests/perf.lua` | 19 checks, 0 over | not run by this step |

`tabCurrency`'s byte ceiling moved from 187,700 to 191,600 with the graying of the *Enable* switches: one more
closure on each draw, 224 bytes measured (`tests/perf.lua`).

## Density (options-ui-§34) and the two-line floor (options-ui-§13)

Unchanged: General has 3 tabs and Categories 8. *Master controls* and *Window* draw 4 rows each and *Skin* 7 in the
library's 5 sections. Each category tab draws its switch and the 2 rows of one message. No tab passes 12 rows a
section or 6 sections, and none is under two lines.

## Settings rows that changed

212 rows on both clients, as before: 16 on General, 8 category switches and 188 message rows. Only the default of
`skin.skin` differs. The longest label is 38 characters, inside the 40 of options-ui-§35. No path, type, default, page
or order moved.

| Page | Tab | Path | Label | Label chars | Tooltip | Default | Flags |
|---|---|---|---|---|---|---|---|
| General | Master controls | `General.visibility` | General visibility | 18 | When this addon's display is shown at all. This addon has no display: here it sets when messages are rewritten. Default: Always. | `always` | - |
| Categories | seven tabs | `<Category>.enabled` | Enable `<Category>` | 11 to 17 | Rewrite `<Category>` messages. While it is off, every `<Category>` message uses Blizzard's original wording, whatever the switches below say. Default: on. Needs Enable PrettyChat (General > Master controls). | true | disabledIf |
| Categories | Discoveries | `Misc.enabled` | Enable Discoveries | 18 | the same words, with *Discoveries* | true | disabledIf |

The controls the editor and the page draw:

| Control | Label | Tooltip | Grayed while | Drawn by |
|---|---|---|---|---|
| button | Test messages | Write a sample of every message this addon covers to the debug console, switched on or not, so you can see what real loot, currency and XP lines look like. `/pc test` writes the same report there. | never | `settings/Schema.lua`: `MASTER_SPEC.leadButton` |
| check box | Rewrite this message | Show this message in the format below. While it is off, Blizzard's original wording is used. Default: on. Needs Enable `<Category>`. | the addon or the category is off | `settings/Panel.lua`: `buildStringRow` |
| save box | New | Your format for this message. Press Enter or click Save to store it. Type `\|\|` for a literal `\|` (color codes use this). Default: PrettyChat's own format. Needs Rewrite this message. | the addon, the category or the message is off | `settings/Panel.lua`: `newFormatRow` |
| button | Reset message | Put this message back to PrettyChat's own format, and tick Rewrite this message again. | never | `settings/Panel.lua`: `buildStringRow` |
| button | Test this category | Write a sample of every `<Category>` message to the debug console. `/pc test category <Category>` writes the same report there. With Enable `<Category>` off, the report marks its messages as inactive. | the addon stands down | `settings/Panel.lua`: `buildCategoryBody` |
| button | Defaults (Categories) | Restore every Categories setting on this profile to its default: each category's Enable switch, and every message's Rewrite this message tick and format. | the library's rule | `settings/Panel.lua` |

*Original* and *Preview* are unchanged. On the last tab the panel says *Discoveries* and the command says `Misc`.

## Elements and knobs that changed

Marks as in the 2026-12-30 inventory. `F` is a row of `docs/settings-panel.md` -> `## Fixed by design`.

| Element | Knob | Mark | Where |
|---|---|---|---|
| The save box | its button, its edge colors and how long the green edge shows | `L:` the library's text row | `libs/LibKa0s/WidgetsSaveBox.lua` |
| The list and the editor | order, list size, field widths | `F` (two rows) | `settings/Schema.lua`, `settings/Panel.lua` |
| Samples | the word, the numbers, and which of them take the format's color | `F` | `modules/Override.lua` |
| The *Test* report | lines written per frame | `F` | `settings/Panel.lua` |
| | the line for General visibility | `R:General.visibility` decides it | `modules/Override.lua` |
| The addon's own chat lines | the `[PC]` tag | `F` | `core/Constants.lua` |
| A rewritten chat line | which chat frame shows it; which formats are refused | `F` (two rows) | `modules/Override.lua`, `settings/Schema.lua` |
| First-run skin picker | when it opens | `F` | `core/SkinSetup.lua` |
| Profiles page inset | 8 px | `F` | `settings/Profiles.lua` |

## Per client

The same rows, labels, tooltips and defaults on Retail and WoW Forever, apart from the first skin.
