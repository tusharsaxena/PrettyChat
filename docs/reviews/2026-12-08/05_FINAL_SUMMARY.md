# 05 — Final summary (PrettyChat, review of 2026-12-08)

*Written as if every change in `02` landed and every check in `03` passed.*

## Headline

This cycle closes two real exposures and tidies the rest:

- PrettyChat no longer writes its reset popups into Blizzard's dialog table at load, the boot-time shape its own quirks catalog says can break the game menu's Logout.
- The format editor no longer saves a wording that the game's formatter cannot render, such as a literal `100%`.
- A failed migration can no longer delete the data its retry needs.
- The skin notice's combat retry is now disarmed on stand-down, and the docs that said "no timer" now tell the truth.

## Counts

Critical fixed: 0, High fixed: 2, Medium fixed: 3, Low fixed: 8.

Deferred: U-1, the optional library proposal, which depends on LibKa0s.

## Changes by theme

| Theme | What changed | Why | Findings / changes | Files |
|---|---|---|---|---|
| A, lazy popups | The two reset popups register on first use with `preferredIndex = 3` | Boot-time taint shape (client-quirks) | F-001 / C-01 | `settings/Panel.lua`, `tests/test_panel.lua`, `docs/ARCHITECTURE.md` |
| B, formatter as oracle | The write gate renders the value before storing it | A bare `%` passed the gate and failed in chat | F-002, F-003 / C-02 | `settings/Schema.lua`, `locales/enUS.lua`, `tests/test_schema.lua` |
| C, safe migrations | The orphan prune runs only after a complete walk, and `schemaVersion` is coerced | A failed step lost user overrides | F-004 / C-03 | `core/Database.lua` |
| D, total stand-down | The notice retry is generation-guarded, and the inventories are corrected | slash-commands-§7 | F-005, F-006, F-010 / C-04, C-05 | `core/SkinSetup.lua`, `modules/Override.lua`, several docs and comments |
| E, hygiene | Behavioral launcher test, `L` routing, `NS.BRAND_NAME`, resetall wording, size-band doc | Maintainability | F-007 to F-009, F-011 to F-013 / C-06 to C-09 | see `04` |

## API / behavior changes

- `/pc set` and the New box refuse a format that cannot be rendered. There is one new refusal line.
- `/pc resetall` prints the new wording. It is silent if no database exists.
- No command, config key or SavedVariables shape is added or removed.

## Migration notes

None. No schema change.

## Dependency changes

None. LibKa0s stays at v1.124.1.

## Performance impact

No perf-tagged changes, so there are no figures here.

## Test movement

- **Before:** 712 passed / 1 skipped / 713, under both profiles.
- **After:** grows by the new cases in C-01 to C-04 and C-06. `docs/test-cases.md` and the README badge are regenerated in the same commits.

## Known follow-ups

- U-1: a library-owned notice retry for all 16 hosts. If it is declined, collate the decline in docs rather than filing an issue.
- `docs/automated-tests/RESULTS.md` is regenerated at the next tag.
- Re-vendor to the library's current tag (v1.128.0) when the collection sweep reaches PrettyChat.

## Verification evidence

- `03_SMOKE_TESTS.md`, with the sign-off table filled in.
- The commit range on `feat/2026-12-08-collection-sweep`.

## Suggested PR description

```
PrettyChat: review 2026-12-08 fixes

- fix(panel): reset popups register on first use (F-001)
- fix(schema): the write gate refuses formats string.format cannot render (F-002, F-003)
- fix(db): no orphan prune after a failed migration step (F-004)
- fix(skin): the notice combat retry is disarmed on stand-down (F-005)
- docs/tests/i18n hygiene (F-006 to F-013)

Headless: luacheck 0/0; suites green under Retail and Forever; inventory and badge regenerated.
In-client: SMK-001 to SMK-006 signed off.
```
