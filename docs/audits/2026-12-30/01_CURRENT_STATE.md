# 01: Current state (Ka0s Pretty Chat)

**Run date:** 2026-12-30
**Audited against:** Ka0s WoW Addon Standard **v2.153.1**
**Standard source:** sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`.
It passed the currency checks: `git status --porcelain` printed nothing, and `HEAD` equals
`git ls-remote origin refs/heads/master`. No network copy was fetched, so there was nothing to
`diff -rq` against. The playbook is `AUDIT.md` at the same SHA.
**Repo kind:** **Addon.** `dev-copilot-profile` printed `profile=wow kind=addon`, and
`standards/ADDONS.md:34` lists it: Clients `Retail · Forever`, launcher entries `Enabled`, skin preview
`console`, Sim `none`. The full addon rule set applies.
**Tree audited:** branch `feat/2026-12-30-pre-release`, HEAD `eb6d8ed697299b080cf6318ae191e52d671b0ccd`
("Re-vendor LibKa0s v1.150.0"), clean.
**ID prefix:** `PC-`. The previous audit is `docs/audits/2026-12-08/` (v2.127.0), which ended at `PC-114`,
so new IDs start at `PC-115`. That bundle is frozen and was not edited.

## Layout and TOC

- 105 tracked authored `.lua` files by the census denominator. 28 are `GlobalStrings/`, loaded by nothing;
  the other 77 are the files `luacheck` lints. The TOC loads 26.
- Over the 1500-line cap: only `GlobalStrings/GlobalStrings.lua` (24,736), generated and `exempt` in the
  hub. In the 1000-1500 band: `settings/Panel.lua` (1158) and `tests/test_panel_categories.lua` (1135).
- `## Interface: 120107, 16001`, `## X-Curse-Project-ID: 919766`, `X-Standard` present, one SavedVariables
  global (`PrettyChatDB`; no `PrettyChatPerfDB`, as the exemption requires). Load-bearing TOC positions
  carry their annotation.
- The icon texture is an uncompressed 128x128 32-bit TGA. `media/` holds only `logos/` and `screenshots/`,
  so there is no private copy of art `libs/LibKa0s/media/` ships.

## Libraries

- Root `CLAUDE.md:49` declares LibKa0s v1.150.0, with 14 icons and `LibKa0s forever: no.` under it.
- Against the v1.150.0 tag, the ship folder differs only by the pruned Forever files, undeclared icons
  and an undeclared sound pack. `tests/_kit/` is identical (kit revision 84).
- Twelve majors are looked up: Core, Env, Media, DebugLog, Slash, Options, Launcher, Lifecycle, Schema,
  Skin, Widgets, Stepper. Each has a setup file, and those whose members are called unguarded have a stub.
- The debug console, options toolkit, dispatcher and test harness are the library's. No own copy exists.
  The performance harness is absent under the ratified `performance-§12` row.

## Disabled state

- One latch, two holds (`core/LifecycleSetup.lua`), and one teardown (`PrettyChat.StandDown`,
  `modules/Override.lua:332`).
- One event registration site (`modules/Override.lua:252`), undone at `:248`. Cancelable timers are
  canceled. No hook, no `OnUpdate`, no ticker, no message.
- The addon-owned suite `tests/test_disabled.lua` covers steps 1 to 10. Steps 5 and 8 are weaker than the
  text (PC-116).

## Slash, launcher, skins

- Every reserved verb answers while disabled. `test` and `skin` refuse on one line. `diagnostics` and
  `debug diagnostics` both write the report.
- Left click opens the panel and right click the options menu, in either state.
- The skin picker shows on first run, from `OnEnable` (PC-117). Its eye previews on the console.
- `window.toolScale`, added since the last audit, has a default, a schema row, tests, a smoke row
  (`docs/smoke-tests.md:408`) and a panel doc row, and its default keeps today's look.

## Settings coverage, words and layout

The repo has `docs/settings-rework/2026-12-09` and no `docs/settings/`, `docs/settings-coverage/` or
`docs/settings-review/` bundle. `options-ui-§25` to `§35` commence per addon at the first such bundle, so an
uncovered element is an item for the next `/dev-copilot:wow-settings` run, not a finding here.
`docs/settings-panel.md` has no `## Fixed by design` section for the same reason.

## Documentation

- Every Tier 1 document is present. Both quirks files carry their own catalog at v2.153.1, and each block
  is verbatim the standard's text.
- The hub is 431 lines. No mandated section that can spill is past its limit, so PC-105 closes.
- README: H1 `Pretty Chat (Retail and Forever)` form, two badge rows with the three linked badges, no
  bundled-library inventory, a Usage of 730 words in `###` sub-sections.

## Gates run today

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 77 files |
| `lua tests/run.lua --jobs auto`, Retail profile | 785 passed, 0 failed, 1 skipped, 786 total |
| the same, `KA0S_KIT_CLIENT=forever` | 785 passed, 0 failed, 1 skipped, 786 total |
| `lua tests/perf.lua` | 19 budget checks, 0 over |
| complexity suite (vendored runner) | 0 warnings, 1849 functions, max CCN 15 |
| `python3 -m pytest -q tools/seeds` | 21 passed |
| line endings | 0 of 1085 tracked files off the pin |
