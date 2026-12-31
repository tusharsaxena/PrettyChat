# 01: Current state (Ka0s Pretty Chat)

**Run date:** 2026-12-31 (the second audit of the day)
**Audited against:** Ka0s WoW Addon Standard **v2.154.0**
**Standard source:** network fetch of `master` with `curl`, saved whole: `AUDIT.md`, `standards/STANDARDS.md`,
`standards/ADDONS.md` and the 33 section files the index links. The sibling checkout `../WowAddonStandards` at
`e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60` is clean, equals `origin/master`, and `diff -rq` against the fetched files is empty.
**Repo kind:** **Addon.** `dev-copilot-profile` printed `kind=addon`. The roster row: Clients `Retail · Forever`,
launcher entries `Enabled`, skin preview `console`, Sim `none`. The full addon rule set applies.
**Tree audited:** branch `feat/2026-12-30-pre-release`, HEAD `a0683b2eeb74bc302c5a9769900e9cd318c30d02`, clean.
**ID prefix:** `PC-`. The audit before this one is `docs/audits/2026-12-31/`, which ended at `PC-119`. It is frozen
and was not edited.

**Why it ran again:** the standard moved on, and 22 commits landed since `29fd129`: the fixes, settings, sim and
debug steps, LibKa0s v1.152.0, and the return of the plain *New* box.

**How it was read:** `AUDIT.md` was read whole. The standard's own change since the last audit was read in full
(the save-box rules). The other sections were re-read where changed code or an open deviation touches them. The
rest was checked by the playbook's commands, not read again word by word. All 1258 lines of the code diff since
`29fd129` were read.

## Layout and TOC

- 26 authored files load from the TOC. Over the 1500-line cap: only `GlobalStrings/GlobalStrings.lua` (25,361),
  generated and `exempt` in the hub. In the 1000-1500 band: `tests/test_panel_categories.lua` (1200) and
  `settings/Panel.lua` (1171).
- `## Interface: 120107, 16001`, one SavedVariables global, a real project id, load-bearing positions annotated.
- The icon texture is an uncompressed 128x128 32-bit TGA. `media/` holds only logos and screenshots, so there is
  no private copy of art that `libs/LibKa0s/media/` ships.

## Libraries

- Root `CLAUDE.md` names LibKa0s v1.152.0, 14 icons and `LibKa0s forever: no.` The payload matches that tag
  apart from what the declarations leave out. `tests/_kit/` is identical (kit revision 84). The tag is on the remote.
- The debug console, options toolkit, dispatcher and test harness are the library's: the addon owns a descriptor
  and a degradation stub for each (`core/DebugLogSetup.lua`, `settings/OptionsSetup.lua`, `settings/Slash.lua`,
  `core/CoreSetup.lua`). The combat performance harness is absent under the ratified `performance-§12` row.
- The addon draws no control of its own, so no word, glyph or atlas stands where a catalog mark belongs.

## Save boxes (`options-ui-§36`)

- The addon builds three text boxes, all AceGUI's, all on the Categories page. *Original* and *Preview* are
  read-only. *New* stores through `OnEnterPressed` (`settings/Panel.lua:459`), which is Enter or Okay.
- No `W.SaveBox`, `O.SaveBox` or `O.DropSaveDrafts` is left in authored code. Compliant.

## Disabled state

Measured again (`03` E4). One latch, two holds, one teardown, and the conformance suite covers all ten steps.

- After a disable: no registration, no timer, the picker and the console hidden, every global restored.
- Every reserved verb the addon registers, the bare `/pc` and the schema CLI answer. `test` and `skin` refuse on
  one line.
- **One hole:** the first-run picker's queued job still writes a SavedVariable on a disabled addon (PC-120).

## Settings, words and register

- `docs/settings/2026-12-30/04_PLAN.md` and `docs/settings/2026-12-31/04_PLAN.md` are closed and name all three lenses.
- `docs/settings-panel.md` ends in `## Fixed by design`, nine rows with every column filled.
- The `Misc` tab reads *Discoveries*; no catch-all tab name is left.

## Documentation

- Every Tier 1 document exists, each Tier 2 trigger is answered, and every live `.md` has one row in the map.
- Both quirks files carry their own catalog at v2.154.0, equal to the standard's text.
- README: the H1 names both clients, the three linked badges are links, Usage is 768 words in six `###`
  sub-sections, the longest 266. One statement is false (PC-119).

## Gates run today

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 77 files |
| `lua tests/run.lua --jobs 4`, Retail profile | 818 passed, 0 failed, 1 skipped, 819 total |
| the same, `KA0S_KIT_CLIENT=forever` | 818 passed, 0 failed, 1 skipped, 819 total |
| `lua tests/perf.lua` | 19 budget checks, 0 over |
| complexity suite (vendored runner) | 0 warnings, 1945 functions, max CCN 15 |
| `python3 -m pytest -q tools/seeds` | 21 passed |
| line endings | 0 of 1151 tracked files off the pin |
