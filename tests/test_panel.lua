-- tests/test_panel.lua — settings/Panel.lua, the addon's largest module.
--
-- The panel's testable contract is *wiring*, not pixels: which widget exists,
-- what it is seeded from, which schema path its callback writes through, and
-- when it is built. The AceGUI/frame mocks model exactly that (widget type,
-- label, value, disabled, callbacks, child order, shown-ness), so these cases
-- drive the real registration + first-OnShow build path. Layout, fonts and
-- skinning stay in docs/smoke-tests.md.
--
-- The Categories page's per-string editor cases live in
-- tests/test_panel_categories.lua, and the helpers both suites read the panel
-- through in tests/panel_fixture.lua.

local ctx = _G.PC_TEST
local t      = ctx.t
local test   = ctx.test
local inst   = ctx.loadAddon()
local NS     = inst.NS
local addon  = inst.addon
local env    = inst.env
local Schema = NS.Schema
local L      = NS.L
local C      = NS.Const.Color

local fixture      = dofile(ctx.root .. "/tests/panel_fixture.lua")(NS)
local panelFrame   = fixture.panelFrame
local widgetsSince = fixture.widgetsSince
local byLabel      = fixture.byLabel
local tabButtons   = fixture.tabButtons
local sortedNames  = fixture.sortedNames

-- OnEnable already ran registerPanels; each page builds its body on first
-- OnShow, so the suite shows a page and then reads the widgets it created.
local generalPanel    = panelFrame(env, "General")
-- Every message category is a TAB on this one page now, and Loot is the first of
-- them, so a Categories page nobody has clicked is a Loot page.
local categoriesPanel = panelFrame(env, "Categories")
local parentPanel     = env._settings.categories[1] and env._settings.categories[1].frame

local generalWidgets

local function tabNames(pageKey)
    local names = {}
    for i, b in ipairs(tabButtons(pageKey)) do names[i] = b.text end
    return names
end

-- ---- registration -------------------------------------------------

