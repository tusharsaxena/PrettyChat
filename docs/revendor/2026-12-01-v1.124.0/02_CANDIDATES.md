# 02 Candidates

Source: Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json`, entry `"addon": "PrettyChat"` (one read-only scan, then one skeptic pass), re-verified by RV124-PC on 2026-12-01 against the tree after the M1 re-vendor and against `../LibKa0s/docs/api/`.

## A. Candidate

### tooltipshowlines: Tooltip minor 2 `ShowLines` / `HideFor` for the Categories list hover

- Library: v1.123.0, LibKa0s-Tooltip minor 2. `../LibKa0s/docs/api/Tooltip/version-2-docs.md:26-27` (`HideFor` hides only while the owner still owns the tooltip; `ShowLines` owns with `ANCHOR_NONE`, sets the title, wraps string lines in `gtip.body`, then `PlaceOr`, so a body element lands by `PlaceBeside`), and the members table at `:195-196` (the title takes `gtip.title`).
- Evidence (re-verified, lines unchanged by M1): `settings/Panel.lua:457-476` `showStringTooltip` does `GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")`, `SetText(label, gtip.value)`, `AddLine(globalName)` in `pc.tipNote`, `AddLine(body, gtip.line, wrap)`, `Show`. `settings/Panel.lua:571-573` `OnButtonLeave` calls `GameTooltip:Hide()` with no owner check. The comment at `settings/Panel.lua:455-456` says the hover matches `H.AttachTooltip` on purpose.
- Every other control tooltip on the page goes through `O.AttachTooltip` (`settings/Panel.lua:296, 322, 333, 341, 361`), which at v1.124.0 (`libs/LibKa0s/OptionsWidgets.lua:492-515`) still uses `ANCHOR_RIGHT`, a `gtip.value` title, a `gtip.line` body and an unconditional hide.
- Change it would make: replace the hand-built calls with `Tip.ShowLines(button, label, {...}, "body", { skin = ... })`, and the leave handler with `Tip.HideFor(GameTooltip, button)`.
- User visible: yes. Effort: S. Discovery recommendation: **skip**.
- Risk: a visible mismatch with the page's other control tooltips (anchor, title token and body token).

## B. Blockers (all fixed in the M1 commit `RV124-PC: Re-vendor LibKa0s v1.124.0`)

- `tests/run.lua`: the `{ name = "test_toc_paths", dir = "tests/_kit/" }` kit suite entry (kit revision 68).
- `tests/test_surface_parity.lua`: the five `O.IconChooser*` members listed as live-only in the Options case (no icon setting in this addon).
- `libs/LibKa0s/media/icons`: the tag's `tools/prune-icons.lua` run after the copy; the `LibKa0s icons:` line kept as written.

## C. Not applicable

A grep over `core`, `modules`, `settings` and `defaults` for `ShowLines`, `HideFor`, `IconChooser`, `PixelSize`, `DragHandle`, `shownWhen`, `ForeverDB` and `HeaderButtons` is empty. The only `GameTooltip` use is the candidate above.

- `Core.PixelSize`: never read.
- TooltipBlock major: PrettyChat paints into no tooltip another addon owns.
- `O.IconChooser` / `IB.Lease` / `IB.Resolve`: the schema has no icon setting.
- DragHandle place spec, `dock = "anchor"`, WidgetsDragPlace: no movable frame or HUD.
- `shownWhen { all = ... }`: the addon uses no `shownWhen`.
- Header mark badge, crop and shown state: no HeaderButtons extras.
- Feed family, the FeedModel nudge change, exit animations, countdown bar: no toast feed (the `C_Timer` uses are a skin-notice retry and a Profiles redraw).
- `O.PageBanner` fourth act: the only PageBanner is the degraded stub at `settings/OptionsSetup.lua:94`.
- ForeverDB, Item Search lookups, the Verdict engine, Sim Cover: no item or NPC data lookups, no loot judging, no sim verb.
- Class-list seed contract: the seeds are GlobalStrings.
- Media dash icon, `Kit.keybindThroughTab` mock: nothing draws a dash, and the addon has no bindings.
- `H.__pages()` private read: no public replacement was added in the span.

Optional, not taken: `tests/test_libka0s.lua:382-387` (the "reads no descriptor L" file list) could add `libs/LibKa0s/OptionsIconChooser.lua`. It is a test-coverage nicety, not an adoption, and is left for a later pass.
