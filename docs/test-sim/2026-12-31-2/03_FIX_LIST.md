# Test and sim mode re-look: 03 Fix list (2026-12-31, second run)

| ID | Priority | Outcome | What |
|---|---|---|---|
| TS-1 | P3 | **done in this run** | no headless case pinned the Preview while New holds text not yet stored |

No P1 and no P2. Nothing is left for the owner.

## TS-1 (P3, suite only): the Preview beside text not yet stored

The same gap as TS-1 of `docs/test-sim/2026-12-31/`. Its assertion lived in `tests/test_save_boxes.lua`, which left with
the save box in `aedc352`.

| Field | Value |
|---|---|
| Closes | 02, W2, both clients |
| What was missing | The README now says the Preview shows the result after Enter or Okay (PC-119), and no case would fail if the Preview followed the typing instead. |
| Fix | An assertion in `tests/test_panel_categories.lua`, *the Preview box renders the live format with sample arguments*, before its Enter. Nothing in the addon changes. |
| Seen red | On a scratch copy whose Preview follows the typing: *text not yet stored leaves the Preview alone* fails. |
| Smoke owed | none: no code of this addon runs while the player types |

## Side findings

- PC-120 (the first-run picker's delayed job on a disabled addon) is the audit's open question. It does not change what
  a preview draws.
- The gallery slide that says the Preview updates as you type is the fixes step's question
  (`SHOWCASE:03-editor:preview-as-you-type`).

## Upstream items and carry-overs

None. No earlier row is still deferred.
