# 03 — Verification plan (PrettyChat, review of 2026-12-08)

## Pre-flight (headless, from the repo root)

```sh
B=~/.claude/dev-copilot/bin/ka0s-bounded
$B luacheck .                                         # expect 0 warnings / 0 errors
$B lua5.1 tests/run.lua                               # Retail profile, expect N passed, 0 failed, 1 skipped
KA0S_KIT_CLIENT=forever $B lua5.1 tests/run.lua       # Forever profile, same numbers
$B lua5.1 tests/run.lua --list > /tmp/list.txt && diff --strip-trailing-cr /tmp/list.txt docs/test-cases.md
timeout 300 python3 -m pytest -q -p no:cacheprovider tools/seeds   # 21 passed
$B bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle  # 0 warnings
```

Baseline today: 712 passed / 1 skipped / 713, luacheck 0/0 in 72 files, complexity 0 warnings.

## Per-change tests

### C-01: lazy popups

- **Setup:** none.
- **Steps:** run the new `tests/test_panel.lua` case "loading the addon writes no StaticPopupDialogs key".
- **Expected:** no `PRETTYCHAT_*` key exists after load, and both keys exist after the respective confirm.
- **Pass:** the case is green, and red if the load-time block is restored.

### C-02: render gate

- **Steps:**
  1. Run the new `tests/test_schema.lua` cases: bare percent refused, `%%` stored, gate agrees with `string.format` over the corpus and all 79 defaults.
  2. `/pc set <any format path from /pc list formatstring> 100%`.
- **Expected:** a "Not saved — … can't be formatted" line is printed, and `/pc get` shows the old value.
- **Pass:** nothing is stored, and every shipped default still saves.

### C-03: prune after a complete walk

- **Steps:** run the new migration case that stubs step 2 to raise.
- **Expected:** `schemaVersion == 1`, and the `LOOT_ITEM_CREATED_SELF` override is still present.
- **Pass:** boolean, as stated.

### C-04: notice retry disarmed

- **Steps:** run the new `disabled/4` case.
- **Expected:** one timer queued before the disable, and zero `skinNotice` writes after the fired callback.
- **Pass:** boolean. The case must go red when the generation check is removed.

### C-05 to C-09

- **C-05:** `grep -n 'EXACTLY ONE VERB\|one gated verb\|one feature verb' settings/Slash.lua docs/slash-dispatch.md` returns nothing.
- **C-06:** the new launcher case is green, and red if `openSkinPicker` is removed from the descriptor.
- **C-07:** `/pc test` output is byte-identical on enUS. Diff a captured report before and after.
- **C-08:** `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/|GlobalStrings/|tests/)' | xargs grep -n '"Ka0s Pretty Chat"'` returns exactly one hit, in `core/Constants.lua`.
- **C-09:** `/pc resetall` prints the new line, and the minimap button stays hidden if it was hidden.

## Smoke tests in the client (human-run)

| ID | Check | Steps | Expected |
|---|---|---|---|
| SMK-001 | F-001 game-menu taint | Retail. `/reload` with only PrettyChat and its libraries enabled. Open the game menu and click Logout, then Settings and Macros. Repeat with taint logging on: `/console taintLog 1`, then read `Logs/taint.log` | **Before C-01:** record whether `ADDON_ACTION_FORBIDDEN` names PrettyChat. **After:** no error, and no PrettyChat line in the taint log |
| SMK-002 | F-002 bare percent | In the Categories page, set any format to `+5% %s` and press Enter | **Before:** stored, and a matching chat line errors or drops. **After:** refused with the new line. Also confirm `%%` renders as a literal `%` in live chat |
| SMK-003 | F-005 notice retry | First session after a `SKIN_NOTICE_VERSION` bump (or with `db.global.skinNotice` cleared). Enter combat (training dummy) before login completes, then `/pc disable`, then leave combat | No notice shows, and no Lua error. **After C-04:** `/dump PrettyChatDB.global.skinNotice` is unchanged by the retry |
| SMK-004 | Combat visibility | Set `General.visibility` to `inCombat`, loot an item out of combat and then in combat | Blizzard's wording out of combat, PrettyChat's in combat. Repeat for `outOfCombat` |
| SMK-005 | Cross-addon slash | With every roster addon enabled, type `/pc` and `/prettychat` | The PrettyChat panel opens, and no other addon responds |
| SMK-006 | Forever client | Repeat SMK-002 and SMK-004 on WoW Forever (16001) | Same results |

## Regression suite

- The full headless suite is green under both profiles. The inventory diff is empty after regeneration, and the badge equals the passed count with the skip excluded (testing-§5).
- luacheck 0/0. Complexity 0 warnings, max CCN ≤ 15.
- The client boots with no Lua error. Run `/pc test all`, then `/pc debug diagnostics`, which reports no render failure.

## Security / concurrency spot-checks

- **SMK-001** is the security-adjacent check (taint).
- No race tooling applies to single-threaded Lua. C-04's case covers the timer ordering.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-01 | | | plus SMK-001 |
| C-02 | | | plus SMK-002, SMK-006 |
| C-03 | | | |
| C-04 | | | plus SMK-003 |
| C-05 | | | |
| C-06 | | | |
| C-07 | | | |
| C-08 | | | |
| C-09 | | | |
| SMK-004 | | | |
| SMK-005 | | | |
