# 04 — Technical design (Ka0s Pretty Chat)

**Run date:** 2026-12-08 · **Standard:** v2.127.0 · Keyed to the IDs in `02_DEVIATIONS.md`.

Nine roots need a change in the repo. Three are Info and need nothing, or need only an issue comment
(PC-76, PC-106, PC-114). One code change matters to a player, PC-107. Everything else is documentation,
test or latent.

**On adoption declines (owner's standing instruction, 2026-12-08).** Do not file a GitHub issue for any
LibKa0s-major adoption that a remediation declines. Record each decline in the one place that already
collates them: `docs/ARCHITECTURE.md` → `## External dependencies` (`:506`). It already names Compat,
Bus and Perf as declined, along with the majors with no subject here. The existing closed decline issues
(#11, #12, #13, #16, #17) stay as they are. No new one is opened. This plan's PC-112 option (b) is
written that way: it suggests a library change without filing an issue from this repo.

---

## PC-107 — the skin-notice retry must be cancelable (`slash-commands-§7`)

**Files:** `core/SkinSetup.lua`, `modules/Override.lua` (where `NS.StandDown` lives) or
`core/LifecycleSetup.lua`, and `tests/test_disabled.lua`.

**Shape:**
- Replace `noticeWaiting` and `_G.C_Timer.After(NOTICE_RETRY, …)` with a file-local handle:
  `noticeTimer = C_Timer.NewTimer(NOTICE_RETRY, function() noticeTimer = nil; NS.MaybeShowSkinNotice() end)`.
  Guard it the same way the current code guards `C_Timer.After`, which covers clients or mocks without
  `NewTimer`.
- Publish `NS.CancelSkinNoticeRetry()`, which runs `if noticeTimer then noticeTimer:Cancel(); noticeTimer = nil end`.
  Call it first thing in the Lifecycle `standDown` arm, the one place every hold's stand-down passes.
- Do not re-arm on stand-up. The stand-up path already calls `NS.MaybeShowSkinPicker()`
  (`core/PrettyChat.lua:111`), so the next ask happens there, which `slash-commands-§7` calls "stand-up
  applies what it skipped".

**Alternative.** Ask on combat end instead of polling: arm a one-shot `PLAYER_REGEN_ENABLED` on a private
frame and unregister it at stand-down. This adds a second boundary registration, which interacts with the
`events-frames-taint-§1` boundary-watcher carve-out (one watcher). The timer handle is simpler and keeps
the `performance-§12` ruling of 2026-11-06 intact, so prefer it.

**Test.** In `tests/test_disabled.lua`, add a case beside step 4:
- Make `InCombatLockdown()` answer true so the library returns `"combat"`.
- Call `NS.MaybeShowSkinNotice()` and assert one timer is armed (`#i.env.__timers == 1`). The kit's mock
  must record `NewTimer`; if it records only `After`, extend `tests/wow_mock.lua` thinly or ask upstream.
- Disable through `Schema.Set("General.enabled", false)` and assert `#i.env.__timers == 0`.
- Advance the mock clock and assert zero writes to `db.global.skinNotice`.
- Carry a `-- red under:` comment that names the reverted `C_Timer.After`.

**Risk.** Low. The notice is library-claimed and idempotent. A canceled retry only defers the notice to
the next stand-up or login.

**Docs.**
- `docs/performance-sweep.md`: re-take the block, because the grep then returns `NewTimer`. The pattern
  `C_Timer` still matches.
- `docs/ARCHITECTURE.md` `## The disabled state is total`: add one line naming the retry's cancellation.
- The `performance-§12` row's Decided cell: add the re-check date.

## PC-108 — name `db.global.skinNotice` (`architecture-§5`, `documentation-§3`)

**Files:** `docs/ARCHITECTURE.md:180` and `docs/schema.md`.

**Shape:**
- Replace "Named non-setting state (architecture-§5): none." with one naming sentence. The storage key is
  `db.global.skinNotice`, a number holding the notice version recorded account-wide. The owner module is
  `core/SkinSetup.lua`. The writers are `noticeStore.set`, called only by `LibKa0s-Options-1.0`'s
  `O.SkinNotice`, which is a vendored library's write into a store the addon hands it.
- Keep the rest of the paragraph and drop its clause "No vendored library is handed an addon table to
  write into".
- In `docs/schema.md`, add the key to the shape table and to the persisted-tree block
  (`PrettyChatDB.global.skinNotice`), with "no default; absent until the notice is seen or claimed".
- No register row is needed.

## PC-109 — complete the Conditional table (`documentation-§3`)

**File:** `docs/ARCHITECTURE.md:379-388`.

Add three rows:
- `known-limitations.md` | Not applicable | `## Known Limitations` is under ~60 lines (12 as measured on 2026-12-08)
- `taint.md` | Not applicable | `## Taint Notes` is under ~60 lines (8 as measured on 2026-12-08)
- `forever-probes.md` | Not applicable | Clients includes Forever, but PrettyChat carries no unanswered Forever probe

Reword the `midnight-quirks.md` trigger to "Clients value `Retail · Forever` includes Retail
(client-quirks-§1)". `tests/test_doc_structure.lua` may pin the map, so run the suite after the edit.

## PC-110 — retire the `options-ui-§15` register row (`audit-review-history`)

**File:** `docs/ARCHITECTURE.md:435`.

Delete the row. Under the retired notes, add a dated bullet: "**Retired on <date>** — `options-ui-§15`
`[Test]` lead button: the standard now names the composer's `leadButton` as the home of a one-shot act
(`options-ui-§15`, the Test mode and *extra* bullets). PC-110."

No code change. `MASTER_SPEC.leadButton` stays.

## PC-111 — finish step 7 of the conformance suite (`slash-commands-§7`)

**File:** `tests/test_disabled.lua`.

Add two cases after `:380`:
- **perf hold alone.**
  - Set up: `enable(i)`, then `i.NS.Lifecycle:Hold(i.NS.HOLD_PERF)`.
  - Act: `say(i, "test")`.
  - Assert exactly one line, equal to `Not available during a performance capture.`, with no match on
    `DisabledLine()` and zero `Schema.Set` calls.
  - Clean up: `Release` the hold.
  - The suite pins the string itself, because no library constant carries it.
- **skin while disabled.**
  - Act: `disable(i)`, then `say(i, "skin")`.
  - Assert exactly one line matching `DisabledLine()`, no picker shown, and zero writes.

Each case carries a `-- red under:` comment. The red-under for the first is listing `test` in `liveVerbs`,
or the dispatcher choosing the disabled line from a bare stood-down check. The red-under for the second
is listing `skin` in `liveVerbs`.

## PC-112 — no host hook on the pooled scroll frame (`options-ui-§19`)

**File:** `settings/Panel.lua:600-635`.

**Option (a), preferred.** Create one addon-owned, invisible `Frame` parented to `ctx.body` and anchored
`SetAllPoints(ctx.body)`. Store it on `ctx` as `ctx.__pcFitProbe`. Put the hook on that frame with
`SetScript("OnSizeChanged", function() fitTree(ctx) end)`, which is safe because the frame is ours. Since
the page scroll fills the body, it sees the same resize. The `C_Timer.After(0, …)` first-render pass stays.
Remove `ctx.__pcTreeHooked`.

**Option (b).** A library-side page-resize callback on `O.EnsureScroll`. That is a LibKa0s change. Raise
it in the library's own planning, not as a PrettyChat issue.

**Test.** `tests/test_panel_categories.lua` already pins the fit, with a red-under at `:305`. Extend it to
assert that no `HookScript` lands on `ctx.scroll.frame`. The mock can record HookScript calls on frames.

## PC-104 — doc and comment sync (`documentation-§5`)

One `/dev-copilot:sync-docs` pass covers all five items. The exact wording is in `02_DEVIATIONS.md`.
- `tests/run.lua:109` and `:119-120`. Prefer rule-shaped wording ("the kit's since revision 25") with no
  vendored-revision number and no ordinal count of gates. Close issue #25 against the commit.
- `docs/ARCHITECTURE.md:506`: sounds prune.
- `docs/ARCHITECTURE.md:519`: CRLF carve-outs.
- `docs/testing.md:288`: perf row.
- The chunk count at `docs/ARCHITECTURE.md:429` and `:497-498` and `.pkgmeta:32`: use a rule or a dated
  count. A rule is better, since a regeneration can change the count again. Editing the register row's
  *What differs* cell is a factual correction, not a new decision.

## PC-105 — slim the hub (`documentation-§3`)

- Move `## Skins` (`:231-324`) into a new Tier 3 `docs/skins.md`. Register it under
  `### Addon-specific`. Leave a 3–5-line summary and one link.
- Collapse the two retired-row blocks (`:437-453`) to one line each, citing the retiring bundle.
- Move the audit-history paragraph (`:351-358`) out of `## Documentation map`. It describes stores, not
  docs.
- Target about 400 lines. Do this after PC-108/109/110 so their edits land first.

## PC-113 — date or rule-ify the counts (`documentation-§6`)

In the same sync-docs pass, walk E13's 80 candidates. For each undated count of the repo's own tree,
add "as measured on <date>", restate it as a rule, or name the members. The confirmed four go first:
- `ARCHITECTURE.md:7`
- `:381`
- `slash-dispatch.md:70`
- `testing.md:72`

Counts that are dated or that name their members stay as they are.

## Info items

- **PC-76.** Run the full runner at the next release. If `tests/test_override.lua` is still at or above
  1000 then, peel it before a third band release (anti-pattern #53).
- **PC-106.** Comment on #8 and relabel it `state:done`. This edits an existing issue and files no new one.
- **PC-114.** A note for the standards owner only. No change here.

## Ordering constraints

- PC-107 first. It is the only player-reachable defect, and its test gives the suite a timer
  assertion PC-111's cases can reuse.
- PC-111 next, in the same file.
- PC-112 is independent.
- The documentation work (PC-108, 109, 110, 104, 113, then 105) goes last. Hub edits should land in one
  pass, so PC-105's move does not invalidate the line references the earlier items fix.
- Re-run lint, both kit profiles and `pytest -q tools/seeds` before each commit (the green gate in
  `CLAUDE.md`).
