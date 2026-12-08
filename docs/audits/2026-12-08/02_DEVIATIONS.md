# 02 — Deviations (Ka0s Pretty Chat)

**Run date:** 2026-12-08
**Audited against:** Ka0s WoW Addon Standard **v2.127.0 (2026-12-07)**, read from a sibling checkout at
`969d90b`.
**ID prefix:** `PC-` (stable). The previous run was `docs/audits/2026-10-07/` (v2.76.1, frozen). It
ended at `PC-106`. New IDs start at `PC-107`. `PC-76`, `PC-104`, `PC-105` and `PC-106` carry forward.

Sections are cited as `filename-§N`, or by bare filename for a section file with no numbered
subsections. **Grade is impact, not rule strength** (`AUDIT.md` step 5). The **Level** column states the
rule's strength separately, so a Low that fails a MUST shows as both.

## Tally, and how it was counted

- **Headline (roots only): 12.**
  - By grade: **High 0 · Medium 1 · Low 8 · Info 3.**
  - By level: **MUST 7 · SHOULD 2 · observation 3.**
- **Total including `derived from` dependents: 12.** No dependents were filed.
  - Each root has its own fix and its own cause, so none hides under another.
  - The roll-ups follow the playbook's instruction: PC-104 is one doc sweep (five items), PC-109 one edit to the map,
    PC-113 one sync-docs pass.
  - By grade: **High 0 · Medium 1 · Low 8 · Info 3**.
  - MUST failures including dependents: **7.**
- **Recorded deviations (accepted, not counted): 7** ratified register rows whose triggers have not
  fired (table below). The eighth row (`options-ui-§15`) has a fired trigger and is filed as PC-110.

**One finding is reachable by a player: PC-107.**
- What it is: the skin-notice combat retry uses a `C_Timer.After` the stand-down cannot cancel.
- What it does: its wake runs after a disable, and on that wake the library can write
  `db.global.skinNotice`.
- Why it is only Medium: it needs a pending notice, combat, and a disable inside the 5-second window.

Everything else is documentation, record, test-suite or latent.

**What the code passed:**
- Lint: 0/0 over 72 files.
- Suite: 712/0/1 under both kit profiles.
- Vendor diffs: both empty at the tag.
- Line endings: 0 of 818 off the pin.
- Packaging: all three checks.
- Re-vendor bundles: 78 of 78 tags recorded.
- Stand-down census: one registration site, undone.
- Launcher, diagnostics, the README checks and the skinning greps.

**Compared with 2026-10-07: 5 roots became 12.**
- PC-103 closed: every re-vendor has a bundle.
- PC-104's four original items were fixed:
  - `ARCHITECTURE.md` now says vendored files resolve Item/Pool/Widgets internally.
  - `.luacheckrc` is history-framed.
  - No `PRETTYCHAT-A-NN` id survives in live files.
  - The sweep block is dated.
- PC-104 recurs with four new drift items.
- PC-105 has grown (434 to 522 lines).
- Seven roots are new. Most come from rules added between v2.77.0 and v2.127.0:
  - the v2.127.0 timer bullet (PC-107)
  - v2.127.0's `forever-probes.md` row (PC-109)
  - the `leadButton` wording (PC-110)
  - `documentation-§6`'s v2.102.0 count rule (PC-113)

---

## Deviations: roots

