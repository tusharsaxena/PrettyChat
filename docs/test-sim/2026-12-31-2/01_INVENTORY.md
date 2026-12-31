# Test and sim mode re-look: 01 Inventory (2026-12-31, second run)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.2.0), the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `caffd11`.

**Scope.** Everything since the last re-look (`docs/test-sim/2026-12-31/`, committed at `3d295fa`). The whole-addon
inventory is carried from that bundle and the ones before it. The Categories editor, which is what changed, was read
again.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.154.0** (2026-12-31), from the sibling checkout, clean and at `origin/master` (`e0d5927`). `preview-mode` is unchanged since v2.153.1; the new rule is the save box (`options-ui-§36`), which is not for settings pages. |
| Vendored LibKa0s | **v1.152.0**. Since v1.151.1 the diff touches only the save box and the options code around it; Sim did not change. No simulator here, so the host contract H1 to H10 binds nothing. |
| Clients | `retail+forever`; TOC `120107, 16001`, unchanged. |
| Last release answer | `docs/automated-tests/20261226-134644/ANALYSIS.md`: Current. |

## What changed since the last re-look

| Commit | Change | Touches a preview? | Covered by |
|---|---|---|---|
| `aedc352` | **New** is AceGUI's own box again: text is stored on Enter or its Okay button; a refused text snaps back to the stored format | yes: the Preview beside it | `tests/test_panel_categories.lua`, PANEL-16 (passed), SLASH-9, -11 (no result yet) |
| `aedc352` | `tests/test_save_boxes.lua`, PANEL-36 and PANEL-37 left with the save box | yes: they held row V2 of the last bundle | nothing, until this run |
| `aedc352` | the string list's rows are built once per category | no: the hover still renders its sample when hovered | `tests/test_panel_categories.lua` |
| `0fa5267` | the README says when the Preview shows the result (PC-119) | no: words only | - |

## 1.1 What the addon draws

PrettyChat is frameless. Its previews are **P1**, the Test report; **P2**, the Categories Preview and the list's hover
tooltip; and **P3**, the skin picker's eye. All three render through `NS.RenderSample(fmt, globalName)`.

| # | Feature or state | What the player meets |
|---|---|---|
| W1 | the Preview after Enter or Okay | the new stored wording |
| W2 | the Preview while New holds text not yet stored | the stored wording still |
| W3 | New after a refused text | the stored format back in the box |

W1 and W2 are V1 and V2 of the last bundle, on the plain box. V3 to V5 there did not change and are carried.

**Event-driven features added:** none.

## 1.2 Test and sim data

Both discovery commands were run. No new test or sample data.

- **A, B, C. Test mode, unlock preview, simulator:** none (`preview-mode`, *Utility addons with no positionable
  display: N/A*); `tests/test_menu_sim_scope.lua` fails if a simulator arrives without its tests.
- **D. One-shot previews:** P1 to P3, on constant data (`modules/Override.lua`).
- **E. People:** none; the placeholder is one bare word (`tests/test_sample_names.lua`).
- **F. Suites:** those of the last bundle, without `test_save_boxes`.
- **G. Smoke rows:** TEST-1 to TEST-18, FOREVER-9, -15, -16, -18, PANEL-15, PANEL-16.
- **H. Docs:** `docs/settings-panel.md`, `docs/debug.md`, `docs/testing.md`, `docs/module-map.md`, the README's Usage.

## 1.4 The client split

One path and one data set for both clients, unchanged. No preview names a game id.

## 1.5 Secret values and combat

Unchanged: no game value reaches a preview, so no secret can.

## 1.7 The baseline

On `caffd11`: luacheck 0 warnings / 0 errors in 77 files; 818 passed, 0 failed, 1 skipped on Retail and on Forever,
serial and with 4 jobs; seed tests 21 passed.
