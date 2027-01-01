-- tests/test_debug_coverage.lua — the debug console's CONTENT (debug-logging-§8, the
-- Diagnosis checklist, and §9's quiet steady state), as docs/debug.md's `## Coverage`
-- section lists it. test_debuglog.lua owns the console's wiring and the [Set] lines;
-- this suite owns the lines a support read of a pasted log needs beyond them: the
-- combat edges, the watcher's registration, the command as typed, the refusals with
-- their guard, the caught errors, the Categories page's view switches, the two
-- state tails of the [Init] summary, and the lines LibKa0s writes through this addon's
-- sink (Slash's refusals, Lifecycle's edges, the Options combat lock; LibKa0s v1.65.0),
-- each pinned as ONE line, never a host copy beside it.
--
-- Each case captures the buffer from a mark, so "no new line" means none at all.

local ctx  = _G.PC_TEST
local t    = ctx.t
local test = ctx.test

local function since(D, from)
    local out = {}
    for i = from + 1, #D.buffer do out[#out + 1] = D.buffer[i] end
    return out
end

local function count(lines, needle)
    local n = 0
    for _, line in ipairs(lines) do
        if line:find(needle, 1, true) then n = n + 1 end
    end
    return n
end

-- A fresh instance with logging on, so no other suite's state reaches the buffer.
local function logging(opts)
    local inst = ctx.loadAddon(opts)
    inst.NS.DebugLog:SetEnabled(true)
    inst.NS.DebugLog:Clear()
    return inst, inst.NS.DebugLog
end

local function watcher(env) return env._frames.byName["PrettyChatCombatWatcher"] end

-- ---- combat edges (Diagnosis: state edges) ----------------------------------

