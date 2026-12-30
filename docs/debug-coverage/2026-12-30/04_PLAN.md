# PrettyChat: debug coverage, plan, 2026-12-30

Status: awaiting rulings

## The rulings

None yet. The ten questions are in `docs/pre-release-checklist/attempt.json`, under the `debug` step, with these ids. No
addon code has changed.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Override.lua:ResetAll` | yes | | | | |
| DC-2 | `DEBUG:unsafe:core/PrettyChat.lua:OnProfileCopied` | yes | | | | |
| DC-3 | `DEBUG:missing:modules/Override.lua:ApplyStrings` | yes | | | | |
| DC-4 | `DEBUG:missing:core/Database.lua:RunMigrations` | yes | | | | |
| DC-5 | `DEBUG:missing:core/PrettyChat.lua:OnInitialize:OnProfileDeleted` | yes | | | | |
| DC-6 | `DEBUG:missing:core/PrettyChat.lua:OnProfileChanged` | no | | | | |
| DC-7 | `DEBUG:missing:diagnostics:globals` | no | | | | |
| DC-8 | `DEBUG:missing:diagnostics:timing` | no | | | | |
| DC-9 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | no | | | | |
| DC-10 | `DEBUG:missing:modules/Override.lua:ApplyStrings:untraced-flows` | no | | | | |

## The counts

The same on Retail and on WoW Forever.

| | Before | After |
|---|---|---|
| Lines in a normal session | 72 | |
| Lines in a steady state of 100 passes | 0 | |
| Lines in the diagnostics report, on the fakes | 59 | |
