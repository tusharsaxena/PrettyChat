-- tests/test_save_boxes.lua — the New format box of the Categories page is a save box (options-ui-§36,
-- standalone-windows "Typed text is saved on Enter or Save, and the box shows whether it is";
-- Ka0sAddonsCommonTasks docs/2026-12-31-SAVE_BOXES).
--
-- Every case drives the real page through tests/save_box_bench.lua, whose edit boxes behave as the
-- client's do. The box as the kit's plain fake draws it is tests/test_panel_categories.lua's.

local ctx  = _G.PC_TEST
local t    = ctx.t
local test = ctx.test

local ONE, TWO = "LOOT_ITEM_SELF", "LOOT_ITEM"
local PATH = "Loot." .. ONE .. ".format"

--- One instance with the Categories page open on LOOT_ITEM_SELF, and what a case reads it through.
local function open()
    local inst = ctx.loadAddon()
    local NS, env = inst.NS, inst.env
    local P = { NS = NS, env = env, addon = inst.addon, bench = dofile(ctx.root .. "/tests/save_box_bench.lua")(env) }
    P.frame = dofile(ctx.root .. "/tests/panel_fixture.lua")(NS).panelFrame(env, "Categories")
    P.frame:Show()
    P.page = NS.Helpers.__panelFor("Categories")

    --- The live widget of `wtype` captioned `label`: the newest one not released.
    function P.widget(wtype, label)
        for i = #env._widgets, 1, -1 do
            local w = env._widgets[i]
            if w.type == wtype and (w.labelText == label or w.text == label) and not w.__released then return w end
        end
        error("no " .. wtype .. " captioned " .. label, 2)
    end
    function P.new() return P.widget("EditBox", "New") end
    function P.pick(globalName)
        for _, w in ipairs(P.page.scroll.children) do
            if w.type == "TreeGroup" then w:Fire("OnGroupSelected", globalName) end
        end
    end
    function P.state() return NS.Helpers.SaveBoxState(P.new()) end
    function P.stored(path) return NS.Schema.Get(path or PATH) end
    function P.shown(path) return (P.stored(path):gsub("|", "||")) end
    function P.redraw() NS.Helpers.RefreshPanel(P.page, true) end
    P.pick(ONE)
    return P
end

test("New: typing, leaving, a refresh, a redraw and closing the window store nothing and keep the text", function()
    -- red under: the hand-made box, whose refresher SetText the stored format over what was typed.
    local P = open()
    local B, w, was = P.bench, P.new(), P.stored()
    t.eq(P.state(), "saved"); t.eq(w:GetText(), P.shown()); t.falsy(B.edge(w)); t.eq(B.word(w), "Saved")
    B.type(w, "Mine: %s")
    t.eq(P.state(), "unsaved"); t.truthy(B.edge(w)); t.eq(B.word(w), "Save")
    B.leave(w)
    t.eq(P.state(), "unsaved"); t.eq(P.stored(), was)
    P.NS.Schema.Set("Loot." .. TWO .. ".enabled", false)   -- a write elsewhere: refreshed in place
    t.eq(P.new():GetText(), "Mine: %s")
    P.redraw()
    t.neq(P.new(), w, "the redraw made a new box, or the case proves nothing")
    t.eq(P.new():GetText(), "Mine: %s"); t.eq(P.state(), "unsaved")
    P.frame:Hide(); P.frame:Show()
    t.eq(P.new():GetText(), "Mine: %s"); t.eq(P.state(), "unsaved"); t.eq(P.stored(), was)
end)

