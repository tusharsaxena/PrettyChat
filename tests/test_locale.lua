-- tests/test_locale.lua — locales/enUS.lua. `NS.L` is an identity table with an
-- English-key fallback, so a missing translation can never blank a string; the
-- seeded manifest is the authoritative list of the addon's translatable surface
-- (localization-§1). The drift cases below scan the real sources for `L["…"]`
-- call sites and check them against that manifest in both directions, so a
-- manifest entry left behind by a deleted call site, or a call site the
-- manifest never learned about, surfaces here instead of at a translator's desk.
--
-- Those cases cannot see a string that was never wrapped, and for four audits
-- this header claimed otherwise. The literal scan at the foot of the file is
-- the half that can: same TOC-derived source list, but it reports the prose
-- literals that are NOT subscripts of `L`, and every one of them has to be
-- recorded with a reason before it will go green (M4-21).

local function readFile(path)
    local fh = io.open(path, "r")
    if not fh then return nil end
    local body = fh:read("*a")
    fh:close()
    return body
end

local ctx = _G.PC_TEST
local t    = ctx.t
local test = ctx.test
local inst = ctx.loadAddon()
local NS   = inst.NS
local L    = NS.L

-- Sources that may reference L, DERIVED from the TOC rather than hand-listed. A
-- hand-maintained list goes stale silently in the direction that matters: a file
-- renamed or added is simply never scanned, and the drift cases below then report
-- green over a surface they never looked at. locales/ itself is excluded — its
-- `L[s] = s` loop is the seeding, not a call site. The `^GlobalStrings/` filter
-- is a guard rather than a live exclusion: the TOC stopped loading the generated
-- dump at PC-R-05, and if a runtime consumer ever brings it back it still
-- carries no user-facing prose and must not be scanned.
local L_CONSUMERS = {}
for _, rel in ipairs(ctx.loadAddon.tocFiles) do
    if not rel:find("^locales/") and not rel:find("^GlobalStrings/") then
        L_CONSUMERS[#L_CONSUMERS + 1] = rel
    end
end

-- Every `L["…"]` literal in the addon's own sources, mapped to the file
-- it was found in.
local callSites = {}
for _, rel in ipairs(L_CONSUMERS) do
    -- Hard assert rather than a tolerant skip: a source the scan cannot open is a
    -- surface it did not look at, and a drift check that goes quiet when it cannot
    -- look is worse than no check. (test_harness.lua pins existence separately.)
    local body = assert(readFile(ctx.root .. "/" .. rel), rel .. " is unreadable")
    for key in body:gmatch('L%[%s*"(.-)"%s*%]') do
        callSites[key] = callSites[key] or rel
    end
end

test("NS.L is published as a table", function()
    t.truthy(L, "NS.L exists")
    t.eq(type(L), "table", "NS.L is a table")
end)

test("an unknown key falls back to itself verbatim", function()
    -- The fallback is what guarantees an unwrapped string still renders.
    t.eq(L["a string nobody translated"], "a string nobody translated",
        "unknown key returns the key")
    t.eq(L["%d items"], "%d items", "the fallback preserves format conversions")
end)

test("every seeded manifest entry is an identity mapping", function()
    local n = 0
    for k, v in pairs(L) do
        n = n + 1
        t.eq(v, k, ("manifest entry %q maps to itself"):format(k))
    end
    t.truthy(n > 0, "the manifest seeded entries")
end)

test("the scan found the L call sites it is meant to guard", function()
    -- A guard on the guard: if the scan silently matched nothing, the two
    -- drift cases below would pass vacuously.
    local n = 0
    for _ in pairs(callSites) do n = n + 1 end
    t.truthy(n > 20, "the source scan found the localized string surface")
end)

test("every localized call site is in the enUS manifest", function()
    for key, file in pairs(callSites) do
        t.truthy(rawget(L, key) ~= nil,
            ("%s: L[%q] is missing from the enUS manifest"):format(file, key))
    end
end)

test("the manifest carries no entry that nothing references", function()
    for key in pairs(L) do
        t.truthy(callSites[key] ~= nil,
            ("manifest entry %q is still referenced by a call site"):format(key))
    end
end)

test("every slash-command description is localized", function()
    -- The COMMANDS table is the single source for /pc help AND the parent
    -- panel's command list, so its descriptions must be translatable.
    for _, entry in ipairs(NS.COMMANDS) do
        t.truthy(rawget(L, entry[2]) ~= nil,
            ("description for /pc %s is in the manifest"):format(entry[1]))
    end
end)

test("no locale string tells a player /pc test prints to chat", function()
    -- `/pc test` writes its report to the DEBUG CONSOLE (settings/Slash.lua's
    -- runTest routes every arm through PrettyChat:TestToConsole). The Test
    -- button's tooltip went on sending the reader to chat for a week after
    -- that move (PRETTYCHAT-R-04). The guard is conditional on the
    -- routing, read from the source: if runTest is ever pointed back at chat,
    -- this case stops constraining the wording rather than lying about it.
    -- "chat" alone is not the tell -- the help row's "sample chat lines" names
    -- the SUBJECT of the report -- so only chat as a DESTINATION is refused.
    local src = assert(readFile(ctx.root .. "/settings/Slash.lua"), "settings/Slash.lua is unreadable")
    local body = src:match("\nfunction runTest%(rest%)(.-)\nend%s")
    t.truthy(body, "runTest is found in settings/Slash.lua")
    if not (body and body:find("TestToConsole", 1, true)) then return end
    local destinations = { "to chat", "in chat", "into chat", "to the chat", "in the chat", "into the chat" }
    for key in pairs(L) do
        if key:find("/pc test", 1, true) then
            local lower = key:lower()
            for _, phrase in ipairs(destinations) do
                t.falsy(lower:find(phrase, 1, true),
                    ("manifest entry %q says /pc test writes %s"):format(key, phrase))
            end
        end
    end
end)

-- ---------------------------------------------------------------------
-- The other direction: literals that never reached `L` at all.
--
-- Everything above scans for `L["…"]`, which can only ever find strings that
-- are ALREADY wrapped — a coverage case that measures its own subject is
-- `testing-§12`'s failure mode, and it is why `settings/Slash.lua`'s usage
-- lines sat in English through four audits without one case going red.
--
-- What follows scans the SAME TOC-derived source list for string literals that
-- read as prose and are NOT wrapped, and requires each one to be recorded below
-- with a reason. A new bare sentence in a settings file is therefore red on the
-- next run, which is the whole point of the pass.
-- ---------------------------------------------------------------------

-- `defaults/Defaults.lua` is the addon's DATA table — 94 rows of Blizzard global
-- name, English display label and replacement format string — and the format
-- strings are content the player edits, not prose the addon speaks. Scanning it
-- would report every color-escaped default as an unrouted sentence. It is
-- excluded by name and with a reason rather than by a silent omission, and the
-- shape case below pins that its literals really are only those two fields, so
-- the exclusion cannot quietly widen into a place a sentence could hide.
local DATA_SOURCES = {
    ["defaults/Defaults.lua"] = "the row/label/default data table (see the shape case below)",
}

-- Lua's own lexer, reduced to the one question asked here: where does each
-- string literal start, and what is immediately in front of it. A `gmatch` for
-- `"…"` cannot be used instead, because this repository's comments are prose and
-- quote strings freely — `body:gmatch('"(.-)"')` reports a paragraph about a
-- string as a string. Long-bracket literals are not handled because the addon
-- has none; if one ever appears it is simply not scanned, which the residue
-- register would not hide, so the failure direction is a missed report and never
-- a false one.
local function scanLiterals(src)
    local out, i, n, line, lineStart = {}, 1, #src, 1, 1
    while i <= n do
        local c = src:sub(i, i)
        if c == "\n" then
            line, i = line + 1, i + 1
            lineStart = i
        elseif c == "-" and src:sub(i + 1, i + 1) == "-" then
            -- To end of line. `--[[` block comments are absent from this addon
            -- and would be swallowed to the newline, which again only loses a
            -- report rather than inventing one.
            i = src:find("\n", i, true) or (n + 1)
        elseif c == '"' or c == "'" then
            local q, j = c, i + 1
            while j <= n do
                local d = src:sub(j, j)
                if d == "\\" then j = j + 2
                elseif d == q or d == "\n" then break
                else j = j + 1 end
            end
            out[#out + 1] = {
                text = src:sub(i + 1, j - 1),
                line = line,
                -- Wrapped means the literal IS the subscript: `L["…"]`, which is
                -- how every routed string in this addon is written.
                wrapped = src:sub(math.max(1, i - 8), i - 1):match("L%s*%[%s*$") ~= nil,
                -- `NS.Debug(tag, fmt, …)` is the debug console's sink, not chat:
                -- its format strings are developer diagnostics that the standard's debug-logging section
                -- governs and no translator should ever see. Every such call in
                -- this addon opens on the line its format string sits on, which
                -- is what makes the same-line test sufficient.
                --
                -- The diagnostics report's writer (`out:add`, `out:list`, ...) is the same
                -- kind of sink: its lines land in the same console, are English diagnostic
                -- text by rule (debug-logging-§14), and are read by whoever receives the bug
                -- report. modules/Diagnostics.lua opens every such call on the line its
                -- literals sit on, for the same reason.
                --
                -- The console's change gates and at-enable queue (`D.DebugOnce`,
                -- `D.DebugChanged`, `D.DebugAtEnable`, DebugLogGates 1) are the same sink
                -- behind a gate, formatted as NS.Debug is, so `.Debug<Word>(` counts too.
                debugArg = src:sub(lineStart, i - 1):find("NS.Debug(", 1, true) ~= nil
                    or src:sub(lineStart, i - 1):find("%.Debug%u%a*%(") ~= nil
                    or src:sub(lineStart, i - 1):find("out:%a+%(") ~= nil,
                statement = src:sub(lineStart, i - 1),
            }
            i = j + 1
        else
            i = i + 1
        end
    end
    return out
