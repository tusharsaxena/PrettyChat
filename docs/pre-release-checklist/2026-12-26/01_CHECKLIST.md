# PrettyChat: pre-release checklist, 2026-12-26

Standard v2.142.0 (sibling WowAddonStandards checkout, clean, HEAD 10ff37b = origin/master). Run as
`/dev-copilot:bump-version` Step 0b: B4, B12 and B15 are owed to later steps of the bump.

Last release: 2.1.0-release (2026-12-17), 47 commits since. HEAD 5eec0c0 on master.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | on master (default); porcelain empty (record left out); `git fetch` ok, 0 ahead / 0 behind origin/master |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:49 v1.142.0 = newest remote tag v1.142.0 |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC X-Standard, README badge, CLAUDE.md); quirks stamps v2.142.0 = current (`standard.stamps_current: true`, restamped in 2837a63) |
| releasing-§2.B4 | Four-suite battery | owed — Step 2 | bump-version's battery decides both halves; commit gate not run here |
| releasing-§2.B5 | Interface numbers current | pass | PrettyChat.toc `120107, 16001`, shape matches roster `Retail · Forever`; Retail 120107 confirmed by the owner (`interface=120107`, 00_PLAN.md of the 2026-12-26 release); Forever 16001 = clients-§1; badges 12.1.7 / 1.60.1 match (`badges_match: true`) |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md both expected, both present, both stamped v2.142.0 |
| releasing-§2.B7 | Dual-client load check | pass | docs/smoke-tests.md:1688 REL-LOAD-1 `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, both on or after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since the tag | pass | 10 checks new since 2.1.0-release, all cleared; `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/PrettyChat --state open --label bug --label severity:critical` and `severity:high`: both empty |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | `schema.changed: false`, no migration or database file changed since the tag |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | performance-§12 no-combat-path exemption held (docs/performance.md:3); the only new OnUpdate is the debug-gated long-frame watch |
| releasing-§2.B12 | Version named everywhere | owed — Step 4 | TOC and README top row both 2.1.0 until the bump |
| releasing-§2.B13 | No doc drift outside the README | pass | report-only analysis below: no finding |
| releasing-§2.B14 | CurseForge page matches the repo | owed — after the bump (/dev-copilot:wow-update-curseforge-project apply) | published (TOC X-Curse-Project-ID 919766); docs/curseforge.json present at HEAD; evaluated once the bump commit is on master and pushed |
| releasing-§2.B15 | Test and sim re-look | owed — Step 1b | asked and recorded by bump-version Step 1b |
| releasing-§2.B16 | README passes wow-readme check | pass | README.md 129 lines, no finding; Usage outline below |
| releasing-§2.W1 | Older smoke debt | warn | 10 checks (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs medium/low: 0; enhancements 2: #24 Check GlobalStrings.lua against the live clients, #19 Strings list: mark disabled and changed strings |
| releasing-§2.W3 | Screenshots older than the look | pass | media/screenshots last 2026-12-13; commits since change report filling, caching and timers (352b8c6, 3a14dd5, b139da8), not what the shots show |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players: false` |

## B8: checks new since 2.1.0-release (all cleared)

PANEL-31 :390, PANEL-32 :400, TEST-13 :665, TEST-14 :675, TEST-15 :684, TEST-16 :690, DIAG-34 :972,
RV-137 :1134, RV-138 :1143, REL-LOAD-1 :1684 (docs/smoke-tests.md; why: new since tag).

## W1: older open checks (docs/smoke-tests.md)

- Install and slash: INSTALL-8 :111 (blank), SLASH-3 :129 (pending), SLASH-5 :143 (pending), SLASH-12 :181 (blank)
- Panel: PANEL-26 :342 (blank)
- Test output: TEST-1 :580, TEST-3 :592, TEST-7 :610 (pending), FOREVER-9 :1485 (pending)
- Skins: SKIN-22 :1335 (not run, re-opened by R3-FRIZ)

## B11 note

Changed Lua since the tag: core/DebugLogSetup.lua (long-frame watch, set only while logging is on:
libs/LibKa0s/DebugLogTiming.lua:201-216), modules/Override.lua (+4, template overwrite at apply time),
settings/Panel.lua, settings/OptionsSetup.lua, settings/Schema.lua (settings and report stepping). No
combat path; the exemption governs. No perf bundle exists (exempt).

## B13: report-only sync-docs analysis

- Docs last synced by SD-FIN-10 (66d56ba, 2026-12-25); since then README.md changed (5904be0, 9e3d3ec), which is B16's; 2837a63 restamped the quirks catalogs; 21aae8a added the docs/test-sim/2026-12-26/ bundle.
- Count claims: README Tests badge 780/780 = docs/test-cases.md Totals 780.
- Command parity: docs/slash-dispatch.md covers every NS.COMMANDS verb (settings/Slash.lua:46).
- Comment and doc path citations: unresolved path tokens name files in LibKa0s (core/DebugLog.lua, core/Compat.lua), the standard, the game's GlobalStrings, or retired docs and files named as retired (docs/ARCHITECTURE.md:302-309, :351, :429). No in-repo citation past end of file.

## B16: wow-readme check (README.md, 129 lines)

| Rule | Result | Findings |
|---|---|---|
| Section order | pass | |
| No logo | pass | |
| H1 (item 1) | pass | `# Pretty Chat (Retail and Forever)` |
| Badge row, keep-in-sync (item 2, #59) | pass | Midnight 12.1.7, Forever 1.60.1, CF 919766, Tests 780/780 |
| Description and clients sentence (item 3) | pass | README.md:17 |
| Usage (item 5, #148) | pass | outline below |
| How it works (item 6) | pass | README.md:65 `## How the rewriting works` |
| FAQ, Troubleshooting (items 7, 8) | pass | report row present |
| Reporting a bug (item 9) | pass | |
| Issues (item 10) | pass | |
| Version History (item 11) | pass | top row 2.1.0 = TOC |
| Credits (item 12), no inventory (#58) | pass | Open Iconic only |
| Screenshots (item 4) | pass | 4 images |
| No numbered lists, no placeholders | pass | |
| Slash parity (slash-commands-§4) | pass | every NS.COMMANDS verb named |
| Links resolve | pass | #reporting-a-bug (3) |
| De-AI (check mode) | pass | nothing plainly generated |

Usage outline:

| # | Sub-section | Words |
|---|---|---|
| — | (lead) | 0 |
| 1 | Getting started | 88 |
| 2 | The Categories page | 257 |
| 3 | Test messages | 104 |
| 4 | The three switches | 112 |
| 5 | Skins | 140 |
| — | (configuration line, README.md:63) | 29 |
| | **Total** (target about 1250, cap 1500) | 730 |

## Commits since 2.1.0-release

See 03_VERSION.md.
