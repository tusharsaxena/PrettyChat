# PrettyChat: debug coverage, coverage and counts, 2026-12-31, third run

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 login | `[Init]`, `[Launcher]`, `[Migrate]` | `state`, `snapshot` | remembering Blizzard's texts, on purpose |
| F2 the rewrite | `[Apply]`, and the counts on a combat edge and a profile switch | `globals`, `apply`, `settings` | each message on its own, on purpose |
| F3 combat edges | `[Visibility]`, `[Events]` | `state` | |
| F4 off and on | `[Lifecycle]`, `[Set]`, `[Apply]` | `state` | |
| F5 a setting | `[Set]`, with the reason when refused, then `[Apply]` when the outcome changed | `settings` | |
| F6 resets | one `[Set]` line with its row count, then `[Apply]` when the outcome changed | `settings` | a reset the player cancels, on purpose |
| F7 profile | `[Profile]`, `[Set]` | `state` | |
| F8 settings pages | `[Cfg]`, `[UI]`, `[TIMING]` | `ui`, `timing` | which General tab or Profiles page is open, on purpose |
| F9 refused in combat | `[Cfg]`, once per combat | none | |
| F10 commands | `[Cmd]` | none | |
| F11 samples | the report itself | none | a fill cut short, on purpose |
| F12 skin picker | `[Skin]`, and `[Set] skin.pickerSeen` when the player closes it; `[Init]` says `stood down: disabled` when the login asked for nothing | `skin.pickerSeen` in `settings`, `state` | |
| F13 looks | `[Set]`, `[Skin]` | `settings` | |
| F14 errors | `[UI]`, once per error; `[Migrate]` for an upgrade step | none | a sample that cannot be shown, on purpose |

"On purpose" is the owner's ruling of 2026-12-31, listed in `docs/debug.md`, *Not traced on purpose*.

Safety: values go to the console as arguments and through its secret-safe path. The report compares the client's texts with
`rawequal` and prints what an overwritten one holds through the report's own escape, which also covers a secret value. The addon reads no
protected value. No line holds a BattleTag or message text. No place in the addon builds text for a log line while logging is
off, with one exception the console asks for: a line held for the moment logging is turned on is built when it happens, at most a few per login.

## Bug reports tried

The same five as in the last bundle. The addon has no open bug on GitHub.

| Report | From the log and the report today |
|---|---|
| "I changed a message and chat still shows the old one" | Yes. `[Apply]` says how many messages are rewritten and why the rest are not. |
| "Another addon breaks it" | Yes, as far as it can. The report gives the text the other addon wrote, not the addon's name. |
| "My messages were lost after the update" | Yes. `[Migrate]` gives the versions, or the failed step and its reason. `v0→v3` on an old install means its settings were not found. |
| "It will not save my format" | Yes. Each refusal gives its reason. |
| "The settings page is slow" | Yes. The report lists the times, with logging on or off. |

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game. Both clients gave the same.

| | Retail | WoW Forever | Last bundle |
|---|---|---|---|
| Lines in a normal session (steps 1 to 3) | 87 | 87 | 87 |
| Lines in a steady state of 100 passes (step 4) | 0 | 0 | 0 |
| Lines in the report | 69, of 1200 allowed | 69 | 69 |
| Lines in the report, stood down | 70 | 70 | 70 |
| Lines written with logging off | 0 | 0 | 0 |
| Walks of all 212 settings for a log line, one reset, logging off | 0 | 0 | 0 |

The totals are those of the last bundle: the PC-120 fix adds no line and takes none away.

The steady state is 100 re-applies, 100 panel refreshes and 100 fights with visibility at Always. With visibility at Only in combat,
100 fights write 200 lines: each edge really rewrites 94 texts, and debug-logging-§8 asks for one line per edge.

14 of the report's lines are a list of drifted texts that exists only here, because the fakes hold placeholder texts.

Played apart: a sample report for one category and the skin picker's own sample (433 lines, all asked for by the player), the picker
held by combat (1 line), and the picker shown and then closed out of combat (1 line).

