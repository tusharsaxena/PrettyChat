# Test and sim mode re-look: 04 Plan (2026-12-31, second run)

**Approval:** the owner's ruling of 2026-12-28 for `release` runs: take every row that sample data, suites, smoke rows
and docs can close, and leave the rest with its reason.

## Claude's calls

- **TS-1 is an assertion in an existing case**, so the inventory and the README badge stay at 818.
- **No smoke row takes PANEL-36's place**, for the reason in 03.

## Left for later

Nothing.

## Gate after TS-1

818 passed, 0 failed, 1 skipped on Retail and on Forever, serial and with 4 jobs (not `--jobs auto`: this run's cap);
luacheck 0/0 in 77 files; seed tests 21 passed.

## Ledger

| Fix | Status | Commit |
|---|---|---|
| TS-1 | done | `ae4b826` |
