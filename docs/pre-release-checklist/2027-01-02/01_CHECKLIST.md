# PrettyChat: release checklist, 2027-01-02

Last release: 2.2.0-release (2026-12-26), 78 commits since, merges included. HEAD 96c5acf9 on feat/2026-12-30-pre-release. Moment: check. Standard v2.154.0.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:49 v1.152.0 = newest remote tag v1.152.0; the payload test passed in the gate at a1289d6 |
| releasing-§2.B3 | Standard reference current | pass | three places present; both quirks stamps v2.154.0 = the current standard |
| releasing-§2.B4 | Four-suite battery | pass | The gate at HEAD 96c5acf9, in a clone of that commit: Total: 0 warnings / 0 errors in 77 files; Retail 820 passed, 0 failed, 1 skipped, 821 total (4 shards); Forever 820 passed, 0 failed, 1 skipped, 821 total (4 shards). The battery, docs/automated-tests/20270101-022644 for 2.3.0, still covers the tree (`holds --step tests` prints `holds`): only documents changed since |
| releasing-§2.B5 | Interface numbers current | pass | PrettyChat.toc `120107, 16001`, the shape the roster asks for; Retail 120107 passed in as `retail=120107` by the chain (no owner confirmation is in the attempt file); Forever 16001 = clients-§1; README badges match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, both stamped v2.154.0 |
| releasing-§2.B7 | Dual-client load check | pass | docs/smoke-tests.md:1803 (REL-LOAD-1) `Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)`, after the tag's date, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | pass | `smoke.blocking` is empty: all 16 new or changed checks are cleared, 13 of them by the owner's word of 2027-01-01 (06de589) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list` for `bug` with `severity:critical` and `severity:high` on tusharsaxena/PrettyChat: both empty |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | the helper could not tell, so the diff was read: `Database.SCHEMA_VERSION` is 3 at the tag and at HEAD (core/Database.lua:35) and no step was added. core/Database.lua changed only its log lines; the new `window.toolScale` is an added default |
| releasing-§2.B11 | Changed hot paths have a capture | n/a | performance-§12 exemption held (docs/ARCHITECTURE.md:358); no `OnUpdate`, combat event or tooltip-fill marker on any changed line of a file that PrettyChat runs in play (below) |
| releasing-§2.B12 | Version named everywhere | owed | after the bump; TOC and README top row say 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | pass | The sync-docs analysis was run over the whole addon again on 2027-01-02. What it found wrong in the live docs is fixed in the commits named below the table. Stale code comments: ruled by the owner 2027-01-02: leave (LibKa0s#193) |
| releasing-§2.B14 | CurseForge page matches the repo | owed | after the bump (`/dev-copilot:wow-update-curseforge-project apply`); docs/curseforge.json is at HEAD, project 919766 |
| releasing-§2.B15 | Test and sim re-look | pass | the battery's ANALYSIS.md, `## Preview and simulation data`: Not applicable, with its evidence, asked 2027-01-01; docs/test-sim/2026-12-31-3/03_FIX_LIST.md has no row; `holds --step sim` prints `holds` |
| releasing-§2.B16 | README passes wow-readme check | pass | No finding. README.md has not changed since the last record. 130 lines, Usage 777 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31-2 (standard v2.154.0): one Medium, PC-120, closed by b7c3297 and read at core/PrettyChat.lua:267 |
| releasing-§2.B18 | The log can explain a bug | pass | docs/debug-coverage/2026-12-31-3/03_FIX_LIST.md: nothing to fix; `holds --step debug` prints `holds` |
| releasing-§2.W1 | Older smoke debt | warn | 11 checks (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs: medium 0, low 0. Enhancements 2: #24 Check GlobalStrings.lua against the live clients, and automate the check and refresh; #19 Strings list: mark disabled and changed strings in the entry text |
| releasing-§2.W3 | Screenshots older than the look | warn | screenshots last changed 2026-12-27 (b193c14). Since then eec0e75 renamed the Misc tab, which the `03-editor` slide shows as *Misc*, and 03e7404 changed sample colors that the `01-test-all` capture shows. The same slide says the Preview updates as you type; the owner ruled *not now* on that text (2026-12-31). Showcase: captured at 147a538 (2026-12-13), 33 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` is false: 44 player files changed |
| releasing-§2.W5 | Seed lists against the current build | pass | `globalstrings.py status`: Retail CURRENT 12.1.7.71586, Forever CURRENT 1.60.1.71619 |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | none: PC-119, the audit's one Low, is closed by 0fa5267 and read at README.md:48 |
| releasing-§2.W7 | Small gaps in the debug output | pass | none open. 87 lines in a normal session, 0 in a steady state, 69 in the report |

## What changed since the last record (2027-01-01, at a1289d60)

Only documents. Every row but B1, B4, B13 and B16 is carried, and the facts behind them were read again for this record.

- 96c5acf Docs: last sync before 2.3.0 (what the New box does on a refusal, where the Test report goes, /pc get pipes, resets, OnEnable order, stale counts)

## The last docs sync

- 96c5acf Docs: last sync before 2.3.0 (what the New box does on a refusal, where the Test report goes, /pc get pipes, resets, OnEnable order, stale counts)

Left by the owner until after 2.3.0, LibKa0s#193: `settings/Schema.lua:60`, `:113` and `:668`, `settings/Slash.lua:11` and `:145`, `settings/Panel.lua:126`, `modules/Override.lua:292`, `settings/SchemaSkin.lua:27-28`, `locales/enUS.lua:35`

# The lists of the last record, carried

Where these name a count, a line or a HEAD, they speak of a1289d60.

## B7 and B8: smoke rows (docs/smoke-tests.md)

Cleared by the owner's word, 2027-01-01 (06de589): REL-LOAD-1 :1799 (B7), SLASH-3 :129, PANEL-35 :423, PANEL-38 :428, PANEL-39 :435,
PANEL-40 :446, STATE-9 :542, TEST-17 :751, TEST-18 :759, DIAG-35 :1050, DIAG-36 :1057, DIAG-37 :1061, DIAG-38 :1066, SKIN-36 :1535.

Cleared before: PANEL-33 :409, PANEL-34 :418, OVR-12 :621.

## B11: changed files

The addon's own: core/Database.lua, core/PrettyChat.lua, core/SkinSetup.lua, defaults/Profile.lua, locales/enUS.lua,
modules/Diagnostics.lua, modules/Override.lua, settings/Panel.lua, settings/Schema.lua, settings/SchemaWindow.lua. No changed line adds
a script, an event or a timer. The vendored files add hover handlers on chart cells, tooltip fills for the library's shared
tooltip block and handlers inside its save box. This addon uses none of the three. `GlobalStrings/` is neither loaded nor shipped.

## B13: report-only sync-docs analysis

Checked with no finding: every path, line suffix and relative link named in the live docs, comments and config; the documentation
map against docs/; the slash verbs in both directions; the settings, message and case counts; the vendored versions docs/debug.md
names; the performance sweep, whose 47 lines match its command's output today; and functions with no caller (the four
without one are entry points, a stand-down the latch calls by name, and a probe `tests/perf.lua` uses).

One item sync-docs may not edit, because the page is generated: docs/automated-tests/RESULTS.md:89 links a `perf.json` the run did not
write. The cause is LibKa0s's runner, tests/_kit/run-automated-tests.sh:1151.

## B16: README.md (130 lines)

| # | Sub-section | Words |
|---|---|---|
| | (lead) | 0 |
| 1 | Getting started | 88 |
| 2 | The Categories page | 275 |
| 3 | Test messages | 104 |
| 4 | The three switches | 112 |
| 5 | Skins | 169 |
| | (configuration line, README.md:63) | 29 |
| | **Total** | 777 |

Section order, title, badges (820/820, 12.1.7, 1.60.1), clients sentence, no table in Usage, no numbered list, no
placeholder, slash parity, Reporting a bug, credits and links: no finding.

## B17 and W6: the audit's rows

| Id | Grade | State |
|---|---|---|
| PC-120 | Medium, MUST | closed by b7c3297, read at core/PrettyChat.lua:267 (the login's ask returns while the addon is off) |
| PC-119 | Low, MUST | closed by 0fa5267, read at README.md:48 (press Enter or click Okay to store, then the Preview shows it) |
| PC-118 | Info, observation | open, GitHub only |

## W1: older open checks (docs/smoke-tests.md)

- Install and slash: INSTALL-8 :111 (blank), SLASH-5 :144 (pending), SLASH-9 :164, SLASH-11 :177 and SLASH-12 :182 (blank)
- Panel: PANEL-26 :344 (blank)
- Test output: TEST-1 :635, TEST-3 :647, TEST-7 :665, FOREVER-9 :1584 (pending)
- Skins: SKIN-22 :1425 (not run)

SLASH-9 and SLASH-11 had passes at 2.2.0. The passes came off when the New box gained a Save button, and that button has since been
removed (docs/smoke-tests.md:1787). Their steps now read exactly as they did when they passed.

## Commits since 2.2.0-release

See 03_VERSION.md.
