# 01: Current state (Ka0s Pretty Chat)

**Run date:** 2026-12-31
**Audited against:** Ka0s WoW Addon Standard **v2.153.1**
**Standard source:** sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`.
It passed the currency checks: `git status --porcelain` printed nothing, and `HEAD` equals
`git ls-remote origin refs/heads/master`. No network copy was fetched, so there was nothing to
`diff -rq` against. The playbook is `AUDIT.md` at the same SHA, the same one the audit of 2026-12-30 used.
**Repo kind:** **Addon.** `dev-copilot-profile` printed `profile=wow kind=addon`, and
`standards/ADDONS.md` lists it: Clients `Retail · Forever`, launcher entries `Enabled`, skin preview
`console`, Sim `none`. The full addon rule set applies.
**Tree audited:** branch `feat/2026-12-30-pre-release`, HEAD `29fd1299a5366132b218618a40151b48544709fa`
("Re-vendor LibKa0s v1.151.1"), clean.
**ID prefix:** `PC-`. The previous audit is `docs/audits/2026-12-30/`, which ended at `PC-118`, so new IDs
start at `PC-119`. That bundle is frozen and was not edited.

**Why it ran again a day later:** code changed outside a chain. The *New* format box became a save box
(`aa33b57`), and LibKa0s moved from v1.150.0 to v1.151.1. The standard did not change, so rule text was
re-read where the new code or an open deviation touches it. The mechanical checks were run again over the whole tree.

## Layout and TOC

- 108 tracked authored `.lua` files by the census denominator. 29 are under `GlobalStrings/`, loaded by
  nothing; the other 79 are the files `luacheck` lints. The TOC loads 26.
- Over the 1500-line cap: only `GlobalStrings/GlobalStrings.lua` (25,361), generated and `exempt` in the
  hub. In the 1000-1500 band: `settings/Panel.lua` (1174) and `tests/test_panel_categories.lua` (1134).
- `## Interface: 120107, 16001`, `## X-Curse-Project-ID: 919766`, `X-Standard` present, one SavedVariables
  global. Load-bearing TOC positions carry their annotation.
- The icon texture is an uncompressed 128x128 32-bit TGA. `media/` holds only `logos/` and `screenshots/`,
  so there is no private copy of art `libs/LibKa0s/media/` ships.

## Libraries

- Root `CLAUDE.md` declares LibKa0s v1.151.1, 14 icons and `LibKa0s forever: no.` The ship folder
  matches that tag apart from the declared-away Forever files, icons and sound pack. `tests/_kit/` is identical
  (kit revision 84). The tag is local to `../LibKa0s` and not on its remote yet.
- The debug console, options toolkit, dispatcher and test harness are the library's. No own copy exists. The
  Options stub answers the three new members (`SaveBox`, `SaveBoxState`, `DropSaveDrafts`,
  `settings/OptionsSetup.lua`). The combat performance harness is absent under the ratified
  `performance-§12` row; the frame-budget scenarios are in `tests/perf.lua`.
- No control draws a word, a glyph or a Blizzard atlas in place of a catalog mark: the addon builds no
  window of its own.

## The save box

`settings/Panel.lua`'s `newFormatRow` draws *New* through the library's row maker. It stores on Enter or
the Save button, through the one write seam. A profile change and the page's Defaults drop unsaved text.
The code and three documents cite `options-ui-§36`, which the published standard does not carry yet: it is in v2.154.0,
on the local branch `feat/2026-12-31-save-boxes`. See *Checked and not filed* in `02`.

## Disabled state

Measured again, not carried over (`03` E4).

- One latch, two holds, one teardown (`PrettyChat.StandDown`, `modules/Override.lua`).
- One event registration site, undone. Cancelable timers are canceled. No hook, no `OnUpdate`, no
  ticker, no message. After a disable: 0 registrations, 0 timers, the picker and the console hidden.
- Every reserved verb the addon registers, the bare `/pc` and the schema CLI answer while disabled. `test`
  and `skin` refuse on one line.
- `tests/test_disabled.lua` covers steps 1 to 10. Steps 5 and 8 are weaker than the text (PC-116).

## Settings coverage, words and layout

`docs/settings/2026-12-30/04_PLAN.md` names all three lenses, so `options-ui-§25` to `§35` now bind. The owner
ruled its five questions on 2026-12-31 (`docs/pre-release-checklist/attempt.json`). Four of them are still to be
carried out by the settings step; the fifth, an ask to LibKa0s, is applied.

## Documentation

- Every Tier 1 document is present and every live `.md` has exactly one row in the map.
  `docs/pre-release-checklist/` is now named, so PC-115 closes.
- Both quirks files carry their own catalog at v2.153.1, verbatim.
- README: H1 `Pretty Chat (Retail and Forever)`, two badge rows with the three linked badges, no
  bundled-library inventory, a Usage of 739 words in `###` sub-sections. One statement in it is false (PC-119).

## Gates run today

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 79 files |
| `lua tests/run.lua --jobs 4`, Retail profile | 801 passed, 0 failed, 1 skipped, 802 total |
| the same, `KA0S_KIT_CLIENT=forever` | 801 passed, 0 failed, 1 skipped, 802 total |
| `lua tests/perf.lua` | 19 budget checks, 0 over |
| complexity suite (vendored runner) | 0 warnings, 1919 functions, max CCN 15 |
| `python3 -m pytest -q tools/seeds` | 21 passed |
| line endings | 0 of 1133 tracked files off the pin |
