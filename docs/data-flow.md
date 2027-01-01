# Override pipeline

How Blizzard's chat lines become PrettyChat's reformatted output. The engine lives in `modules/Override.lua` (`ApplyStrings`, the enable predicates, `ResetString` / `ResetCategoriesPage` / `ResetAll`); the pristine-values snapshot is taken by `core/PrettyChat.lua`'s `SnapshotOriginals`, the first thing `OnEnable` does. It runs at `OnEnable`, on every settings change, on a profile switch / copy / reset, and — only while `General.visibility` is a combat-scoped mode — at each combat boundary.

## Three steps

```
OnEnable                                            ApplyStrings (every settings change)
   │                                                       │
   ▼                                                       ▼
snapshot Blizzard originals                          for each (category, globalName):
   self.originalStrings[NAME] = _G[NAME]               if addon-enabled
   self.snapshotKeys[NAME]    = true
   for every (category, globalName) in                    AND category-enabled
   NS.Defaults                                     AND string-enabled:
                                                              _G[NAME] = user override OR PrettyChat default
                                                          else, if snapshotKeys[NAME]:
                                                              _G[NAME] = self.originalStrings[NAME]
                                                       │
                                                       ▼
                                          WoW chat code reads _G[NAME]
                                          on every line via string.format
                                          (no addon hooks, no per-message rewriting)
```

## Why GlobalString overrides instead of chat events

Blizzard's chat code resolves the format string via `_G[GLOBALNAME]` lazily on every chat line. Overwriting `_G[GLOBALNAME]` once means *every* downstream consumer — the default chat frame, ElvUI, Glass, any other UI replacement — receives the formatted output for free. PrettyChat hooks no chat events and rewrites no messages.

This also means the addon adds zero per-message overhead: the cost is one global write per format-string-per-toggle-change, not one per chat line.

## Snapshot — `OnEnable`

Runs once at addon load, after Blizzard's `GlobalStrings.lua` has populated `_G`:

```lua
function PrettyChat:SnapshotOriginals()
    self.originalStrings = {}
    self.snapshotKeys    = {}
    for _, catData in pairs(NS.Defaults) do
        for globalName in pairs(catData.strings) do
            self.originalStrings[globalName] = _G[globalName]
            self.snapshotKeys[globalName]    = true
        end
    end
end

function PrettyChat:OnEnable()
    self:SnapshotOriginals()
    NS.Lifecycle:Set(NS.HOLD_DISABLED, not self:IsAddonEnabled())
    if not NS.Lifecycle:IsDown() then
        self.StandUp()              -- SyncCombatWatch (armed only for a combat-scoped visibility), then ApplyStrings
    end
    -- then NS.Config.RegisterPanels(), the launcher and the queued first-run skin picker
end
```

There are **two** tables because the pristine value of a global this client does not define is `nil`, which is also what an unrecorded entry looks like. `snapshotKeys` records that the pass looked, so the restore arm below can put an absent global back to `nil` rather than leave the override in place (PC-R-07).

This is the *only* chance to capture Blizzard's pristine values for the runtime "restore" path. Any later code that overrides `_G[GLOBALNAME]` (other addons, runtime patches) will be invisible to the snapshot.

The snapshot only covers strings that exist in `NS.Defaults`. Adding a new `globalName` to `defaults/Defaults.lua` requires a `/reload` for the snapshot to pick it up — there's no incremental snapshot path.

## Apply — `ApplyStrings()`

```lua
function PrettyChat:ApplyStrings()
    -- The FIRST term is the LATCH, not the stored boolean. It used to read
    -- IsAddonEnabled(), which made this line the whole of "disabled" -- the draw gate
    -- slash-commands-§7 ended. General visibility rides the same gate: `never`, or a
    -- combat mode whose condition is not met, restores every original exactly as a
    -- taken hold does.
    local addonEnabled = (not self:IsStoodDown()) and self:IsVisible()
    -- Deterministic iteration (PC-16): fixed CATEGORY_ORDER, then each category's names
    -- in the one order NS.SortedStringNames decides (each entry's `order`, then the
    -- GLOBALNAME), so every reload walks the same way. (Elided here: applied/restored
    -- counters; ApplyStrings returns them.)
    for _, category in ipairs(NS.Schema.CATEGORY_ORDER) do
        local catData = NS.Defaults[category]
        if catData and catData.strings then
            for _, globalName in ipairs(NS.SortedStringNames(category)) do
                if addonEnabled
                   and self:IsCategoryEnabled(category)
                   and self:IsStringEnabled(category, globalName) then
                    _G[globalName] = self:GetStringValue(category, globalName)
                elseif self.snapshotKeys and self.snapshotKeys[globalName] then
                    -- the KEY SET decides, never the value: a nil original is restored to nil
                    _G[globalName] = self.originalStrings[globalName]
                end
            end
        end
    end
end
```

