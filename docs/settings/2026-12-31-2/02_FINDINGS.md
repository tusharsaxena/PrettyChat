# Settings review 2026-12-31, second run: findings

## Coverage now

28 knobs, the same on both clients: 11 reached by a row, a skin token or the kept color list, 3 by the library or a
command, 10 on the fixed-by-design register (9 rows), 2 not applicable, and 2 that are open requests (#2 and #19).
Nothing is uncovered. The count was 29 while the page had the library's save box.

## Missing (SC)

None. No register row's *Re-open when* has happened.

## Misplaced (SL)

None. No row moved.

## Badly worded (SR)

None. The one changed text, the tooltip of *New*, says what stores it, its default and what it needs
(options-ui-§32), and names the button the box has.

## Upstream items

- The Skin tab still offers *Texture* and *Reset texture* here, where no bar is drawn. Already reported as LibKa0s#188.

## Side findings

- The caption that shows a message's `GLOBALNAME`, and the grayed *Original* box, still cannot be selected to copy.
  Carried from 2026-12-09.

## Taste notes

- *New* is a terse label beside *Original*; *New format* would also fit.
- The quest XP message on the *Discoveries* tab still opens with the word *Misc* in chat. That is the message's own
  shipped format, which a player can edit.

## For another part

- **Code:** the first-run picker's delayed job can write a saved value while the addon is off. That is audit row
  PC-120, already an open question.
- **Gallery:** a slide says the Preview updates while the player types. That is the open question
  `SHOWCASE:03-editor:preview-as-you-type`.

## Carried forward

- **P5 of 2026-12-09** (rename the *Categories* page): declined by the owner. Not asked again.
- **P6 of 2026-12-09** (*Quest Reward XP* and *Zone Explored XP* outside *Experience*): the owner took no change.
- **Issues #2 and #19**, and the two documented deviations (`options-ui-§6`, `options-ui-§13`): as before.
- **README row PC-119**, noted here last time, is fixed (`0fa5267`).
