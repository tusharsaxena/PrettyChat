-- tests/test_launcher_skin_entry.lua — the launcher menu offers "Open skin selector" (SF-FIX, LibKa0s
-- Launcher minor 6), and that entry runs this addon's picker verb.
--
-- Behavioral, not a source grep (PCS-17): the menu is opened through tests/mock_menu.lua, the entry is
-- pressed as a player presses it, and NS.RunSkinVerb, the act `/pc skin` runs, is spied. The library
-- offers the entry only when the descriptor passes `openSkinPicker` and the owner is a registered skin
-- owner, so a dropped or miswired field turns this red.

local ctx = _G.PC_TEST
local t, test = ctx.t, ctx.test

local makeMenu = dofile(ctx.root .. "/tests/mock_menu.lua")

local function withBroker(mocks)
    local ldb = mocks.LibStub:NewLibrary("LibDataBroker-1.1", 4)
    ldb.objects = {}
    function ldb:NewDataObject(name, obj)
        if self.objects[name] then return nil end
        self.objects[name] = obj
        return obj
    end
    function ldb:GetDataObjectByName(name) return self.objects[name] end
    local icons = mocks.LibStub:NewLibrary("LibDBIcon-1.0", 50)
    function icons.Register() end
    function icons.Show() end
    function icons.Hide() end
end

--- A wired instance with the fake context-menu API, its menu, and a spy on NS.RunSkinVerb.
local function withSpiedMenu()
    local menu
    local inst = ctx.loadAddon({ mock = function(mocks)
        withBroker(mocks)
        menu = makeMenu(mocks)
    end })
    local calls = 0
    inst.NS.RunSkinVerb = function() calls = calls + 1 end
    return inst, menu, function() return calls end
end

test("Launcher: the menu's Open skin selector entry runs NS.RunSkinVerb once", function()
    local inst, menu, calls = withSpiedMenu()
    inst.NS.Launcher:Object().OnClick({}, "RightButton")
    local m = menu.last
    t.truthy(m, "right-click opened the context menu")
    t.truthy(m:FindButton("Open skin selector"), "the menu offers Open skin selector")
    m:Press("Open skin selector")
    t.eq(calls(), 1, "pressing it ran the skin verb exactly once")
end)

test("Launcher: Open skin selector is grayed while disabled and runs nothing", function()
    local inst, menu, calls = withSpiedMenu()
    inst.addon:OnSlashCommand("disable")
    inst.NS.Launcher:Object().OnClick({}, "RightButton")
    local b = menu.last:FindButton("Open skin selector")
    t.truthy(b, "the entry is still drawn while disabled")
    t.eq(b.enabled, false, "but grayed, as the disabled gate refuses `skin`")
    t.eq(menu.last:Press("Open skin selector"), nil, "a grayed entry cannot be pressed")
    t.eq(calls(), 0, "and the skin verb did not run")
end)
