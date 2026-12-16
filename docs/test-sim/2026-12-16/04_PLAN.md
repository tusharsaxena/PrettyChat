# Test and sim mode re-look — 04 Plan (2026-12-16)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`. Files 01 to 03 are frozen from this approval on;
only the ledger below moves.

## Approval

**Decision: approve TS-1 and TS-2.** The owner's request, relayed by the run lead on 2026-12-16: "update
test/sim mode data (we'll be releasing changes soon) for all addons that support it". Under it, every row
closing a gap on a feature changed since `2.0.0-release` is taken (03, *Owner approval*). TS-3 covers older,
unchanged strings and waits for the owner.

## The owner's answers

The owner asked no per-row question. The run lead answered 03's open decisions under the request above, and
03 records them: TS-1 and TS-2 taken now, TS-3 deferred, no state word and no scenario (PrettyChat has
neither a test mode nor a simulator), smoke ids TEST-11 and TEST-12, both written for both clients.

## Claude's calls

- **The work stays on `feat/2026-12-16-pre-release`**, the branch the run was started on, not a separate
  `feat/<date>-test-sim` branch.
- **TS-1's cases live in `tests/test_window_tab.lua`**, the suite that owns the fade's live-mode helpers
  (`withMode`, `consoleFrame`), so the kit's fade mode is switched and put back in one place. Each case builds
  its own instance and closes the first-run picker itself, so the suite stands alone under `--jobs auto`.
- **TS-1's cases describe shipped behavior,** so they pass on arrival. Each was shown red by temporarily
  breaking the line it pins (testing-§12), then restored, nothing of it committed: (a) failed with the
  console's `IsShown` answering the frame's physical state for the report (the library's reveal then skips
  its `Show`; done by a scratch override in the case, since `libs/` is never edited); (b) failed with
  `consoleShown` reading the frame, and, separately, with `previewEnter`'s `sampled` short-cut removed (the
  existing `test_skin_preview.lua` eye cases went red with it).
- **The eye is driven through `NS.SkinPreview`'s hooks directly,** not the picker's button: the button's
  path is already pinned in `test_skin_preview.lua` under the kit's `instant` mode, and the gap was only the
  fade-out in flight.
- **TS-2 is a new row, not a re-opened TEST-9.** TEST-9's check passed and keeps its sign-off; the record is
  a separate observation across both clients. A key TEST-12 shows plain becomes a one-line `PLAIN_SLOTS`
  change for the owner, outside this bundle.
- **The case count moves** (768 to 770), so `docs/test-cases.md` and the README badge are regenerated with
  TS-1. TS-2 adds no case.
- **`docs/ARCHITECTURE.md`'s Documentation map** already registers `docs/test-sim/` as a frozen store; no
  change.

## Left for later

- **TS-3 (P2, DEFERRED):** older strings' plain-text slots (carried from 2026-12-14 TS-5). They predate
  `2.0.0-release`, so they wait for the owner, and TEST-12's record should come first.

## Ledger

| Fix | Status | Commit |
|---|---|---|
| TS-1 | done | `TS2-1: the preview report and the picker's eye through the console's fade, smoke TEST-11` |
| TS-2 | done | `TS2-2: record which link-slot PC-23 lines arrive plain, smoke TEST-12` |
