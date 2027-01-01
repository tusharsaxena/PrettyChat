# 04: Technical design (Ka0s Pretty Chat)

**Run date:** 2026-12-30. **Standard:** v2.153.1. Keyed to `02_DEVIATIONS.md`.

## PC-104: facts that match the tree

- **Before:** ten places state a version, count, line or file that is no longer true (`03_EVIDENCE.md` E5).
- **After:** each states today's fact. Where the fact moves with every re-vendor (the LibKa0s tag, the kit
  revision, the DebugLog minors), the text points at root `CLAUDE.md`'s `Bundles` line instead.
- The sweep block in `docs/performance-sweep.md` is re-taken by running its command, never edited by hand,
  and its date moves with it. The `performance-§12` row then takes the same date.
- Comments and docs only, so no behavior changes.

## PC-115: name the store

- **Before:** the hub's frozen-store sentence leaves out `docs/pre-release-checklist/`.
- **After:** it names the directory once, with a few words on what writes it.

## PC-116: assert what the steps say

- **Before:** step 5 passes while a frame the addon opened stays up; step 8 never looks at frames or at
  grayed entries.
- **After:** step 5 disables with the first-run picker up, and asserts that the picker window and the console its
  eye opened are each hidden, beside the present subset check. Step 8 asserts that the shown set is unchanged by each click and
  that *Open skin selector* is grayed, while *Enabled* stays live.
- Prove each new assertion by breaking it once: drop `NS.HideSkinPicker()` from `PrettyChat.StandDown` for
  step 5, and stop graying the entry for step 8. Record each as a `-- red under:` comment.

## PC-117: the first-run picker leaves the login frame

- **Before:** `OnEnable` shows the picker, opens the console and collects the sample in the login frame.
- **After:** `OnEnable` queues the ask with `Stepper.WhenIdle("PrettyChat.firstRunPicker", …)`, so the picker
  shows a few seconds after the world loads, out of combat. A profile change and `/pc skin` keep showing it
  at once, because the player asked.
- Without the Stepper major, call it directly, as today.
- The queued function calls `NS.MaybeShowSkinPicker`, which already answers nothing while the latch is down
  (`pickerDue`), so a disable before the idle moment shows nothing.
- The suite's `disabled/4` counts armed timers. Adjust the fixtures so they reach the idle moment, and keep
  the zero-timers assertion for the stood-down state.
- A login in combat now shows the picker after combat instead of at the next login. That is a small,
  player-visible improvement; say so in `docs/skins.md`, `docs/settings-panel.md` and the `OnEnable` comment.
- Add a smoke row with a blank Result.

## PC-118: issue labels

GitHub only: relabel #25, and comment on #5. No file changes.
