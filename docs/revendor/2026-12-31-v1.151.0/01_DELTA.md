Delta: LibKa0s v1.150.0 -> v1.151.0

Item SB-PC-01 of the save box run (Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`). The payload comes from
`git -C ../LibKa0s archive v1.151.0 LibKa0s testkit tools` (`ac03634a`). The tag was local on this day:
`git -C ../LibKa0s ls-remote --tags origin v1.151.0` prints nothing. If it moves before it is pushed, this is a refresh
(`06_REFRESH_1.md`).

## Base

`grep -n '[Bb]undles' CLAUDE.md` names v1.150.0, and the newest bundle (`2026-12-30-v1.150.0`) ends there. No span bundle
is owed and no base needs correcting.

## Payload before the copy

`diff -rq` of the v1.150.0 tag against `libs/LibKa0s/`: only the undeclared icons, the sounds and the ten Forever files
are missing here. Its `testkit/` against `tests/_kit/`: empty. Nothing had forked. After the copy and before the prune,
`diff -r` of both payloads against the v1.151.0 tag: empty.

## Per-file minors

`git -C ../LibKa0s diff --stat v1.150.0 v1.151.0 -- LibKa0s testkit tools` names five files.

| File | Old | New |
|---|---|---|
| `Options.lua` | 43 | 44 |
| `OptionsWidgets.lua` | 49 | 50 |
| `OptionsSaveBox.lua` | new | 1 |
| `WidgetsSaveBox.lua` | new | 1 |
| `LibKa0s.xml` | | loads the two new files |

The test kit stays at revision 84, byte for byte.

## Contract changes under the majors this addon looks up

`LibKa0s-Options-1.0` and `LibKa0s-Widgets-1.0` are both looked up here.

- **A `dialogControl = "EditBox"` row is a save box.** No row of this addon is one at this commit
  (`grep -rn dialogControl settings core modules` finds none), so no box changes with the copy.
- **A row's `set` now says whether it stored.** The descriptor's `set` is `LibKa0s-Schema-1.0`'s own `Set`
  (`settings/OptionsSetup.lua`), which answers true or false. Nothing to change.
- **`O.RestoreDefaults` and `O.RestoreAllDefaults` drop the unsaved text of what they reset.** This addon's resets are
  its own (`modules/Override.lua`), so they owe the drop themselves once a box is adopted; SB-PC-02 does it.

## Blockers, fixed in this commit

- **A profile change, copy or reset owes `O.DropSaveDrafts()`.** `core/PrettyChat.lua`'s `reloadProfile`, the one body
  behind all three, calls it first. Case: `tests/test_profiles.lua`.
- **The library-absent stub** lacked the three new members, and `tests/test_surface_parity.lua` said so. `SaveBox` and
  `SaveBoxState` answer nil, `DropSaveDrafts` does nothing.

No suite pins an Options or OptionsWidgets minor. `tests/loader.lua` reads its load list from `LibKa0s.xml`, so it needed
no new name.

## Declarations

- **Icons:** the line is kept. The save box's check mark is `confirm`, which is declared.
- **Forever:** `no.` kept; the prune removed the ten Forever files the copy brought.
- **Sounds:** no line, so none.
