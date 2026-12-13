-- tests/test_skin_surfaces.lua — the colors PrettyChat writes itself on the surfaces it does not
-- draw (PC-02 of Ka0sAddonsCommonTasks docs/2026-10-29-SKINNING_ROLLOUT/, anti-pattern #107).
--
-- PrettyChat draws no frame of its own: the settings chrome, the debug console and the picker are
-- the library's, and follow the skin once the owner is registered. What is left is the text it
-- colors itself: the notes on the settings pages (the GLOBALNAME caption, the Categories gate
-- notice in pc.warn, drawn only while a master gate is closed (PC-20), the landing alias row) and the lines it writes onto GameTooltip for a list entry.
-- Each reads a token through the facade, so it is today's exact pixel under Ka0s Default and the
-- skin's own under any other: pc.note (follows text.muted), pc.tipNote (follows gtip.subtle) and
-- gtip.value for the tooltip title (decision D2). The page notes are the settings panel's, so they
-- keep today's #aaaaaa while the Scope's "Ignore settings panel" is ticked (a new profile's
-- default); the tooltip lines are written onto Blizzard's GameTooltip, outside that Scope.
--
-- Not here, by decision: chat output and the /pc test report (X7, D3, the report's gray is
-- report content shared with chat), the player's own formats and their rendered samples (E7).

local ctx  = _G.PC_TEST
local t    = ctx.t
local test = ctx.test

local OWNER = "PrettyChat"
local SKIN  = "obsidian"

--- A fresh live instance with its Categories page built, the skin switched to `skin` first. The
--- Scope paints the settings panel unless `ignorePanel`, which keeps a new profile's default.
local function categories(skin, ignorePanel)
    local inst = ctx.loadAddon()
    local Skin = inst.env.LibStub("LibKa0s-Skin-1.0")
    if not ignorePanel then Skin:SetIgnore(OWNER, false) end
    if skin then Skin:SetChoice(OWNER, "ka0s", skin) end
    local fixture = dofile(ctx.root .. "/tests/panel_fixture.lua")(inst.NS)
    -- A closed gate, so the page draws its gate notice (PC-20): Only in combat leaves the addon on.
    inst.NS.Schema.Set("General.visibility", "inCombat")
    fixture.panelFrame(inst.env, "Categories"):Show()
    local scroll = inst.NS.Helpers.__panelFor("Categories").scroll
    local tree
    for _, child in ipairs(scroll.children) do
        if child.type == "TreeGroup" then tree = child end
    end
    return inst, scroll, tree, fixture
end

local function labelsOf(list)
    local out = {}
    for _, w in ipairs(list) do
        if w.type == "Label" and w.text then out[#out + 1] = w.text end
    end
    return out
end

-- ── the page notes ──────────────────────────────────────────────────────────────────────────

test("Skin surfaces: the page notes are today's #aaaaaa under Ka0s Default", function()
    -- red under: a note snapped to text.muted (|cffb3b3b8), which moves Ka0s Default (X1), or the
    -- gate notice drawn in the note gray rather than sem.warn's orange (PC-20).
    -- Ka0s Default by name: under the forever kit profile a fresh instance wears WoW Forever.
    local inst, scroll, tree = categories("ka0s")
    local caption = tree.children[1].children[2]
    t.truthy(caption.text:find("|cffaaaaaa", 1, true), "the GLOBALNAME caption is #aaaaaa")
    t.truthy(labelsOf(scroll.children)[1]:find("|cffff8000", 1, true), "the gate notice is sem.warn's orange")
    t.eq(inst.NS.SkinEscape("pc.note"), "|cffaaaaaa")
    t.eq(inst.NS.SkinEscape("pc.warn"), "|cffff8000")
end)

test("Skin surfaces: under another skin the page notes take that skin's pc.note", function()
    -- red under: a typed Color.gray at the call site (anti-pattern #107), which stays #aaaaaa in
    -- every skin.
    local inst, scroll, tree = categories(SKIN)
    local want = inst.NS.SkinEscape("pc.note")
    t.truthy(want ~= "|cffaaaaaa", "the test skin must move pc.note, or this case asserts nothing")
    local caption = tree.children[1].children[2]
    t.truthy(caption.text:find(want, 1, true), "the GLOBALNAME caption follows the skin: " .. caption.text)
    t.falsy(caption.text:find("|cffaaaaaa", 1, true), "and carries no typed gray")
    local notice = labelsOf(scroll.children)[1]
    t.truthy(notice:find(inst.NS.SkinEscape("pc.warn"), 1, true), "the gate notice reads the skin's pc.warn")
    local wr, wg, wb = inst.NS.Skin.Color("pc.warn")
    local w = inst.env.LibStub("LibKa0s-Skin-1.0"):ResolveSkin(SKIN)["sem.warn"]
    t.truthy(wr == w[1] and wg == w[2] and wb == w[3], "and pc.warn follows the skin's sem.warn")
end)

test("Skin surfaces: the landing page's alias row takes the skin's pc.note", function()
    local inst = ctx.loadAddon()
    inst.env.LibStub("LibKa0s-Skin-1.0"):SetIgnore(OWNER, false)
    inst.env.LibStub("LibKa0s-Skin-1.0"):SetChoice(OWNER, "ka0s", SKIN)
    local fixture = dofile(ctx.root .. "/tests/panel_fixture.lua")(inst.NS)
    local mark = #inst.env._widgets
    inst.env._settings.categories[1].frame:Show()
    local alias
    for _, text in ipairs(labelsOf(fixture.widgetsSince(inst.env, mark))) do
        if text:find("/prettychat is an alias for /pc", 1, true) then alias = text end
    end
    t.truthy(alias, "the alias row is on the landing page")
    t.truthy(alias:find(inst.NS.SkinEscape("pc.note"), 1, true), "in the skin's note color: " .. alias)
    t.falsy(alias:find("|cffaaaaaa", 1, true), "and no typed gray")
end)

test("Skin surfaces: while the Scope ignores the settings panel the page notes keep #aaaaaa", function()
    -- red under: a note that reads the skin's pc.note whatever the Scope says, which recolors this
    -- addon's notes while every other piece of the page stays the client's.
    local inst, scroll, tree = categories(SKIN, true)
    t.truthy(select(1, inst.env.LibStub("LibKa0s-Skin-1.0"):GetIgnore(OWNER)), "the default ignores the panel")
    t.truthy(inst.NS.SkinEscape("pc.note") ~= "|cffaaaaaa", "the test skin must move pc.note")
    local caption = tree.children[1].children[2]
    t.truthy(caption.text:find("|cffaaaaaa", 1, true), "the GLOBALNAME caption is #aaaaaa: " .. caption.text)
    t.truthy(labelsOf(scroll.children)[1]:find("|cffff8000", 1, true), "the gate notice is the Ka0s Default orange")
    local fixture = dofile(ctx.root .. "/tests/panel_fixture.lua")(inst.NS)
    local mark = #inst.env._widgets
    inst.env._settings.categories[1].frame:Show()
    local alias
    for _, text in ipairs(labelsOf(fixture.widgetsSince(inst.env, mark))) do
        if text:find("/prettychat is an alias for /pc", 1, true) then alias = text end
    end
    t.truthy(alias and alias:find("|cffaaaaaa", 1, true), "the alias row is #aaaaaa")
end)

test("Skin surfaces: unticking Ignore settings panel recolors the open page's notes live", function()
    local inst = categories(SKIN, true)
    local want = inst.NS.SkinEscape("pc.note")
    inst.env.LibStub("LibKa0s-Skin-1.0"):SetIgnore(OWNER, false)
    inst.env.__fireTimers() -- the library re-renders the open pages one frame later
    local scroll = inst.NS.Helpers.__panelFor("Categories").scroll
    local caption
    for _, child in ipairs(scroll.children) do
        if child.type == "TreeGroup" then caption = child.children[1].children[2] end
    end
    t.truthy(caption and caption.text:find(want, 1, true), "the GLOBALNAME caption follows the skin once painted")
end)

-- ── the tooltip lines ───────────────────────────────────────────────────────────────────────

--- Hover the n-th list entry and read back the title, its color and the lines.
local function hoverEntry(inst, tree, fixture, n)
    local tip = inst.env.GameTooltip
    local set = tip.SetText
    local color
    tip.SetText = function(self, text, r, g, b, ...)
        color = { r, g, b }
        return set(self, text, r, g, b, ...)
    end
    tip.lines, tip.text = nil, nil
    local g = fixture.sortedNames("Loot")[n]
    tree:Fire("OnButtonEnter", g, inst.env.CreateFrame("Button"))
    tip.SetText = set
    return g, color, tip.lines or {}
end

test("Skin surfaces: a list entry's tooltip lines are Ka0s Default's exact values", function()
    -- D2: the title was SetText(label, 1, 1, 1); gtip.value is WHITE on Ka0s Default.
    local inst, _, tree, fixture = categories("ka0s")
    local g, color, lines = hoverEntry(inst, tree, fixture, 2)
    t.truthy(color[1] == 1 and color[2] == 1 and color[3] == 1, "the title is white")
    t.truthy(lines[1]:find("|cffaaaaaa" .. g, 1, true), "the GLOBALNAME line is #aaaaaa")
end)

test("Skin surfaces: under another skin the tooltip lines take gtip.value and pc.tipNote", function()
    local inst, _, tree, fixture = categories(SKIN)
    local g, color, lines = hoverEntry(inst, tree, fixture, 2)
    local r, gg, b = inst.NS.Skin.Color("gtip.value")
    t.truthy(color[1] == r and color[2] == gg and color[3] == b, "the title is the skin's gtip.value")
    local want = inst.NS.SkinEscape("pc.tipNote")
    t.truthy(want ~= "|cffaaaaaa", "the test skin must move pc.tipNote, or this case asserts nothing")
    t.truthy(lines[1]:find(want .. g, 1, true), "the GLOBALNAME line follows the skin: " .. lines[1])
end)

test("Skin surfaces: the tooltip lines follow the skin whatever the Scope says", function()
    -- GameTooltip is Blizzard's frame, not the settings panel, so "Ignore settings panel" leaves it.
    local inst, _, tree, fixture = categories(SKIN, true)
    local g, _, lines = hoverEntry(inst, tree, fixture, 2)
    local want = inst.NS.SkinEscape("pc.tipNote")
    t.truthy(lines[1]:find(want .. g, 1, true), "the GLOBALNAME line follows the skin: " .. lines[1])
end)

test("Skin surfaces: the tooltip's rendered body line draws in gtip.line, spied at AddLine", function()
    -- Cause L2, row 540: the body named no color, so an unescaped stretch of the sample stayed the
    -- client's in every skin. gtip.line is the client's gold on Ka0s Default and gtip.body
    -- elsewhere. The spy reads what reaches the drawing call, so a skin switch is proved at the
    -- setter. red under: AddLine(body, nil, nil, nil, true), or a color read once and kept.
    local inst, _, tree, fixture = categories("ka0s")
    local tip = inst.env.GameTooltip
    local add = tip.AddLine
    local seen
    tip.AddLine = function(self, text, r, g, b, wrap)
        if wrap then seen = { r, g, b, wrap } end
        return add(self, text)
    end
    local g = fixture.sortedNames("Loot")[2]
    tree:Fire("OnButtonEnter", g, inst.env.CreateFrame("Button"))
    local gold = inst.NS.Skin.Token("gtip.line")
    t.truthy(seen and seen[1] == gold[1] and seen[2] == gold[2] and seen[3] == gold[3],
        "Ka0s Default's body is the client's gold")
    t.truthy(seen[4] == true, "the body still wraps")
    local first = { seen[1], seen[2], seen[3] }

    inst.env.LibStub("LibKa0s-Skin-1.0"):SetChoice(OWNER, "ka0s", "obsidian")
    tree:Fire("OnButtonEnter", g, inst.env.CreateFrame("Button"))
    local body = inst.NS.Skin.Token("gtip.body")
    t.truthy(seen[1] == body[1] and seen[2] == body[2] and seen[3] == body[3],
        "the next hover draws the new skin's gtip.body")
    t.truthy(seen[1] ~= first[1] or seen[2] ~= first[2] or seen[3] ~= first[3],
        "Obsidian must move the line, or this case asserts nothing")
    tip.AddLine = add
end)

-- ── a token that does not resolve ───────────────────────────────────────────────────────────

test("Skin surfaces: a note token that does not resolve still builds every page, in today's gray", function()
    -- A refused owner-token definition (RegisterOwner only logs it) or a skin entry that leaves the
    -- token alone answers nil from the facade. red under: an escape that answers nil, which raises
    -- "attempt to concatenate a nil value" building the Categories page and the landing page.
    local inst = ctx.loadAddon()
    local NS = inst.NS
    local color = NS.Skin.Color
    NS.Skin.Color = function(name)
        if name == "pc.note" or name == "pc.tipNote" then return nil end
        return color(name)
    end
    t.eq(NS.SkinEscape("pc.note"), "|cffaaaaaa", "the Ka0s Default copy answers for the owner token")
    t.eq(NS.SkinEscape("no.such.token"), "", "a token with no copy writes no escape")
    local fixture = dofile(ctx.root .. "/tests/panel_fixture.lua")(NS)
    local mark = #inst.env._widgets
    local ok, err = pcall(function()
        inst.env._settings.categories[1].frame:Show()
        fixture.panelFrame(inst.env, "Categories"):Show()
    end)
    NS.Skin.Color = color
    t.truthy(ok, "the pages build: " .. tostring(err))
    local alias
    for _, text in ipairs(labelsOf(fixture.widgetsSince(inst.env, mark))) do
        if text:find("/prettychat is an alias for /pc", 1, true) then alias = text end
    end
    t.truthy(alias and alias:find("|cffaaaaaa", 1, true), "the alias row keeps today's gray")
end)

-- ── nothing typed is left ───────────────────────────────────────────────────────────────────

test("Skin surfaces: settings/ writes no typed gray and no typed tooltip color", function()
    -- The convention, held at the source: Color.gray is chat and report markup (X7, D3), never a
    -- settings surface. red under: a new settings site that reaches for the constant.
    local f = assert(io.open(ctx.root .. "/settings/Panel.lua", "r"))
    local src = f:read("*a")
    f:close()
    t.falsy(src:find("Color.gray", 1, true), "settings/Panel.lua still types Color.gray")
    t.falsy(src:find("cffaaaaaa", 1, true), "settings/Panel.lua still types |cffaaaaaa")
    t.falsy(src:find("SetText%([^)]*, 1, 1, 1%)"), "settings/Panel.lua still types a tooltip title color")
end)
