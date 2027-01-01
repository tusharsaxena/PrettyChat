# Test and sim mode re-look: 01 Inventory (2026-12-31)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.1.1), the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `59c3d66`.

**Scope.** Everything since the last re-look (`docs/test-sim/2026-12-30/`, committed at `6220796`), and what it left
open. The whole-addon inventory is carried from that bundle and the ones before it. The preview code
(`PrettyChat:Test`, `NS.RenderSample`, the Categories Preview, the quiet sample) was read again.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.153.1** (2026-12-30), from the sibling checkout, clean and at `origin/master` (`2a41941`): the version the last bundle used, so `preview-mode` has not moved. |
| Vendored LibKa0s | **v1.151.1**. Since v1.150.0 the library changed only its save box and the options code around it; Sim, Timeline, Panel and Render did not change. No simulator here, so the host contract H1 to H10 binds nothing. |
| Clients | `retail+forever`; TOC `120107, 16001`, unchanged. |
| Last release answer | `docs/automated-tests/20261226-134644/ANALYSIS.md`: Current. |

## What changed since 2026-12-30

| Commit | Change | Touches a preview? | Covered by |
|---|---|---|---|
| `aa33b57` | **New** is a save box: text is stored on Enter or Save, and stays in the box unsaved until then | yes: the Preview beside it | `tests/test_save_boxes.lua`, PANEL-36, PANEL-37 (no result yet) |
| `75fb7f5` | the Test report names General visibility (TS-2 of the last bundle) | yes: one more line | `tests/test_override_report.lua` (two cases), TEST-18 (no result yet) |
| `eec0e75` | the Misc tab reads Discoveries; the report's header keeps *Category: Misc* | yes: the "is off" line | `tests/test_panel_categories.lua`, PANEL-40 (no result yet) |
| `5ff385b` | a category's Enable grays while the addon is off | no: the Preview still renders | `tests/test_panel_categories.lua`, PANEL-39 (no result yet) |
| `2516769` | the first-run picker, whose eye writes the sample, opens a few seconds after login | yes: when the sample is written | `tests/test_skin_picker.lua`, SKIN-36 (no result yet) |
| `938802e`, `51f3cd6`, `935fe4e` | debug lines and two diagnostics sections | no | the debug coverage bundles |

No default format, conversion, sample value or `PLAIN_SLOTS` entry changed.

## 1.1 What the addon draws

PrettyChat is frameless. Its previews are **P1**, the Test report; **P2**, the Categories Preview and the list's hover
tooltip; and **P3**, the skin picker's eye. All three render through `NS.RenderSample(fmt, globalName)`.

| # | Feature or state | What the player meets |
|---|---|---|
| V1 | the Preview after a save, by Enter or the Save button | the stored wording |
| V2 | the Preview while New holds unsaved text | the stored wording still, beside an orange box |
| V3 | the report while General visibility holds messages back | the Categories page's own sentence |
| V4 | the report on Discoveries with its Enable off | *Enable Discoveries is off* under *Category: Misc* |
| V5 | the first-run picker's sample | the console filling some seconds after the world loads |

**Event-driven features added:** none that a scenario could play.

## 1.2 Test and sim data

Both discovery commands were run. Nothing new.

- **A, B, C. Test mode, unlock preview, simulator:** none (`preview-mode`, *Utility addons with no positionable
  display: N/A*); `tests/test_menu_sim_scope.lua` fails if a simulator arrives without its tests.
- **D. One-shot previews:** P1 to P3, on constant data (`modules/Override.lua`).
- **E. People:** none; the placeholder is one bare word (`tests/test_sample_names.lua`).
- **F. Suites:** those of the last bundle, and `test_save_boxes`.
- **G. Smoke rows:** TEST-1 to TEST-18, FOREVER-9, -15, -16, -18. No result yet on TEST-1, -3, -7, -17, -18 and
  FOREVER-9.
- **H. Docs:** `docs/settings-panel.md`, `docs/debug.md`, `docs/testing.md`, `docs/module-map.md`, the README's Usage.

## 1.4 The client split

One path and one data set for both clients, unchanged. No preview names a game id.

## 1.5 Secret values and combat

No game value reaches a preview, so no secret can. The report may be written in combat, and the stand-down stops a fill
(`tests/test_disabled.lua`, TEST-15). The picker waits out combat (`tests/test_skin_picker.lua`).

## 1.7 The baseline

On `59c3d66`: luacheck 0 warnings / 0 errors in 79 files; 831 passed, 0 failed, 1 skipped on Retail and on Forever.
