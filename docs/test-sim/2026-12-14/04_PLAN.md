# Test and sim mode re-look — 04 Plan (2026-12-14)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`. Files 01 to 03 are frozen from this approval on;
only the ledger below moves.

## Approval

**Decision: approve TS-1 to TS-4.** The owner's instruction in this conversation, 2026-12-14: "add test
mode/sim mode data for all the new features you added - e.g. in AbsorbTracker, add sim mode data for the
new heal absorbs". As the run lead relayed it, every row closing a gap on a 2026-12-13 batch feature is
taken (03, *Owner approval*). TS-5 covers older strings and waits for the owner.

## The owner's answers

The owner asked no per-row question. The run lead answered 03's open decisions under the instruction
above, and 03 records them: rows TS-1 to TS-4 taken now, TS-5 deferred, no state word and no scenario
(PrettyChat has neither a test mode nor a simulator), smoke ids TEST-9, FOREVER-18, FOREVER-19 and
TEST-10.

## Claude's calls

- **TS-1's hint is per string, not per class.** `PLAIN_SLOTS` lists the conversion indexes whose
  argument arrives live as plain text, for the four keys where that is certain (a skill name, a zone
  name). `NS.RenderSample(fmt, globalName)` takes the name as an optional second argument. Without a
  name it renders exactly as before, so the write gate (`NS.SampleArgs`) and the diagnostics count do
  not move.
- **TS-1's readers.** The Preview passes the string's global name, and so do the list hover and both
  report lines (Original and Formatted). The Original line passes it too, because Blizzard's own
  `SKILL_RANK_UP` also receives the skill name as plain text.
- **TS-1's guard cases.** Every `PLAIN_SLOTS` key is a shipped default and each listed index is a `%s` in
  its default's conversion sequence, so a renamed key or a reworded default fails the suite instead of
  silently previewing green again.
- **TS-3's cases describe shipped behavior.** They pass when they arrive. Each is shown red by
  temporarily breaking the condition it pins (testing-§12), and the code is then restored.
- **The case count moves**, so `docs/test-cases.md` and the README badge are regenerated with the last
  code fix.

## Left for later

- **TS-5 (P2, DEFERRED):** older strings' plain-text slots. These predate the batch, so they wait for the
  owner's call. TEST-9 records which new slots arrive plain live, and that answer should come first.

## Ledger

| Fix | Status | Commit |
|---|---|---|
| TS-1 | done | `TS-1: a skill or zone slot previews as plain text, smoke TEST-9 and FOREVER-18` |
| TS-2 | done | `TS-2: the gate notice on Forever, smoke FOREVER-19` |
| TS-3 | done | `TS-3: the category-off note under a filter and while stood down, smoke TEST-10` |
| TS-4 | done | `TS-4: name Test this category and the category-off line in the slash reference` |

TS-1's commit carried a malformed README Tests badge (`Tests-%2F_passing`): a regeneration script in a
scratchpad shared with other runs was rerun without its count argument. Its `docs/test-cases.md` was
correct (757). TS-3's commit restores the badge, at 759.
