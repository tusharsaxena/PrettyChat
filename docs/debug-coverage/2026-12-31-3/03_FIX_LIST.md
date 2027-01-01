# PrettyChat: debug coverage, fix list, 2026-12-31, third run

Nothing to fix.

The one code change since the last bundle leaves no gap. Every main flow has a line that says what happened and why, no text is built
while logging is off, and the steady state is quiet.

## Looked at and left alone

- The login's ask for the skin picker returns with no line while the addon is off (`core/PrettyChat.lua:267`, a minor flow). The `[Init]`
  line of the same log already says `stood down: disabled`, and so does the report's `state` section. A second line would repeat it.
- Turning the addon off writes three lines: the command, `[Lifecycle]` with the hold, and `[Apply]` with the texts put back. Each says
  something the others do not.
- The first line of a new install is `[Migrate] v0→v3 (2 steps)`, once. On an install that had settings, the same line means they
  were not found, which is worth having. `docs/debug.md` explains it.
- A tab click writes `[UI] categories tab Money` and `[TIMING] categories:Money ...`. The second carries the time, which the
  first cannot.
- One line per combat edge with visibility at Only in combat or Only out of combat: asked for by debug-logging-§8.

## For LibKa0s

Unchanged in v1.152.0. Both are already asked in other addons' attempt files, so they are not asked again here.

- `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`: a timed page builds its parts, heap and total text while logging is off
  (`libs/LibKa0s/DebugLogTiming.lua:145`).
- `libs/LibKa0s/Slash.lua:518` and `libs/LibKa0s/Lifecycle.lua:149` build their line the same way, once per refused command and once per
  edge.

## Side findings

None. PC-120 of `docs/audits/2026-12-31-2/`, named here in the last bundle, is fixed in b7c3297.
