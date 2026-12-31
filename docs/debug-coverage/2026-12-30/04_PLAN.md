# PrettyChat: debug coverage, plan, 2026-12-30

Status: closed

## The rulings

2026-12-31: the owner approved all ten rows as recommended. The answers are in `docs/pre-release-checklist/attempt.json`,
under the `debug` step, with these ids, each marked applied.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Override.lua:ResetAll` | yes | yes, 2026-12-31 | `tests/test_debug_coverage.lua` | none: nothing to see in the game | 938802e |
| DC-2 | `DEBUG:unsafe:core/PrettyChat.lua:OnProfileCopied` | yes | yes, 2026-12-31 | `tests/test_debug_coverage.lua` | none: nothing to see in the game | 938802e |
| DC-3 | `DEBUG:missing:modules/Override.lua:ApplyStrings` | yes | yes, 2026-12-31 | `tests/test_debug_coverage.lua` | DIAG-35 | 938802e |
| DC-4 | `DEBUG:missing:core/Database.lua:RunMigrations` | yes | yes, 2026-12-31 | `tests/test_debug_coverage.lua` | DIAG-37 | 938802e |
| DC-5 | `DEBUG:missing:core/PrettyChat.lua:OnInitialize:OnProfileDeleted` | yes | yes, 2026-12-31 | `tests/test_debug_coverage.lua` | DIAG-36 | 938802e |
| DC-6 | `DEBUG:missing:core/PrettyChat.lua:OnProfileChanged` | no | yes, 2026-12-31 | `tests/test_debug_coverage.lua` | DIAG-36 | 938802e |
| DC-7 | `DEBUG:missing:diagnostics:globals` | no | yes, 2026-12-31 | `tests/test_diagnostics.lua` | DIAG-38 | 938802e |
| DC-8 | `DEBUG:missing:diagnostics:timing` | no | yes, 2026-12-31 | `tests/test_diagnostics.lua` | DIAG-38 | 938802e |
| DC-9 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | no | yes, 2026-12-31 | `tests/test_debug_coverage.lua` | DIAG-37 | 938802e, and the commit of this update |
| DC-10 | `DEBUG:missing:modules/Override.lua:ApplyStrings:untraced-flows` | no | yes, 2026-12-31 | none: words only | none | 938802e |

## The counts

The same on Retail and on WoW Forever.

| | Before | After |
|---|---|---|
| Lines in a normal session | 72 | 87 |
| Lines in a steady state of 100 passes | 0 | 0 |
| Lines in the diagnostics report, on the fakes | 59 | 69 |
| Walks of every setting for a log line, one reset, logging off | 2 | 0 |

Of the 15 new lines of the session, 11 are DC-3's `[Apply]` lines, 1 is DC-4's and 3 are DC-9's. Of the 10 new lines of the report, 9 are
DC-8's page times and 1 came with the re-vendor of LibKa0s v1.151.1, whose running files take one line more. The full recheck is
`docs/debug-coverage/2026-12-31/`.

The recheck found one gap in DC-9 as first built: a picker held by combat at login, and shown before logging was turned on, left its
hold in the log without the end. The end now waits with the hold.
