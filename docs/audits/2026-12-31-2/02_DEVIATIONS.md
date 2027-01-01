# 02: Deviations (Ka0s Pretty Chat)

**Run date:** 2026-12-31, second run. **Audited against:** Ka0s WoW Addon Standard **v2.154.0**. **ID prefix:** `PC-`;
the one new ID is `PC-120`. Grade is impact, not rule strength; the Level column states the rule's strength.

## Tally, and how it was counted

- **Headline (roots only): 3.** High 0, Medium 1, Low 1, Info 1. MUST failures: 2.
- **Total including `derived from` dependents: 3.** No dependents were filed, so the grades and the MUST count
  are the same.
- **Recorded deviations (accepted, not counted): 7**, listed below.

## Deviations: roots

| ID | Section(s) | Level | Grade | Deviation | Fix direction |
|---|---|---|---|---|---|
| **PC-120** | `slash-commands-§7` (*No SavedVariables write originates from a game event*) | **MUST** | **Medium** | **With the addon switched off, it can still write `db.global.skinNotice` about 5 seconds after login.** `OnEnable` queues the first-run picker's job in either state (`core/PrettyChat.lua:326`). The job runs after the world loads and calls `NS.MaybeShowSkinPicker(true)` (`:269`), which asks for the skin notice (`core/SkinSetup.lua:455`). On a stood-down addon the library then records the notice when another Ka0s addon has claimed it. Reproduced: one write, on a disabled addon (`03` E4). Medium, not High: the value is a version number, it is written once per account, and the player sees nothing. The rule names this very branch, and PC-107 was graded Medium for the same write from the combat retry. | Leave the job at once while the addon is stood down, and pin it with a case. |
| **PC-119** | `documentation-§5` | **MUST** | Low | **The README says the Preview box updates as you type, and it does not** (carried; the owner said yes on 2026-12-31 and the fix has not been made). `README.md:48`. The Preview renders the stored format (`settings/Panel.lua:513`). Usage never says how a wording is stored. Since the save box was taken out, that is Enter or **Okay**, not a Save button. | Say that Enter or Okay stores the wording, and that the Preview then shows it. |
| **PC-118** | `audit-review-history` (issue store) | observation | Info | **Three issues read out of date** (carried). #25 is closed and still labeled `state:untriaged`. #5 ("Retail only, Classic untested") predates the WoW Forever port. #24 asks for a check that `tools/seeds/globalstrings.py` now does, and is still open and untriaged. | GitHub only, by the owner. No file changes. |

**Why PC-120 is filed now.** The audits of 2026-12-30 and 2026-12-31 saw a write at login, inside `OnEnable`, and
read it as the library's own. PC-117's fix (`2516769`) moved the ask onto a timer that runs after
`PLAYER_ENTERING_WORLD`, so it can now also land after the player has switched the addon off. That is new evidence,
and the rule's text settles it: the host queues the job, and the host can leave it. The naming in
`docs/ARCHITECTURE.md:185` says who writes the key; it does not allow the write while disabled.

## Recorded deviations: accepted, not counted

Each matches a ratified row in `docs/ARCHITECTURE.md`, `## Documented deviations`. No trigger has fired.

| Rule | Decision |
|---|---|
| `performance-§12` | no combat performance harness |
| `layout-§2` | `GlobalStrings/` at the root |
| `toc-file-§1` | rainbow title, stylized author |
| `options-ui-§6` | tree beside editor, not a 50/50 grid |
| `options-ui-§13` | vertical string list, not a second strip |
| `testing-§1` | own `tests/loader.lua` beside the kit's |
| `localization-§1` | English only |

## Closed since the audit before this one

| ID | Why |
|---|---|
| PC-104 | The comments and the sweep are right; the sweep's command prints the page's 47 lines exactly (`8577af8`). |
| PC-116 | Steps 5 and 8 of `tests/test_disabled.lua` now assert the picker, the console and the grayed entries (`acf7f64`). |
| PC-117 | At the end of `OnEnable` no picker and no console exist (`2516769`). It left PC-120 behind. |

## Checked and not filed

- **The first-run job stays queued through a stand-down.** The queue, its frame and its timer are the library's,
  shared by every Ka0s addon, and `performance-§13` asks for that route. What the job may do on a disabled
  addon is PC-120.
- **A profile change on a disabled addon can record the notice too.** The player causes it, and
  `slash-commands-§7` does not reach a write the player causes.
- **`/pc perf` prints "unknown command" and the help index.** The addon registers no `perf` verb under the
  `performance-§12` row.
- **A console the player opened stays up after a disable.** `/pc debug` and `/pc diagnostics` must keep
  answering while disabled, and both show this window.
- **The two files on notice** (1200 and 1171 lines) carry two acceptances each, and the owner answered "not now" to
  the split. A third accepted release run owes a tracked ID (anti-pattern #53).
- **The hub's band figures** (`docs/ARCHITECTURE.md:410`: 1199 and 1182) were taken earlier the same day and carry
  that date. The next docs sync can take them again.