**Upgrades** were played apart too. An old store upgraded at login with logging off, then logging turned on: 3 `[Migrate]` lines each
time. The first is the fakes' own empty store, `v0→v3 (2 steps)`. Then, for an upgrade that worked, `v1→v3 (2 steps)` and `pruned 1 stored key
with no schema row`; for one whose last step raised, `v1→v2 (1 step)` and `step v3 failed: boom; data stays at v2`. A profile switch
afterwards did not repeat the failure.

**The login's ask** was played apart as well, with the addon on and off, then logging turned on. On: `[Skin] picker shown (first run)`.
Off: no `[Skin]` line, and `[Init] PrettyChat v2.2.0, schema v3, profile 'Default', stood down: disabled`. Asked for during combat, the idle
queue keeps the ask, and no line is written until it runs.

**Not measured:** a profile deleted. The fakes do not announce one, so `tests/test_debug_coverage.lua` calls the handler with AceDB's own
arguments. DIAG-36 is the check in the game.

The gate before the bundle, on Retail and on WoW Forever, each serial and with 4 jobs: 820 passed, 0 failed, 1 skipped. That is 2 more
passes than in the last bundle, the two PC-120 cases. luacheck 0 warnings, 0 errors. Performance budgets pass on each client. Seed
tests 21 passed. Complexity: highest 15.

## The measuring script

The same as in the last bundle. Save it outside the repository and run it from the addon's root:
`~/.claude/dev-copilot/bin/ka0s-bounded lua <file>`, and again with `KA0S_KIT_CLIENT=forever`. `DUMP=1` prints every line.

```lua
-- Run from the addon's root: ka0s-bounded lua measure.lua. Counts come from the kit's fakes.
local realFormat, realConcat, realTostring = string.format, table.concat, tostring
local sites, counting = {}, false
local function note(what)
    if not counting then return end
    counting = false
    local where
    for lvl = 3, 9 do
        local i = debug.getinfo(lvl, "Sl")
        if not i then break end
        local s = i.short_src
        if s:find("^%.?/?core/") or s:find("^%.?/?modules/") or s:find("^%.?/?settings/")
            or s:find("DebugLog", 1, true) or s:find("LibKa0s/Slash.lua", 1, true)
            or s:find("LibKa0s/Lifecycle.lua", 1, true) or s:find("LibKa0s/Launcher.lua", 1, true) then
            where = s:gsub("^%./", "") .. ":" .. i.currentline
            break
        end
    end
    if where then
        local k = what .. "  " .. where
        sites[k] = (sites[k] or 0) + 1
    end
    counting = true
end
string.format = function(...) note("format"); return realFormat(...) end
table.concat = function(...) note("concat"); return realConcat(...) end
_G.tostring = function(...) note("tostring"); return realTostring(...) end

local Kit = dofile("tests/_kit/framework.lua")
local load = dofile("tests/loader.lua")(".", dofile("tests/wow_mock.lua"))
local walks = 0