end

-- Prose, as distinct from an identifier, a pattern, an event name or a path: at
-- least one three-letter run, and two alphabetic words with a space between
-- them. A leading `/` exempts a slash-command SYNTAX literal (`/pc test category
-- <name>`) — the player types those verbatim in every language.
--
-- The floor is honest about what it cannot see: a single-word label ("Reset",
-- "Category: ") reads the same as a table key or an event token to any
-- mechanical test, so this gate does not claim to catch one. The printed
-- labels of settings/Slash.lua and modules/Override.lua are fenced by the
-- stricter print-statement case at the foot of this file (PCS-18); the rest
-- are named in docs/ARCHITECTURE.md's `localization-§1` row.
local function isProse(s)
    if s:match("^%s*/") then return false end
    return s:find("%a%a%a") ~= nil and s:find("%a+%s+%a+") ~= nil
end

-- Known residue: user-facing text this addon does NOT route, each entry with the
-- reason it is not routed. This is a register, not a mute button — the second
-- case below fails when an entry stops matching the tree, so a line that gets
-- wrapped, reworded or deleted takes its entry with it.
--
-- Two reasons recur, and both come out of PC-R-06, which removed the concatenated
-- fragments that had pinned English word order and left a translator nothing to
-- reorder:
--   * SPLIT COLOR — the sentence's parts carry different mandated colors
--     (slash-commands-§4/§5), so one key would have to carry `|c…|r` escapes
--     inside translatable text, and keying the halves separately re-creates
--     exactly the fragments PC-R-06 removed.
--   * SHARED STEM — core/CoreSetup.lua:35-36 makes the degraded-install sentence
--     one stem plus a per-site tail, so a degraded install says the same thing
--     about WHY at five sites. Five whole-sentence keys would be five copies of
--     the stem and would end that.
local RESIDUE = {
    -- Not prose the addon speaks.
    {"settings/Panel.lua", "PrettyChat sample",
     "the quiet sample's LibKa0s-Stepper-1.0 name: an identifier in the stepper's own [TIMING] "
     .. "debug line, never chat (PL-R-PrettyChat STEP)"},
    {"core/Database.lua", "Ka0s Friz Quadrata TT",
     "a font FACE name: the LibSharedMedia key LibKa0s v1.85.0 deleted, which the v3 migration retires (R3-FRIZ)"},
    {"core/Database.lua", "Ka0s Ubuntu",
     "a font FACE name: the v3 migration's successor key for the deleted Ka0s Friz Quadrata TT (R3-FRIZ)"},
    {"core/Constants.lua", "JetBrains Mono",
     "a font FACE name — an identifier LibSharedMedia and the console descriptor match on"},
    {"core/Constants.lua", "Ka0s Pretty Chat",
     "the addon's brand name, NS.BRAND_NAME, typed once (PCS-19) and handed to LibKa0s "
     .. "descriptors: the panel's `parentTitle`, the launcher's and the skin owner's "
     .. "`label`, and `brandName` for LibKa0s-Slash-1.0 (the subject of slash-commands-§7's "
     .. "one refusal line) and LibKa0s-DebugLog-1.0 (both diagnostics report markers, "
     .. "debug-logging-§14). launcher-§1 forbids escape sequences in it, which is what makes "
     .. "it safe to drop into a colored line; the sentence around it is the COLLECTION'S "
     .. "`lib.DISABLED_LINE_FORMAT` and reaches no locale table"},
    {"settings/Slash.lua", "%s is disabled \\226\\128\\148 enable it with |cFFFFFF00%s|r",
     "the degraded Slash stub's verbatim copy of LibKa0s-Slash-1.0's "
     .. "`lib.DISABLED_LINE_FORMAT`, the ONE library string slash-commands-§1 lets a "
     .. "degradation stub carry. It is the COLLECTION'S sentence, not this addon's: "
     .. "routing it through L would let a translation make the degraded line differ "
     .. "from the live one, which is the drift the copy exists to prevent. "
     .. "tests/test_surface_parity.lua pins it byte for byte against the library"},
    {"core/DebugLogSetup.lua", "%s is unavailable: the LibKa0s library did not load.",
     "the degraded DebugLog stub's RunDiagnostics line, the COLLECTION'S placeholder "
     .. "sentence that the LibKa0s DebugLog version-14.1 document prescribes for every "
     .. "library-absent stub (debug-logging-§14). Like DISABLED_LINE_FORMAT above it is "
     .. "the collection's wording, so every Ka0s addon answers a report it cannot write "
     .. "in one sentence; routing it through L would let this one drift"},
    {"core/SkinSetup.lua", "%s is unavailable: the LibKa0s library did not load.",
     "NS.RunSkinVerb's library-absent line for `/pc skin` (LibKa0s v1.82.0's reserved verb), "
     .. "the same collection placeholder sentence as the DebugLog stub's above, so every Ka0s "
     .. "addon answers a verb it cannot run without the library in one sentence"},
    {"core/DebugLogSetup.lua", "Pretty Chat",
     "the same brand name, handed to LibKa0s-DebugLog-1.0 as its window title"},
    {"core/SkinSetup.lua", "Ka0s Default",
     "the name of LibKa0s-Skin-1.0's first skin, a proper name the library registers and "
     .. "draws itself; this copy is only the degraded skin row's one value, read when the "
     .. "library is absent and no Skin tab is drawn"},
    {"core/DebugLogSetup.lua", "Debug console",
     "a descriptor field crossing to LibKa0s. NS.L must never be handed to a library "
     .. "descriptor as its `L` (LibKa0s README.md, 'The L trap'); a translator restores these "
     .. "by passing a PLAIN table of just these keys, which locales/enUS.lua records"},

    -- Developer diagnostics that happen to print to chat.
    {"core/Database.lua", "schema migration ",
     "names a migration step number and a Lua error; actionable only by a developer "
     .. "reading a bug report"},
    {"settings/Schema.lua", "schema: unresolved path (no backing default): ",
     "the same: it names a schema path, and reaching it at all is a defect"},
    {"settings/Schema.lua", "schema: %s is registered under more than one category (%s)",
     "the same: it names a Blizzard global registered twice in defaults/Defaults.lua "
     .. "(PRETTYCHAT-R-02), and reaching it at all is a defect"},
    {"settings/SchemaStub.lua", "PrettyChat: no setting ",
     "the schema runtime stub's refusal, returned as Set's second value on a load with "
     .. "no LibKa0s. No surface in this addon prints it: both descriptors discard what "
     .. "`set` returns, and no host call site reads past the first value"},
    {"settings/SchemaStub.lua", "PrettyChat: invalid value for ", "the same, for a `validate` refusal"},
    {"settings/SchemaStub.lua", "PrettyChat: nowhere to store ", "the same, for a stored row with no root"},
    {"settings/Schema.lua", "conversion signature",
     "the format row's `validate` reason, returned as Set's third value (`why`). Nothing "
     .. "prints it: the player-facing refusal is the routed `Not saved` line beside it"},
    {"settings/Schema.lua", "blank format",
     "the same `why`, for the blank-format rule (PC-R-02); the player-facing refusal is "
     .. "the routed `Not saved — %s: a format can't be blank` line beside it"},
    {"settings/Schema.lua", "unrenderable format",
     "the same `why`, for the render check (PCS-2); the player-facing refusal is "
     .. "the routed `Not saved — %s: a lone %% is not a conversion` line beside it"},
    {"core/DebugLogSetup.lua", "%s v%s, schema v%s, profile '%s'",
     "the debug console's session header, which is copied INTO bug reports and is "
     .. "read by whoever receives them"},
    {"core/DebugLogSetup.lua", ", rejected events: ",
     "the same session header's tail naming event names the client refused, read by "
     .. "whoever receives the bug report; the event names themselves are API identifiers"},
    {"core/DebugLogSetup.lua", ", stood down: ",
     "the same session header's tail naming the Lifecycle holds (debug-logging-§8's "
     .. "stand-down edge, which lands while the flag is off); the holds are library keys"},
    {"core/SkinSetup.lua", "picker held: in combat",
     "a debug-console line written through whichever of the console's two sinks applies "
     .. "(NS.Debug, or its at-enable queue at login), so the scan sees no NS.Debug( on the line"},
    {"core/SkinSetup.lua", "picker queued behind another addon's",
     "the same debug-console line's other outcome"},
    {"modules/Override.lua", " messages off",
     "a piece of the reason on the [Apply] debug-console line, put together before NS.DebugLog.DebugChanged writes it"},
    {"modules/Override.lua", " message off",
     "the same piece for one message"},
    {"modules/Override.lua", "stood down",
     "the same line's reason while the addon is turned off"},
    {"modules/Diagnostics.lua", " holds nothing",
     "the diagnostics report is English like every trace line (docs/debug.md): one overwritten message and what it holds"},
    {"modules/Diagnostics.lua", " holds Blizzard's text",
     "the same report line's second form"},
    {"modules/Diagnostics.lua", " holds \"",
     "the same report line's third form"},
    {"modules/Diagnostics.lua", "not counted",
     "the same report's pending reset, when logging was off as it started"},
    {"core/SkinSetup.lua", "picker asked for again: combat ended",
     "the same debug-console line's end of a hold"},
    {"core/SkinSetup.lua", "picker shown (%s)",
     "the same debug-console line's third outcome"},
    {"core/SkinSetup.lua", "first run",
     "an argument of the same debug-console line, `picker shown (first run)`"},
    {"core/SkinSetup.lua", "one-time skin notice",
     "the same argument's other value, for a profile that has already seen the picker"},
    {"core/DebugLogSetup.lua", ", chat addons: ",
     "the same session header's dependency tail (debug-logging-§8); the names that follow "
     .. "are addon folder names"},
    {"core/Util.lua", " (stopped by an error)",
     "debug-console text like every NS.Debug argument, held in one constant so the "
     .. "four bulk-act lines that append it agree; the console translates nothing"},

    -- SHARED STEM — the degraded-install sentence.
    {"core/CoreSetup.lua", "The LibKa0s library is missing from this installation of Ka0s Pretty Chat ",
     "SHARED STEM: the one sentence five seams append their own tail to"},
    {"core/CoreSetup.lua", "(expected in libs/LibKa0s)",
     "SHARED STEM: the stem's second half, naming the path a user has to go and look at"},
    {"core/CoreSetup.lua", "; running on reduced built-in fallbacks.", "SHARED STEM: CoreSetup's tail"},
    {"core/DebugLogSetup.lua", ", so the debug console window is unavailable.",
     "SHARED STEM: the console's tail"},
    {"settings/OptionsSetup.lua", ", so the settings panel is unavailable.",
     "SHARED STEM: the panel's tail"},
    {"settings/Slash.lua", ", so the settings CLI is unavailable.", "SHARED STEM: the CLI's tail"},
    {"settings/SchemaStub.lua", ", so the schema was not checked.",
     "SHARED STEM: the schema runtime stub's Validate tail (LibKa0s-Schema-1.0 absent)"},

    -- SPLIT COLOR — the degraded `/pc debug on|off` acknowledgment.
    {"core/DebugLogSetup.lua", "debug logging ",
     "SPLIT COLOR: the state word is green ON or red OFF, concatenated at the call site; "
     .. "one key would have to carry the escapes and an English on/off pair"},

    -- The `/pc reset <category>` notice and the `usage:` lines were SPLIT COLOR
    -- residue until PCS-18 routed each clause between the gold commands through L,
    -- as `unknown category '%s'. Valid: ` already was. What stays is the button's
    -- name, which is the library's own label.
    {"settings/Slash.lua", "Defaults",
     "the Categories page's header button, named in gold in the reset notice; its label is "
     .. "LibKa0s-Options-1.0's (it left this manifest at the adoption), so a key here could "
     .. "only drift from the button it names"},

    -- The `/pc test` report.
    {"modules/Override.lua", "(empty format)",
     "the reason half of the gray `(error: %s)` line, whose wrapper is itself unrouted; "
     .. "keying one half of a two-part diagnostic is the fragment-keying PC-R-06 removed"},
}

