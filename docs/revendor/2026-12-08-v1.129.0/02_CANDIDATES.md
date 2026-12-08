# 02 Candidates

Range `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` (69 commits; CHANGELOG blocks v1.125.0 to v1.129.0). Sources: those CHANGELOG blocks, each block's *What a consumer owes*, and the `Since` / *What changed* sections of the v1.129.0 API documents for the majors whose minor moved (01_DELTA 3c). The run's `items.tsv` pre-decides two of them (PCS-10, PCS-25); the rest are the lead's, under the run's standing rule: adopt a clear win (retires host code or a deviation, no behavior regression, testable headlessly), decline the rest into the run's `DECLINES.md`.

## Class A: reached the addon on the re-vendor alone (delivered, not offered)

- The secret-safe number readers (LKA-25): Core 21 `positive` behind `MakeResizable`, WidgetsDragHandle 19 `dhNumber`, Toast 5 `positive`. PrettyChat calls none of them directly; the fix reaches the library frames it uses (the debug console).
- Kit revision 72's cheaper `M.__fire` and the hook recorder (`M.__hooks`, `M.__fireHooks`): the suite runs on it unchanged.
- The library's own flush notes (VerdictSettings 3, CalloutSettings 7, OptionsAppearance 8): the Skin tab's skin note now stands 8 px off its radio group, a library-drawn page this addon shows.
- IconBrowser's pool-safe swatch tracking and OptionsIconChooser 2: no host change; this addon has no icon row.

## Class B: host change required (candidates)

| # | Surface | Evidence | Touches | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | Slash 24: descriptor `isPerfHeld`, `lib.PERF_HELD_LINE` | LibKa0s@v1.129.0 `CHANGELOG.md:121`, `docs/api/Slash/version-24.2-docs.md` | `settings/Slash.lua`, `tests/test_disabled.lua` | Additive | **Mandated (PCS-10)**: closes the step-7 perf-branch gap the audit found (PC-111). |
| B2 | OptionsSkinPickerQueue 2: `O.SkinNoticeArm(spec, store, opts)` | `CHANGELOG.md:107`, Options doc *`O.SkinNoticeArm`* | `core/SkinSetup.lua` | Replaces host code (the `NOTICE_RETRY` block) | **Mandated (PCS-25)**: retires the hand-rolled retry this addon's review proposed upstream (U-1). |
| B3 | OptionsWidgets 47: `O.TextRow(ctx, text, { gapBelow = true })` | `CHANGELOG.md:86`; `inputs/issue-LK-127.md:71` names `settings/Panel.lua`'s hand gap | `settings/Panel.lua` | Replaces one hand `AddSpacer` | **Adopt**: same 8 px, the library's, pinned by the kit's `flushNotes`. Not a mandated site (the issue lists PrettyChat as clean), a clear win. |
| B4 | OptionsWidgets 47: `O.Section{gapAbove}` | `CHANGELOG.md:86` | none | n/a | Decline: no hand-drawn heading gap here. |
| B5 | OptionsWidgets 47: function `tooltip` / `desc` | `CHANGELOG.md:94` | none | n/a | Decline: every tooltip is a fixed string. |
| B6 | OptionsMedia 5: `lib.CreateMediaPicker` | `CHANGELOG.md:101` | none | n/a | Decline: no host media picker. |
| B7 | Skin 19: `Skin.Escape` / `S.Escape` | `CHANGELOG.md:152` | `core/SkinSetup.lua` and every escape call site | Rewrites call sites, same bytes | Decline: different shape from `NS.SkinEscape` (prefix) and `NS.PanelEscape` (scope), retires nothing worth the churn. The degraded facade gained `S.Escape` as a 3g blocker fix (01_DELTA). |
| B8 | DebugLogGates 2: `unchangedSuffix` | `CHANGELOG.md:140` | `core/DebugLogSetup.lua` | Wording change in one console line | Decline: no host counter to retire. |
| B9 | CorePixel 3 / Widgets 32: `Core.PixelStop`, `RefreshPixels`, `Footer{pixelStopAt}` | `CHANGELOG.md:72` | none | n/a | Decline: frameless addon. |
| B10 | WidgetsDragPlace 3: `place.width` | `CHANGELOG.md:79` | none | n/a | Decline: no place host. |
| B11 | IconBrowser 4: `req.fileIdOnly`, `onPickerOpen` / `onPickerClose` | `CHANGELOG.md:113` | none | n/a | Decline: no icon browser. |
| B12 | Sim 7 / SimPanel 12: `onShown`, `close = false` | `CHANGELOG.md:127`, `:134` | none | n/a | Decline: no simulation (settled, RV-89). |

Members in majors this addon does not consume (WidgetsHeader 4 `SetTint`, Feed 5 `d.strata`, FeedModel/FeedRow glow and icon styles, Charts 4, Toast 5, ForeverDB 6's combat refusal, Recipes' fresh empty answers) are not candidates: the majors are unadopted for settled reasons (no display frame, no feed, no chart, no game-data lookup).

## Class C: whole-module adoption

| # | Major | Evidence | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Export-1.0` (new, v1.129.0) | `CHANGELOG.md:197` | Decline: no table view to export. |
| C2 | `LibKa0s-Recipes-1.0` and GatherNodes (new, v1.127.0) | `CHANGELOG.md:265` | Decline: no profession data. |

The other unadopted majors (Feed, Toast, Callout, Charts, Verdict, WaypointArrow, Perf, Sim, IconBrowser, Glow, Role, Item, Pool, Tooltip, TooltipBlock, ForeverDB, Compat, Bus) are settled by earlier bundles (`docs/revendor/2026-12-01-v1.124.0/02_CANDIDATES.md`, the `performance-§12` row for Perf); no premise moved in this range. `gh issue list --search LibKa0s` was not run: by owner ruling a decline is not filed as an issue this run.