test("registration builds the parent category and three sub-pages", function()
    -- The left rail used to carry nine rows, eight of which were the same page
    -- with a different noun on it. It carries two: the addon-wide switches, and
    -- everything this addon rewrites (one tab per message category), and then the
    -- Profiles page, last (options-ui-§3; tests/test_profiles.lua owns its detail).
    t.eq(#env._settings.categories, 1, "exactly one canvas parent category")
    t.eq(env._settings.categories[1].name, "Ka0s Pretty Chat", "the parent carries the brand title")
    t.eq(#env._settings.addonCategories, 1, "the parent is added to the AddOns list")
    t.eq(#env._settings.subcategories, 3, "three sub-pages, not one per category")
    t.eq(env._settings.subcategories[1].name, "General", "General leads the rail")
    t.eq(env._settings.subcategories[2].name, L["Categories"], "and Categories follows it")
    t.eq(env._settings.subcategories[3].name, L["Profiles"], "and Profiles closes it")
    for _, category in ipairs(Schema.CATEGORY_ORDER) do
        if category ~= "General" then
            t.falsy(panelFrame(env, category),
                category .. " is a tab now, not a page of its own")
        end
    end
end)

test("the strip carries one tab per message category, in CATEGORY_ORDER", function()
    categoriesPanel:Show()
    local expected = {}
    for _, category in ipairs(Schema.CATEGORY_ORDER) do
        if category ~= "General" then expected[#expected + 1] = Schema.CategoryLabel(category) end
    end
    t.eq(table.concat(tabNames("Categories"), ","), table.concat(expected, ","),
        "the strip order IS the order /pc list and /pc test print")
    t.eq(NS.Helpers.__panelFor("Categories").activeTab, "Loot",
        "and the page opens on the first tab")
end)

test("the panel registry holds one ctx per page, reachable by page key", function()
    -- The category handle used to be stashed on the addon for OpenConfig to read;
    -- OpenConfig delegates to the library now and the handle is the library's own
    -- business. What a host (and this suite) still needs is a handle on a live ctx,
    -- which is what the __panelFor test seam exists for.
    t.nilv(addon.optionsCategoryID, "the host no longer keeps a copy of the ID")
    t.eq(#NS.Helpers.__panels(), 4, "one ctx per sub-page, plus the landing page")
    -- Keyed by PAGE KEY, titled by the localized display name: the two are the same
    -- word on enUS and must not be assumed to be the same word anywhere else.
    for _, page in ipairs({ { "General", "General" }, { "Categories", L["Categories"] } }) do
        local pageCtx = NS.Helpers.__panelFor(page[1])
        t.truthy(pageCtx, page[1] .. " has a registered ctx")
        t.eq(pageCtx.panel.titleText,
            "Ka0s Pretty Chat |A:common-icon-forwardarrow:16:16|a " .. page[2],
            page[1] .. " renders the shared breadcrumb header")
    end
end)

test("sub-page frames start hidden and unbuilt", function()
    local fresh = ctx.loadAddon()
    local panel = panelFrame(fresh.env, "Categories")
    t.falsy(panel:IsShown(), "a registered page is hidden until Blizzard shows it")
    t.eq(#fresh.env._widgets, 0, "registration builds no settings page")
end)

test("registration is a no-op on a client without the canvas Settings API", function()
    -- Built with the registrars missing from the START, not stripped afterwards:
    -- the library's CreateOptionsPanel is idempotent, so a post-hoc assignment plus
    -- a second call would return at the "already built" guard and the case would
    -- pass without ever reaching the branch it names.
    local fresh = ctx.loadAddon({
        mock = function(m) m.Settings = {} end,   -- API present, registrars absent
    })
    t.eq(#fresh.env._settings.categories, 0, "no canvas category was registered")
    t.eq(#fresh.env._settings.subcategories, 0, "and no sub-pages either")
    local ok = pcall(fresh.NS.Config.RegisterPanels)
    t.truthy(ok, "and calling it again never raises on such a client")
end)

test("a second CreateOptionsPanel is a no-op, not a second Blizzard category", function()
    -- The call is public and cheap to reach twice (a login plus a profile change).
    -- Re-running it would register a SECOND category for the same addon and append a
    -- second ctx per page, permanently doubling the refresh fan-out.
    local before  = #env._settings.categories
    local panels  = #NS.Helpers.__panels()
    NS.Config.RegisterPanels()
    t.eq(#env._settings.categories, before, "still exactly one parent category")
    t.eq(#NS.Helpers.__panels(), panels, "and no duplicate page contexts")
end)

-- ---- General sub-page ---------------------------------------------

test("the General page builds its controls on first show", function()
    local mark = #env._widgets
    generalPanel:Show()
    generalWidgets = widgetsSince(env, mark)

    t.truthy(#generalWidgets > 0, "showing the page built widgets")
    -- The three composed Master controls rows, by the labels the composer gives
    -- them. Nothing here is drawn by hand any more (options-ui-§15).
    t.truthy(byLabel(generalWidgets, "CheckBox", "Enable PrettyChat"), "master Enable checkbox")
    t.truthy(byLabel(generalWidgets, "Dropdown", "General visibility"), "visibility dropdown")
    t.truthy(byLabel(generalWidgets, "CheckBox", "Debug console"), "Debug console checkbox")
    t.truthy(byLabel(generalWidgets, "Button", L["Test messages"]), "Test messages button")
    t.truthy(byLabel(generalWidgets, "Button", "Reset all settings"), "the closing reset button")
    -- Every widget on this page is library-made, so their refreshers live on the
    -- page's ctx rather than in Schema.refreshers. General is the only page with no
    -- bespoke widgets at all.
    t.nilv(Schema.refreshers["General"], "no host refresher is registered for it")
    t.truthy(#NS.Helpers.__panelFor("General").refreshers > 0,
        "the library registered a refresher per widget it built")
end)

-- THE GENERAL PAGE'S CHROME IS TRANSLATABLE (item 020, PRC-L15), like Categories and Profiles:
-- the title and the sidebar name go through L["General"], while the page KEY the library is
-- handed stays the literal (options-ui-§5 names the first sub-page "General"). Read from the
-- source, because L falls back to the key and an enUS run cannot tell the two apart.
test("the General page's title and sidebar name are routed through L", function()
    local f = assert(io.open(ctx.root .. "/settings/Panel.lua", "rb"))
    local src = f:read("*a")
    f:close()
    t.truthy(src:find('H.CreatePanel(nil, L["General"]', 1, true), "the title is L[\"General\"]")
    t.truthy(src:find('RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, L["General"])', 1, true),
        "and so is the sidebar name")
    t.truthy(src:find('H.RegisterOptionsPage("General", "General"', 1, true), "the page key stays the literal")
    t.truthy(src:find('pageKey         = "General"', 1, true), "on the ctx too")
end)

-- THE FRAMELESS PACKING (LibKa0s v1.77.0, LK-30): with no Lock frame, Minimap button sits beside
-- Debug console instead of opening a half-empty line of its own.
test("Master controls packs Debug console and Minimap button on one line", function()
    local console = Schema.FindByPath("state.debugConsole")
    local minimap = Schema.FindByPath("global.minimap.shown")
    t.truthy(console and minimap, "both rows are installed")
    t.falsy(minimap.startsLine, "Minimap button does not open a line of its own")
    t.truthy(console.order < minimap.order, "and follows Debug console")
end)

-- TEST AND RESET ALL SETTINGS ARE ONE ROW. Test used to sit on a row of its own
-- above the reset, because §15 fixes the reset's wording and the composer is the
-- only thing that writes it -- so putting them side by side meant either drawing
-- the pair here (a second copy of "Reset all settings" in this addon, which is
-- the drift the composer exists to end) or a seam in the library. It is the seam:
-- `leadButton` on MASTER_SPEC, shipped in LibKa0s v1.25.0 (OptionsCompose minor
-- 2), which puts the host's verb in the pair's empty right half -- the one cell
-- §15 leaves a frameless addon.
--
-- red under: drawing the pair in settings/Panel.lua again, or putting Test on the
-- right (the reset closes the tab).
test("the General page closes with [Test] [Reset all settings] on ONE row", function()
    local pair
    for _, w in ipairs(generalWidgets) do
        if w.type == "SimpleGroup" and w.children then
            local texts = {}
            for _, child in ipairs(w.children) do
                if child.type == "Button" then texts[#texts + 1] = child.text end
            end
            if #texts == 2 then pair = texts end
        end
    end
    t.truthy(pair, "the tab's closing buttons are not on one row")
    t.eq(pair[1], L["Test messages"], "the host's verb leads")
    t.eq(pair[2], "Reset all settings", "and the reset still closes the tab")
end)

-- What the two controls say they do (settings review 2026-12-30, D-2; options-ui-§32).
-- red under: "every active format string", which the report does not mean (it ignores every switch),
-- and General visibility without the host's note, which speaks of a display this addon has not got.
test("Test messages and General visibility say what they do here", function()
    env.GameTooltip.lines, env.GameTooltip.text = nil, nil
    byLabel(generalWidgets, "Button", L["Test messages"]):Fire("OnEnter")
    t.eq(env.GameTooltip.text, "Test messages", "the title is the label")
    t.eq((env.GameTooltip.lines or {})[1],
        "Write a sample of every message this addon covers to the debug console, switched on or not, so you "
        .. "can see what real loot, currency and XP lines look like. `/pc test` writes the same report there.",
        "Test messages covers every message, on or off")
    env.GameTooltip.lines, env.GameTooltip.text = nil, nil
    byLabel(generalWidgets, "Dropdown", "General visibility"):Fire("OnEnter")
    t.eq((env.GameTooltip.lines or {})[1],
        "When this addon's display is shown at all. This addon has no display: here it sets when messages "
        .. "are rewritten. Default: Always.",
        "the library's words, this addon's note, then the default")
end)

test("the General page draws a strip whose first tab is Master controls", function()
    -- It used to draw NO strip at all: one group, one row, H.RenderRows. A page
    -- with one group still draws a one-tab strip (options-ui-§13), and this is the
    -- page the rule was written for. Dies if the page goes back to RenderRows or
    -- if the group is renamed out from under the afterGroup hook.
    -- Two tabs since PC-01: the library's Skin tab (key "Appearance", skinning-§3) follows it,
    -- last, because this page has no Keybindings tab. Three since FF-2 (LibKa0s#98): the
    -- Window tab's fade rows sit between them (standard v2.133.0).
    t.eq(table.concat(tabNames("General"), ","), "Master controls,Window,Skin",
        "Master controls first, by its canonical name, then Window, then the Skin tab")
    t.eq(NS.Helpers.__panelFor("General").activeTab, "Master controls",
        "and the page opens on it")
end)

-- THE STRIP ORDER, PINNED BY NAME (settings rework 2026-12-09). The Categories strip case
-- near the top of this file derives its expectation from CATEGORY_ORDER, so a reorder there
-- moves the strip and the expectation together and nothing goes red. This one spells both pages' strips out, so a moved tab is a
-- decision someone has to make here, with the docs and smoke rows that name the order.
--
-- red under: reordering CATEGORY_ORDER, adding or dropping a category tab, renaming a tab, or
-- moving the Skin tab off the end of General.
test("both pages' strips read in their pinned order, by name", function()
    generalPanel:Show()
    categoriesPanel:Show()
    t.eq(table.concat(tabNames("General"), ","), "Master controls,Window,Skin",
        "General: Master controls, the Window tab, then the Skin tab")
    t.eq(table.concat(tabNames("Categories"), ","),
        "Loot,Currency,Money,Reputation,Experience,Honor,Tradeskill,Discoveries",
        "Categories: the eight message families, in the order docs/settings-panel.md lists them")
end)

test("the Debug console toggle is a schema row, not a bespoke session checkbox", function()
    -- MOVED, not duplicated. It was drawn through `pairWith` as an
    -- H.SessionCheckbox wired to the DebugLog descriptor; it is a composed row
    -- with one declaration now, and `grep -rn SessionCheckbox settings` finds only
    -- the degradation stub's no-op. Dies if a second declaration comes back.
    local box = byLabel(generalWidgets, "CheckBox", "Debug console")
    t.truthy(box, "the checkbox is on the page")
    local seen = 0
    for _, w in ipairs(generalWidgets) do
        if w.type == "CheckBox" and w.labelText == "Debug console" then seen = seen + 1 end
    end
    t.eq(seen, 1, "exactly one control over the console's visibility")
    t.truthy(Schema.FindByPath("state.debugConsole"), "and it is backed by a schema row")
end)

test("a second show does not rebuild the page", function()
    local mark = #env._widgets
    generalPanel:Show()
    t.eq(#env._widgets, mark, "the build is guarded by its rendered flag")
end)

test("the master checkbox is seeded from the schema, not assumed true", function()
    local fresh = ctx.loadAddon()
    fresh.NS.Schema.Set("General.enabled", false)
    local mark = #fresh.env._widgets
    panelFrame(fresh.env, "General"):Show()
    local enable = byLabel(widgetsSince(fresh.env, mark), "CheckBox", "Enable PrettyChat")
    t.eq(enable.value, false, "the checkbox opens showing the stored value")
end)

test("toggling the master checkbox writes through the single Schema path", function()
    local enable = byLabel(generalWidgets, "CheckBox", "Enable PrettyChat")
    local row = Schema.FindByPath("Loot.LOOT_ITEM_SELF.format")

    enable:Fire("OnValueChanged", false)
    t.eq(Schema.Get("General.enabled"), false, "the DB took the write")
    t.eq(env[row.globalName], "ORIG:" .. row.globalName,
        "and ApplyStrings restored the Blizzard originals")

    enable:Fire("OnValueChanged", true)
    t.eq(Schema.Get("General.enabled"), true, "toggling back re-enables")
    t.eq(env[row.globalName], row.default, "and re-applies the overrides")
end)

test("the Debug console checkbox drives the window, never the logging flag", function()
    local debugBox = byLabel(generalWidgets, "CheckBox", "Debug console")
    NS.State.debug = false

    debugBox:Fire("OnValueChanged", true)
    t.truthy(NS.DebugLog:IsShown(), "checking it shows the console window")
    t.falsy(NS.State.debug, "showing the window does not start logging")

    debugBox:Fire("OnValueChanged", false)
    t.falsy(NS.DebugLog:IsShown(), "unchecking hides it")
    t.falsy(NS.State.debug, "hiding it does not touch the flag either")
end)

test("the checkbox re-syncs when the console is opened another way", function()
    -- The console notifies the General page on show/hide, so the box mirrors
    -- window state however it was toggled (/pc debug, the × button, Esc).
    local debugBox = byLabel(generalWidgets, "CheckBox", "Debug console")
    NS.DebugLog:Show()
    t.eq(debugBox.value, true, "opening the window ticks the box")
    NS.DebugLog:Hide()
    t.eq(debugBox.value, false, "closing it unticks the box")
end)

-- The report's one chat line (LibKa0s DebugLog minor 23's REPORT_WRITTEN, through D:Report): the
-- owner's ruling of 2026-11-08 gives every report exactly one pointer in chat, and nothing else.
-- The pointer is REPORT_WRITTEN for a report short enough to write in the caller's frame, and
-- REPORT_QUEUED for a longer one (the console is `stepReports`, PL-R-PrettyChat STEP).
local function onlyPointer(before, title)
    local msgs = env.DEFAULT_CHAT_FRAME.messages
    t.eq(#msgs, before + 1, "exactly one line went to chat, the report's pointer")
    local line = msgs[#msgs] or ""
    local written = line:find(title .. ": %d+ lines written to the debug console%. Use Copy to share it%.")
    local queued = line:find(title .. ": %d+ lines going to the debug console, %d+ still to write%. "
        .. "Use Copy to share it%.")
    t.truthy(written or queued, "and it is the pointer, naming the report: " .. line)
end

-- Run frames until no timer is left: a stepped report's fill writes the rest of its lines.
local function settle()
    for _ = 1, 50 do if env.__fireTimers() == 0 then return end end
end

test("the Test button writes the report to the console, with one pointer line in chat", function()
    -- Re-pinned at AD-79-PC (LibKa0s#79). This case pinned "not one line went to chat": the report
    -- is a few hundred lines and the chat frame is the thing this addon exists to keep readable, so
    -- the body still goes to the console, opened if hidden. What moved is the one pointer line the
    -- ruling gives every report, through NS.DebugLog:Report. Dies if the sink argument is dropped
    -- and Test falls back to NS.Print, or if the report stops pointing.
    NS.DebugLog:Hide()
    NS.DebugLog:Clear()
    NS.DebugLog:SetEnabled(false)
    local before = #env.DEFAULT_CHAT_FRAME.messages
    local lines0 = NS.DebugLog:BufferSize()
    byLabel(generalWidgets, "Button", L["Test messages"]):Fire("OnClick")

    onlyPointer(before, "test")
    t.truthy(NS.DebugLog:IsShown(), "the console is opened, so the report is visible")
    t.truthy(NS.DebugLog:FindLine("/pc test"), "the report opens with the library's header")
    -- PL-R-PrettyChat STEP: the 394-line report fills a step a frame, so the click's frame holds the
    -- header alone and the footer arrives frames later. Red under the console without stepReports.
    t.eq(NS.DebugLog:BufferSize(), lines0 + 1, "the click's frame writes the header alone")
    t.falsy(NS.DebugLog:FindLine("end of test output"), "the footer is not written in the click's frame")
    settle()
    t.truthy(NS.DebugLog:FindLine("sample of every format string"),
        "and the report's own header is in the console buffer, with logging off")
    t.truthy(NS.DebugLog:FindLine("end of test output"), "along with its footer")
    NS.DebugLog:Hide()
end)

-- The first buffer index whose line contains `needle` (plain), or nil.
local function lineIndex(needle)
    for i, entry in ipairs(NS.DebugLog.buffer) do
        local text = type(entry) == "table" and table.concat(entry, " ") or tostring(entry)
        if text:find(needle, 1, true) then return i end
    end
end

test("/pc diagnostics started while the Test report fills queues behind it (LibKa0s#154)", function()
    -- IR-R-PrettyChat #154: since DebugLogDiagnostics 19 a `stepReports` console steps the
    -- diagnostics report as it steps D:Report. PrettyChat's own report is about 60 lines, under
    -- REPORT_SYNC_LINES, so alone it still writes in the verb's frame (DIAG_WRITTEN); started while
    -- the 394-line Test report fills, it queues behind the fill, never interleaving, and its chat line
    -- is DIAG_QUEUED. Red under DebugLogDiagnostics 18 (it flushed the fill whole in the verb's frame
    -- and said DIAG_WRITTEN), or under a console without stepReports.
    NS.DebugLog:Hide()
    NS.DebugLog:Clear()
    NS.DebugLog:SetEnabled(false)
    byLabel(generalWidgets, "Button", L["Test messages"]):Fire("OnClick")
    t.falsy(lineIndex("end of test output"), "the Test report is still filling")

    local before = #env.DEFAULT_CHAT_FRAME.messages
    NS.SlashCommands:OnSlash("diagnostics")
    local msgs = env.DEFAULT_CHAT_FRAME.messages
    t.truthy(#msgs > before, "the verb printed its chat line")
    local line = msgs[#msgs] or ""
    t.truthy(line:find("Diagnostics: %d+ lines written, %d+ to come"),
        "the chat line is DIAG_QUEUED while the report waits: " .. line)
    t.falsy(lineIndex("diagnostics begin"), "no diagnostics line jumps the filling report")

    settle()
    local footer = lineIndex("end of test output")
    local begin  = lineIndex("diagnostics begin")
    local ending = lineIndex("diagnostics end")
    t.truthy(footer and begin and ending, "the Test report and the diagnostics report both landed")
    t.truthy(footer < begin and begin < ending, "the diagnostics report follows the Test report whole")

    -- Alone, the ~60-line report is under REPORT_SYNC_LINES and writes in the verb's frame.
    NS.DebugLog:Clear()
    NS.SlashCommands:OnSlash("diagnostics")
    line = env.DEFAULT_CHAT_FRAME.messages[#env.DEFAULT_CHAT_FRAME.messages] or ""
    t.truthy(line:find("Diagnostic report written to the debug console: %d+ lines"),
        "a short report alone is DIAG_WRITTEN: " .. line)
    t.truthy(lineIndex("diagnostics end"), "and is whole in the verb's frame")
    NS.DebugLog:Hide()
end)

test("/pc test writes the same report to the same place the button does", function()
    -- This case used to say the verb still printed the report to chat, and pinned the two callers
    -- DISAGREEING: the button opened the console, the verb put a few hundred lines into the
    -- chat frame. One name, two acts. The sink is still a PARAMETER on Test rather than a
    -- redirection of NS.Print -- both callers hand it the report's writer
    -- (settings/Panel.lua's PrettyChat:TestToConsole, which the verb routes through), and since
    -- AD-79-PC both point at it with one chat line. Dies if the verb is pointed back at NS.Print,
    -- or if the filter stops reaching Test.
    NS.DebugLog:Hide()
    NS.DebugLog:Clear()
    local before = #env.DEFAULT_CHAT_FRAME.messages
    local name = Schema.FindByPath(
        "Loot." .. sortedNames("Loot")[1] .. ".format").globalName
    NS.SlashCommands:OnSlash("test formatstring " .. name)

    onlyPointer(before, "test formatstring " .. name)
    t.truthy(NS.DebugLog:IsShown(), "the console is opened, as the button opens it")
    t.truthy(NS.DebugLog:FindLine("/pc test formatstring " .. name),
        "the library's header names the filter")
    t.truthy(NS.DebugLog:FindLine("sample of every format string"),
        "and it is the same header the button produces")
    t.truthy(NS.DebugLog:FindLine(name),
        "the filter still narrows the report to the named format string")
    NS.DebugLog:Hide()
end)

test("/pc test's refusals stay in chat and write no report", function()
    -- red under: a refusal routed through the report (the body would hold the usage line and the
    -- console would open), or a pointer printed for a report that was never written.
    for _, form in ipairs({ "test category zzz", "test formatstring NOPE_NOPE", "test nonsense" }) do
        NS.DebugLog:Hide()
        NS.DebugLog:Clear()
        local before = #env.DEFAULT_CHAT_FRAME.messages
        NS.SlashCommands:OnSlash(form)
        t.eq(#env.DEFAULT_CHAT_FRAME.messages, before + 1, form .. ": one refusal line in chat")
        t.falsy((env.DEFAULT_CHAT_FRAME.messages[before + 1] or ""):find("lines written", 1, true),
            form .. ": and it is not a pointer")
        t.falsy(NS.DebugLog:IsShown(), form .. ": the console stays hidden")
        t.falsy(NS.DebugLog:FindLine("sample of every format string"), form .. ": no report body")
    end
end)

-- red under: StaticPopupDialogs entries written at file load (the client-quirks
-- catalog's boot-time shape that has tainted the game menu's Logout in two repos)
test("the two reset popups are registered on first use, never at load (PCS-4)", function()
    local fresh = ctx.loadAddon()
    local dialogs = fresh.env.StaticPopupDialogs
    t.nilv(dialogs.PRETTYCHAT_RESET_ALL, "PRETTYCHAT_RESET_ALL is not written at load")
    t.nilv(dialogs.PRETTYCHAT_RESET_CATEGORIES, "PRETTYCHAT_RESET_CATEGORIES is not written at load")

    fresh.addon:ConfirmResetAll()
    t.truthy(dialogs.PRETTYCHAT_RESET_ALL, "ConfirmResetAll registers its popup")
    t.eq(dialogs.PRETTYCHAT_RESET_ALL.preferredIndex, 3, "on the collection's preferredIndex")
    t.eq(fresh.env._popupsShown[#fresh.env._popupsShown], "PRETTYCHAT_RESET_ALL", "and shows it")
    local first = dialogs.PRETTYCHAT_RESET_ALL
    fresh.addon:ConfirmResetAll()
    t.eq(dialogs.PRETTYCHAT_RESET_ALL, first, "a second ask reuses the same entry")

    fresh.addon:ConfirmResetCategories()
    t.truthy(dialogs.PRETTYCHAT_RESET_CATEGORIES, "ConfirmResetCategories registers its popup")
    t.eq(dialogs.PRETTYCHAT_RESET_CATEGORIES.preferredIndex, 3, "on the same preferredIndex")
    t.eq(fresh.env._popupsShown[#fresh.env._popupsShown], "PRETTYCHAT_RESET_CATEGORIES", "and shows it")
end)

test("Reset all asks for confirmation instead of resetting immediately", function()
    Schema.Set("Loot.enabled", false)
    byLabel(generalWidgets, "Button", "Reset all settings"):Fire("OnClick")
    t.eq(env._popupsShown[#env._popupsShown], "PRETTYCHAT_RESET_ALL",
        "the confirmation popup is raised")
    t.eq(Schema.Get("Loot.enabled"), false, "nothing is reset until the user accepts")

    local dialog = env.StaticPopupDialogs["PRETTYCHAT_RESET_ALL"]
    t.truthy(dialog, "the dialog is registered")
    t.eq(dialog.button1, env.YES, "accept button")
    t.eq(dialog.button2, env.NO, "decline button")
    dialog.OnAccept()
    t.eq(Schema.Get("Loot.enabled"), NS.Defaults.Loot.enabled,
        "accepting runs the same ResetAll the slash command does")
end)

-- options-ui-§2 (LibKa0s v1.130.0, Options minor 41): a popup sits at DIALOG above the page's
-- combat cover, so its accept can land mid-pull where the library's write seam never sees it.
-- Both reset acts refuse twice, on the press before StaticPopup_Show and at the top of OnAccept,
-- through O.RefuseInCombat (anti-pattern #132). red under: either Confirm* showing its popup in
-- combat, or either OnAccept resetting in combat.
test("the two reset popups refuse in combat, on the press and on the accept", function()
    local fresh = ctx.loadAddon()
    local fenv, fNS = fresh.env, fresh.NS
    local dialogs = fenv.StaticPopupDialogs
    -- Out of combat first, so both entries are registered and the accepts can be driven later.
    fresh.addon:ConfirmResetAll()
    fresh.addon:ConfirmResetCategories()
    t.truthy(dialogs.PRETTYCHAT_RESET_ALL and dialogs.PRETTYCHAT_RESET_CATEGORIES,
        "out of combat both popups register and show")
    fNS.Schema.Set("Loot.enabled", false)

    fenv.InCombatLockdown = function() return true end
    local shown, printed = #fenv._popupsShown, #fenv.__printed()
    fresh.addon:ConfirmResetAll()
    fresh.addon:ConfirmResetCategories()
    t.eq(#fenv._popupsShown, shown, "in combat neither press shows its popup")

    dialogs.PRETTYCHAT_RESET_ALL.OnAccept()
    dialogs.PRETTYCHAT_RESET_CATEGORIES.OnAccept()
    t.eq(fNS.Schema.Get("Loot.enabled"), false, "and neither accept resets anything")

    local notices = 0
    for i = printed + 1, #fenv.__printed() do
        if tostring(fenv.__printed()[i]):find("settings are locked during combat", 1, true) then
            notices = notices + 1
        end
    end
    t.eq(notices, 1, "the library's gray notice, once for the combat, in the library's words")

    fenv.InCombatLockdown = function() return false end
    dialogs.PRETTYCHAT_RESET_ALL.OnAccept()
    t.eq(fNS.Schema.Get("Loot.enabled"), fNS.Defaults.Loot.enabled, "out of combat the accept resets again")
end)

-- ---- the lazily-built Defaults button ------------------------------

test("the Defaults button is deferred to first show, not built at registration", function()
    -- The deferral dodges the AceGUI skinning race (a button created during
    -- ADDON_LOADED keeps Blizzard's stock art for the session).
    local fresh = ctx.loadAddon()
    local panel = panelFrame(fresh.env, "Categories")
    t.truthy(panel.wantsDefaultsButton, "the page recorded the intent to have one")
    t.nilv(panel.defaultsBtn, "but no button exists before the first show")
    panel:Show()
    t.truthy(panel.defaultsBtn, "the first show builds it")
    t.eq(panel.defaultsBtn.type, "Button", "as an AceGUI Button (options-ui-§5)")
    t.eq(panel.defaultsBtn.text, L["Defaults"], "labeled Defaults")
end)

-- options-ui-§5 and §12: the General page has a header Defaults button, and it is
-- the same reset-all path as `Reset all settings` and `/pc resetall`, confirmation
-- included. A General-only reset would be a Defaults button doing less than the
-- reset beside it, which §12 forbids.
test("the General page declares a Defaults button whose click opens the reset-all popup", function()
    local fresh = ctx.loadAddon()
    local panel = panelFrame(fresh.env, "General")
    t.truthy(panel.wantsDefaultsButton, "General asks for a Defaults button")
    -- The library's own words for the act (options-ui-§12, U-04; item 020's PRC-L-new1), the
    -- very text Reset all settings carries, with no tail: PrettyChat ships no key bindings.
    t.eq(panel.defaultsTooltip, fresh.NS.Helpers.ResetAllTooltip(),
        "with the reset-all tooltip, read off the library")
    t.truthy(panel.defaultsTooltip:find("Reset Profile", 1, true), "which names Profiles' Reset Profile")
    panel:Show()
    local resetBtn
    for _, w in ipairs(fresh.env._widgets) do
        if w.type == "Button" and w.text == "Reset all settings" then resetBtn = w end
    end
    t.truthy(resetBtn, "the composed Reset all settings button is on the page")
    fresh.env.GameTooltip.lines = nil
    resetBtn:Fire("OnEnter")
    t.eq((fresh.env.GameTooltip.lines or {})[1], panel.defaultsTooltip,
        "and the header Defaults says exactly what that button says")
    t.truthy(panel.defaultsBtn, "the first show builds it")

    fresh.NS.Schema.Set("Loot.enabled", false)
    panel.defaultsBtn:Fire("OnClick")
    t.eq(fresh.env._popupsShown[#fresh.env._popupsShown], "PRETTYCHAT_RESET_ALL",
        "the click raises the reset-all confirmation")
    t.eq(fresh.NS.Schema.Get("Loot.enabled"), false, "and resets nothing until it is accepted")
end)

-- Run fn on a fresh instance's console and hand back its [Set] lines.
local function setLines(fresh, fn)
    local D = fresh.NS.DebugLog
    local wasDebug = fresh.NS.State.debug
    fresh.NS.State.debug = true
    fresh.NS.Debug("Test", "warm-up")
    D:Clear()
    local ok, err = pcall(fn)
    fresh.NS.State.debug = wasDebug
    if not ok then error(err, 0) end
    local out = {}
    for _, line in ipairs(D.buffer) do
        if line:find("[Set]", 1, true) then out[#out + 1] = line end
    end
    return out
end

-- options-ui-§13: the per-page Defaults button stays page-wide, and its blast
-- radius MUST NOT narrow to the visible tab. One batch over every category's
-- rows, so one pass and one `[Set] reset Categories: N rows` line.
--
-- PC-R-03: the header button asks first (PRETTYCHAT_RESET_CATEGORIES), because
-- one click discards the edits on all eight tabs; nothing changes until Accept.
--
-- red under: defaultsOnClick resetting only activeCategory(ctx)'s rows, or the
-- header click resetting without the confirmation.
test("the Categories Defaults button asks, then resets every category, not only the selected tab", function()
    local fresh = ctx.loadAddon()
    local S = fresh.NS.Schema
    local panel = panelFrame(fresh.env, "Categories")
    panel:Show()
    t.eq(fresh.NS.Helpers.__panelFor("Categories").activeTab, "Loot", "the Loot tab is selected")
    local lootG = sortedNames("Loot")[1]
    S.Set("Loot." .. lootG .. ".format", "CUSTOM")
    S.Set("Money.enabled", false)

    local shownBefore = #fresh.env._popupsShown
    local pending = setLines(fresh, function() panel.defaultsBtn:Fire("OnClick") end)
    t.eq(#fresh.env._popupsShown, shownBefore + 1, "the header click raises one popup")
    t.eq(fresh.env._popupsShown[#fresh.env._popupsShown], "PRETTYCHAT_RESET_CATEGORIES",
        "the Categories reset confirmation")
    t.eq(#pending, 0, "and writes nothing")
    t.eq(S.Get("Loot." .. lootG .. ".format"), "CUSTOM", "the selected tab's edit survives")
    t.eq(S.Get("Money.enabled"), false, "and so does the other tab's")

    local dialog = fresh.env.StaticPopupDialogs["PRETTYCHAT_RESET_CATEGORIES"]
    t.truthy(dialog, "the popup is registered")
    t.eq(dialog.text,
        fresh.NS.L["Restore every category tab to its defaults? Each category's Enable switch, and every message's Rewrite this message tick and format, go back to how they shipped. Your edits in every category are discarded."],
        "with its own locale key")
    t.eq(dialog.timeout, 0, "it does not time out")
    t.truthy(dialog.hideOnEscape, "Escape dismisses it")
    t.truthy(dialog.whileDead, "and it works while dead")

    local lines = setLines(fresh, function() dialog.OnAccept() end)

    t.nilv(fresh.addon.db.profile.categories.Loot, "the selected tab's override is cleared")
    t.nilv(fresh.addon.db.profile.categories.Money, "and so is the other tab's")
    t.eq(#lines, 1, "exactly one [Set] line for the whole page")
    t.truthy(lines[1] and lines[1]:find("[Set] reset Categories: 2 rows", 1, true),
        "naming the page and counting the two changed rows: " .. tostring(lines[1]))
    t.eq(panel.defaultsBtn.text, fresh.NS.L["Defaults"], "the header button is the one wired")
    t.eq(panel.defaultsTooltip,
        fresh.NS.L["Restore every Categories setting on this profile to its default: each category's Enable switch, and every message's Rewrite this message tick and format."],
        "and its tooltip names every tab")
end)

test("the footer OnDefault forwards to the same page-wide body, without a second popup", function()
    local fresh = ctx.loadAddon()
    local S = fresh.NS.Schema
    local panel = panelFrame(fresh.env, "Categories")
    panel:Show()
    S.Set("Loot.enabled", false)
    S.Set("Misc.enabled", false)

    -- Blizzard's footer Defaults has already asked through its own dialog, so the
    -- forwarder must not raise a second confirmation (PC-R-03).
    local shownBefore = #fresh.env._popupsShown
    local lines = setLines(fresh, function() panel.OnDefault() end)

    t.eq(#fresh.env._popupsShown, shownBefore, "no second confirmation on the footer path")
    t.eq(S.Get("Loot.enabled"), fresh.NS.Defaults.Loot.enabled, "the selected tab is reset")
    t.eq(S.Get("Misc.enabled"), fresh.NS.Defaults.Misc.enabled, "and so is a tab never opened")
    t.eq(#lines, 1, "through the one batch")
    t.truthy(lines[1] and lines[1]:find("[Set] reset Categories:", 1, true), tostring(lines[1]))
end)

-- ---- parent page ----------------------------------------------------

test("the parent page lists every slash command through the one row formatter", function()
    local mark = #env._widgets
    parentPanel:Show()
    local widgets = widgetsSince(env, mark)

    local labels = {}
    for _, w in ipairs(widgets) do
        if w.type == "Label" and w.text then labels[#labels + 1] = w.text end
    end
    local joined = table.concat(labels, "\n")

    for _, entry in ipairs(NS.COMMANDS) do
        t.truthy(joined:find("/pc " .. entry[1], 1, true),
            ("the parent page lists /pc %s"):format(entry[1]))
        t.truthy(joined:find(entry[2], 1, true),
            ("with its description (/pc %s)"):format(entry[1]))
    end
    t.truthy(joined:find("/prettychat is an alias for /pc", 1, true), "the alias is documented")
    t.truthy(byLabel(widgets, "Heading", L["Slash Commands"]), "under a Slash Commands heading")

    -- Convergence #2. The panel row and the chat help row are now ONE formatter,
    -- differing only in the chat form's two-space indent — where this page used to
    -- carry double spaces around the dash, an explicitly white-wrapped dash and a
    -- bare description. Asserted as bytes, because the whole point is that the two
    -- surfaces can no longer drift.
    local slashLib = env.LibStub("LibKa0s-Slash-1.0", true)
    local first = NS.COMMANDS[1]
    local expected = slashLib.FormatRow("/pc " .. first[1], first[2])
    t.truthy(joined:find(expected, 1, true), "the row is lib.FormatRow's output verbatim")
    t.eq(NS.SlashCommands:HelpRows()[1], "  " .. expected,
        "and the chat form is the same row plus its two-space indent")
    t.falsy(joined:find("|r  " .. C.white, 1, true),
        "the old double-spaced, white-wrapped dash is gone")
end)

-- The whole reason the landing body is the library's renderer and not a copy of
-- it. A Texture is not an AceGUI child, so ReleaseChildren does not take it with
-- the group -- and AceGUI POOLS the group's frame. Without an OnRelease that
-- hides the texture, the next widget to acquire that frame inherits a 300px logo,
-- and the pool is shared with every other addon in the session, so the widget that
-- inherits it is very often not ours. The cross-addon half is docs/smoke-tests.md
-- PANEL-6; what a case can pin is that the release hook exists and does hide it.
test("the landing logo is hidden when its group goes back to AceGUI's pool", function()
    parentPanel:Show()

    local logoGroup
    for _, w in ipairs(env._widgets) do
        if w.type == "SimpleGroup" and w.height == 300 then logoGroup = w end
    end
    t.truthy(logoGroup, "the landing page draws a full-size group to carry the logo")

    local onRelease = logoGroup.callbacks and logoGroup.callbacks["OnRelease"]
    t.eq(type(onRelease), "function", "and registers an OnRelease on it")

    -- The mock's CreateTexture answers the frame itself, so the frame's shown-ness
    -- IS the texture's.
    t.truthy(logoGroup.frame:IsShown(), "the logo is shown while the page is up")
    logoGroup:Fire("OnRelease")
    t.falsy(logoGroup.frame:IsShown(), "and hidden the moment AceGUI takes the group back")
end)
test("the parent page shows the TOC tagline", function()
    local labels = {}
    for _, w in ipairs(env._widgets) do
        if w.type == "Label" and w.text then labels[#labels + 1] = w.text end
    end
    t.truthy(table.concat(labels, "\n"):find(ctx.mock.metadata.Notes, 1, true),
        "the TOC Notes line is rendered as the tagline")
end)

-- LibKa0s#168 (v1.148.0): a composed row's tooltip says its default, worked out at the hover. The
-- library adds nothing to words that already hold "Default: ", so this addon's own must not.
test("a composed row's tooltip says its default once", function()
    -- red under: a default typed into a composed row's words, or a schema that rebuilds rows without defaultAfter
    local fresh = ctx.loadAddon()
    local H, m = fresh.NS.Helpers, fresh.env
    local page = H.CreatePanel("PCDefaultLinePanel", "Default line", {})
    local function hover(path)
        local w = H.RenderField(page, fresh.NS.Schema.FindByPath(path), m.LibStub("AceGUI-3.0"):Create("SimpleGroup"), 0.5)
        local tip, said = m.GameTooltip, nil
        local saved = rawget(tip, "AddLine")
        rawset(tip, "AddLine", function(_, text) said = said or text end)
        w:Fire("OnEnter")
        rawset(tip, "AddLine", saved)
        return tostring(said)
    end
    for path, want in pairs({
        ["General.enabled"] = "Default: on.",
        ["window.fadeIn"] = "Default: 0.2 seconds.",
        ["window.toolScale"] = "Default: 1.",
    }) do
        local said = hover(path)
        local _, n = said:gsub("Default: ", "")
        t.eq(n, 1, path .. ": " .. said)
        t.truthy(said:find(want, 1, true) ~= nil, path .. ": " .. said)
    end
end)
