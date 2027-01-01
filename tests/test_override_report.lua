-- tests/test_override_report.lua — modules/Override.lua's `Test` preview engine,
-- peeled out of tests/test_override.lua (PCS-22) so neither file sits in layout-§1's
-- 1000-1500 band: the report shape (header, per-category blocks, Name/Original/Formatted
-- triplets, footer counts, and the filtered / empty / erroring paths), the memoized curated
-- name order the report walks, and the console report's skin colors.

local function firstFormatRow(Schema, category)
    for _, row in ipairs(Schema.RowsByCategory(category)) do
        if row.kind == "string_format" then return row end
    end
end

local function lines(env, from)
    local out = {}
    for i = from + 1, #env.DEFAULT_CHAT_FRAME.messages do
        out[#out + 1] = env.DEFAULT_CHAT_FRAME.messages[i]
    end
    return out
end

local function countMatching(list, pattern)
    local n = 0
    for _, line in ipairs(list) do
        if line:find(pattern) then n = n + 1 end
    end
    return n
end

-- Plain (non-pattern) variant, for needles carrying `|c…` color escapes.
local function countPlain(list, needle)
    local n = 0
    for _, line in ipairs(list) do
        if line:find(needle, 1, true) then n = n + 1 end
    end
    return n
end

local ctx = _G.PC_TEST
local t      = ctx.t
local test   = ctx.test
local inst   = ctx.loadAddon()
local NS     = inst.NS
local addon  = inst.addon
local env    = inst.env
local Schema = NS.Schema

local row  = firstFormatRow(Schema, "Loot")
local cat  = row.category
local g    = row.globalName

local function mark() return #env.DEFAULT_CHAT_FRAME.messages end

-- ---- the Test preview engine -------------------------------------

test("Test prints a header, a per-category block, and a counted footer", function()
    addon:ResetAll()
    local at = mark()
    addon:Test({ kind = "category", value = cat })
    local out = lines(env, at)

    t.truthy(out[1]:find("sample of every format string", 1, true),
        "the report opens with the preview header")
    t.truthy(countMatching(out, "Category: " .. cat) == 1,
        "exactly one category block for a category filter")

    local strings = 0
    for _ in pairs(NS.Defaults[cat].strings) do strings = strings + 1 end
    t.eq(countMatching(out, "Name: "), strings, "one Name line per string in the category")
    t.eq(countMatching(out, "Original: "), strings, "one Original line per string")
    t.eq(countMatching(out, "Formatted: "), strings, "one Formatted line per string")
    t.truthy(out[#out]:find(("end of test output %%(%d strings shown%%)"):format(strings)),
        "the footer counts the strings shown")
end)

test("Test writes every line to the sink it is given, and nothing to chat", function()
    -- The settings panel's Test button hands in the debug console's writer; the
    -- slash verb hands in nothing and gets NS.Print. Both must produce the SAME
    -- report, which is why the sink is a parameter rather than two report bodies.
    addon:ResetAll()
    local chatAt, sunk = mark(), {}
    addon:Test({ kind = "category", value = cat }, function(line) sunk[#sunk + 1] = line end)

    t.eq(mark(), chatAt, "not one line reached the chat frame")
    t.truthy(sunk[1]:find("sample of every format string", 1, true),
        "the header went to the sink")
    t.truthy(sunk[#sunk]:find("end of test output", 1, true), "and so did the footer")

    -- The same report as the default sink's, header to footer, line for line. Its colors are
    -- not the chat's (owner ruling U-25: the console's read the skin, chat's stay Const.Color),
    -- so the two are compared with their escapes stripped.
    local function plain(line) return (line:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
    local at = mark()
    addon:Test({ kind = "category", value = cat })
    local printed = lines(env, at)
    t.eq(#printed, #sunk, "the two reports are the same length")
    for i, line in ipairs(sunk) do
        t.eq(plain(NS.PREFIX .. line), plain(printed[i]), ("line %d is the same text"):format(i))
    end
end)

test("Test previews the Blizzard original from the OnEnable snapshot", function()
    local at = mark()
    addon:Test({ kind = "formatstring", value = g })
    local out = lines(env, at)
    local sawOriginal = false
    for _, line in ipairs(out) do
        if line:find("Original: ", 1, true) and line:find("ORIG:" .. g, 1, true) then
            sawOriginal = true
        end
    end
    t.truthy(sawOriginal, "the Original line renders the snapshotted Blizzard string")
end)

-- A client that never defined LOOT_ITEM_SELF: the snapshot records nil for it,
-- and ApplyStrings then writes PrettyChat's override into the live global. The
-- global is cleared and the addon's own snapshot pass re-run, rather than the
-- loader's `mock` hook, because the loader seeds every registered global with
-- "ORIG:<NAME>" after that hook and before OnEnable.
local function loadWithoutGlobal(globalName)
    local fresh = ctx.loadAddon()
    fresh.env[globalName] = nil
    fresh.addon:SnapshotOriginals()
    fresh.addon:ApplyStrings()
    return fresh
end

test("OriginalFormat answers nil for a global the client never defined, even after ApplyStrings", function()
    -- red under: `originalStrings[g] or _G[g]`
    local fresh = loadWithoutGlobal("LOOT_ITEM_SELF")
    t.truthy(fresh.addon.snapshotKeys.LOOT_ITEM_SELF, "the snapshot pass looked at it")
    t.nilv(fresh.addon.originalStrings.LOOT_ITEM_SELF, "and recorded that it was not there")
    t.eq(fresh.env.LOOT_ITEM_SELF, fresh.addon:GetStringValue("Loot", "LOOT_ITEM_SELF"),
        "the live global now holds PrettyChat's override")
    t.nilv(fresh.NS.OriginalFormat(fresh.addon, "LOOT_ITEM_SELF"),
        "the original is the snapshot's nil, not the override sitting in _G")
end)

test("/pc test's Original line for that global reads (original not available)", function()
    local fresh = loadWithoutGlobal("LOOT_ITEM_SELF")
    local sunk = {}
    fresh.addon:Test({ kind = "formatstring", value = "LOOT_ITEM_SELF" },
        function(line) sunk[#sunk + 1] = line end)
    local original
    for _, line in ipairs(sunk) do
        if line:find("Original: ", 1, true) then original = line end
    end
    t.truthy(original and original:find(fresh.NS.L["(original not available)"], 1, true),
        "the Original line carries the panel's placeholder")
    t.falsy(original and original:find("(error: ", 1, true), "not an error line")
    t.truthy(sunk[#sunk]:find("1 string shown", 1, true),
        "and a missing original is not counted as an errored string")
end)

test("a formatstring filter narrows the report to one string", function()
    local at = mark()
    addon:Test({ kind = "formatstring", value = g })
    local out = lines(env, at)
    t.eq(countPlain(out, "Name: " .. NS.Const.Color.reset .. g), 1,
        "the filtered string is shown")
    t.truthy(out[#out]:find("1 string shown", 1, true),
        "the footer singularizes for a single string")
end)

test("a filter that matches nothing says so instead of printing an empty report", function()
    local at = mark()
    addon:Test({ kind = "category", value = "General" })   -- virtual, no strings
    local out = lines(env, at)
    t.truthy(out[#out]:find("(no matching strings)", 1, true),
        "an empty result is reported explicitly")
    t.eq(countMatching(out, "Category: "), 0, "no category block is emitted")
end)

test("Test warns when the addon is disabled but still previews", function()
    Schema.Set("General.enabled", false)
    local at = mark()
    addon:Test({ kind = "formatstring", value = g })
    local out = lines(env, at)
    t.truthy(out[2]:find("addon is currently disabled", 1, true),
        "the disabled notice follows the header")
    t.eq(countPlain(out, "Name: " .. NS.Const.Color.reset .. g), 1,
        "the preview ignores the enable toggles and still renders")
    addon:ResetAll()
end)

-- TS-2 of docs/test-sim/2026-12-30/: the preview ignores the toggles, so with General visibility
-- holding messages back the report has to say so, in the Categories page's own sentence.
--
-- red under: PrettyChat:Test with no visibility line (each mode's line is missing).
test("Test says when General visibility holds messages back, in the Categories page's words", function()
    local L = NS.L
    local words = {
        never       = L["Messages are not rewritten while General visibility is Never (General > Master controls)."],
        inCombat    = L["Messages are rewritten only in combat, because General visibility is Only in combat (General > Master controls)."],
        outOfCombat = L["Messages are rewritten only out of combat, because General visibility is Only out of combat (General > Master controls)."],
    }
    for mode, note in pairs(words) do
        Schema.Set("General.visibility", mode)
        local at = mark()
        addon:Test({ kind = "formatstring", value = g })
        local out = lines(env, at)
        t.truthy(out[2]:find(note, 1, true), mode .. ": the line under the report's first line says so: " .. out[2])
        t.eq(countPlain(out, "General visibility"), 1, mode .. ": one such line")
        t.eq(countPlain(out, "Name: " .. NS.Const.Color.reset .. g), 1, mode .. ": the string still previews")
    end
    addon:ResetAll()
end)

test("Test says nothing about General visibility on Always, or while the addon is off", function()
    -- red under: a line written on every report, or one beside the disabled line, which already
    -- says why nothing is rewritten whatever visibility is.
    local at = mark()
    addon:Test({ kind = "formatstring", value = g })
    t.eq(countPlain(lines(env, at), "General visibility"), 0, "Always: no line")

    Schema.Set("General.visibility", "never")
    Schema.Set("General.enabled", false)
    at = mark()
    addon:Test({ kind = "formatstring", value = g })
    local out = lines(env, at)
    t.truthy(out[2]:find("addon is currently disabled", 1, true), "the disabled line")
    t.eq(countPlain(out, "General visibility"), 0, "and no second reason under it")
    addon:ResetAll()
end)

-- PC-22: the Categories tab's "Test this category" tooltip promises that a category whose own
-- Enable is off has its strings reported as inactive. The block still renders every string.
--
-- red under: no note under the header of a disabled category; a note on an enabled one.
test("Test notes a category whose Enable is off, under its header, and still previews", function()
    addon:ResetAll()
    local at = mark()
    addon:Test({ kind = "category", value = cat })
    t.eq(countPlain(lines(env, at), "is off"), 0, "an enabled category carries no note")

    Schema.Set(cat .. ".enabled", false)
    at = mark()
    addon:Test({ kind = "category", value = cat })
    local out = lines(env, at)
    local head
    for i, line in ipairs(out) do
        if line:find("Category: " .. cat, 1, true) then head = i end
    end
    t.truthy(head, "the category block is still written")
    t.truthy(out[head + 1]:find("(Enable " .. cat .. " is off", 1, true),
        "the line under its header says the category is off")
    t.truthy(out[head + 1]:find("aren't being applied to live chat", 1, true),
        "and that its strings are inactive in live chat")
    local strings = 0
    for _ in pairs(NS.Defaults[cat].strings) do strings = strings + 1 end
    t.eq(countMatching(out, "Name: "), strings, "and every string still renders")
    addon:ResetAll()
end)

-- TS-3 of docs/test-sim/2026-12-14/: the category-off note in the two states the case above
-- does not reach. Both describe shipped behavior; each was shown red by breaking the
-- condition it pins (testing-§12), then restored.
--
-- red under: the note gated on the `category` filter kind (a formatstring filter loses it).
test("the category-off note follows a formatstring filter into its one block", function()
    addon:ResetAll()
    Schema.Set(cat .. ".enabled", false)
    local at = mark()
    addon:Test({ kind = "formatstring", value = g })
    local out = lines(env, at)
    addon:ResetAll()
    local head
    for i, line in ipairs(out) do
        if line:find("Category: " .. cat, 1, true) then head = i end
    end
    t.truthy(head, "the one category block is written")
    t.truthy(out[head + 1] and out[head + 1]:find("(Enable " .. cat .. " is off", 1, true),
        "the line under its header says the category is off")
    t.eq(countMatching(out, "Name: "), 1, "and the one filtered string renders")
end)

-- red under: the category note written above its header, or the stood-down line moved below
-- the category blocks.
test("stood down with a category off, both notes print, the addon's first", function()
    addon:ResetAll()
    Schema.Set("General.enabled", false)
    Schema.Set(cat .. ".enabled", false)
    local at = mark()
    addon:Test({ kind = "category", value = cat })
    local out = lines(env, at)
    addon:ResetAll()
    t.truthy(out[2] and out[2]:find("addon is currently disabled", 1, true),
        "the stood-down line follows the report's header")
    local head
    for i, line in ipairs(out) do
        if line:find("Category: " .. cat, 1, true) then head = i end
    end
    t.truthy(head and head > 2, "the category block comes after it")
    t.truthy(out[head + 1] and out[head + 1]:find("(Enable " .. cat .. " is off", 1, true),
        "and opens with the category-off line")
    t.eq(countPlain(out, "is off"), 1, "one category-off line, for the one category off")
end)

test("an unrenderable override is reported as an error line, not a crash", function()
    -- Written straight into the DB rather than through Schema.Set, because the
    -- write gate (PC-R-01) refuses this format now. The case is about what the
    -- REPORT does with an unrenderable value that is ALREADY STORED, which is
    -- still reachable: a SavedVariables file written before the gate existed, or
    -- hand-edited since. The report must not stop being able to show it.
    local catDB = addon:EnsureCategoryDB(cat)
    catDB.strings = catDB.strings or {}
    catDB.strings[g] = "%y bad conversion"
    local at = mark()
    local ok = pcall(function() addon:Test({ kind = "formatstring", value = g }) end)
    local out = lines(env, at)
    t.truthy(ok, "Test never propagates a string.format failure")
    t.truthy(countMatching(out, "%(error: ") == 1, "the failing string renders an error line")
    t.truthy(out[#out]:find("0 strings shown, 1 errored", 1, true),
        "the footer separates errored strings from shown ones")
    addon:ResetAll()
end)

test("every Test line routes through the [PC] printer", function()
    local at = mark()
    addon:Test()
    for _, line in ipairs(lines(env, at)) do
        t.truthy(line:sub(1, #NS.PREFIX) == NS.PREFIX, "line carries the [PC] prefix")
    end
end)

-- LibKa0s#138 (kit revision 75): a test mode never names the player. `/pc test` (and the skin
-- picker's console sample, which is the same report) renders every `%s` as the bare placeholder,
-- so it names nobody; this pins that, on both sinks, with the player's name readers answering the
-- kit's sentinel. The console sink is a host closure the recorder cannot see, so each line is
-- noted; the chat lines reach the guard through `M.__printed()`.
test("/pc test never shows the player's real name, on the console or in chat", function()
    local fresh = ctx.loadAddon()
    ctx.assertNoRealName(fresh.mocks, function(guard)
        local sunk = {}
        fresh.addon:Test(nil, function(line)
            sunk[#sunk + 1] = line
            guard:note("console", line)
        end)
        fresh.addon:Test()
        t.truthy(#sunk > 10, "the console report was drawn")
    end)

    -- The guard is live on this mock set: a line built from the player's name reads as a leak.
    local probe = ctx.guardRealName(fresh.mocks)
    probe:note("probe", tostring((fresh.mocks.UnitName("player"))))
    local leaks = #probe:leaks()
    probe:restore()
    t.eq(leaks, 1, "the sentinel answers UnitName(\"player\") on PrettyChat's mock")
end)

-- ---- the memoized sorted name list (PRETTYCHAT-R-09) -------------
--
-- The curated order (PC-LY, item 020's PRC-L01): each defaults entry carries a data-only
-- `order`, and NS.SortedStringNames sorts by (order, GLOBALNAME). The rule is kind first,
-- then Self before Other, then single before Multiple, odd ones last. Written out here
-- rather than derived, because a derivation would agree with whatever the data says.
local CURATED = {
    Loot = {
        "LOOT_ITEM_SELF", "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM", "LOOT_ITEM_MULTIPLE",
        "LOOT_ITEM_PUSHED_SELF", "LOOT_ITEM_PUSHED_SELF_MULTIPLE",
        "LOOT_ITEM_PUSHED", "LOOT_ITEM_PUSHED_MULTIPLE",
        "LOOT_ITEM_BONUS_ROLL_SELF", "LOOT_ITEM_BONUS_ROLL_SELF_MULTIPLE",
        "LOOT_ITEM_BONUS_ROLL", "LOOT_ITEM_BONUS_ROLL_MULTIPLE",
        "BATTLE_PET_LOOT_RECEIVED", "LOOT_DISENCHANT_CREDIT",
        "LOOT_ITEM_REFUND", "LOOT_ITEM_REFUND_MULTIPLE", "LOOT_CURRENCY_REFUND",
    },
    Currency = {
        "CURRENCY_GAINED", "CURRENCY_GAINED_MULTIPLE", "CURRENCY_GAINED_MULTIPLE_BONUS",
        "CURRENCY_LOST_FROM_DEATH",
    },
    Money = {
        "YOU_LOOT_MONEY", "LOOT_MONEY", "YOU_LOOT_MONEY_MOD", "YOU_LOOT_MONEY_GUILD",
        "LOOT_MONEY_SPLIT", "LOOT_MONEY_REFUND", "ERR_QUEST_REWARD_MONEY_S",
        "GENERIC_MONEY_GAINED_RECEIPT",
    },
    Reputation = {
        "FACTION_STANDING_INCREASED", "FACTION_STANDING_INCREASED_GENERIC",
        "FACTION_STANDING_INCREASED_ACH_BONUS", "FACTION_STANDING_INCREASED_ACH_PART",
        "FACTION_STANDING_INCREASED_DOUBLE_BONUS", "FACTION_STANDING_INCREASED_GUARDIAN",
        "FACTION_STANDING_INCREASED_REST_PART", "FACTION_STANDING_INCREASED_BONUS",
        "FACTION_STANDING_INCREASED_REFER_PART",
        "FACTION_STANDING_DECREASED", "FACTION_STANDING_DECREASED_GENERIC",
        "FACTION_STANDING_CHANGED", "FACTION_STANDING_CHANGED_GUILD",
        "FACTION_STANDING_CHANGED_GUILDNAME",
    },
    Experience = {
        "COMBATLOG_XPGAIN_EXHAUSTION1", "COMBATLOG_XPGAIN_EXHAUSTION1_GROUP",
        "COMBATLOG_XPGAIN_EXHAUSTION1_RAID",
        "COMBATLOG_XPGAIN_EXHAUSTION2", "COMBATLOG_XPGAIN_EXHAUSTION2_GROUP",
        "COMBATLOG_XPGAIN_EXHAUSTION2_RAID",
        "COMBATLOG_XPGAIN_EXHAUSTION4", "COMBATLOG_XPGAIN_EXHAUSTION4_GROUP",
        "COMBATLOG_XPGAIN_EXHAUSTION4_RAID",
        "COMBATLOG_XPGAIN_EXHAUSTION5", "COMBATLOG_XPGAIN_EXHAUSTION5_GROUP",
        "COMBATLOG_XPGAIN_EXHAUSTION5_RAID",
        "COMBATLOG_XPGAIN_FIRSTPERSON", "COMBATLOG_XPGAIN_FIRSTPERSON_GROUP",
        "COMBATLOG_XPGAIN_FIRSTPERSON_RAID",
        "COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED", "COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED_GROUP",
        "COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED_RAID",
        "COMBATLOG_XPGAIN_QUEST", "COMBATLOG_XPLOSS_FIRSTPERSON_UNNAMED",
    },
    Honor = {
        "COMBATLOG_HONORGAIN", "COMBATLOG_HONORGAIN_EXHAUSTION1", "COMBATLOG_HONORGAIN_NO_RANK",
        "COMBATLOG_HONORGAIN_NO_RANK_EXHAUSTION1", "COMBATLOG_HONORAWARD", "COMBATLOG_DISHONORGAIN",
    },
    Tradeskill = {
        "LOOT_ITEM_CREATED_SELF", "LOOT_ITEM_CREATED_SELF_MULTIPLE", "CREATED_ITEM",
        "CREATED_ITEM_MULTIPLE", "TRADESKILL_LOG_FIRSTPERSON", "TRADESKILL_LOG_THIRDPERSON",
        "OPEN_LOCK_SELF", "OPEN_LOCK_OTHER", "SKILL_RANK_UP", "ERR_SKILL_UP_SI", "ERR_SKILL_GAINED_S",
        "ERR_LEARN_RECIPE_S", "ERR_PROFESSIONS_RECIPE_DISCOVERY_S",
    },
    Misc = {
        "ERR_QUEST_REWARD_EXP_I", "ERR_ZONE_EXPLORED_XP", "ERR_ZONE_EXPLORED",
        "ERR_LEARN_SPELL_S", "ERR_LEARN_ABILITY_S", "ERR_LEARN_PASSIVE_S",
        "ERR_LEARN_MOUNT_S", "ERR_LEARN_COMPANION_S", "ERR_LEARN_TOY_S", "ERR_LEARN_HEIRLOOM_S",
        "ERR_LEARN_TRANSMOG_S", "ERR_LEARN_WARBAND_SCENE_S",
    },
}

local function sortedKeys(category)
    return CURATED[category] or {}
end

test("the curated order names every shipped string exactly once", function()
    for category, catData in pairs(NS.Defaults) do
        local want, seen = sortedKeys(category), {}
        for _, name in ipairs(want) do
            t.truthy(catData.strings[name], ("%s: curated %s is a shipped string"):format(category, name))
            t.falsy(seen[name], ("%s: %s is listed once"):format(category, name))
            seen[name] = true
        end
        for name in pairs(catData.strings) do
            t.truthy(seen[name], ("%s: shipped %s has a curated place"):format(category, name))
        end
    end
end)

test("SortedStringNames ranks by order, then GLOBALNAME, and puts unranked names last", function()
    local i = ctx.loadAddon()
    -- A category nothing has asked for yet, so the memo has no entry for it.
    i.NS.Defaults.PCLY_PROBE = { enabled = true, strings = {
        ZETA = { order = 2 }, ALPHA = {}, OMEGA = { order = 1 }, BETA = {}, GAMMA = { order = 2 },
    } }
    t.eq(table.concat(i.NS.SortedStringNames("PCLY_PROBE"), ","), "OMEGA,GAMMA,ZETA,ALPHA,BETA",
        "ranked first by order with ties on the name, then the unranked by name")
end)

test("the /pc test report lists each category's strings in the curated order", function()
    addon:ResetAll()
    local sunk = {}
    addon:Test(nil, function(line) sunk[#sunk + 1] = line end)
    local seen = {}
    for _, line in ipairs(sunk) do
        if line:find("Name: ", 1, true) then seen[#seen + 1] = line:match("|r([%w_]+)$") end
    end
    local want = {}
    for _, category in ipairs(Schema.CATEGORY_ORDER) do
        for _, name in ipairs(sortedKeys(category)) do want[#want + 1] = name end
    end
    t.eq(#seen, #want, "one Name: line per shipped string")
    for i, name in ipairs(want) do
        t.eq(seen[i], name, ("Name: line %d is the curated key"):format(i))
    end
end)

test("SortedStringNames answers the same curated table on every call", function()
    t.eq(type(NS.SortedStringNames), "function", "NS.SortedStringNames is published")
    for _, category in ipairs(Schema.CATEGORY_ORDER) do
        local first = NS.SortedStringNames(category)
        t.truthy(first == NS.SortedStringNames(category),
            category .. ": the second call answers the cached table")
        local want = sortedKeys(category)
        t.eq(#first, #want, category .. ": every shipped name is listed")
        for i, name in ipairs(want) do
            t.eq(first[i], name, ("%s: entry %d is in the curated order"):format(category, i))
        end
    end
end)

test("a formatstring-filtered report does not shrink the cached list", function()
    local full = #NS.SortedStringNames(cat)
    t.truthy(full > 1, "the category has more than the one filtered string")
    addon:Test({ kind = "formatstring", value = g }, function() end)
    t.eq(#NS.SortedStringNames(cat), full, "the filter built a new table, not a shrunk cache")
end)

-- ---- the console report's colors (U-25) ---------------------------------
--
-- The owner's U-25 (Ka0sAddonsCommonTasks docs/2026-11-20-LIBKA0S_94_97_99_100/SD_RULE.md,
-- 2026-11-20): `/pc test`'s report lives in the skinned debug console, which L13 (chat lines)
-- does not cover, so its labels read owner tokens that follow role tokens: the green labels
-- `pc.reportLabel` (sem.good), the gold header `pc.reportHead` (text.heading), the gray
-- placeholder and error lines `pc.note` (text.muted), and the white note() header and footer
-- drop their escape for the console's own log.text. Ka0s Default keeps today's bytes. The chat
-- report (a degraded load, no sink) keeps Const.Color.

-- The report of `g` through a console-style sink, written under one skin and put back after.
local function reportUnder(instance, skinKey, filter, toChat)
    local Skin = instance.env.LibStub("LibKa0s-Skin-1.0")
    local source, skin = Skin:GetChoice("PrettyChat")
    Skin:SetChoice("PrettyChat", "ka0s", skinKey)
    local sunk, want = {}, {
        label = instance.NS.SkinEscape("sem.good"),
        head  = instance.NS.SkinEscape("text.heading"),
        muted = instance.NS.SkinEscape("text.muted"),
    }
    local at = #instance.env.DEFAULT_CHAT_FRAME.messages
    if toChat then
        instance.addon:Test(filter or { kind = "formatstring", value = g })
        for i = at + 1, #instance.env.DEFAULT_CHAT_FRAME.messages do
            sunk[#sunk + 1] = instance.env.DEFAULT_CHAT_FRAME.messages[i]
        end
    else
        instance.addon:Test(filter or { kind = "formatstring", value = g },
            function(line) sunk[#sunk + 1] = line end)
    end
    Skin:SetChoice("PrettyChat", source, skin)
    return sunk, want
end

local function lineWith(list, needle)
    for _, line in ipairs(list) do
        if line:find(needle, 1, true) then return line end
    end
end

-- red under: LABEL built from Const.Color.green at load
test("the console report's labels follow the skin through pc.reportLabel", function()
    local C = NS.Const.Color
    local base = reportUnder(inst, "ka0s")
    local nameLine = lineWith(base, "Name: ")
    t.eq(nameLine and nameLine:sub(1, #C.green), C.green, "Ka0s Default keeps today's green")

    local sunk, want = reportUnder(inst, "obsidian")
    t.truthy(want.label ~= C.green, "the probe skin's sem.good is not today's green")
    for _, label in ipairs({ "Name: ", "Original: ", "Formatted: " }) do
        local line = lineWith(sunk, label)
        t.eq(line and line:sub(1, #want.label), want.label, label .. "takes Obsidian's sem.good")
    end
end)

-- red under: the header typed as Const.Color.gold
test("the console report's category header follows the skin through pc.reportHead", function()
    local C = NS.Const.Color
    local base = reportUnder(inst, "ka0s", { kind = "category", value = cat })
    local head = lineWith(base, "Category: ")
    t.eq(head and head:sub(1, #C.gold), C.gold, "Ka0s Default keeps today's gold")

    local sunk, want = reportUnder(inst, "obsidian", { kind = "category", value = cat })
    head = lineWith(sunk, "Category: ")
    t.truthy(want.head ~= C.gold, "the probe skin's text.heading is not today's gold")
    t.eq(head and head:sub(1, #want.head), want.head, "the header takes Obsidian's text.heading")
end)

-- red under: note() (Const.Color.white) on the console's header and footer
test("the console report's header and footer carry no escape, so they draw log.text", function()
    local sunk = reportUnder(inst, "obsidian")
    t.eq(sunk[1], NS.L["sample of every format string (preview ignores enable toggles):"],
        "the header is the plain string")
    t.falsy(sunk[#sunk]:find("|c", 1, true), "the footer carries no color escape")
    t.truthy(sunk[#sunk]:find("1 string shown", 1, true), "and is still the footer")
end)

-- red under: the placeholder typed as Const.Color.gray
test("the console report's placeholder follows the skin through pc.note", function()
    local fresh = loadWithoutGlobal("LOOT_ITEM_SELF")
    local sunk, want = reportUnder(fresh, "obsidian", { kind = "formatstring", value = "LOOT_ITEM_SELF" })
    local original = lineWith(sunk, "Original: ")
    local placeholder = want.muted .. fresh.NS.L["(original not available)"]
    t.truthy(want.muted ~= NS.Const.Color.gray, "the probe skin's text.muted is not today's gray")
    t.truthy(original and original:find(placeholder, 1, true), "the placeholder takes Obsidian's text.muted")
end)

-- red under: a console palette leaking onto the chat path
test("the chat report keeps the chat escapes under every skin (L13)", function()
    local C = NS.Const.Color
    local sunk = reportUnder(inst, "obsidian", nil, true)
    t.truthy(lineWith(sunk, C.green .. "Name: "), "the chat report's labels stay Const.Color.green")
    t.truthy(lineWith(sunk, C.white .. "sample of every format string"), "and its header stays white")
end)
