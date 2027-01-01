# 02: Deviations (Ka0s Pretty Chat)

**Run date:** 2026-12-31. **Audited against:** Ka0s WoW Addon Standard **v2.153.1** (sibling checkout at
`2a41941`). **ID prefix:** `PC-`; new IDs start at `PC-119`. Grade is impact, not rule strength; the Level
column states the rule's strength separately.

## Tally, and how it was counted

- **Headline (roots only): 5.** High 0, Medium 0, Low 4, Info 1. MUST failures: 4.
- **Total including `derived from` dependents: 5.** No dependents were filed, so the grades and the MUST
  count are the same.
- **Recorded deviations (accepted, not counted): 7**, listed below.
- One of the five is new (PC-119). The owner said yes to PC-104, PC-116 and PC-117 on 2026-12-31, and the
  fixes step has not carried them out yet.

Nothing here corrupts data, raises an error or shows a wrong value in game.

## Deviations: roots

| ID | Section(s) | Level | Grade | Deviation | Fix direction |
|---|---|---|---|---|---|
| **PC-119** | `documentation-§5` | **MUST** | Low | **The README says the Preview box updates as you type, and it does not.** `README.md:48` tells the player this in Usage. The Preview renders the stored format (`settings/Panel.lua:528`), so it changes only on Enter or Save. No line of Usage says that Enter or Save is how a wording is stored. The sentence dates from 2026-12-12; the save box made the gap matter more, because unsaved text now stays in the box. | Say that Enter or the Save button stores the wording, and that the Preview follows then. |
| **PC-104** | `documentation-§5` | **MUST** | Low | **Four stale facts are left in comments and one doc** (carried ID; the docs sync of 2026-12-30 fixed most of the ten filed then). (1) `modules/Override.lua:48-49` says there is no `tests/perf.lua`; there is. (2) `.luacheckrc:46` says FIVE stanzas remain and `tests/test_lintconfig.lua:21` says five; four do, as `.luacheckrc:117` itself says. (3) `.luacheckrc:149` cites `core/PrettyChat.lua:75`; the registration is at `:84-85`. (4) New: `docs/performance-sweep.md:40` prints 47 lines in 13 files; the command now prints 49 in 14, and three `settings/Panel.lua` lines moved. | Correct the comments, naming symbols rather than lines. Re-take the sweep by running its command, after PC-117. |
| **PC-116** | `slash-commands-§7` (*The conformance test every addon ships*, steps 5 and 8) | **MUST** | Low | **Two steps of `tests/test_disabled.lua` assert less than the step requires.** Step 5 (`:296-318`) asserts only that no new frame shows and that fewer are shown, so a window left up beside the picker would pass. Step 8 (`:553-583`) never checks frame shows or that every entry but *Enabled* is grayed. The behavior itself is right: a probe shows the picker and the console its eye opened hidden after a disable. | Assert that the picker and that console are each hidden. In step 8, compare the shown set around each click, and assert that *Open skin selector* is grayed. |
| **PC-117** | `performance-§13` (*Never stacked on the login, world-entry or regen frame*), anti-pattern #137 | **MUST** | Low | **On a profile that has not closed the skin picker, the picker, the debug console and the sample's lines are all built in the login frame.** `PrettyChat:OnEnable` calls `NS.MaybeShowSkinPicker` (`core/PrettyChat.lua:290`), which calls `O.SkinPicker` at once (`core/SkinSetup.lua:379`); its preview opens the console. No player action asked for it. Low, not Medium: it stops at the profile's first close, the writing already runs in later frames, and no over-budget frame has been measured in the client. | Queue the `OnEnable` ask through `Stepper.WhenIdle`, as Ka0s KickCD does. Keep the direct call when the library lacks it. |
| **PC-118** | `audit-review-history` (issue store) | observation | Info | **Three issues read out of date.** #25 is closed and fixed but still labeled `state:untriaged`. #5 ("Retail only, Classic untested") predates the WoW Forever port. #24 asks for an automated check of `GlobalStrings.lua` against the live clients; `tools/seeds/globalstrings.py` now does that, and the issue is still open and untriaged. | GitHub only, by the owner: relabel #25 `state:done`, note the port on #5, and decide whether #24 is done. No file changes. |

## Recorded deviations: accepted, not counted

Each matches a ratified row in `docs/ARCHITECTURE.md`, `## Documented deviations`.

| Rule | Decision | Trigger today |
|---|---|---|
| `performance-§12` | no combat performance harness | not fired: the sweep's two new lines are a test helper, `tests/save_box_bench.lua` |
| `layout-§2` | `GlobalStrings/` at the root | not fired |
| `toc-file-§1` | rainbow title, stylized author | not fired |
| `options-ui-§6` | tree beside editor, not a 50/50 grid | not fired |
| `options-ui-§13` | vertical string list, not a second strip | not fired |
| `testing-§1` | own `tests/loader.lua` beside the kit's | not fired |
| `localization-§1` | English only | not fired |

## Closed since 2026-12-30

| ID | Why |
|---|---|
| PC-115 | The map names `docs/pre-release-checklist/` (`docs/ARCHITECTURE.md:279`, commit `354013c`). |
| PC-104, most items | The LibKa0s tag, kit revision, kit file list, seam count, DebugLog minors, sweep date and Window row count are right today (commit `f7a5d9c`). |

## Checked and not filed

- **`options-ui-§36` is cited and not published yet.** The rule is in standard v2.154.0, on the local branch
  `feat/2026-12-31-save-boxes`. The citations resolve once that version is on `master`. If this addon is
  released first, they point at nothing. The save box itself breaks no rule of v2.153.1.
- **The settings review's findings** (the missing `## Fixed by design` section, tooltip words, the Misc tab)
  and the **debug coverage's** ten items are ruled by the owner and wait for their own steps in this
  pre-release. Filing them here would ask twice.
- **`/pc perf` prints "unknown command" and the help index.** The addon registers no `perf` verb under the
  `performance-§12` row. The disabled line in that output is the help index's own status line, not a refusal.
- **`db.global.skinNotice` written at login on a disabled addon.** The library's own write into a table it was
  handed, named in `docs/ARCHITECTURE.md`, as LibDBIcon's `minimapPos` is.
- **A console the player opened stays up after a disable.** `slash-commands-§7` also keeps `/pc debug` and
  `/pc diagnostics` answering while disabled, and both show this window.
- **The two files on notice** (1174 and 1134 lines) carry two acceptances each. The owner answered "not now" to
  the split on 2026-12-31. The 2.3.0 release run would be the third acceptance, so it owes a tracked ID
  (anti-pattern #53).
