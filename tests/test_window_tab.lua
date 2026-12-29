-- tests/test_window_tab.lua — the General page's Window tab and the fade it configures (LibKa0s#98,
-- calls C1, C2 and C8 of Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER, item FF-2).
--
-- PrettyChat is frameless: it builds no window or HUD display of its own, so nothing of its own is
-- routed through the fader. What it owes is the setting: four profile rows (the fade's three and Tool window
-- scale, LibKa0s#167) from the library's O.FadeRows on a Window tab (after Master controls, before Skin), their defaults in
-- defaults/Profile.lua, and W.RegisterFade(addonName, ...) pointed at the same table, so the
-- library-built windows it shows (the debug console and its copy window) follow the player's
-- choice. The cases drive the console through the kit's fade modes: "instant" (the kit's default
-- headless) for end states, "live" with W.FadeStep for a fade under way. The last two cases (TS-1 of
-- docs/test-sim/2026-12-16/) put the one-shot previews on that path: a report (TestToConsole)
-- asked for mid fade-out, and the skin picker's eye (NS.SkinPreview) reading and reversing one.
--
-- Every case builds its own instance (tests/loader.lua), so no case inherits another's profile.

local ctx  = _G.PC_TEST
local t    = ctx.t
local test = ctx.test

local OWNER = "PrettyChat"
local PATHS = { "window.fade", "window.fadeIn", "window.fadeOut", "window.toolScale" }

--- A fresh instance and its Widgets major.
local function live()
    local inst = ctx.loadAddon()
    return inst, inst.env.LibStub("LibKa0s-Widgets-1.0")
end

--- Run `fn` with the fade mode set to `mode`, and put the kit's mode back whatever happens.
local function withMode(W, mode, fn)
    W.FadeMode(mode)
    local ok, err = pcall(fn)
    W.FadeMode(nil)
    W.FadeFinish()
    if not ok then error(err, 0) end
end

--- The console's frame, built by its first Show.
local function consoleFrame(inst)
    inst.NS.DebugLog:Show()
    local f = inst.NS.DebugLog._frameForTest
    t.truthy(f ~= nil, "the console built no frame")
    return f
end

-- ── the defaults and the rows ────────────────────────────────────────────────────────────────

test("Window tab: profile.window carries the library's fade defaults", function()
    -- red under: no window table in defaults/Profile.lua, or a default retyped away from the
    -- library's (C1: on, 0.2 s in, 0.2 s out; Tool window scale 1).
    local inst = live()
    local declared = inst.NS.ProfileDefaults.profile.window
    t.truthy(type(declared) == "table", "defaults/Profile.lua declares no profile.window")
    local O = inst.env.LibStub("LibKa0s-Options-1.0")
    local lib = O.FadeDefaults({ toolScale = true })
    for _, k in ipairs({ "fade", "fadeIn", "fadeOut", "toolScale" }) do
        t.eq(declared[k], lib[k], "profile.window." .. k .. " differs from lib.FadeDefaults")
        t.eq(inst.NS.db.profile.window[k], lib[k], "a fresh profile's window." .. k)
    end
end)

test("Window tab: four General rows from O.FadeRows, in the library's order and words", function()
    -- red under: rows hand-written instead of taken from FadeRows (the words or the range drift),
    -- rows on another page or group, or a slider range moved off the library's (C1: 0 to 1 s in 0.05 steps).
    local inst = live()
    local S = inst.NS.Schema
    local O = inst.env.LibStub("LibKa0s-Options-1.0")
    local lib = O.FadeRows({ base = "window", toolScale = true })
    for i, path in ipairs(PATHS) do
        local row = S.FindByPath(path)
        t.truthy(row ~= nil, path .. " is not a schema row")
        t.eq(row.category, "General", path .. ": category")
        t.eq(row.page, "General", path .. ": page")
        t.eq(row.group, "Window", path .. ": the Window tab's group")
        t.eq(row.label, lib[i].label, path .. ": the library's label")
        t.eq(row.type, lib[i].type, path .. ": type")
        t.eq(row.default, lib[i].default, path .. ": default")
        t.eq(row.min, lib[i].min, path .. ": min")
        t.eq(row.max, lib[i].max, path .. ": max")
        t.eq(row.step, lib[i].step, path .. ": step")
        t.truthy(row.noReapply == true, path .. ": a fade write must not re-apply every chat string")
    end
    t.eq(inst.NS.Schema.validation.failed, 0, "every window row resolves to a declared default")
end)