Runs from:

- `OnEnable` — initial pass after the snapshot.
- `Schema.Set` (every row write from the panel and the slash CLI) — `Schema.Set` calls `ApplyStrings` directly after the row's `set()` writes the DB. Row `set()` closures themselves are pure DB writes; they do not trigger `ApplyStrings`, so the batched entry below can apply once per batch.
- `Schema.ResetRows(rows, label)`, the write helper's batched entry, reached from `PrettyChat:ResetString(cat, name)` (that string's two rows) and `PrettyChat:ResetCategoriesPage()` (every message category's rows, never `General`'s). It writes each row's default through its `set()`, then calls `ApplyStrings` once and `Schema.NotifyPanelChange` once for the whole batch.
- `PrettyChat:ResetAll()` — **not** directly. It is a profile reset (`db:ResetProfile()`, options-ui-§12); the re-apply lands on the `OnProfileReset` callback below.
- The three AceDB profile callbacks registered in `core/PrettyChat.lua`'s `OnInitialize` and answered by its `OnProfileChanged`, `OnProfileCopied` and `OnProfileReset` methods. One shared reload, three lines: re-run the migrations, apply the incoming profile's skin, re-take the latch from its `enabled`, `SyncCombatWatch`, `ApplyStrings`, `Schema.NotifyPanelChange()` (nil → every category), a redraw of the Profiles page (`NS.Config.RefreshProfilesPage`, [profiles.md](./profiles.md)), then one line worded by the event (debug-logging-§10): `[Profile] switched to '<name>' → applied N restored M`, `[Set] copied profile 'A' → 'B'` or `[Set] reset profile '<name>' to defaults (N rows)`. Switching, copying or resetting a profile replaces every stored value at once, and nothing else would have reacted.
- `PrettyChatCombatWatcher` — one `ApplyStrings` pass per combat **boundary**, and only while `General.visibility` is `inCombat` or `outOfCombat` (see [The three enable layers](#the-three-enable-layers)).

`ApplyStrings` returns `(applied, restored)` counts rather than logging them itself, so a caller that reports them does so in **one** line (debug-logging-§8/§9). The profile switch does, as `[Profile] switched to '<name>' → applied N restored M`, and so does the combat watcher at each boundary, as `[Visibility] combat entered (inCombat) → applied N restored M`. A reset logs instead the one `[Set]` line debug-logging-§10 asks for, counting the rows it changed: `[Set] reset <Cat|Cat.NAME>: N rows`, or `[Set] reset profile '<name>' to defaults (N rows)` for `/pc resetall`. A reset or copy that raises partway still writes that one line, ending ` (stopped by an error)`, and then re-raises. A settings change logs `[Set] <path> = <value>` at the write seam (debug-logging-§10). After a settings change, a reset or a profile copy, `PrettyChat.TraceApply` adds one line saying what the pass did and why some messages are not rewritten, `[Apply] applied 86 restored 8 (off: Money)`, and only when that differs from the last one. `OnEnable` no longer logs a boot line (the session-only debug flag is off at load, so it would never render); the self-identifying `[Init]` summary rides the `DebugLog:SetEnabled` seam instead (debug-logging-§5). (Loot lines themselves never log: the addon hooks no events; it only swaps `_G[GLOBALNAME]`.)

Idempotent — calling it multiple times leaves `_G` in the same state.

## The three enable layers

Resolved on every `ApplyStrings` pass, in this order:

1. **The latch** (`NS.Lifecycle`), fed by **`General.enabled`** (addon-wide master). The stored value lives at `db.profile.enabled` (not under `categories`); writing it takes or releases the `disabled` hold. While **any** hold is taken, every Blizzard original is restored regardless of per-category and per-string state — the master switch wins outright — and the combat watcher is **unregistered**, not merely gated, so the addon stops watching rather than stopping reacting (`slash-commands-§7`; [ARCHITECTURE.md](./ARCHITECTURE.md#the-disabled-state-is-total)). Customizations stay in the database, just unapplied. `ApplyStrings` asks the latch and not the stored boolean, which is why a `perf` hold would stand the overrides down exactly as the player's switch does.

   **`General.visibility` is the master switch's second dimension and rides the same gate.** Stored at `db.profile.visibility` (cleared when it is back to `always`, so the default stores nothing). This addon draws no frame — its *display* is the chat text it rewrites — so the four canonical modes (options-ui-§15) are honored by what `ApplyStrings` writes: `always` applies, `never` restores every original exactly as `Enable` off does, and `inCombat` / `outOfCombat` are resolved against `UnitAffectingCombat("player")` on every pass. `PrettyChat:IsVisible()` is that resolution, and `addonEnabled` above is `(not IsStoodDown()) and IsVisible()` — one gate rather than two, so there is one answer to "why is my chat unchanged".
2. **`<Category>.enabled`** (per-category). Stored at `db.profile.categories[Cat].enabled`. Falls back to the per-category default in `NS.Defaults[Cat].enabled` (always `true` today).
3. **`<Category>.<GLOBALNAME>.enabled`** (per-string). Stored at `db.profile.categories[Cat].disabledStrings[NAME]`. Inverted: `disabledStrings[NAME] = true` means **disabled**; absent / nil means enabled.

A string only renders with the user's format if all three are on. For any string that resolves to "disabled" at any layer, `ApplyStrings` writes the captured original back to `_G[GLOBALNAME]` — so a panel-flip from "on" to "off" immediately restores Blizzard's behavior for that string.

## Format-value resolution

Inside `ApplyStrings`, the value written to `_G[GLOBALNAME]` for an enabled string is `self:GetStringValue(category, globalName)`:

```lua
function PrettyChat:GetStringValue(category, globalName)
    local catDB = self.db.profile.categories[category]
    if catDB and catDB.strings and catDB.strings[globalName] ~= nil then
        return catDB.strings[globalName]                   -- user override
    end
    return NS.Defaults[category].strings[globalName].default   -- PrettyChat default
end
```

Note this is the **PrettyChat default**, not the **Blizzard original**. The Blizzard original is only ever written by the disable branches above. The schema's auto-clear-on-default means `catDB.strings[globalName]` only ever holds genuinely-different overrides — see [schema.md](./schema.md#single-write-path).

## What this pipeline does NOT do

- **No chat-event subscriptions, and none at all on a default install.** The pipeline is never driven by `CHAT_MSG_*` and the addon registers no chat filter. Its **only** event subscription is `PrettyChatCombatWatcher`'s `PLAYER_REGEN_DISABLED` / `PLAYER_REGEN_ENABLED` pair, and the frame is created lazily on the first write that stores a combat-scoped `General.visibility` and its events are dropped the moment the mode leaves that pair (`PrettyChat:SyncCombatWatch`). With the shipped `always`, no frame is created and nothing is registered — which is what keeps the `performance-§12` exemption in [performance.md](./performance.md) intact.
- **No per-message inspection.** The addon never sees individual chat lines — they go straight from WoW's chat frame through `string.format(_G[NAME], ...)` to the screen.
- **No in-combat work, and no combat guard on the pipeline itself.** `ApplyStrings` is unprotected. Its `_G` writes **do** taint the globals it overrides (`issecurevariable("LOOT_ITEM_SELF")` answers `false, "PrettyChat"`), but the only code that reads those globals is non-protected chat formatting, so the taint reaches no protected path and the pipeline needs no combat guard. That reasoning is unverified against the current client; confirming it is an owner in-client observation, not a gate. The combat watcher fires at the boundary — at most twice per fight, never during one. The only path that *refuses* under combat is opening the settings panel, because Blizzard's category-switch is protected.

## One global, one category

Every Blizzard global is registered under exactly one category in `NS.Defaults`, so every `_G[GLOBALNAME]` has exactly one schema row writing it. `settings/Schema.lua` checks this at load: any global registered under two categories lands in `Schema.duplicateGlobals` and is printed through the same loud-at-load channel as an unresolved schema path, without raising.

It was not always so. Until schema v2, `LOOT_ITEM_CREATED_SELF` and `LOOT_ITEM_CREATED_SELF_MULTIPLE` were registered under **both** `Loot` and `Tradeskill`. `ApplyStrings` walks `NS.Schema.CATEGORY_ORDER`, and `Tradeskill` comes after `Loot`, so the Tradeskill row won on every pass: the Loot copy saved and never applied, and disabling the Tradeskill copy restored Blizzard's original over it (PRETTYCHAT-R-02). The Loot registration is gone. Migration v2 (`core/Database.lua`) carries a Loot-only override across to Tradeskill on every stored profile, keeps a Tradeskill override that already exists, and drops the Loot `strings` / `disabledStrings` entries for the two globals.

Don't add a second registration for a global. `ApplyStrings` would let whichever category comes later in `CATEGORY_ORDER` win every pass, which is the defect PRETTYCHAT-R-02 removed, and the load-time check reports it.
