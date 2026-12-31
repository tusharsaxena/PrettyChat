# Settings review 2026-12-31, second run: proposal

## The target panel

The panel as it now draws. No page, tab, section, row or word changes.

## Decisions

None. There is no new finding for the owner to rule.

## The standards check

| Topic | Rule | Verdict |
|---|---|---|
| No save box on a settings page | options-ui-§36 | met: *New* is AceGUI's own box, stored on Enter or Okay, and no save-box call is left under `core/`, `modules/` or `settings/` |
| A refresh shows the stored value | options-ui-§11 | met: *New* is set from the stored format on each refresh |
| Row definition | options-ui-§32, #146 | met |
| Density and label length | options-ui-§34, §35 | no tab over a ceiling, no label over 40 |
| Fixed values | options-ui-§27 | the register holds 9 rows |
| Saved paths | savedvariables-§1 | none moved, nothing migrates |

The rest of the check stands as in `docs/settings/2026-12-31/03_PROPOSAL.md`: nothing it covers has changed.

## Trade-offs

None new.

## Mockups

None: no tab gains or loses a row.

## Fixed-by-design draft

None.
