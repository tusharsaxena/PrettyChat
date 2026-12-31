# PrettyChat: owed before the release, 2027-01-01

## The owner, in game

These are the only things blocking the bump. Run them on this branch's build.

| Check | Where | State | Clients | Blocks | What |
|---|---|---|---|---|---|
| REL-LOAD-1 | docs/smoke-tests.md:1799 | passed 2026-12-25, before the 2.2.0 tag | Retail and Forever | B7 | log in and `/reload` with no Lua error, on each client |
| SLASH-3 | docs/smoke-tests.md:129 | pending | Retail | B8 | `/pc list` prints 212 settings in 222 lines |
| PANEL-35 | docs/smoke-tests.md:423 | blank | Retail and Forever | B8 | the tooltip of Tool window scale names the right windows |
| PANEL-38 | docs/smoke-tests.md:428 | blank | Retail and Forever | B8 | what Test messages and General visibility say |
| PANEL-39 | docs/smoke-tests.md:435 | blank | Retail and Forever | B8 | the category tabs' tooltips, and Enable grayed with the addon |
| PANEL-40 | docs/smoke-tests.md:446 | blank | Retail and Forever | B8 | the Misc tab reads Discoveries and keeps its settings. **Part of it is done before you update** |
| STATE-9 | docs/smoke-tests.md:542 | blank | Retail | B8 | a login with the addon off records no skin notice |
| TEST-17 | docs/smoke-tests.md:751 | blank | Retail and Forever | B8 | names and sums of money in chat have the color the Preview shows |
| TEST-18 | docs/smoke-tests.md:759 | blank | Retail and Forever | B8 | the report names General visibility |
| DIAG-35 | docs/smoke-tests.md:1050 | blank | Retail and Forever | B8 | the log says what a change did, and why it did nothing |
| DIAG-36 | docs/smoke-tests.md:1057 | blank | Retail and Forever | B8 | profiles in the log |
| DIAG-37 | docs/smoke-tests.md:1061 | blank | Retail and Forever | B8 | the login's lines wait for logging |
| DIAG-38 | docs/smoke-tests.md:1066 | blank | Retail and Forever | B8 | what an overwritten message holds, and the page times |
| SKIN-36 | docs/smoke-tests.md:1535 | blank | Retail and Forever | B8 | the first-run picker waits a few seconds after login |

SLASH-3 counts because its opening line changed since the tag; the other twelve B8 checks are new since it. Every result needs its date.

## The owner, a decision

No question is open. To confirm or read:

- The version, 2.3.0, and its notes (03_VERSION.md).
- W1: 11 older open smoke checks, listed in 01_CHECKLIST.md. SLASH-9 and SLASH-11 read as they did when they last passed, so you may
  prefer to rule them than run them.
- W2: 2 open enhancements, #24 and #19. `tools/seeds/globalstrings.py` now does the check #24 asks for.
- W3: the `03-editor` slide shows the Misc tab, now Discoveries, and the `01-test-all` capture shows the old sample colors.
- PC-118, on GitHub: relabel issue #25 from `state:untriaged` to `state:done`, and note on #5 that the addon also targets WoW Forever.

Ruled *not now* on 2026-12-31, and not asked again: splitting settings/Panel.lua and tests/test_panel_categories.lua (`LAYOUT:settings/Panel.lua+tests/test_panel_categories.lua`),
and the text of the gallery slide (`SHOWCASE:03-editor:preview-as-you-type`).

## A command

- W3, if you want it: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once a record reads ready (`/dev-copilot:wow-release` runs it).

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist again with `after-bump`.
