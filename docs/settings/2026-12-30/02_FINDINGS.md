# Settings review 2026-12-30: findings

## Coverage now

28 knobs, the same on both clients: 11 reached by a row, a skin token or the kept color list, 3 by the library or a
command, 2 not applicable, and 12 that no control reaches. Of those 12, two are already open requests (#2 and #19) and
the rest belong on a fixed-by-design register that does not exist yet (SC-1). No missing setting was found: the text of
every message, whether it is rewritten and when are all in the player's hands.

These are coverage items and not violations: this is the addon's first bundle that covers coverage
(options-ui-§25, *Commencement*).

## Missing (SC)

- **SC-1** (P3). **No fixed-by-design register.** `docs/settings-panel.md` has no `## Fixed by design` section, which
  options-ui-§27 asks for. Nothing says that the editor's size, the order of the list, the sample values, the `[PC]`
  tag or the refused formats are fixed on purpose, so every later review would ask again. The draft is in
  `03_PROPOSAL.md`.

## Misplaced (SL)

None. Every General row sits where the standard puts it, and each category tab holds the switch and the editor for its
own messages. The two XP messages under *Misc* are carried forward below.

## Badly worded (SR)

### General > Master controls

- **SR-1** (P2). *Test messages* says it writes "a sample of every active format string", but the report covers all 94
  messages whatever is switched off (`settings/Schema.lua:197`, `modules/Override.lua:811`). Rule: options-ui-§32
  (true and complete).
- **SR-2** (P2). *General visibility* says "When this addon's display is shown at all." The addon has no display. The
  row decides when messages are rewritten, and the tooltip never says so (`settings/Schema.lua:124`). The library takes
  a host note here (`notes.visibility`). Rule: options-ui-§15, options-ui-§32.

### Categories > every tab

The same words are drawn on all eight tabs, so they are one decision.

- **SR-3** (P2). *Enable <Category>* has no default sentence, and it can be ticked while *Enable PrettyChat* is off,
  although its tooltip says it needs that switch. The editor under it is already grayed then
  (`settings/Schema.lua:427`, `settings/Panel.lua:505`). Rule: options-ui-§32 (default; a dependent row never sits live
  while its parent is off).
- **SR-4** (P2). *Rewrite this message* has no default sentence, and its first sentence repeats the label
  (`settings/Panel.lua:426`). Rule: options-ui-§32.
- **SR-5** (P2). *New* does not say that Enter saves the text, or what the default is (`settings/Panel.lua:463`). Rule:
  options-ui-§32.
- **SR-6** (P2). *Reset message* says "Restore this string to its default." It also ticks *Rewrite this message* again,
  and the panel calls the thing a message, not a string (`settings/Panel.lua:491`). *Test this category* has the same
  mix ("format string", "its strings") (`settings/Panel.lua:678`). Rule: options-ui-§32, options-ui-§33.
- **SR-7** (P3). The page's **Defaults** tooltip opens "Restore every category tab to its defaults"; the glossary's
  pattern is "Restore every <Page> setting on this profile to its default: <what it covers>."
  (`settings/Panel.lua:1105`). Rule: options-ui-§33.

### Categories > Misc

- **SR-8** (P2). **The tab is named *Misc*,** a catch-all the standard rules out (options-ui-§31, #145). It holds quest
  and exploration XP, zones explored, spells learned and collection adds, and only the hover says so
  (`settings/Panel.lua:885`, `:964`). The rule is newer than the 2026-12-09 review, which kept the tab and rejected a
  display label for the two XP messages; it did not weigh the tab's own name.

## Upstream items

- **U-1** (P3). **The Skin tab offers *Texture* and *Reset texture* to an addon that draws no bar.** The tooltip reads
  "Replace the bar texture of every bar and chart this addon draws.", and here there is none (`docs/skins.md:83`), so
  the two controls change nothing a player can see. `libs/LibKa0s/OptionsAppearance.lua` has no way to leave them out
  (`:142`, `:192`), and skinning-§3 has the library draw the whole tab. Only LibKa0s can fix it.
- The Skin tab's rows say no default. The same gap was found in other addons' reviews of this date and is
  reported there as a library item, so it is named here and not asked again.

## Side findings

- The caption that shows a message's `GLOBALNAME`, and the grayed *Original* box, cannot be selected to copy. The names
  are on `/pc list formatstring`. Carried from the 2026-12-09 review.

## Taste notes

- *New* is a terse label beside *Original*; *New format* would also fit.

## For another part

- **Documentation:** the row counts that drifted in the live docs are audit row PC-104, and the documentation map's
  missing folder is PC-115. Neither is repeated here.
- **Seed lists:** `docs/seed-research/2026-11-15-forever/` and `-retail/` checked 79 global strings. The addon has
  rewritten 94 since 2026-12-14, so 15 have no recorded check on either client.

## Carried forward

- **P5 of 2026-12-09** (rename the *Categories* page): declined by the owner. Not asked again.
- **P6 of 2026-12-09** (*Quest Reward XP* and *Zone Explored XP* sit under *Misc*, not *Experience*): the owner took no
  change, because the move changes saved paths. The two tab tooltips point the way.
- **Issue #2** (messages of the player's own): ruled not now. **Issue #19** (mark switched-off or changed messages in
  the list): open. **#3, #6:** known limits.
- **The tree beside the editor and the vertical list:** documented deviations (`options-ui-§6`, `options-ui-§13`).
