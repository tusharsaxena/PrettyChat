-- tests/test_render.lua — NS.RenderSample: positional args, %% escapes,
-- and string.format error surfacing.

local ctx = _G.PC_TEST
local t = ctx.t
local test = ctx.test
local inst = ctx.loadAddon()
local render = inst.NS.RenderSample

test("renders basic %s + %d and collapses %% escapes", function()
    t.eq(render("%s got %d"), "|cff1eff00Sample|r got 42", "basic %s + %d")
    t.eq(render("100%% done"), "100% done", "%% escape collapses")
end)

test("positional %n$s formats degrade gracefully under stock Lua", function()
    -- Positional specifiers (%n$s) are a WoW Lua extension; stock Lua 5.1
    -- (this harness) can't render them, but RenderSample must degrade
    -- gracefully (nil + error) rather than throw. In-game these render;
    -- docs/smoke-tests.md LOC-3 is the in-client check.
    local ok = pcall(render, "%2$s then %1$s")
    t.truthy(ok, "positional format never throws (graceful under stock Lua)")
end)

test("empty or nil format returns nil", function()
    t.nilv(render(""), "empty format returns nil")
    t.nilv(render(nil), "nil format returns nil")
end)

test("malformed conversion surfaces as nil + error string", function()
    local r3, e3 = render("%y")
    t.nilv(r3, "bad conversion returns nil")
    t.truthy(e3, "bad conversion yields an error message")
end)

test("each conversion class gets a correctly typed sample argument", function()
    -- sampleArg types the placeholder per conversion: strings, integers,
    -- floats and characters each have to satisfy string.format.
    t.eq(render("%s"), "|cff1eff00Sample|r", "%s takes a word")
    t.eq(render("%d"), "42",     "%d takes an integer")
    t.eq(render("%i"), "42",     "%i takes an integer")
    t.eq(render("%u"), "42",     "%u takes an integer")
    t.eq(render("%x"), "2a",     "%x takes an integer, rendered hex")
    t.eq(render("%o"), "52",     "%o takes an integer, rendered octal")
    t.eq(render("%c"), "A",      "%c takes a character code")
    t.truthy(render("%f"):find("^1%.5"), "%f takes a float")
    t.eq(render("%g"), "1.5",    "%g takes a float")
    t.truthy(render("%e"):find("^1%.5"), "%e takes a float")
end)

test("upper-case conversions are typed from their lower-case form", function()
    t.eq(render("%X"), "2A", "%X is an integer conversion too")
    t.truthy(render("%E"):find("^1%.5"), "%E is a float conversion too")
end)

test("flags, width and precision are parsed, not mistaken for arguments", function()
    t.eq(render("%05d"),   "00042",  "zero-padded width")
    t.eq(render("%-6s|"),  "|cff1eff00Sample|r|", "a width narrower than the wrapped placeholder pads nothing")
    t.eq(render("%.2f"),   "1.50",   "precision")
    t.eq(render("%+d"),    "+42",    "sign flag")
end)

test("multiple conversions are filled in order", function()
    t.eq(render("%s got %d for %s"), "|cff1eff00Sample|r got 42 for |cff1eff00Sample|r",
        "each conversion gets its own argument, left to right")
end)

test("a %s brings its own color and reset, as a live link does (TS-1)", function()
    -- red under: the bare-word placeholder, which renders `|cffff0000+ Sample after` and so
    -- previews the player's color running on past the slot, where a live item or currency link
    -- closes its own color with `|r` and what follows takes whatever the client does after it.
    t.eq(render("|cffff0000+ %s after"), "|cffff0000+ |cff1eff00Sample|r after",
        "the slot is wrapped in its own color escape and closed by its own reset")
end)

test("a format with no conversions renders as itself", function()
    t.eq(render("no conversions here"), "no conversions here", "literal text passes through")
    t.eq(render("100%% sure"), "100% sure", "an escape-only format still collapses")
end)

test("%% is not mistaken for a conversion next to a real one", function()
    t.eq(render("%d%% of %s"), "42% of |cff1eff00Sample|r",
        "the escape is stripped before the conversions are counted")
end)

test("a non-string format is rejected like an empty one", function()
    local r, e = render(42)
    t.nilv(r, "a number is not a format string")
    t.eq(e, "(empty format)", "and reports the same reason as an empty one")
    local r2 = render({})
    t.nilv(r2, "a table is not a format string either")
end)

test("a real Blizzard-style default renders without error", function()
    local rows = inst.NS.Schema.RowsByCategory("Loot")
    local fmt
    for _, row in ipairs(rows) do
        if row.kind == "string_format" then fmt = row.default break end
    end
    t.truthy(fmt, "found a Loot format default")
    t.truthy(render(fmt), "real default renders")
end)

-- ---- plain-text slots (TS-1 of 2026-12-14) ------------------------------------
--
-- A skill or zone name reaches its slot as plain text, so it draws in whatever color the
-- format sets before it. The Preview has to show that, or a recolored skill name previews green.

test("a plain-text slot previews in the format's own color (TS-1 of 2026-12-14)", function()
    -- red under: the builder ignoring the global name, which renders today's
    -- `|cfff6b26b|cff1eff00Sample|r` and previews the skill name in link green.
    local fmt = inst.NS.Defaults.Tradeskill.strings.SKILL_RANK_UP.default
    local rendered = render(fmt, "SKILL_RANK_UP")
    t.truthy(rendered:find("|cfff6b26bSample|cffffffff", 1, true),
        "the skill name takes the default's orange: " .. tostring(rendered))
    t.falsy(rendered:find("|cff1eff00", 1, true), "and no link green anywhere")
end)

test("a link slot and a nameless render keep the link placeholder", function()
    local recipe = inst.NS.Defaults.Tradeskill.strings.ERR_LEARN_RECIPE_S.default
    t.truthy(render(recipe, "ERR_LEARN_RECIPE_S"):find("|cff1eff00Sample|r", 1, true),
        "a recipe arrives as a link, so it previews in link green")
    local skill = inst.NS.Defaults.Tradeskill.strings.SKILL_RANK_UP.default
    t.truthy(render(skill):find("|cff1eff00Sample|r", 1, true),
        "with no name (the write gate, the diagnostics count) nothing changes")
end)

test("every plain-slot hint names a shipped string and one of its %s slots", function()
    -- red under: a renamed key or a reworded default the hint table was not updated for.
    local NS = inst.NS
    local plain = NS.PLAIN_SLOTS
    t.truthy(plain, "the hint table is published")
    local n = 0
    for globalName, slots in pairs(plain) do
        n = n + 1
        local default
        for _, cat in pairs(NS.Defaults) do
            local e = type(cat) == "table" and cat.strings and cat.strings[globalName]
            if e then default = e.default end
        end
        t.truthy(default, globalName .. " is a shipped string")
        local seq = NS.ConversionSequence(default or "")
        for _, i in ipairs(slots) do
            -- A slot past the default's last conversion is one the default drops and Blizzard's
            -- original still shows; tests/test_defaults.lua reads those against the original.
            if i <= seq.n then t.eq(seq[i], "string", globalName .. " slot " .. i .. " is a %s") end
        end
    end
    t.truthy(n > 4, "the skill and zone names, and the names and sums of 2026-12-30: " .. n)
end)
