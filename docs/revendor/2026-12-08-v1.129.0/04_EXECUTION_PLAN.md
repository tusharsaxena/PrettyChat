# 04 Execution plan

One commit per adopted candidate, each gated on `ka0s-bounded luacheck .` 0/0 and `ka0s-bounded lua tests/run.lua` green under both kit profiles (`KA0S_KIT_CLIENT=forever` too) plus `python3 -m pytest -q tools/seeds`.

## B1 Slash `isPerfHeld` (PCS-10)

- Files: `settings/Slash.lua` (descriptor field), `tests/test_disabled.lua`, `docs/slash-dispatch.md`, `docs/testing.md`.
- Test first: *disabled/7: under the perf hold alone a feature verb prints the perf line and reaches no write seam*, seen red before the field (`/pc test` ran its report), plus *with both holds taken the disabled line wins*.
- Proof: exactly one line containing `Sl:PerfHeldLine()`, the line pinned to `PERF_HELD_LINE` with `assertLibraryConstant`, no `DisabledLine` match, zero `Schema.Set`.
- No smoke row: production takes no perf hold (performance-§12), so nothing a player sees changes.

## B2 `O.SkinNoticeArm` (PCS-25)

- Files: `core/SkinSetup.lua` (the `NOTICE_RETRY` block deleted; the handle built on the first ask; `NS.CancelSkinNoticeRetry` is its `Cancel`), `tests/test_surface_parity.lua` (the live-only reason), `core/LifecycleSetup.lua` (comment), `docs/performance-sweep.md` (sweep re-taken), `docs/performance.md`, `docs/ARCHITECTURE.md`, `docs/smoke-tests.md`.
- Characterization first, green before and after: three *Skin notice* cases in `tests/test_skinsetup.lua` (one retry for repeated asks and a retry that asks again in combat and stops after it; a stood-down ask recording a claimed notice and arming nothing; the library-absent answer). `disabled/4b` (the stand-down cancel) still holds.
- Smoke: STATE-8 (the notice waits out combat and shows once), STATE-7 owed again.

## B3 `O.TextRow{gapBelow}`

- Files: `settings/Panel.lua` (the Categories footnote), `tests/test_panel_categories.lua`, `docs/settings-panel.md`.
- Characterization first, green before and after: the kit's `flushNotes` over the Loot tab answers 0, and exactly one library spacer of `ROW_VSPACER` follows the footnote (red under a doubled or dropped gap).
- No new smoke row: the same 8 px; PANEL-10 and RV-129 cover the page.
