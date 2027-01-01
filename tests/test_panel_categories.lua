-- tests/test_panel_categories.lua — settings/Panel.lua's Categories page: the
-- category tab, the string list beside it and the per-string editor pane.
--
-- Split out of tests/test_panel.lua (anti-pattern #53: that file had spent two
-- release runs in the 1000-1500 band) along its own section boundary; the cases
-- moved unchanged. Same contract as that suite: wiring, not pixels. The helpers
-- both suites need are in tests/panel_fixture.lua.

-- The ONE per-string editor a category tab draws. Every string is a secondary
-- TAB now, so the page holds the selected string's three populated Flow rows and
-- nothing else. Spacers and the sub-strip's own host are childless SimpleGroups
-- and are skipped; the category Enable checkbox is added straight to the scroll
-- rather than into a row, so it is skipped too.
--- The Categories page's TreeGroup: the string list in its own bordered pane, and
--- the editor for the selected string as its children.
local function stringTreeOf(scroll)
    for _, child in ipairs(scroll.children) do
        if child.type == "TreeGroup" then return child end
    end
end

--- The two halves by name, for the cases that read them that way. `list` and
--- `pane` are the SAME widget, because a TreeGroup is both: its `tree` is the
--- left pane and its children are the right.
local function stringSplit(scroll)
    local tree = stringTreeOf(scroll)
    return tree and { list = tree, pane = tree } or nil
end

--- The editor pane's controls, by the shape buildStringRow lays them out in:
--- [Enable][GLOBALNAME] on one row, then Original, New and Preview full width,
--- then Reset on a row of its own.
local function paneParts(pane)
    local kids = pane.children
    return {
        enable  = kids[1].children[1],
        caption = kids[1].children[2],
        orig    = kids[2],
        new     = kids[3],
        preview = kids[4],
        -- kids[5] is the spacer that holds Reset off the fields it undoes.
        reset   = kids[6].children[1],
    }
end

local ctx = _G.PC_TEST
local t      = ctx.t
local test   = ctx.test
local inst   = ctx.loadAddon()
local NS     = inst.NS
local addon  = inst.addon
local env    = inst.env
local Schema = NS.Schema
local L      = NS.L

local fixture      = dofile(ctx.root .. "/tests/panel_fixture.lua")(NS)
local panelFrame   = fixture.panelFrame
local widgetsSince = fixture.widgetsSince
local byLabel      = fixture.byLabel
local tabButtons   = fixture.tabButtons
local sortedNames  = fixture.sortedNames

-- test_panel.lua's strip case showed the Categories page before these cases
-- ran; this suite has an instance of its own, so it shows the page here. The
-- first case below re-renders it the way a tab click does.
local categoriesPanel = panelFrame(env, "Categories")
categoriesPanel:Show()

local lootWidgets, lootScroll, lootBlock

-- The SECONDARY strip's buttons, in strip order, off the library's own ledger.
-- Like the primary strip's they are plain Blizzard frames, so env._widgets never
-- sees them; unlike the primary strip's they live inside the scroll.
--- The tree's rows for the page's current category, in the order offered.
local function listEntries(pageKey)
    local tree = stringTreeOf(NS.Helpers.__panelFor(pageKey).scroll)
    return (tree and tree.tree) or {}
end

--- Their labels, in order.
local function listNames(pageKey)
    local names = {}
    for i, row in ipairs(listEntries(pageKey)) do names[i] = row.text end
    return names
end

--- Select one, the way the widget reports a click: OnGroupSelected carrying the
--- row's `value`, which is the Blizzard GLOBALNAME.
local function selectEntry(pageKey, index)
    local tree = stringTreeOf(NS.Helpers.__panelFor(pageKey).scroll)
    tree:Fire("OnGroupSelected", tree.tree[index].value)
end

-- ---- category sub-page + per-string rows ---------------------------

