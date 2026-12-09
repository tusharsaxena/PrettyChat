# Settings rework 2026-12-09: lead approval

**Decision: approve-amended.** Given by the run lead's delegate on the owner's behalf, under the
owner ruling in `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`. The proposal files
(`01_INVENTORY.md`, `02_PROPOSAL.md`) are not changed by this approval.

## What was checked

- `02_PROPOSAL.md` against the addon's code: the `leadButton` text `NS.L["Test"]`
  (`settings/Schema.lua:192-196`), the footnote "(General page > Master controls)"
  (`locales/enUS.lua:50`), the Categories Defaults tooltip and popup that say "Reset the strings"
  (`settings/Panel.lua:73`, `:891`), the category switch tooltip (`settings/Schema.lua:421-422`), and
  the page title `L["Categories"]` (`settings/Panel.lua:885`, `:920`). Each citation matches.
- The proposal against `options-ui-§21`: *Test and Preview* (MUST, `options-ui.md:562`), *Location
  strings* (MUST, `:558`) and *Dependent rows* (SHOULD, `:559`).

## The four questions

- **Easier to find?** Yes, at the margin. No row moves, because item 020 already did the structural
  work and the layout is sound. What is left is wording: the player can now tell the one-shot button
  from a mode, see where a grayed row's parent lives, and know what the Categories Defaults wipes.
- **Every schema path kept?** Yes. No `page`, `group`, path, default or stored shape changes. P6,
  the one item that would move paths, is rightly not proposed.
- **Breaks the standard or muscle memory for no gain?** P1 to P4 break nothing and close two MUSTs
  (P1, P2) plus a `options-ui-§13` wording rule (P3) and a SHOULD (P4). P5 is the one item that costs
  muscle memory, see below.
- **Churn for its own sake?** P1 to P4: no. P5: mostly yes.

## Rulings per item

| Item | Ruling | Reason |
|---|---|---|
| P1 *Test* to *Test messages* | Approved | `options-ui-§21`, *Test and Preview*, is a MUST. Host-owned `leadButton` text only. |
| P2 footnote location | Approved | `options-ui-§21`, *Location strings*, is a MUST. PrettyChat has no General tab or rail entry, so "General > Master controls" is the right form. |
| P3 Categories Defaults wording | Approved | The current text understates the blast radius (it also re-enables every category switch and tick). Wording only. |
| P4 dependent-row tails | Approved | `options-ui-§21`, *Dependent rows*. The `localization-§1` register row's evidence is updated in the same commit, as the proposal flags. |
| P5 rename *Categories* to *Messages* (decision A) | **Declined** | See amendment 1. |
| P6 move the XP messages out of Misc (decision B) | No change, as recommended | It is a `savedvariables` migration, out of scope for a settings rework. Not filed. |

## Amendments

1. **Drop P5. The page stays *Categories*.** The gain is small: the sidebar sits beside eight tabs
   named for message families (Loot, Currency, Money, ...), and the page's footnote and editor
   already say "messages". The cost is real: it breaks the sidebar name players already know, it
   splits the page's word from the CLI's `category` word and from the page key
   `Schema.CATEGORY_PAGE = "Categories"`, and it rewrites every *Categories ▸ ...* step path across
   `docs/settings-panel.md`, `docs/smoke-tests.md` and `README.md`. Item 020 put it under its bar at
   45%, and nothing has changed since. With P5 dropped, its two test assertions
   (`tests/test_panel.lua:60`, `:91`) and the smoke step-path rewrite fall out of Phase 2b.
2. **P3 popup keeps the consequence.** The new popup text must still say plainly that the player's
   edited formats are discarded (the current popup's "Your edits in every category are discarded."),
   not only that values "go back to how they shipped". Suggested: "Restore every category tab to its
   defaults? Each category's Enable switch, and every message's Rewrite this message tick and format,
   go back to how they shipped. Your edits in every category are discarded."
3. **Location strings stay consistent.** Every string P2 and P4 write uses "General > Master
   controls" exactly, and the Phase 2b grep over `core/`, `modules/`, `locales/` and `settings/`
   (`options-ui-§21`, *Location strings*) confirms no "General page >" form is left.

Phase 2b runs with P1, P2, P3 (as amended), P4 and the strip-order pin. Side findings S1 to S3 stay
reported only.