-- Every unwrapped prose literal in the sources, keyed file -> text -> line.
local unrouted, unroutedCount, scannedLiterals = {}, 0, 0
for _, rel in ipairs(L_CONSUMERS) do
    if not DATA_SOURCES[rel] then
        local body = assert(readFile(ctx.root .. "/" .. rel), rel .. " is unreadable")
        for _, lit in ipairs(scanLiterals(body)) do
            scannedLiterals = scannedLiterals + 1
            if not lit.wrapped and not lit.debugArg and isProse(lit.text) then
                unrouted[rel] = unrouted[rel] or {}
                if not unrouted[rel][lit.text] then
                    unrouted[rel][lit.text] = lit.line
                    unroutedCount = unroutedCount + 1
                end
            end
        end
    end
end

-- The register, in the same shape, so both directions are a lookup.
local recorded = {}
for _, entry in ipairs(RESIDUE) do
    recorded[entry[1]] = recorded[entry[1]] or {}
    recorded[entry[1]][entry[2]] = entry[3]
end

test("the literal scan sees the sources it is meant to guard", function()
    -- The guard on THIS guard. A lexer that silently matched nothing would make
    -- the routing case below pass over an addon full of bare English.
    t.truthy(scannedLiterals > 200,
        ("the scan read %d string literals across %d sources"):format(scannedLiterals, #L_CONSUMERS))
    t.truthy(unroutedCount > 0, "and it still reports the known residue rather than an empty set")
end)

test("every user-facing literal is routed through L or recorded as residue", function()
    for rel, texts in pairs(unrouted) do
        for text, line in pairs(texts) do
            t.truthy(recorded[rel] and recorded[rel][text] ~= nil,
                ("%s:%d: %q is user-facing text that neither goes through L nor is recorded "
                 .. "as residue in tests/test_locale.lua"):format(rel, line, text))
        end
    end
end)

test("every recorded residue literal is still unrouted in the file that names it", function()
    -- The direction that keeps the register from becoming a mute button: an entry
    -- whose literal was wrapped, reworded or deleted goes red here instead of
    -- sitting on as a license for a string that no longer exists.
    for _, entry in ipairs(RESIDUE) do
        local rel, text = entry[1], entry[2]
        local body = assert(readFile(ctx.root .. "/" .. rel), rel .. " is unreadable")
        local found = false
        for _, lit in ipairs(scanLiterals(body)) do
            if lit.text == text and not lit.wrapped then found = true break end
        end
        t.truthy(found,
            ("%s no longer holds the unrouted literal %q — drop its residue entry"):format(rel, text))
    end
end)

test("the excluded data table holds only row labels and default format strings", function()
    -- DATA_SOURCES buys one file an exemption; this is the fence around it. Every
    -- prose literal in Defaults.lua must be the value of a `label` or a `default`
    -- field, so a sentence cannot be added to the one file the gate does not read.
    for rel in pairs(DATA_SOURCES) do
        local body = assert(readFile(ctx.root .. "/" .. rel), rel .. " is unreadable")
        for _, lit in ipairs(scanLiterals(body)) do
            if isProse(lit.text) and not lit.wrapped then
                t.truthy(lit.statement:match("[%s{,]label%s*=%s*$")
                      or lit.statement:match("[%s{,]default%s*=%s*$"),
                    ("%s:%d: %q is not a label or a default — the data exemption does not cover it")
                        :format(rel, lit.line, lit.text))
            end
        end
    end
end)

-- PCS-18: the prose floor above cannot see a one-word label ("Name: ") or a short
-- clause between two colored commands ("usage: "), so the two files that print
-- the `/pc test` report and the slash usage lines get a stricter fence. Every
-- literal with two adjacent letters inside an `NS.Print(` or `emit(` statement
-- (its first line and any `..` continuation lines) must be an `L[...]` key, slash
-- syntax the player types verbatim, or a recorded residue entry.
local PRINT_FENCED = { "settings/Slash.lua", "modules/Override.lua" }

local function printStatementLines(body)
    local lines, inStmt, n = {}, false, 0
    for line in (body .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        if line:find("NS.Print(", 1, true) or line:find("emit(", 1, true) then
            inStmt = true
        elseif not line:match("^%s*%.%.") then
            inStmt = false
        end
        if inStmt then lines[n] = true end
    end
    return lines
end

test("every printed literal in the report and slash files is an L key, syntax or residue", function()
    local seen, bad = 0, {}
    for _, rel in ipairs(PRINT_FENCED) do
        local body = assert(readFile(ctx.root .. "/" .. rel), rel .. " is unreadable")
        local printLines = printStatementLines(body)
        for _, lit in ipairs(scanLiterals(body)) do
            if printLines[lit.line] and not lit.debugArg then
                seen = seen + 1
                -- An UPPER_SNAKE literal is a key into a library's own string table
                -- (`Sl:Text("LIST_GROUP")`), not words.
                local isWords = lit.text:find("%a%a") ~= nil and not lit.text:match("^%s*/")
                    and not lit.text:match("^[%u_]+$")
                if isWords and not lit.wrapped and not (recorded[rel] and recorded[rel][lit.text]) then
                    bad[#bad + 1] = ("%s:%d: %q"):format(rel, lit.line, lit.text)
                end
            end
        end
    end
    t.truthy(seen > 20, ("the fence read %d printed literals; a blind scan must not pass"):format(seen))
    t.truthy(#bad == 0, "printed to the player but neither an L key nor recorded residue:\n  "
        .. table.concat(bad, "\n  "))
end)

-- PCS-19: the brand is typed once. `NS.BRAND_NAME` (core/Constants.lua, which loads
-- before every file that hands the brand to a LibKa0s descriptor) is the one
-- literal; the launcher's label, the skin owner's label, the console's and the
-- slash library's brandName and the panel's parentTitle all read it. And no
-- shipped file hands a library a hand-typed folder name: `addonName` is the
-- file's first vararg (core/EnvSetup.lua, "Why the library has to be told our name").
test("the brand name is one literal in shipped source, and no addonName is hand-typed", function()
    local hits, typedNames = {}, {}
    for _, rel in ipairs(L_CONSUMERS) do
        local body = assert(readFile(ctx.root .. "/" .. rel), rel .. " is unreadable")
        for _, lit in ipairs(scanLiterals(body)) do
            if lit.text == "Ka0s Pretty Chat" then hits[#hits + 1] = ("%s:%d"):format(rel, lit.line) end
            if lit.text == "PrettyChat" and lit.statement:match("addonName%s*=%s*$") then
                typedNames[#typedNames + 1] = ("%s:%d"):format(rel, lit.line)
            end
        end
    end
    t.eq(#hits, 1, "one brand literal, not " .. #hits .. ": " .. table.concat(hits, ", "))
    t.truthy(hits[1] and hits[1]:find("^core/Constants%.lua:"), "and it is core/Constants.lua's")
    t.eq(NS.BRAND_NAME, "Ka0s Pretty Chat", "published as NS.BRAND_NAME")
    t.eq(#typedNames, 0, "a hand-typed addonName: " .. table.concat(typedNames, ", "))
end)