test("a category tab builds a toggle, a secondary strip, and ONE string block", function()
    local mark = #env._widgets
    -- Already shown by the strip case above, so re-render it the way a tab click
    -- does rather than relying on an OnShow that will not fire twice.
    NS.Helpers.RefreshPanel(NS.Helpers.__panelFor("Categories"), true)
    lootWidgets = widgetsSince(env, mark)
    -- Off the ctx, not out of the new widgets: the ScrollFrame is created once per
    -- page and REUSED across tab switches (ClearScroll releases its children, not
    -- the container), so a re-render adds no ScrollFrame to find.
    lootScroll  = NS.Helpers.__panelFor("Categories").scroll
    lootBlock   = paneParts(stringSplit(lootScroll).pane)

    local strings = #sortedNames("Loot")

    t.truthy(byLabel(lootWidgets, "CheckBox", "Enable Loot"), "the category master toggle")
    -- The nineteen editors this tab used to stack are nineteen entries in a LIST
    -- down the left, with exactly one of them open in the pane beside it. They
    -- were a wrapping secondary strip, which at nineteen entries is five rows of
    -- buttons above the editor they select.
    t.eq(#listEntries("Categories"), strings, "one list entry per registered string")
    t.truthy(lootBlock.new, "and one editor pane beside it, not nineteen")
    t.truthy(Schema.refreshers["Loot"], "the page registered its refresher")
end)

--- The category's Enable line (PC-22): the Flow row holding the toggle and "Test this
--- category", read off the scroll the page drew into.
local function enableLine(scroll)
    for i, child in ipairs(scroll.children) do
        local kids = child.children or {}
        if child.type == "SimpleGroup" and kids[1] and kids[1].type == "CheckBox"
            and (kids[1].labelText or ""):find("^Enable ") then
            return { at = i, row = child, toggle = kids[1], test = kids[2] }
        end
    end
end

test("the category Enable stays ABOVE the tree", function()
    -- It governs every string in the category rather than the one on screen, so it
    -- must not read as part of the selected string's editor.
    local line = enableLine(lootScroll)
    local treeAt
    for i, child in ipairs(lootScroll.children) do
        if not treeAt and child.type == "TreeGroup" then treeAt = i end
    end
    t.truthy(line and line.toggle.labelText == "Enable Loot", "the category toggle is on the page")
    t.truthy(treeAt, "and so is the tree")
    t.truthy(line.at < treeAt, "with the toggle above it")
end)

-- PC-22: "Test this category" in the right half of the Enable line, the act `/pc test
-- category <name>` runs, so checking one category needs no trip to General.
--
-- red under: the toggle back at full width; the button on a line of its own; a click that
-- tests everything or the wrong category; a button grayed while only the category is off.
test("the Enable line pairs the toggle with Test this category", function()
    local line = enableLine(NS.Helpers.__panelFor("Categories").scroll)
    t.eq(line.row.layout, "Flow", "one Flow line")
    t.eq(line.toggle.relativeWidth, 0.5, "the toggle takes the honest half")
    t.truthy(line.test and line.test.type == "Button", "a button beside it")
    t.eq(line.test.text, "Test this category", "named for its act")
    t.eq(line.test.relativeWidth, NS.Helpers.BUTTON_PAIR_REL, "at BUTTON_PAIR_REL")
    t.eq(line.test.relativeWidth, 0.492, "which is 0.492")
    t.eq(#line.row.children, 2, "and nothing else on the line")

    env.GameTooltip.lines, env.GameTooltip.text = nil, nil
    line.test:Fire("OnEnter")
    t.eq(env.GameTooltip.text, "Test this category", "the tooltip title is the label")
    t.eq((env.GameTooltip.lines or {})[1],
        "Write a sample of every Loot message to the debug console. `/pc test category Loot` "
        .. "writes the same report there. With Enable Loot off, the report marks its messages as inactive.",
        "the body names the category, the console, and what off means")
end)

test("clicking Test this category reports that category to the console", function()
    local seen
    local real = addon.TestToConsole
    addon.TestToConsole = function(_, filter, quiet) seen = { filter = filter, quiet = quiet } end
    enableLine(NS.Helpers.__panelFor("Categories").scroll).test:Fire("OnClick")
    addon.TestToConsole = real
    t.truthy(seen, "the click runs TestToConsole")
    t.eq(seen.filter and seen.filter.kind, "category", "with the category filter")
    t.eq(seen.filter and seen.filter.value, "Loot", "for the tab on screen")
    t.falsy(seen.quiet, "as a report, not the picker's quiet sample")
end)

test("Test this category stays live with the category off and grays while stood down", function()
    local function line() return enableLine(NS.Helpers.__panelFor("Categories").scroll) end
    t.falsy(line().test.disabled, "live by default")

    Schema.Set("Loot.enabled", false)
    t.falsy(line().test.disabled, "still live with the category off: the report is useful then")
    Schema.Set("Loot.enabled", true)

    Schema.Set("General.enabled", false)
    t.truthy(line().test.disabled, "grayed while the addon is stood down")
    Schema.Set("General.enabled", true)
    t.falsy(line().test.disabled, "and live again when it stands up")
    lootBlock = paneParts(stringSplit(lootScroll).pane)
end)

test("the list offers the strings in the curated order", function()
    local sorted = sortedNames("Loot")
    local labels = {}
    for i, globalName in ipairs(sorted) do
        labels[i] = NS.Defaults.Loot.strings[globalName].label
    end
    t.eq(table.concat(listNames("Categories"), "|"), table.concat(labels, "|"),
        "the list is the order NS.SortedStringNames decides, shared with /pc list and /pc test")
end)

-- THE LIST IS ACEGUI'S TreeGroup, which is the widget every AceConfig options
-- window with a left nav is made of — so the bordered pane, the bar behind the
-- selected row, the row spacing and the tree pane's own scrollbar are the
-- widget's and this addon draws none of them.
--
-- It was a secondary strip (options-ui-§13) first: a strip is packed horizontally
-- and wraps, and Experience registers twenty strings — five rows of buttons above
-- the editor they select. The first attempt at a list was a hand-built column of
-- InteractiveLabels carrying the selection in the text COLOR alone, which is a
-- column of colored text and not a selector: no box, no bar, no spacing. The §13
-- deviation is recorded in docs/ARCHITECTURE.md beside the §6 one this page
-- already carries.
--
-- red under: going back to a strip or to hand-drawn labels; handing the tree rows
-- whose `value` is not the GLOBALNAME (which is what the click reports back and
-- what ctx.activeSubTab stores).
test("the tree is handed one row per string, keyed by GLOBALNAME", function()
    local sorted  = sortedNames("Loot")
    local pageCtx = NS.Helpers.__panelFor("Categories")
    local tree    = stringTreeOf(pageCtx.scroll)

    t.eq(tree.type, "TreeGroup", "the list is AceGUI's own container")
    t.eq(#tree.tree, #sorted, "one row per registered string")
    for i, row in ipairs(tree.tree) do
        t.eq(row.value, sorted[i], "row " .. i .. " is keyed by its Blizzard global")
        t.eq(row.text, NS.Defaults.Loot.strings[sorted[i]].label, "and shows the friendly label")
    end
    t.eq(tree.selected, pageCtx.activeSubTab.Loot, "the open string is the selected row")
    t.truthy(tree.treeWidth and tree.treeWidth > 175,
        "the pane is widened past AceGUI's 175 default, which clips this addon's longest label")
end)

-- THE LIST'S HOVER IS THE CHAT LINE (PC-LY, item 020's PRC-L04). AceGUI's built-in hover
-- repeated the entry's label, so it carried nothing. It is switched off, and the page draws one
-- tooltip of its own through GameTooltip: the label as the title, the GLOBALNAME in gray, and
-- Blizzard's original rendered with sample values, the way the game prints it.
--
-- red under: leaving the built-in on (two tooltips draw); a hover with no body; a leave that
-- leaves the tooltip up.
test("hovering a list entry shows its label, its GLOBALNAME and the original rendered", function()
    local tree  = stringTreeOf(NS.Helpers.__panelFor("Categories").scroll)
    local g     = sortedNames("Loot")[2]
    local tip   = env.GameTooltip
    t.eq(tree.buttonTooltips, false, "AceGUI's own label-only hover is switched off")

    -- Ka0s Default by name, so the GLOBALNAME line is today's gray: under the forever kit profile
    -- the boot wears WoW Forever, the client's default skin. Put back after the hover.
    local Skin = env.LibStub("LibKa0s-Skin-1.0")
    local source, skin = Skin:GetChoice("PrettyChat")
    Skin:SetChoice("PrettyChat", "ka0s", "ka0s")
    tip.lines, tip.text = nil, nil
    tree:Fire("OnButtonEnter", g, env.CreateFrame("Button"))
    Skin:SetChoice("PrettyChat", source, skin)
    t.eq(tip.text, NS.Defaults.Loot.strings[g].label, "the title is the entry's label")
    local lines = tip.lines or {}
    t.truthy(lines[1] and lines[1]:find(g, 1, true), "the GLOBALNAME is the second line")
    t.truthy(lines[1] and lines[1]:find(NS.Const.Color.gray, 1, true), "in gray")
    t.eq(lines[2], (NS.RenderSample(NS.OriginalFormat(addon, g))),
        "and the body is Blizzard's original, rendered")
    t.truthy(tip:IsShown(), "the tooltip is up")

    tree:Fire("OnButtonLeave", g)
    t.falsy(tip:IsShown(), "and leaving the entry takes it down")
end)

-- THE TREE FILLS THE PAGE. It asked for a height clamped to [260, 380], which is
-- a box floating in a mostly empty page on any panel taller than that — and the
-- panel is resizable, so no constant can be right.
--
-- The height cannot be computed at render time: the settings canvas has no height
-- until it has laid itself out, and the first page a reader opens is rendered
-- before that happens (the library says so at its own `replaceOnResize`, and
-- PanelMaster's page band was the same bug). So the render sets a floor and the
-- resize watcher fits it to what is actually there.
--
-- THE WATCHER IS THE ADDON'S OWN FRAME (PCS-11, options-ui-§19, anti-pattern #93).
-- It used to be a HookScript on ctx.scroll.frame, which is an AceGUI ScrollFrame
-- from the shared pool, and a HookScript can never be undone: released, that frame
-- would carry this addon's fit into whoever acquires it next. The watcher is an
-- invisible child of ctx.body, anchored over the scroll, with a SetScript of its own.
--
-- red under: dropping the watcher (the box stays at its floor forever); hooking the
-- pooled scroll frame again; re-fitting on every event rather than on a CHANGE
-- (SetHeight triggers a layout, which fires this).
test("the tree grows to fill the page when the canvas reports its height", function()
    local pageCtx = NS.Helpers.__panelFor("Categories")
    local tree    = stringTreeOf(pageCtx.scroll)
    local scrollF = pageCtx.scroll.frame
    local watch   = pageCtx.__pcFitWatch

    t.truthy(watch and watch.__scripts and watch.__scripts.OnSizeChanged,
        "no resize watcher, so the tree can never learn its height")
    t.truthy(rawequal(watch.__parent, pageCtx.body), "the watcher is a child of the panel body")
    t.falsy(rawequal(watch, scrollF), "and is not the pooled AceGUI scroll frame")

    -- Geometry the client would report once the canvas is laid out: a 600px
    -- viewport whose top is 70px above the tree (the footnote, the Enable row and
    -- their spacers).
    --
    -- SAVED AND PUT BACK, never rawset to nil: the kit's stub DEFINES GetHeight
    -- (it returns a real 0, fidelity rule 2), so clearing the key would erase that
    -- definition and leave the metatable's blanket no-op answering the FRAME for
    -- it — which is a table, and every later case that measures would die on it.
    local realH, realTop = scrollF.GetHeight, scrollF.GetTop
    local realTreeTop = rawget(tree.frame, "GetTop")
    rawset(scrollF, "GetHeight", function() return 600 end)
    rawset(scrollF, "GetTop",    function() return 1000 end)
    rawset(tree.frame, "GetTop", function() return 930 end)

    -- The pooled frame's own OnSizeChanged is the library's alone: firing it lays the
    -- scroll out and fits nothing, because nothing of this addon's hangs off it.
    local before = tree.height
    scrollF:__fire("OnSizeChanged", 800, 600)
    t.eq(tree.height, before, "the pooled scroll frame carries no fit of this addon's")

    watch:__fire("OnSizeChanged", 800, 600)
    t.eq(tree.height, math.floor((600 - 70) * 0.9),
        "the tree takes 90% of what is left under the controls above it")

    -- Counted on the TREE, not on the scroll: AceGUI's own OnSizeChanged handler
    -- lays the scroll out on every event by design.
    -- What must not repeat is OUR resize.
    local resizes = 0
    local realSetHeight = tree.SetHeight
    rawset(tree, "SetHeight", function(self, v) resizes = resizes + 1; return realSetHeight(self, v) end)
    watch:__fire("OnSizeChanged", 800, 600)
    rawset(tree, "SetHeight", realSetHeight)
    t.eq(resizes, 0, "the same geometry must be a no-op — SetHeight relayouts, which fires this hook")

    -- A canvas that reports nothing must not collapse the box.
    rawset(scrollF, "GetHeight", function() return 0 end)
    watch:__fire("OnSizeChanged", 800, 0)
    t.eq(tree.height, math.floor((600 - 70) * 0.9), "a zero height is not a height to fit to")

    rawset(scrollF, "GetHeight", realH)
    rawset(scrollF, "GetTop", realTop)
    rawset(tree.frame, "GetTop", realTreeTop)
end)

-- THE TREE MANAGES ITS OWN HEIGHT UNLESS TOLD NOT TO, and this is the one that
-- made every earlier attempt at sizing it look like it had done nothing.
--
-- AceGUI's TreeGroup ends every layout pass with
--
--     ["LayoutFinished"] = function(self, width, height)
--         if self.noAutoHeight then return end
--         self:SetHeight((height or 0) + 20)
--     end
--
-- so whatever height the page sets is OVERWRITTEN by the content's own height on
-- the next layout — the editor is about 240px, which is why the box kept coming
-- back at ~260 however carefully the fit computed 400-odd. `SetAutoAdjustHeight
-- (false)` sets `noAutoHeight`, which is AceGUI's own way of saying the host owns
-- this container's height.
--
-- red under: dropping the call. The fit still runs and still computes the right
-- number; the widget just throws it away, which is exactly the failure that
-- shipped twice.
test("the tree is told to stop managing its own height", function()
    local tree = stringTreeOf(NS.Helpers.__panelFor("Categories").scroll)
    t.eq(tree.autoAdjustHeight, false,
        "AceGUI's LayoutFinished will overwrite every height the page sets without this")
end)

-- THE RESIZE HOOK IS NOT ENOUGH, and this is the case that says why.
--
-- `ctx.scroll.frame` is anchored TOPLEFT/BOTTOMRIGHT to `ctx.body`, so it takes
-- its height when the page's chrome is anchored — which happens EARLIER in the
-- same render than the tree that hooks it. The one OnSizeChanged that mattered
-- has already fired by the time the hook exists, and on a panel nobody resizes,
-- no other ever arrives. The render-time fit cannot cover it either: AceGUI has
-- not laid the tree out yet, so its frame has no position to measure from.
--
-- So the render also schedules ONE fit for the next frame, when the layout has
-- settled. That is the pass that actually sizes the box in a live client.
--
-- red under: dropping the C_Timer.After, or scheduling it per render without the
-- change guard (every category click would then queue another resize).
test("the render schedules a fit for the frame after the layout", function()
    local pageCtx = NS.Helpers.__panelFor("Categories")
    local scrollF = pageCtx.scroll.frame

    -- Re-render with the queue empty, so what is left in it is this render's.
    env.__timers = {}
    NS.Helpers.RefreshPanel(pageCtx, true)
    t.truthy(#env.__timers > 0, "the render queued nothing to run after the layout")

    local tree = stringTreeOf(pageCtx.scroll)
    local realH, realTop = scrollF.GetHeight, scrollF.GetTop
    local realTreeTop = rawget(tree.frame, "GetTop")
    rawset(scrollF, "GetHeight", function() return 600 end)
    rawset(scrollF, "GetTop",    function() return 1000 end)
    rawset(tree.frame, "GetTop", function() return 930 end)

    env.__fireTimers()
    t.eq(tree.height, math.floor((600 - 70) * 0.9),
        "the scheduled pass is what sizes the box on a panel nobody resizes")

    rawset(scrollF, "GetHeight", realH)
    rawset(scrollF, "GetTop", realTop)
    rawset(tree.frame, "GetTop", realTreeTop)
end)

test("selecting a row swaps the editor beside it", function()
    -- The selection is the HOST's state — ctx.activeSubTab, a table keyed by the
    -- primary tab. Dies if the key stops being per-category, or if the handler
    -- stops re-rendering.
    local pageCtx = NS.Helpers.__panelFor("Categories")
    local sorted  = sortedNames("Loot")
    selectEntry("Categories", 2)

    t.eq(pageCtx.activeSubTab.Loot, sorted[2], "the pointer moved to the second string")
    local caption = paneParts(stringSplit(pageCtx.scroll).pane).caption
    t.truthy(caption.text:find(sorted[2], 1, true), "and the pane beside it is that string's")

    -- Back to the first, which is what every case below reads.
    selectEntry("Categories", 1)
    lootScroll = pageCtx.scroll
    lootBlock  = paneParts(stringSplit(lootScroll).pane)
    t.eq(pageCtx.activeSubTab.Loot, sorted[1], "and back again")
end)

test("the string you were on is remembered per category, and heals when stale", function()
    local fresh = ctx.loadAddon()
    panelFrame(fresh.env, "Categories"):Show()
    local pageCtx = fresh.NS.Helpers.__panelFor("Categories")
    local lootSorted = fresh.NS.SortedStringNames("Loot")

    -- Move to Loot's third string, leave for Money, come back.
    -- The FRESH instance's list, not the suite-wide one: `listEntries` reads the
    -- module-level NS, and clicking there would move the page every case below
    -- reads. That is what it did on the first attempt at this rewrite.
    local freshTree = stringTreeOf(pageCtx.scroll)
    freshTree:Fire("OnGroupSelected", freshTree.tree[3].value)
    t.eq(pageCtx.activeSubTab.Loot, lootSorted[3], "the pointer moved")
    for _, b in ipairs(pageCtx.__tabLayout.buttons) do
        if b.text == "Money" then b:FireScript("OnClick") end
    end
    t.eq(pageCtx.activeTab, "Money", "the primary strip moved")
    for _, b in ipairs(pageCtx.__tabLayout.buttons) do
        if b.text == "Loot" then b:FireScript("OnClick") end
    end
    t.eq(pageCtx.activeSubTab.Loot, lootSorted[3],
        "and Loot came back to the string it was left on")
    t.truthy(pageCtx.activeSubTab.Money, "Money kept a pointer of its own")

    -- A pointer at a string that no longer exists renders an empty tab under a
    -- strip, so it heals to the first rather than being trusted.
    pageCtx.activeSubTab.Loot = "PRETTYCHAT_NO_SUCH_GLOBAL"
    fresh.NS.Helpers.RefreshPanel(pageCtx, true)
    t.eq(pageCtx.activeSubTab.Loot, lootSorted[1], "a stale pointer heals to the first string")
end)

test("the editor pane is Enable+name, then Original / New / Preview, then Reset", function()
    -- The order is the reading order: what this string IS, what Blizzard says,
    -- what you say instead, what that comes out as, and the way back. Reset moved
    -- to the FOOT of the pane — it used to sit level with the read-only Original
    -- box, which put a destructive act beside the one control that cannot change.
    -- red under: reordering the pane, or making Original or Preview editable.
    local block = lootBlock

    t.eq(block.enable.type,  "CheckBox", "the tick")
    t.eq(block.caption.type, "Label",    "the GLOBALNAME beside it")
    t.eq(block.orig.type,    "EditBox",  "Original")
    t.eq(block.new.type,     "EditBox",  "New")
    t.eq(block.preview.type, "EditBox",  "Preview")
    t.eq(block.reset.type,   "Button",   "and Reset at the foot")

    t.truthy(block.orig.fullWidth,    "Original spans the pane")
    t.truthy(block.new.fullWidth,     "so does New")
    t.truthy(block.preview.fullWidth, "and Preview")
    t.truthy(block.orig.disabled,     "Original is read-only")
    t.truthy(block.preview.disabled,  "Preview is read-only")
    t.falsy(block.new.disabled,       "New is editable while the string is enabled")

    -- The container itself: one TreeGroup, full width, with a height it had to be
    -- told (a TreeGroup inside a scroll has no natural one).
    local tree = stringTreeOf(lootScroll)
    t.truthy(tree.fullWidth, "the tree spans the page")
    t.truthy((tree.height or 0) >= 260, "and is tall enough for the editor beside it")
end)

test("the read-only Original row shows this client's snapshot, or degrades without it", function()
    -- PC-R-04: the Original box and `/pc test`'s Original line answer the same
    -- question and used to read different sources — the box read the shipped
    -- GlobalStrings/ dump (a build artifact of one client patch), the slash verb
    -- read the OnEnable snapshot of what THIS client loaded. Both go through
    -- NS.OriginalFormat now. The harness seeds every registered global as
    -- "ORIG:<NAME>" before OnEnable, so that is what the box must show.
    local sorted = sortedNames("Loot")
    local first = sorted[1]
    local orig = lootBlock.orig

    t.eq(addon.originalStrings[first], "ORIG:" .. first, "the snapshot holds this client's value")
    t.eq(orig.text, (addon.originalStrings[first]:gsub("|", "||")),
        "the snapshot is what the box shows, pipe-doubled")
    -- "ORIG:<NAME>" is a sentinel only tests/loader.lua's seeding produces, so
    -- the assertion above cannot pass by reading anything else. And the dump the
    -- box used to read is not even loaded now — PrettyChat.toc dropped the 26
    -- chunks once nothing in the addon read them (PC-R-05).
    t.nilv(NS.GlobalStrings, "the shipped GlobalStrings/ dump is not loaded at all")

    -- Degradation: a string registered since the last /reload has no snapshot
    -- entry and no live global — the load-time-snapshot limitation ARCHITECTURE
    -- records. The box shows the localized placeholder rather than nil.
    local fresh = ctx.loadAddon()
    local LATE = "PRETTYCHAT_REGISTERED_AFTER_SNAPSHOT"
    fresh.NS.Defaults.Loot.strings[LATE] =
        { label = "Registered after the snapshot", default = "a format with no conversions" }
    -- NS.Defaults is static in the game, so NS.SortedStringNames caches each
    -- category's order at file load (PRETTYCHAT-R-09). This case adds a string
    -- AFTER load, which the game never does, so it hands the fresh instance an
    -- uncached order that sees the addition.
    fresh.NS.SortedStringNames = function(category)
        local names = {}
        for name in pairs(fresh.NS.Defaults[category].strings) do names[#names + 1] = name end
        table.sort(names)
        return names
    end
    t.nilv(fresh.addon.originalStrings[LATE], "the snapshot never saw it")
    t.nilv(fresh.env[LATE], "and no live global carries it either")

    panelFrame(fresh.env, "Categories"):Show()
    -- Its own LIST ENTRY now rather than its own block in a stack, so the entry
    -- has to be clicked before the editor exists to read.
    local pageCtx = fresh.NS.Helpers.__panelFor("Categories")
    local lateLabel = fresh.NS.Defaults.Loot.strings[LATE].label
    local lateTree = stringTreeOf(pageCtx.scroll)
    for _, row in ipairs(lateTree.tree) do
        if row.text == lateLabel then lateTree:Fire("OnGroupSelected", row.value) end
    end
    t.eq(pageCtx.activeSubTab.Loot, LATE, "the late registration was offered as its own entry")
    local lateOrig = paneParts(stringSplit(pageCtx.scroll).pane).orig
    t.eq(lateOrig.text, L["(original not available)"], "the placeholder is shown instead")
end)

test("the per-string checkbox writes the string's enable path", function()
    local sorted = sortedNames("Loot")
    local globalName = sorted[1]
    local enable = lootBlock.enable

    enable:Fire("OnValueChanged", false)
    t.eq(Schema.Get("Loot." .. globalName .. ".enabled"), false, "the DB took the write")
    t.eq(env[globalName], "ORIG:" .. globalName, "and the Blizzard original was restored")

    enable:Fire("OnValueChanged", true)
    t.eq(env[globalName], Schema.Get("Loot." .. globalName .. ".format"),
        "re-enabling re-applies the override")
end)

test("the New edit box unescapes || to | before storing", function()
    -- The panel shows `||` for a literal pipe (the same convention /pc set
    -- accepts), so the stored format must be the single-pipe form.
    local sorted = sortedNames("Loot")
    local globalName = sorted[1]
    local newInput = lootBlock.new

    newInput:Fire("OnEnterPressed", "||cffff0000Custom||")
    t.eq(Schema.Get("Loot." .. globalName .. ".format"), "|cffff0000Custom|",
        "doubled pipes collapse to literal pipes on the way in")
    t.eq(newInput.text, "||cffff0000Custom||",
        "and the refresh re-doubles them for display")
end)

-- red under: the unparenthesized gsub, which passes 3 arguments
test("the New box hands Schema.Set exactly (path, value)", function()
    -- gsub returns (string, count); left bare as the last argument, the count
    -- rides into Schema.Set's third slot, which is instanceId (PC-R-10 class).
    -- The spy records without forwarding, so the write gate never sees the
    -- value and the case asserts only what the box passes.
    local realSet = NS.Schema.Set
    local argc, gotPath, gotValue
    NS.Schema.Set = function(...)
        argc = select("#", ...)
        gotPath, gotValue = ...
    end
    local ok, err = pcall(lootBlock.new.Fire, lootBlock.new, "OnEnterPressed", "A||B %s")
    NS.Schema.Set = realSet
    assert(ok, err)
    t.eq(argc, 2, "Schema.Set receives exactly two arguments")
    t.eq(gotPath, "Loot." .. sortedNames("Loot")[1] .. ".format", "the string's format path")
    t.eq(gotValue, "A|B %s", "and the unescaped value")
end)

-- red under: refusedBySignature without its blank-format rule (the box stored "")
test("a cleared New box committed with Enter stores nothing (PC-R-02)", function()
    local path = "Loot." .. sortedNames("Loot")[1] .. ".format"
    lootBlock.new:Fire("OnEnterPressed", "CUSTOM")
    t.eq(Schema.Get(path), "CUSTOM", "a custom format is stored first")
    local before = addon.db.profile.categories.Loot.strings[sortedNames("Loot")[1]]
    lootBlock.new:Fire("OnEnterPressed", "")
    t.eq(Schema.Get(path), "CUSTOM", "the cleared box did not overwrite it")
    t.eq(addon.db.profile.categories.Loot.strings[sortedNames("Loot")[1]], before,
        "db.profile is unchanged")
    t.eq(lootBlock.new.text, "CUSTOM", "and the refresh snaps the box back to what is stored")
    addon:ResetAll()
end)

test("the Preview box renders the live format with sample arguments", function()
    -- Driven on a string whose SHIPPED DEFAULT carries the two conversions this
    -- case types in, rather than on whatever sorts first: the write gate
    -- (PC-R-01) refuses a format asking for more than the default supplies, and
    -- the Loot list opens on BATTLE_PET_LOOT_RECEIVED, which — like Blizzard's own
    -- string — takes no arguments at all.
    local pageCtx = NS.Helpers.__panelFor("Categories")
    local sorted  = sortedNames("Loot")
    local index
    for i, globalName in ipairs(sorted) do
        local seq = NS.ConversionSequence(NS.Defaults.Loot.strings[globalName].default)
        if seq.n == 2 and seq[1] == "string" and seq[2] == "int" then index = i break end
    end
    t.truthy(index, "the Loot page offers a `%s x%d` string to preview")

    selectEntry("Categories", index)
    local block   = paneParts(stringSplit(pageCtx.scroll).pane)
    local preview = block.preview

    -- red under: a Preview that follows the text being typed. It shows the stored format until Enter
    -- or Okay, as the README says (TS-1 of docs/test-sim/2026-12-31-2/).
    local storedSample = preview.text
    block.new:SetText("You got %s x%d")
    block.new:Fire("OnTextChanged", "You got %s x%d")
    t.eq(preview.text, storedSample, "text not yet stored leaves the Preview alone")

    block.new:Fire("OnEnterPressed", "You got %s x%d")
    t.eq(preview.text, NS.RenderSample("You got %s x%d"), "preview matches the shared renderer")
    t.eq(preview.text, "You got |cff1eff00Sample|r x42", "with the documented placeholder values")

    -- Back to the first row, which is the block every case below reads.
    addon:ResetAll()
    selectEntry("Categories", 1)
    lootScroll = pageCtx.scroll
    lootBlock  = paneParts(stringSplit(lootScroll).pane)
end)

test("the Preview of a skill-up line shows the skill name in the format's color (TS-1 of 2026-12-14)", function()
    -- red under: the Preview calling NS.RenderSample without the string's global name, which
    -- renders the plain-text skill slot in link green (`|cfff6b26b|cff1eff00Sample|r`).
    local pageCtx = NS.Helpers.__panelFor("Categories")
    pageCtx.activeTab = "Tradeskill"
    NS.Helpers.RefreshPanel(pageCtx, true)
    local index
    for i, globalName in ipairs(sortedNames("Tradeskill")) do
        if globalName == "SKILL_RANK_UP" then index = i break end
    end
    t.truthy(index, "the Tradeskill page lists Skill Up")
    selectEntry("Categories", index)
    local text = paneParts(stringSplit(pageCtx.scroll).pane).preview.text or ""

    -- Back to Loot's first row, which is the block every case below reads. Restored
    -- before asserting, so a red run here does not cascade into the cases after it.
    pageCtx.activeTab = "Loot"
    NS.Helpers.RefreshPanel(pageCtx, true)
    selectEntry("Categories", 1)
    lootScroll = pageCtx.scroll
    lootBlock  = paneParts(stringSplit(lootScroll).pane)

    t.truthy(text:find("|cfff6b26bSample|cffffffff", 1, true),
        "the skill name previews in the default's orange: " .. text)
    t.falsy(text:find("|cff1eff00", 1, true), "and not in link green")
end)

test("the Preview box surfaces an unrenderable format instead of blanking", function()
    -- Seeded into the DB rather than typed into the box: the write gate (PC-R-01)
    -- refuses `%y` now, and a refused write leaves the default in place — so
    -- driving this through the box would assert on a perfectly renderable string
    -- and pass without ever exercising the error path. What is still reachable is
    -- a value stored BEFORE the gate, and the refusal itself calls
    -- NotifyPanelChange, which is the same refresh this fires.
    local globalName = sortedNames("Loot")[1]
    local catDB = addon:EnsureCategoryDB("Loot")
    catDB.strings = catDB.strings or {}
    catDB.strings[globalName] = "%y"
    NS.Schema.NotifyPanelChange("Loot")

    local preview = lootBlock.preview
    t.truthy((preview.text or ""):find("invalid", 1, true),
        "the format error is shown in the preview box")
    addon:ResetAll()
end)

test("the per-string Reset button restores both dimensions", function()
    local sorted = sortedNames("Loot")
    local globalName = sorted[1]
    local block = lootBlock

    block.enable:Fire("OnValueChanged", false)
    block.new:Fire("OnEnterPressed", "CUSTOM")
    block.reset:Fire("OnClick")

    t.truthy(addon:IsStringEnabled("Loot", globalName), "reset re-enables the string")
    t.eq(Schema.Get("Loot." .. globalName .. ".format"),
        NS.Defaults.Loot.strings[globalName].default, "and restores the default format")
    t.eq(block.enable.value, true, "the checkbox re-syncs")
    t.eq(block.new.text,
        NS.Defaults.Loot.strings[globalName].default:gsub("|", "||"),
        "the New box re-syncs, pipe-doubled")
end)

test("disabling the category grays the per-string controls", function()
    -- The open page is REDRAWN by a category Enable write too (PC-21: its tab is grayed), so
    -- each read takes the editor and the checkbox on screen now rather than the ones drawn before.
    local function block() return paneParts(stringSplit(lootScroll).pane) end
    local mark = #env._widgets
    byLabel(lootWidgets, "CheckBox", "Enable Loot"):Fire("OnValueChanged", false)
    t.truthy(block().enable.disabled, "the per-string Enable box grays out")
    t.truthy(block().new.disabled, "the New format box grays out")

    byLabel(widgetsSince(env, mark), "CheckBox", "Enable Loot"):Fire("OnValueChanged", true)
    t.falsy(block().enable.disabled, "re-enabling restores them")
    t.falsy(block().new.disabled, "including the format box")
    lootBlock = block()
end)

test("a master-toggle change refreshes every built page, not just its own", function()
    -- NotifyPanelChange(nil/"General") fans out to all refreshers because
    -- per-string disabled state depends on the master switch.
    -- The open page is REDRAWN by a master write too (PC-20: the gate notice comes and
    -- goes), so each read takes the editor on screen now rather than the one drawn before.
    local function block() return paneParts(stringSplit(lootScroll).pane) end
    Schema.Set("General.enabled", false)
    t.truthy(block().enable.disabled,
        "the Loot page grayed out from a General-page write")
    Schema.Set("General.enabled", true)
    t.falsy(block().enable.disabled, "and came back")
    lootBlock = block()
end)

test("a slash-command write re-syncs the open panel", function()
    -- The panel and /pc share one write path, so either surface updates the other.
    local sorted = sortedNames("Loot")
    local globalName = sorted[1]

    NS.Schema.Set("Loot." .. globalName .. ".format", "FROM SLASH")
    t.eq(lootBlock.new.text, "FROM SLASH",
        "the New box shows the value the slash command stored")
    addon:ResetAll()
end)

test("no per-string enable tooltip carries a second-category note", function()
    -- PRETTYCHAT-R-02: no global is registered twice any more, so the in-page
    -- cross-registration warning (a gray paragraph naming the other category)
    -- has nothing to warn about and is gone.
    local sorted = sortedNames("Loot")
    local pageCtx = NS.Helpers.__panelFor("Categories")
    for index = 1, #sorted do
        selectEntry("Categories", index)
        local block = paneParts(stringSplit(pageCtx.scroll).pane)
        env.GameTooltip.lines = nil
        block.enable:Fire("OnEnter")
        local joined = table.concat(env.GameTooltip.lines or {}, "\n")
        t.truthy(joined:find("Show this message in the format below", 1, true), "the enable tooltip rendered")
        t.falsy(joined:find("Blizzard global", 1, true), sorted[index] .. " carries no shared-global note")
        t.falsy(joined:find("Tradeskill", 1, true), sorted[index] .. " names no other category")
    end
end)

-- ---- the gate notice (PC-20, issue #20) ----------------------------------------
--
-- Drawn only while a master gate is closed, in the warning color, as the first thing on
-- the page. Each case takes a fresh instance, so a gate it closes cannot leak into the
-- shared page the cases above read.

local GATE_NOTES = {
    disabled    = "Messages are not rewritten while Enable PrettyChat is off (General > Master controls).",
    never       = "Messages are not rewritten while General visibility is Never (General > Master controls).",
    inCombat    = "Messages are rewritten only in combat, because General visibility is Only in combat (General > Master controls).",
    outOfCombat = "Messages are rewritten only out of combat, because General visibility is Only out of combat (General > Master controls).",
}

--- A fresh instance with its Categories page shown, and a reader for the page's labels.
local function gatePage()
    local g = ctx.loadAddon()
    local f = dofile(ctx.root .. "/tests/panel_fixture.lua")(g.NS)
    local frame = f.panelFrame(g.env, "Categories")
    frame:Show()
    local function labels()
        local out = {}
        for _, child in ipairs(g.NS.Helpers.__panelFor("Categories").scroll.children) do
            if child.type == "Label" and child.text then out[#out + 1] = child.text end
        end
        return out
    end
    return g, frame, labels
end

--- The page's label carrying "Master controls", or nil.
local function noticeOf(labels)
    for _, text in ipairs(labels()) do
        if text:find("Master controls", 1, true) then return text end
    end
end

test("the gate notice is left out while both master gates are open", function()
    -- red under: the static footnote item 020 drew on every tab whatever the gates said.
    local g, _, labels = gatePage()
    t.truthy(g.addon:IsAddonEnabled(), "a fresh profile has the addon on")
    t.eq(g.addon:GetVisibility(), "always", "and visibility Always")
    t.falsy(noticeOf(labels), "so the page carries no gate notice")
end)

test("each closed gate draws its own notice, first on the page and in the warning color", function()
    -- red under: a notice for a gate that is open, a combat mode worded as off, the note gray
    -- kept, or the notice drawn under the controls rather than above them.
    local cases = {
        { path = "General.enabled",    value = false,         key = "disabled" },
        { path = "General.visibility", value = "never",       key = "never" },
        { path = "General.visibility", value = "inCombat",    key = "inCombat" },
        { path = "General.visibility", value = "outOfCombat", key = "outOfCombat" },
    }
    for _, case in ipairs(cases) do
        local g, _, labels = gatePage()
        g.NS.Schema.Set(case.path, case.value)
        local first = labels()[1]
        t.truthy(first and first:find(g.NS.L[GATE_NOTES[case.key]], 1, true),
            case.key .. ": the notice is the first thing on the page: " .. tostring(first))
        t.truthy(first:find(g.NS.PanelEscape("pc.warn"), 1, true), case.key .. ": in the warning color")
        t.falsy(first:find(g.NS.PanelEscape("pc.note"), 1, true), case.key .. ": not the note gray")
        g.NS.Schema.Set(case.path, case.path == "General.enabled" and true or "always")
        t.falsy(noticeOf(labels), case.key .. ": and it goes when the gate opens again")
    end
end)

test("Enable off wins over a closed visibility in the notice's words", function()
    local g, _, labels = gatePage()
    g.NS.Schema.Set("General.visibility", "never")
    g.NS.Schema.Set("General.enabled", false)
    local notices = 0
    for _, text in ipairs(labels()) do
        if text:find("Master controls", 1, true) then notices = notices + 1 end
    end
    t.eq(notices, 1, "one notice, never two")
    t.truthy(noticeOf(labels):find(GATE_NOTES.disabled, 1, true), "and it names Enable PrettyChat")
end)

test("the warning color is the skin's sem.warn, orange on Ka0s Default", function()
    local g = ctx.loadAddon()
    t.eq(g.NS.SKIN_TOKENS["pc.warn"].follow, "sem.warn", "pc.warn follows the library's warning role")
    t.eq(g.NS.SKIN_FALLBACK["pc.warn"][1], 1, "its Ka0s Default copy is sem.warn's orange")
    t.eq(g.NS.SKIN_FALLBACK["pc.warn"][2], 0.5)
    t.eq(g.NS.SKIN_FALLBACK["pc.warn"][3], 0)
end)

test("a gate write while the page is hidden redraws it on its next show, not before", function()
    -- red under: no mark (the notice missing until a tab click), or a hidden page redrawn on
    -- the write. The library's dirty flag is what SetRenderer's OnShow honors.
    local g, frame, labels = gatePage()
    local mark = #g.env._widgets
    frame:Hide()
    g.NS.Schema.Set("General.visibility", "inCombat")
    t.eq(#g.env._widgets, mark, "nothing is drawn while the page is off screen")
    frame:Show()
    t.truthy(noticeOf(labels), "and the next show draws the notice")
end)

test("a General write that moves no gate leaves the page alone", function()
    -- red under: every addon-wide notify (the console toggle, a profile event with the same
    -- gates) rebuilding the page, which would reset a scroll for nothing.
    local g = gatePage()
    local mark = #g.env._widgets
    g.NS.Schema.NotifyPanelChange("General")
    g.NS.Schema.NotifyPanelChange()
    t.eq(#g.env._widgets, mark, "no widget was acquired: the page was not redrawn")
end)

test("the notice stands one row gap off the controls under it, and no note sits flush", function()
    -- LibKa0s#127 (kit revision 72's flushNotes): a note on a host-drawn control gets ROW_VSPACER
    -- under it, once. The library records the spacers it makes; this mock's LibStub is a builder
    -- the kit cannot read, so the predicate is handed over. red under: the gap dropped (a flush
    -- note), or a hand AddSpacer kept beside TextRow's gapBelow (two spacers, 16 px).
    local g = gatePage()
    g.NS.Schema.Set("General.enabled", false)
    local scroll = g.NS.Helpers.__panelFor("Categories").scroll
    local isSpacer = g.env.LibStub("LibKa0s-Options-1.0").__isSpacer
    t.eq(#ctx.flushNotes(scroll, nil, isSpacer), 0, "no note sits flush on the control below it")
    local kids, at = scroll.children, nil
    for i, child in ipairs(kids) do
        if child.type == "Label" and child.text and child.text:find("Master controls", 1, true) then at = i break end
    end
    t.truthy(at, "the notice is on the page")
    t.truthy(isSpacer(kids[at + 1]), "a library spacer follows it")
    t.eq(kids[at + 1].height, g.NS.Helpers.ROW_VSPACER, "one row gap tall")
    t.falsy(isSpacer(kids[at + 2]), "and only one")
end)

-- ---- PC-21: a disabled category's tab is grayed ------------------------------------
--
-- The strip's `muted` (LibKa0s OptionsTabs minor 19): the library dims the label after it is
-- measured (its own suite, test_options_tabs_muted.lua, pins the font and the alpha; this mock's
-- FontString is inert). This suite pins the host's half: the flag it hands the strip, the raw label
-- beside it, and when the strip is drawn again.

--- A fresh Categories page whose strip specs are recorded: `last()` answers name -> the tab spec
--- of the most recent draw, and `draws()` how many draws there were.
local function mutedPage()
    local g, frame = gatePage()
    local H = g.NS.Helpers
    local real, specs = H.TabStrip, {}
    H.TabStrip = function(c, spec)
        specs[#specs + 1] = spec
        return real(c, spec)
    end
    -- Redrawn once under the spy, the way a tab click draws it.
    H.RefreshPanel(H.__panelFor("Categories"), true)
    local function last()
        local out = {}
        for _, tab in ipairs((specs[#specs] or {}).tabs or {}) do out[tab.key] = tab end
        return out
    end
    return g, frame, last, function() return #specs end
end

test("PC-21: every tab is plain while every category is on", function()
    local _, _, last = mutedPage()
    local n = 0
    for name, tab in pairs(last()) do
        n = n + 1
        t.eq(tab.muted, false, name .. " is not muted")
        t.eq(tab.label, name == "Misc" and "Discoveries" or name, name .. " keeps its plain label, no color escape")
    end
    t.eq(n, 8, "all eight tabs")
end)

test("PC-21: a category's Enable write grays its tab on the open page, and on again restores it", function()
    -- red under: the plain `label = name` strip, or a strip that redraws only on a tab click.
    local g, _, last, draws = mutedPage()
    local before = draws()
    g.NS.Schema.Set("Honor.enabled", false)
    t.eq(draws(), before + 1, "the write redrew the strip once")
    local tabs = last()
    t.eq(tabs.Honor.muted, true, "Honor's tab is muted at once")
    t.eq(tabs.Honor.label, "Honor", "with its label unchanged")
    for name, tab in pairs(tabs) do
        if name ~= "Honor" then t.eq(tab.muted, false, name .. " stays plain") end
    end
    t.eq(g.NS.Helpers.__panelFor("Categories").activeTab, "Loot", "and the page stays on Loot")
    g.NS.Schema.Set("Honor.enabled", true)
    t.eq(last().Honor.muted, false, "on again, Honor is plain")
end)

test("PC-21: muting the selected tab keeps it selected and keeps the string on screen", function()
    -- red under: a redraw that loses ctx.activeTab or the activeSubTab selection.
    local g, _, last = mutedPage()
    local pc = g.NS.Helpers.__panelFor("Categories")
    local tree = stringTreeOf(pc.scroll)
    local second = tree.tree[2].value
    tree:Fire("OnGroupSelected", second)
    t.eq(pc.activeSubTab.Loot, second, "the second Loot string is on screen")
    g.NS.Schema.Set("Loot.enabled", false)
    t.eq(pc.activeTab, "Loot", "Loot is still the selected tab")
    t.eq(last().Loot.muted, true, "and it is muted")
    t.eq(pc.activeSubTab.Loot, second, "the same string is still selected")
    t.truthy(paneParts(stringSplit(pc.scroll).pane).new, "and its editor is drawn")
end)

test("PC-21: a write while the page is hidden grays the tab on its next show", function()
    local g, frame, last, draws = mutedPage()
    local before = draws()
    frame:Hide()
    g.NS.Schema.Set("Misc.enabled", false)
    t.eq(draws(), before, "nothing is drawn while the page is off screen")
    frame:Show()
    t.eq(last().Misc.muted, true, "and the next show draws Misc muted")
end)

test("PC-21: a category reset restores its tab", function()
    -- `/pc reset <cat>` and the page's Defaults go through Schema.ResetRows, which notifies the
    -- one category; the redraw has to follow that path too, not only Schema.Set.
    local g, _, last = mutedPage()
    g.NS.Schema.Set("Money.enabled", false)
    t.eq(last().Money.muted, true, "Money muted")
    g.NS.Schema.ResetRows(g.NS.Schema.RowsByCategory("Money"), "Money")
    t.eq(last().Money.muted, false, "and plain again after the reset")
end)

test("PC-21: a string or format write leaves the strip alone", function()
    -- red under: a category notify that redraws the page whatever moved.
    local g, _, _, draws = mutedPage()
    local name = g.NS.SortedStringNames("Loot")[1]
    local before = draws()
    g.NS.Schema.Set("Loot." .. name .. ".enabled", false)
    t.eq(draws(), before, "the strip was not redrawn")
end)

-- ---- item 020's words on this page (PRC-L07/L08/L09/L13/L14) --------------------
--
-- Wording and widths only: no row moved, and no key, default or behavior changed (the
-- pinned-snapshot case in tests/test_schema.lua). One vocabulary, "rewrite", and every
-- tooltip title equal to its control's label.

--- Hover a widget the way AttachTooltip wires it, and read back what GameTooltip shows.
local function hover(widget)
    env.GameTooltip.lines, env.GameTooltip.text = nil, nil
    widget:Fire("OnEnter")
    return env.GameTooltip.text, (env.GameTooltip.lines or {})[1]
end

test("the editor's controls say what they do, and their tooltip titles match", function()
    local block = paneParts(stringSplit(NS.Helpers.__panelFor("Categories").scroll).pane)
    t.eq(block.enable.labelText, "Rewrite this message", "the per-string checkbox names its act")
    t.eq(block.enable.relativeWidth, 0.5, "the tick takes half the line")
    t.eq(block.caption.relativeWidth, 0.5, "and the GLOBALNAME caption the other half")
    local title, body = hover(block.enable)
    t.eq(title, "Rewrite this message", "the tick's tooltip title is its label")
    t.eq(body, "Show this message in the format below. While it is off, Blizzard's original wording is used. "
        .. "Default: on. Needs Enable Loot.",
        "its body gives the default and ends on the category switch it needs")
    t.eq((hover(block.orig)), "Original", "Original's tooltip title is its label")
    title, body = hover(block.new)
    t.eq(title, "New", "New's tooltip title is its label")
    t.eq(body, "Your format for this message. Press Enter or click Okay to store it. "
        .. "Type `||` for a literal `|` (color codes use this). "
        .. "Default: PrettyChat's own format. Needs Rewrite this message.",
        "New's body says how to save, gives the default and ends on the tick it needs")
    title, body = hover(block.preview)
    t.eq(title, "Preview", "Preview keeps its label")
    t.eq(body, "Your rewritten format, rendered with sample values. Hover the entry in the list to "
        .. "see Blizzard's original rendered the same way.", "and says what it renders")
    t.eq(block.reset.text, "Reset message", "the per-string reset names its object")
    title, body = hover(block.reset)
    t.eq(title, "Reset message", "and its tooltip title matches")
    t.eq(body, "Put this message back to PrettyChat's own format, and tick Rewrite this message again.",
        "and its body names both things it puts back")
    t.eq(block.reset.relativeWidth, 0.4, "at the same 40% width")
end)

test("the category toggle's tooltip says what off means", function()
    t.eq(Schema.FindByPath("Loot.enabled").tooltip,
        "Rewrite Loot messages. While it is off, every Loot message uses Blizzard's original wording, "
        .. "whatever the switches below say. Default: on. Needs Enable PrettyChat (General > Master controls).",
        "both placeholders take the category, and it ends on the master switch and where it lives")
end)

-- A dependent row never sits live while its parent is off (options-ui-§32; settings review
-- 2026-12-30, D-3): the switch says it needs Enable PrettyChat, and the editor under it was gray already.
-- red under: a category row with no disabledIf.
test("a category's Enable grays with the addon, and /pc set still writes it", function()
    local g = gatePage()
    local S = g.NS.Schema
    local function toggle() return enableLine(g.NS.Helpers.__panelFor("Categories").scroll).toggle end
    t.falsy(toggle().disabled, "live while the addon is on")
    S.Set("Loot.enabled", false)
    t.falsy(toggle().disabled, "and live while only its own category is off, or it could not be turned on")
    S.Set("Loot.enabled", true)
    S.Set("General.visibility", "never")
    t.falsy(toggle().disabled, "General visibility does not gray it")
    S.Set("General.visibility", "always")
    S.Set("General.enabled", false)
    t.truthy(toggle().disabled, "gray while Enable PrettyChat is off")
    g.addon:OnSlashCommand("set Loot.enabled false")
    t.eq(S.Get("Loot.enabled"), false, "/pc set writes it all the same")
    t.truthy(toggle().disabled, "and the box stays gray")
    S.Set("General.enabled", true)
    t.falsy(toggle().disabled, "live again with the addon")
end)

test("every category tab carries a tooltip naming what it covers", function()
    local want = {
        Loot = "Item pickups, your own and group loot, bonus rolls, refunds. Crafted items are "
            .. "under Tradeskill.",
        Currency = "Currency gained and lost. Currency refunds are under Loot.",
        Money = "Gold looted, split, refunded or rewarded.",
        Reputation = "Faction standing going up and down.",
        Experience = "XP from kills and quests, by rest state, solo, group or raid. Quest-reward and "
            .. "exploration XP lines are under Discoveries.",
        Honor = "Honor you earn.",
        Tradeskill = "Professions: crafting (yours and others'), opening locks, skill-ups, and recipes "
            .. "learned or discovered.",
        Discoveries = "Quest-reward XP, zones explored, spells and abilities learned, and collection adds "
            .. "(mounts, pets, toys, heirlooms, appearances, campsites). In commands this category is called Misc.",
    }
    local n = 0
    for _, b in ipairs(tabButtons("Categories")) do
        n = n + 1
        t.truthy(want[b.text], "tab " .. tostring(b.text) .. " is a label the page is meant to show")
        t.eq(b.__ka0sTabTip, want[b.text], tostring(b.text) .. "'s tooltip")
    end
    t.eq(n, 8, "all eight tabs")
end)

-- The Misc category reads Discoveries on screen and stays Misc in the commands and the saved
-- settings (settings review 2026-12-30, D-4; options-ui-§31 rules out a catch-all tab name).
-- red under: the raw key drawn as the label, or a path that moved with the name.
test("the Misc category reads Discoveries on the page, and commands keep Misc", function()
    t.eq(Schema.CategoryLabel("Misc"), "Discoveries", "the one category with a name of its own")
    t.eq(Schema.CategoryLabel("Loot"), "Loot", "every other category shows its key")
    local row = Schema.FindByPath("Misc.enabled")
    t.eq(row.label, "Enable Discoveries", "the switch reads the same name, at the same path")
    t.truthy(row.tooltip:find("Rewrite Discoveries messages", 1, true), "and so does its tooltip")

    local g = gatePage()
    local pc = g.NS.Helpers.__panelFor("Categories")
    for _, b in ipairs(pc.__tabLayout.buttons) do
        if b.text == "Discoveries" then b:FireScript("OnClick") end
    end
    t.eq(pc.activeTab, "Misc", "the tab's key is still Misc")
    local line = enableLine(pc.scroll)
    t.eq(line.toggle.labelText, "Enable Discoveries", "the switch on the tab")
    local tip = g.env.GameTooltip
    tip.lines = nil
    line.test:Fire("OnEnter")
    t.eq((tip.lines or {})[1], "Write a sample of every Discoveries message to the debug console. "
        .. "`/pc test category Misc` writes the same report there. With Enable Discoveries off, the report marks "
        .. "its messages as inactive.", "Test names the tab, and the command by the word it takes")
    tip.lines = nil
    paneParts(stringTreeOf(pc.scroll)).enable:Fire("OnEnter")
    t.truthy(((tip.lines or {})[1] or ""):find("Needs Enable Discoveries.", 1, true), "the tick names its switch")

    g.NS.Schema.Set("Misc.enabled", false)
    local out = {}
    g.addon:Test({ kind = "category", value = "Misc" }, function(text) out[#out + 1] = text end)
    local report = table.concat(out, "\n")
    t.truthy(report:find("Category: Misc", 1, true), "the report's header is the command's word")
    t.truthy(report:find("(Enable Discoveries is off", 1, true), "and its note names the switch on the page")
end)

test("clicking a tab swaps the body and drops the tab it left", function()
    -- The stale-refresher half is the one that bites in game rather than on
    -- screen: Schema.refreshers is keyed by CATEGORY, not by page, so an entry the
    -- previous tab left behind is a closure over released AceGUI widgets that the
    -- next master-toggle change would still fan out to.
    local money
    for _, b in ipairs(tabButtons("Categories")) do
        if b.text == "Money" then money = b end
    end
    t.truthy(money, "the strip carries a Money tab")

    local mark = #env._widgets
    money:FireScript("OnClick")
    t.eq(NS.Helpers.__panelFor("Categories").activeTab, "Money", "the strip moved")
    t.truthy(byLabel(widgetsSince(env, mark), "CheckBox", "Enable Money"),
        "and the body under it is Money's")
    t.eq(#listEntries("Categories"), 8, "with one list entry per Money string")
    t.truthy(paneParts(stringSplit(lootScroll).pane).new, "and one editor beside them")
    t.nilv(Schema.refreshers["Loot"], "the tab we left unregistered its refresher")
    t.truthy(Schema.refreshers["Money"], "and the tab we arrived on registered one")

    -- Clicking the tab you are already on cannot re-render the page you are
    -- already looking at: the active tab is the DISABLED button, and the handler
    -- refuses a second time for a harness that can fire a disabled script anyway.
    local again = #env._widgets
    money:FireScript("OnClick")
    t.eq(#env._widgets, again, "re-clicking the active tab draws nothing")
end)

-- PL-R-PrettyChat CACHE + GC (01_AUDIT.md section 5, item 2): a string select cannot change the
-- strip, the gate notice, the Enable row or the list, so it redraws the editor pane alone; the
-- whole page used to be released and drawn again (about 180 KB of garbage a click).
-- red under: OnGroupSelected calling buildCategoriesBody.
test("a string select redraws only the editor pane, keeping the strip, the Enable row and the list", function()
    local fresh = ctx.loadAddon()
    panelFrame(fresh.env, "Categories"):Show()
    local pc = fresh.NS.Helpers.__panelFor("Categories")
    local tree = stringTreeOf(pc.scroll)
    local strip = pc.__tabLayout.buttons[1]
    local enableRow = pc.scroll.children[1]
    local oldNew = paneParts(tree).new
    local second = tree.tree[2].value

    local mark = #fresh.env._widgets
    tree:Fire("OnGroupSelected", second)
    local drawn = widgetsSince(fresh.env, mark)

    t.eq(pc.activeSubTab.Loot, second, "the pointer moved")
    t.truthy(stringTreeOf(pc.scroll) == tree, "the list is the same TreeGroup")
    t.truthy(pc.__tabLayout.buttons[1] == strip, "the strip was not redrawn")
    t.truthy(pc.scroll.children[1] == enableRow, "nor the Enable row")
    t.falsy(byLabel(drawn, "CheckBox", "Enable Loot"), "no Enable checkbox was acquired")
    local parts = paneParts(tree)
    t.truthy(parts.new ~= oldNew, "the editor is a new one")
    t.truthy(parts.caption.text:find(second, 1, true), "and it edits the selected string")

    -- The category's refresher reaches the new editor, and only it: a format written through the
    -- schema shows in the editor on screen.
    local path = "Loot." .. second .. ".format"
    fresh.NS.Schema.Set(path, "picked %s")
    t.eq(parts.new.text, "picked %s", "the refresher drives the new editor")
    t.eq(#tree.children, 6, "the pane holds one editor, not two")
end)

-- PL-R-PrettyChat review (01_AUDIT.md section 4, step 4): the Categories page's first open, a tab
-- click and a string select each end on one [TIMING] line with logging on, so the audit's estimated
-- rows 2 and 3 can be confirmed in game. red under: no OpenTimer in settings/Panel.lua.
test("the Categories first open, a tab click and a string select each write a [TIMING] line", function()
    local fresh = ctx.loadAddon()
    local D = fresh.NS.DebugLog
    D:SetEnabled(true)
    D:Clear()
    panelFrame(fresh.env, "Categories"):Show()
    t.truthy(D:FindLine("categories:Loot (first)"), "the first open's line")

    local money
    for _, b in ipairs(dofile(ctx.root .. "/tests/panel_fixture.lua")(fresh.NS).tabButtons("Categories")) do
        if b.text == "Money" then money = b end
    end
    money:FireScript("OnClick")
    t.truthy(D:FindLine("categories:Money"), "the tab click's line")

    local tree = stringTreeOf(fresh.NS.Helpers.__panelFor("Categories").scroll)
    tree:Fire("OnGroupSelected", tree.tree[2].value)
    t.truthy(D:FindLine("categories:select"), "the string select's line")
    D:SetEnabled(false)
end)
