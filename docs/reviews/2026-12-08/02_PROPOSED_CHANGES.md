# 02 — Proposed changes (PrettyChat, review of 2026-12-08)

Source of the standard: v2.127.0 (2026-12-07). The index was fetched from `tusharsaxena/WowAddonStandards@master`. The section files were read from the sibling checkout at `969d90b` on `feat/2026-12-08-collection-sweep`. That is not `master`, but its `STANDARDS.md` header matches the fetched one.

Every change below edits files this repository owns. None touches `libs/` or `tests/_kit/`.

## HLD

### Theme A: register Blizzard-surface entries on first use, never at load (F-001)

**What:** move both `StaticPopupDialogs` assignments out of file scope and into one idempotent `ensurePopups()`. Each confirm path calls it just before `StaticPopup_Show`.

**Rationale:** `docs/midnight-quirks.md:227` records exactly this shape tainting the game menu, and its *Do* line is "create popups on first use". The collection already has the pattern in two places: WhatGroup's `Settings.EnsureResetPopup()` and the library's `showPopup` (`libs/LibKa0s/OptionsAppearance.lua:267-271`).

**Alternatives rejected:**
- Routing through the library's `showPopup`. It is `local`, and widening the library API for two popups is an upstream change with no second consumer.
- Keeping the load-time write and adding a smoke test. That leaves the exposure in place.

**Trade-off:** the popup table is built on first click instead of at load. The cost is negligible.

### Theme B: make the write gate's oracle the formatter itself (F-002, F-003)

**What:** `refusedBySignature` keeps its blank and prefix checks and adds a third: the value must render through `string.format` with sample arguments (`NS.RenderSample`, `modules/Override.lua:616-622`). A format that raises is refused with a line that names the cause.

**Rationale:** the gate's own model (`ConversionSequence`) cannot see a malformed `%`, because the `gmatch` skips it. The formatter is the only complete authority on what it accepts.

**Alternatives rejected:**
- Teaching `ConversionSequence` to flag a bare `%`. That keeps two parsers that must agree with the client, which is the same failure in a new place.
- Escaping `%` to `%%` on save. That changes the player's text silently, and the README promises the opposite ("stores nothing").

**Positional formats:** `%n$s` cannot render in stock Lua 5.1 (`docs/ARCHITECTURE.md`, Known Limitations). The render check must therefore run only when the value contains no `%d$` positional, or treat the harness's positional error as "unknown" rather than "refused". The in-client check is SMK-002.

### Theme C: no destructive step after a failed migration (F-004)

**What:** `RunMigrations` prunes orphans only when `reached == NS.SCHEMA_VERSION`, that is, when every step ran.

**Rationale:** the runner's stated contract at `core/Database.lua:16-18` is "the next load retries". A prune that deletes the retry's input breaks it. savedvariables (index line 59) has "the stamp moved only past a step that returned". Deleting data a pending step owns goes against the intent of that rule.

**Alternative rejected:** pruning only the keys outside a pending step's source set. That couples the prune to each step's internals.

### Theme D: the stand-down leaves nothing armed, and the docs say so truthfully (F-005, F-006, F-010)

**What:**
1. In `core/SkinSetup.lua`, the combat retry checks a generation counter that `StandDown` bumps. A callback from an earlier generation returns before it touches `O.SkinNotice`. Alternatively, replace the retry with a cancelable timer (`C_Timer.NewTimer`) and `:Cancel()` it in `StandDown`.
2. Correct the four "no timer" inventories, and the `performance-sweep` cross-reference, so they name the retry and the way it is canceled.
3. Fix the gated-verb count (`test` and `skin`) and the misplaced or stale launcher comments.

**Rationale:** slash-commands-§7 requires timers to be canceled on stand-down. The library's notice contract (`OptionsSkinPicker.lua:1329`) says the same.

**Alternative:** a library-side `O.SkinNoticeRetry(spec, store, isStoodDown)` would remove the copy from 16 addons. That is the optional upstream proposal below. The local fix lands first either way.

### Theme E: small hygiene (F-007, F-008, F-009, F-011, F-012, F-013)

