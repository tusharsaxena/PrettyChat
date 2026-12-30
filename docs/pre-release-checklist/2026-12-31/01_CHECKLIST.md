# PrettyChat: release checklist, 2026-12-31 (check, standard v2.153.1)

Last release: 2.2.0-release (2026-12-26), 22 commits since (merges left out). HEAD cd9f65c on
feat/2026-12-30-pre-release.

The standard was read from the WowAddonStandards checkout: clean, HEAD 2a41941 = `git ls-remote origin master`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty (record left out); after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0 |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:49 v1.150.0 = newest remote tag v1.150.0; the payload test passes in B4's gate |
| releasing-§2.B3 | Standard reference current | pass | three places present; both quirks stamps v2.153.1 = the current standard |
| releasing-§2.B4 | Four-suite battery | block | Commit gate at HEAD, green: `ka0s-bounded lua tests/run.lua` 788 passed, 0 failed, 1 skipped, the same with `KA0S_KIT_CLIENT=forever`, and both again with `--jobs auto`; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 77 files; `python3 -m pytest -q tools/seeds` 21 passed. Battery: `holds --step tests --version 2.3.0` prints "there is no release battery for 2.3.0". Its trial was green on all four suites. It waits for the five blocking debug questions under B18 |
| releasing-§2.B5 | Interface numbers current | pass | PrettyChat.toc:1 `120107, 16001`, the shape the roster asks for; Retail 120107 passed in as `retail=120107` by the chain (no owner confirmation is in the attempt file); Forever 16001 = clients-§1; README badges match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, both stamped v2.153.1 |
| releasing-§2.B7 | Dual-client load check | block | docs/smoke-tests.md:1722 (REL-LOAD-1) `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`: both before the tag's date, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | block | 3 of 5 new or changed checks have no pass: SLASH-3, PANEL-35, TEST-17 (below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list` for `bug` with `severity:critical` and `severity:high` on tusharsaxena/PrettyChat: both empty |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | `schema.changed` is false; no migration or database file changed since the tag |
| releasing-§2.B11 | Changed hot paths have a capture | n/a | performance-§12 exemption held (docs/ARCHITECTURE.md:358, docs/performance.md:3); no `OnUpdate`, event or tooltip marker on any changed line |
| releasing-§2.B12 | Version named everywhere | owed | after the bump; TOC and README top row say 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | block | two findings (below): stale comments held by PC-104, and two tags missing from docs/debug.md |
| releasing-§2.B14 | CurseForge page matches the repo | owed | after the bump (`/dev-copilot:wow-update-curseforge-project apply`); docs/curseforge.json is at HEAD, project 919766 |
| releasing-§2.B15 | Test and sim re-look | block | no 2.3.0 battery, so no `ANALYSIS.md` to record it. The re-look itself is done and current: docs/test-sim/2026-12-30/03_FIX_LIST.md, no P1 row, and `holds --step sim` prints `holds` |
| releasing-§2.B16 | README passes wow-readme check | block | one open finding, `README:Tool window scale`: README.md:61 never mentions the new setting (settings/SchemaWindow.lua:47). Every rule about the page's shape passes (below) |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-30 (standard v2.153.1): High 0, Medium 0 |
| releasing-§2.B18 | The log can explain a bug | block | docs/debug-coverage/2026-12-30 still holds (`holds --step debug`); five blocking rows open: DC-1 to DC-5 (below) |
| releasing-§2.W1 | Older smoke debt | warn | 9 checks (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs: medium 0, low 0. Enhancements 2: #24 Check GlobalStrings.lua against the live clients, and automate the check and refresh; #19 Strings list: mark disabled and changed strings in the entry text |
| releasing-§2.W3 | Screenshots older than the look | warn | screenshots last changed 2026-12-27. Since then 03e7404 changed the sample colors that the `01-test-all` capture shows (ERR_ZONE_EXPLORED_XP's zone name is green there), and ba052b9 added a row to the Window tab, which no capture shows. Showcase: captured at 147a538 (2026-12-13), 20 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` is false: 35 player files changed |
| releasing-§2.W5 | Seed lists against the current build | pass | `globalstrings.py status`: Retail CURRENT 12.1.7.71586, Forever CURRENT 1.60.1.71619 |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 3: PC-104 (stale comments), PC-116 (two weak test steps), PC-117 (first-run picker built in the login frame) |
| releasing-§2.W7 | Small gaps in the debug output | warn | 5 missing, 0 noisy: DC-6 to DC-10 (below). 72 lines in a normal session, 0 in a steady state, 59 in the report |

## B7 and B8: smoke rows (docs/smoke-tests.md)

| Check | Line | State | Why it counts |
|---|---|---|---|
| REL-LOAD-1 | 1718 | cleared, but dated 2026-12-25 | B7 asks for a load on each client on or after the tag's date |
| SLASH-3 | 129 | blank (`pending`) | its opening line changed since the tag: 212 rows, 222 lines |
| PANEL-35 | 422 | blank | new since the tag |
| TEST-17 | 716 | blank | new since the tag |

Also new since the tag, and passed: PANEL-33 (:408), PANEL-34 (:417).

## B11: changed files

The addon's own: defaults/Profile.lua (one default), modules/Override.lua (the sample's list of plain-text slots),
settings/SchemaWindow.lua (one row). None has a hot handler. The vendored files changed since the tag add no `OnUpdate`,
event or tooltip handler; their only new scripts are hover handlers on chart cells, and this addon draws no chart. `GlobalStrings/`
is neither loaded nor shipped.

## B13: report-only sync-docs analysis

| Finding | Where | Clears it |
|---|---|---|
| A comment says there is no `tests/perf.lua`; there is one | modules/Override.lua:48-49 | question PC-104 |
| A comment says five stanzas remain; four do | .luacheckrc:46 | question PC-104 |
| A comment cites core/PrettyChat.lua:75 for the slash registration; it is at :84-85 | .luacheckrc:149 | question PC-104 |
| The table of log tags leaves out `Skin` (core/SkinSetup.lua:551) and `TIMING` (settings/Panel.lua:755, :942) | docs/debug.md:71-86 | `/dev-copilot:sync-docs` |

Nothing else found: no citation past the end of a file, no broken link, every page in the documentation map, no dead
export, the slash verbs, the reference-copy counts and the 788 cases agree. The eight document items of PC-104 are fixed (f7a5d9c).

## B16: README.md (130 lines)

| # | Sub-section | Words |
|---|---|---|
| | (lead) | 0 |
| 1 | Getting started | 88 |
| 2 | The Categories page | 266 |
| 3 | Test messages | 104 |
| 4 | The three switches | 112 |
| 5 | Skins | 140 |
| | (configuration line, README.md:63) | 29 |
| | **Total** | 739 |

Section order, title, badges (788/788, 12.1.7, 1.60.1), clients sentence, no table in Usage, no numbered list, no
placeholder, slash parity, Reporting a bug, credits and links: no finding.

## B17 and W6: the audit's rows

| Id | Grade | State |
|---|---|---|
| PC-104 | Low, MUST | open: the comments under B13 |
| PC-115 | Low, MUST | closed by 354013c, read at docs/ARCHITECTURE.md:279 |
| PC-116 | Low, MUST | open: tests/test_disabled.lua:296 |
| PC-117 | Low, MUST | open: core/PrettyChat.lua:287 |
| PC-118 | Info, observation | open, GitHub only |

## B18 and W7: the debug coverage rows

| Row | Blocks | Kind | Where |
|---|---|---|---|
| DC-1 | yes | unsafe | modules/Override.lua:484, core/PrettyChat.lua:177 |
| DC-2 | yes | unsafe | core/PrettyChat.lua:153, modules/Override.lua:492, settings/Schema.lua:396, :774, settings/Panel.lua:824, :942 |
| DC-3 | yes | missing | settings/Schema.lua:649, :896, modules/Override.lua:315, :373 |
| DC-4 | yes | missing | core/Database.lua:202, :186, :227 |
| DC-5 | yes | missing | core/PrettyChat.lua:79 |
| DC-6 | no | missing | core/PrettyChat.lua:142 |
| DC-7 | no | missing | modules/Diagnostics.lua:162 |
| DC-8 | no | missing | modules/Diagnostics.lua:299 |
| DC-9 | no | missing | core/SkinSetup.lua:378, :379, :421 |
| DC-10 | no | missing | docs/debug.md:101 |

## W1: older open checks (docs/smoke-tests.md)

- Install and slash: INSTALL-8 :111 (blank), SLASH-5 :144 (pending), SLASH-12 :182 (blank)
- Panel: PANEL-26 :343 (blank)
- Test output: TEST-1 :600, TEST-3 :612, TEST-7 :630, FOREVER-9 :1513 (pending)
- Skins: SKIN-22 :1363 (not run)

## Commits since 2.2.0-release

See 03_VERSION.md.
