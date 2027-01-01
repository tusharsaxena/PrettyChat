# Settings review 2026-12-31: findings

## Coverage now

29 knobs, the same on both clients: 11 reached by a row, a skin token or the kept color list, 4 by the library or a
command, 10 on the fixed-by-design register (9 rows), 2 not applicable, and 2 that are open requests (#2 and #19).
Nothing is uncovered. The one knob added since 2026-12-30, the save box, is the library's.

## Missing (SC)

None.

## Misplaced (SL)

None. No row moved, and the new graying puts each category switch in step with its parent.

## Badly worded (SR)

None. SR-1 to SR-8 of 2026-12-30 are fixed, and each changed text was read again as the locale resolves it: what it
does, the default, then what it needs (options-ui-§32), with no form the glossary rules out (options-ui-§33).

## Upstream items

- The Skin tab still offers *Texture* and *Reset texture* here, where no bar is drawn. Reported as LibKa0s#188 on the
  owner's yes of 2026-12-31.

## Side findings

- The caption that shows a message's `GLOBALNAME`, and the grayed *Original* box, still cannot be selected to copy.
  Carried from 2026-12-09.

## Taste notes

- *New* is a terse label beside *Original*; *New format* would also fit.
- The quest XP message on the *Discoveries* tab still opens with the word *Misc* in chat. That is the message's own
  shipped format, which a player can edit.

## For another part

- **README:** it says the Preview updates while the player types. That is audit row PC-119, already an open question.

## Carried forward

- **P5 of 2026-12-09** (rename the *Categories* page): declined by the owner. Not asked again.
- **P6 of 2026-12-09** (*Quest Reward XP* and *Zone Explored XP* outside *Experience*): the owner took no change. The two
  tab tooltips point the way, and now say *Discoveries*.
- **Issues #2 and #19**, and the two documented deviations (`options-ui-§6`, `options-ui-§13`): as on 2026-12-30.
