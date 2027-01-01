Delta: LibKa0s v1.151.0 -> v1.151.1

Step `libka0s` of the pre-release chain. The payload comes from
`git -C ../LibKa0s archive v1.151.1 LibKa0s testkit tools` (`9c695040`). The tag was local on this day:
`git -C ../LibKa0s ls-remote --tags origin v1.151.0 v1.151.1` prints nothing. If it moves before it is pushed, that is a
refresh (`06_REFRESH_1.md`).

## Base

`grep -n '[Bb]undles' CLAUDE.md` names v1.151.0, and the newest bundle (`2026-12-31-v1.151.0`) ends there. The listing of
vendored tags against recorded ones is empty, so no span bundle is owed, and no base needs correcting.

## Payload before the copy

`diff -rq` of the v1.151.0 tag against `libs/LibKa0s/`: only the undeclared icons, the sounds and the ten Forever files
are missing here. Its `testkit/` against `tests/_kit/`: empty. Nothing had forked. After the copy and before the prune,
`diff -r` of both payloads against the v1.151.1 tag: empty.

## Per-file minors

`diff -rq` of the two tags' `LibKa0s/` and `testkit/` names four files.

| File | Old | New |
|---|---|---|
| `Options.lua` | 44 | 45 |
| `OptionsWidgets.lua` | 50 | 51 |
| `OptionsSaveBox.lua` | 1 | 2 |
| `WidgetsSaveBox.lua` | 1 | 2 |

The test kit stays at revision 84, byte for byte, so the pairing rule holds.

## Contract changes under the majors this addon looks up

`LibKa0s-Options-1.0` and `LibKa0s-Widgets-1.0` are both looked up here. Read from the two versions' API documents, by diff.

- **`O.DropSaveDrafts(rows)` goes by place**: the row's `draftKey`, or the table its path sits in. Reset message passes
  its own row (`settings/Panel.lua:505`), whose `draftKey` is the message's format path (`:408`), so it still drops that
  message's text and no other. The two calls without rows (`core/PrettyChat.lua:94`, `modules/Override.lua:430`) forget
  everything, as before.
- **`applyDefault` answers `false` for a row it left alone.** The descriptor passes `LibKa0s-Schema-1.0`'s own
  (`settings/OptionsSetup.lua:344`), which does.
- **`O.RestoreDefaults` drops only what it wrote.** The Categories page's Defaults is `PrettyChat.ResetCategoriesPage`,
  which calls the drop itself.
- **The green lasts its two seconds over a page drawn again.** No suite here pinned the old look, nor any of the four
  minors.

## Blockers

None. No member is new, so the library-absent stub owes nothing.

## Declarations

- **Icons:** the line is kept. No library-drawn icon is new, and the save box's check mark is `confirm`, declared.
- **Forever:** `no.` kept. Outside `libs/` and `GlobalStrings/` the word ForeverDB is only in tests that check it is not
  used. No TOC names `LibKa0sForever.xml`. The prune removed the ten Forever files the copy brought.
- **Sounds:** no line, so none.