test("New: Enter stores the format, and so does the Save button", function()
    local P = open()
    local B, w = P.bench, P.new()
    -- red under: the Preview rendering the text in the box (TS-1 of docs/test-sim/2026-12-31/).
    local shipped = P.NS.RenderSample(P.stored(), ONE)
    B.type(w, "||cffff0000Mine||r %s")
    t.eq(P.widget("EditBox", "Preview"):GetText(), shipped, "unsaved text leaves the Preview alone")
    B.press(w, "Enter")
    t.eq(P.stored(), "|cffff0000Mine|r %s"); t.eq(P.env[ONE], P.stored(), "the live global took it")
    t.eq(P.state(), "justSaved"); t.truthy(B.edge(w)); t.eq(B.word(w), "Saved")
    t.eq(w:GetText(), "||cffff0000Mine||r %s"); t.falsy(w.editbox:HasFocus())
    t.eq(P.widget("EditBox", "Preview"):GetText(), P.NS.RenderSample(P.stored(), ONE), "the Preview followed")
    B.wait()
    t.eq(P.state(), "saved"); t.falsy(B.edge(w)); t.eq(B.word(w), "Saved")
    B.type(w, "Again: %s")
    B.click(w)
    t.eq(P.stored(), "Again: %s"); t.eq(P.state(), "justSaved")
end)

test("New: Escape puts the stored format back and lets go of the keys", function()
    local P = open()
    local w, was = P.new(), P.stored()
    P.bench.type(w, "Mine: %s")
    P.bench.press(w, "Escape")
    t.eq(w:GetText(), P.shown()); t.eq(P.state(), "saved")
    t.falsy(w.editbox:HasFocus()); t.eq(P.stored(), was)
end)

test("New: unsaved text stays with its message, and is there when that message is picked again", function()
    -- red under: no draftKey (the text is gone on the way back), or one that does not name the message.
    local P = open()
    P.bench.type(P.new(), "Mine: %s")
    P.pick(TWO)
    t.eq(P.new():GetText(), P.shown("Loot." .. TWO .. ".format")); t.eq(P.state(), "saved")
    P.pick(ONE)
    t.eq(P.new():GetText(), "Mine: %s"); t.eq(P.state(), "unsaved")
    for _, b in ipairs(P.page.__tabLayout.buttons) do if b.text == "Money" then b:FireScript("OnClick") end end
    t.eq(P.state(), "saved", "another tab's message")
    for _, b in ipairs(P.page.__tabLayout.buttons) do if b.text == "Loot" then b:FireScript("OnClick") end end
    t.eq(P.new():GetText(), "Mine: %s"); t.eq(P.state(), "unsaved")
end)

