-- tests/test_slash.lua — settings/Slash.lua. Two things are under test: the
-- dispatcher itself (verb lookup, case handling, usage/error paths for every
-- verb) and slash-commands-§5 output conformance — the shared schema-driven
-- value formatter, the FormatKV gold/white `get` echo, and the green-header /
-- azure-group `list` colors. Most cases drive the real `/pc` entry point so
-- the COMMANDS table and the dispatcher are exercised together.

local function run(NS, name, rest)
    for _, e in ipairs(NS.COMMANDS) do
        if e[1] == name then return e[3](rest or "") end
    end
    error("no '" .. name .. "' command in NS.COMMANDS")
end

local function last(env) return env.DEFAULT_CHAT_FRAME.messages[#env.DEFAULT_CHAT_FRAME.messages] end
local function has(env, needle)
    for _, m in ipairs(env.DEFAULT_CHAT_FRAME.messages) do
        if m:find(needle, 1, true) then return true end
    end
    return false
end

local ctx = _G.PC_TEST
local t     = ctx.t
local test  = ctx.test
local inst  = ctx.loadAddon()
local NS    = inst.NS
local addon = inst.addon
local env   = inst.env
local C      = NS.Const.Color
local PREFIX = NS.PREFIX
local Schema = NS.Schema

-- Drive the real entry point, and return only the lines it emitted.
local function slash(input)
    local from = #env.DEFAULT_CHAT_FRAME.messages
    addon:OnSlashCommand(input)
    local out = {}
    for i = from + 1, #env.DEFAULT_CHAT_FRAME.messages do
        out[#out + 1] = env.DEFAULT_CHAT_FRAME.messages[i]
    end
    return out
end

local function joined(input) return table.concat(slash(input), "\n") end

-- `/pc test` writes to the DEBUG CONSOLE, not the chat frame -- the same act the panel's Test
-- button performs (settings/Panel.lua's PrettyChat:TestToConsole). The two used to disagree,
-- which made one name mean two things; these two helpers are the chat pair above, pointed at
-- the console buffer instead.
local function console(input)
    local from = #NS.DebugLog.buffer
    addon:OnSlashCommand(input)
    -- A report over REPORT_SYNC_LINES fills a step a frame (stepReports): run the frames out.
    for _ = 1, 50 do if env.__fireTimers() == 0 then break end end
    local out = {}
    for i = from + 1, #NS.DebugLog.buffer do out[#out + 1] = NS.DebugLog.buffer[i] end
    return out
end

local function consoleJoined(input) return table.concat(console(input), "\n") end

local formatPath = "Loot.LOOT_ITEM_SELF.format"
local formatRow  = Schema.FindByPath(formatPath)

-- ---- the shared value formatter ------------------------------------

test("Schema.FormatValue formats bools and doubles pipes in strings", function()
    -- bool → true/false; string → the raw format with `|` doubled.
    local boolRow = Schema.FindByPath("General.enabled")
    t.eq(Schema.FormatValue(boolRow, true),  "true",  "bool true formats as `true`")
    t.eq(Schema.FormatValue(boolRow, false), "false", "bool false formats as `false`")
    t.eq(Schema.FormatValue({ type = "string" }, "|cffff0000%s|r"),
        "||cffff0000%s||r", "string value doubles pipes so color escapes show as text")
end)

test("NS.Print emits the cyan [PC] tag (reclaimed after the AceConsole embed)", function()
    -- architecture-§2 / anti-pattern #36: NewAddon is passed the NS table, so
    -- AceConsole's :Print embed lands on NS and would clobber the cyan printer.
    -- core/PrettyChat.lua reclaims NS.Print right after registration — assert it
    -- still prepends the [PC] PREFIX, not AceConsole's |cff33ff99Name|r: tag.
    NS.Print("hello")
    local line = last(env)
    t.eq(line, PREFIX .. "hello", "NS.Print prepends the cyan [PC] prefix")
    t.falsy(line:find("|cff33ff99", 1, true), "AceConsole's embed did not win")
end)

-- ---- dispatch -------------------------------------------------------

test("a bare /pc opens the settings panel through config", function()
    -- slash-commands-§4: bare /pc runs the registered `config` verb (Slash minor 11),
    -- which opens the top-level category, the landing page. Help is `/pc help`.
    local opens = #env._settings.opened
    local out = slash("")
    t.eq(#env._settings.opened, opens + 1, "Settings.OpenToCategory was called once")
    t.eq(env._settings.opened[#env._settings.opened],
        env._settings.categories[1]:GetID(),
        "it opened the parent category, not a sub-page")
    for _, line in ipairs(out) do
        t.falsy(line:find("slash commands", 1, true), "the help index was not printed")
    end
end)

test("a whitespace-only /pc is bare too", function()
    local opens = #env._settings.opened
    local out = slash("   ")
    t.eq(#env._settings.opened, opens + 1, "the padded input still ran config")
    for _, line in ipairs(out) do
        t.falsy(line:find("slash commands", 1, true), "and printed no help index")
    end
end)

-- The verb list by value, so adding, dropping or moving a verb is a deliberate edit here and
-- not a silent drift of the help index, the landing page and the docs that quote the count.
-- red under: a `profile` row placed anywhere but beside the other settings verbs.
test("COMMANDS is the fifteen verbs, in their order, and help prints one row each", function()
    -- `skin` right after `config` since LibKa0s v1.82.0 (the reserved verb, ruling D-16).
    local ORDER = {
        "help", "config", "skin", "version", "list", "get", "set", "reset", "resetall", "profile",
        "test", "debug", "diagnostics", "enable", "disable",
    }
    local got = {}
    for i, entry in ipairs(NS.COMMANDS) do got[i] = entry[1] end
    t.eq(table.concat(got, " "), table.concat(ORDER, " "), "the verbs, in declaration order")
    t.eq(#slash("help"), 1 + #ORDER, "help is the header plus one row per verb")
end)

test("/pc help prints the help index", function()
    local out = slash("help")
    t.truthy(#out > #NS.COMMANDS, "help emits a header plus one line per command")
    t.truthy(out[1]:find("slash commands", 1, true), "the header names the surface")
end)

test("/pc help lists every command with its description", function()
    local text = joined("help")
    for _, entry in ipairs(NS.COMMANDS) do
        t.truthy(text:find("/pc " .. entry[1], 1, true),
            ("help lists /pc %s"):format(entry[1]))
        t.truthy(text:find(entry[2], 1, true),
            ("help carries the description for /pc %s"):format(entry[1]))
    end
    t.truthy(text:find("/prettychat", 1, true), "help documents the alias")
end)

test("the resetall help row says it resets every setting", function()
    -- `/pc resetall` is PrettyChat:ResetAll, which is db:ResetProfile(): the
    -- addon-wide enable flag and the visibility choice go with every category's
    -- overrides. The row used to promise only a per-category reset,
    -- which undersold it (PRETTYCHAT-R-04).
    local row
    for _, entry in ipairs(NS.COMMANDS) do
        if entry[1] == "resetall" then row = entry end
    end
    t.truthy(row, "resetall is in NS.COMMANDS")
    t.eq(row[2], NS.L["Reset every setting to defaults"], "the row names the whole-profile reset")
    t.truthy(joined("help"):find("Reset every setting to defaults", 1, true),
        "and /pc help prints it")
end)

test("an unknown verb says so and then prints the help index", function()
    local out = slash("nonsense")
    t.truthy(out[1]:find("unknown command 'nonsense'", 1, true), "the verb is echoed back")
    t.truthy(#out > #NS.COMMANDS, "and the help index follows")
end)

test("the verb is lower-cased but the argument keeps its case", function()
    -- Dot paths like Loot.LOOT_ITEM_SELF.format must survive intact.
    local text = joined("GET " .. formatPath)
    t.truthy(text:find(formatPath, 1, true), "the mixed-case path resolved")
    t.falsy(text:find("setting not found", 1, true), "the verb matched despite its casing")
end)

test("extra whitespace around the verb is tolerated", function()
    local text = joined("   version   ")
    t.truthy(text:find("v" .. ctx.mock.metadata.Version, 1, true), "the padded verb dispatched")
end)

test("/pc version prints the tagged version line", function()
    run(NS, "version")
    t.eq(last(env), PREFIX .. "v" .. ctx.mock.metadata.Version,
        "/pc version prints the tagged version line")
end)

test("/pc config routes to the combat-gated panel opener", function()
    local opens = #env._settings.opened
    slash("config")
    t.eq(#env._settings.opened, opens + 1, "the Settings panel was asked to open")
end)

-- ---- get ------------------------------------------------------------

test("/pc get echoes the gold-key/white-value FormatKV line", function()
    -- Same four mandated colors (slash-commands-§5), rendered by the library's one
    -- FormatKV rather than a private copy. The hex CASE changed with the handover —
    -- lowercase ffffff00 to uppercase FFFFFF00 — which the client does not
    -- distinguish and a byte comparison does, so it is pinned as the library's.
    run(NS, "get", "General.enabled")
    local slashLib = env.LibStub("LibKa0s-Slash-1.0", true)
    t.eq(last(env), PREFIX .. slashLib.FormatKV("General.enabled", "true"),
        "/pc get echoes the shared gold-key/white-value pair")
    t.eq(last(env), PREFIX .. "|cFFFFFF00General.enabled|r = |cFFFFFFFFtrue|r",
        "and those are the bytes it renders")
end)

test("/pc get with no path prints usage", function()
    t.truthy(joined("get"):find("Usage: /pc get <path>", 1, true),
        "the library's usage line names this addon's own slash")
end)

test("/pc get on an unknown path reports it as not found", function()
    t.truthy(joined("get Nope.nope"):find("Setting not found: Nope.nope", 1, true),
        "the unknown path is echoed back")
end)

test("/pc get doubles the pipes in a format string so escapes read as text", function()
    local text = joined("get " .. formatPath)
    t.truthy(text:find((formatRow.default:gsub("|", "||")), 1, true),
        "the echoed value is the pipe-doubled format")
end)

-- ---- set ------------------------------------------------------------

test("/pc set accepts every documented truthy bool spelling", function()
    for _, word in ipairs({ "true", "1", "on", "yes", "TRUE", "On" }) do
        Schema.Set("General.enabled", false)
        slash("set General.enabled " .. word)
        t.eq(Schema.Get("General.enabled"), true, ("%q sets the bool true"):format(word))
    end
end)

test("/pc set accepts every documented falsy bool spelling", function()
    for _, word in ipairs({ "false", "0", "off", "no", "FALSE", "Off" }) do
        Schema.Set("General.enabled", true)
        slash("set General.enabled " .. word)
        t.eq(Schema.Get("General.enabled"), false, ("%q sets the bool false"):format(word))
    end
    Schema.Set("General.enabled", true)
end)

test("/pc set rejects an unparseable bool without touching the value", function()
    Schema.Set("General.enabled", true)
    local text = joined("set General.enabled maybe")
    t.truthy(text:find("Invalid value for General.enabled", 1, true),
        "the refusal names the path rather than the input")
    t.truthy(text:find("expected true/false/on/off/1/0/yes/no", 1, true),
        "and the indented reason lists the accepted spellings")
    t.eq(Schema.Get("General.enabled"), true, "the stored value is unchanged")
end)

test("/pc set stores a format string and echoes the stored value", function()
    local out = slash("set " .. formatPath .. " CUSTOM %s here")
    t.eq(Schema.Get(formatPath), "CUSTOM %s here", "the whole remainder is the value")
    local slashLib = env.LibStub("LibKa0s-Slash-1.0", true)
    t.eq(out[#out], PREFIX .. slashLib.FormatKV(formatPath, "CUSTOM %s here"),
        "the echo is a FormatKV line reading back from the DB")
end)

test("/pc set echoes the value the DB actually kept, not the input", function()
    -- Setting a format back to its default clears the override; the echo is
    -- read back after the write so any coercion shows.
    slash("set " .. formatPath .. " " .. formatRow.default)
    local catDB = addon.db.profile.categories["Loot"]
    t.falsy(catDB and catDB.strings and catDB.strings["LOOT_ITEM_SELF"],
        "writing the default cleared the stored override")
    t.truthy(last(env):find((formatRow.default:gsub("|", "||")), 1, true),
        "and the echo still shows the effective value")
end)

test("/pc set with no path prints usage, and with no value refuses by path", function()
    t.truthy(joined("set"):find("Usage: /pc set <path> <value>", 1, true),
        "no path at all prints the library's usage line")
    -- A path with no value is a PARSE failure rather than a usage error now: the
    -- value reaches the descriptor's parser, which refuses an empty string.
    local text = joined("set " .. formatPath)
    t.truthy(text:find("Invalid value for " .. formatPath, 1, true), "the refusal names the path")
    t.truthy(text:find("expected a value", 1, true), "with the indented reason")
    t.eq(Schema.Get(formatPath), formatRow.default, "and nothing was written")
end)

test("/pc set refuses a format the game cannot fill, and names why", function()
    -- red under: Slash minor 14, which echoed the unchanged value
    -- Since Slash minor 15 CliSet prints the write seam's refusal (INVALID, then the
    -- reason indented) instead of re-reading the store as though the write landed.
    -- The format row's `validate` is settings/Schema.lua's formatAccepted gate: four
    -- `%s` against a default that fills one is a conversion the game cannot fill.
    Schema.Set(formatPath, formatRow.default)
    local before = Schema.Get(formatPath)
    local text = joined("set " .. formatPath .. " %s %s %s %s")
    t.truthy(text:find("Invalid value for " .. formatPath, 1, true), "the refusal names the path")
    t.truthy(text:find("\n" .. PREFIX .. "  conversion signature", 1, true)
             or text:find("\n  conversion signature", 1, true),
        "and formatAccepted's reason follows on an indented line: " .. text)
    t.eq(Schema.Get(formatPath), before, "and the stored value is unchanged")
end)

test("/pc set on an unknown path reports it as not found", function()
    t.truthy(joined("set Nope.nope true"):find("Setting not found: Nope.nope", 1, true),
        "an unknown path is rejected before any write")
end)

test("/pc set keeps the whole remainder, spaces and all", function()
    -- Every format string in this addon contains spaces. Since Slash minor 10 the
    -- lib-level parser gives a string row the whole value; through minor 9 it took
    -- the first WORD, and the descriptor's `parse` hook worked around that. This pins
    -- that the whole remainder still arrives through the real verb.
    slash("set " .. formatPath .. " You receive loot: %s")
    t.eq(Schema.Get(formatPath), "You receive loot: %s", "the spaces survived")
end)

test("/pc set and /pc get round-trip a pipe through the || escape", function()
    -- get doubles pipes so color escapes read as text; set halves them back, so a
    -- value copied out of one and pasted into the other stores what it displayed.
    slash("set " .. formatPath .. " ||cffff0000Custom|| %s")
    t.eq(Schema.Get(formatPath), "|cffff0000Custom| %s", "the doubled pipes collapsed on the way in")
    t.truthy(joined("get " .. formatPath):find("||cffff0000Custom|| %s", 1, true),
        "and are re-doubled on the way out")
    slash("set " .. formatPath .. " " .. formatRow.default)
end)

test("/pc set keeps a multi-word value's interior spacing and unescapes ||, trimming only the edges", function()
    -- The library gives a string row the whole value, trimmed at both edges with the
    -- interior verbatim (Slash minor 10); the descriptor's `parse` adds the one thing
    -- the library does not, the `||` unescape. Through the real verb first: several
    -- words, doubled interior spaces and two escaped pipes.
    slash("set " .. formatPath .. " ||cff00ff00Big  Loot||r  for  you: %s")
    t.eq(Schema.Get(formatPath), "|cff00ff00Big  Loot|r  for  you: %s",
        "every word and every interior space survived, and the pipes collapsed")
    -- Then CliSet directly, the one caller the dispatcher's own input trim does not
    -- reach. The path split takes the leading run; the library trims the trailing one.
    NS.SlashCommands:CliSet(formatPath .. "   ||cffffffffpadded||r %s   ")
    t.eq(Schema.Get(formatPath), "|cffffffffpadded|r %s", "the edges were trimmed, the interior kept")
    Schema.Set(formatPath, formatRow.default)
end)

-- ---- list -----------------------------------------------------------

test("/pc list prints the green header and azure category groups", function()
    run(NS, "list", "")
    t.truthy(has(env, C.listHead .. "Available settings" .. C.reset),
        "/pc list prints the green Available settings header")
    t.truthy(has(env, C.azure .. "[General]" .. C.reset),
        "/pc list prints azure [category] group headers")
end)

test("/pc list emits every schema row exactly once", function()
    local out = slash("list")
    local expected = 1                                  -- the header
    for _, category in ipairs(Schema.CATEGORY_ORDER) do
        expected = expected + 1 + #Schema.RowsByCategory(category)  -- group + rows
    end
    t.eq(#out, expected, "header + one group header and row set per category")
end)

test("/pc list category lists the category names alphabetically", function()
    local out = slash("list category")
    t.truthy(out[1]:find(("Categories (%d)"):format(#Schema.CATEGORY_ORDER), 1, true),
        "the header counts the categories")
    local names = {}
    for i = 2, #out do names[#names + 1] = (out[i]:gsub("^.*%s", "")) end
    for i = 2, #names do
        t.truthy(names[i - 1] < names[i], "the listing is alphabetical")
    end
end)

test("/pc list formatstring lists every Category.GLOBALNAME pair", function()
    local out = slash("list formatstring")
    local total = 0
    for _, catData in pairs(NS.Defaults) do
        for _ in pairs(catData.strings) do total = total + 1 end
    end
    t.truthy(out[1]:find(("Format strings (%d)"):format(total), 1, true),
        "the header counts every registration")
    t.eq(#out, total + 1, "one line per registration under the header")
    t.truthy(out[2]:find("Currency.", 1, true),
        "the listing is sorted by category then global name")
end)

test("/pc list <Category> narrows to that category's rows", function()
    local out = slash("list Loot")
    t.eq(#out, 1 + #Schema.RowsByCategory("Loot"), "group header plus that category's rows")
    t.truthy(out[1]:find(C.azure .. "[Loot]" .. C.reset, 1, true), "the azure group header")
end)

test("/pc list resolves a category case-insensitively and by prefix", function()
    t.truthy(joined("list loot"):find("[Loot]", 1, true), "lower-case name resolves")
    t.truthy(joined("list Curr"):find("[Currency]", 1, true), "an unambiguous prefix resolves")
end)

test("/pc list on an unknown category lists the valid ones", function()
    local text = joined("list zzz")
    t.truthy(text:find("unknown category 'zzz'", 1, true), "the bad name is echoed back")
    t.truthy(text:find(table.concat(Schema.CATEGORY_ORDER, ", "), 1, true),
        "and every valid category is offered")
end)

-- ---- reset ----------------------------------------------------------

test("/pc reset takes a schema PATH and resets exactly that setting", function()
    -- Convergence #1 (slash-commands-§2): `reset` is path-scoped collection-wide.
    Schema.Set("Loot.enabled", false)
    Schema.Set(formatPath, "CUSTOM %s")
    local text = joined("reset Loot.enabled")
    t.eq(Schema.Get("Loot.enabled"), NS.Defaults.Loot.enabled, "the named row is back to default")
    t.eq(Schema.Get(formatPath), "CUSTOM %s", "and only that row — its neighbors are untouched")
    t.truthy(text:find("|cFFFFFF00Loot.enabled|r", 1, true), "the reset echoes the stored value")
    Schema.Set(formatPath, formatRow.default)
end)

test("/pc reset <Category> answers with the deprecation and both replacements", function()
    -- The old form still PARSES as something, so it must not be answered with
    -- "Setting not found: Loot" — that tells a user their category is gone rather
    -- than that the verb changed. Shipped with a message, not silently.
    Schema.Set("Loot.enabled", false)
    local text = joined("reset loot")
    t.eq(Schema.Get("Loot.enabled"), false, "the old form no longer resets anything")
    t.truthy(text:find("now takes a setting PATH, not a category", 1, true),
        "the change itself is named")
    t.truthy(text:find("/pc reset <path>", 1, true), "the per-setting replacement is offered")
    t.truthy(text:find("Defaults", 1, true), "so is the Categories page's button")
    t.truthy(text:find("To reset every category", 1, true),
        "which says it resets every category, not only the one named (options-ui-§13)")
    t.truthy(text:find("/pc resetall", 1, true), "and the global one")
    Schema.Set("Loot.enabled", NS.Defaults.Loot.enabled)
end)

test("/pc reset with no argument prints the library's usage line", function()
    t.truthy(joined("reset"):find("Usage: /pc reset <path>", 1, true),
        "usage names this addon's own slash and the path form")
end)

test("/pc reset on a name that is neither path nor category reports not found", function()
    Schema.Set("Loot.enabled", false)
    t.truthy(joined("reset zzz"):find("Setting not found: zzz", 1, true), "rejected by name")
    t.eq(Schema.Get("Loot.enabled"), false, "and nothing was reset")
    Schema.Set("Loot.enabled", NS.Defaults.Loot.enabled)
end)

test("/pc resetall clears every override and confirms", function()
    Schema.Set("General.enabled", false)
    Schema.Set(formatPath, "CUSTOM %s")
    local text = joined("resetall")
    t.nilv(addon.db.profile.enabled, "the master override is cleared")
    t.truthy(next(addon.db.profile.categories) == nil, "every category table is cleared")
    -- The reset is AceDB's ResetProfile: the ACTIVE profile only, which is what the panel's
    -- popup says too. The line names that scope rather than claiming "all settings" (PCS-21).
    t.truthy(text:find("profile reset to defaults", 1, true), "and the profile reset is confirmed")
    t.falsy(text:find("all settings reset", 1, true), "never the old all-settings wording")
end)

test("/pc resetall prints no confirmation when ResetAll did nothing (no db)", function()
    local db = addon.db
    addon.db = nil
    local ok, text = pcall(joined, "resetall")
    addon.db = db
    t.truthy(ok, tostring(text))
    t.falsy(text:find("reset to defaults", 1, true), "no reset happened, so none is claimed")
end)

-- ---- test -----------------------------------------------------------

test("/pc test writes to the debug console and leaves the chat frame alone", function()
    -- The report is a few hundred lines. It belongs in a window with a scrollbar and a copy
    -- button, not in the chat frame this addon exists to keep readable -- which is why the
    -- panel's Test button always sent it there. The verb does the same thing now.
    -- Re-pinned at AD-79-PC (LibKa0s#79): the report is D:Report's, so chat gets exactly one
    -- line, the pointer, where this case pinned none; the body still never reaches chat.
    -- red under: routing the verb back through NS.Print.
    local beforeChat = #env.DEFAULT_CHAT_FRAME.messages
    local lines = console("test category Loot")
    t.truthy(#lines > 0, "/pc test emits output to the console")
    t.eq(#env.DEFAULT_CHAT_FRAME.messages, beforeChat + 1,
        "and not one line of it reaches the chat frame, only the report's pointer")
    t.truthy(env.DEFAULT_CHAT_FRAME.messages[beforeChat + 1]:find(
        "test category Loot: %d+ lines written to the debug console"), "which names the report")
    local allTagged = true
    for _, line in ipairs(lines) do
        if not line:find("[Test]", 1, true) then allTagged = false end
    end
    t.truthy(allTagged, "every line carries the console's [Test] tag")
end)

test("/pc test and /pc test all preview the whole surface", function()
    local bare = #console("test")
    local all  = #console("test all")
    t.eq(bare, all, "the bare verb and `all` are the same report")
    t.truthy(bare > 10, "the full report covers the string surface")
end)

test("/pc test category resolves the name and narrows the report", function()
    local text = consoleJoined("test category loot")
    t.truthy(text:find("Category: Loot", 1, true), "the canonical category is previewed")
    t.falsy(text:find("Category: Money", 1, true), "other categories are excluded")
end)

test("/pc test formatstring upper-cases the name before matching", function()
    local text = consoleJoined("test formatstring loot_item_self")
    t.truthy(text:find("LOOT_ITEM_SELF", 1, true), "the lower-case name resolved")
    t.truthy(text:find("1 string shown", 1, true), "and exactly one string was previewed")
end)

test("/pc test surfaces usage for each malformed filter", function()
    t.truthy(joined("test nonsense"):find("usage: ", 1, true), "an unknown filter kind")
    t.truthy(joined("test category"):find("usage: ", 1, true), "category with no name")
    t.truthy(joined("test formatstring"):find("usage: ", 1, true), "formatstring with no name")
end)

test("/pc test rejects unknown filter values by name", function()
    t.truthy(joined("test category zzz"):find("unknown category 'zzz'", 1, true),
        "an unknown category is named")
    local text = joined("test formatstring NOPE_NOPE")
    t.truthy(text:find("unknown format string 'NOPE_NOPE'", 1, true),
        "an unknown format string is named")
    t.truthy(text:find("/pc list formatstring", 1, true), "with a pointer to the listing")
end)

-- General is a page, not a test category: it owns no strings, so offering it only promised a
-- preview of nothing ("(no matching strings)"). PC-R-11.
-- red under: building the Valid list from CATEGORY_ORDER whole, or previewing a matched General.
test("/pc test category refuses General as unknown and never offers it", function()
    for _, name in ipairs({ "General", "general" }) do
        local preview = consoleJoined("test category " .. name)
        t.truthy(joined("test category " .. name):find("unknown category '" .. name .. "'", 1, true),
            "'" .. name .. "' takes the unknown-category path")
        -- Test() always opens with this header, even when the filter matches no strings, so its
        -- absence (and that of the empty-result line) proves no preview ran at all.
        t.falsy(preview:find("sample of every format string", 1, true),
            "no preview is started for '" .. name .. "'")
        t.falsy(preview:find("(no matching strings)", 1, true),
            "and no empty preview is reported for '" .. name .. "'")
        t.falsy(preview:find("Category:", 1, true), "and nothing is previewed for '" .. name .. "'")
    end
    local valid = {
        usage   = joined("test category"),
        unknown = joined("test category zzz"),
    }
    for which, text in pairs(valid) do
        local list = text:match("Valid: (.*)$") or ""
        t.falsy(list:find("General", 1, true), which .. " line leaves General out of the Valid list")
        for _, cat in ipairs({ "Loot", "Currency", "Money", "Reputation",
                               "Experience", "Honor", "Tradeskill", "Misc" }) do
            t.truthy(list:find(cat, 1, true), which .. " line still offers " .. cat)
        end
    end
end)

-- ---- debug ----------------------------------------------------------

test("/pc debug rejects an argument that is neither on, off, nor a toggle", function()
    local text = joined("debug sideways")
    t.truthy(text:find("usage: ", 1, true), "usage is printed")
    t.truthy(text:find("/pc debug [on | off | diagnostics]", 1, true),
        "and it names the accepted arguments")
end)

test("every slash line carries the cyan [PC] tag", function()
    -- No module prints raw: one tagged seam for the whole surface.
    for _, input in ipairs({ "", "help", "version", "list category", "get General.enabled",
                             "reset zzz", "test nonsense", "debug sideways", "nonsense" }) do
        for _, line in ipairs(slash(input)) do
            t.truthy(line:sub(1, #PREFIX) == PREFIX,
                ("/pc %s emits only tagged lines"):format(input))
        end
    end
end)

-- ── the disabled gate (slash-commands-§2 and §7) ────────────────────────────
--
-- A disabled addon refuses a verb that DRIVES ITS FEATURES rather than acting on
-- it, on one tagged line naming `/pc enable`, and does nothing else. The verbs
-- that must keep answering are named by the rule and not by this addon: a player
-- has to be able to READ AND REPAIR SETTINGS and REACH THE PANEL while the addon
-- is off -- which is exactly when they are most likely to need to -- and `enable`
-- above all, or the pair is one-way.
--
-- EVERY CASE BELOW DRIVES THE REAL `/pc` ENTRY POINT, and each one checks BOTH
-- halves: that the verb said so, and that it did not act. A case that only reads
-- the chat line passes over a verb that printed the refusal and then ran anyway.
-- For `/pc test` the act is visible in the debug console's buffer, which is where
-- its report goes; for the live verbs it is visible in the store.
--
-- The line itself is the library's -- `lib.DISABLED_LINE_FORMAT`, built by
-- `cli:DisabledLine()` -- so `refused` below asks the addon's own dispatcher to
-- render it rather than quoting the words. The wording is the collection's and
-- moves when the collection's does; the one this addon used to print was a second
-- spelling of it, and a suite that hard-coded the words would be a third.

-- A throwaway instance, so the shared one at the head of this file is never left
-- disabled for the cases that follow it in the inventory.
local function offline()
    local i = ctx.loadAddon()
    i.NS.Helpers.OpenOptionsPanel = function() end
    i.addon:OnSlashCommand("disable")
    t.eq(i.addon:IsAddonEnabled(), false, "the instance starts disabled")
    return i
end

local function say(i, input)
    local from = #i.env.DEFAULT_CHAT_FRAME.messages
    i.addon:OnSlashCommand(input)
    local out = {}
    for n = from + 1, #i.env.DEFAULT_CHAT_FRAME.messages do
        out[#out + 1] = i.env.DEFAULT_CHAT_FRAME.messages[n]
    end
    return out
end

local function refused(i, lines)
    local expected = i.NS.SlashCommands:DisabledLine()
    for _, line in ipairs(lines) do
        if line:find(expected, 1, true) then return true end
    end
    return false
end

test("disabled: a feature verb refuses on ONE line naming /pc enable, and does not act", function()
    local i = offline()
    local D = i.NS.DebugLog
    local consoleFrom = #D.buffer

    local lines = say(i, "test")

    t.eq(#lines, 1, "one line, and only one -- no partial work, no second line")
    -- The collection's sentence, byte for byte, built by the library rather than
    -- quoted here: the refusal's wording is one string in one place (Slash 13).
    t.truthy(lines[1]:find(i.NS.SlashCommands:DisabledLine(), 1, true),
        "which says why: " .. tostring(lines[1]))
    t.truthy(lines[1]:find("/pc enable", 1, true), "and names the verb that turns it back on")
    t.truthy(lines[1]:sub(1, #PREFIX) == PREFIX, "tagged like every other line this addon prints")
    -- THE HALF A MESSAGE-ONLY CASE WOULD PASS OVER. `/pc test`'s act is writing
    -- its report to the debug console, so the console buffer is where "and did
    -- nothing" is actually visible: a verb that printed the refusal and then ran
    -- anyway is red here rather than green.
    t.eq(#D.buffer, consoleFrom, "and NOT one line of the report was written")
end)

test("disabled: only the feature verbs refuse -- every verb is driven to find out", function()
    -- The live set of slash-commands-§2, checked by RUNNING each verb while the
    -- addon is off and watching for the refusal, rather than by reading back the
    -- table it is declared in. `perf` is in the rule's set and not in this addon's
    -- COMMANDS (the recorded performance-§12 exemption), so the loop never reaches
    -- it; it is listed anyway, because the set is the standard's.
    --
    -- `help` IS ON THE LIVE SET AND STILL CARRIES THE LINE, which is not a
    -- contradiction: the index prints in full -- the player has to be able to SEE
    -- `enable` in it -- and the line sits under the header as a statement ABOUT the
    -- index, because some of the rows below it are feature verbs. So `help` is
    -- checked by what it PRINTED rather than by whether the sentence appeared.
    local LIVE = {
        help = true, config = true, version = true,
        enable = true, disable = true, debug = true, perf = true, diagnostics = true,
        get = true, set = true, list = true, reset = true, resetall = true,
        -- Not reserved: this addon's own verb, which it widens its liveVerbs with.
        profile = true,
    }
    local i = offline()
    local seen = 0
    for _, entry in ipairs(i.NS.COMMANDS) do
        local verb = entry[1]
        i.addon:OnSlashCommand("disable")
        t.eq(i.addon:IsAddonEnabled(), false, "off before /pc " .. verb)
        local lines = say(i, verb)
        local answered = refused(i, lines)
        if verb == "help" then
            t.truthy(#lines > #i.NS.COMMANDS,
                "/pc help prints the WHOLE index while disabled, header and every row")
        elseif LIVE[verb] then
            t.falsy(answered, "/pc " .. verb .. " must answer while the addon is disabled")
        else
            t.truthy(answered, "/pc " .. verb .. " drives the addon's features and must refuse")
            t.eq(#lines, 1, "/pc " .. verb .. " refuses on exactly one line and does nothing else")
        end
        seen = seen + 1
    end
    t.eq(seen, #i.NS.COMMANDS, "every verb in the table was driven")
end)

test("disabled: the schema CLI still reads and REPAIRS, and the panel still opens", function()
    -- Not refusing is not the same as working. These are the verbs the rule keeps
    -- live BECAUSE the player needs them most while the addon is off, so each one
    -- is checked for its effect and not for its silence.
    local i = offline()
    local opened = 0
    i.NS.Helpers.OpenOptionsPanel = function() opened = opened + 1 end

    t.truthy(table.concat(say(i, "get General.visibility"), "\n"):find("General.visibility", 1, true),
        "/pc get still reads a setting back")

    i.addon:OnSlashCommand("set General.visibility never")
    t.eq(i.NS.Schema.Get("General.visibility"), "never", "/pc set still WRITES while disabled")
    i.addon:OnSlashCommand("reset General.visibility")
    t.eq(i.NS.Schema.Get("General.visibility"), "always", "and /pc reset still repairs it")

    i.addon:OnSlashCommand("config")
    i.addon:OnSlashCommand("")
    t.eq(opened, 2, "/pc config and a bare /pc both still reach the panel")

    t.eq(i.addon:IsAddonEnabled(), false, "none of that turned the addon back on")
    i.addon:OnSlashCommand("enable")
    t.eq(i.addon:IsAddonEnabled(), true, "and /pc enable is never refused, or the pair is one-way")
end)

test("disabled: the gate LIFTS the moment the addon is enabled again", function()
    -- The gate reads the live switch at CALL time rather than closing over what it
    -- was when the table was built, which is the failure a wrapped handler invites.
    local i = offline()
    local D = i.NS.DebugLog
    local from = #D.buffer

    i.addon:OnSlashCommand("test")
    t.eq(#D.buffer, from, "refused, and wrote nothing, while off")

    i.addon:OnSlashCommand("enable")
    i.addon:OnSlashCommand("test")
    t.truthy(#D.buffer > from, "and the same verb writes its report once the addon is back on")
end)

test("disabled: the panel's Test button is NOT gated -- the refusal is the dispatcher's", function()
    -- The courtesy belongs to the slash surface. The Master-controls tab's Test
    -- button is not a verb: it sits on the page beside the switch that turned the
    -- addon off, so there is nothing to explain to whoever pressed it, and the
    -- report already says on its own second line that these formats are not
    -- reaching live chat.
    local i = offline()
    local D = i.NS.DebugLog
    local from = #D.buffer

    i.addon:TestToConsole()
    for _ = 1, 50 do if i.env.__fireTimers() == 0 then break end end   -- the stepped fill

    t.truthy(#D.buffer > from, "the button still writes its report")
    t.truthy(table.concat(D.buffer, "\n", from + 1):find("addon is currently disabled", 1, true),
        "and the report says the formats are not being applied to live chat")
end)
