# 01 — Current state (Ka0s Pretty Chat)

**Run date:** 2026-12-08
**Audited against:** Ka0s WoW Addon Standard **v2.127.0 (2026-12-07)**
**Standard source:** sibling checkout `../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`.
It passed all three currency checks. `git status --porcelain` printed nothing. `HEAD` equals
`git ls-remote origin refs/heads/master` (`969d90b…`). No network copy was fetched, so there was nothing
to `diff -rq` against. The playbook is `AUDIT.md` at that same SHA.
**Repo kind:** **Addon.** `dev-copilot-profile` printed `profile=wow`, `kind=addon`, and
`standards/ADDONS.md:34` lists the row `Ka0s Pretty Chat | ../../PrettyChat/ | … | Retail · Forever |
Enabled | console (…) | none`, so the full addon rule set applies.
**Tree audited:** branch `feat/2026-12-08-collection-sweep`, HEAD `11af0e6` ("CS-00: restamp the vendored
quirks catalog block(s) to standard v2.127.0"), clean.
**ID prefix:** `PC-` (stable). The newest prior audit is `docs/audits/2026-10-07/` (v2.76.1). It ended at
`PC-106`, so this run's new IDs start at `PC-107`. That bundle is frozen and was not edited.

## Layout

- Tracked authored Lua: `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | wc -l` gives **100**
  files. Of those, 28 are `GlobalStrings/` (the generated dump plus 27 chunks, none loaded), and the other 72 are exactly what `luacheck` lints.
- Skeleton: `core/` has 13 files, plus `defaults/`, `modules/`, `settings/`, `locales/`, `tests/` and
  `tools/`. `GlobalStrings/` sits at the root under a ratified `layout-§2` row. The authored generators
  are `tools/split_globalstrings.py` and `tools/seeds/globalstrings.py`, both in `tools/` and both
  `.pkgmeta`-ignored (`layout-§1`, compliant).
- Over-cap census (`docs/ARCHITECTURE.md:455` `### Files over the 1500-line cap`, nested under
  `## Documented deviations`). Its one row is `GlobalStrings/GlobalStrings.lua` (24,736), marked `exempt`.
  `tests/run.lua:61` hands the same exemption to the gate as `Kit.layoutCap = { exempt = { "GlobalStrings/" } }`.
  Nothing authored is over 1500. `tests/test_override.lua` has entered the 1000–1500 on-notice band at
  1003 lines (see `03_EVIDENCE.md` E14). The hub's band note is dated 2026-10-31, so it is not false.
- No `Bindings.xml`.

## TOC (`PrettyChat.toc`)

- `## Interface: 120105, 16001`, with no load-gating line. That is the dual-client shape for
  `Retail · Forever` (`toc-file-§3`, `clients`).
- `## Title:` is `Ka0s` followed by a rainbow-escaped "Pretty Chat". It has a ratified `toc-file-§1` row.
- `## IconTexture: Interface\AddOns\PrettyChat\media\logos\prettychat.logo.128.tga`. The header bytes
  read type 2 (uncompressed), 128×128, 32 bpp, which is compliant.
- `## X-Standard:` is present. `## X-Curse-Project-ID: 919766` is present.
  `## OptionalDeps:` includes `EllesmereUI` (`skinning-§5`).
- Libraries come first and `libs\LibKa0s\LibKa0s.xml` is listed once, after Ace3 and the broker pair.
  Every load-bearing line carries its note. The comment-path gate `test_toc_paths` is wired
  (`tests/run.lua:118`) and green.

## Libraries and the shared subsystems

- Vendored: LibStub, CallbackHandler, AceAddon, AceDB, AceConsole, AceGUI, AceConfig, AceDBOptions,
  LibDataBroker-1.1, LibDBIcon-1.0, and **LibKa0s v1.124.1**. The provenance line is
  `CLAUDE.md:47`. The `LibKa0s icons:` line is at `:48`. There is no `LibKa0s sounds:` line, which means none.
- `diff -r` against the LibKa0s sibling's tag `v1.124.1`:
  - The ship folder: the only difference is `Only in …/LibKa0s/media/sounds: callout`, which is the
    undeclared sound pack, plus `Only in <LibKa0sRepo>/…/media/icons` lines for undeclared icons.
  - The testkit (`tests/_kit`, kit revision 68): empty.
  - Verdict: no drift, and no partial vendoring.
- Adopted majors, cited at their setup files:
  - Core: `core/CoreSetup.lua`
  - Env: `core/EnvSetup.lua`
  - Media: `core/MediaSetup.lua:108`, `RegisterLSM(addonName)`
  - DebugLog: `core/DebugLogSetup.lua`; the descriptor carries `addonName` at `:212`
  - Slash: `settings/Slash.lua`
  - Options: `settings/OptionsSetup.lua`
  - Launcher: `core/LauncherSetup.lua`; the label at `:148` is `"Ka0s Pretty Chat"`
  - Lifecycle: `core/LifecycleSetup.lua`
  - Schema: `settings/Schema.lua`
  - Skin: `core/SkinSetup.lua:528`, `RegisterOwner(addonName, …)`
- Each setup file carries a library-absent stub. `tests/test_surface_parity.lua` is green.
- The rest of the LibKa0s majors are not consumed. Adopting them is not required
  (`library-stack-§7`). The declines are collated in one place, `docs/ARCHITECTURE.md` →
  `## External dependencies` (`:506`).

## Patterns, events and the stand-down

- One latch, `NS.Lifecycle` (LibKa0s-Lifecycle-1.0, `core/LifecycleSetup.lua:126`), with the holds
  `disabled` and `perf` (`:124`).
- The only event registration the addon owns is the lazy boundary watcher `PrettyChatCombatWatcher`
  (`modules/Override.lua:238-251`). It registers `PLAYER_REGEN_DISABLED`/`_ENABLED` through
  `NS.Util.SafeRegisterEvents`. It is wanted only while not stood down and while the visibility mode is
  combat-scoped. `UnregisterAllEvents` (`:247`) takes it down. This is `events-frames-taint-§1`'s
  boundary-watcher carve-out: no AceEvent is embedded.
- AceDB profile callbacks (`core/PrettyChat.lua:69-73`) stay registered. `slash-commands-§7` requires
  that: they re-evaluate the enable path.
- Timers:
  - Two `C_Timer.After(0, …)` settings-page layout passes, at `settings/Panel.lua:634` and
    `settings/Profiles.lua:161`.
  - The skin-notice combat retry `C_Timer.After(NOTICE_RETRY, …)` at `core/SkinSetup.lua:405`. This is
    the measured case named in `slash-commands-§7` v2.127.0 → **PC-107**.
- `tests/test_disabled.lua` (529 lines) is listed in `tests/run.lua:160`. Steps 1–6, 8, 9 and 10 are
  covered. Step 7 is partly covered → **PC-111**.

## Settings

- The General page has the tabs `Master controls` and the library's `Skin` tab. The Master controls
  block is composed. The addon is frameless: `SetMovable` appears in no code. The `[Test]` lead button
  carries a register row that is now stale → **PC-110**.
- The Categories page has one tab per category, each holding a `TreeGroup`. Both choices have ratified
  `options-ui-§6` and `options-ui-§13` rows. Profiles is AceDBOptions.
- The minimap row path is `global.minimap.shown` (`settings/Schema.lua:266`), which inverts onto
  `minimap.hide`.
- `settings/Panel.lua:612-614` hooks `ctx.scroll.frame` (a pooled AceGUI ScrollFrame) → **PC-112**.

## Slash

- `NS.COMMANDS` has 15 rows (`settings/Slash.lua:47-90`): help, config, skin, version, list, get, set,
  reset, resetall, profile, test, debug, diagnostics, enable, disable.
- `liveVerbs` is `lib.LIVE_VERBS` plus `profile` (`:293-295`).
- `diagnostics` is one row (`:82`), and the `debug diagnostics` form exists (`:548`). There is no alias.

## Debug and diagnostics

- The DebugLog descriptor passes `addonName`. The stub answers `RunDiagnostics`, `Report` and `Serialize`
  (`core/DebugLogSetup.lua:147`, `:163`, `:176`).
- `D:Report` is adopted for `/pc test` (`settings/Panel.lua:154`). There is no `DevTools_Dump`.

## Tests and lint

- `luacheck .`: **0 warnings / 0 errors in 72 files**. `exclude_files` is `Libs`, `libs`,
  `GlobalStrings`, `docs/audits`, `docs/reviews` and `tests/_kit/`. `tests/` is in scope, and there is no
  top-level `ignore`.
- `lua tests/run.lua`: **712 passed, 0 failed, 1 skipped, 713 total**. The same count holds under
  `KA0S_KIT_CLIENT=forever`. The one skip is the kit's diagnostics opt-out case.
- The README badge reads `712/712`. That matches `docs/test-cases.md` (713 listed, 1 skipped).
- Kit suites declared by the pair: `test_layout_cap`, `test_toc_paths`, `test_prose`, `test_eol`,
  `test_diagnostics_contract`, `test_lizard_sighted`, `test_skin_values`, `test_skin_switch` and
  `test_client_globals`.

## Performance and complexity

- No perf harness. There is a ratified `performance-§12` exemption. `docs/performance.md` is 42 lines.
  The sweep is in `docs/performance-sweep.md`: re-run today, it still returns 45 lines over 13 files, the
  same content, with line numbers drifted from the 2026-11-06 dated block.
- Sighted complexity (`run-automated-tests.sh --suite complexity --no-bundle`):
  - 0 warnings, max CCN 15, 1645 functions, 62,016 NLOC.
  - The newest bundle is `20261104-042351` (`f092704`, clean), 71 commits behind HEAD.
  - The watch list is empty.
  - No release has been cut since 1.7.0 (2026-10-09, before v2.87.0), so no preview re-look is owed.

## Packaging

- The `.pkgmeta` ignore list covers every unconditional entry and `tools`, `media/screenshots` and
  `.claude`.
- No dot-entry is unaccounted for: `.pytest_cache` is untracked and git-ignored. There is no false
  claim. Packaging is compliant.

## `.gitattributes`

- Pin `* text=auto eol=crlf` (`:26`). `*.sh`/`*.py` carve-outs at `:36-37`. 20 `binary` lines.
- The first 84 lines are byte-identical to `line-endings-§5`'s client-bound body, with no tail.
- Working-tree check (e): **0 of 818** tracked files disagree with the pin. The gate `tests/_kit/test_eol.lua`
  is wired.

## Root doc set

- `README.md` (102 lines):
  - The H1 is `# Pretty Chat`, which drops the brand as permitted, because the TOC Title and the
    launcher label carry it.
  - The five badges are canonical. The standard badge is bare, and the dual-client WoW badge reads
    `Midnight_12.1.5_and_Forever_1.60.1`.
  - The supported-clients sentence comes first.
  - There is no logo, no numbered list, no library inventory and no font text.
  - `/pc skin` is named in Usage.
  - `## Reporting a bug` is verbatim.
  - `## Credits` credits Open Iconic (Waybury, MIT, link), the only icon set shipped.
- `CLAUDE.md` is a stub. It has `## Standards compliance (read first)`, and the provenance and icons
  lines at `:47-48`.
- `DEPENDENCIES.md` (229 lines) names Lua 5.1, luacheck, ka0s-bounded, lizard, git, diffutils, Python 3,
  pytest and Pillow.

## `docs/`

- The trio is present, and all six Tier 1 docs are present.
- Tier 2 docs present: `slash-dispatch.md`, `midnight-quirks.md` and `forever-quirks.md` (both vendored
  blocks stamped v2.127.0 and identical to the standard's `client-quirks.md` / `forever-quirks.md`),
  plus `profiles.md` and `debug.md`.
- Tier 3 docs: `global-strings.md`, `validate-seeds.md` and `performance-sweep.md`.
- `## Documentation map` has its four tables. Every `.md` is registered, and no row dangles. The
  Conditional table omits three Tier 2 rows → **PC-109**.
- The hub is **522 lines** → **PC-105**. Each mandated section is under about 60 lines.
- The register (`:409-453`) has eight rows (table below). There is no `docs/pending/LEDGER.md` and no
  `[status]` title prefix.
- The re-vendor store has a bundle for all 78 vendored tags (two-listing check, E10).
- No retired docs exist. The `docs/superpowers/` store has no file newer than 2026-10-07.

## Recorded-deviation register: what was read

| Row | Rule | Status this run |
|---|---|---|
| `:428` | `performance-§12` | accepted; trigger not fired (owner ruled the notice retry not a combat path, 2026-11-06) |
| `:429` | `layout-§2` | accepted; `layout-§2` still mandates lowercase subfolders |
| `:430` | `toc-file-§1` | accepted |
| `:431` | `options-ui-§6` | accepted; `OptionsFlow.lua:39` still offers only `HALF` |
| `:432` | `options-ui-§13` | accepted; no vertical-secondary form is named |
| `:433` | `testing-§1` | accepted; the kit loader still writes through to `_G` (`tests/_kit/loader.lua:36`) |
| `:434` | `localization-§1` | accepted; only `locales/enUS.lua` |
| `:435` | `options-ui-§15` | **trigger fired**: `options-ui-§15` now names the composer's `leadButton` as the home of a one-shot act → **PC-110** |
