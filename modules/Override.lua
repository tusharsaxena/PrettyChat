local _, NS = ...

-- modules/Override.lua — the override pipeline, PrettyChat's one feature module. Owns the enable-cascade
-- predicates, the ApplyStrings engine that rewrites _G[GLOBALNAME], the reset paths, and
-- the sample-render / Test engine. Methods hang off the shared PrettyChat AceAddon object
-- created in core/PrettyChat.lua; NS.RenderSample (with its PLAIN_SLOTS hint) is published for
-- the panel's Preview row and list hover.

local PrettyChat = LibStub("AceAddon-3.0"):GetAddon("PrettyChat")

local Color  = NS.Const.Color
local L      = NS.L

-- The `/pc test` report's colors, one palette per destination, chosen once per Test() call.
--
-- CHAT keeps the chat escapes (Const.Color, the L13 ruling): the report reaches chat only on a
-- degraded load with no console (PrettyChat:Test's sink note below).
--
-- THE CONSOLE reads the skin (owner ruling U-25, 2026-11-20): the labels `pc.reportLabel`, the
-- category header `pc.reportHead`, the gray placeholder and error lines `pc.note`, each an owner
-- token whose Ka0s Default is the chat escape's pixel (core/SkinSetup.lua), and the white note()
-- lines carry no escape, so they draw the console's own `log.text`. Read when the report is
-- written: a line already in the console keeps the colors it was written in, as any message's
-- own escapes do there, and the next report reads the new skin.
local CHAT_PALETTE = { label = Color.green, head = Color.gold, muted = Color.gray, note = Color.white }

local function reportPalette(toConsole)
    if not toConsole then return CHAT_PALETTE end
    return {
        label = NS.SkinEscape("pc.reportLabel"),
        head  = NS.SkinEscape("pc.reportHead"),
        muted = NS.SkinEscape("pc.note"),
        note  = "",
    }
end

--- `s` in one of the palette's colors; an empty escape (the console's note) leaves it plain.
local function paint(escape, s)
    if escape == "" then return s end
    return escape .. s .. Color.reset
end

-- One sorted global-name array per category, built on first ask and kept. Sorted
-- rather than pairs() order so every walk -- ApplyStrings, the `/pc test` report,
-- the schema build and the panel's string list -- is byte-stable across /reload
-- (PC-16) and cannot drift from the others: this is the ONE place that order is
-- decided (PRETTYCHAT-R-09). Memoizing is safe because NS.Defaults is static after
-- load; nothing writes it at runtime. The saving is unmeasured (tests/perf.lua has
-- no scenario for it) -- the point is one ordering rule, not speed.
--
-- The order is the CURATED one (item 020, PRC-L01): each defaults entry's data-only
-- `order`, ties and unranked entries broken by GLOBALNAME, every unranked entry after
-- every ranked one. It used to be the bare GLOBALNAME, which the list showed by LABEL,
-- so it read as no order at all. ApplyStrings does not care about the walk order:
-- a global registered twice is refused at load (PRETTYCHAT-R-02).
local sortedNames = {}

local function rankedBefore(strings)
    return function(a, b)
        local ra, rb = strings[a].order, strings[b].order
        if ra and rb then
            if ra ~= rb then return ra < rb end
        elseif ra or rb then
            return ra ~= nil
        end
        return a < b
    end
end

