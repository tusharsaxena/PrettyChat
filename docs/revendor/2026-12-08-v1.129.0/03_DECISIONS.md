# 03 Decisions

Non-interactive run (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, M6). The two mandated items are decided by the run's `plan-data/items.tsv`; the rest by the lead's standing rule (01_SPEC.md §6: adopt the clear wins, decline the rest). A decline is a row in that run's `DECLINES.md` (collected from `plan-data/declines/PrettyChat.md`), never a GitHub issue (owner ruling, 2026-12-08), so no issue numbers appear here.

| # | Candidate | Decision | Source | Record |
|---|---|---|---|---|
| B1 | Slash `isPerfHeld` | adopt | items.tsv PCS-10 (mandated) | commit `6b8b7b2` |
| B2 | `O.SkinNoticeArm` | adopt | items.tsv PCS-25 (mandated) | commit `6135eea` |
| B3 | `O.TextRow{gapBelow}` | adopt | lead: retires the hand `AddSpacer`, same 8 px, headless check | commit `c654498` |
| B4 | `O.Section{gapAbove}` | decline | lead | DECLINES row |
| B5 | function tooltips | decline | lead | DECLINES row |
| B6 | `lib.CreateMediaPicker` | decline | lead | DECLINES row |
| B7 | `Skin.Escape` | decline | lead | DECLINES row |
| B8 | `unchangedSuffix` | decline | lead | DECLINES row |
| B9 | `Core.PixelStop` / `Footer{pixelStopAt}` | decline | lead | DECLINES row |
| B10 | `place.width` | decline | lead | DECLINES row |
| B11 | IconBrowser `fileIdOnly` / picker seam | decline | lead | DECLINES row |
| B12 | Sim `onShown` / `close` | decline | lead | DECLINES row |
| C1 | Export | decline | lead | DECLINES row |
| C2 | Recipes / GatherNodes | decline | lead | DECLINES row |

The #127 mandated sites: none for this addon (`inputs/issue-LK-127.md:241`, "Clean, nothing to change"); B3 is a lead-decided extra. Exceptions deferred by M5 to this re-vendor: none.
