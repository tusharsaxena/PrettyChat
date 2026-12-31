# 04: Technical design (Ka0s Pretty Chat)

**Run date:** 2026-12-31, second run. **Standard:** v2.154.0. Keyed to `02_DEVIATIONS.md`.

## PC-120: a disabled addon's queued picker job does nothing

- **Before:** the job runs about 5 seconds after login in either state. On a disabled addon it can record the skin
  notice in the account's saved settings.
- **After:** the job returns at once while the addon is stood down. It asks the library for nothing and writes nothing.
- **Where:** `queueFirstRunPicker` in `core/PrettyChat.lua`. Put the check in one function that both routes use: the
  `Stepper.WhenIdle` job, and the direct call when the library lacks the Stepper, which also runs from login.
- Read `PrettyChat.IsStoodDown()` when the job runs, not when it is queued.
- Leave `NS.MaybeShowSkinNotice` alone. A profile change is the player's own act and may still record the
  notice, which `tests/test_skinsetup.lua` pins.
- **What it costs:** if another Ka0s addon showed the notice while this one was off, this one does not know it. The
  library remembers the claim only for the session, so in a later session with this addon on, the notice can show
  once more. Range Master accepted the same.
- **Test:** in `tests/test_disabled.lua`, load, disable before the idle moment, claim the notice for another addon,
  run to the idle moment, and assert that the job ran, that there were zero SavedVariables writes and that
  `db.global.skinNotice` is still nil. Prove it red once by dropping the check, and say so in a `-- red under:` comment.
- **Docs:** the last sentence of *What stands down* in `docs/ARCHITECTURE.md` says the job "shows nothing when it
  runs"; add that it writes nothing. Update the comment above `queueFirstRunPicker`. Add a smoke row
  beside STATE-7 with a blank Result.

## PC-119: the README says how a wording is saved

- **Before:** it says the Preview updates as you type, and never says how to save.
- **After:** the bullet says to press Enter or click **Okay** to store the wording, and that the **Preview** then
  shows it. The answered question says "click Save"; that button went with the save box, so the word is now Okay,
  as on the *New* box's own tooltip.
- The CurseForge description copies the README, so it needs its usual sync at the release.

## PC-118: the issue store

GitHub only: relabel #25, comment on #5, decide #24. No file changes.
