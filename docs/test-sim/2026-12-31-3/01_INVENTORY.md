# Test and sim mode re-look: 01 Inventory (2026-12-31, third run)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.2.0), the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `cdc54dd`.

**Scope.** Everything since the last re-look (`docs/test-sim/2026-12-31-2/`, committed at `796a8c0`). The whole-addon
inventory is carried from that bundle and the ones before it. The login's route to the first-run skin picker, which is
the only code that changed, was read again.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.154.0** (2026-12-31), from the sibling checkout, clean and at `origin/master` (`e0d5927`): the same commit as the last bundle. |
| Vendored LibKa0s | **v1.152.0**, unchanged. No simulator here, so the host contract H1 to H10 binds nothing. |
| Clients | `retail+forever`; TOC `120107, 16001`, unchanged. |
| Last release answer | `docs/automated-tests/20261226-134644/ANALYSIS.md`: Current. |

## What changed since the last re-look

| Commit | Change | Touches a preview? | Covered by |
|---|---|---|---|
| `b7c3297` | PC-120: both login routes to the first-run picker return at once while the addon is switched off | only which logins ask for the picker that holds P3; what the eye draws is the same | `tests/test_disabled.lua` (4d, 4e), `tests/test_skin_picker.lua`, STATE-9 (no result yet) |
| `32bf067` | the docs say the Preview changes on Enter or Okay, never while typing | no: words only, and they match the code | - |

Nothing changed under `modules/`, `settings/`, `defaults/`, `locales/`, `libs/` or in the TOC.

## 1.1 What the addon draws

PrettyChat is frameless. Its previews are **P1**, the Test report; **P2**, the Categories Preview and the list's hover
tooltip; and **P3**, the skin picker's eye. All three render through `NS.RenderSample(fmt, globalName)`.

| # | Feature or state | What the player meets |
|---|---|---|
| X1 | login with the addon on, picker not yet seen | the picker a few seconds after login, its eye drawing the sample |
| X2 | login with the addon off | no picker, no console, no sample, as before; now nothing is stored either |

**Event-driven features added:** none.

## 1.2 Test and sim data

Both discovery commands were run. No new test or sample data.

- **A, B, C. Test mode, unlock preview, simulator:** none (`preview-mode`, *Utility addons with no positionable
  display: N/A*); `tests/test_menu_sim_scope.lua` fails if a simulator arrives without its tests.
- **D. One-shot previews:** P1 to P3, on constant data (`modules/Override.lua`).
- **E. People:** none; the placeholder is one bare word (`tests/test_sample_names.lua`).
- **F. Suites:** those of the last bundle, plus `disabled/4d` and `disabled/4e`.
- **G. Smoke rows:** TEST-1 to TEST-18, FOREVER-9, -15, -16, -18, PANEL-15, PANEL-16, and STATE-9 for X2.
- **H. Docs:** `docs/settings-panel.md`, `docs/debug.md`, `docs/testing.md`, `docs/module-map.md`,
  `docs/common-tasks.md`, the README's Usage.

## 1.4 The client split

One path and one data set for both clients, unchanged. No preview names a game id.

## 1.5 Secret values and combat

Unchanged: no game value reaches a preview, so no secret can. The login's picker still waits out combat
(`tests/test_skin_picker.lua`).

## 1.7 The baseline

On `cdc54dd`: luacheck 0 warnings / 0 errors in 77 files; 820 passed, 0 failed, 1 skipped on Retail and on Forever,
serial and with 4 jobs; seed tests 21 passed.