-- LK-167 (LibKa0s#167, v1.148.0): FadeRows' opt-in fourth row, the size of the library's own windows.
test("Window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
    -- red under: FadeRows without `toolScale` (three rows), or a profile default without the key
    local inst, W = live()
    local rows = {}
    for _, r in ipairs(inst.NS.Schema.RowsByCategory("General")) do
        if r.page == "General" and r.group == "Window" then rows[#rows + 1] = r end
    end
    t.eq(#rows, 4, "the Window tab holds four rows")
    local row = rows[4]
    t.eq(row.path, "window.toolScale"); t.eq(row.type, "number")
    t.eq(row.label, "Tool window scale")
    t.eq(row.default, 1); t.eq(row.min, 0.5); t.eq(row.max, 2); t.eq(row.step, 0.05)
    t.eq(row.disabledIf, nil, "the fade switch does not dim it")
    t.eq(inst.NS.db.profile.window.toolScale, 1, "stored in the profile")
    t.eq(W.ToolScale(OWNER), 1, "the fade source answers it")
    inst.NS.Schema.Set("window.toolScale", 1.5)
    t.eq(W.ToolScale(OWNER), 1.5, "a write reaches the library")
end)

test("Window tab: a new Tool window scale reaches the open debug console at once", function()
    -- red under: a host onChange in place of the library's (the console keeps its size until reopened)
    local inst = live()
    local f = consoleFrame(inst)
    t.truthy(f ~= nil and f:IsShown(), "the console is open")
    local got = {}
    f.SetScale = function(_, s) got[#got + 1] = s end
    f.GetScale = function() return got[#got] or 1 end
    inst.NS.Schema.Set("window.toolScale", 1.5)
    t.eq(#got, 1, "resized while open"); t.eq(got[1], 1.5, "the new scale")
    inst.NS.Schema.Set("window.toolScale", 1)
    t.eq(#got, 2, "and back"); t.eq(got[2], 1, "the default")
end)

-- R2-PC (LibKa0s#179, v1.149.0): the tooltip is composed from the windows settings/SchemaWindow.lua names.
-- This addon opens three of the library's seven, and being frameless it has no Master scale row.
test("Window tab: Tool window scale's tooltip names this addon's own tool windows, no Master scale", function()
    -- red under: `toolScale = true` (no window named), a window this addon cannot open named, one it
    -- opens left out, or masterScale passed
    local S = live().NS.Schema
    local tip = S.FindByPath("window.toolScale").desc
    for word, here in pairs({ ["debug console"] = true, copy = true, ["skin picker"] = true, export = false,
        simulator = false, performance = false, icon = false, ["Master scale"] = false }) do
        t.eq(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
    end
    for _, row in ipairs(S.RowsByCategory("General")) do
        t.truthy(row.label ~= "Master scale", "a Master scale row the tooltip would have to name")
    end
    t.eq(tip, "Scales this addon's debug console, copy and skin picker windows.")
end)

test("Window tab: the General strip reads Master controls, Window, Skin", function()
    -- red under: the Window rows declared after the skin rows (Window after Skin), or before the
    -- Master controls splice (Window first); standard v2.133.0 places it after the schema-drawn
    -- General tabs and before Skin.
    local inst = live()
    local env = inst.env
    for _, sub in ipairs(env._settings.subcategories) do
        if sub.name == "General" then sub.frame:Show() end
    end
    local names = {}
    for i, b in ipairs(inst.NS.Helpers.__panelFor("General").__tabLayout.buttons) do names[i] = b.text end
    t.eq(table.concat(names, ","), "Master controls,Window,Skin")
end)

-- ── the config the library reads ─────────────────────────────────────────────────────────────

test("Window tab: a write reaches the fader's config for this owner", function()
    -- red under: no W.RegisterFade(addonName, ...) in OnInitialize (the library reads its
    -- defaults whatever the player chose), or a source pointing at another table than the rows'.
    local inst, W = live()
    t.truthy(inst.NS.Schema.Set("window.fadeIn", 0.5), "the write was refused")
    t.truthy(inst.NS.Schema.Set("window.fadeOut", 0.35), "the write was refused")
    local on, fin, fout = W.FadeConfig(OWNER)
    t.eq(on, true)
    t.eq(fin, 0.5, "fade-in duration")
    t.eq(fout, 0.35, "fade-out duration")
    t.eq(inst.NS.db.profile.window.fadeIn, 0.5, "the write is stored in the profile")
    inst.NS.Schema.Set("window.fade", false)
    t.eq((W.FadeConfig(OWNER)), false, "the switch off reaches the config")
end)

test("Window tab: the two sliders are disabled while the fade is off", function()
    -- red under: rows built without the owner (FadeRows then attaches no disabledIf).
    local inst = live()
    local S = inst.NS.Schema
    local fin = S.FindByPath("window.fadeIn")
    t.truthy(type(fin.disabledIf) == "function", "fadeIn has no disabledIf")
    t.falsy(fin.disabledIf(), "enabled while the fade is on")
    S.Set("window.fade", false)
    t.truthy(fin.disabledIf(), "disabled once the fade is off")
    t.truthy(S.FindByPath("window.fadeOut").disabledIf(), "fadeOut too")
end)

test("Window tab: a profile reset puts the defaults back", function()
    -- red under: the rows storing outside db.profile (a reset leaves them).
    local inst, W = live()
    t.truthy(inst.NS.Schema.Set("window.fade", false), "the write was refused")
    t.truthy(inst.NS.Schema.Set("window.fadeIn", 0.8), "the write was refused")
    t.truthy(inst.NS.Schema.Set("window.toolScale", 1.5), "the write was refused")
    t.eq((W.FadeConfig(OWNER)), false, "the switch off reached the config before the reset")
    inst.NS.db:ResetProfile()
    local on, fin = W.FadeConfig(OWNER)
    t.eq(on, true)
    t.eq(fin, 0.2)
end)

-- ── the library windows follow it (the debug console) ────────────────────────────────────────

test("Window tab: the console fades out over the configured time, then hides", function()
    -- red under: the console's hide not following this owner's config (no RegisterFade), or an
    -- IsShown that still answers the frame's state mid fade-out (the checkbox would lag).
    local inst, W = live()
    local f = consoleFrame(inst)
    inst.NS.Schema.Set("window.fadeOut", 0.4)
    withMode(W, "live", function()
        inst.NS.DebugLog:Hide()
        t.eq(W.FadeIsFading(f), "out", "a fade-out runs")
        t.falsy(inst.NS.DebugLog:IsShown(), "the console reads closed from the start of the fade-out")
        t.truthy(f:IsShown(), "the frame is still on screen mid-fade")
        W.FadeStep(0.3)
        t.truthy(f:IsShown(), "not hidden before the configured 0.4 s")
        W.FadeStep(0.2)
        t.falsy(f:IsShown(), "hidden once the fade-out ends")
        t.eq(W.FaderOf(f):Alpha(), 1, "the resting alpha is put back after the hide")
    end)
end)

test("Window tab: the console fades in to full strength, and a show mid fade-out reverses it", function()
    -- red under: a show during the fade-out that re-hides or restarts from 0 (C5).
    local inst, W = live()
    local f = consoleFrame(inst)
    inst.NS.DebugLog:Hide()
    withMode(W, "live", function()
        inst.NS.DebugLog:Show()
        t.eq(W.FadeIsFading(f), "in", "a fade-in runs")
        W.FadeStep(1)
        t.eq(W.FaderOf(f):Alpha(), 1, "shown at the resting alpha")
        inst.NS.DebugLog:Hide()
        W.FadeStep(0.1)
        local mid = W.FaderOf(f):Alpha()
        t.truthy(mid > 0 and mid < 1, "partway out")
        inst.NS.DebugLog:Show()
        t.eq(W.FadeIsFading(f), "in", "the second press reverses into a fade-in")
        t.truthy(inst.NS.DebugLog:IsShown(), "and the console reads open")
        W.FadeStep(1)
        t.truthy(f:IsShown(), "still on screen")
        t.eq(W.FaderOf(f):Alpha(), 1, "back at full strength")
    end)
end)

test("Window tab: with the fade off, or at 0 s, the console hides at once", function()
    -- red under: the switch or a 0 s duration ignored (C1: 0 = no fade).
    local inst, W = live()
    local f = consoleFrame(inst)
    withMode(W, "live", function()
        inst.NS.Schema.Set("window.fade", false)
        inst.NS.DebugLog:Hide()
        t.falsy(f:IsShown(), "the switch off hides at once")
        t.eq(W.FadeIsFading(f), nil)
        inst.NS.Schema.Set("window.fade", true)
        inst.NS.Schema.Set("window.fadeIn", 0)
        inst.NS.DebugLog:Show()
        t.eq(W.FadeIsFading(f), nil, "0 s shows at once")
        t.eq(W.FaderOf(f):Alpha(), 1)
    end)
end)

-- ── the one-shot previews reach the console through the fader (TS2-1) ────────────────────────

test("Window tab: a report asked for during the console's fade-out reverses it and lands its lines", function()
    -- red under: a report reveal that reads the frame's physical IsShown (the console is still on
    -- screen mid fade-out, so the Show is skipped and the fade-out hides the report), or a
    -- TestToConsole that writes the report somewhere other than the console.
    local inst, W = live()
    local f = consoleFrame(inst)
    withMode(W, "live", function()
        inst.NS.DebugLog:Hide()
        W.FadeStep(0.1)
        t.eq(W.FadeIsFading(f), "out", "the console is fading out")
        inst.addon:TestToConsole({ kind = "category", value = "Loot" })
        t.eq(W.FadeIsFading(f), "in", "the report turns the fade round")
        t.truthy(inst.NS.DebugLog:IsShown(), "the console reads open")
        W.FadeStep(1)
        t.truthy(f:IsShown(), "still on screen once the fade ends")
        t.eq(W.FaderOf(f):Alpha(), 1, "at full strength")
        t.truthy(inst.NS.DebugLog:FindLine("Category: Loot"), "the report's lines landed in the console")
    end)
end)

test("Window tab: the picker's eye reads the console closed mid fade-out, and its enter reverses without a second sample", function()
    -- red under: the eye's state read from the frame (it would answer open while the console
    -- fades out, so the eye stays lit over a closing console), or an enter that re-samples a
    -- console this showing already filled.
    local inst, W = live()
    local NS = inst.NS
    NS.HideSkinPicker()
    NS.DebugLog:Hide()
    NS.DebugLog:Clear()
    local eye = NS.SkinPreview
    eye.enter()
    t.truthy(eye.isActive(), "the enter opened the console")
    -- The sample fills a step a frame from the next frame on (PL-R-PrettyChat STEP).
    for _ = 1, 50 do
        if not NS.SamplePending() then break end
        inst.env.__fireTimers()
    end
    t.truthy(NS.DebugLog:FindLine("sample of every format string"), "with the sample")
    local f = NS.DebugLog._frameForTest
    t.truthy(f ~= nil, "the console built no frame")
    local lines = NS.DebugLog:BufferSize()
    withMode(W, "live", function()
        eye.exit()
        t.falsy(eye.isActive(), "the eye reads off from the start of the fade-out")
        t.falsy(eye.isShown(), "and the console not shown")
        t.truthy(f:IsShown(), "while the frame is still on screen")
        W.FadeStep(0.1)
        eye.enter()
        t.eq(W.FadeIsFading(f), "in", "the enter turns the fade round")
        t.truthy(eye.isActive(), "the eye reads on")
        W.FadeStep(1)
        t.eq(W.FaderOf(f):Alpha(), 1, "back at full strength")
        t.eq(NS.DebugLog:BufferSize(), lines, "the sample was not written twice")
    end)
end)
