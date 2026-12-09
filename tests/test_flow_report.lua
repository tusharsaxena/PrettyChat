-- tests/test_flow_report.lua — every settings page opens without the flow engine's stray-row report.
--
-- LibKa0s v1.130.0 (OptionsFlow minor 4, G-39 of Ka0sAddonsCommonTasks docs/2026-12-09-ADDON_POLISH)
-- reports, through geterrorhandler, a drawn row with no `subgroup` that follows a subsection in the
-- same group: it draws under that subsection's heading, which options-ui-§7 allows only for a leading
-- master switch or its note. The page still draws, so nothing else in the suite would see it. The
-- mock env defines no geterrorhandler, and the library's guard skips the report when the name is not
-- a function. So this suite installs a recorder on the env and opens every page and every tab.
--
-- red under: a schema row on any page or tab that has no subgroup and follows a subgrouped one in its
-- group (the LootHistory shape the gap was raised for).

local ctx  = _G.PC_TEST
local t    = ctx.t
local test = ctx.test

--- One instance with a recording error handler on its env. The library reads `geterrorhandler` at
--- call time through the env the loader gave it, so installing it after the load still reaches every
--- render below.
local function recorded()
    local inst = ctx.loadAddon()
    local reports = {}
    inst.env.geterrorhandler = function()
        return function(msg) reports[#reports + 1] = tostring(msg) end
    end
    return inst, reports
end

local function panelFrame(env, name)
    for _, sub in ipairs(env._settings.subcategories) do
        if sub.name == name then return sub.frame end
    end
end

--- Click every tab the page's strip carries, in strip order, then come back to the first.
local function everyTab(pageCtx)
    local layout = pageCtx and pageCtx.__tabLayout
    local buttons = layout and layout.buttons or {}
    for _, b in ipairs(buttons) do b:FireScript("OnClick") end
    if buttons[1] then buttons[1]:FireScript("OnClick") end
    return #buttons
end

test("the recorder reaches the flow engine: a stray row is reported once", function()
    -- Non-vacuity first. Without it an env the library could not see would pass the walk below with
    -- no page checked at all.
    local inst, reports = recorded()
    panelFrame(inst.env, "General"):Show()
    local H = inst.NS.Helpers
    H.RenderRows(H.__panelFor("General"), {
        { group = "Probe", subgroup = "First", type = "bool", path = "probe.a", label = "Probe A" },
        { group = "Probe", type = "bool", path = "probe.b", label = "Probe B" },
    })
    t.eq(#reports, 1, "one report for the one stray row")
    t.truthy(reports[1]:find("probe.b", 1, true), "naming the row: " .. tostring(reports[1]))
    t.truthy(reports[1]:find("First", 1, true), "and the subsection it draws under")
end)

test("every settings page and every tab opens with no stray-row report", function()
    local inst, reports = recorded()
    local env, H, L = inst.env, inst.NS.Helpers, inst.NS.L
    local tabs = 0
    for _, page in ipairs({ { "General", "General" }, { L["Categories"], "Categories" } }) do
        local frame = panelFrame(env, page[1])
        t.truthy(frame, page[1] .. " is registered")
        frame:Show()
        tabs = tabs + everyTab(H.__panelFor(page[2]))
    end
    local profiles = panelFrame(env, L["Profiles"])
    t.truthy(profiles, "Profiles is registered")
    profiles:Show()
    -- General carries Master controls and Skin; Categories one tab per message category.
    t.truthy(tabs >= 10, "the walk clicked every tab on both pages (" .. tabs .. ")")
    t.eq(#reports, 0, "no page reported a stray row: " .. table.concat(reports, " | "))
end)
