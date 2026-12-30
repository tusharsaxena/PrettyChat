# Test and sim mode re-look: 03 Fix list (2026-12-30)

| ID | Priority | Outcome | What |
|---|---|---|---|
| TS-1 | P2 | **done in this run** | names and sums of money preview in the format's own color |
| TS-2 | P2 | **left for the owner** (`SIM:2026-12-30:TS-2`) | the report does not say that General visibility is holding messages back |

No P1.

## TS-1 (P2, data): names and sums of money previewed as item links

Carried from 2026-12-14 TS-5 and 2026-12-16 TS-3.

| Field | Value |
|---|---|
| Closes | 02, T2, both clients |
| What was wrong | Every `%s` previewed as an item link: green, with its own color reset. A faction, creature, zone or player name, a standing, a rank, a rested note and a sum of money are plain text in chat and take the color before them. So a player recoloring `Rep`, `Money`, `XP` or `Honor` judged the color from a preview that hid it. |
| Fix | `PLAIN_SLOTS` (`modules/Override.lua`) grows from 4 strings to 56. Sample data only: nothing in live chat changes. |
| Why now | Earlier bundles held it back because these strings were older than the batches they covered. A release run takes every gap that sample data can close. TEST-12, which was to come first, is about eleven other strings (spells, recipes, collections), and the owner passed it. |
| What it rests on | How the game builds these lines, not a recorded in-game reading. TEST-17 is that reading. |
| Tests | `tests/test_defaults.lua`: *no money, reputation, experience or honor line previews in link green*; *another player's name previews plain and the item beside it as a link*; *every plain-slot hint names a %s that Blizzard passes*. The first two failed before the fix; the third guards the list. |
| Smoke owed | TEST-17, on both clients |

Kept as links, because the argument is or may be one: every item, currency, spell, recipe and collection slot; the item
in `TRADESKILL_LOG_*`; and the slots of `OPEN_LOCK_*` after the player's name.

## TS-2 (P2): the report is silent about General visibility

| Field | Value |
|---|---|
| Closes | 02, T3, both clients |
| Evidence | `modules/Override.lua:874`, `PrettyChat:Test`: it adds a line when the addon is disabled and one per category that is off, and none for General visibility. The Categories page does say it (`settings/Panel.lua:903`). |
| What the player meets | With General visibility on **Never**, `/pc test` shows every message in PrettyChat's style and gives no hint that chat will not. |
| Fix | One line under the report's first line, worded like the Categories page's. The report's cases and TEST-3 move with it. |
| Why it is left | It changes what the addon writes, not its sample data, so the owner decides. |
| Id | `SIM:2026-12-30:TS-2`. The 2026-12-14 bundle noted it as a side finding, with no row of its own. |

## Considered and not proposed

- **A link sample in other colors** (a spell link is blue, an epic item purple). One green word already shows where a
  link's color starts and ends, which is what the sample is for.
- **The two 2026-12-26 notes** (the eye pressed during a fill; the Preview after a selection): the same answer.

## Side findings, upstream items, carry-overs

None new. No earlier row is still deferred.
