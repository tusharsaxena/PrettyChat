# 04: Technical design (Ka0s Pretty Chat)

**Run date:** 2026-12-31. **Standard:** v2.153.1. Keyed to `02_DEVIATIONS.md`.

## PC-119: the README says how a wording is saved

- **Before:** the README says the Preview updates as you type, and never says how to save.
- **After:** the bullet says to press Enter or click **Save** to store the wording, and that the **Preview** then
  shows it. The rest of the bullet stays, and Usage stays inside its word budgets.
- **Alternative, not recommended here:** make the Preview follow the typing. That is a feature, with its own
  handling of half-typed formats, and it changes what smoke check PANEL-36 expects.
- The CurseForge description copies the README, so it needs its usual sync at the release.

## PC-104: facts that match the tree

- **Before:** three comments and the sweep page state something that is no longer true (`03_EVIDENCE.md` E6).
- **After:** the comments state today's fact, naming the method or the stanzas rather than a line or a count.
- The sweep block is re-taken by running its command, never edited by hand. Its date, its count and the
  reconciliation paragraph move with it, and so does the date in the `performance-§12` row.
- Comments and docs only, so no behavior changes.

## PC-116: assert what the steps say

- **Before:** step 5 passes while a frame the addon opened stays up; step 8 never looks at frames or at grayed
  entries.
- **After:** step 5 disables with the first-run picker up, and asserts that the picker window and the console its
  eye opened are each hidden, beside the present subset check. Step 8 asserts that the shown set is unchanged by
  each click and that *Open skin selector* is grayed, while *Enabled* stays live.
- Prove each new assertion by breaking it once: drop `NS.HideSkinPicker()` from `PrettyChat.StandDown` for
  step 5, and stop graying the entry for step 8. Record each as a `-- red under:` comment.

## PC-117: the first-run picker leaves the login frame

- **Before:** `OnEnable` shows the picker, opens the console and collects the sample in the login frame.
- **After:** `OnEnable` queues the ask with `Stepper.WhenIdle("PrettyChat.firstRunPicker", …)`, so the picker
  shows a few seconds after the world loads, out of combat. A profile change and `/pc skin` keep showing it at
  once, because the player asked.
- Without the Stepper major, call it directly, as today.
- The queued function calls `NS.MaybeShowSkinPicker`, whose `pickerDue` already answers no while the latch is
  down, so a disable before the idle moment shows no first-run picker. Check that the notice path stays quiet too.
- The suite's `disabled/4` counts armed timers. Adjust the fixtures so they reach the idle moment, and keep the
  zero-timers assertion for the stood-down state.
- PC-116's step 5 needs the picker up, so its fixture must reach the idle moment as well. Do PC-117 first.
- A login in combat then shows the picker after combat instead of at the next login. Say so in `docs/skins.md`,
  `docs/settings-panel.md` and the `OnEnable` comment, and add a smoke row with a blank Result.

## PC-118: the issue store

GitHub only: relabel #25, comment on #5, decide #24. No file changes.
