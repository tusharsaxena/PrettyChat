# PrettyChat: owed before the release, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

## The owner, a decision

No question is open. To confirm or read:

- The version, 2.3.0, and its notes (03_VERSION.md).
- W1: 11 older open smoke checks, listed in 01_CHECKLIST.md. They were not marked with the release checks on 2027-01-01. They warn and do not block. SLASH-9 and SLASH-11 read as they did when they last passed, so you may
  prefer to rule them than run them.
- W2: 2 open enhancements, #24 and #19. `tools/seeds/globalstrings.py` now does the check #24 asks for.
- W3: the `03-editor` slide shows the Misc tab, now Discoveries, and the `01-test-all` capture shows the old sample colors.
- PC-118, on GitHub: relabel issue #25 from `state:untriaged` to `state:done`, and note on #5 that the addon also targets WoW Forever.

Ruled *not now* on 2026-12-31, and not asked again: splitting settings/Panel.lua and tests/test_panel_categories.lua (`LAYOUT:settings/Panel.lua+tests/test_panel_categories.lua`),
and the text of the gallery slide (`SHOWCASE:03-editor:preview-as-you-type`).

## A command

- W3, if you want it: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, which `/dev-copilot:wow-release` runs.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist again with `after-bump`.
