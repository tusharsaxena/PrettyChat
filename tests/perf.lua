-- tests/perf.lua -- offline frame-budget scenarios (performance-§13, LibKa0s#149).
-- Run from the repo root:  lua tests/perf.lua   (KA0S_KIT_CLIENT=forever for the Forever profile)
--
-- WHY AN EXEMPT ADDON SHIPS THIS FILE. PrettyChat holds the performance-§12 no-combat-path exemption
-- (docs/ARCHITECTURE.md, Documented deviations), which drops the combat harness. It does NOT drop
-- the §13 frame budgets: the Categories settings page is of this addon's own building (a host-built
-- tab strip, string list and per-string editor), and a settings page opens out of combat, which is
-- the frame §13 measures (performance-§12, *What the exemption suspends*). There is no bracket, so
-- there is no zero-overhead scenario either.
--
-- OUTSIDE the green gate as a commit gate: `run-automated-tests.sh` records it, and it gates the tag.
-- Every check goes through the kit's tests/_kit/perf_budget.lua, so each prints one `budget:` line
-- and the run exits 1 on any breach.
--
-- WHAT IS JUDGED HOW. Wall clock (`ms`, the largest iteration) is held to the owner's budgets times
-- the kit's machine factor: first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms.
-- The deterministic figures are held strictly to the ceilings below, which are the figures measured
-- when the scenario was added plus about 2%: bytes allocated (gross, the collector stopped), client
-- API calls, AceGUI widgets acquired, frames created, and for the reports the lines written. The
-- AceGUI here is the kit's MOCK, so the ms is the Lua logic alone; the widget counts are what carries
-- the in-client cost, and a count that grows is the regression this file exists to catch.
--
-- WHAT IS COVERED. PrettyChat opens no window of its own (the debug console and the skin picker are
-- the library's). Its own surface is the Categories page: the first open, a click on each of the
-- eight category tabs, a string selected in the list, a category's Enable toggle (which redraws the
-- strip's muted tabs) and an in-place format edit. The General page is drawn by the library's
-- renderer from the schema and owes no scenario; its first draw is measured anyway, as the page a
-- player meets first. Then the two report verbs that walk SavedVariables: `/pc list` (every row's
-- stored value, to chat) and `/pc diagnostics`. The `Test messages` report (394 console lines in one
-- frame) was the audit's over-budget row; it now fills a step a frame, and its four scenarios hold
-- the lines written in the caller's frame and the steps the fill takes (PL-R-PrettyChat STEP).

local PB         = dofile("tests/_kit/perf_budget.lua")
local loadAddon  = dofile("tests/loader.lua")(".", dofile("tests/wow_mock.lua"))

local inst = loadAddon()
-- Past the idle moment, where the first-run picker builds itself and the debug console (PC-117), so
-- the scenarios below measure a client those windows already exist in, as they did when it showed at
-- login and the ceilings were taken.
inst.toIdle()
local env, NS = inst.env, inst.NS

-- THE CEILINGS, one row per check: the figures measured when the scenario was added (2026-12-20,
-- both kit profiles, the larger of the two) plus about 2%, rounded up. Every figure here is
-- deterministic on the mock. A count that has to grow (a new control in the editor) moves its row in
-- the same commit, and the commit says why.
-- The Categories rows' `api` grew by 2 (PL-R-PrettyChat review, 2026-12-20): each render now runs
-- one OpenTimer, whose start and Done each read the clock (debugprofilestop), so `/pc debug` prints
-- the [TIMING] line the audit asked for. The select's bytes grew by the timer's table and line.
-- LibKa0s v1.148.0 (RV-PC, 2026-12-28): reportDiagnostics grew by the library's own 4,423 bytes (261,886 -> 266,309,
-- the same without the Tool window scale row), with no count moved: 265,900 -> 271,700.
-- Settings review 2026-12-30, D-3 (2026-12-31): a category's Enable has a disabledIf, so each draw of the
-- page makes one more refresher closure, 192 to 224 bytes and no count moved. tabCurrency had 115 bytes of
-- room (187,585 -> 187,809): 187,700 -> 191,600.
-- Debug coverage 2026-12-30, DC-8 (2026-12-31): the report lists the console's `timing` section, one line per
-- page opened, 9 here with all eight tabs and a string select timed. Measured 290,697 bytes, 78 calls, 69 lines:
-- 271,700 -> 296,600, 69 -> 80 and 62 -> 71.
local CEIL = {
    categoriesFirstOpen = { bytes = 629900, api = 19, widgets = 17, frames = 12 },
    tabLoot             = { bytes = 210300, api = 5, widgets = 15, frames = 0 },
    tabCurrency         = { bytes = 191600, api = 5, widgets = 15, frames = 0 },
    tabMoney            = { bytes = 229500, api = 5, widgets = 15, frames = 0 },
    tabReputation       = { bytes = 189800, api = 5, widgets = 15, frames = 0 },
    tabExperience       = { bytes = 190700, api = 5, widgets = 15, frames = 0 },
    tabHonor            = { bytes = 188200, api = 5, widgets = 15, frames = 0 },
    tabTradeskill       = { bytes = 272100, api = 5, widgets = 15, frames = 0 },
    tabMisc             = { bytes = 338800, api = 5, widgets = 15, frames = 0 },
    -- A string select redraws the editor pane alone (PL-R-PrettyChat CACHE + GC, 2026-12-20): was
    -- bytes 186743, api 1, widgets 14 when it redrew the whole page.
    stringSelect        = { bytes = 92000, api = 3, widgets = 10, frames = 0 },
    categoryEnable      = { bytes = 191000, api = 5, widgets = 15, frames = 0 },
    formatEdit          = { bytes = 3900, api = 0, widgets = 0, frames = 0 },
    generalFirstOpen    = { bytes = 324300, api = 8, widgets = 15, frames = 5 },
    reportList          = { bytes = 193400, api = 0, widgets = 0, frames = 0, lines = 226 },
    reportDiagnostics   = { bytes = 296600, api = 80, widgets = 0, frames = 0, lines = 71 },
    -- The Test report and the eye's quiet sample (PL-R-PrettyChat STEP, 2026-12-20): `lines` in the
    -- caller's frame went 395 -> 1 (the header) and 394 -> 0. The quiet fill's 395 is its 394 lines
    -- and the stepper's one [TIMING] line (logging is on by then: the diagnostics run turned it on).
    reportTest          = { bytes = 189200, api = 9, lines = 1 },
    reportTestFill      = { bytes = 167200, api = 844, lines = 394, steps = 8 },
    sampleQuiet         = { bytes = 128400, api = 8, lines = 0 },
    sampleQuietFill     = { bytes = 218300, api = 435, lines = 395, steps = 8 },
}