-- red under: the pre-060 line `inCombat → applied N restored M`, which logged the
-- mode and never said which boundary fired, so a paste could not tell entering
-- combat from leaving it.
test("each combat boundary is one line naming the edge and the state it took", function()
    local inst, D = logging()
    inst.NS.Schema.Set("General.visibility", "inCombat")
    local from = #D.buffer
    inst.env.__inCombat = true
    watcher(inst.env):FireScript("OnEvent", "PLAYER_REGEN_DISABLED")
    inst.env.__inCombat = false
    watcher(inst.env):FireScript("OnEvent", "PLAYER_REGEN_ENABLED")
    local lines = since(D, from)
    t.eq(#lines, 2, "one line per boundary: " .. table.concat(lines, " / "))
    t.truthy(lines[1]:find("[Visibility] combat entered (inCombat)", 1, true), lines[1])
    t.truthy(lines[1]:find("applied %d+ restored 0$"), "entering applies: " .. lines[1])
    t.truthy(lines[2]:find("[Visibility] combat left (inCombat)", 1, true), lines[2])
    t.truthy(lines[2]:find("applied 0 restored %d+$"), "leaving restores: " .. lines[2])
end)

-- ---- the watcher's registration (Diagnosis: state edges; §9 quiet steady state) --

-- red under: a SyncCombatWatch with no registration trace, where a combat mode that
-- never took effect left nothing in the log to show whether the watcher was armed.
test("arming and disarming the combat watcher is one line each", function()
    local inst, D = logging()
    inst.NS.Schema.Set("General.visibility", "outOfCombat")
    t.eq(count(since(D, 0), "[Events] combat watch armed: 2/2 events"), 1, "armed, once")
    local from = #D.buffer
    inst.NS.Schema.Set("General.visibility", "always")
    t.eq(count(since(D, from), "[Events] combat watch disarmed"), 1, "disarmed, once")
end)

-- QUIET STEADY STATE. SyncCombatWatch re-registers on every Reapply; red under a
-- trace that logged the registration on every call rather than on its change.
test("re-arming an armed watcher logs nothing, however often it runs", function()
    local inst, D = logging()
    inst.NS.Schema.Set("General.visibility", "inCombat")
    local from = #D.buffer
    for _ = 1, 25 do inst.addon.Reapply() end
    t.eq(#since(D, from), 0, "25 passes with nothing changed add no line")
    inst.NS.Schema.Set("General.visibility", "never")
    from = #D.buffer
    for _ = 1, 25 do inst.addon.Reapply() end
    t.eq(#since(D, from), 0, "nor do 25 passes over a disarmed watcher")
end)

-- QUIET STEADY STATE for the refused-name line, which used to repeat on every re-arm.
test("a refused event name is logged once per arming, not once per pass", function()
    local inst, D = logging({ mock = function(m)
        m.__badEvents = { PLAYER_REGEN_DISABLED = true }
        m.C_EventUtils = nil
    end })
    inst.NS.Schema.Set("General.visibility", "inCombat")
    for _ = 1, 10 do inst.addon.Reapply() end
    local lines = since(D, 0)
    t.eq(count(lines, "[Events] rejected PLAYER_REGEN_DISABLED"), 1, "one rejected line")
    t.eq(count(lines, "combat watch armed: 1/2 events"), 1, "on the one arm line's heels")
end)

-- ---- the [Init] summary's state tails (Diagnosis: stand-down, dependencies) -----

test("the [Init] summary carries no state tail on a plain enabled install", function()
    local inst = ctx.loadAddon()
    local summary = inst.NS.DebugLog.SessionSummary()
    t.falsy(summary:find("stood down", 1, true), summary)
    t.falsy(summary:find("chat addons", 1, true), summary)
end)

-- red under: a summary without the tail. The stand-down edge is taken in OnEnable,
-- while the session-only flag is off, so no [Lifecycle] line can record it.
test("the [Init] summary names the holds of a stood-down addon", function()
    local inst = ctx.loadAddon()
    inst.NS.Schema.Set("General.enabled", false)
    t.truthy(inst.NS.DebugLog.SessionSummary():find(", stood down: disabled", 1, true),
        inst.NS.DebugLog.SessionSummary())
end)

-- red under: a summary without the tail, where the first explanation for "my format
-- does not show" (another addon rewriting chat) was only in the diagnostics report.
test("the [Init] summary names a loaded chat-rewriting addon", function()
    local inst = ctx.loadAddon()
    inst.env.C_AddOns.IsAddOnLoaded = function(name) return name == "ElvUI" end
    t.truthy(inst.NS.DebugLog.SessionSummary():find(", chat addons: ElvUI", 1, true),
        inst.NS.DebugLog.SessionSummary())
end)

-- ---- the command as typed, and the host's refusals (Diagnosis: refusals) ---------

-- red under: an OnSlashCommand with no trace, where a pasted log showed a setting
-- change or nothing at all and never what the player typed.
test("a slash command is one [Cmd] line, as typed, with pipes doubled", function()
    local inst, D = logging()
    inst.addon:OnSlashCommand("version")
    inst.addon:OnSlashCommand("get Loot.|cffff0000x")
    local lines = since(D, 0)
    t.eq(lines[1] and lines[1]:match("%[Cmd%] .*$"), "[Cmd] /pc version", lines[1])
    t.truthy(count(lines, "[Cmd] /pc get Loot.||cffff0000x") == 1,
        "a pipe reads as typed: " .. table.concat(lines, " / "))
end)

test("a command sent with logging off leaves no line", function()
    local inst = ctx.loadAddon()
    local D = inst.NS.DebugLog
    D:Clear()
    inst.addon:OnSlashCommand("version")
    t.eq(#D.buffer, 0, "the gate holds")
end)

-- red under: a [Cmd] line without the tail. The tail names the holds behind the
-- command; the refusal itself is the library's own line (the next section).
test("a command on a stood-down addon names the holds", function()
    local inst, D = logging()
    inst.NS.Schema.Set("General.enabled", false)
    local from = #D.buffer
    inst.addon:OnSlashCommand("test")
    t.eq(count(since(D, from), "[Cmd] /pc test (stood down: disabled)"), 1,
        table.concat(since(D, from), " / "))
end)

-- red under: the host's refusals printing to chat alone, so the log said a command
-- arrived and never why nothing happened.
test("a refused command names the guard", function()
    local inst, D = logging()
    inst.addon:OnSlashCommand("list Nope")
    inst.addon:OnSlashCommand("reset Loot")
    inst.addon:OnSlashCommand("test category Nope")
    inst.addon:OnSlashCommand("test category General")
    inst.addon:OnSlashCommand("test formatstring NOPE")
    inst.addon:OnSlashCommand("debug sideways")
    local lines = since(D, 0)
    t.eq(count(lines, "[Cmd] list refused: unknown category 'Nope'"), 1, "list")
    t.eq(count(lines, "[Cmd] reset refused: 'Loot' is a category, not a path"), 1, "reset")
    t.eq(count(lines, "[Cmd] test refused: unknown category 'Nope'"), 1, "test category")
    t.eq(count(lines, "[Cmd] test refused: unknown category 'General'"), 1,
        "test category General (a page, not a test category)")
    t.eq(count(lines, "[Cmd] test refused: unknown format string 'NOPE'"), 1, "test formatstring")
    t.eq(count(lines, "[Cmd] debug refused: unknown form 'sideways'"), 1, "debug")
end)

-- ---- caught errors (Diagnosis: errors caught) ----------------------------------

-- red under: NotifyPanelChange's bare pcall, which swallowed a raising refresher
-- with no trace at all. And once per distinct error: red under a line per write.
test("a raising refresher is one [UI] line, however many writes reach it", function()
    local inst, D = logging()
    local Schema = inst.NS.Schema
    Schema.RegisterRefresher("Loot", function() error("panel exploded", 0) end)
    for _ = 1, 5 do Schema.NotifyPanelChange("Loot") end
    Schema.NotifyPanelChange(nil)
    local lines = since(D, 0)
    t.eq(count(lines, "[UI] refresher Loot failed: panel exploded"), 1, table.concat(lines, " / "))
    Schema.RegisterRefresher("Loot", nil)
end)

test("a caught error seen with logging off is still reported once logging is on", function()
    local inst = ctx.loadAddon()
    local D, Util = inst.NS.DebugLog, inst.NS.Util
    Util.TraceCaught("UI", "site", "boom")
    D:SetEnabled(true)
    D:Clear()
    Util.TraceCaught("UI", "site", "boom")
    Util.TraceCaught("UI", "site", "boom")
    t.eq(#D.buffer, 1, "the first sighting with the flag on is the one line")
end)

-- ---- view switches (§8: view open / tab switches) -------------------------------

-- red under: a Categories strip whose onSelect traced nothing, where a paste showed
-- [Set] lines for a tab the log never said the player was on.
test("a Categories tab switch and a string selection are one [UI] line each", function()
    local inst, D = logging()
    local fixture = dofile(ctx.root .. "/tests/panel_fixture.lua")(inst.NS)
    fixture.panelFrame(inst.env, "Categories"):Show()
    local money
    for _, b in ipairs(fixture.tabButtons("Categories")) do
        if b.text == "Money" then money = b end
    end
    local from = #D.buffer
    money:FireScript("OnClick")
    t.eq(count(since(D, from), "[UI] categories tab Money"), 1, table.concat(since(D, from), " / "))
    local tree
    for _, child in ipairs(inst.NS.Helpers.__panelFor("Categories").scroll.children) do
        if child.type == "TreeGroup" then tree = child end
    end
    local second = tree.tree[2].value
    from = #D.buffer
    tree:Fire("OnGroupSelected", second)
    t.eq(count(since(D, from), "[UI] Money string " .. second), 1, table.concat(since(D, from), " / "))
end)

-- ---- the library's own lines, through this addon's sink (LibKa0s v1.65.0) ----------

local function tagged(lines, tag)
    local out = {}
    for _, line in ipairs(lines) do
        if line:find("[" .. tag .. "]", 1, true) then out[#out + 1] = line end
    end
    return out
end

-- red under: a Slash descriptor with no `debug` (the refusal reached chat alone), and
-- under a host that logged the refusal too (two lines for one refusal).
test("the dispatcher's own refusals land in this log, one line each", function()
    local inst, D = logging()
    inst.NS.Schema.Set("General.enabled", false)
    local from = #D.buffer
    inst.addon:OnSlashCommand("test")
    local lines = since(D, from)
    t.eq(count(lines, "[Cmd] refused test: disabled"), 1, table.concat(lines, " / "))
    t.eq(count(lines, "refused test"), 1, "and no second copy of it")
    t.eq(#lines, 2, "the command as typed, then the library's refusal: " .. table.concat(lines, " / "))
    inst.NS.Schema.Set("General.enabled", true)
    from = #D.buffer
    inst.addon:OnSlashCommand("frobnicate")
    inst.addon:OnSlashCommand("get Nope.x")
    lines = since(D, from)
    t.eq(count(lines, "[Cmd] refused frobnicate: unknown verb"), 1, table.concat(lines, " / "))
    t.eq(count(lines, "[Cmd] refused get Nope.x: not found"), 1, table.concat(lines, " / "))
    t.eq(#tagged(lines, "Cmd"), 4, "two commands, two refusals: " .. table.concat(lines, " / "))
end)

-- A host verb's refusal stays this addon's line and gains no library copy.
test("a host verb's refusal is the host's line alone", function()
    local inst, D = logging()
    inst.addon:OnSlashCommand("list Nope")
    local lines = since(D, 0)
    t.eq(count(lines, "[Cmd] list refused: unknown category 'Nope'"), 1, table.concat(lines, " / "))
    t.eq(count(lines, "refused list"), 0, "the library writes nothing for a verb it does not own")
end)

-- red under: a Lifecycle descriptor with no `debug`, and under the arms' own
-- `stood down -> holds` / `stood up -> no holds` lines kept beside the library's.
test("a stand-down and a stand-up edge are the library's one line each", function()
    local inst, D = logging()
    local from = #D.buffer
    inst.NS.Schema.Set("General.enabled", false)
    local lines = tagged(since(D, from), "Lifecycle")
    t.eq(#lines, 1, "one line for the edge: " .. table.concat(lines, " / "))
    t.truthy(lines[1] and lines[1]:find("[Lifecycle] stood down: added disabled (holds: disabled)", 1, true),
        lines[1])
    from = #D.buffer
    inst.NS.Lifecycle:Hold(inst.NS.HOLD_DISABLED)
    t.eq(#tagged(since(D, from), "Lifecycle"), 0, "a call that fires no edge writes nothing")
    from = #D.buffer
    inst.NS.Schema.Set("General.enabled", true)
    lines = tagged(since(D, from), "Lifecycle")
    t.eq(#lines, 1, "one line for the edge back up: " .. table.concat(lines, " / "))
    t.truthy(lines[1] and lines[1]:find("[Lifecycle] stood up: released disabled (holds: none)", 1, true),
        lines[1])
end)

-- red under: an Options descriptor whose `debug` went nowhere, and under a host
-- onSelect that ran (and traced its own [UI] line) under the lock.
test("a tab switch refused by the combat lock is the library's one [Cfg] line", function()
    local inst, D = logging()
    local fixture = dofile(ctx.root .. "/tests/panel_fixture.lua")(inst.NS)
    fixture.panelFrame(inst.env, "Categories"):Show()
    local money
    for _, b in ipairs(fixture.tabButtons("Categories")) do
        if b.text == "Money" then money = b end
    end
    local from = #D.buffer
    inst.env.InCombatLockdown = function() return true end
    money:FireScript("OnClick")
    money:FireScript("OnClick")
    inst.env.InCombatLockdown = function() return false end
    local lines = since(D, from)
    t.eq(count(lines, "[Cfg] tab Money refused (in combat)"), 1,
        "once per combat, however often it is clicked: " .. table.concat(lines, " / "))
    t.eq(count(lines, "[UI] categories tab Money"), 0, "the host's switch did not run")
end)

-- ---- the console's change gates (DebugLogGates 1) -------------------------------

-- red under: the hand-rolled `watchArmed` memo, which a Clear never re-armed, so a
-- cleared console stayed silent about an armed watcher until it next changed.
test("a Clear re-arms the watcher's change gate, and the steady state stays quiet", function()
    local inst, D = logging()
    inst.NS.Schema.Set("General.visibility", "inCombat")
    D:Clear()
    inst.addon.Reapply()
    t.eq(count(since(D, 0), "[Events] combat watch armed: 2/2 events"), 1,
        "the first pass after the Clear states the watcher: " .. table.concat(since(D, 0), " / "))
    local from = #D.buffer
    for _ = 1, 10 do inst.addon.Reapply() end
    t.eq(#since(D, from), 0, "and the passes after it add nothing")
end)

-- red under: a watcher memo taken while logging was off, which kept the first pass
-- after `/pc debug on` silent about a watcher armed at login.
test("the watcher armed while logging was off is stated on the first pass after enable", function()
    local inst = ctx.loadAddon()
    local D = inst.NS.DebugLog
    inst.NS.Schema.Set("General.visibility", "inCombat")
    D:SetEnabled(true)
    D:Clear()
    inst.addon.Reapply()
    t.eq(count(since(D, 0), "[Events] combat watch armed: 2/2 events"), 1, table.concat(since(D, 0), " / "))
end)

-- red under: TraceCaught's own `seenErrors` table, which a Clear never re-armed.
test("a Clear re-arms the caught-error gate", function()
    local inst, D = logging()
    local Util = inst.NS.Util
    Util.TraceCaught("UI", "site", "boom")
    Util.TraceCaught("UI", "site", "boom")
    t.eq(#D.buffer, 1, "one line per distinct error")
    D:Clear()
    Util.TraceCaught("UI", "site", "boom")
    t.eq(count(since(D, 0), "[UI] site failed: boom"), 1, "heard again once, after the Clear")
end)

-- The library-absent stub's gates answer false and raise nothing.
test("with LibKa0s absent the gated call sites write nothing and raise nothing", function()
    local bare = ctx.loadAddon({ skip = { "libs/LibKa0s/Core.lua" } })
    bare.NS.DebugLog:SetEnabled(true)
    t.truthy(pcall(bare.NS.Util.TraceCaught, "UI", "site", "boom"), "TraceCaught")
    t.truthy(pcall(bare.NS.Schema.Set, "General.visibility", "inCombat"), "the watcher's trace")
    t.eq(bare.NS.DebugLog.DebugOnce("k", "UI", "x"), false, "DebugOnce answers false")
    t.eq(bare.NS.DebugLog.DebugChanged("k", "UI", "x"), false, "DebugChanged answers false")
end)

-- ---- the at-enable queue (DebugLogGates 1, Launcher 5) --------------------------

-- red under: a Launcher descriptor with no `debugAtEnable`, whose Register (run in
-- OnEnable, with the session-only flag off) wrote its state line through the gated
-- `debug` and so never landed.
test("the launcher's state line from OnEnable lands at the first enable, once", function()
    local inst = ctx.loadAddon()
    local D = inst.NS.DebugLog
    D:Clear()
    D:SetEnabled(true)
    local lines = since(D, 0)
    t.eq(count(lines, "[Launcher] LibDataBroker-1.1 absent; no launcher"), 1, table.concat(lines, " / "))
    local init, held
    for i, line in ipairs(lines) do
        if line:find("[Init]", 1, true) then init = i end
        if line:find("[Launcher]", 1, true) then held = i end
    end
    t.truthy(init and held and held > init, "after the [Init] summary: " .. table.concat(lines, " / "))
    D:SetEnabled(false)
    D:Clear()
    D:SetEnabled(true)
    t.eq(count(since(D, 0), "[Launcher]"), 0, "one-shot: a second enable does not repeat it")
end)

-- ==== the 2026-12-30 debug coverage run (docs/debug-coverage/2026-12-30/, DC-1 to DC-9) ====

local function joined(lines) return table.concat(lines, " / ") end

-- Count the text the addon's own code makes while `fn` runs: every string.format, table.concat and
-- tostring whose caller is `file`. `..` cannot be counted, so a label is held by the case that needs it.
local function textMadeBy(inst, file, fn)
    local env, n = inst.env, 0
    local saved = { tostring = env.tostring, string = env.string, table = env.table }
    local function counted(real)
        return function(...)
            local at = debug.getinfo(2, "S")
            if at and at.short_src:gsub("\\", "/"):find(file, 1, true) then n = n + 1 end
            return real(...)
        end
    end
    env.tostring = counted(tostring)
    env.string = setmetatable({ format = counted(string.format) }, { __index = string })
    env.table = setmetatable({ concat = counted(table.concat) }, { __index = table })
    local ok, err = pcall(fn)
    env.tostring, env.string, env.table = saved.tostring, saved.string, saved.table
    if not ok then error(err, 0) end
    return n
end

-- ---- DC-1: a reset counts its rows for the log line only while there is a log --------------

-- red under: ResetAll parking CountChangedRows() whatever the flag says, two walks of every setting
-- for a line nobody reads (debug-logging-§4).
test("a reset counts no settings while logging is off, and still words its line while it is on", function()
    local inst = ctx.loadAddon()
    local Schema, D = inst.NS.Schema, inst.NS.DebugLog
    local real, walks = Schema.CountChangedRows, 0
    Schema.CountChangedRows = function(...) walks = walks + 1; return real(...) end
    Schema.Set("Loot.enabled", false)
    t.eq(inst.addon:ResetAll(), true, "the reset ran")
    t.eq(walks, 0, "and counted nothing")
    t.eq(Schema.Get("Loot.enabled"), true, "with the setting back")
    -- The reset that stops before the callback writes its own line, and counts nothing either.
    local reset = inst.addon.db.ResetProfile
    inst.addon.db.ResetProfile = function() error("boom", 0) end
    t.falsy(pcall(inst.addon.ResetAll, inst.addon), "the error reaches the caller")
    inst.addon.db.ResetProfile = reset
    t.eq(walks, 0, "nothing counted for the marked line")
    t.nilv(inst.addon.pendingReset, "and nothing stays parked")
    D:SetEnabled(true)
    Schema.Set("Loot.enabled", false)
    D:Clear()
    inst.addon:ResetAll()
    t.eq(count(since(D, 0), "[Set] reset profile 'Default' to defaults (1 rows)"), 1, joined(since(D, 0)))
end)

-- red under: the report reading a parked record that carries no count as a number.
test("the report says a reset parked with logging off was not counted", function()
    local inst = ctx.loadAddon()
    inst.addon.pendingReset = { logged = false }
    local found
    for _, line in ipairs(inst.NS.DebugLog:BuildDiagnostics().lines) do
        if line[2]:find("pending reset: rows=not counted logged=false", 1, true) then found = true end
    end
    t.truthy(found, "rows=not counted")
end)

-- ---- DC-2: no text is made for a line while logging is off ---------------------------------

-- red under: DescribeSequence called in the arguments of the refusal's NS.Debug.
test("a refused format describes its sequences for chat alone while logging is off", function()
    local inst = ctx.loadAddon()
    local NS = inst.NS
    local real, calls = NS.DescribeSequence, 0
    NS.DescribeSequence = function(...) calls = calls + 1; return real(...) end
    local before = #inst.env.DEFAULT_CHAT_FRAME.messages
    NS.Schema.Set("Loot.LOOT_ITEM_SELF.format", "Got: %d.")
    t.eq(#inst.env.DEFAULT_CHAT_FRAME.messages, before + 1, "the player is told")
    t.eq(calls, 2, "two sequences for the chat line, none for the log")
end)

-- red under: `tostring(source)` in the copy line's arguments, and a caught error's site joined before
-- the gate (settings/Schema.lua's refresher).
test("a profile copy and a caught refresher make no text while logging is off", function()
    local inst = ctx.loadAddon()
    local n = textMadeBy(inst, "core/PrettyChat.lua", function()
        inst.addon:OnProfileCopied("OnProfileCopied", inst.addon.db, "Alt")
    end)
    t.eq(n, 0, "the copy handler")
    inst.NS.Schema.RegisterRefresher("Loot", function() error("panel exploded", 0) end)
    local sites = 0
    local real = inst.NS.Util.TraceCaught
    inst.NS.Util.TraceCaught = function(...) sites = sites + 1; return real(...) end
    inst.NS.Schema.NotifyPanelChange("Loot")
    t.eq(sites, 0, "the refresher's site is never put together")
    inst.NS.Util.TraceCaught = real
end)

-- red under: the page timer's label joined on every draw.
test("the Categories page's timer label is made once, not on every draw", function()
    local inst = ctx.loadAddon()
    local fixture = dofile(ctx.root .. "/tests/panel_fixture.lua")(inst.NS)
    fixture.panelFrame(inst.env, "Categories"):Show()
    local seen, D = {}, inst.NS.DebugLog
    local real = D.OpenTimer
    D.OpenTimer = function(self, label, kind) seen[#seen + 1] = label; return real(self, label, kind) end
    local tostrings = 0
    local ts = inst.env.tostring
    inst.env.tostring = function(v) if v == "Money" then tostrings = tostrings + 1 end return ts(v) end
    for _, b in ipairs(fixture.tabButtons("Categories")) do
        if b.text == "Money" then b:FireScript("OnClick"); break end
    end
    inst.env.tostring = ts
    D.OpenTimer = real
    t.eq(seen[1], "categories:Money", "the label the report prints")
    t.eq(tostrings, 0, "read, not built")
end)

-- ---- DC-3: what a change did to the messages, and why it did nothing ------------------------

local function applyLines(D, from) return (count(since(D, from), "[Apply]")) end

-- red under: Schema.Set with no [Apply] line, where "I changed a message and chat still shows the old
-- one" read the same whether the text was rewritten or something kept it out.
test("a change says how many messages it rewrote, and why some were not", function()
    local inst, D = logging()
    local Set = inst.NS.Schema.Set
    local function after(path, value, want)
        local from = #D.buffer
        Set(path, value)
        t.eq(count(since(D, from), "[Apply] " .. want), 1, path .. ": " .. joined(since(D, from)))
        t.eq(applyLines(D, from), 1, "one line for the pass")
    end
    local all, money = 0, 0
    for _, category in ipairs(inst.NS.Schema.CATEGORY_ORDER) do
        if inst.NS.Defaults[category] then
            local n = #inst.NS.SortedStringNames(category)
            all = all + n
            if category == "Money" then money = n end
        end
    end
    after("Loot.LOOT_ITEM_SELF.format", "Got: %s.", ("applied %d restored 0"):format(all))
    after("Money.enabled", false, ("applied %d restored %d (off: Money)"):format(all - money, money))
    after("Loot.LOOT_ITEM_SELF.enabled", false,
        ("applied %d restored %d (off: Money; 1 message off)"):format(all - money - 1, money + 1))
    after("Money.enabled", true, ("applied %d restored 1 (1 message off)"):format(all - 1))
    after("General.visibility", "never", ("applied 0 restored %d (visibility 'never')"):format(all))
    after("General.enabled", false, ("applied 0 restored %d (stood down)"):format(all))
end)

-- QUIET STEADY STATE. red under: an [Apply] line per pass rather than per outcome.
test("an unchanged outcome writes no [Apply] line, however many edits or passes", function()
    local inst, D = logging()
    inst.NS.Schema.Set("Loot.LOOT_ITEM_SELF.format", "Got: %s.")
    local from = #D.buffer
    for i = 1, 20 do inst.NS.Schema.Set("Loot.LOOT_ITEM_SELF.format", "Got " .. i .. ": %s.") end
    t.eq(applyLines(D, from), 0, "20 edits")
    t.eq(#since(D, from), 20, "their [Set] lines alone")
    from = #D.buffer
    for _ = 1, 100 do inst.addon.Reapply() end
    t.eq(#since(D, from), 0, "100 re-applies")
end)

-- red under: resets that say how many rows moved and never what chat now shows; and under a second
-- line beside the two that already carry their counts.
test("a reset and a copy say it after their own line; a switch and a combat edge do not repeat it", function()
    local inst, D = logging()
    local Set, addon = inst.NS.Schema.Set, inst.addon
    Set("Money.enabled", false)
    local from = #D.buffer
    addon.ResetCategoriesPage()
    local lines = since(D, from)
    t.eq(#lines, 2, joined(lines))
    t.truthy(lines[1]:find("[Set] reset Categories: 1 rows", 1, true), lines[1])
    t.truthy(lines[2]:find("%[Apply%] applied %d+ restored 0$"), lines[2])
    Set("General.visibility", "never")
    from = #D.buffer
    addon:ResetAll()
    lines = since(D, from)
    t.truthy(lines[#lines - 1]:find("[Set] reset profile 'Default' to defaults (1 rows)", 1, true), joined(lines))
    t.truthy(lines[#lines]:find("%[Apply%] applied %d+ restored 0$"), joined(lines))
    from = #D.buffer
    addon.db:SetProfile("Alt")
    t.eq(applyLines(D, from), 0, "the switch's own line has the counts")
    Set("General.visibility", "inCombat")
    from = #D.buffer
    inst.env.__inCombat = true
    watcher(inst.env):FireScript("OnEvent", "PLAYER_REGEN_DISABLED")
    t.eq(applyLines(D, from), 0, "and so has the combat edge's")
end)

-- red under: a gate that remembers only [Apply] lines, so an act that undoes what a switch's own line
-- just said is read as no change and leaves no trace.
test("an act after a profile switch or a combat edge states its outcome again", function()
    local inst, D = logging()
    local Set = inst.NS.Schema.Set
    Set("General.visibility", "never")
    inst.addon.db:SetProfile("Alt")
    local from = #D.buffer
    Set("General.visibility", "never")
    t.eq(count(since(D, from), "(visibility 'never')"), 1, joined(since(D, from)))
    Set("General.visibility", "inCombat")
    watcher(inst.env):FireScript("OnEvent", "PLAYER_REGEN_ENABLED")
    from = #D.buffer
    Set("Loot.LOOT_ITEM_SELF.format", "Got: %s.")
    t.eq(count(since(D, from), "(visibility 'inCombat')"), 1, joined(since(D, from)))
end)

-- red under: the reason put together before the gate.
test("with logging off a pass works out no reason", function()
    local inst = ctx.loadAddon()
    inst.NS.Schema.Set("Money.enabled", false)
    local n = textMadeBy(inst, "modules/Override.lua", function()
        inst.NS.Schema.Set("Loot.LOOT_ITEM_SELF.enabled", false)
        inst.addon.ResetCategoriesPage()
    end)
    t.eq(n, 0, "no text")
    t.eq(#inst.NS.DebugLog.buffer, 0, "and no line")
end)

-- ---- DC-4: the saved data's upgrade reaches the log -----------------------------------------

local function oldStore(inst)
    local db = inst.addon.db
    db.global.schemaVersion = 1
    db.profile.categories.Loot = { strings = { NO_SUCH = "x" } }
    return db
end

-- red under: the [Migrate] lines through the gated NS.Debug, which login always finds off.
test("an upgrade at login waits, and lands once when logging is turned on", function()
    local inst = ctx.loadAddon()
    local D = inst.NS.DebugLog
    D:SetEnabled(true); D:SetEnabled(false); D:Clear()   -- this instance's own login lines spent
    inst.NS.Database.RunMigrations(oldStore(inst))
    t.eq(#D.buffer, 0, "nothing while logging is off")
    D:SetEnabled(true)
    t.eq(count(since(D, 0), "[Migrate] v1→v3 (2 steps)"), 1, joined(since(D, 0)))
    t.eq(count(since(D, 0), "[Migrate] pruned 1 stored key with no schema row"), 1, joined(since(D, 0)))
    D:SetEnabled(false); D:Clear(); D:SetEnabled(true)
    t.eq(count(since(D, 0), "[Migrate]"), 0, "and not again at the next enable")
end)

-- red under: a failed step named in chat alone, and under a line per profile switch, each of which
-- retries the step.
test("a step that fails gives its reason, once however many profile switches retry it", function()
    local inst = ctx.loadAddon()
    local NS, D = inst.NS, inst.NS.DebugLog
    D:SetEnabled(true); D:SetEnabled(false); D:Clear()
    local real = NS.Database.migrations[3]
    NS.Database.migrations[3] = { scope = "global", run = function() error("boom", 0) end }
    NS.Database.RunMigrations(oldStore(inst))
    D:SetEnabled(true)
    t.eq(count(since(D, 0), "[Migrate] step v3 failed: boom; data stays at v2"), 1, joined(since(D, 0)))
    for i = 1, 5 do inst.addon.db:SetProfile("P" .. i) end
    t.eq(count(since(D, 0), "[Migrate] step v3 failed"), 1, "said once: " .. joined(since(D, 0)))
    NS.Database.migrations[3] = real
end)

test("a store that is already current writes no [Migrate] line", function()
    local inst = ctx.loadAddon()
    local D = inst.NS.DebugLog
    D:SetEnabled(true); D:SetEnabled(false); D:Clear()
    inst.NS.Database.RunMigrations(inst.addon.db)
    D:SetEnabled(true)
    t.eq(count(since(D, 0), "[Migrate]"), 0, joined(since(D, 0)))
end)

-- ---- DC-5 and DC-6: a profile deleted, and the one switched to ------------------------------

-- The kit's AceDB fake never fires OnProfileDeleted, so the case fires what the addon registered, with
-- AceDB's arguments (event, db, the deleted profile's key).
-- red under: an OnInitialize that registers no OnProfileDeleted.
test("deleting a profile is one [Set] line naming it", function()
    local registered
    local inst = ctx.loadAddon({ mock = function(m)
        local lib = m.LibStub("AceDB-3.0")
        local new = lib.New
        lib.New = function(...)
            local db = new(...)
            local register = db.RegisterCallback
            db.RegisterCallback = function(target, event, fn, ...)
                if event == "OnProfileDeleted" then registered = fn end
                return register(target, event, fn, ...)
            end
            return db
        end
    end })
    t.eq(type(registered), "function", "the event is registered")
    local D = inst.NS.DebugLog
    registered("OnProfileDeleted", inst.addon.db, "Alt")
    t.eq(#D.buffer, 0, "nothing while logging is off")
    D:SetEnabled(true); D:Clear()
    registered("OnProfileDeleted", inst.addon.db, "Alt")
    t.eq(#D.buffer, 1, joined(since(D, 0)))
    t.truthy(D.buffer[1]:find("[Set] deleted profile 'Alt'", 1, true), D.buffer[1])
end)

-- red under: a switch that names no profile, and one whose reload raises with no line at all.
test("a profile switch names the profile, and says so when an error stopped it", function()
    local inst, D = logging()
    inst.addon.db:SetProfile("Alt")
    t.eq(count(since(D, 0), "[Profile] switched to 'Alt' \226\134\146 applied "), 1, joined(since(D, 0)))
    local apply = inst.addon.ApplyStrings
    inst.addon.ApplyStrings = function() error("boom in the switch") end
    local from = #D.buffer
    local ok, err = pcall(inst.addon.db.SetProfile, inst.addon.db, "Default")
    inst.addon.ApplyStrings = apply
    t.falsy(ok, "the error still reaches the caller")
    t.truthy(tostring(err):find("boom in the switch", 1, true), "with its own message")
    t.eq(count(since(D, from), "[Profile] switched to 'Default' (stopped by an error)"), 1, joined(since(D, from)))
    t.eq(count(since(D, from), "[Profile]"), 1, "one line")
end)

-- ---- DC-9: what became of the first-run skin picker -----------------------------------------

-- Run `fn` with O.SkinPicker answering `frame, why`, so no window is built.
local function pickerAnswering(inst, frame, why, fn)
    local O = inst.NS.Helpers
    local real = O.SkinPicker
    O.SkinPicker = function() return frame, why end
    local ok, err = pcall(fn)
    O.SkinPicker = real
    if not ok then error(err, 0) end
end

-- red under: a first-run picker that leaves nothing in the log until the player closes it.
test("the first-run skin picker's fate is one [Skin] line: shown, held or queued", function()
    local inst, D = logging()
    local NS = inst.NS
    pickerAnswering(inst, { spy = true }, nil, function() NS.MaybeShowSkinPicker() end)
    t.eq(#since(D, 0), 1, joined(since(D, 0)))
    t.eq(count(since(D, 0), "[Skin] picker shown (first run)"), 1, joined(since(D, 0)))
    D:Clear()
    pickerAnswering(inst, nil, "queued", function() NS.MaybeShowSkinPicker() end)
    t.eq(count(since(D, 0), "[Skin] picker queued behind another addon's"), 1, joined(since(D, 0)))
    D:Clear()
    inst.env.InCombatLockdown = function() return true end
    pickerAnswering(inst, { spy = true }, nil, function() NS.MaybeShowSkinPicker() end)
    t.eq(#since(D, 0), 1, joined(since(D, 0)))
    t.eq(count(since(D, 0), "[Skin] picker held: in combat"), 1, joined(since(D, 0)))
    inst.env.InCombatLockdown = function() return false end
    NS.CancelSkinNoticeRetry()
    NS.Schema.Set("skin.pickerSeen", true)
    inst.addon.db.global.skinNotice = 1e9
    D:Clear()
    NS.MaybeShowSkinPicker()
    t.eq(#since(D, 0), 0, "a profile that has seen it writes nothing: " .. joined(since(D, 0)))
end)

-- red under: a hold line with no line for its end, which reads as a picker still waiting. The library
-- asks again on its own timer and answers nobody, so the line says the wait is over and no more.
test("a picker held by combat says when the wait ended", function()
    local inst, D = logging()
    local NS = inst.NS
    inst.addon.db.global.skinNotice = nil
    inst.env.InCombatLockdown = function() return true end
    pickerAnswering(inst, { spy = true }, nil, function()
        NS.MaybeShowSkinPicker()
        inst.env.__fireTimers()
        t.eq(count(since(D, 0), "[Skin]"), 1, "still in combat, still the one hold line: " .. joined(since(D, 0)))
        inst.env.InCombatLockdown = function() return false end
        inst.env.__fireTimers()
    end)
    t.eq(count(since(D, 0), "[Skin] picker asked for again: combat ended"), 1, joined(since(D, 0)))
end)

-- red under: the end of a login's hold through NS.Debug, lost with logging off: turning it on later
-- then shows the hold alone, long after the wait was over.
test("a login held by combat and over before logging is on shows both lines", function()
    local inst = ctx.loadAddon()
    local D = inst.NS.DebugLog
    inst.addon.db.global.skinNotice = nil
    inst.env.InCombatLockdown = function() return true end
    pickerAnswering(inst, { spy = true }, nil, function()
        inst.NS.MaybeShowSkinPicker(true)
        inst.env.InCombatLockdown = function() return false end
        inst.env.__fireTimers()
    end)
    D:SetEnabled(true)
    t.eq(count(since(D, 0), "[Skin] picker held: in combat"), 1, joined(since(D, 0)))
    t.eq(count(since(D, 0), "[Skin] picker asked for again: combat ended"), 1, joined(since(D, 0)))
end)

-- red under: the login's ask through the gated NS.Debug, which that moment always finds off.
test("the picker shown at login is in the log once logging is turned on", function()
    local inst = ctx.loadAddon()
    local D = inst.NS.DebugLog
    pickerAnswering(inst, { spy = true }, nil, function() inst.toIdle() end)
    t.eq(count(since(D, 0), "[Skin]"), 0, "nothing while logging is off")
    D:SetEnabled(true)
    t.eq(count(since(D, 0), "[Skin] picker shown (first run)"), 1, joined(since(D, 0)))
    -- A profile event with logging off is the player's act, not a state line: nothing is held for it.
    D:SetEnabled(false)
    pickerAnswering(inst, { spy = true }, nil, function() inst.NS.MaybeShowSkinPicker() end)
    D:Clear(); D:SetEnabled(true)
    t.eq(count(since(D, 0), "[Skin]"), 0, joined(since(D, 0)))
end)