local function session(logging, dump)
    local inst = load({})
    local NS, env, A = inst.NS, inst.env, inst.addon
    local D, Set = NS.DebugLog, NS.Schema.Set
    local count = NS.Schema.CountChangedRows
    NS.Schema.CountChangedRows = function(...) walks = walks + 1; return count(...) end
    -- The first-run skin picker and its sample are played apart: this is the login of a player who closed it.
    Set("skin.pickerSeen", true); NS.HideSkinPicker(); NS.CancelSample()
    local last, rows = 0, {}
    D:Clear()
    local function mark(name)
        local n = #D.buffer
        rows[#rows + 1] = { name, n - last }
        if dump then
            print("--- " .. name .. " (" .. (n - last) .. ")")
            for i = last + 1, n do print(D.buffer[i]) end
        end
        last = n
    end
    local function slash(s) A:OnSlashCommand(s) end
    local function combat(on)
        env.__inCombat = on
        env.InCombatLockdown = function() return on end
        local w = env._frames.byName["PrettyChatCombatWatcher"]
        local e = on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED"
        if w and w:IsEventRegistered(e) then w:FireScript("OnEvent", e) end
    end
    local fixture = dofile("tests/panel_fixture.lua")(NS)

    if logging then D:SetEnabled(true) end
    mark("1 login, then debug on")
    Set("Loot.LOOT_ITEM_SELF.format", "Got: %s.")
    mark("2a a message rewritten")
    Set("Loot.LOOT_ITEM_SELF.format", "Got: %d."); Set("Loot.LOOT_ITEM_SELF.format", " ")
    Set("Loot.LOOT_ITEM_SELF.format", "Got: 100%")
    mark("2b three formats refused")
    Set("Loot.LOOT_ITEM_SELF.enabled", false); Set("Loot.LOOT_ITEM_SELF.enabled", true)
    mark("2c one message off and on")
    Set("Money.enabled", false); Set("Money.YOU_LOOT_MONEY.format", "Money: %s!"); 
    mark("2d a category off, and a format changed inside it")
    Set("Money.enabled", true)
    Set("General.visibility", "never"); Set("Loot.LOOT_ITEM_SELF.format", "Got it: %s.")
    mark("2e visibility never, and a format changed under it")
    Set("General.visibility", "inCombat"); combat(true); combat(false)
    mark("2f only in combat, one fight")
    Set("General.visibility", "always")
    A:ResetString("Loot", "LOOT_ITEM_SELF"); A.ResetCategoriesPage()
    mark("2g one message reset, then the page")

    slash("config")
    for _, sub in ipairs(env._settings.subcategories) do if sub.frame then sub.frame:Show() end end
    mark("3a settings opened, each page shown")
    for _, b in ipairs(fixture.tabButtons("Categories")) do b:FireScript("OnClick") end
    mark("3b each category tab")
    for _, child in ipairs(NS.Helpers.__panelFor("Categories").scroll.children) do
        if child.type == "TreeGroup" then child:Fire("OnGroupSelected", child.tree[2].value) end
    end
    mark("3c a message picked in the list")
    slash("debug"); slash("debug")
    mark("3d console closed and opened")
    combat(true); fixture.tabButtons("Categories")[1]:FireScript("OnClick"); slash("config"); slash("skin"); combat(false)
    mark("3e combat: a tab, the settings and the skin picker refused")
    slash("disable"); slash("test"); slash("enable")
    mark("3f turned off, a test refused, turned on")
    slash("list Nope"); slash("reset Loot"); slash("test category Nope"); slash("frob")
    mark("3g commands that say no")
    local db = A.db
    db:SetProfile("Alt"); db:SetProfile("Default")
    mark("3h profile switched and back")
    if db.CopyProfile then db:CopyProfile("Alt") end
    mark("3i profile copied")
    Set("Loot.LOOT_ITEM_SELF.format", "Got: %s."); slash("resetall")
    mark("3j everything reset")
    if db.DeleteProfile then db:DeleteProfile("Alt") end
    mark("3k profile deleted")
    local total = #D.buffer

    Set("General.visibility", "inCombat")
    mark("(set up for the steady state)")
    for _ = 1, 100 do A.Reapply() end
    mark("4a 100 re-applies with nothing changed")
    for _ = 1, 100 do NS.Schema.NotifyPanelChange() end
    mark("4b 100 panel refreshes")
    Set("General.visibility", "always"); mark("(back to always)")
    for _ = 1, 100 do combat(true); combat(false) end
    mark("4c 100 fights, visibility always")
    Set("General.visibility", "inCombat"); mark("(only in combat)")
    for _ = 1, 100 do combat(true); combat(false) end
    mark("4d 100 fights, only in combat (each a real change, apart)")
    slash("test category Money")
    mark("5a a test report, apart")
    env.InCombatLockdown = function() return true end
    Set("skin.pickerSeen", false); D:Clear(); last = 0; NS.MaybeShowSkinPicker()
    mark("5b the first-run skin picker asked for in combat, apart")
    env.InCombatLockdown = function() return false end
    local seen = NS.MaybeShowSkinPicker(); NS.HideSkinPicker(); NS.CancelSample()
    if dump then print("picker frame", seen ~= nil) end
    mark("5c the same out of combat: shown, then closed, apart")
    return inst, rows, total
end

local inst, rows, total = session(true, os.getenv("DUMP"))
print("== logging on")
for _, r in ipairs(rows) do print(realFormat("%4d  %s", r[2], r[1])) end
print("steps 1 to 3", total)

local function report(what)
    local r = inst.NS.DebugLog:BuildDiagnostics()
    print("== report, " .. what .. ": " .. #r.lines .. " lines, capped=" .. realTostring(r.capped))
    local by, order = {}, {}
    for _, l in ipairs(r.lines) do
        local tag = type(l) == "table" and realTostring(l.tag or l[1]) or realTostring(l):match("^%[(%w+)%]") or "?"
        if not by[tag] then by[tag] = 0; order[#order + 1] = tag end
        by[tag] = by[tag] + 1
        if os.getenv("DUMP") then print(type(l) == "table" and (tag .. " | " .. realTostring(l.msg or l.text or l[2])) or l) end
    end
    for i, tag in ipairs(order) do order[i] = tag .. "=" .. by[tag] end
    print("   " .. realConcat(order, " "))
end
report("one setting changed")
inst.env._G.LOOT_ITEM_SELF = "Other addon: %s"
report("a global rewritten by another addon")
inst.addon:OnSlashCommand("disable"); report("stood down")

-- An upgrade that runs, and one that fails, at login, with logging off.
local function upgrade(fails)
    local i = load({})
    local db = i.addon.db
    i.NS.DebugLog:Clear()
    db.global.schemaVersion = 1
    db.profile.categories.Loot = { strings = { NO_SUCH = "x" } }
    if fails then i.NS.Database.migrations[3] = { scope = "global", run = function() error("boom", 0) end } end
    i.NS.Database.RunMigrations(db)
    i.NS.DebugLog:SetEnabled(true)
    local n = 0
    for _, l in ipairs(i.NS.DebugLog.buffer) do if l:find("[Migrate]", 1, true) then n = n + 1 end end
    db.global.schemaVersion = 1
    i.NS.DebugLog:Clear(); db:SetProfile("Alt")
    print("== upgrade, fails=" .. realTostring(fails), "Migrate lines after debug on: " .. n)
    for _, l in ipairs(i.NS.DebugLog.buffer) do print("   on a profile switch: " .. l) end
end
upgrade(false); upgrade(true)

walks = 0
counting = true
local off = session(false)
counting = false
print("== logging off: buffer " .. #off.NS.DebugLog.buffer .. ", CountChangedRows calls " .. walks)
local keys = {}
for k in pairs(sites) do keys[#keys + 1] = k end
table.sort(keys)
for _, k in ipairs(keys) do print(sites[k], k) end
```

The login's ask, on and off, played apart:

```lua
local Kit = dofile("tests/_kit/framework.lua")
local load = dofile("tests/loader.lua")(".", dofile("tests/wow_mock.lua"))
for _, off in ipairs({ false, true }) do for _, combat in ipairs({ false, true }) do
    local i = load({})
    if off then i.addon:OnSlashCommand("disable") end
    if combat then i.env.InCombatLockdown = function() return true end end
    i.toIdle()
    i.NS.DebugLog:SetEnabled(true)
    print("== off=" .. tostring(off) .. " combat at the ask=" .. tostring(combat))
    for _, l in ipairs(i.NS.DebugLog.buffer) do print("  " .. l) end
    for _, l in ipairs(i.NS.DebugLog:BuildDiagnostics().lines) do
        if type(l) == "string" and l:find("[State]", 1, true) then print("  report " .. l) end
    end
end end
```
