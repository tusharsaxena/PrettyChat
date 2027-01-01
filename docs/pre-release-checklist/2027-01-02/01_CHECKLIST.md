# PrettyChat: release checklist, 2027-01-02

HEAD 6666f0eb on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show b7f550a5^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both 6666f0eb after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: CLAUDE.md:49 v1.152.0 = newest remote tag v1.152.0; the payload test passed in the gate at a1289d6 |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: three places present; both quirks stamps v2.154.0 = the current standard |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (b7f550a5, the same tree as HEAD): Total: 0 warnings / 0 errors in 77 files; 820 passed, 0 failed, 1 skipped, 821 total (4 shards); 820 passed, 0 failed, 1 skipped, 821 total (4 shards). The battery docs/automated-tests/20270101-022644 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface numbers current | pass | carried from the ready record of 2027-01-02: PrettyChat.toc `120107, 16001`, the shape the roster asks for; Retail 120107 passed in as `retail=120107` by the chain (no owner confirmation is in the attempt file); Forever 16001 = clients-§1; README badges match |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: docs/midnight-quirks.md and docs/forever-quirks.md present, both stamped v2.154.0 |
| releasing-§2.B7 | Dual-client load check | pass | carried from the ready record of 2027-01-02: docs/smoke-tests.md:1803 (REL-LOAD-1) `Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)`, after the tag's date, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | pass | carried from the ready record of 2027-01-02: `smoke.blocking` is empty: all 16 new or changed checks are cleared, 13 of them by the owner's word of 2027-01-01 (06de589) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/PrettyChat --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Schema change has an upgrade test | n/a | carried from the ready record of 2027-01-02: the helper could not tell, so the diff was read: `Database.SCHEMA_VERSION` is 3 at the tag and at HEAD (core/Database.lua:35) and no step was added. core/Database.lua changed only its log lines; the new `window.toolScale` is an added default |
| releasing-§2.B11 | Changed hot paths have a capture | n/a | carried from the ready record of 2027-01-02: performance-§12 exemption held (docs/ARCHITECTURE.md:358); no `OnUpdate`, combat event or tooltip-fill marker on any changed line of a file that PrettyChat runs in play (below) |
| releasing-§2.B12 | Version named everywhere | pass | `PrettyChat.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/Namespace.lua:8` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 5 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches the repo | pass | The live project, read on authors.curseforge.com after the last save, against master at 6666f0eb: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim re-look | pass | carried from the ready record of 2027-01-02: the battery's ANALYSIS.md, `## Preview and simulation data`: Not applicable, with its evidence, asked 2027-01-01; docs/test-sim/2026-12-31-3/03_FIX_LIST.md has no row; `holds --step sim` prints `holds` |
| releasing-§2.B16 | README passes wow-readme check | pass | carried from the ready record of 2027-01-02: No finding. README.md has not changed since the last record. 130 lines, Usage 777 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | carried from the ready record of 2027-01-02: docs/audits/2026-12-31-2 (standard v2.154.0): one Medium, PC-120, closed by b7c3297 and read at core/PrettyChat.lua:267 |
| releasing-§2.B18 | The log can explain a bug | pass | carried from the ready record of 2027-01-02: docs/debug-coverage/2026-12-31-3/03_FIX_LIST.md: nothing to fix; `holds --step debug` prints `holds` |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 11 checks (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | carried from the ready record of 2027-01-02: bugs: medium 0, low 0. Enhancements 2: #24 Check GlobalStrings.lua against the live clients, and automate the check and refresh; #19 Strings list: mark disabled and changed strings in the entry text |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: screenshots last changed 2026-12-27 (b193c14). Since then eec0e75 renamed the Misc tab, which the `03-editor` slide shows as *Misc*, and 03e7404 changed sample colors that the `01-test-all` capture shows. The same slide says the Preview updates as you type; the owner ruled *not now* on that text (2026-12-31). Showcase: captured at 147a538 (2026-12-13), 33 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: `pkgmeta.nothing_for_players` is false: 44 player files changed |
| releasing-§2.W5 | Seed lists against the current build | pass | carried from the ready record of 2027-01-02: `globalstrings.py status`: Retail CURRENT 12.1.7.71586, Forever CURRENT 1.60.1.71619 |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | carried from the ready record of 2027-01-02: none: PC-119, the audit's one Low, is closed by 0fa5267 and read at README.md:48 |
| releasing-§2.W7 | Small gaps in the debug output | pass | carried from the ready record of 2027-01-02: none open. 87 lines in a normal session, 0 in a steady state, 69 in the report |

## B13: the files changed since the ready record

- `PrettyChat.toc`
- `README.md`
- `core/Namespace.lua`
- `tests/test_envsetup.lua`
- `tests/wow_mock.lua`
