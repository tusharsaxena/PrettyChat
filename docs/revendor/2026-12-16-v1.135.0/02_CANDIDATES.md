# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`, the tag's CHANGELOG block `## v1.135.0 — 2026-12-16`, `docs/api/Core/version-22.3-docs.md` and `docs/api/Widgets/version-33.4.7.19.3.8.8.9.7.2.3.1.1-docs.md`.

## Class A: delivered on the copy

None visible in this addon: the library windows PrettyChat shows (the debug console and its copy window) have no lock and are unchanged.

## Class B: host change required

- **`MakeResizable`'s `opts.isLocked`, `grip:Sync()`, `Core.SyncResizeGrips`** (Core 22) and the fold's locked-grip rule (WidgetsHeader 7): for a host with a lockable, resizable window. Not applicable: PrettyChat builds no resizable window and has no lock (`grep -rnE "MakeResizable|resizeGrip|StartSizing|SetResizable|gripShown|SetGrip" core modules settings` finds nothing). The grip brief lists PrettyChat under "no grip of their own: re-vendor only".

## Class C: whole-module adoption

None. No major was added.
