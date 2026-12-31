# Test and sim mode re-look: 04 Plan (2026-12-31)

**Approval:** the owner's ruling of 2026-12-28 for `release` runs: take every row that sample data, suites, smoke rows
and docs can close, and leave the rest with its reason.

## Claude's calls

- **TS-1 is an assertion in the existing case**, so the inventory and the README badge stay at 831.
- **No new smoke row:** PANEL-36 already asks for *the Preview unchanged*.

## Left for later

Nothing.

## Gate after TS-1

831 passed, 0 failed, 1 skipped on Retail and on Forever, serial and sharded; luacheck 0/0 in 79 files; seed tests 21
passed.

## Ledger

| Fix | Status | Commit |
|---|---|---|
| TS-1 | done | `e542a6e` |