-- READ-ONLY: callers must not mutate the returned array. It is the shared cache;
-- a caller that needs a subset (collectNames) filters into a NEW table.
function NS.SortedStringNames(category)
    local names = sortedNames[category]
    if names then return names end
    names = {}
    local catData = NS.Defaults[category]
    local strings = (catData and catData.strings) or {}
    for globalName in pairs(strings) do
        names[#names + 1] = globalName
    end
    table.sort(names, rankedBefore(strings))
    sortedNames[category] = names
    return names
end

function PrettyChat:GetStringValue(category, globalName)
    local catDB = self.db.profile.categories[category]
    if catDB and catDB.strings and catDB.strings[globalName] ~= nil then
        return catDB.strings[globalName]
    end
    return NS.Defaults[category].strings[globalName].default
end

-- THE STORED PATH, and nothing else. This reads `General.enabled` — the value the
-- checkbox and `/pc enable` both write — so the settings row's `get` has an honest
-- answer whatever the latch is doing. It is deliberately NOT the question
-- "is this addon running": the `perf` hold can stand the addon down over a stored
-- `enabled = true`, and a ladder that consulted this one would come back up
-- mid-capture. IsStoodDown below is the question the feature path asks.
function PrettyChat:IsAddonEnabled()
    if not (self.db and self.db.profile) then return NS.GeneralDefaults.enabled end
    if self.db.profile.enabled == nil then return NS.GeneralDefaults.enabled end
    return self.db.profile.enabled
end

--- Is this addon stood down — is ANY hold taken on the latch (slash-commands-§7)?
---
--- THE ONE QUESTION THE FEATURE PATH ASKS, and it replaced a read of
--- IsAddonEnabled that was the whole draw gate. Two holds means four states, and
--- the interesting one is the state a boolean cannot carry: perf-suspended AND
--- disabled, where releasing either hold must leave the addon down.
---
--- Answers `false` before core/LifecycleSetup.lua has published the latch, which
--- is the correct reading for that window: nothing can be holding a latch that
--- does not exist yet, and OnEnable arms it from the stored path before anything
--- draws.
-- Dot-defined with no receiver, like ResetCategoriesPage below: the body reads the latch
-- through NS rather than through the addon table, and every caller still uses the
-- colon form.
function PrettyChat.IsStoodDown()
    return (NS.Lifecycle and NS.Lifecycle:IsDown()) and true or false
end

-- ---------------------------------------------------------------------
-- General visibility (options-ui-§15) — the master switch's second dimension.
--
-- Every other addon in the collection reads this against a frame it draws. This
-- one draws no frame at all: its "display" is the chat text itself, so the four
-- canonical modes are honored by what ApplyStrings writes to _G[GLOBALNAME].
-- `never` restores every Blizzard original exactly as `Enable` off does, and the
-- two combat modes restore or re-apply them at the combat boundary.
-- ---------------------------------------------------------------------

function PrettyChat:GetVisibility()
    if not (self.db and self.db.profile) then return NS.GeneralDefaults.visibility end
    return self.db.profile.visibility or NS.GeneralDefaults.visibility
end

function PrettyChat:IsVisible()
    local mode = self:GetVisibility()
    if mode == "never"       then return false end
    if mode == "inCombat"    then return UnitAffectingCombat("player") and true or false end
    if mode == "outOfCombat" then return not UnitAffectingCombat("player") end
    return true                            -- "always", and anything unrecognized
end

-- The combat watcher, and it exists ONLY while a combat-scoped mode is stored.
--
-- Two of the four modes need the combat boundary; the other two do not, and this
-- addon has never had a combat path — which is the whole ground of the
-- `performance-§12` exemption in docs/ARCHITECTURE.md. So the frame is created
-- lazily on the first combat-scoped write and its two events are dropped again
-- the moment the mode leaves that set: a default install registers nothing, runs
-- nothing in combat, and the exemption stands unchanged.
--
-- A plain event frame rather than AceEvent-3.0, and that is the standard's own
-- carve-out rather than a deviation: events-frames-taint-§1 (Standard v2.65.0)
-- admits ONE lazily created private watcher for non-unit boundary events,
-- provided it is fully unregistered on stand-down, and such a watcher is listed
-- in docs/ARCHITECTURE.md ## Event Subscriptions with no Documented deviations
-- row. This one is exactly that: created on the first combat-scoped write, and
-- UnregisterAllEvents below takes both events down with the mode or the latch.
-- It is not a display frame and never becomes one — no size, no anchor, no
-- SetMovable — so the composed Master controls tab stays correctly `frameless`.
--
-- Registration goes through LibKa0s-Core's SafeRegisterEvents (bound as
-- NS.Util.SafeRegisterEvents by core/CoreSetup.lua): the C_EventUtils.IsEventValid
-- front gate, then a pcall, so a name the client has retired costs only itself.
-- Refused names land, once each, in NS.RejectedEvents, which the [Init] session
-- summary (core/DebugLogSetup.lua) surfaces.
local COMBAT_SCOPED = { inCombat = true, outOfCombat = true }
local WATCH_EVENTS  = { "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }
local combatWatcher
NS.RejectedEvents = NS.RejectedEvents or {}

-- The watcher's one handler. A state edge (debug-logging-§8, Diagnosis): one line per
-- boundary, naming WHICH boundary and the state the pass took from it, never one line
-- per string. Each edge is a real recompute with its own counts, so it is not the steady
-- state §9 silences.
local function onCombatEdge(_, event)
    local applied, restored = PrettyChat:ApplyStrings()
    NS.Debug("Visibility", "combat %s (%s) \226\134\146 applied %d restored %d",
        event == "PLAYER_REGEN_DISABLED" and "entered" or "left",
        PrettyChat:GetVisibility(), applied, restored)
    PrettyChat.ForgetApply()
end

-- The registration state, CHANGE-GATED (debug-logging-§9, quiet steady state):
-- SyncCombatWatch runs on every Reapply -- each latch arm, each profile event, each
-- visibility write -- and re-registers every time it is wanted, so only the first call
-- after a disarm is news. The gate is the console's (`DebugChanged`, DebugLogGates 1),
-- keyed on the watcher: it remembers nothing while logging is off, and a Clear or the
-- enable edge re-arms it, so the next pass after either states the watcher afresh. The
-- names the client refused ride that one arm line rather than repeating on every re-arm.
-- Asked through NS.DebugLog at call time; the library-absent stub answers false.
local WATCH_GATE = "combatWatch"

local function traceWatch(armed, n)
    local D = NS.DebugLog
    if not armed then
        D.DebugChanged(WATCH_GATE, "Events", "combat watch disarmed")
        return
    end
    if D.DebugChanged(WATCH_GATE, "Events", "combat watch armed: %d/%d events", n, #WATCH_EVENTS)
       and n < #WATCH_EVENTS then
        NS.Debug("Events", "rejected %s", table.concat(NS.RejectedEvents, ", "))
    end
end

--- The watcher as a diagnostics report reads it (debug-logging-§14): the frame, or nil
--- when no combat-scoped mode has been stored this session, the events it takes, and
--- whether the current state wants it armed. A READ: it builds nothing and registers
--- nothing, so the report can ask it while the addon is stood down.
function PrettyChat.CombatWatchState()
    local wanted = (not PrettyChat:IsStoodDown())
                   and COMBAT_SCOPED[PrettyChat:GetVisibility()] and true or false
    return combatWatcher, WATCH_EVENTS, wanted
end

--- Arm or disarm the combat watcher from the state as it is NOW.
---
--- THE LATCH IS THE FIRST TERM, and that placement is the stand-down (§7's
--- "hidden at the source, not imperatively"). A stood-down addon answers `wanted =
--- false` here no matter what visibility is stored, so the two registrations are
--- actually GONE rather than gated — and they stay gone, because every other
--- caller of this function (the visibility row's `set`, a profile switch) asks the
--- same first question. A stand-down that instead unregistered imperatively would
--- be undone by the next visibility change behind the switch's back, which is the
--- shape §7 names and refuses.
---
--- It is also the whole rebuild on the way back up: nothing is restored from a
--- snapshot taken on the way down, so a visibility changed while the addon was off
--- is honored the moment it comes back (performance-§6).
function PrettyChat:SyncCombatWatch()
    local wanted = (not self:IsStoodDown())
                   and COMBAT_SCOPED[self:GetVisibility()] and true or false
    if not (wanted or combatWatcher) then return end

    if not combatWatcher then
        combatWatcher = CreateFrame("Frame", "PrettyChatCombatWatcher")
        combatWatcher:SetScript("OnEvent", onCombatEdge)
    end

    if not wanted then
        -- UnregisterAllEvents rather than the two by name: this is the seam §7's
        -- registration assertion is made against, and an event added to the list
        -- above must not be able to survive here because somebody edited one list
        -- and not the other.
        combatWatcher:UnregisterAllEvents()
        traceWatch(false)
        return
    end
    traceWatch(true, NS.Util.SafeRegisterEvents(combatWatcher, WATCH_EVENTS, nil, NS.RejectedEvents))
end

-- ---------------------------------------------------------------------
-- THE TWO LATCH ARMS (slash-commands-§7, LibKa0s-Lifecycle-1.0)
--
-- ONE BODY, BOTH DIRECTIONS, and that is not a shortcut — it is the reason the
-- stand-down is total rather than a second teardown path beside the first. Both
-- of the things this addon does read the latch at their own source:
-- SyncCombatWatch above decides whether to be registered at all, and ApplyStrings
-- below decides whether a global carries our text or Blizzard's. So the honest
-- implementation of "go down" and of "come back up" is the same sentence — ask
-- the state as it is now and make the client agree with it — and writing two
-- would give this addon two mechanisms that must agree about what inert means
-- (anti-pattern #85's last clause).
--
-- It is NOT a draw gate. A draw gate leaves the registrations in place and
-- early-returns in the handler; this unregisters, and tests/test_disabled.lua
-- asserts on the registration set rather than on a handler's return value.
--
-- There is no timer to cancel, no frame to hide and no hook to undo: see
-- core/LifecycleSetup.lua's header for the full inventory and why it is empty.
-- ---------------------------------------------------------------------

-- How deep we are inside a settings write that will pay the pass itself. Not a
-- boolean: `resetall` resets rows through a batch that is itself inside no other,
-- but nesting is cheap to allow and a boolean that two writers cleared in the wrong
-- order would leave the suppression stuck on.
local batching = 0

--- Run `fn` as ONE act. A latch arm that fires inside it still does its
--- REGISTRATION work — that is the stand-down and it can never be deferred — but
--- leaves the pass over the globals and the panel refresh to the caller, which is
--- about to do both anyway.
---
--- settings/Schema.lua is the only caller, in two places: every row's `set`, which is
--- wrapped in this where the row is built because the schema runtime's `Set`
--- (LibKa0s-Schema-1.0) calls the row's `set` itself, and the batched `ResetRows`.
--- Without this, flipping `General.enabled` paid for one act twice:
--- the arm walked 79 globals and refreshed every page, and then the write seam did
--- it again (debug-logging-§10 counts that as one pass, one refresh, one line).
---
--- The depth is unwound on a raise, through the same xpcall-based helper the profile
--- events use, so an error inside a write cannot strand the suppression on and leave
--- every later stand-down silently skipping its pass.
function PrettyChat.Batch(fn)
    batching = batching + 1
    local function unwind() batching = batching - 1 end
    NS.Util.RunAct(fn, unwind)
    unwind()
end

--- Make the client agree with the latch and the stored settings as they are NOW.
--- Returns ApplyStrings' (applied, restored) counts so a caller can fold them into
--- its own one debug line.
---
--- SyncCombatWatch is UNCONDITIONAL and everything after it is not, and that split
--- is the section's own: standing down means the registrations are gone, which is
--- never somebody else's job to finish, while what the globals hold is a value the
--- write seam is already about to recompute.
function PrettyChat.Reapply()
    PrettyChat:SyncCombatWatch()
    if batching > 0 then return 0, 0 end
    local applied, restored = PrettyChat:ApplyStrings()
    if NS.Schema and NS.Schema.NotifyPanelChange then
        NS.Schema.NotifyPanelChange()   -- nil -> every category
    end
    return applied, restored
end

-- The latch calls these with no arguments, and it has already recorded the edge by
-- the time either runs (Lifecycle invariant 6), so both read a latch that already
-- says what they are for.
--
-- NO LINE HERE. The edge's `[Lifecycle]` line is the LIBRARY'S (Lifecycle minor 3):
-- core/LifecycleSetup.lua hands the latch the gated sink, and it writes one line per
-- edge naming the hold and the resulting set before either arm runs. A line here too
-- would be the same edge twice in the console. The counts of strings stay out of it
-- on purpose: they are the settings write's own [Apply] line, or the profile
-- switch's [Profile] one, written once that act is over (TraceApply below).
function PrettyChat.StandDown()
    -- The one timer this addon arms, the skin notice's combat retry, goes first: a retry that
    -- fired on a disabled addon would record the notice in db.global.skinNotice (PCS-1).
    if NS.CancelSkinNoticeRetry then NS.CancelSkinNoticeRetry() end
    -- The stepped console writes (PL-R-PrettyChat STEP): a Test report still filling, and the
    -- picker eye's quiet sample. Neither is left armed on a stood-down addon.
    if NS.DebugLog and NS.DebugLog.CancelReport then NS.DebugLog:CancelReport() end
    if NS.CancelSample then NS.CancelSample() end
    PrettyChat.Reapply()
    -- The first-run skin picker is a frame this addon shows: it goes down unmarked, so it comes
    -- back on the next login the addon stands up for (core/SkinSetup.lua).
    if NS.HideSkinPicker then NS.HideSkinPicker() end
end

function PrettyChat.StandUp()
    PrettyChat.Reapply()
end

function PrettyChat:IsCategoryEnabled(category)
    local catDB = self.db.profile.categories[category]
    if catDB and catDB.enabled ~= nil then
        return catDB.enabled
    end
    return NS.Defaults[category].enabled
end

function PrettyChat:IsStringEnabled(category, globalName)
    local catDB = self.db.profile.categories[category]
    if catDB and catDB.disabledStrings and catDB.disabledStrings[globalName] then
        return false
    end
    return true
end

function PrettyChat:EnsureCategoryDB(category)
    if not self.db.profile.categories[category] then
        self.db.profile.categories[category] = {}
    end
    return self.db.profile.categories[category]
end

function PrettyChat:ApplyStrings()
    -- The addon-wide toggle wins: when off, every Blizzard original is
    -- restored regardless of per-category / per-string state.
    --
    -- Iterate CATEGORY_ORDER (fixed order) and, within each category, a
    -- SORTED name list rather than pairs(NS.Defaults) (PC-16), so the order
    -- globals are written in is stable across /reload. No global is registered
    -- under two categories (PRETTYCHAT-R-02; settings/Schema.lua reports one at
    -- load if it ever is), so each _G key has exactly one writer here.
    -- The visibility mode rides the same gate as the master toggle: `never`, or a
    -- combat mode whose condition is not met, restores every original exactly as
    -- `Enable` off does. One gate rather than two, so there is one answer to
    -- "why is my chat unchanged".
    --
    -- THE FIRST TERM IS THE LATCH, NOT THE STORED BOOLEAN. It used to read
    -- `self:IsAddonEnabled()`, which made this line the whole of "disabled" — the
    -- draw gate slash-commands-§7 exists to end. It now asks whether ANY hold is
    -- taken, so the `perf` hold stands the overrides down exactly as the player's
    -- switch does, and neither can bring them back while the other is held.
    local addonEnabled = (not self:IsStoodDown()) and self:IsVisible()
    local applied, restored = 0, 0
    for _, category in ipairs(NS.Schema.CATEGORY_ORDER) do
        local catData = NS.Defaults[category]
        if catData and catData.strings then
            local catEnabled = addonEnabled and self:IsCategoryEnabled(category)
            for _, globalName in ipairs(NS.SortedStringNames(category)) do
                if catEnabled and self:IsStringEnabled(category, globalName) then
                    _G[globalName] = self:GetStringValue(category, globalName)
                    applied = applied + 1
                elseif self.snapshotKeys and self.snapshotKeys[globalName] then
                    -- The KEY SET decides, never the snapshotted value: a global
                    -- this client does not define snapshots as nil, and restoring
                    -- it to nil is the correct undo (PC-R-07). A global registered
                    -- since the last /reload is in neither table and is left
                    -- alone, which is the case this arm still has to skip. The
                    -- two tables are filled by the same pass, so a key here
                    -- guarantees an entry (possibly nil) there.
                    _G[globalName] = self.originalStrings[globalName]
                    restored = restored + 1
                end
            end
        end
    end
    -- Return the pass counts so the caller (Schema.Set / a reset / boot) can fold them into
    -- its own single debug line — one summary per pass, never per string (debug-logging-§9).
    return applied, restored
end

-- WHAT THE LAST PASS DID, AND WHY SOME MESSAGES ARE NOT REWRITTEN (debug-logging-§8, DC-3 of
-- docs/debug-coverage/2026-12-30/): `[Apply] applied 86 restored 8 (off: Money)`. Written by the acts
-- whose own line carries no counts (a setting, a reset, a profile copy), after that line; a combat
-- edge and a profile switch carry theirs. Through the console's change gate, so an act that leaves
-- the outcome as it was adds nothing (§9). The reason is worked out only while logging is on (§4).
local APPLY_GATE = "apply"

local function applyReason(addon)
    if addon.IsStoodDown() then return "stood down" end
    if not addon:IsVisible() then return "visibility '" .. tostring(addon:GetVisibility()) .. "'" end
    local off, messages = {}, 0
    for _, category in ipairs(NS.Schema.CATEGORY_ORDER) do
        if NS.Defaults[category] and not addon:IsCategoryEnabled(category) then
            off[#off + 1] = category
        elseif NS.Defaults[category] then
            for _, globalName in ipairs(NS.SortedStringNames(category)) do
                if not addon:IsStringEnabled(category, globalName) then messages = messages + 1 end
            end
        end
    end
    local why = {}
    if #off > 0 then why[1] = "off: " .. table.concat(off, ", ") end
    if messages > 0 then why[#why + 1] = messages .. (messages == 1 and " message off" or " messages off") end
    return table.concat(why, "; ")
end

--- A line of its own has just stated an outcome (a combat edge, a profile switch), so the next act
--- states what it did even when that matches the last [Apply] line. Nothing while logging is off.
function PrettyChat.ForgetApply() NS.DebugLog.DebugForget(APPLY_GATE) end

--- `applied` and `restored` are ApplyStrings' counts.
function PrettyChat.TraceApply(applied, restored)
    if not NS.Util.DebugOn() then return end
    local why = applyReason(PrettyChat)
    if why ~= "" then why = " (" .. why .. ")" end
    NS.DebugLog.DebugChanged(APPLY_GATE, "Apply", "applied %d restored %d%s", applied, restored, why)
end

-- The Categories page's Defaults button, and the Settings window's footer control
-- that forwards to it. options-ui-§13: a page's Defaults stays PAGE-WIDE, and its
-- blast radius MUST NOT narrow to the visible tab, so this is every message
-- category's rows (CATEGORY_ORDER minus the virtual General, which is its own
-- page) in ONE batch: one ApplyStrings pass, one panel refresh and one
-- `[Set] reset Categories: N rows` line (debug-logging-§10).
function PrettyChat.ResetCategoriesPage()
    local Schema = NS.Schema
    -- Formats typed and not saved go too (options-ui-§36): the library drops them on its own resets only.
    if NS.Helpers and NS.Helpers.DropSaveDrafts then NS.Helpers.DropSaveDrafts() end
    local list = {}
    for _, category in ipairs(Schema.CATEGORY_ORDER) do
        if category ~= "General" then
            for _, row in ipairs(Schema.RowsByCategory(category)) do list[#list + 1] = row end
        end
    end
    return Schema.ResetRows(list, Schema.CATEGORY_PAGE)
end

--- The global reset, and it is a PROFILE reset (options-ui-§12).
---
--- `Reset all to defaults` and AceDBOptions' own `Reset Profile` are the same act
--- across the whole collection: `db:ResetProfile()` on the ACTIVE profile, never a
--- second walk of the schema, and never a touch on another profile. Returns true
--- when the reset ran, false when there is no db to reset, so `/pc resetall`
--- confirms only a reset that happened (PCS-21).
---
--- It used to clear two keys by hand -- `enabled` and `categories` -- which was the
--- whole profile as this addon knew it in the moment the line was written, and is
--- the shape that quietly stops being true. Anything a later version stores beside
--- them survived a reset that took everything around it. AceDB empties the profile
--- IN PLACE (so anything holding db.profile keeps the live table), merges the
--- defaults back, and fires OnProfileReset -- which core/PrettyChat.lua answers by
--- re-running the migrations, re-applying every string and telling the panel.
---
--- IT DOES NOT REACH THE MINIMAP BUTTON, AND THAT IS THE POINT OF THE SCOPE.
--- `db.global.minimap` is LibDBIcon's own table and lives in the GLOBAL store
--- (NS.GlobalDefaults, defaults/Profile.lua), so a profile reset cannot touch
--- it: the player's minimap-button choice, and the angle they dragged the button to, both survive
--- this. launcher-§3 makes that a PROPERTY of the setting rather than a
--- consequence of the storage, and this addon satisfies it here because it has a
--- real `profile` section for the reset to empty — an addon that stores
--- everything in `db.global` would need an exemption instead.
---
--- ONE LINE, AND THE HANDLER WRITES IT (debug-logging-§10). A profile reset is
--- wholesale replacement, not a batch through the helper, so it is logged once by
--- the OnProfileReset handler as `[Set] reset profile '<name>' to defaults (N rows)`
--- and nothing here adds a second line. N is the rows the wipe actually changes,
--- and only this side can start the sum: nothing can count a change after it has
--- happened. So the count is taken first and parked on `pendingReset` for the
--- handler, which subtracts what still differs once the wipe has landed — the
--- rows a profile reset cannot reach, the minimap row among them, then cancel out
--- instead of being claimed. The parking is cleared even if the reset raises, so
--- it can never label a later reset AceDB starts on its own (that one logs
--- without a count). The count walks every setting for the line alone, so it is
--- taken only while logging is on (debug-logging-§4); `rows` is nil otherwise.
---
--- A RAISE STILL WRITES THE ONE LINE. The handler writes it, marked, when its
--- reload raises. When the raise comes first (inside AceDB, before the callback
--- fires) the handler never ran, so the line is written here, ending in
--- Util.STOPPED and counting what the wipe had changed by then: the parked count
--- less the rows that still differ. Then the error is raised again (NS.Util.RunAct).
function PrettyChat:ResetAll()
    local db = self.db
    if not (db and db.ResetProfile) then return false end
    local Schema = NS.Schema
    local pending = { rows = NS.Util.DebugOn() and Schema.CountChangedRows() or nil, logged = false }
    self.pendingReset = pending
    NS.Util.RunAct(function() db:ResetProfile() end, function()
        self.pendingReset = nil
        if pending.logged or not pending.rows then return end
        local ok, left = pcall(Schema.CountChangedRows)
        local n = ok and math.max(0, pending.rows - left) or 0
        NS.Debug("Set", "reset profile '%s' to defaults (%d rows)%s",
                 db.GetCurrentProfile and db:GetCurrentProfile() or "?", n, NS.Util.STOPPED)
    end)
    self.pendingReset = nil
    return true
end

-- Restore ONE string to its untouched default. A per-string reset must
-- clear BOTH per-string dimensions — the custom format AND the disable
-- flag — so it matches the full-reset semantics of ResetCategoriesPage /
-- ResetAll (which wipe every dimension at once). Resetting only the
-- format would leave a previously-disabled string half-reset. Both rows go
-- through the write helper's batched entry, so the pair costs one pass and
-- one `[Set] reset <Cat>.<NAME>: N rows` line rather than two of each.
function PrettyChat.ResetString(_, category, globalName)
    local Schema = NS.Schema
    local base = category .. "." .. globalName
    local list = {}
    list[#list + 1] = Schema.FindByPath(base .. ".enabled")
    list[#list + 1] = Schema.FindByPath(base .. ".format")
    Schema.ResetRows(list, base)
end

-- ---------------------------------------------------------------------
-- The conversion signature of a format string
-- ---------------------------------------------------------------------
--
-- ONE WALK, THREE READERS. The Preview synthesizes its arguments from this,
-- settings/Schema.lua's write gate compares against it, and
-- tests/test_defaults.lua checks the shipped defaults against Blizzard's with
-- it. The walk used to live in two places — buildSampleArgs here and a private
-- copy in the test suite — which meant the only thing that actually understood
-- what a format demands was a file the game never loads (PC-R-08).
--
-- Conversion type -> the class an argument must belong to. Only the class
-- matters: %d and %x both need a number, and swapping one for the other cannot
-- raise. `s` versus `int` is what raises.
local CONVERSION_CLASS = {
    s = "string",
    d = "int", i = "int", u = "int", x = "int", X = "int", o = "int", c = "int",
    f = "float", g = "float", e = "float", G = "float", E = "float",
}

-- One placeholder per class, for the Preview.
--
-- THE STRING SLOT BRINGS ITS OWN COLOR AND RESET. Live, a `%s` most often
-- receives an item or currency link, which carries its quality color and closes
-- it with its own `|r`; a player's color written before the slot does not run
-- on past it. The bare word previewed the opposite, so the placeholder is the
-- word in uncommon-quality green, closed the same way (TS-1). It is still the
-- bare word: it claims no link shape and names nobody, so it is valid in a
-- person slot too and on both clients.
local CLASS_SAMPLE = {
    string = "|cff1eff00Sample|r",
    int    = 42,
    float  = 1.5,
}

-- THE SLOTS THAT ARRIVE AS PLAIN TEXT, per string (TS-1 of 2026-12-14, widened by TS-1 of
-- 2026-12-30). A skill, zone, faction, creature or player name, a standing, a rank, a rested note
-- and a sum of money are not links: live, each draws in whatever color the format sets before its
-- slot, so the link-green placeholder above previews it wrong. Keyed by global name, each listing
-- the conversion indexes, in Blizzard's own argument order, that take the bare word `Sample`
-- instead. Only the slots where the plain argument is certain; a slot that may carry an item,
-- spell, recipe or collectible link keeps the link placeholder.
local PLAIN_SLOTS = {
    -- Skills and zones
    SKILL_RANK_UP        = { 1 },
    ERR_SKILL_UP_SI      = { 1 },
    ERR_SKILL_GAINED_S   = { 1 },
    ERR_ZONE_EXPLORED    = { 1 },
    ERR_ZONE_EXPLORED_XP = { 1 },

    -- Another player's name, beside an item that stays a link
    LOOT_ITEM                     = { 1 },
    LOOT_ITEM_MULTIPLE            = { 1 },
    LOOT_ITEM_PUSHED              = { 1 },
    LOOT_ITEM_PUSHED_MULTIPLE     = { 1 },
    LOOT_ITEM_BONUS_ROLL          = { 1 },
    LOOT_ITEM_BONUS_ROLL_MULTIPLE = { 1 },
    LOOT_DISENCHANT_CREDIT        = { 2 },
    CREATED_ITEM                  = { 1 },
    CREATED_ITEM_MULTIPLE         = { 1 },
    TRADESKILL_LOG_THIRDPERSON    = { 1 },
    OPEN_LOCK_OTHER               = { 1 },

    -- Money: the looter's name and every sum
    LOOT_MONEY                   = { 1, 2 },
    LOOT_MONEY_REFUND            = { 1 },
    LOOT_MONEY_SPLIT             = { 1 },
    YOU_LOOT_MONEY               = { 1 },
    YOU_LOOT_MONEY_GUILD         = { 1, 2 },
    YOU_LOOT_MONEY_MOD           = { 1, 2 },
    GENERIC_MONEY_GAINED_RECEIPT = { 1 },
    ERR_QUEST_REWARD_MONEY_S     = { 1 },

    -- Reputation: factions, guilds and standings
    FACTION_STANDING_CHANGED                = { 1, 2 },
    FACTION_STANDING_CHANGED_GUILD          = { 1 },
    FACTION_STANDING_CHANGED_GUILDNAME      = { 1, 2 },
    FACTION_STANDING_DECREASED              = { 1 },
    FACTION_STANDING_DECREASED_GENERIC      = { 1 },
    FACTION_STANDING_INCREASED              = { 1 },
    FACTION_STANDING_INCREASED_ACH_BONUS    = { 1 },
    FACTION_STANDING_INCREASED_BONUS        = { 1 },
    FACTION_STANDING_INCREASED_DOUBLE_BONUS = { 1 },
    FACTION_STANDING_INCREASED_GENERIC      = { 1 },
    FACTION_STANDING_INCREASED_GUARDIAN     = { 1 },

    -- Experience: the creature, then the rested amount and its name
    COMBATLOG_XPGAIN_EXHAUSTION1       = { 1, 3, 4 },
    COMBATLOG_XPGAIN_EXHAUSTION1_GROUP = { 1, 3, 4 },
    COMBATLOG_XPGAIN_EXHAUSTION1_RAID  = { 1, 3, 4 },
    COMBATLOG_XPGAIN_EXHAUSTION2       = { 1, 3, 4 },
    COMBATLOG_XPGAIN_EXHAUSTION2_GROUP = { 1, 3, 4 },
    COMBATLOG_XPGAIN_EXHAUSTION2_RAID  = { 1, 3, 4 },
    COMBATLOG_XPGAIN_EXHAUSTION4       = { 1, 3, 4 },
    COMBATLOG_XPGAIN_EXHAUSTION4_GROUP = { 1, 3, 4 },
    COMBATLOG_XPGAIN_EXHAUSTION4_RAID  = { 1, 3, 4 },
    COMBATLOG_XPGAIN_EXHAUSTION5       = { 1, 3, 4 },
    COMBATLOG_XPGAIN_EXHAUSTION5_GROUP = { 1, 3, 4 },
    COMBATLOG_XPGAIN_EXHAUSTION5_RAID  = { 1, 3, 4 },
    COMBATLOG_XPGAIN_FIRSTPERSON       = { 1 },
    COMBATLOG_XPGAIN_FIRSTPERSON_GROUP = { 1 },
    COMBATLOG_XPGAIN_FIRSTPERSON_RAID  = { 1 },
    COMBATLOG_XPGAIN_QUEST             = { 2, 3 },

    -- Honor: the player killed, their rank, then the rested amount and its name
    COMBATLOG_DISHONORGAIN                  = { 1 },
    COMBATLOG_HONORGAIN                     = { 1, 2 },
    COMBATLOG_HONORGAIN_EXHAUSTION1         = { 1, 2, 4, 5 },
    COMBATLOG_HONORGAIN_NO_RANK             = { 1 },
    COMBATLOG_HONORGAIN_NO_RANK_EXHAUSTION1 = { 1, 3, 4 },
}
NS.PLAIN_SLOTS = PLAIN_SLOTS
local PLAIN_SAMPLE = "Sample"

-- The one conversion whose class does not preview usefully: `%c` is an int like
-- every other integer conversion, and the class sample 42 renders as `*`. 65
-- renders as `A`, which is what a player reading a sample line expects to see.
local TYPE_SAMPLE = { c = 65, C = 65 }

-- The ordered conversion sequence of a format string, honoring WoW's positional
-- `%n$type` form: strip `%%` escapes first, then read
-- [flags][width][.precision]type. A positional specifier lands at its index; a
-- gap left by `%3$s` with no `%1$`/`%2$` is recorded as "gap" so it can never
-- silently match a real type. Returns the array with its length on `.n` —
-- `#seq` is unsafe once a gap has been filled by a later positional write — and
-- the raw conversion letters alongside it on `.types`, for the one caller (the
-- Preview) that needs more than the class.
--
-- Positional `%n$type` is honored so non-enUS locales, which rearrange freely,
-- are read correctly rather than treated as a longer append-order list.
function NS.ConversionSequence(fmt)
    local seq, appendIdx, maxIdx = { types = {} }, 0, 0
    if type(fmt) ~= "string" then
        seq.n = 0
        return seq
    end
    local clean = fmt:gsub("%%%%", "")
    for posCap, ftype in clean:gmatch("%%(%d*%$?)[%-+ #0]*%d*%.?%d*([%a])") do
        local class = CONVERSION_CLASS[ftype] or ("unknown:" .. ftype)
        local idx
        if posCap:sub(-1) == "$" then
            idx = tonumber(posCap:sub(1, -2))
            if idx and idx <= 0 then idx = nil end
        else
            appendIdx = appendIdx + 1
            idx = appendIdx
        end
        if idx then
            seq[idx], seq.types[idx] = class, ftype
            if idx > maxIdx then maxIdx = idx end
        end
    end
    for i = 1, maxIdx do seq[i] = seq[i] or "gap" end
    seq.n = maxIdx
    return seq
end

-- `[string,int]` — the shape a refusal message and a failing assertion both
-- quote, so the two read the same way.
function NS.DescribeSequence(seq)
    local parts = {}
    for i = 1, (seq and seq.n or 0) do parts[i] = seq[i] end
    return "[" .. table.concat(parts, ",") .. "]"
end

-- Is `seq` a positional prefix of `reference` — never longer, never
-- class-mismatched at a position it shares? Dropping trailing conversions is
-- safe (string.format ignores surplus ARGUMENTS); asking for one more than the
-- caller passes is the raise.
function NS.SequenceIsPrefix(seq, reference)
    if seq.n > reference.n then return false end
    for i = 1, seq.n do
        if seq[i] ~= reference[i] then return false end
    end
    return true
end

-- ---------------------------------------------------------------------
-- Test — synthesize sample chat messages from each active format string
-- ---------------------------------------------------------------------
--
-- Placeholder values typed to match each conversion, read off the one walk
-- above. An unrecognized conversion gets a string, which is what it got before:
-- string.format will raise on it either way, and the Preview reports that raise.
local function buildSampleArgs(fmt, globalName)
    local seq = NS.ConversionSequence(fmt)
    local args = {}
    -- Every slot filled, including the gaps a bare `%3$s` leaves: without this
    -- string.format would receive nils for slots 1 and 2.
    for i = 1, seq.n do
        args[i] = TYPE_SAMPLE[seq.types[i]] or CLASS_SAMPLE[seq[i]] or "?"
    end
    -- A string's plain-text slots take the bare word (PLAIN_SLOTS). Only a slot the
    -- walk read as a string: a reworded format that moved its %s keeps a typed arg.
    local plain = globalName and PLAIN_SLOTS[globalName]
    if plain then
        for _, i in ipairs(plain) do
            if seq[i] == "string" then args[i] = PLAIN_SAMPLE end
        end
    end
    return args, seq.n
end

-- Published for the write gate (settings/Schema.lua's refusedBySignature), which
-- renders a candidate format against the arguments its DEFAULT asks for: the one
-- way to catch a lone % the conversion walk above silently skips (PCS-2).
NS.SampleArgs = buildSampleArgs

-- Render a single format string with synthesized sample args, returning
-- the rendered line (or nil + error message on string.format failure).
-- Shared by `PrettyChat:Test()`, the settings panel's per-string Preview and
-- list hover, and the diagnostics render check — keeps them in lockstep on
-- placeholder choices and positional-arg handling. `globalName` is optional: the
-- string the format belongs to, which picks its plain-text slots (PLAIN_SLOTS).
function NS.RenderSample(fmt, globalName)
    if type(fmt) ~= "string" or fmt == "" then return nil, "(empty format)" end
    local args, n = buildSampleArgs(fmt, globalName)
    local ok, result = pcall(string.format, fmt, unpack(args, 1, n))
    if ok then return result end
    return nil, result
end

-- Render one format string for the report, turning a string.format failure into a
-- gray `(error: ...)` line rather than letting it propagate. Second return is the
-- errored flag, which feeds the report's error tally.
local function renderOrError(pal, fmt, globalName)
    local rendered, err = NS.RenderSample(fmt, globalName)
    if rendered then return rendered, false end
    return paint(pal.muted, "(error: " .. tostring(err) .. ")"), true
end

-- A nil filter matches every category; a formatstring filter is category-blind.
local function categoryMatches(filter, category)
    return not filter or filter.kind ~= "category" or filter.value == category
end

-- The sorted, filter-surviving global names of one category, in the shared order
-- NS.SortedStringNames decides (PC-16). Always a NEW table: the cached array is
-- read-only, and filtering it in place would shrink every later walk.
local function collectNames(category, filter)
    local names = {}
    for _, globalName in ipairs(NS.SortedStringNames(category)) do
        if not filter or filter.kind ~= "formatstring" or filter.value == globalName then
            names[#names + 1] = globalName
        end
    end
    return names
end

-- Blizzard's pristine format for one global. The snapshot's KEY SET is the
-- authority, the same one ApplyStrings restores by (PC-R-07): a key the OnEnable
-- pass looked at answers its snapshotted value, and a snapshotted nil is a real
-- answer — this client never defined the global. Falling through to _G there
-- would answer PrettyChat's own override, which ApplyStrings has written into
-- that global (PRETTYCHAT-R-05). The live global is consulted only for a key
-- registered since the last /reload, which the snapshot never saw (it is
-- load-time — see ARCHITECTURE's Known Limitations).
--
-- ONE READER, TWO SURFACES. `/pc test`'s Original line and the settings panel's
-- read-only Original box are answers to the same question and used to consult
-- different sources — this snapshot here, the shipped GlobalStrings/ dump there
-- (PC-R-04) — which is drift by construction: the dump is a build artifact of
-- one client patch and the snapshot is what THIS client actually loaded, so on
-- any patch that reworded a string the panel showed a player something the game
-- no longer says. Both surfaces call this.
function NS.OriginalFormat(addon, globalName)
    if addon and addon.snapshotKeys and addon.snapshotKeys[globalName] then
        return addon.originalStrings[globalName]
    end
    return _G[globalName]
end

-- One string's three-line block: name, the rendered Blizzard original, the
-- rendered configured value, then a blank separator. Returns true when either
-- render errored.
--
-- `emit` is the report's OUTPUT SINK, threaded from Test rather than read off NS:
-- the settings panel's Test button writes the whole report into the debug console
-- while `/pc test` keeps writing it to chat, and both must be the same report.
local function printStringRow(emit, pal, addon, category, globalName)
    emit(paint(pal.label, L["Name: "]) .. globalName)

    -- A nil original (the client never defined the global) reads as the same
    -- placeholder the panel's Original box shows, and is not an error: there is
    -- nothing to render, and RenderSample would call it an empty format.
    local origFmt = NS.OriginalFormat(addon, globalName)
    local origLine, origErr = paint(pal.muted, L["(original not available)"]), false
    if origFmt ~= nil then origLine, origErr = renderOrError(pal, origFmt, globalName) end
    emit(paint(pal.label, L["Original: "]) .. origLine)

    local newFmt = addon:GetStringValue(category, globalName)
    local newLine, newErr = renderOrError(pal, newFmt, globalName)
    emit(paint(pal.label, L["Formatted: "]) .. newLine)

    emit("")

    return newErr or origErr
end

-- One category's block: the gold header, then every string row. Returns the
-- printed / errored counts this block contributed.
--
-- A category whose own Enable is off says so under its header (PC-22): the preview
-- still renders every string, because it ignores the toggles, but the player who
-- pressed a category's "Test this category" with that category off is told its
-- strings are inactive in live chat, as the button's tooltip promises. The header is the word
-- `/pc test category` takes; the note names the switch as the page does (Schema.CategoryLabel).
local function printCategoryBlock(emit, pal, addon, category, names)
    emit(paint(pal.head, L["Category: "] .. category))
    if not addon:IsCategoryEnabled(category) then
        emit(paint(pal.note, L["(Enable %s is off — these formats aren't being applied to live chat)"]
            :format(NS.Schema.CategoryLabel(category))))
    end
    emit("")

    local printed, errored = 0, 0
    for _, globalName in ipairs(names) do
        if printStringRow(emit, pal, addon, category, globalName) then
            errored = errored + 1
        else
            printed = printed + 1
        end
    end
    return printed, errored
end

local function printFooter(emit, pal, printed, errored)
    -- One key per plural form rather than a concatenated "string"/"strings", so
    -- a translator gets each whole phrase (PCS-18).
    local footer = (printed == 1 and L["end of test output (%d string shown"]
        or L["end of test output (%d strings shown"]):format(printed)
    if errored > 0 then
        footer = footer .. L[", %d errored"]:format(errored)
    end
    emit(paint(pal.note, footer .. ")"))
end

-- What General visibility does to live chat, keyed by its stored value, for the modes that hold
-- messages back; `always`, and a value this table does not know, has no line, as
-- PrettyChat:IsVisible reads them. ONE HOME, TWO SURFACES: the Categories page's gate notice
-- (settings/Panel.lua's GATE_NOTES) and the Test report below say the same sentence. The two combat
-- modes say when rewriting IS active rather than claiming it is off.
NS.VISIBILITY_NOTES = {
    never       = L["Messages are not rewritten while General visibility is Never (General > Master controls)."],
    inCombat    = L["Messages are rewritten only in combat, because General visibility is Only in combat (General > Master controls)."],
    outOfCombat = L["Messages are rewritten only out of combat, because General visibility is Only out of combat (General > Master controls)."],
}

-- The report's note on what keeps the whole addon out of live chat, or nil. Stood down wins:
-- nothing is rewritten then, whatever visibility says.
local function reportGateNote(addon)
    if addon:IsStoodDown() then
        return L["(addon is currently disabled — these formats aren't being applied to live chat)"]
    end
    return NS.VISIBILITY_NOTES[addon:GetVisibility()]
end

-- Print every format string in a per-category block. For each string
-- show the global name, the rendered Blizzard original (from the
-- snapshot taken in OnEnable), and the rendered PrettyChat-configured
-- value — so the user can diff side by side regardless of the master
-- / per-category / per-string toggles. The toggles ONLY affect what
-- ApplyStrings writes to live chat; this preview is for the user.
--
-- `filter` is nil (= every string) or one of:
--   { kind = "category",     value = <canonical category name> }
--   { kind = "formatstring", value = <UPPERCASE_GLOBAL_NAME> }
-- The slash dispatch (runTest) is responsible for canonicalizing the
-- value before calling — Test only does an equality check.
--
-- `sink` is where the report goes. BOTH CALLERS PASS THE DEBUG CONSOLE'S WRITER:
-- the settings panel's Test button, and `/pc test`, which routes through the same
-- `PrettyChat:TestToConsole` (settings/Panel.lua). A few-hundred-line preview belongs in a
-- window with a scrollbar and a copy button, not in the chat frame the addon exists
-- to keep readable -- and that was true of the verb as much as of the button, which
-- is why they no longer disagree. One name, one act.
--
-- It still DEFAULTS to NS.Print, and the default is still the right one: on a
-- degraded load where LibKa0s-DebugLog-1.0 never registered, TestToConsole sees the
-- library is absent and calls Test with NO sink, so the report goes to chat rather
-- than into the console stub's no-op Add (PRETTYCHAT-R-06). NS.Print's own
-- destination is untouched either way; the sink is a parameter, not a redirection.
function PrettyChat:Test(filter, sink)
    local emit = sink or NS.Print
    local pal = reportPalette(sink ~= nil)
    emit(paint(pal.note, L["sample of every format string (preview ignores enable toggles):"]))
    local gateNote = reportGateNote(self)
    if gateNote then emit(paint(pal.note, gateNote)) end

    local printed, errored = 0, 0
    local emittedAny = false
    for _, category in ipairs(NS.Schema.CATEGORY_ORDER) do
        if categoryMatches(filter, category) then
            local names = collectNames(category, filter)
            if #names > 0 then
                emittedAny = true
                local p, e = printCategoryBlock(emit, pal, self, category, names)
                printed, errored = printed + p, errored + e
            end
        end
    end

    if not emittedAny then
        emit(paint(pal.note, L["(no matching strings)"]))
        return
    end

    printFooter(emit, pal, printed, errored)
end
