# Test and sim mode re-look — 04 Plan (2026-12-09)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`. Files 01 to 03 are frozen from this approval on;
only the ledger below moves.

## Approval

**Decision: approve.** Given by the run lead on the owner's behalf, under the owner ruling in
`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md` that this run executes the audit's
fix list (the owner's word, relayed: "Relook into all test mode and sim mode data and scenario
coverage"). The run lead's brief allows dropping an item only when it is wrong or not worth its cost,
with the reason recorded here.

## The owner's answers (03, *Open decisions*)

1. **TS-1: taken, option (a).** Every `%s` renders `|cff1eff00Sample|r`, the bare word in an
   uncommon-quality color closed by its own reset, with smoke rows TEST-8 (Retail) and FOREVER-15
   (Forever).
2. **TS-2: taken.** Smoke row FOREVER-16, no code.

## Claude's calls

- **TS-1 is checked against the readers before it lands.** `NS.RenderSample` has five readers: the
  per-string Preview (`settings/Panel.lua:402`, an edit box that draws escapes), the list hover
  (`settings/Panel.lua:490`, a tooltip line), `/pc test`'s report (`modules/Override.lua:639`), the
  diagnostics render check (`modules/Diagnostics.lua:242`, which counts raises only), and the write
  gate through `NS.SampleArgs` (`settings/Schema.lua:373`, which tests for a raise only). An
  escape-wrapped string changes what the first three draw and raises nothing new in the last two.
- **A width specifier now measures the escapes.** `%-6s` pads the 16-byte wrapped placeholder by
  nothing, where it padded the bare word to 6. A live link is longer still, so the new rendering is the
  closer one; `tests/test_render.lua`'s width case changes with it.
- **The case count moves by one** (the characterization case), so `docs/test-cases.md` and the README
  badge are regenerated.
- **The standard gap stays open.** Whether a type-class placeholder in a person slot is a sample person
  (preview-mode, *Sample characters*, rules 1 and 6) is recorded in the run's gap file and waits for the
  standard's ruling. Option (a) keeps the bare word, so nothing here turns on it.

## Left for later

None. Both rows are taken; nothing was dropped.

## Ledger

| Fix | Status | Commit |
|---|---|---|
| TS-1 | done | `TS: TS-1, a %s previews in a link's color with its own reset` |
| TS-2 | done | `TS: TS-2, the first-run picker's eye on Forever, smoke FOREVER-16` |
