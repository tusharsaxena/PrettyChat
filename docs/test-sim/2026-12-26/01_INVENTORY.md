# Test and sim mode re-look — 01 Inventory (2026-12-26)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0, the installed plugin), run on branch
`feat/2026-12-26-release` at `9e3d3ec`, read-only on addon code. The owner asked on 2026-12-26 to
"regenerate test/sim mode data for all addons in the roster" ahead of a release of every addon.

**Scope.** What changed since the last deep re-look (`docs/test-sim/2026-12-16/`, executed 2026-12-17 as
TS2-1 and TS2-2) and the 2.1.0 release answer (`docs/automated-tests/20261217-221938/ANALYSIS.md`,
**Refreshed**): every commit from `08e4028` (2026-12-17) to `HEAD` touching `core/`, `modules/`,
`settings/`, `defaults/` or `locales/`, plus what earlier bundles left open. The whole-addon inventory is
carried by reference from the 2026-12-09, 2026-12-14 and 2026-12-16 bundles and re-checked for fidelity.

## Inputs

| Input | Value |
|---|---|
| Standard | **v2.142.0** (2026-12-26). The sibling `../WowAddonStandards` checkout is clean and its HEAD (`10ff37b`) equals `git ls-remote origin master`, so it stood in for the fetch. Section files found through the Sections list. Read whole: preview-mode (changed since v2.134.0 only by the Search Master rename, `b72fee3`). |
| Vendored LibKa0s | **v1.142.0**. `libs/LibKa0s/Sim.lua` minor 9; Sim document `docs/api/Sim/version-9.3.13.8-docs.md` at the tag. No simulator, so H1 to H10 bind nothing; *Sample characters* and its *type-class placeholder* paragraph read for the format preview's bare word. |
| Clients | `retail+forever`. TOC `## Interface: 120107, 16001`, unchanged since `1c15e0b` (2026-12-10). |
| Documented deviations | No row added or changed that bears on a preview (the `docs/ARCHITECTURE.md` diff since 2026-12-17 is module-map prose: the launcher's skin entry, `NS.CancelSample` / `NS.SamplePending`). |
| Last release answer | `docs/automated-tests/20261217-221938/ANALYSIS.md`: **Refreshed** (2.1.0). |
| Last deep re-look | `docs/test-sim/2026-12-16/`: TS-1 and TS-2 landed; TEST-11 and TEST-12 owner-marked pass (2026-12-17). **TS-3 Deferred** (older strings' plain-text slots), carried below. |

## What changed since 2026-12-17

| Commit(s) | Change | Touches a preview? | Covered by |
|---|---|---|---|
| `352b8c6` STEP, `f84956d` review | **the Test report** (`/pc test`, Test messages, Test this category) **fills the console 50 lines a step** (`stepReports = true`, `core/DebugLogSetup.lua:244-251`): header and chat pointer in the click's frame, the rest through LibKa0s-Stepper-1.0, the pointer reading "N to come" while lines remain. **The picker eye's quiet sample** fills on its own stepper (`settings/Panel.lua:254-268`); Copy, a report and diagnostics drain it first (`:236-252`); Clear and the stand-down cancel both (`core/DebugLogSetup.lua:251`, `modules/Override.lua:336-339`) | **yes: both one-shot previews' write path** | `tests/test_disabled.lua:273` (4c), `tests/test_panel.lua` (header alone in the click's frame), `tests/test_skin_preview.lua:53,99,239` (no sample line in the picker's frame; Copy drains first), `tests/test_skin_picker.lua:97-100`, `tests/test_window_tab.lua:204,224` (updated to run the fill out), `tests/perf.lua` reportTest/reportTestFill/sampleQuiet/sampleQuietFill; smoke TEST-13 to TEST-16 |
| `3a14dd5` CACHE + GC | a string select in Categories redraws the editor pane alone (Original / New / **Preview** / Reset), keeping strip, Enable row and list | **yes: the Categories Preview line is rebuilt on select** | `tests/test_panel_categories.lua:1082` (the new editor edits the selected string and the refresher reaches it), `:409`, `:459`, `:634`; smoke PANEL-31 |
| `f84956d` review | `[TIMING]` lines for the Categories page's open, tab click and string select | debug output | `tests/test_panel_categories.lua:1116`, PANEL-32 |
| re-vendors v1.137.0 to v1.142.0; `69e010b` launcher *Open skin selector* entry | library and launcher | the entry runs `/pc skin`'s `NS.RunSkinVerb`, so the eye's preview is one more route in | `tests/test_launcher_skin_entry.lua:41,51` |
| SD-FIN-10, README, REL | docs | no | — |

## 1.1 What the addon draws

PrettyChat is frameless: it rewrites chat format strings and draws no positionable display of its own
(the fade's recorded call C8). Its preview surfaces, unchanged in kind since 2026-12-09:

- **P1 the Test report** in the library's debug console (`PrettyChat:TestToConsole`, `settings/Panel.lua:270-274`).
- **P2 the Categories Preview line** per format string (`settings/Panel.lua:466-512`, `NS.RenderSample`).
- **P3 the skin picker's eye**: the console opened with the quiet sample (`core/SkinSetup.lua:298-326`).

New or changed rows:

| # | Feature or state | What the player sees |
|---|---|---|
| S1 | P1 filling in steps | header and chat pointer at once, the rest over a few frames; pointer says "N to come" |
| S2 | P1 asked for while another fills | queued after it, never interleaved (library) |
| S3 | P3 sample filling in steps | the picker opens first, the sample lands from the next frame |
| S4 | Copy, a report or diagnostics while P3 fills | the rest of the sample written first, then theirs |
| S5 | Clear or the stand-down while P1 or P3 fills | the fill stops; nothing left armed |
| S6 | P2 after a string select | the new string's editor with its Preview, the rest of the page kept |
| S7 | the launcher's *Open skin selector* | the picker, and so P3, from the minimap menu |

**Event-driven features (new):** none (S1 to S5 are frame steps of a player action).

**Fidelity re-check.** `PrettyChat:Test`, `NS.RenderSample` and `PLAIN_SLOTS` (`modules/Override.lua:556-562`)
are unchanged since 2026-12-17; the format strings the preview reads come from the client's GlobalStrings
at run time, and the schema's validation (`settings/Schema.lua` `runValidation`) still covers every row.

## 1.2 Inventory of test and sim data

Both discovery commands from the spec were run over tracked files outside `libs/`, `tests/_kit/` and
`docs/`. New hits: the sample stepper in `settings/Panel.lua` (`NS.CancelSample`, `NS.SamplePending`).

- **A. Test mode.** None: no positionable display (preview-mode, *Utility addons with no positionable
  display: N/A*).
- **B. Unlock preview.** None.
- **C. Simulator.** None.
- **D. One-shot previews.** P1, P2, P3 above; data: the client's format strings filled with the bare
  type-class placeholder word (`NS.RenderSample`), constant, deterministic.
- **E. People.** None: the placeholder is the bare word, never a person shape (preview-mode, *A
  type-class placeholder*); `tests/test_sample_names.lua` holds it.
- **F. Suites.** As listed in the table above; each reads the console's lines or the editor's widgets,
  so each goes red if the data stopped reaching them.
- **G. Smoke rows.** TEST-13 to TEST-16, PANEL-31, PANEL-32: owner reported pass (2026-12-25). TEST-11,
  TEST-12: pass (owner-marked 2026-12-17). **TEST-12's Result still carries no per-key record** (see 03).
- **H. Docs.** `docs/debug.md`, `docs/testing.md`, `docs/scope.md`: current for S1 to S7 (SD-FIN-10).

## 1.4 The client split

| Item | Retail | Forever |
|---|---|---|
| S1 to S5 | TEST-13 to TEST-16 ("on both clients") | the same rows |
| S6 | PANEL-31 (both clients) | the same row |
| S7 | launcher suite | launcher suite |

**Currency.** No game-content id in any preview: the preview reads the format strings the running client
holds. Interface numbers unchanged since the last re-look.

## 1.5 Secret values and combat

Unchanged since 2026-12-16. The sample stepper runs with `combat = "run"` (console writes are insecure);
no secret value reaches a preview (format strings and the placeholder word only).

## 1.7 The baseline

Run once on `9e3d3ec`, output to the session scratchpad:

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 77 files |
| `ka0s-bounded lua tests/run.lua` (Retail) | 780 passed, 0 failed, 1 skipped (781) |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 780 passed, 0 failed, 1 skipped (781) |

Green.
