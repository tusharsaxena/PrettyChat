# Test and sim mode re-look — 03 Fix list (2026-12-16)

Ranked by priority. **No P1**: no MUST finding on a preview surface, no broken read, no currency error
(02, the standards check). PrettyChat is frameless and ships no simulator, so no row adds a test-mode
data set, a held state word or a scenario: the fixes are suite cases, smoke rows and doc lines on the
one-shot previews' path.

## Owner approval

The owner's request, relayed by the run lead on 2026-12-16: **"update test/sim mode data (we'll be
releasing changes soon) for all addons that support it"**. The release carries everything on `master`
since the `2.0.0-release` tag. Under it, every P1 row and every P2 or P3 row that closes a gap on a
feature changed since `2.0.0-release` (test-mode data, a held state word, a scenario or step, a
characterization case, a smoke row, a doc line) is **APPROVED**. Rows only about older, unchanged
features are **DEFERRED** for the owner.

| ID | Priority | Status | Feature (changed since 2.0.0-release?) |
|---|---|---|---|
| TS-1 | P3 | **APPROVED** | the report and the picker's eye through the console's fade (FF-1, FF-2: yes) |
| TS-2 | P3 | **APPROVED** | the eleven link-slot PC-23 lines' live color, recorded (PC-23: yes) |
| TS-3 | P2 | DEFERRED | older strings' plain-text slots (pre-2.0.0 strings: no; carried from 2026-12-14 TS-5) |

## The fix list

### TS-1 (P3, APPROVED) — the preview report and the eye reach the console through the fader, with no case or row

