-- tests/test_skin_picker.lua — the first-run skin picker and this addon's own AceGUI widgets on the
-- skin (PC-04 of Ka0sAddonsCommonTasks docs/2026-10-29-SKINNING_ROLLOUT/; core/SkinSetup.lua's
-- NS.MaybeShowSkinPicker / NS.HideSkinPicker / NS.SkinPickerSpec / NS.SkinPaintAceTree).
--
-- What this addon owes the picker, and nothing the library pins itself: the spec it hands
-- O.SkinPicker (its owner, its two seams, the Skin tab's page and key, the close; its eye is
-- tests/test_skin_preview.lua's); WHEN it
-- shows (a profile whose `skin.pickerSeen` is false, at the idle moment after login and at once
-- after every profile event, never in the login frame, never while the addon stands down and never
-- in combat); and that only the player's close marks it seen.
--
-- Then the widgets settings/Panel.lua and settings/Profiles.lua acquire from AceGUI themselves,
-- past the Options instance's owner proxy: the Categories TreeGroup and its editor painted for
-- this owner (nothing while the Scope ignores the settings panel, the default), and the Profiles
-- page painted after every Open and re-opened by a skin switch. Last, the debug console, the one
-- library tool window this addon opens, is owned by it.
--
-- The kit's widgets are recorders, so "painted" is read where the library keeps it:
-- `Skin.__ace[widget].owner` (SkinAce.lua's weak state table) and `Skin.painted[frame].owner`.
-- Every case builds its own instance (tests/loader.lua).

local ctx  = _G.PC_TEST
local t    = ctx.t
local test = ctx.test

local OWNER = "PrettyChat"
local PATH  = "skin.pickerSeen"
-- The client's default skin under the active kit profile (LibKa0s v1.94.0, skinning-§2): WoW Forever
-- on forever, Ka0s Default on retail. Pinned from the profile, never read back from the addon.
local CLIENT_SKIN = dofile(ctx.root .. "/tests/_kit/mock_client.lua").current() == "forever" and "forever" or "ka0s"

local function libs(inst)
    return inst.env.LibStub("LibKa0s-Skin-1.0"), inst.env.LibStub("LibKa0s-Options-1.0")
end

--- The owner whose picker is up now, or nil.
local function shownOwner(inst)
    local _, OptionsLib = libs(inst)
    local q = OptionsLib.__pickerQueue
    local cur = q and q.current
    if cur and cur.frame and cur.frame:IsShown() then return cur.owner end
    return nil
end

--- Run `fn(calls)` with O.SkinPicker replaced by a recorder: each call's spec, in order.
local function spying(inst, fn)
    local O = inst.NS.Helpers
    local real = O.SkinPicker
    local calls = {}
    O.SkinPicker = function(spec)
        calls[#calls + 1] = spec
        return { spy = true }
    end
    local ok, err = pcall(fn, calls)
    O.SkinPicker = real
    if not ok then error(err, 0) end
end

local function quietly(inst, fn)
    local cf = inst.env.DEFAULT_CHAT_FRAME
    local add = cf.AddMessage
    cf.AddMessage = function() end
    local ok, err = pcall(fn)
    cf.AddMessage = add
    if not ok then error(err, 0) end
end

-- ── the spec ─────────────────────────────────────────────────────────────────────────────────

test("Skin picker: the spec names this owner, its seams and the Skin tab, with no one-shot eye", function()
    -- red under: a set that is not the write seam (Apply would never reach the profile), a page or
    -- tab key the General page does not carry, or a one-shot onPreview (the eye is spec.preview's,
    -- tests/test_skin_preview.lua).
    local inst = ctx.loadAddon()
    local NS = inst.NS
    local spec = NS.SkinPickerSpec()
    t.eq(spec.owner, OWNER)
    t.truthy(rawequal(spec.get, NS.SkinChoice), "get is the read seam")
    t.truthy(rawequal(spec.set, NS.WriteSkinChoice), "set is the write seam")
    t.eq(spec.page, "General")
    t.eq(spec.tab, "Appearance", "the Skin tab's key")
    t.truthy(NS.Helpers.__panelFor("General") ~= nil, "\"General\" is a registered page")
    t.nilv(spec.onPreview, "no one-shot eye: the console preview is spec.preview")
    t.eq(type(spec.onClose), "function")
end)

-- ── when it shows ────────────────────────────────────────────────────────────────────────────

test("Skin picker: the login frame builds no picker, no console and no sample (PC-117)", function()
    -- red under: OnEnable calling NS.MaybeShowSkinPicker itself (performance-§13: nothing the player
    -- did not ask for is stacked on the login frame).
    local inst = ctx.loadAddon()
    t.nilv(shownOwner(inst), "no picker at the end of OnEnable")
    t.falsy(inst.NS.DebugLog:IsShown(), "no debug console")
    t.falsy(inst.NS.SamplePending(), "no sample collected")
    t.eq(#inst.env.__timers(), 0, "and this addon armed no timer to wait on")
end)

test("Skin picker: a fresh profile shows it at the idle moment after login, once", function()
    -- red under: dropping queueFirstRunPicker from PrettyChat:OnEnable, or a queued job that
    -- does not ask for the picker.
    local inst = ctx.loadAddon()
    inst.env.__fire("PLAYER_ENTERING_WORLD")
    t.nilv(shownOwner(inst), "nor in the world-entry frame")
    t.truthy(inst.toIdle(), "the idle job ran")
    t.eq(shownOwner(inst), OWNER, "the library's picker is up for this addon")
    t.truthy(inst.NS.DebugLog:IsShown(), "with the console its eye opens")
    t.eq(inst.NS.Schema.Get(PATH), false, "showing is not seen")
    -- PL-R-PrettyChat STEP: the eye's sample fill (the picker's enter) writes no line in the
    -- picker's own frame and ends on its own; nothing is held after it.
    t.truthy(inst.NS.SamplePending(), "the eye's sample waits for the next frame")
    for _ = 1, 50 do if inst.env.__fireTimers() == 0 then break end end
    t.falsy(inst.NS.SamplePending(), "the fill finished")
    t.eq(#inst.env.__timers(), 0, "and nothing is left armed")
end)

test("Skin picker: disabled before the idle moment, the queued ask shows nothing", function()
    -- red under: a queued job that shows the picker without reading the latch again.
    local inst = ctx.loadAddon()
    quietly(inst, function() inst.NS.Schema.Set("General.enabled", false) end)
    t.truthy(inst.toIdle(), "the idle job ran")
    t.nilv(shownOwner(inst), "no picker, the one-time notice's included")
    t.falsy(inst.NS.DebugLog:IsShown(), "and no console")
    t.eq(inst.NS.Schema.Get(PATH), false, "still not seen")
end)

test("Skin picker: the idle job never takes down a picker the player opened on a seen profile", function()
    -- red under: the job calling NS.MaybeShowSkinPicker with no `fromIdle`, whose hide arm closes
    -- a `/pc skin` typed in the seconds after the loading screen.
    local inst = ctx.loadAddon()
    local NS = inst.NS
    NS.Schema.Set(PATH, true)
    inst.addon.db.global.skinNotice = 1e9
    quietly(inst, function() NS.RunSkinVerb() end)
    t.eq(shownOwner(inst), OWNER, "/pc skin opened it")
    t.truthy(inst.toIdle(), "the idle job ran")
    t.eq(shownOwner(inst), OWNER, "and left it up")
end)

test("Skin picker: with no Stepper major it is asked for in OnEnable, as before", function()
    -- red under: an OnEnable that queues or nothing, so a partial library never shows the picker.
    local inst = ctx.loadAddon({ skip = { "libs/LibKa0s/Stepper.lua", "libs/LibKa0s/StepperIndex.lua" } })
    t.eq(shownOwner(inst), OWNER)
end)

test("Skin picker: an unseen profile shows it; a seen one does not, and takes it down", function()
    local inst = ctx.loadAddon()
    local NS = inst.NS
    inst.toIdle()
    spying(inst, function(calls)
        NS.MaybeShowSkinPicker()
        t.eq(#calls, 1, "pickerSeen false: the picker shows")
        t.eq(calls[1].owner, OWNER)
        NS.Schema.Set(PATH, true)
        NS.MaybeShowSkinPicker()
        t.eq(#calls, 1, "pickerSeen true: it does not show again")
    end)
    t.nilv(shownOwner(inst), "a profile that has seen it took the login picker down")
    t.eq(NS.Schema.Get(PATH), true)
end)

test("Skin picker: never in combat; a login in combat shows it after the fight", function()
    -- red under: a start that ignores InCombatLockdown (the picker would pop up mid-fight), or one
    -- that drops the ask because the idle moment fell in a fight.
    local inst = ctx.loadAddon({ mock = function(m) m.InCombatLockdown = function() return true end end })
    t.falsy(inst.toIdle(), "the idle job waits out the fight")
    t.nilv(shownOwner(inst), "a login in combat shows nothing")
    t.eq(inst.NS.Schema.Get(PATH), false, "and the profile still has not seen it")
    t.eq(#inst.env.__timers(), 0, "no timer runs through the fight")
    inst.NS.MaybeShowSkinPicker()
    t.nilv(shownOwner(inst), "nor does a profile event's ask show it mid-fight")
    inst.NS.CancelSkinNoticeRetry()
    inst.env.InCombatLockdown = function() return false end
    inst.env.__fire("PLAYER_REGEN_ENABLED")
    t.nilv(shownOwner(inst), "not in the frame the fight ends in")
    inst.env.__fireTimers()
    t.eq(shownOwner(inst), OWNER, "a frame later it shows")
end)

test("Skin picker: never while the addon is switched off; the stand-down takes it down unmarked", function()
    -- red under: no HideSkinPicker in PrettyChat.StandDown, or a pickerDue that ignores the latch.
    local inst = ctx.loadAddon()
    local NS = inst.NS
    inst.toIdle()
    t.eq(shownOwner(inst), OWNER)
    quietly(inst, function() NS.Schema.Set("General.enabled", false) end)
    t.truthy(NS.Lifecycle:IsDown(), "the switch stood the addon down")
    t.nilv(shownOwner(inst), "the stand-down took the picker down")
    t.eq(NS.Schema.Get(PATH), false, "a stand-down is not the player's close")
    spying(inst, function(calls)
        NS.MaybeShowSkinPicker()
        t.eq(#calls, 0, "a disabled addon shows no picker")
    end)
end)

test("Skin picker: a new profile and a reset profile show it again; a seen one stays down", function()
    -- Both start from the defaults, pickerSeen false (O3). red under: no call on the profile adopt
    -- path, or one before the latch re-reads the new profile's switch.
    local inst = ctx.loadAddon()
    local NS, db = inst.NS, inst.addon.db
    NS.Schema.Set(PATH, true)
    quietly(inst, function()
        spying(inst, function(calls)
            db:SetProfile("PickerProbe")
            t.eq(#calls, 1, "a new profile shows the picker")
            NS.Schema.Set(PATH, true)
            db:ResetProfile()
            t.eq(#calls, 2, "a reset profile shows it again")
            NS.Schema.Set(PATH, true)
            db:SetProfile("Default")
            t.eq(#calls, 2, "back on a profile that has seen it: no picker")
        end)
    end)
end)

test("Skin picker: a profile event takes a shown picker down before the new skin is applied", function()
    -- red under: HideSkinPicker after NS.ApplySkinChoice in the adopt path (the library's put-back
    -- of the old profile's skin would then be worn over the new profile's).
    local inst = ctx.loadAddon()
    local NS, db = inst.NS, inst.addon.db
    local Skin = libs(inst)
    quietly(inst, function()
        db:SetProfile("PickerProbe")
        NS.Schema.Set(PATH, true)
        NS.WriteSkinChoice("ka0s", "obsidian")
        NS.ApplySkinChoice()
        db:SetProfile("Default")
        t.eq(shownOwner(inst), OWNER, "Default has not seen it")
        db:SetProfile("PickerProbe")
    end)
    t.nilv(shownOwner(inst), "a profile that has seen it takes the picker down")
    t.eq(select(2, Skin:GetChoice(OWNER)), "obsidian", "the new profile's skin is worn")
end)

-- ── the real window ──────────────────────────────────────────────────────────────────────────

test("Skin picker: the player's close marks it seen; this addon's own hide does not", function()
    local inst = ctx.loadAddon()
    local NS = inst.NS
    local f = NS.MaybeShowSkinPicker()
    t.truthy(f ~= nil and f:IsShown(), "the library's picker is up")
    NS.HideSkinPicker()
    t.eq(NS.Schema.Get(PATH), false, "a hide of this addon's own is not the player's close")
    f = NS.MaybeShowSkinPicker()
    t.truthy(f ~= nil and f:IsShown(), "it shows again while unseen")
    t.truthy(f.close ~= nil, "the window has a close control")
    f.close:__fire("OnClick")
    t.falsy(f:IsShown(), "the close control closes the window")
    t.eq(NS.Schema.Get(PATH), true, "the player's close sets pickerSeen")
    t.nilv(NS.MaybeShowSkinPicker(), "and it does not show again")
end)

test("Skin picker: a pick previews unsaved; Apply saves it through the write seam, seen", function()
    local inst = ctx.loadAddon()
    local NS = inst.NS
    local f = NS.MaybeShowSkinPicker()
    t.truthy(f ~= nil and f:IsShown())
    local wrote = 0
    local write = NS.WriteSkinChoice
    NS.WriteSkinChoice = function(...) wrote = wrote + 1; return write(...) end
    local ok, err = pcall(function()
        -- The spec captured the seam when it was built; a fresh showing reads the swapped one.
        NS.HideSkinPicker()
        f = NS.MaybeShowSkinPicker()
        -- Open the list and click Obsidian's row, as the player does: a pick previews, unsaved.
        -- The mock's frames do not record a parent, so the row is the frame carrying the key
        -- and the swatches the picker builds each list row with.
        f.dd:__fire("OnClick")
        local hit = false
        for _, r in ipairs(inst.env._frames.all) do
            if not hit and r.key == "obsidian" and r.swatches then r:__fire("OnClick"); hit = true end
        end
        t.truthy(hit, "no row for obsidian")
        t.eq(select(2, NS.SkinChoice()), CLIENT_SKIN, "a pick alone writes nothing to the profile")
        f.apply:__fire("OnClick")
    end)
    NS.WriteSkinChoice = write
    if not ok then error(err, 0) end
    t.falsy(f:IsShown(), "Apply closes the window")
    t.truthy(wrote >= 1, "Apply saved through NS.WriteSkinChoice")
    t.eq(select(2, NS.SkinChoice()), "obsidian", "the pick is the profile's skin")
    t.eq(NS.Schema.Get(PATH), true, "Apply marks the picker seen")
end)

-- ── this addon's own AceGUI widgets ──────────────────────────────────────────────────────────

local function ownerOf(Skin, w)
    local st = Skin.__ace and Skin.__ace[w]
    return st and st.owner or nil
end

--- A fresh instance on `skin`, its Scope set to paint the settings panel unless `ignorePanel`,
--- with the Categories page shown; answers the instance, the Skin library and the TreeGroup.
local function categories(skin, ignorePanel)
    local inst = ctx.loadAddon()
    local NS = inst.NS
    local Skin = libs(inst)
    quietly(inst, function()
        NS.WriteSkinChoice("ka0s", skin, { panel = ignorePanel == true, fonts = false })
        NS.ApplySkinChoice()
    end)
    inst.env.__fireTimers()
    local fixture = dofile(ctx.root .. "/tests/panel_fixture.lua")(NS)
    fixture.panelFrame(inst.env, "Categories"):Show()
    local tree
    for _, child in ipairs(NS.Helpers.__panelFor("Categories").scroll.children) do
        if child.type == "TreeGroup" then tree = child end
    end
    return inst, Skin, tree
end

--- Every widget under `w`, `w` included.
local function walk(w, out)
    out = out or {}
    out[#out + 1] = w
    for _, c in ipairs(w.children or {}) do walk(c, out) end
    return out
end

local PAINTED = { TreeGroup = true, CheckBox = true, Label = true, EditBox = true, Button = true }

test("Skin widgets: the Categories tree and its editor are painted for this owner, past the proxy", function()
    -- red under: dropping NS.SkinPaintAceTree from settings/Panel.lua's buildCategoryBody (the
    -- page acquires from AceGUI itself, so the library's proxy paints none of these).
    for _, skin in ipairs({ "obsidian", "ka0s" }) do
        local _, Skin, tree = categories(skin)
        t.truthy(tree ~= nil, "the Categories page drew its TreeGroup")
        local seen = {}
        for _, w in ipairs(walk(tree)) do
            if PAINTED[w.type] then
                seen[w.type] = true
                t.eq(ownerOf(Skin, w), OWNER, skin .. ": a " .. w.type .. " is painted for this owner")
                t.eq(type(rawget(w, "OnRelease")), "function", skin .. ": its release is wrapped")
            end
        end
        for wtype in pairs(PAINTED) do
            t.truthy(seen[wtype], skin .. ": the editor carries a " .. wtype)
        end
    end
end)

test("Skin widgets: while the Scope ignores the settings panel (the default) nothing is painted", function()
    local _, Skin, tree = categories("obsidian", true)
    for _, w in ipairs(walk(tree)) do
        t.nilv(ownerOf(Skin, w), "a " .. w.type .. " was painted on an ignored settings panel")
    end
end)

test("Skin widgets: a release hands the tree back stock", function()
    -- red under: a host that replaced a widget's OnRelease outright (the restore never runs).
    local inst, Skin, tree = categories("obsidian")
    t.eq(ownerOf(Skin, tree), OWNER)
    inst.env.LibStub("AceGUI-3.0"):Release(tree)
    t.nilv(ownerOf(Skin, tree), "nothing of this owner rides the tree back to the pool")
    t.nilv(rawget(tree, "OnRelease"), "the wrapper is taken back")
end)

local function profilesFrame(inst)
    for _, sub in ipairs(inst.env._settings.subcategories) do
        if sub.name == inst.NS.L["Profiles"] then return sub.frame end
    end
end

test("Skin widgets: the Profiles page paints what AceConfigDialog drew, and a skin switch re-opens it", function()
    -- red under: dropping NS.SkinPaintAceTree from the Profiles renderer, or a renderer that skips
    -- the library's re-render after a skin switch (the page would keep the old skin's rows).
    local inst = ctx.loadAddon()
    local NS = inst.NS
    local dialog = inst.env.__libs["AceConfigDialog-3.0"]
    local painted = {}
    local paintTree = NS.SkinPaintAceTree
    NS.SkinPaintAceTree = function(container)
        painted[#painted + 1] = container
        return paintTree(container)
    end
    local ok, err = pcall(function()
        profilesFrame(inst):Show()
        t.eq(dialog.__opens, 1, "drawn on show")
        t.eq(#painted, 1, "and painted after the Open")
        t.truthy(rawequal(painted[1], dialog.__lastOpen.container), "the container Open filled")
        NS.Helpers.RefreshAllPanels()
        t.eq(dialog.__opens, 1, "a structural refresh still draws nothing")
        quietly(inst, function() NS.ApplySkinChoice("ka0s", "obsidian") end)
        inst.env.__fireTimers()
        t.eq(dialog.__opens, 2, "the skin switch re-opened the page")
        t.eq(#painted, 2, "in the new skin")
    end)
    NS.SkinPaintAceTree = paintTree
    if not ok then error(err, 0) end
end)

-- ── the library tool window this addon opens ─────────────────────────────────────────────────

test("Skin tools: the debug console is owned by this addon", function()
    -- red under: a console descriptor that drops `addonName` or passes its own `skin` /
    -- `applySkin` (the library then paints it for no owner, and it never follows the skin).
    local inst = ctx.loadAddon()
    local Skin = libs(inst)
    quietly(inst, function() inst.NS.ApplySkinChoice("ka0s", "obsidian") end)
    inst.NS.DebugLog:Show()
    local frame = inst.env._frames.byName["PrettyChatDebugWindow"]
    t.truthy(frame ~= nil and frame:IsShown(), "the console is up")
    local rec = Skin.painted[frame]
    t.truthy(rec ~= nil, "the console window was painted through the skin")
    t.eq(rec and rec.owner, OWNER)
end)

-- options-ui-§23: every media picker previews its entries. PrettyChat's only two are the Skin tab's
-- Font and Texture, the library's Ka0sMedia_* pickers. What the addon owes them is the descriptor's
-- getLSM, which O.LSMValues and the panel's font preload read.
test("Skin media: the descriptor passes getLSM, so a media list reads LibSharedMedia", function()
    -- red under: a descriptor with no getLSM, whose LSMValues answers the one "no media" row.
    local inst = ctx.loadAddon()
    local LSM = inst.env.LibStub:NewLibrary("LibSharedMedia-3.0", 1)
    LSM.HashTable = function(_, kind) return { [kind .. " one"] = "path" } end
    local list = inst.NS.Helpers.LSMValues("font")()
    t.eq(list["font one"], "font one")
end)

test("Skin media: with no LibSharedMedia a media list still answers its no-media row", function()
    local inst = ctx.loadAddon()
    local list = inst.NS.Helpers.LSMValues("font")()
    local n = 0
    for _ in pairs(list) do n = n + 1 end
    t.eq(n, 1, "never an empty list")
end)

test("Skin media: the media rows are the Skin tab's, and no schema row is a plain media dropdown", function()
    -- red under: a font, texture, border, background or sound row of the addon's own in a stock
    -- Dropdown, which shows names and no preview.
    local inst = ctx.loadAddon()
    local media = 0
    for _, row in ipairs(inst.NS.Schema.AllRows()) do
        local leaf = tostring(row.path):match("[^.]+$"):lower()
        if leaf == "font" or leaf == "texture" or leaf == "statusbar" or leaf == "border"
            or leaf == "background" or leaf == "sound" then
            media = media + 1
            t.truthy(row.skipRender == true, row.path .. ": the library's picker draws it")
            t.truthy(row.widget ~= "Dropdown", row.path .. ": not a stock Dropdown")
        end
    end
    t.eq(media, 2, "skin.font and skin.texture")
end)
