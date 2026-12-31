# Settings review 2026-12-31, second run: inventory

- **Addon:** Ka0s Pretty Chat 2.2.0 (`PrettyChat.toc`), branch `feat/2026-12-30-pre-release`, read at `0fa5267`.
- **Vendored LibKa0s:** v1.152.0 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.154.0
- **Standard's source:** the sibling checkout `../WowAddonStandards`, clean, at `e0d5927`, equal to
  `origin/master`. Its `options-ui` section gained §36 (a settings page has no save box) and changed nowhere else.
- **Clients:** `retail+forever`.
- **Follows:** `docs/settings/2026-12-31/`, which is closed. Its inventory is the start of this one: only what the
  commits after `eec0e75` can affect was read again, and everything not named here stands as written there.
- **How it was read:** the 212 rows were listed from the live schema (`NS.Schema.AllRows()`) of a headless load, at
  `eec0e75` and now, once per client, and compared. The editor's words and the elements come from the code.
- **Requests:** open issues #2, #19, #24, #3 and #6, as before. No comment about the addon's settings is on record
  in the CurseForge journal.

## What changed since the last inventory

| Change | Commit | What a player meets | Read again |
|---|---|---|---|
| *New* is a plain settings box again; LibKa0s v1.152.0 | `aedc352` | text is stored on Enter or **Okay**; an unstored text goes when the page refreshes | the editor, its tooltip, the library's text row |
| Debug lines DC-1 to DC-10 | `938802e`, `51f3cd6` | more lines in the debug console while logging is on | the picker, the reset, the page redraw |
| The message list is built once per category | `938802e` | nothing | the list |
| The README on storing a wording | `0fa5267` | the README and the tooltip now say the same | *New* and *Preview* |

## Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua --jobs 4` | 818 passed, 0 failed, 1 skipped | 818 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 77 files | the same run |
| `lua tests/perf.lua` | 19 checks, 0 over | 19 checks, 0 over |

## The renderer's rules

Unchanged. Between the two library tags the Options files lost only the save box of settings pages
(`OptionsSaveBox.lua`, and the calls to it in `Options.lua` and `OptionsWidgets.lua`). No composer file moved.

## Density (options-ui-§34) and the two-line floor (options-ui-§13)

Unchanged: General has 3 tabs and Categories 8. No tab passes 12 rows a section or 6 sections, and none is under two
lines.

## Settings rows

212 rows on both clients. Path, page, tab, type, label, tooltip, default, range and graying are the same as at
`eec0e75` on each client. Only the default of `skin.skin` differs between the clients. The longest label is 38
characters, inside the 40 of options-ui-§35.

The one control that changed:

| Control | Label | Tooltip | Grayed while | Drawn by |
|---|---|---|---|---|
| text box | New | Your format for this message. Press Enter or click Okay to store it. Type `\|\|` for a literal `\|` (color codes use this). Default: PrettyChat's own format. Needs Rewrite this message. | the addon, the category or the message is off | `settings/Panel.lua`: `buildStringRow`, an AceGUI `EditBox` with its own **Okay** button |

## Elements and knobs that changed

| Element | Knob | Mark | Where |
|---|---|---|---|
| The save box | its button, its edge colors and how long the green edge shows | gone from the page | - |
| First-run skin picker | when it opens | `F`, unchanged; it now logs what became of it | `core/SkinSetup.lua` |
| The debug log's new lines | - | no knob: they follow the logging switch | `modules/Override.lua`, `core/Database.lua` |

## Per client

The same rows, labels, tooltips and defaults on Retail and WoW Forever, apart from the first skin.
