# 02: Deviations (Ka0s Pretty Chat)

**Run date:** 2026-12-30. **Audited against:** Ka0s WoW Addon Standard **v2.153.1** (sibling checkout at
`2a41941`). **ID prefix:** `PC-`; new IDs start at `PC-115`. Grade is impact, not rule strength; the Level
column states the rule's strength separately.

## Tally, and how it was counted

- **Headline (roots only): 5.** High 0, Medium 0, Low 4, Info 1. MUST failures: 4.
- **Total including `derived from` dependents: 5.** No dependents were filed, so the grades and the MUST
  count are the same.
- **Recorded deviations (accepted, not counted): 7**, listed below.

Nothing here corrupts data, raises an error or shows a wrong value to a player.

## Deviations: roots

| ID | Section(s) | Level | Grade | Deviation | Fix direction |
|---|---|---|---|---|---|
| **PC-104** | `documentation-§5` | **MUST** | Low | **Live docs and comments have drifted from the tree in ten places** (carried ID; the items of 2026-12-08 are fixed, these are new). (1) `docs/ARCHITECTURE.md:413` names LibKa0s v1.145.0; the vendored copy is v1.150.0. (2) `docs/testing.md:24` and `:154` say kit revision 82, v1.145.0; it is 84. (3) The kit file list at `docs/testing.md:24` omits `degradation.lua`. (4) `docs/testing.md:9` says "ten adopted LibKa0s seams"; there are twelve. (5) `docs/debug.md:14` says DebugLog 27 with Window 6, from v1.138.0, is the vendored set; it is 28 with Window 7. (6) `docs/performance-sweep.md:61-63` prints `settings/Panel.lua` lines 788, 791 and 792; they are 809, 812 and 813. (7) `docs/ARCHITECTURE.md:351` dates the sweep 2026-12-08; the sweep page says 2026-12-20. (8) `modules/Override.lua:48-49` says there is no `tests/perf.lua`; there is. (9) `.luacheckrc:46` says FIVE stanzas remain (four do), and `:149` cites `core/PrettyChat.lua:75` (now `:84-85`). (10) `docs/settings-panel.md:9` and `:17` leave Tool window scale out: `Window` has 4 rows, General 16. | One sync-docs pass over the ten places. Where a figure will move again at the next re-vendor, point at `CLAUDE.md`'s provenance line instead of restating it. |
| **PC-115** | `documentation-§3` (*`## Documentation map`*: frozen stores "are named as directories, once each") | **MUST** | Low | **The documentation map does not name `docs/pre-release-checklist/`.** The store has five tracked files under `2026-12-26/`. The hub's list (`docs/ARCHITECTURE.md:269-273`) names eight other stores and not this one, which the rule lists by name. | Add the directory to that sentence, once. |
| **PC-116** | `slash-commands-§7` (*The conformance test every addon ships*, steps 5 and 8) | **MUST** | Low | **Two steps of `tests/test_disabled.lua` assert less than the step requires.** Step 5 asks that every frame in `F_on` is hidden; the case (`:296-318`) asserts only that no new frame shows and that fewer are shown, so a frame left up beside the picker would pass. Step 8 asks for zero frame shows and for every entry but *Enabled* to be grayed; the case (`:553-583`) asserts neither. The behavior itself is right: a probe shows the picker, and the console its eye opened, hidden after a disable, and `tests/test_launcher_skin_entry.lua:51-58` pins the grayed entry outside the suite. | Name the windows the addon opened (the picker, and the console its eye opened) in step 5 and assert each hidden. In step 8, compare the shown set before and after each click, and assert that *Open skin selector* is grayed. |
| **PC-117** | `performance-§13` (*Never stacked on the login, world-entry or regen frame*), anti-pattern #137 | **MUST** | Low | **On a profile that has not closed the skin picker, the picker, the debug console and the sample's lines are all built in the login frame.** `PrettyChat:OnEnable` calls `NS.MaybeShowSkinPicker` (`core/PrettyChat.lua:287`), which calls `O.SkinPicker` at once (`core/SkinSetup.lua:379`); its preview opens the console. No player action asked for it. Low, not Medium: it happens until the profile's first close, the costly part (writing 394 lines) already runs in later frames, and no over-budget frame has been measured in the client. | Queue the `OnEnable` ask through `Stepper.WhenIdle`, as Ka0s KickCD does, keep the direct call when the library lacks it, and re-check the hold when it runs. |
| **PC-118** | `audit-review-history` (issue store) | observation | Info | **Two closed issues read out of date.** #25 is closed and fixed but still labeled `state:untriaged`. #5 ("Retail only, Classic untested") predates the WoW Forever port. | Relabel #25 `state:done`, and note on #5 that the addon also targets WoW Forever. GitHub only, no file changes. |

## Recorded deviations: accepted, not counted

Each matches a ratified row in `docs/ARCHITECTURE.md`, `## Documented deviations`. No trigger has fired.

| Rule | Decision | Trigger today |
|---|---|---|
| `performance-§12` | no combat performance harness | not fired: the sweep returns the same 47 lines in 13 files |
| `layout-§2` | `GlobalStrings/` at the root | not fired |
| `toc-file-§1` | rainbow title, stylized author | not fired |
| `options-ui-§6` | tree beside editor, not a 50/50 grid | not fired |
| `options-ui-§13` | vertical string list, not a second strip | not fired |
| `testing-§1` | own `tests/loader.lua` beside the kit's | not fired |
| `localization-§1` | English only | not fired |

## Closed since 2026-12-08

| ID | Why |
|---|---|
| PC-104 (its five items of that run) | Fixed. The ID carries for the ten new items above. |
| PC-105 | The hub went from 522 to 431 lines; what is over 60 lines is the two registers, which never spill. |
| PC-106 | Issue #8 is closed as `state:done`. |
| PC-107, PC-109, PC-110, PC-111, PC-112 | Fixed in code, suite or docs. |
| PC-108 | `skinNotice` is named in the hub (`docs/ARCHITECTURE.md:184`) and in `docs/schema.md:193`. |
| PC-113 | Tree counts in the map are now dated. |
| PC-114 | Settled by the standard in v2.128.0. |
| PC-76 | The 2.2.0 release run exists (`docs/automated-tests/20261226-134644/`). |

## Checked and not filed

- **`db.global.skinNotice` written at login on a disabled addon.** When another addon claimed the notice,
  LibKa0s records its version here. That is the library's own write into a table it was handed, named at
  `docs/ARCHITECTURE.md:184`, as LibDBIcon's `minimapPos` is.
- **A console the player opened stays up after a disable.** `slash-commands-§7` hides "every frame the
  addon owns", and also keeps `/pc debug` and `/pc diagnostics` answering normally while disabled, and both
  show this window. So a console the player asked for is read as part of the live diagnostic surface. The
  rule does not say so in words, which is a note for the standard, not an addon finding.
- **The two files on notice.** Each has been Accepted twice (`docs/automated-tests/RESULTS.md:144-145`), and
  the 2.2.0 row explains why it is not a third. The next release run that accepts them again owes the split
  or a tracked ID (anti-pattern #53).
- **`skinPickerWarm` and `fontPreload`** are not passed. Both are opt-in techniques (`performance-§13`).
- **Settings coverage, words and layout** (`options-ui-§25` to `§35`): not yet commenced, see `01`.
