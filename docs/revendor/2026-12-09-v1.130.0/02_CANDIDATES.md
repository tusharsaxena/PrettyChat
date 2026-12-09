# 02 Candidates

Range: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0`, 26 commits in one CHANGELOG block, v1.130.0 (LG-01 to LG-13 and LG-REL). Sources:

- that block's entries and each entry's *What a consumer owes*;
- the *What changed at this version* sections of `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (Options is the only consumed major that moved, 01_DELTA 3e);
- `docs/api/testkit/version-73-docs.md`;
- the consumer lists in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/GAPS.md`. The run lead's ruling adopts every candidate those lists name for PrettyChat, plus any other candidate whose value clearly beats its cost.

GAPS.md names PrettyChat in seven clusters: G-11, G-14, G-23 and G-41 by name; G-37 under "the rest of the roster"; G-39 under "every addon that vendors LibKa0s-Options"; G-47 under "every skin-adopted addon that composes FontGroup or BarGroup". Each is placed below.

## Class A: reached the addon on the re-vendor alone (delivered, not offered)

- **The kit's prose gate skips `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`** (LG-13, kit revision 73, G-23's library half). All three stores exist here. This repo carries no `skipDirs` waiver for them (`tests/prose_waivers.lua` waives only `GlobalStrings/` words), so nothing is retired. The kit's new self-test is the 732 -> 733 move in 01_DELTA.
- **The secret installers reach the mock env and `Kit.expose` carries the simulator** (LG-12, kit revision 73, G-22). They are opt-in. `grep -n 'Kit\.secret\|Kit\.reveal\|installSecret\|Kit = Kit' tests/*.lua` is empty, so this addon threads no simulator member through its runner and has no cleanup to take. G-22 does not name PrettyChat.
- **The composed Test mode row declares `default = false`** (LG-03, OptionsComposeMaster 2, G-11). PrettyChat composes `MasterControls` with no `testModePath` (`settings/Schema.lua:167-170`: frameless, no preview), so the row never exists here. G-11's consumer line for PrettyChat asks for "check that the bound test-mode set is value-based … and add a 'Reset all settings ends test mode' test". There is no test mode, no bound set and no row to test. Recorded as **not applicable**, not declined (03_DECISIONS).
- **The skin tooltips name 'the General page > Skin'** (LG-05, OptionsCompose 22, G-47). These reach only `FontGroup` and `BarGroup` rows, and this addon composes neither (`tests/test_surface_parity.lua:171-189`). No smoke row quotes the old words. Not applicable.
- **The Sim document's host contract correction** (LG-01). This addon has no simulation (settled, RV-89), and none of its docs restate the Sim contract.

## Class B: host change required (candidates)

| # | Surface | Evidence | Touches | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | Options 41: `O.RefuseInCombat(kind, subject[, subject2])` on the two reset popups' press and accept | LibKa0s@v1.130.0 `CHANGELOG.md` *O.RefuseInCombat* (LG-07); `LibKa0s/Options.lua:542-549`; WowAddonStandards options-ui-§2 *A host confirmation is refused in combat too* (MUST from this re-vendor), anti-pattern #132; GAPS.md G-37 consumers ("the rest of the roster") | `settings/Panel.lua` (`ConfirmResetAll`, `ConfirmResetCategories`, both `OnAccept`), `tests/test_panel.lua`, docs | Additive: four early returns in combat, with nothing removed. Out of combat the bytes are unchanged | **Adopt.** The standard makes it a MUST at this re-vendor. `PRETTYCHAT_RESET_ALL` and `PRETTYCHAT_RESET_CATEGORIES` have no combat check on their accept (`settings/Panel.lua:51-96` before the change), so a popup left open into a pull resets the profile mid-combat. That is a live defect. |
| B2 | OptionsFlow 4: the stray-row report, kept as a headless gate | `CHANGELOG.md` *A row with no subgroup after a subsection is reported* (LG-09); Options doc, *What changed at this version* (line 17); GAPS.md G-39 consumers ("every addon that vendors LibKa0s-Options: … open each settings page headless or in-game and fix any rows the new report names") | new `tests/test_flow_report.lua`, `tests/run.lua`, `docs/testing.md`, `docs/module-map.md` | Additive: a suite and no source change | **Adopt.** The mock env has no `geterrorhandler`, so the report is invisible to every existing suite. The page walk is the "open each settings page headless" the consumer line asks for, kept as a gate. The re-vendor walk found zero rows to fix (01_DELTA). |
| B3 | Kit 73's frozen-store list: name `docs/settings-rework/` in the Documentation map | GAPS.md G-23 consumers (PrettyChat by name: "name both stores in the Documentation map's out-of-scope sentence"); WowAddonStandards documentation-§3 (`documentation.md:403`) | `docs/ARCHITECTURE.md` *Documentation map* | Docs only | **Adopt.** `docs/test-sim/` was named and `docs/settings-rework/` was not, although `docs/settings-rework/2026-12-09/` exists. |
| B4 | OptionsCompose 22: `spec.needs` on composed groups | `CHANGELOG.md` LG-04 | none | n/a | Decline: this addon composes no `ColorPair`, `PositionBlock`, `FontGroup`, `BorderGroup` or `BarGroup`, so there is no row for the tail to end. |
| B5 | OptionsHeader 2: `O.PageHeader{ layout }` | `CHANGELOG.md` LG-06 | none | n/a | Decline: no page builds a hand-made band `SimpleGroup` (`grep -n PageHeader settings/Panel.lua` is empty; the stub at `settings/OptionsSetup.lua:105` is the only mention). |
| B6 | OptionsWidgets 48: `O.Section(ctx, label, { parent })` | `CHANGELOG.md` LG-08 | none | n/a | Decline: the Categories editor draws no heading of its own. `settings/Panel.lua:249` records that the one it had was removed, and `grep -n Heading settings/Panel.lua` finds only that comment. |

GAPS.md G-14 (preview-mode *Sample characters*) and G-41 (the header Defaults ellipsis exception) name PrettyChat as **already compliant, no code change**. These are standards rulings that close this addon's rows at its next audit. Neither is a library surface, so neither is a candidate here. They are recorded in 03_DECISIONS so the consumer lists are fully accounted for.

## Class C: whole-module adoption

Sim 8 (`panel.close = "session"`), Callout 8 (`tag`) and WaypointArrow 4 (`sampleStrip`) moved, but this addon looks up none of the three majors. Each is settled by earlier bundles (`docs/revendor/2026-12-01-v1.124.0/02_CANDIDATES.md`; `docs/revendor/2026-12-08-v1.129.0/02_CANDIDATES.md`, B12): there is no simulation, no call-out and no waypoint. No premise moved in this range. GitHub was not queried: this run makes no GitHub writes, and a decline goes to the run's side-findings file only if it is worth tracking.
