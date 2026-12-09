# 04 Execution plan

The plan has one commit per adopted candidate, in the order they landed. All three come after the re-vendor commit `cb13b3d`. Each commit is gated by `ka0s-bounded luacheck .` at 0/0, `ka0s-bounded lua tests/run.lua` green under both `KA0S_KIT_CLIENT` profiles, `python3 -m pytest -q tools/seeds`, the 1500-line cap, and `docs/test-cases.md` plus the README badge wherever the count moves. Line endings follow `git check-attr eol` (CRLF here).

## B1: `O.RefuseInCombat` on the reset popups (`5aab0e3`)

- **Files:** `settings/Panel.lua` (a `refused(subject)` helper over `H.RefuseInCombat`, asked at the top of `ConfirmResetAll` and `ConfirmResetCategories` before `StaticPopup_Show`, and at the top of both `OnAccept` bodies). Docs: `docs/settings-panel.md`, `docs/ARCHITECTURE.md`, `docs/debug.md` (the `Cfg` lines) and `docs/smoke-tests.md` (RESET-14).
- **Characterization test first:** `tests/test_panel.lua`, *the two reset popups refuse in combat, on the press and on the accept*. It was red before the change (`in combat neither press shows its popup (expected 2, got 4)`).
- **The proving assertion:** with `InCombatLockdown` true, neither press adds to `_popupsShown`, and neither accept changes `Loot.enabled`. The library's own notice prints exactly once, in its own words (`settings are locked during combat`). With `InCombatLockdown` false again, the accept resets. The out-of-combat bytes are held by the existing cases: *Reset all asks for confirmation instead of resetting immediately*, *the two reset popups are registered on first use, never at load (PCS-4)*, and the launcher's *a hidden minimap button survives the General page's real Defaults button*.
- **Subjects:** `("defaults", "General")` and `("defaults", Schema.CATEGORY_PAGE)`, so the `Cfg` line reads like the library's own Defaults refusal. A display-text subject (`"all settings"`) was rejected by the locale gate, and the page key is an identifier.
- **Boundary:** one commit, 734 tests.

## B2: the OptionsFlow 4 page walk (`744be8d`)

- **Files:** new `tests/test_flow_report.lua`, wired into `tests/run.lua` after `test_panel_categories`; `docs/testing.md`, `docs/module-map.md`.
- **The test is the change.** No source moves. The suite was first run during the re-vendor as the 3g check (01_DELTA *OptionsFlow 4 stray-row check*), set aside so the re-vendor commit carried no adoption, and landed here.
- **The proving assertions:** a non-vacuity case renders one synthetic stray row into the General ctx and gets exactly one report naming `probe.b` and `First`, which proves the env recorder reaches the library. The walk then shows General, Categories and Profiles, clicks every tab (at least 10), and gets zero reports.
- **Boundary:** one commit, 736 tests.

## B3: `docs/settings-rework/` in the Documentation map (`98f61b3`)

- **Files:** `docs/ARCHITECTURE.md`, the *Documentation map* out-of-scope sentence.
- **No test:** docs only, gated by the full suite (the kit's prose and doc-structure gates read the file).
- **Boundary:** one commit, 736 tests.
