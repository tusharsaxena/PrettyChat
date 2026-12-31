# Delta: LibKa0s v1.151.1 -> v1.152.0

The payload comes from the tag `v1.152.0` (commit `91c9a84e`), read as git objects, never from a working tree. The tag is
local on this day.

## Base

`CLAUDE.md` named v1.151.1. Before the copy every file under `libs/LibKa0s/` matched that tag apart from line endings,
so nothing had forked.

## Per-file minors

| File | Old | New |
|---|---|---|
| `Options.lua` | 45 | 46 |
| `OptionsWidgets.lua` | 51 | 52 |
| `OptionsSaveBox.lua` | 2 | gone |
| `WidgetsSaveBox.lua` | 2 | 3 |

`LibKa0s.xml` drops the line for the file that left. No other file changed, and no icon or sound moved.

## Kit pairing

The test kit stays at revision 84, byte for byte.

## Contract changes

- **The save box is off the settings pages.** `O.SaveBox`, `O.SaveBoxState`, `O.DropSaveDrafts`, `row.saveBox` and
  `row.draftKey` are gone, and a text row is AceGUI's own box again.
- **`W.SaveBox`**, for an addon's own windows, stays. Its bottom line now shows at every UI scale.

## Blockers, fixed with this re-vendor

- **New** on the Categories page (`settings/Panel.lua`) was a library text row with a `draftKey`. It is a plain AceGUI box
  again, made and refreshed by the page.
- The `O.DropSaveDrafts` calls are gone from the profile handler, **Reset message** and the page's **Defaults**, and the
  library-absent stub loses its three members.

## Declarations

Icons (14 names) and `LibKa0s forever: no.` kept.
