Status: building
Lenses: coverage, layout, words

# Settings review 2026-12-30: plan

## Rulings

The owner ruled all five on 2026-12-31, "yes, as recommended". The answers are in
`docs/pre-release-checklist/attempt.json`.

| Decision | Findings | Question id | Ruling | Date |
|---|---|---|---|---|
| D-1 | SC-1 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | yes, adopt all 9 rows | 2026-12-31 |
| D-2 | SR-1, SR-2 | `SETTINGS:words:General/Master controls` | yes | 2026-12-31 |
| D-3 | SR-3 to SR-7 | `SETTINGS:words:Categories/every tab` | yes, both parts | 2026-12-31 |
| D-4 | SR-8 | `SETTINGS:words:Categories/Misc` | yes, *Discoveries* | 2026-12-31 |
| D-5 | U-1 | `SETTINGS:gap:LibKa0s:texture row without bars` | yes, reported to LibKa0s | 2026-12-31 |

## Final layout

As proposed. No row moves, none is added and no saved path changes, so the counts in `01_INVENTORY.md` stand:
General keeps *Master controls*, *Window* and *Skin*, and Categories keeps its eight tabs in the same order,
the last one now reading *Discoveries*.

## Claude's calls

- **New (D-3).** The box became a save box after the review (SB-PC-02), so Enter is no longer the only way to
  save. Its tooltip says "Press Enter or click Save to store it." where the proposal had "Press Enter to save
  it."
- **The report's line for a category that is off (D-4)** names the switch by its label, so it says *Enable
  Discoveries* there. Its `Category:` header keeps the word the commands take.
- **The register (D-1)** names each value's constant or function and not a line number, which moves.
- **First-run skin picker (D-1).** Its fixed value now adds "a few seconds after login", which PC-117 changed.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SC-1 | yes | `docs/settings-panel.md` | none: documentation | none | done | "Settings D-1" |
| D-2 | SR-1, SR-2 | yes | `settings/Schema.lua`, `locales/enUS.lua` | `tests/test_panel.lua`: "Test messages and General visibility say what they do here" | PANEL-38 | done | "Settings D-2" |
| D-3 | SR-3 to SR-7 | yes | `settings/Schema.lua`, `settings/Panel.lua`, `locales/enUS.lua` | `tests/test_panel_categories.lua`: "a category's Enable grays with the addon, and /pc set still writes it", and the tooltip cases beside it; `tests/test_panel.lua`: the Defaults tooltip | PANEL-39 | done | "Settings D-3" |
| D-4 | SR-8 | yes | `settings/Schema.lua`, `settings/Panel.lua`, `modules/Override.lua`, `locales/enUS.lua` | `tests/test_panel_categories.lua`: "the Misc category reads Discoveries on the page, and commands keep Misc", and the tab name cases | PANEL-40 | done | "Settings D-4" |
| D-5 | U-1 | yes | none here | none | none | done | "Pre-release: LibKa0s findings filed upstream" |