- Drive the launcher skin entry behaviorally.
- Route the remaining English through `L`.
- Add one `NS.BRAND_NAME` constant.
- Read `addonName` from the env.
- Correct the 1000–1500 band line.
- Drop the dead `NS.addon` fallback.
- Make the `resetall` line say what it did.

## Upstream change-set

There are **no upstream defects**. One optional proposal is recorded here, and it is **not a local edit**:

- **U-1 (optional, LibKa0s `OptionsSkinPicker.lua`):** a library-owned combat retry for the skin notice that consults a host `isStoodDown` and the Lifecycle latch, so the 16 hosts that hand-roll `NOTICE_RETRY` (`grep -l NOTICE_RETRY */core/SkinSetup.lua`) can drop it. Path: change it in LibKa0s, release, then re-vendor here as its own commit. If the library declines it, record that decline in this addon's documentation rather than filing an issue for it. That follows the owner's 2026-12-08 instruction that adoption declines are collated in docs for later review, not filed.

## LLD

### C-01: lazy popups (F-001)

- **File:** `settings/Panel.lua`, lines 43–90 and the two confirm functions.
- **Sketch:**

```lua
local popupsReady
local function ensurePopups()
    if popupsReady then return end
    popupsReady = true
    StaticPopupDialogs["PRETTYCHAT_RESET_ALL"] = { --[[ unchanged body ]] preferredIndex = 3 }
    StaticPopupDialogs["PRETTYCHAT_RESET_CATEGORIES"] = { --[[ unchanged body ]] preferredIndex = 3 }
end
-- in ConfirmResetAll / ConfirmResetCategories: ensurePopups(); StaticPopup_Show(...)
```

- Add the missing `preferredIndex`, matching the library.
- Update the `docs/ARCHITECTURE.md` Taint Notes (`:331`) to name the popups and the lazy registration.
- **Test:** new case `tests/test_panel.lua` "loading the addon writes no StaticPopupDialogs key". It snapshots the mock's `StaticPopupDialogs` keys before and after load and asserts none of them start with `PRETTYCHAT_`, then asserts the key exists after the confirm. This is a positive assertion on the second half, so it can fail.
- **Risk:** low. If the popup tests construct the dialog by key, they need `ensurePopups` to have run first.

### C-02: render check in the gate (F-002, F-003)

- **File:** `settings/Schema.lua:352-366`.
- **Sketch:**

```lua
    if NS.SequenceIsPrefix(asked, supplied) then
        if not value:find("%%%d+%$") then           -- positional: harness cannot judge
            local rendered, err = NS.RenderSample(value)
            if rendered == nil then
                NS.Print(NS.L["Not saved — %s: %s can't be formatted (%s). Write a literal percent sign as %%%%."]
                    :format(row.path, value, tostring(err)))
                return true, "unformattable"
            end
        end
        return false
    end
```

- `NS.RenderSample(fmt)` (`modules/Override.lua:616`) returns the rendered line, or `nil, err` when `string.format` fails. It builds its own sample arguments from `fmt`.
- The new string goes in `locales/enUS.lua`.
- **Tests (`tests/test_schema.lua`):**
  - "a format with a bare percent sign is refused and stores nothing", with the inputs `"100%"`, `"+5% %s"` and `"%s %"`.
  - "a literal `%%` is stored".
  - "the gate's verdict agrees with string.format over a fixed corpus", whose oracle is `pcall(string.format, …)` and not `ConversionSequence`. This is the oracle-independent case F-003 asks for.
- **Inventory:** the test count moves. Regenerate `docs/test-cases.md` and the README badge in the same change (testing-§5). Update `README.md:44` only if the wording changes.
- **Risk:** medium. A shipped default that fails the render check would become unsavable. Run the corpus over all 79 defaults in the same test.

### C-03: prune only after a complete walk (F-004)

- **File:** `core/Database.lua:229-230`.
- **Sketch:** `local pruned = (reached == NS.SCHEMA_VERSION) and Database.PruneOrphans(db) or 0`, then `traceLoadPass(from, reached, ran, pruned)`. Also guard `from`: `local from = tonumber(db.global.schemaVersion) or 0`.
- **Test:** in `tests/test_database.lua` (or the migration suite in use), "a raising step leaves the orphan source keys for the retry". Stub step 2 to raise, then assert that `LOOT_ITEM_CREATED_SELF` is still in the store and the stamp is at 1.
- **Risk:** low.

