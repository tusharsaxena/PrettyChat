# Test and sim mode re-look — 03 Fix list (2026-12-26)

**Needs nothing.** No P1, no P2 and no P3 row. PrettyChat is frameless with no test mode and no simulator;
its previews are the Test report, the Categories Preview line and the picker eye's sample. Since 2026-12-16
the report and the sample fill in steps and a string select rebuilds the editor alone. Each new state is
drawn by the preview itself, pinned by a headless case that reads the lines or widgets it lands, and
checked by a signed smoke row on both clients (TEST-13 to TEST-16, PANEL-31). The preview's data (the
client's format strings, the bare placeholder word, `PLAIN_SLOTS`) is unchanged and names no game-content
id.

For the next `/dev-copilot:bump-version` Step 1b: this bundle supports **Current** for the preview data.

## Considered and not proposed

- **The eye pressed, or the picker closed, while the sample is still filling.** `tests/test_window_tab.lua:224`
  runs the fill out before the eye's exit and enter. Mid-fill, `previewExit` hides the console and the fill
  finishes into it unseen; `previewEnter` with `sampled` set only shows it again, so the sample is never
  written twice. A case could pin that, but the window is about eight frames (394 lines at 50 a step) and
  the outcome is the same buffer the drained case already checks. Not worth a row; noted for the owner.
- **Asserting the new editor's Preview line (not only the New box) after a string select.**
  `tests/test_panel_categories.lua:1082` asserts the refresher reaches the new editor through its New box;
  the Preview is set by the same closure (`settings/Panel.lua:500-513`), so a separate assertion would not
  fail on its own.

## Deferred carry-overs

- **TS-3 of 2026-12-16** (carried from 2026-12-14 TS-5): older strings' plain-text slots preview in link
  green (Reputation's faction, Experience's creature, the zone in `ERR_ZONE_EXPLORED_XP`, the `_OTHER`
  player names, Money's coin string). Still waits on TEST-12's record (below) and the owner.

## Side findings (reported, left alone)

- **TEST-12 signed a second time without its record.** The row exists only to record, per key, whether each
  link-slot learn line arrives as a link or plain; its Result reads "pass (owner-marked 2026-12-17)" with no
  `<KEY>: link|plain` entries, as TEST-9 did on 2026-12-16. Until it is recorded, the Preview's color for
  those eleven slots stays unconfirmed on both clients and TS-3 cannot be decided.
- **Still open from 2026-12-14:** the report writes no line when General visibility closes the gate (Never,
  Only in combat, Only out of combat), while the Categories gate notice does.

## Upstream items

None.

## Rulings (2026-12-26)

Lead's judgement under the owner's go-ahead (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md): Nothing proposed; Step 1b Current, citing this bundle.
