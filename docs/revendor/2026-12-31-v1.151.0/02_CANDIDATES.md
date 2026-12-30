# Candidates: LibKa0s v1.150.0 -> v1.151.0

One, and it was decided before the re-vendor (standard v2.154.0, options-ui-§36; the owner's ruling of 2026-12-31).

- **The save box** (OptionsSaveBox 1;
  `docs/api/Options/version-44.5.50.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.1-docs.md`) for the New format
  box of the Categories page's string editor (`settings/Panel.lua`, `buildStringRow`). It is the one box of this addon's
  own that stores typed text. Original and Preview beside it are disabled and are not input.

`W.SaveBox` has no use here: no window of this addon's own holds a text box.