| Field | Value |
|---|---|
| Closes | 02, F6 and F7 (`K` and `M` both `—`, both clients) |
| Evidence | Every report route calls `PrettyChat:TestToConsole` (`settings/Panel.lua:191-199`; drivers `settings/Slash.lua:606,628,646`, `settings/Schema.lua:198`, `settings/Panel.lua:599`), whose library report reveals the console with `if not D:IsShown() then D:Show() end` (`libs/LibKa0s/DebugLogDiagnostics.lua:646`); the quiet route and the eye call `NS.DebugLog:Show()`/`Hide()` and read `NS.DebugLog:IsShown()` (`core/SkinSetup.lua:297-327`). Since v1.134.0 `IsShown` answers the fader's logical state (`libs/LibKa0s/DebugLog.lua:671-675`). `tests/test_window_tab.lua` drives the fade only through `NS.DebugLog:Show`/`Hide` (`:141`, `:160`); `tests/test_skin_preview.lua` runs under the kit's `instant` mode, where no fade-out is ever in flight. DIAG-29..33 open the console with `/pc debug` only. |
| What the player meets | They close the console and press **Test this category** while it fades: the report must reverse the fade and land at full strength, not land in a window that then hides. In the picker, the eye pressed twice quickly must not write a second sample or leave the eye lit over a closing console. Both are what the code does today; nothing pins it. |
| Fix kind | **suite-only** cases, **smoke**, **doc** |
| Files | `tests/test_window_tab.lua` (beside the console cases, reusing `withMode` and `consoleFrame`); `docs/testing.md` (the suite's section, `:258-270`); `docs/test-cases.md` and the README Tests badge regenerated; `docs/smoke-tests.md` |
| Characterization tests | (a) `Window tab: a report asked for during the console's fade-out reverses it and lands its lines`: open the console, `W.FadeMode("live")`, `Hide()`, `W.FadeStep(0.1)`, then `PrettyChat:TestToConsole({ kind = "category", value = "Loot" })` → `W.FadeIsFading(f) == "in"`, `NS.DebugLog:IsShown()` true, after `W.FadeStep(1)` the frame shown at alpha 1 and the console's lines hold the `Category: Loot` header. `-- red under:` a report reveal that reads the frame's physical `IsShown` (it skips the `Show`, and the fade-out hides the report). (b) `Window tab: the picker's eye reads the console closed mid fade-out, and its enter reverses without a second sample`: build the eye (`NS.SkinPreview`) with the console open and sampled, `exit()` under live mode → `isActive()` false at once while the frame is still on screen; `enter()` → a fade-in, and the count of sample header lines unchanged. `-- red under:` `consoleShown` reading the frame (`log.frame:IsShown()`), or `enter` re-sampling. Both describe shipped behavior, so they pass on arrival; each is shown red by temporarily breaking the line it pins (testing-§12), then restored. |
| Smoke owed | **TEST-11** (both clients), Results blank: set General ▸ Window both durations to 1. Open the console with `/pc debug`, close it with `/pc debug`, and while it fades out press Categories ▸ Loot ▸ **Test this category** → the fade turns round, the console comes back to full strength with the Loot report in it, and the *Debug console* box ends ticked. Close it, wait for it to go, then `/pc test` → the console fades in with the whole report. `/pc skin` with the console closed → the console fades in with the sample; click the eye twice quickly → the console fades out and back in, the eye ends lit, and the sample is written once. Put both durations back to 0.2. **Fail:** a report that lands in a console that then hides, a second sample, an eye lit over a closed console (or dim over an open one), or a Lua error. |
| Docs | `docs/testing.md` names the two cases in `test_window_tab.lua`'s section; `docs/debug.md:47-50` gains one sentence: a report (`/pc test`, Test messages, Test this category) opens the console through the same fade, and one asked for during a fade-out turns it round |
| Clients | both (the cases run under both kit profiles; the row says both) |
| Test churn | Adds two cases (768 → 770 passing); moves none |

### TS-2 (P3, APPROVED) — which link-slot PC-23 lines arrive plain is still unrecorded

| Field | Value |
|---|---|
| Closes | 02, R25 (`M` `—`) |
| Evidence | TEST-9 (`docs/smoke-tests.md:609-618`) asks, after its pass/fail check, for a record of whether each other new line met live (spell, ability, recipe, discovery, mount, pet, toy, heirloom, appearance, campsite) arrived as a link or as plain text; the 2026-12-14 TS-1 row names that record as what decides whether more keys join `PLAIN_SLOTS` (`modules/Override.lua:552-558`). The row was owner-marked passed on 2026-12-16 (`25cce06`) with no record written, so the Preview's color for those eleven slots is unconfirmed on both clients. |
| What the player meets | If a learned-spell or collection line passes its name as plain text, the Preview draws it link-green while the live line draws it in the player's chosen color: the same shortfall TS-1 of 2026-12-14 fixed for the skill-up lines. |
| Fix kind | **smoke** (a recording row; a later data change per key it finds plain) |
| Claude's call | A new row, not a re-opened TEST-9: TEST-9's check passed and keeps its sign-off; the record is a separate, open-ended observation that spans both clients. If TEST-12 shows any key plain, adding it to `PLAIN_SLOTS` is a one-line data change with the 2026-12-14 guard case (each listed index is a `%s` of its default) already pinning it; that change is out of this bundle and goes to the owner then. |
| Files | `docs/smoke-tests.md` (TEST section, the WoW Forever section's index line, the pending sign-off list) |
| Characterization test | none owed: the live argument's form cannot be read offline. |
| Smoke owed | **TEST-12** (both clients), Results blank, a record row: for each of `ERR_LEARN_SPELL_S`, `ERR_LEARN_ABILITY_S`, `ERR_LEARN_PASSIVE_S`, `ERR_LEARN_RECIPE_S`, `ERR_PROFESSIONS_RECIPE_DISCOVERY_S`, `ERR_LEARN_MOUNT_S`, `ERR_LEARN_COMPANION_S`, `ERR_LEARN_TOY_S`, `ERR_LEARN_HEIRLOOM_S`, `ERR_LEARN_TRANSMOG_S`, `ERR_LEARN_WARBAND_SCENE_S` met live, write in the Result `<KEY>: link` or `<KEY>: plain`, with the client; a line never met stays unrecorded (Forever may never fire the collection adds, OVR-12). **Fail:** a key whose name arrives plain while its Preview shows green (record it; it becomes a `PLAIN_SLOTS` change). |
| Clients | both |

### TS-3 (P2, DEFERRED) — older strings' plain-text slots preview in link green too

Carried from 2026-12-14 TS-5, unchanged.

| Field | Value |
|---|---|
| Closes | the R7 shape on strings that predate the 2.0.0 release: Reputation's faction name, Experience's creature name, `ERR_ZONE_EXPLORED_XP`'s zone, the `_OTHER` strings' player names, Money's coin string |
| Why deferred | The strings are older than `2.0.0-release` and unchanged by this release, so under the owner's request they wait for the owner. `PLAIN_SLOTS` is the mechanism; each key is a data change, best taken once TS-2's record shows how the client passes names. |
| Fix kind | **data**, **smoke** |
| Clients | both |

## Claude's calls on the open decisions

No question was asked; the run lead's instruction is to decide and record.

- **Which rows to take now:** TS-1 and TS-2 (both on features changed since `2.0.0-release`); TS-3 deferred.
- **Scenario names and state words:** none. No test mode, no simulator.
- **Smoke IDs:** TEST-11 (TS-1), TEST-12 (TS-2), the next free TEST numbers. Both are written "on both
  clients" (PANEL-30's form), so no FOREVER row is added; the WoW Forever section's index names them.
- **Where TS-1's cases live:** `tests/test_window_tab.lua`, the suite that owns the fade's live-mode
  helpers, not `tests/test_skin_preview.lua`, so the kit's fade mode is switched and put back in one place.
- **The console report's marker:** not a finding (02, the standards check). The console is the library's
  debug-logging surface and the report labels itself in its first line and in every line's `Test` tag.
  The 2026-12-09 and 2026-12-14 bundles made the same call; the owner may overrule it, in which case it is
  a standard question (whether a frameless addon's console report is a "one-shot preview drawn on a
  window"), not a local patch.

## Considered and not proposed

- **A fade on an own display.** PrettyChat has none (FF-2's recorded call C8).
- **A Forever-only row for TS-1.** FOREVER-20 already runs the fade on the WoW Forever skin; TEST-11 is
  written for both clients.
- **A folded-marker or locked-grip row (F8, F9).** No mode to mark; the console is not lockable; RV-133
  and RV-135 already read both.
- **A case for the copy window's fade (F5).** The library owns it and pins it in its suite; DIAG-33 reads it.

## Trade-offs

| Trade-off | Choice and why |
|---|---|
| One data set against many states | No data change: the release added none, and the states are the player's own settings and clicks. |
| Overflow without noise | Not applicable: the console scrolls; nothing PrettyChat lays out fills or overflows. |
| Determinism | Kept: constants and a static table; the fade cases step the ramp by `W.FadeStep`, never by wall time. |
| A scenario against a suite case | No scenario (no event to replay). TS-1 is two cheap cases and one smoke row. |
| Per-client scenarios | Not applicable. |
| Test churn | TS-1 adds two cases (badge and `docs/test-cases.md` regenerate once); TS-2 adds a smoke row only. |

## Side findings (reported, left alone)

- **Still open from 2026-12-14: the report says nothing about a closed visibility gate.** `PrettyChat:Test`
  writes the stood-down line when Enable PrettyChat is off (`modules/Override.lua:810-812`) but no line when
  General visibility is Never, Only in combat or Only out of combat, while the Categories gate notice does
  say so. A behavior call for the owner, not test data.
- **TEST-9 signed without its record.** The owner-marked pass of 2026-12-16 left TEST-9's recording step
  empty; TS-2 moves the record to its own row rather than editing a signed-off one.

## Upstream items

- **Library:** none. The fader's report reveal (`DebugLogDiagnostics.lua:646`) and the logical `IsShown`
  behave as the addon needs; TS-1 pins the pairing from this side.
- **Standard:** none filed. The console-report marker call above is recorded for the owner.

## Deferred carry-overs

- **2026-12-14 TS-5** (older strings' plain slots), now TS-3 here, deferred for the same reason.
- Nothing from 2026-12-09.
