# PrettyChat: debug coverage, coverage and counts, 2026-12-30

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 login | `[Init]`, `[Launcher]` | `state`, `snapshot` | an upgrade of the saved data, and a failed one: the lines are written while logging is still off (DC-4) |
| F2 the rewrite | counts on a combat edge and a profile switch only | `globals`, `apply`, `settings` | after a setting, a reset, or turning the addon off or on, nothing says how many texts were rewritten, or why none were (DC-3) |
| F3 combat edges | `[Visibility]`, `[Events]` | `state` | |
| F4 off and on | `[Lifecycle]`, `[Set]` | `state` | the texts put back (DC-3) |
| F5 a setting | `[Set]`, with the reason when refused | `settings` | |
| F6 resets | one `[Set]` line with its row count | `settings` | |
| F7 profile | `[Profile]`, `[Set]` | `state` | a deleted profile (DC-5); which profile was switched to (DC-6) |
| F8 settings pages | `[Cfg]`, `[UI]`, `[TIMING]` | `ui` | the times kept for each page (DC-8) |
| F9 refused in combat | `[Cfg]`, once per combat | none | |
| F10 commands | `[Cmd]` | none | |
| F11 samples | the report itself | none | a fill cut short (DC-10) |
| F12 skin picker | `[Set] skin.pickerSeen` when the player closes it | `skin.pickerSeen` in `settings` | shown, held by combat, queued behind another addon (DC-9) |
| F13 looks | `[Set]`, `[Skin]` | `settings` | |
| F14 errors | `[UI]`, once per error | none | a failed upgrade step reaches chat only (DC-4) |

Safety: values go to the console as arguments and through its secret-safe path. The report compares the client's texts with
`rawequal` and prints values through the same path. The addon reads no protected value. No line holds a BattleTag or
message text. Two places do work for a log line while logging is off (DC-1, DC-2).

## Bug reports tried

The repository has two issues labeled as bugs, both closed and both about the code's own upkeep (#15, #25). The CurseForge
journal holds no comments for this addon. These are the reports its flows make likely.

| Report | From the log and the report today |
|---|---|
| "I changed a message and chat still shows the old one" | Only with the report. The log shows `[Set] ... = ...` and nothing else, the same whether the text was rewritten or the category, the visibility or the addon kept it out (DC-3). |
| "Another addon breaks it" | Half. The report names the texts that were overwritten, not what they hold now (DC-7). |
| "My messages were lost after the update" | No. The upgrade leaves no line, and a failed step's reason is in chat only, long gone (DC-4). |
| "It will not save my format" | Yes. Each refusal gives its reason. |
| "The settings page is slow" | With logging on, yes. The report leaves out the times it has already kept (DC-8). |

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game. Both clients gave the same.

| | Retail | WoW Forever |
|---|---|---|
| Lines in a normal session (steps 1 to 3) | 72 | 72 |
| Lines in a steady state of 100 passes (step 4) | 0 | 0 |
| Lines in the report | 59, of 1200 allowed (19 are the library's) | 59 |
| Lines in the report, stood down | 60 | 60 |
| Lines written with logging off | 0 | 0 |
| Walks of all 212 settings for a log line, one reset, logging off | 2 | 2 |

The steady state is 100 re-applies, 100 panel refreshes and 100 fights with visibility at Always. With visibility at Only in combat, 100 fights
write 200 lines: each edge really rewrites 94 texts, and debug-logging-§8 asks for one line per edge.

14 of the report's lines are a list of drifted texts that exists only here: the fakes hold placeholder texts. In the game that list is empty
today (`docs/seed-research/2026-12-30-retail/`, `docs/seed-research/2026-12-30-forever/`), so the real report is about 45 lines.

Played apart: the report for one category is 38 lines after its command. The skin picker opened by a new profile adds the 394 lines of its sample
to the console, whether or not logging is on. That is the picker's preview, as designed, and it takes an eighth of the console's 3000 lines.

The script prints each place that calls `tostring`, `string.format` or `table.concat` with logging off. Most are chat
lines, panel text or checks. The ones on the way to a debug call are DC-2. Joins written with `..` cannot be counted, so those were
read in the code. The library's timer, and its command and lifecycle lines, build text the same way
(`03_FIX_LIST.md`, For LibKa0s).

**Upgrades** were played apart too. An old store upgraded at login with logging off, then logging turned on: 0 `[Migrate]`
lines, for an upgrade that worked and for one whose last step raised. On a profile switch with logging on, the failing one
logged `v1→v2 (1 step)` and not that step 3 had failed.

**Not measured:** a profile deleted leaves nothing in the script, but the fakes do not announce a deletion either. The code
has no handler for it (`core/PrettyChat.lua:79`), which is the evidence for DC-5.

The gate before the bundle, on each client, serial and sharded: 785 passed, 0 failed, 1 skipped. luacheck 0 warnings, 0
errors. Perf 19 checks, 0 over. Seed tests 21 passed.

## The measuring script

Save it outside the repository and run it from the addon's root:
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
