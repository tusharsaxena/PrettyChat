-- tests/test_defaults.lua — integrity of defaults/Defaults.lua, the addon's
-- bulk reference data (every category, every Blizzard GLOBALNAME, every
-- replacement format string). Nothing here re-states the data; each case is a
-- shape/consistency invariant that a hand-edit to the ~170-entry table could
-- silently break — a missing label, a lower-cased global name, a format
-- string whose conversions don't render, or drift between the defaults and
-- the schema built on top of them.

local ctx = _G.PC_TEST
local t      = ctx.t
local test   = ctx.test
local inst   = ctx.loadAddon()
local NS     = inst.NS
local Schema = NS.Schema

local ORDER = Schema.CATEGORY_ORDER

local function inOrder(name)
    for _, c in ipairs(ORDER) do
        if c == name then return true end
    end
    return false
end

-- Flat { category, globalName, strData } list over the whole table.
local entries = {}
for category, catData in pairs(NS.Defaults) do
    for globalName, strData in pairs(catData.strings or {}) do
        entries[#entries + 1] = { category, globalName, strData }
    end
end

test("the defaults table is non-empty and carries real entries", function()
    t.truthy(next(NS.Defaults) ~= nil, "NS.Defaults is populated")
    t.truthy(#entries > 50, "the reference data carries the full string surface")
end)

test("every defaults category appears in CATEGORY_ORDER", function()
    for category in pairs(NS.Defaults) do
        t.truthy(inOrder(category),
            ("category %q is listed in CATEGORY_ORDER"):format(category))
    end
end)

test("every ordered category except the virtual General has backing data", function()
    for _, category in ipairs(ORDER) do
        if category == "General" then
            t.nilv(NS.Defaults[category], "General is virtual — no defaults entry")
        else
            t.truthy(NS.Defaults[category],
                ("ordered category %q has a defaults entry"):format(category))
        end
    end
end)

test("CATEGORY_ORDER lists General first and has no duplicates", function()
    t.eq(ORDER[1], "General", "General sorts to the top of the addon list")
    local seen = {}
    for _, c in ipairs(ORDER) do
        t.falsy(seen[c], ("category %q appears once"):format(c))
        seen[c] = true
    end
end)

test("every category declares a boolean enabled flag and a strings table", function()
    for category, catData in pairs(NS.Defaults) do
        t.eq(type(catData.enabled), "boolean",
            ("%s.enabled is a boolean"):format(category))
        t.eq(type(catData.strings), "table",
            ("%s.strings is a table"):format(category))
        t.truthy(next(catData.strings) ~= nil,
            ("%s registers at least one string"):format(category))
    end
end)

test("every key is a Blizzard-style UPPERCASE global name", function()
    for _, e in ipairs(entries) do
        local globalName = e[2]
        t.truthy(globalName:match("^%u[%u%d_]*$") ~= nil,
            ("%q is an UPPERCASE_GLOBAL_NAME"):format(globalName))
    end
end)

test("every entry carries a non-empty label and default", function()
    for _, e in ipairs(entries) do
        local category, globalName, strData = e[1], e[2], e[3]
        local where = category .. "." .. globalName
        t.eq(type(strData.label), "string", where .. " has a string label")
        t.truthy((strData.label or "") ~= "", where .. " label is non-empty")
        t.eq(type(strData.default), "string", where .. " has a string default")
        t.truthy((strData.default or "") ~= "", where .. " default is non-empty")
    end
end)

-- The curated list order (PC-LY, item 020's PRC-L01). `order` is display data, never a
-- SavedVariables key: NS.SortedStringNames reads it, and nothing writes it.
test("every entry carries a positive integer order, unique within its category", function()
    local byCategory = {}
    for _, e in ipairs(entries) do
        local category, globalName, strData = e[1], e[2], e[3]
        local where = category .. "." .. globalName
        local n = strData.order
        t.truthy(type(n) == "number" and n >= 1 and n == math.floor(n), where .. " has a positive integer order")
        byCategory[category] = byCategory[category] or {}
        t.falsy(byCategory[category][n], ("%s: order %s is not reused"):format(where, tostring(n)))
        byCategory[category][n] = globalName
    end
end)

-- The relabels item 020 made (PRC-L03: noun first, qualifier in parentheses; PRC-L04: the
-- jargon labels). A label is display text: the paths these rows store under did not move.
test("the item 020 labels read noun first and name the chat line", function()
    local want = {
        Money = {
            GENERIC_MONEY_GAINED_RECEIPT = "Money Gained (Generic)",
            ERR_QUEST_REWARD_MONEY_S     = "Money Gained (Quest Reward)",
        },
        Loot = { LOOT_ITEM_REFUND_MULTIPLE = "Item Refund (Multiple)" },
        Experience = {
            COMBATLOG_XPGAIN_FIRSTPERSON               = "XP Gain (Kill, No Bonus)",
            COMBATLOG_XPGAIN_FIRSTPERSON_GROUP         = "XP Gain (Kill, No Bonus, Group)",
            COMBATLOG_XPGAIN_FIRSTPERSON_RAID          = "XP Gain (Kill, No Bonus, Raid)",
            COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED       = "XP Gain (No Source)",
            COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED_GROUP = "XP Gain (No Source, Group)",
            COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED_RAID  = "XP Gain (No Source, Raid)",
            COMBATLOG_XPLOSS_FIRSTPERSON_UNNAMED       = "XP Loss",
        },
    }
    for category, labels in pairs(want) do
        for globalName, label in pairs(labels) do
            t.eq(NS.Defaults[category].strings[globalName].label, label, category .. "." .. globalName)
        end
    end
end)

test("labels are unique within their category", function()
    local byCategory = {}
    for _, e in ipairs(entries) do
        local category, globalName, strData = e[1], e[2], e[3]
        byCategory[category] = byCategory[category] or {}
        local clash = byCategory[category][strData.label]
        t.falsy(clash, ("%s: label %q is not reused (clashes with %s)")
            :format(category, strData.label, tostring(clash)))
        byCategory[category][strData.label] = globalName
    end
end)

test("every default format string renders with sample arguments", function()
    -- A default whose conversions can't be filled would show as an error
    -- line in the panel preview and in /pc test for every user.
    for _, e in ipairs(entries) do
        local rendered, err = NS.RenderSample(e[3].default)
        t.truthy(rendered, ("%s.%s renders (%s)"):format(e[1], e[2], tostring(err)))
    end
end)

-- ---------------------------------------------------------------------
-- The positional-prefix rule (PC-R-01 / PC-R-02, testing-§12).
--
-- The case ABOVE renders each default against arguments synthesized FROM THAT
-- SAME STRING, so it can only ever agree with itself: a default asking for
-- `%s %d` gets a string and a number and renders happily, whatever Blizzard
-- actually passes at that call site. That is why it stayed green while
-- FACTION_STANDING_DECREASED_GENERIC asked for an argument the game never sends
-- and FACTION_STANDING_INCREASED_GUARDIAN put the guardian's NAME into `%d`.
-- Both raised in a live client, for every user, on a routine reputation gain.
--
-- The check below compares against the SHIPPED BLIZZARD SIGNATURE in
-- GlobalStrings/ instead — the dump of the client's own strings, regenerated
-- from each Retail build's GlobalStrings DB2 (docs/validate-seeds.md) — so the
-- arguments are the ones the game really hands over.
--
-- THE RULE IS A PREFIX, NOT AN EQUALITY. Lua's string.format ignores surplus
-- arguments: string.format("a %s", "x", "extra") is "a x". So an override may
-- stop early and drop trailing conversions it does not want to display, and
-- that is safe. What is never safe is asking for MORE than Blizzard passes (the
-- missing argument raises) or asking for a DIFFERENT TYPE at a position (a name
-- into %d raises). Written to equality this case is red on six rows on the day
-- it lands; four of those six are deliberate:
--
--   LOOT_DISENCHANT_CREDIT   [s]    of Blizzard's [s,s]
--   COMBATLOG_DISHONORGAIN   []     of Blizzard's [s]
--   OPEN_LOCK_OTHER          [s,s]  of Blizzard's [s,s,s]
--   OPEN_LOCK_SELF           [s]    of Blizzard's [s,s]
--
-- THESE FOUR ARE SANCTIONED AND MUST NOT BE "FIXED". They are named in
-- SANCTIONED_TRUNCATIONS below and the case asserts the set is exactly those
-- four, in both directions: a NEW truncation is red (it wants a decision), and
-- lengthening one of these four back to Blizzard's full list is also red —
-- harmless in itself, but it means this register is stale and the name should
-- be removed from it in the same change.
-- ---------------------------------------------------------------------

local SANCTIONED_TRUNCATIONS = {
    LOOT_DISENCHANT_CREDIT = "shows the item only; Blizzard's second %s is the disenchanter",
    COMBATLOG_DISHONORGAIN = "shows the tag only; Blizzard's %s is the dishonored unit",
    OPEN_LOCK_OTHER        = "shows opener + object; Blizzard's third %s is the key used",
    OPEN_LOCK_SELF         = "shows the object only; Blizzard's second %s is the key used",
}

-- THE ADDON'S OWN WALK, not a copy of it. Both lived here until PC-R-01: this
-- file understood exactly what a format demands of its caller and the shipped
-- code did not, so the one place that could have refused a dangerous write —
-- Schema.Set — had nothing to ask. modules/Override.lua owns the walk now, the
-- Preview and the write gate read it, and this case reads the same function, so
-- a change to it that broke the defaults comparison cannot hide behind a second
-- implementation.
local conversionSequence = NS.ConversionSequence
local showSequence       = NS.DescribeSequence

-- The shipped Blizzard signatures, loaded HERE and directly rather than read off
-- the namespace. PrettyChat.toc no longer carries the GlobalStrings/ chunks
-- (PC-R-05): after PC-R-04 the panel reads this client's OnEnable snapshot, so
-- the client was parsing 1.89 MB at every login to serve zero lookups. The
-- chunks stay in the repo as the reference data THIS case compares against, and
-- .pkgmeta keeps them out of the shipped zip. Loading them here is what makes
-- that split honest: the data is a test fixture now, and the file that needs it
-- is the file that loads it.
local function loadShippedGlobalStrings()
    local box, n = {}, 0
    while true do
        local chunk = loadfile(("%s/GlobalStrings/GlobalStrings_%03d.lua"):format(ctx.root, n + 1))
        if not chunk then break end
        n = n + 1
        chunk("PrettyChat", box)
    end
    return box.GlobalStrings, n
end

test("every default's conversion sequence is a positional prefix of Blizzard's", function()
    local shipped, chunkCount = loadShippedGlobalStrings()
    -- Guards on the guard: a fixture that failed to load would make every
    -- comparison below vacuous, and the first assertion in the loop the only
    -- thing left standing.
    t.truthy(chunkCount > 20, ("the GlobalStrings/ chunks loaded (%d found)"):format(chunkCount))
    t.truthy(shipped, "the chunks populated a reference table")
    t.nilv(NS.GlobalStrings, "and the addon itself no longer loads that table (PC-R-05)")

    local truncated = {}
    for _, e in ipairs(entries) do
        local category, globalName, strData = e[1], e[2], e[3]
        local blizzard = shipped and shipped[globalName]

        -- A default overriding a global the dump has never heard of cannot be
        -- checked at all, which is a worse state than a mismatch.
        t.truthy(type(blizzard) == "string",
            ("%s.%s has a shipped Blizzard original to compare against"):format(category, globalName))

        if type(blizzard) == "string" then
            local ovr  = conversionSequence(strData.default)
            local blz  = conversionSequence(blizzard)

            t.truthy(ovr.n <= blz.n, ("%s.%s asks for %d conversions but Blizzard passes %d — %s vs %s; the surplus has no argument and string.format raises")
                :format(category, globalName, ovr.n, blz.n, showSequence(ovr), showSequence(blz)))

            for i = 1, math.min(ovr.n, blz.n) do
                t.eq(ovr[i], blz[i], ("%s.%s conversion #%d takes a %s but Blizzard passes a %s (%s vs %s)")
                    :format(category, globalName, i, tostring(ovr[i]), tostring(blz[i]),
                            showSequence(ovr), showSequence(blz)))
            end

            if ovr.n < blz.n then
                truncated[globalName] = true
                t.truthy(SANCTIONED_TRUNCATIONS[globalName],
                    ("%s.%s stops at %d of Blizzard's %d conversions. Dropping trailing arguments is SAFE — string.format ignores surplus — but an unlisted truncation is an undecided one: either restore the conversions or add the key to SANCTIONED_TRUNCATIONS with the reason")
                        :format(category, globalName, ovr.n, blz.n))
            end
        end
    end

    -- The other direction: the register must not outlive the truncations.
    for globalName in pairs(SANCTIONED_TRUNCATIONS) do
        t.truthy(truncated[globalName],
            ("%s is listed in SANCTIONED_TRUNCATIONS but its default no longer truncates — drop the entry in the same change that lengthened it")
                :format(globalName))
    end
end)

test("no default carries a raw newline or tab", function()
    for _, e in ipairs(entries) do
        t.falsy(e[3].default:find("[\n\t]"),
            ("%s.%s has no raw newline/tab"):format(e[1], e[2]))
    end
end)

test("no Blizzard global is registered under two categories", function()
    -- One _G key, one row: two registrations write the same global and the later
    -- category in CATEGORY_ORDER silently wins, which left the other a dead setting
    -- (PRETTYCHAT-R-02, the Loot copies of LOOT_ITEM_CREATED_SELF[_MULTIPLE]).
    local owner = {}
    for _, e in ipairs(entries) do
        local category, globalName = e[1], e[2]
        t.nilv(owner[globalName],
            ("%s is registered under %s and %s"):format(globalName, tostring(owner[globalName]), category))
        owner[globalName] = category
    end
end)

-- The composed Master controls block, which is the whole of the General page:
-- Enable PrettyChat, General visibility, Debug console, Minimap button. Written
-- out as a number because it is what the defaults table CANNOT imply — those four
-- rows are LibKa0s-Options-1.0's canonical block rather than this addon's data
-- (options-ui-§15), and the frameless omission of master scale, master alpha and
-- lock frame is what makes it four rather than seven. The fourth arrived with the
-- launcher (launcher-§3, OptionsCompose minor 7): stored rather than session, and
-- its default lives in defaults/Profile.lua's NS.GlobalDefaults rather than in NS.Defaults,
-- which is exactly why the defaults table cannot imply it either.
local MASTER_ROWS = 4
-- The Skin tab's eight skin.* rows (settings/SchemaSkin.lua, PC-01): source, skin, the Scope's two
-- exceptions, the font and texture overrides, the font outline (LibKa0s v1.82.0) and pickerSeen. Written out for the reason the block
-- above is: their defaults live in defaults/Profile.lua's profile.skin, not in NS.Defaults.
local SKIN_ROWS = 8
-- The Window tab's four window.* rows (settings/SchemaWindow.lua, FF-2, LibKa0s#98 and #167): the fade switch,
-- its two durations and Tool window scale. Written out for the same reason: their defaults live in defaults/Profile.lua's
-- profile.window, and the rows are the library's O.FadeRows.
local WINDOW_ROWS = 4

test("the schema builds exactly the rows the defaults imply", function()
    -- the Master controls block + 1 row per backed category + 2 rows per string
    -- registration. Any drift means Schema and Defaults disagree.
    local backedCategories = 0
    for _, c in ipairs(ORDER) do
        if NS.Defaults[c] then backedCategories = backedCategories + 1 end
    end
    local expected = MASTER_ROWS + SKIN_ROWS + WINDOW_ROWS + backedCategories + (#entries * 2)

    local actual = 0
    for _, c in ipairs(ORDER) do
        actual = actual + #Schema.RowsByCategory(c)
    end
    t.eq(actual, expected, "schema row count matches the defaults surface")
    t.eq(Schema.validation.checked, expected, "the load-time validator saw every row")
end)

test("every string registration has both of its schema rows", function()
    for _, e in ipairs(entries) do
        local base = e[1] .. "." .. e[2]
        t.truthy(Schema.FindByPath(base .. ".enabled"), base .. ".enabled row exists")
        t.truthy(Schema.FindByPath(base .. ".format"), base .. ".format row exists")
    end
end)

test("each format row's schema default is the defaults-table default", function()
    for _, e in ipairs(entries) do
        local row = Schema.FindByPath(e[1] .. "." .. e[2] .. ".format")
        t.eq(row.default, e[3].default,
            ("%s.%s format row carries the defaults value"):format(e[1], e[2]))
    end
end)

-- savedvariables-§2: defaults/Profile.lua is the only place a setting's default is
-- hard-coded (PC-94). Scans every authored source the TOC loads, with
-- line comments stripped, for the literals the old copies used. defaults/Defaults.lua
-- is exempt: it is the per-string reference data (NS.Defaults), whose per-category
-- `enabled = true` IS that data's declaration, and it sits in defaults/ too.
test("defaults are declared only in defaults/Profile.lua", function()
    local EXEMPT = { ["defaults/Profile.lua"] = true, ["defaults/Defaults.lua"] = true }
    local LITERALS = {
        "schemaVersion%s*=%s*0%f[^%w_]",
        "hide%s*=%s*false",
        'visibility%s*=%s*"always"',
        "enabled%s*=%s*true",
    }
    local scanned, hits = 0, {}
    for _, rel in ipairs(ctx.loadAddon.tocFiles) do
        local path = rel:gsub("\\", "/")
        if path:match("%.lua$") and not EXEMPT[path] then
            local fh = assert(io.open(ctx.root .. "/" .. path, "r"))
            local n = 0
            for line in fh:lines() do
                n = n + 1
                local code = line:gsub("%-%-.*$", "")
                for _, pat in ipairs(LITERALS) do
                    if code:find(pat) then
                        hits[#hits + 1] = ("%s:%d: %s"):format(path, n, pat)
                    end
                end
            end
            fh:close()
            scanned = scanned + 1
        end
    end
    t.truthy(scanned > 5, "the scan read the addon's authored sources")
    t.eq(table.concat(hits, "\n"), "", "no default literal outside defaults/Profile.lua")
end)

-- PC-23 (issue #23): the skill-up line. The client carries the same sentence under two keys,
-- SKILL_RANK_UP and ERR_SKILL_UP_SI, and which one a given skill-up prints through was never
-- probed, so both are rewritten, with one default between them: the player sees one look
-- whichever key fires. The progression lines sit where the owner ruled (option B): the
-- tradeskill family on Tradeskill, exploration, learning and collection adds on Misc.
test("PC-23: the skill-up line is rewritten under both of its keys, with one default", function()
    local rank = NS.Defaults.Tradeskill.strings.SKILL_RANK_UP
    local err  = NS.Defaults.Tradeskill.strings.ERR_SKILL_UP_SI
    t.truthy(rank, "Tradeskill carries SKILL_RANK_UP")
    t.truthy(err, "Tradeskill carries ERR_SKILL_UP_SI")
    t.eq(rank and rank.default, err and err.default, "both keys share one default format")
    local home = {
        Tradeskill = { "SKILL_RANK_UP", "ERR_SKILL_UP_SI", "ERR_SKILL_GAINED_S", "ERR_LEARN_RECIPE_S",
                       "ERR_PROFESSIONS_RECIPE_DISCOVERY_S" },
        Misc = { "ERR_ZONE_EXPLORED", "ERR_LEARN_SPELL_S", "ERR_LEARN_ABILITY_S", "ERR_LEARN_PASSIVE_S",
                 "ERR_LEARN_MOUNT_S", "ERR_LEARN_COMPANION_S", "ERR_LEARN_TOY_S", "ERR_LEARN_HEIRLOOM_S",
                 "ERR_LEARN_TRANSMOG_S", "ERR_LEARN_WARBAND_SCENE_S" },
    }
    for category, names in pairs(home) do
        for _, name in ipairs(names) do
            t.truthy(NS.Defaults[category].strings[name], ("%s lives on %s"):format(name, category))
        end
    end
end)

-- TS-1 of docs/test-sim/2026-12-30/: the preview's plain-text slots. A faction, a creature, a player
-- or a sum of money is not a link, so live it draws in the color the format sets before its slot, and
-- the sample has to do the same. Read against Blizzard's signature, because `/pc test` renders the
-- original too, and it may pass a slot PrettyChat's default leaves out.
local ALL_PLAIN = { "Money", "Reputation", "Experience", "Honor" }
local OTHER_PLAYER = {
    LOOT_ITEM = "Loot", LOOT_ITEM_MULTIPLE = "Loot", LOOT_ITEM_PUSHED = "Loot", LOOT_ITEM_PUSHED_MULTIPLE = "Loot",
    LOOT_ITEM_BONUS_ROLL = "Loot", LOOT_ITEM_BONUS_ROLL_MULTIPLE = "Loot",
    CREATED_ITEM = "Tradeskill", CREATED_ITEM_MULTIPLE = "Tradeskill",
}

test("no money, reputation, experience or honor line previews in link green (TS-1 of 2026-12-30)", function()
    -- red under: a %s of these four categories left out of PLAIN_SLOTS (modules/Override.lua), a string
    -- added to one of them without its hint, or a hint on the wrong slot.
    local shipped = loadShippedGlobalStrings()
    local slots = 0
    for _, category in ipairs(ALL_PLAIN) do
        for globalName, strData in pairs(NS.Defaults[category].strings) do
            for _, fmt in ipairs({ strData.default, shipped[globalName] }) do
                local rendered = NS.RenderSample(fmt, globalName) or ""
                t.falsy(rendered:find("|cff1eff00", 1, true), globalName .. " previews as a link: " .. rendered)
                if rendered:find("Sample", 1, true) then slots = slots + 1 end
            end
        end
    end
    t.truthy(slots > 60, "the lines with a name or a sum were read: " .. slots)
end)

test("another player's name previews plain and the item beside it as a link (TS-1 of 2026-12-30)", function()
    -- red under: slot 1 left as a link (`|cfff6b26b|cff1eff00Sample|r`), or the item's slot made plain too.
    for globalName, category in pairs(OTHER_PLAYER) do
        local rendered = NS.RenderSample(NS.Defaults[category].strings[globalName].default, globalName)
        t.truthy(rendered:find("|cfff6b26bSample|cffffffff", 1, true), globalName .. ": the name: " .. rendered)
        t.truthy(rendered:find("+ |cff1eff00Sample|r", 1, true), globalName .. ": the item: " .. rendered)
    end
end)

test("every plain-slot hint names a %s that Blizzard passes", function()
    -- red under: a hint on a number, or past the last argument the game sends.
    local shipped = loadShippedGlobalStrings()
    for globalName, slots in pairs(NS.PLAIN_SLOTS) do
        local seq = conversionSequence(shipped[globalName] or "")
        for _, i in ipairs(slots) do
            t.eq(seq[i], "string", ("%s slot %d is a %%s in %s"):format(globalName, i, showSequence(seq)))
        end
    end
end)
