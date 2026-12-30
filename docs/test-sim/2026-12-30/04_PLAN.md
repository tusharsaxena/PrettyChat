# Test and sim mode re-look: 04 Plan (2026-12-30)

**Approval:** the owner's ruling of 2026-12-28 for `release` runs: take every row that sample data, suites, smoke rows
and docs can close, and leave the rest with its reason.

## Claude's calls

- **TS-1 lists slots by string, not by category.** Four categories hold no link today, but a rule for a whole category
  would make a link added later preview wrong without a failure. The test covers the category side: a new string in one
  of the four fails until it is listed.
- **Slots follow Blizzard's argument order**, so the report's `Original:` line is right too, including the two names
  that PrettyChat's own format leaves out (`LOOT_DISENCHANT_CREDIT`, `COMBATLOG_DISHONORGAIN`).
- **TEST-17 is one row for both clients**, like TEST-11 to TEST-16.

## Left for later

- **TS-2**, saved as the question `SIM:2026-12-30:TS-2`.

## Gate after TS-1

788 passed, 0 failed, 1 skipped on Retail and on Forever, serial and sharded; luacheck 0/0; perf 19 checks, 0 over; seed
tests 21 passed.

## Ledger

| Fix | Status | Commit |
|---|---|---|
| TS-1 | done | `03e7404` |
| TS-2 | waiting for the owner | |
