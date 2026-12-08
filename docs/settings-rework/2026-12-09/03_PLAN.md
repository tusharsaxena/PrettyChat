# Settings rework 2026-12-09: plan and ledger

Phase 2b of `/dev-copilot:wow-settings-rework`, run under `APPROVAL.md` (approve-amended). The
proposal files (`01_INVENTORY.md`, `02_PROPOSAL.md`) and `APPROVAL.md` are frozen; only the ledger
below moves. Standard v2.128.0, LibKa0s v1.129.0.

The work lands on the run's existing branch `feat/2026-12-09-addon-polish`, not on a
`feat/<date>-settings-rework` branch: the collection run's fences say so (a repo-local plan
convention takes precedence, as the command allows).

## The approved layout

No row moves page, tab or subsection, and no schema path, default or stored shape changes. The
sidebar stays *General · Categories · Profiles*. Only words change:

- **P1.** The composer's `leadButton` reads *Test messages* (`options-ui-§21`, *Test and Preview*).
- **P2.** The Categories footnote ends "(General > Master controls)" (`options-ui-§21`, *Location strings*).
- **P3.** The Categories Defaults tooltip and popup list what the page-wide reset restores: each
  category's Enable switch, and every message's *Rewrite this message* tick and format. The popup
  keeps "Your edits in every category are discarded." (amendment 2).
- **P4.** Dependent-row tails (`options-ui-§21`, *Dependent rows*): the category switch's tooltip
  ends "Needs Enable PrettyChat (General > Master controls).", the tick's "Needs Enable <Category>.",
  and the *New* box's "Needs Rewrite this message.".
- **Strip-order pin.** One case spells out both pages' strips by name.

## The owner's answers

- **A (rename Categories to Messages): declined** (amendment 1). P5 and its two test assertions and
  step-path rewrite fall out.
- **B (move the XP messages out of Misc): no change**, as recommended.
- **Location strings** use exactly "General > Master controls" (amendment 3). The closing grep over
  `core/`, `modules/`, `locales/` and `settings/` for "General page >" finds nothing.

## Claude's calls

- **The strip-order pin is one new case**, not two. The General strip was already pinned by name
  (`the General page draws a strip whose first tab is Master controls`), and the Categories strip was
  pinned against `CATEGORY_ORDER`, so a reorder there moved the strip and its expectation together.
  The new case spells out both strips and carries the `-- red under:` comment. It sits after the
  General strip case, because an earlier `generalPanel:Show()` would empty the first-show build case.
- **The tick's tail interpolates the category**, `Needs Enable %s.`, so it names the exact row label.
  That is a third routed string with an English category name in it, so the `localization-§1`
  register row in `docs/ARCHITECTURE.md` now names three strings and quotes the reworded category
  tooltip. The row's evidence changes; the deviation does not.
- **Old keys removed in the same change**: `Test`, the "General page >" footnote, the two "Reset the
  strings…" sentences and the three tooltips without tails.
- **Smoke rows:** PANEL-7 (the General layout), PANEL-10 (the footnote) and RESET-3 if it quotes the
  Defaults wording are rewritten and owe a new sign-off. TEST-2 and LOC-4 get the step path
  *General ▸ Test messages* and keep theirs. No *Result:* is filled here.

## Side findings left alone

- **S1** (standard gap): a Defaults button that opens a confirmation has no "…" and `options-ui-§21`
  names only *Reset all settings* as its exception. Recorded upstream for v2.129.0; nothing changes here.
- **S2**: PrettyChat#19 to #22 stay open as filed.
- **S3**: the *Original* box and the GLOBALNAME caption still cannot be copied.

## Ledger

| Step | What | Status | Commit |
|---|---|---|---|
| 1 | Plan (this file) | done | ed6e0fa |
| 2 | Rows: none move | done (no change) | n/a |
| 3 | Hooks: none move | done (no change) | n/a |
| 4 | Duplicates: none | done (no change) | n/a |
| 5 | Words: P1, P2, P3, P4 in `locales/enUS.lua`, `settings/Schema.lua`, `settings/Panel.lua`; old keys removed; "General page >" grep clean | done | ed6e0fa |
| 6 | Tests: assertions for P1-P4, the strip-order pin, `docs/test-cases.md` and the badge (731) | done | ed6e0fa |
| 7 | Docs: settings-panel, smoke rows (PANEL-7, PANEL-10, RESET-3 rewritten and pending; TEST-2, TEST-3, LOC-4 step paths), README, ARCHITECTURE (register row, slash paragraph), debug, module-map, scope, skins, slash-dispatch | done | SR: settings rework P1-P4 (docs, smoke rows) |
| 8 | Gate: luacheck 0/0, `lua tests/run.lua` and the forever profile 731/0/1, `pytest tools/seeds` 21 | done, before each commit | ed6e0fa, SR: settings rework P1-P4 (docs, smoke rows) |
| 9 | Finish: report | done | n/a |
