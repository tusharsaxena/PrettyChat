# Test and sim mode re-look: 03 Fix list (2026-12-31)

| ID | Priority | Outcome | What |
|---|---|---|---|
| TS-1 | P3 | **done in this run** | no headless case pinned the Preview while New holds unsaved text |

No P1 and no P2. Nothing is left for the owner.

## TS-1 (P3, suite only): the Preview beside unsaved text

| Field | Value |
|---|---|
| Closes | 02, V2, both clients |
| What was missing | Since `aa33b57` the New box keeps text that is not stored. The Preview shows the stored wording until a save, and PANEL-36 asks for that in game, but no case would fail if the Preview followed the box instead. |
| Fix | An assertion in `tests/test_save_boxes.lua`, *New: Enter stores the format, and so does the Save button*, between the typing and the Enter. Nothing in the addon changes. |
| Seen red | On a scratch copy whose Preview renders the text in the box: *unsaved text leaves the Preview alone* fails. |
| Smoke owed | none new; PANEL-36 already has the step |

## Considered and not proposed

- **A Preview that follows the text as it is typed.** It would change what the addon draws. The save box run chose the
  stored wording, and PANEL-36 states it. The README sentence that still says otherwise is the audit's PC-119, an open
  question.

## Side findings

- `docs/smoke-tests.md`'s index reads `PANEL-1 – 37`, and the section now ends at PANEL-40. A documentation line, left
  to the docs step.

## Upstream items and carry-overs

None. TS-2 of 2026-12-30 (`SIM:2026-12-30:TS-2`) was answered yes and is done (`75fb7f5`). No earlier row is still
deferred.
