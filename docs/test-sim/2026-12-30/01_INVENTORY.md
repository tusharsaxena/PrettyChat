# Test and sim mode re-look: 01 Inventory (2026-12-30)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.1.0), the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `193edd6`.

**Scope.** Everything since the last re-look (`docs/test-sim/2026-12-26/`, run at `9e3d3ec`), plus what the earlier
bundles left open. The whole-addon inventory is carried from the 2026-12-09, 12-14, 12-16 and 12-26 bundles, and its
code (`PrettyChat:Test`, `NS.RenderSample`, the Preview, the quiet sample) was read again.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.153.1** (2026-12-30), from the sibling checkout, clean and at `origin/master` (`2a41941`). `preview-mode` changed since v2.142.0 only in who runs this re-look and when; nothing about previews moved. |
| Vendored LibKa0s | **v1.150.0**. Sim 9, Timeline 3, Panel 14, Render 9. No simulator here, so the host contract H1 to H10 binds nothing. |
| Clients | `retail+forever`; TOC `120107, 16001`, unchanged. |
| Last release answer | `docs/automated-tests/20261226-134644/ANALYSIS.md`: Current. |

## What changed since 2026-12-26

| Commit | Change | Touches a preview? | Covered by |
|---|---|---|---|
| `ba052b9` | **Tool window scale**: the console, copy window and skin picker resize | yes: the console the report and the sample draw in | `tests/test_window_tab.lua` (the open console resizes), PANEL-33 (passed) |
| `da6ca18` | its tooltip names the three windows | no | `tests/test_window_tab.lua`, PANEL-35 (no result yet) |
| `05a55d6`, `a5d383f` | the seed reference moved to 12.1.7.71586 and 1.60.1.71619 | no: all 94 rewritten strings kept their text on both clients | `docs/seed-research/2026-12-30-retail/`, `2026-12-30-forever/` |

## 1.1 What the addon draws

PrettyChat is frameless: it rewrites chat strings and draws no positionable display. Its previews are:

- **P1, the Test report**: `/pc test`, **Test messages**, **Test this category**, in the debug console.
- **P2, the Categories Preview** and the list's hover tooltip, per message.
- **P3, the skin picker's eye**: the same sample in the console, with no header.

All three render through `NS.RenderSample(fmt, globalName)`.

| # | Feature or state | What the player meets |
|---|---|---|
| T1 | a console at a scale other than 1 | the report larger or smaller |
| T2 | a name or a sum of money in a line (Money, Reputation, Experience, Honor, the zone in `ERR_ZONE_EXPLORED_XP`, another player's loot and crafts) | plain text in the color the format sets |
| T3 | the report while General visibility is Never, Only in combat or Only out of combat | messages not rewritten just now |

T2 and T3 are old: T2 was carried since 2026-12-14 (TS-5), T3 noted as a side finding since then.

**Event-driven features added:** none.

## 1.2 Test and sim data

Both discovery commands were run. Nothing new.

- **A, B, C. Test mode, unlock preview, simulator:** none (`preview-mode`, *Utility addons with no positionable
  display: N/A*); `tests/test_menu_sim_scope.lua` fails if a simulator arrives without its tests.
- **D. One-shot previews:** P1 to P3. The data is `CLASS_SAMPLE`, `TYPE_SAMPLE` and `PLAIN_SLOTS`
  (`modules/Override.lua:543-568` at `193edd6`), constant and the same on every call.
- **E. People:** none; the placeholder is one bare word.
- **F. Suites:** `test_render`, `test_defaults`, `test_override_report`, `test_panel_categories`, `test_skin_preview`,
  `test_skin_picker`, `test_window_tab`, `test_disabled`, `test_sample_names`, and four scenarios in `tests/perf.lua`.
- **G. Smoke rows:** TEST-1 to TEST-16, FOREVER-9, -15, -16, -18. No result yet on TEST-1, TEST-3, TEST-7 and
  FOREVER-9.
- **H. Docs:** `docs/settings-panel.md`, `docs/debug.md`, `docs/testing.md`, `docs/module-map.md`, the README's Usage.

## 1.4 The client split

One path and one data set for both clients. No preview names an item, spell or other game id: the strings are the ones
the running client holds. All 94 exist on both builds with the same text (seed bundles above), so a slot index is right
on both.

## 1.5 Secret values and combat

No game value reaches a preview, so no secret can. Writing the report is allowed in combat (console lines are not
protected), and the stand-down stops a fill (`tests/test_disabled.lua`, TEST-15).

## 1.7 The baseline

On `193edd6`: luacheck 0 warnings / 0 errors in 77 files; 785 passed, 0 failed, 1 skipped on Retail and on Forever.