| ID | Section(s) | Level | Grade | Deviation | Fix direction |
|---|---|---|---|---|---|
| **PC-107** | `slash-commands-§7` (*Every timer, ticker and `OnUpdate` is canceled*, v2.127.0) | **MUST** | **Medium** | **The skin-notice combat retry is armed on `C_Timer.After`, which a stand-down cannot cancel.** `NS.MaybeShowSkinNotice` (`core/SkinSetup.lua:393-411`) arms `_G.C_Timer.After(NOTICE_RETRY, …)` (`:405`) whenever the library answers `"combat"`. If the player disables the addon inside that 5-second window, the callback still runs. It re-enters the function, which takes the stood-down branch (`:396-399`) and calls `O.SkinNotice(nil, noticeStore, true)`. The library's `recordOnly` path calls `store.set(v)` when another addon has already claimed the notice that session. So a SavedVariables write (`db.global.skinNotice`) lands after the player turned the addon off. This is exactly the measured case §7 names, and is "audit debt, filed against this bullet". Reachable but narrow (notice pending at login, in combat, disable within 5 s). The write is the idempotent "seen" record, so the result is degraded rather than broken: Medium. | Arm the retry on a cancelable handle (`C_Timer.NewTimer(NOTICE_RETRY, fn)`), keep the handle in a file local, and cancel it in the Lifecycle `standDown` arm (`NS.StandDown`). Alternatively, replace the retry with a tracked combat-end edge (the watcher already exists, but registers only in combat-scoped modes). Add a `tests/test_disabled.lua` case: arm the retry under a mocked lockdown, disable, then assert `#__timers == 0` and zero writes to `db.global.skinNotice`. |
| **PC-108** | `architecture-§5` (named non-setting state), `documentation-§3` (*Settings Schema* naming; Tier 1 `schema.md` "the SavedVariables shape") | **MUST** | Low | **`db.global.skinNotice` is persisted, unnamed, and contradicted by the hub.** `noticeStore` (`core/SkinSetup.lua:388-391`) is handed to `O.SkinNotice`, which writes the account-wide record. That makes it named-non-setting state class (e): a vendored library's write into a store the addon hands it. It is compliant only when named. `docs/ARCHITECTURE.md:180` says "**Named non-setting state (architecture-§5): none.** … No vendored library is handed an addon table to write into", which is false since the skin notice landed. `docs/schema.md` never mentions `skinNotice` (`grep -rn skinNotice docs/*.md` is empty). Doc-only, so Low; still a MUST. | Replace the `none` sentence with the naming: storage key `db.global.skinNotice`, owner module `core/SkinSetup.lua`, writers `noticeStore.set` (called by `O.SkinNotice`). Add the key to `docs/schema.md`'s shape table and to its persisted-tree block. No register row: the naming is the compliance. |
| **PC-109** | `documentation-§3` (*Tier 2 … Not applicable is a valid state, and it MUST be stated*; `## Documentation map`) | **MUST** | Low | **The Conditional table leaves out three Tier 2 docs and states one trigger wrongly.** `docs/ARCHITECTURE.md:379-388` registers eight Tier 2 docs. It has no row for `known-limitations.md` (Known Limitations is 12 lines, not fired), `taint.md` (Taint Notes is 8 lines, not fired) or `forever-probes.md` (v2.127.0; Clients includes Forever and no unanswered probe is known, not fired). Each absence reads as *not written* rather than *not applicable*. Separately, the `midnight-quirks.md` row's trigger reads "Always (documentation-§3)" (`:382`). That was the v2.102.0–v2.116.0 trigger. Since v2.117.0 it is "Clients includes Retail". | Add three *Not applicable* rows, each quoting its trigger and today's measurement. Reword the `midnight-quirks.md` trigger to "Clients value `Retail · Forever` includes Retail (client-quirks-§1)". |
| **PC-110** | `audit-review-history` (register: a row whose trigger has fired / rule changed **MUST** be retired), `documentation-§3` (*MUST NOT be a graveyard*) | **MUST** | Low | **The `options-ui-§15` register row's re-check trigger has fired.** The row (`docs/ARCHITECTURE.md:435`) ends when "An `options-ui` revision … names a place for host-owned page-wide acts". `options-ui-§15` now says both "A one-shot test action … MAY stay beside it as a verb or the composer's `leadButton`" (`options-ui.md:420`) and "a one-shot act is the composer's `leadButton`, not an extra" (`options-ui.md:434`). PrettyChat's `[Test]` is exactly that one-shot act in exactly that place. The behavior is now permitted outright, so the row is a live deviation that is not one. The previous run called this "not clearly fired". The `:434` sentence settles it. | Retire the row. Move it under a dated "Retired" note citing `options-ui-§15`'s `leadButton` sentence and this audit's PC-110. No code change. |
| **PC-111** | `slash-commands-§7` (*The conformance test every addon ships*, step 7), `testing-§12` | **MUST** | Low | **`tests/test_disabled.lua` step 7 leaves out two assertions the step requires.** **(a)** PrettyChat implements the feature-verb SHOULD (`test` is refused, `:358-380`). Step 7 then requires writing `enabled = true`, taking the `perf` hold **alone**, dispatching the feature verb again, and asserting exactly one `Not available during a performance capture.` line with no match on the disabled line (*Which refusal, by hold*). No case does this: `grep -n 'performance capture' tests/*.lua` is empty. **(b)** Step 7 says "`skin` is refused whatever the addon chose … so the suite asserts its one refusal line either way". The conformance file never dispatches `skin`: the live-verb loop in the case at `:318-356` skips it. The assertion lives in `tests/test_skin_verb.lua:101` instead. Test-only, so Low. | Add two cases to `tests/test_disabled.lua` under step 7: the perf-hold-alone refusal of `test` (exactly one line, the perf wording, no disabled-line match, zero `Schema.Set` calls), and `skin` while disabled (exactly one refusal line, no picker shown). Keep `test_skin_verb.lua:101` or point it at the new case. |
| **PC-112** | `options-ui-§19`, anti-pattern #93 | **MUST** | Low | **A host `HookScript` on a pooled AceGUI widget's frame is never undone.** `settings/Panel.lua:611-614` runs `scroll.frame:HookScript("OnSizeChanged", function() fitTree(ctx) end)` on `ctx.scroll`. That is an `AceGUI:Create("ScrollFrame")` built by the library's `O.EnsureScroll`. There is no `"OnRelease"` undoing it: `grep -n OnRelease settings/*.lua` hits only a comment at `:775`, and `HookScript` cannot be unhooked at all. Latent today: the library creates the page scroll once per panel and never releases it (it sets that frame's own `OnSizeChanged` script itself). If the frame ever went back to AceGUI's pool, the hook would ride it into another addon's widget. Not reachable now: Low. | Move the fit off the widget frame. Either hook a frame the addon owns (an addon-created child sized to `ctx.body`), or ask the library for a resize callback on the page scroll (a LibKa0s request; the addon files no issue for it). Either way, drop the `__pcTreeHooked` flag. |
| **PC-104** | `documentation-§5` | **MUST** | Low | **The doc and comment set has drifted from the tree in five places (re-measured; the four 2026-10-07 items are closed).** **(1)** `tests/run.lua:109` says "the kit's since revision 25 (vendored: 31)", but the kit is revision 68 (`tests/_kit/framework.lua:20`). `:119-120` says "Third of the three repository-reading gates", but `test_toc_paths` (`:118`) makes four. Open issue #25 already tracks both. **(2)** `docs/ARCHITECTURE.md:506` says every LibKa0s file is vendored "except `media/icons/`". `media/sounds/` is pruned too: `Only in …/LibKa0s/media/sounds: callout` at the v1.124.1 diff, with no `LibKa0s sounds:` line. **(3)** `docs/ARCHITECTURE.md:519` says "`.gitattributes` forces CRLF on disk for all text files". `.gitattributes:36-37` carve out `*.sh` and `*.py` to LF. **(4)** `docs/testing.md:288` gives `perf` the command `lua tests/perf.lua` and "Gates the tag? **yes**". This addon ships no `tests/perf.lua`, and its perf suite is a sanctioned permanent `skip` under the ratified exemption (`RESULTS.md` *Perf*). **(5)** The chunk count is stale since the 2026-11-15 regeneration: `docs/ARCHITECTURE.md:429` (the `layout-§2` row's *What differs*: "holding 26 machine-generated chunks"), `:497-498` ("The 26 generated chunks") and the `.pkgmeta:32` comment ("source dump and 26 chunks"). `git ls-files 'GlobalStrings/GlobalStrings_*.lua' \| wc -l` prints **27**. | One `/dev-copilot:sync-docs` pass: fix the two comments (closes #25); add "and `media/sounds/`, pruned to the (absent, hence empty) `LibKa0s sounds:` declaration" at `:506`; reword `:519` to "CRLF for text, LF for `*.sh`/`*.py`"; make the `perf` row read "not run: ratified performance-§12 exemption; a sanctioned skip at the tag (automated-tests-§3)"; and replace the chunk count with a rule ("every chunk the splitter writes") or a dated count. Editing a register row's *What differs* cell to correct a count does not change the decision. |
| **PC-105** | `documentation-§3` (*`ARCHITECTURE.md` is a hub* — "The whole file SHOULD stay under roughly 400 lines") | SHOULD | Low | **`docs/ARCHITECTURE.md` is 522 lines.** It was 434 at the 2026-10-07 run. No mandated section is past about 60 lines. The weight is the non-mandated `## Skins` (94 lines, `:231-324`), `## Documented deviations` with its retired-row narratives and census prose (93 lines, `:409-501`), and `## Documentation map` (64 lines, including the audit-history paragraph `:351-364`). The shape is reported per the rule, with no argument about the arithmetic. | Move the Skins body into a Tier 3 `docs/skins.md` (registered in Addon-specific), leaving a summary and one link. Shorten the retired-row narratives (`:437-453`) to one sentence each, citing their bundles. Move the audit-history paragraph out of the map. The expected landing is about 400 lines. |
| **PC-113** | `documentation-§6` (*Citing the repo's own code, and counting its own tree*, v2.102.0) | SHOULD | Low | **Live docs carry present-tense, undated hand counts of the repo's own tree.** The candidate sweep (E13) returns **80** hits over 15 live docs. Confirmed undated instances include: `docs/ARCHITECTURE.md:7` ("79 strings, 178 schema rows"), `:381` ("15 verbs in the command table"), `docs/slash-dispatch.md:70` ("188 lines", "178 rows"), `docs/testing.md:72` ("covers 72 files"). Many other hits are dated or name their members and comply. A per-site list is not given, per the playbook. `path:line` citations in live docs: **0** (E13), which complies. | One `/dev-copilot:sync-docs` pass: date each count ("as measured on 2026-12-08"), turn it into a rule ("every row the schema builds"), or name its members. |
| **PC-76** | `automated-tests-§4`, anti-pattern #51 | — | Info | **Carried and re-measured.** The newest bundle `20261104-042351` (`f092704`, clean) is **71 commits** behind HEAD `11af0e6`. Sighted run today: 0 warnings, max CCN 15, **1645** functions, **62,016** NLOC, against the record's 1604 / 59,910. **`tests/test_override.lua` (1003 lines) has entered the 1000–1500 on-notice band** since that record (the record says 0 band files). Nothing has crossed a CCN threshold. No release has been cut since 1.7.0, and the checkpoint is the release, so no rule is failed. | Run the full `bash tests/_kit/run-automated-tests.sh` at the next release. Consider peeling `tests/test_override.lua` before it accumulates band releases (anti-pattern #53 counts releases). |
| **PC-106** | `audit-review-history` (issue store) | — | Info | **Carried.** Issue #8 (`state:will-not-do`, "Expose per-character or per-realm profile scoping") still asserts a refusal the Profiles page reversed (`settings/Profiles.lua`, AceDBOptions). The README describes giving "a character, class, realm or faction its own" profile (`README.md:57`). No rule is failed. | Comment on #8 that the Profiles page superseded it, and relabel it `state:done`. This touches an existing issue. No new issue is filed. |
| **PC-114** | `slash-commands-§7` (standard text; a note for the next harvest) | — | Info | **The v2.127.0 timer bullet carves out no settings-surface next-frame layout pass.** `settings/Panel.lua:634` and `settings/Profiles.lua:161` arm `C_Timer.After(0, …)`. The first fits the Categories tree. The second redraws the Profiles page after a profile event, and that event can itself stand the addon down (a switch to a profile with `enabled = false`). So that callback can run one frame after a stand-down. Its body writes nothing, prints nothing and draws only the settings page, which is the setup surface §7 keeps live. This audit classifies both as setup and files nothing against the addon. The playbook's literal sentence ("whatever its body checks") would file the second. | Note for the standards owner: scope the bullet to feature-path timers, or name settings-surface layout passes as setup. No addon change. |

---

## Recorded deviations: accepted, not counted

Each matches a **ratified** row in `docs/ARCHITECTURE.md` → `## Documented deviations`. Every trigger was
evaluated against this tree, and every evidence id was resolved (E11).

| Rule | Row | Decided | Trigger evaluated today | Evidence ids |
|---|---|---|---|---|
| `performance-§12` | `:428` | 2026-08-05; re-checked through 2026-11-06 | **Not fired** on the owner's 2026-11-06 ruling that the notice retry is not a combat path. The sweep returns the same 45 lines over 13 files as the dated block. The only shift is in line numbers. PC-107's fix keeps a single retry, so the ruling still covers it. | issue #10 ✓, issue #14 ✓, `performance-sweep.md` ✓ |
| `layout-§2` | `:429` | 2026-08-05; cap half retired 2026-09-08 | **Not fired.** `layout-§2` still requires lowercase subfolders, and the folder has not moved under `tests/`. | `PC-49` → `docs/audits/2026-08-04/` ✓; `PC-R-05` → `docs/reviews/2026-08-05/` (F-005) ✓ |
| `toc-file-§1` | `:430` | 2026-07-12; narrowed 2026-09-24 | **Not fired.** | issue #7 ✓ |
| `options-ui-§6` | `:431` | 2026-07-31; re-shaped 2026-09-03 | **Not fired.** `libs/LibKa0s/OptionsFlow.lua:39` still offers only `HALF = 0.5`. | `LIBKA0S-06` → `docs/audits/2026-08-04/` ✓ |
| `options-ui-§13` | `:432` | 2026-09-03 | **Not fired.** The nav rail is a *first-level* form (`options-ui.md:352`). No vertical secondary division is named. | in-code justification ✓ |
| `testing-§1` | `:433` | 2026-08-02 | **Not fired.** `tests/_kit/loader.lua:36` still writes through to `_G` (`__newindex = function(_, k, v) _G[k] = v end`). | `LIBKA0S-01` → `docs/audits/2026-08-04/` ✓ |
| `localization-§1` | `:434` | 2026-08-05 | **Not fired.** `locales/` holds only `enUS.lua`. This is a terminal compliant state. | LibKa0s README "The `L` trap" (named) ✓ |

**Issue store: 25 issues, read with `gh issue list --state all --json`.**
- Every issue carries one `state:` and one `severity:` label. There is no `[status]` title prefix and no
  `LEDGER.md`.
- The closed `state:will-not-do` issues decline nothing a MUST or SHOULD requires:
  - #11, #12, #13, #16 and #17 are optional-major adoption declines. They owe no register row, since no
    major's adoption is required (`library-stack-§7`).
  - #10 and #14 have their row.
  - #7's MAY sits in the retired list.
- Two exceptions are noted elsewhere: #8's staleness is PC-106, and #25 is folded into PC-104(1).

## Closed since 2026-10-07

| ID | Why it is closed |
|---|---|
| PC-103 | The two-listing check finds 78 vendored tags and 78 recorded, with no unrecorded tag (E10). |
| PC-104 (items 1–4 of 2026-10-07) | (1) `docs/ARCHITECTURE.md:506` now says vendored files resolve Item/Pool/Widgets internally. (2) The sweep block is dated, and dated measurements are exempt under `documentation-§6`. (3) `.luacheckrc:34-39` is history-framed ("at M4c-06 they were …"). (4) `git grep 'PRETTYCHAT-A-'` over the live tree is empty. The ID carries for the new drift items. |

## Owed at adoption (no severity, not graded)

- None. The addon has adopted `D:Report` (LibKa0s#79), and the adopted rules are met (E9).
- Not adopted, with no subject in this addon:
  - `HeaderButtons` (no window)
  - `Sim.Sample` (no simulator)
  - `extraEntries`
  - `PlaceBeside`/`PlaceAttached` (no tooltip outside the settings canvas)
