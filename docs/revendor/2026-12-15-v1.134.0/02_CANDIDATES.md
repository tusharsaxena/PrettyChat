# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`, the tag's CHANGELOG block `## v1.134.0 — 2026-12-15`, `docs/api/Widgets/version-32.4.7.19.3.8.8.9.6.2.3.1.1-docs.md` and `docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2-docs.md`.

## Class A: delivered on the copy

- **LK-FADE, the library's windows fade.** The debug console (DebugLog 25) and its copy window (WidgetsCopyWindow 9) fade in and out with the defaults (on, 0.2 s, 0.2 s) until the host registers its config. The skin picker (OptionsSkinPicker 14) fades in.

## Class B: host change required

- **C2, the General > Window tab** (`O.FadeRows`, OptionsAppearance 9) and **`W.RegisterFade`** (WidgetsFade 1): three profile rows and the owner's config getter, so the library windows above follow the player's setting. Additive. Decided by the run (FF-2).
- **C8, route the addon's own windows and HUD displays.** Not applicable: PrettyChat is frameless and builds no window or display of its own (`grep -rn CreateFrame core modules settings` finds the combat watcher and the Categories tree's fit watcher, neither a window).
- **C6, the fold's mode marker** (WidgetsHeader 6). Not applicable: no window of this addon folds, and there is no hand-built folded mode word.

## Class C: whole-module adoption

None. No major was added. Widgets becomes a consumed major through FF-2's `RegisterFade`.