local api = PB.countCalls(env)
local B = PB.new{ counters = {
    api     = api.count,
    widgets = function() return #env._widgets end,
    frames  = function() return #env._frames.all end,
} }

local function panelFrame(name)
    for _, sub in ipairs(env._settings.subcategories) do
        if sub.name == name then return sub.frame end
    end
    error("no settings page named " .. name)
end

local function treeOf(scroll)
    for _, child in ipairs(scroll.children) do
        if child.type == "TreeGroup" then return child end
    end
end

-- ── The Categories page ─────────────────────────────────────────────────────────
local categories = panelFrame("Categories")
B:open("categoriesFirstOpen", function() categories:Show() end, { ceilings = CEIL.categoriesFirstOpen })
local ctx = NS.Helpers.__panelFor("Categories")
assert(ctx and ctx.__tabLayout, "the first open built the Categories page")

-- A click on each tab, reached from the one before it: the strip's onSelect rebuilds the page. The
-- button list is re-read every click, because the rebuild draws a new strip.
local function clickTab(key)
    local shown = NS.Schema.CategoryLabel(key)
    for _, b in ipairs(ctx.__tabLayout.buttons) do
        if b.text == shown then b:FireScript("OnClick"); return end
    end
    error("no tab " .. key)
end
local TABS = {}
for _, key in ipairs(NS.Schema.CATEGORY_ORDER) do
    if key ~= "General" then TABS[#TABS + 1] = key end   -- General is the virtual master group
end
for i, key in ipairs(TABS) do
    local from = TABS[(i - 2) % #TABS + 1]
    B:transition("tab" .. key, function() clickTab(key) end,
        { iters = 10, setup = function() clickTab(from) end, ceilings = CEIL["tab" .. key] })
end

-- A string selected in the list, on the largest category: the TreeGroup's OnGroupSelected, cycling
-- through the strings so each iteration is a real move.
clickTab("Experience")
do
    local n, i = #treeOf(ctx.scroll).tree, 0
    B:transition("stringSelect", function()
        i = i % n + 1
        local tree = treeOf(ctx.scroll)
        tree:Fire("OnGroupSelected", tree.tree[i].value)
    end, { iters = 20, ceilings = CEIL.stringSelect })
end

-- A category's Enable toggle: the muted tab state moves, so the page redraws whole.
do
    local on = true
    B:repaint("categoryEnable", function()
        on = not on
        NS.Schema.Set("Experience.enabled", on)
    end, { iters = 20, ceilings = CEIL.categoryEnable })
    NS.Schema.Set("Experience.enabled", true)
end

-- An in-place format edit on the string on screen: ApplyStrings and the refreshers, no rebuild.
do
    local name = ctx.activeSubTab.Experience
    local base = "Experience." .. name .. ".format"
    local orig = NS.Schema.Get(base)
    local flip = false
    B:frame("formatEdit", function()
        flip = not flip
        NS.Schema.Set(base, flip and "perf %s" or orig)
    end, { iters = 20, ceilings = CEIL.formatEdit })
    NS.Schema.Set(base, orig)
end
categories:Hide()

-- ── The General page (library-drawn; measured as the page a player meets first) ──
B:open("generalFirstOpen", function() panelFrame("General"):Show() end, { ceilings = CEIL.generalFirstOpen })
panelFrame("General"):Hide()

-- ── Report verbs that walk SavedVariables ───────────────────────────────────────
-- `/pc list` prints every schema row's stored value to chat; `lines` is the chat lines it added.
-- `/pc diagnostics` into an emptied console, so every iteration is the same report; `lines` is the
-- count RunDiagnostics answers. Neither passes REPORT_SYNC_LINES into the console.
local chat = env.DEFAULT_CHAT_FRAME
B:frame("reportList", function() inst.addon:OnSlashCommand("list") end, {
    iters = 10,
    counters = { lines = function() return #chat.messages end },
    ceilings = CEIL.reportList,
})
local diagLines = 0
B:frame("reportDiagnostics", function()
    diagLines = diagLines + (NS.DebugLog:RunDiagnostics() or 0)
end, {
    iters = 10, setup = function() NS.DebugLog:Clear() end,
    counters = { lines = function() return diagLines end },
    ceilings = CEIL.reportDiagnostics,
})

-- ── The Test report and the skin picker's sample (PL-R-PrettyChat STEP, X-9) ────────
-- `Test messages` / `/pc test` writes every active string's sample, 394 lines on the default profile.
-- `lines` is what lands in the console in the CALLER'S frame: the report's header alone (the console
-- is `stepReports`), and nothing at all for the picker eye's quiet sample, whose first line comes a
-- frame later. The fills are then run a frame at a time: `steps` is the frames they took and `lines`
-- the whole run's lines (each step writes at most REPORT_STEP_LINES).
local D = NS.DebugLog
local function drain() for _ = 1, 50 do if env.__fireTimers() == 0 then return end end end
local function consoleLines() return D:BufferSize() end
drain()
B:frame("reportTest", function() inst.addon:TestToConsole(nil) end, {
    iters = 5, setup = function() drain(); D:Clear() end,
    counters = { lines = consoleLines },
    ceilings = CEIL.reportTest,
})
B:stepped("reportTestFill", function()
    env.__fireTimers()
    return D.__reportPending() == 0
end, {
    start = function() drain(); D:Clear(); inst.addon:TestToConsole(nil) end,
    counters = { lines = consoleLines },
    ceilings = CEIL.reportTestFill,
})
B:frame("sampleQuiet", function() inst.addon:TestToConsole(nil, true) end, {
    iters = 5, setup = function() drain(); D:Clear() end,
    counters = { lines = consoleLines },
    ceilings = CEIL.sampleQuiet,
})
B:stepped("sampleQuietFill", function()
    env.__fireTimers()
    return not NS.SamplePending()
end, {
    start = function() drain(); D:Clear(); inst.addon:TestToConsole(nil, true) end,
    counters = { lines = consoleLines },
    ceilings = CEIL.sampleQuietFill,
})
D:Clear()

B:finish()