test("New: a refused format is said in chat, stays in the box unsaved, and stores nothing", function()
    -- red under: the stored format put back over the text, or a refusal the box takes for a save.
    for text, why in pairs({ [""] = "can't be blank", ["  "] = "can't be blank", ["100% %s"] = "lone %",
                             ["%s and %s"] = "must not add or retype" }) do
        local P = open()
        local w, was, chat = P.new(), P.stored(), P.env.DEFAULT_CHAT_FRAME.messages
        local from = #chat
        P.bench.type(w, text)
        P.bench.press(w, "Enter")
        t.eq(P.stored(), was); t.eq(w:GetText(), text); t.eq(P.state(), "unsaved")
        t.eq(#chat, from + 1, "one line for " .. text)
        t.truthy(chat[#chat]:find(why, 1, true), chat[#chat])
        t.truthy(w.editbox:HasFocus(), "the keys stay for the correction")
    end
end)

test("New: spaces at either end of a format count, and are stored as typed", function()
    -- red under: O.SaveBox on this box, which trims: the space could be neither added nor seen as a change.
    local P = open()
    P.bench.type(P.new(), "  Mine: %s ")
    P.bench.press(P.new(), "Enter")
    t.eq(P.stored(), "  Mine: %s "); t.eq(P.new():GetText(), "  Mine: %s ")
    P.bench.type(P.new(), "  Mine: %s")
    t.eq(P.state(), "unsaved")
    P.bench.click(P.new())
    t.eq(P.stored(), "  Mine: %s")
end)

test("New: a shipped format that ends in a space opens saved, and can be typed back to the default", function()
    -- red under: trimming, which would keep an override one space short of the default for good.
    local P, seen = open(), 0
    for name, data in pairs(P.NS.Defaults.Loot.strings) do
        if data.default:find(" $") then
            seen = seen + 1
            local path = "Loot." .. name .. ".format"
            P.pick(name)
            t.eq(P.state(), "saved"); t.eq(P.new():GetText(), P.shown(path))
            P.bench.type(P.new(), (P.shown(path):gsub(" $", "")))
            P.bench.press(P.new(), "Enter")
            t.eq(P.stored(path), (data.default:gsub(" $", "")))
            P.bench.type(P.new(), P.shown(path) .. " ")
            P.bench.press(P.new(), "Enter")
            t.eq(P.stored(path), data.default)
            local cat = P.addon.db.profile.categories.Loot
            t.nilv(cat and cat.strings and cat.strings[name], "no override is left stored")
        end
    end
    t.eq(seen, 2)
end)

test("New: a format written elsewhere shows at once, or waits under unsaved text", function()
    local P = open()
    P.NS.Schema.Set(PATH, "One: %s")
    t.eq(P.new():GetText(), "One: %s"); t.eq(P.state(), "saved")
    P.bench.type(P.new(), "typed %s")
    P.NS.Schema.Set(PATH, "Two: %s")
    t.eq(P.new():GetText(), "typed %s"); t.eq(P.state(), "unsaved")
    P.bench.press(P.new(), "Escape")
    t.eq(P.new():GetText(), "Two: %s")
end)

test("New: a profile switch, copy and reset drop the unsaved text", function()
    -- red under: no DropSaveDrafts in the profile handler: both profiles hold the same message.
    local P = open()
    local db = P.addon.db
    for name, act in pairs({
        switch = function() db:SetProfile("Alt") end,
        copy   = function() db:CopyProfile("Default") end,
        reset  = function() P.addon:ResetAll() end,
    }) do
        db:SetProfile("Default"); db:SetProfile(name == "switch" and "Default" or "Alt")
        P.pick(ONE)
        P.bench.type(P.new(), "Mine: %s")
        P.pick(TWO); P.pick(ONE)
        t.eq(P.state(), "unsaved")
        act()
        t.eq(P.new():GetText(), P.shown(), name); t.eq(P.state(), "saved", name)
        P.redraw()
        t.eq(P.new():GetText(), P.shown(), name .. ", drawn again")
    end
end)

test("New: Reset message drops that message's unsaved text, and the page's Defaults drops them all", function()
    -- red under: a reset that leaves the text typed before it orange in the box.
    local P = open()
    P.pick(TWO); P.bench.type(P.new(), "Two: %s %s")
    P.pick(ONE); P.bench.type(P.new(), "One: %s")
    P.widget("Button", "Reset message"):Fire("OnClick")
    t.eq(P.new():GetText(), P.shown()); t.eq(P.state(), "saved")
    P.pick(TWO)
    t.eq(P.new():GetText(), "Two: %s %s", "the other message keeps its own")
    P.addon:ResetCategoriesPage()
    t.eq(P.state(), "saved"); t.eq(P.new():GetText(), P.shown("Loot." .. TWO .. ".format"))
end)

test("New: with Rewrite this message off the box is off and saves nothing", function()
    local P = open()
    local w, was = P.new(), P.stored()
    P.bench.type(w, "Mine: %s")
    P.widget("CheckBox", "Rewrite this message"):Fire("OnValueChanged", false)
    t.truthy(w.disabled)
    P.bench.click(w)
    t.eq(P.stored(), was); t.eq(w:GetText(), "Mine: %s")
    P.widget("CheckBox", "Rewrite this message"):Fire("OnValueChanged", true)
    t.falsy(w.disabled)
    P.bench.click(w)
    t.eq(P.stored(), "Mine: %s")
end)

test("Save boxes: every box the settings files make by hand is read-only", function()
    -- red under: a new hand-made box that takes text without being a save box (anti-pattern #151).
    local made, off = 0, 0
    for _, name in ipairs({ "Panel", "Profiles", "OptionsSetup" }) do
        local f = assert(io.open(ctx.root .. "/settings/" .. name .. ".lua", "r"))
        local body = f:read("*a")
        f:close()
        for var in body:gmatch('local (%w+) = AceGUI:Create%("EditBox"%)') do
            made = made + 1
            if body:find(var .. ":SetDisabled(true)", 1, true) then off = off + 1 end
        end
        t.nilv(body:find('SetCallback("OnEnterPressed"', 1, true), name .. ".lua sets OnEnterPressed itself")
    end
    t.eq(made, 2, "Original and Preview"); t.eq(off, made)
end)