### C-04: cancelable notice retry (F-005)

- **Files:** `core/SkinSetup.lua:380-411`, `modules/Override.lua:331-336`.
- **Sketch:** a module-local `noticeGen`. `NS.CancelSkinNoticeRetry = function() noticeGen = noticeGen + 1; noticeWaiting = false end`. The retry captures `local g = noticeGen` and returns early if `g ~= noticeGen`. `StandDown` calls `NS.CancelSkinNoticeRetry()`.
- **Docs:** `core/LifecycleSetup.lua:41`, `core/SkinSetup.lua:256`, `core/PrettyChat.lua:275` and `docs/ARCHITECTURE.md:219` name the one timer and say that it is disarmed on stand-down.
- **Test:** in `tests/test_disabled.lua`, add "disabled/4: a skin-notice retry armed in combat cannot reach the store after a stand-down". Set the mock lockdown to true, call `NS.MaybeShowSkinNotice()`, assert that a timer is queued (positive), disable, fire the queued timer, then assert zero writes to `db.global.skinNotice`.
- **Risk:** low.

### C-05: comments and docs (F-006, F-010, F-011)

- `settings/Slash.lua:122`: "THE GATE REFUSES TWO VERBS HERE: `test` and `skin`".
- `docs/slash-dispatch.md:42` and `:50`: the same correction.
- `core/LauncherSetup.lua:181-186`: move the `isEnabled` comment onto `isEnabled`. Correct `:23` (one toggle plus the skin entry) and the "eleven" mentions at `:48`, `:129` and `:132`. Prefer "every rostered addon" so the text cannot go stale again.
- `settings/Slash.lua:525` and `settings/Schema.lua:787`: drop the row count, or derive it.
- `docs/ARCHITECTURE.md:490`: name `tests/test_override.lua` (1003) as on notice.

### C-06: behavioral launcher test (F-007)

- **File:** `tests/test_launcher_skin_entry.lua`. Replace the source-text grep with a case that builds the launcher through the kit mock, invokes the descriptor's `openSkinPicker`, and asserts that `NS.RunSkinVerb` was called once.

### C-07: localize the leftovers (F-008)

- Wrap the strings at `modules/Override.lua:682`, `:690`, `:694`, `:704` and `:719` and at `settings/Slash.lua:452-458`, `:568`, `:604`, `:622` and `:638` in `L[...]`, and add the keys to the `locales/enUS.lua` manifest.

### C-08: one brand constant (F-009, F-012)

- Add `NS.BRAND_NAME = "Ka0s Pretty Chat"` in `core/Constants.lua`, and read it at the five sites.
- `settings/Schema.lua:127`: use the env's addon name (`core/EnvSetup.lua`).
- Delete the `NS.addon` fallback at `core/SkinSetup.lua:384`.
- Load order: `core/Constants.lua` must precede every consumer. Check this against the TOC before landing.

### C-09: honest resetall line (F-013)

- `settings/Slash.lua:526-529`: print only if `ResetAll` returns true, with the wording "profile reset to defaults (the minimap button and other profiles are kept)". `modules/Override.lua:472` returns `false` on the no-db path.

## Standards conformance

| Change | Rule consulted | Conformance |
|---|---|---|
| C-01 | events-frames-taint; the vendored client-quirks entry | Brings the code into line with the catalog's *Do* line |
| C-02 | options-ui (write seam); localization-§5 (US English) | The new message goes through `L` |
| C-03 | savedvariables (stamp only past a returned step) | Strengthens it |
| C-04 | slash-commands-§7 (cancel timers on stand-down) | Brings the code into line |
| C-05 | slash-commands-§2 (`skin` refused while disabled) | Docs now match the rule |
| C-06 | testing-§5 | Inventory and badge regenerate in the same change |
| C-08 | launcher (label is plain `Ka0s <Name>`) | Same string, one source |
| C-09 | launcher-§3 (the minimap row survives a reset) | Behavior unchanged, text corrected |

No change adds a deviation row. No change edits `libs/` or `tests/_kit/`.
