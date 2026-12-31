# Settings review 2026-12-31, third run: findings

## Coverage now

As in `docs/settings/2026-12-31-2/02_FINDINGS.md`: 28 knobs, the same on both clients, and nothing uncovered.

## Missing (SC)

None. No register row's *Re-open when* has happened.

## Misplaced (SL)

None. No row moved.

## Badly worded (SR)

None. No label or tooltip changed.

## Upstream items

- *Texture* and *Reset texture* on the Skin tab, already reported as LibKa0s#188.

## Side findings

- The `GLOBALNAME` caption and the grayed *Original* box cannot be selected to copy. Carried from 2026-12-09.

## Taste notes

As in the last run; none is new.

## For another part

- **Gallery:** the slide that says the Preview updates while the player types
  (`SHOWCASE:03-editor:preview-as-you-type`). The owner answered *not now*.

## Carried forward

- **P5 and P6 of 2026-12-09**, issues #2 and #19, and the documented deviations `options-ui-§6` and
  `options-ui-§13`: as before. None is asked again.
- **Audit row PC-120**, noted here last time, is fixed (`b7c3297`).
