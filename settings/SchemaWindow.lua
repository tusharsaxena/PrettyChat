local addonName, NS = ...

-- settings/SchemaWindow.lua — the window.* rows of the settings schema: the General page's Window
-- tab (LibKa0s#98, calls C1 and C2 of Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER/).
-- settings/Schema.lua calls Schema.InstallWindowRows after the message categories and before the
-- skin rows, so the General strip reads Master controls, Window, Skin (standard v2.133.0: the Window
-- tab after the schema-drawn General tabs, before Skin).

local PrettyChat = LibStub("AceAddon-3.0"):GetAddon("PrettyChat")

NS.Schema = NS.Schema or {}
local Schema = NS.Schema

-- ---------------------------------------------------------------------
-- General ▸ Window
--
-- THE ROWS ARE THE LIBRARY'S. LibKa0s-Options-1.0's FadeRows (OptionsAppearance minor 9) answers
-- the rows, their words, their range and their order: "Fade windows and displays", "Fade-in
-- duration (s)" and "Fade-out duration (s)", 0 to 1 s in 0.05 steps, the two sliders disabled while
-- the fade is off (read through LibKa0s-Widgets-1.0's FadeConfig for this owner, which
-- core/PrettyChat.lua registers). `toolScale` adds the fourth, Tool window scale (LibKa0s#167): 0.5 to 2,
-- its own onChange resizing the library's open windows. The library form, because the options instance does not exist
-- yet while this file runs (settings/OptionsSetup.lua builds it after settings/Schema.lua), and the
-- owner is passed explicitly for the same reason the instance member would default it.
--
-- What stays here is the half the library cannot know: the stored path (db.profile.window, declared
-- in defaults/Profile.lua) and the get/set pair behind each row, exactly as the skin rows carry
-- theirs. `noReapply`: a fade write changes no chat string, so the write seam's `announce` skips
-- the ApplyStrings pass and keeps the panel refresh, which is what moves the sliders' disabled
-- state. Nothing else needs telling: the fader reads the table at every show and hide.
--
-- WITHOUT THE LIBRARY the rows are still SETTINGS, so they stay in the schema the way the composed
-- Master controls rows do on that path (settings/OptionsSetup.lua's stub): the leaves only, path,
-- type and the declared default, and nothing the library presents with. There is nothing to fade
-- on that path, but `/pc get|set window.fade` and the profile reset still reach the stored value,
-- and tests/test_libka0s.lua's row-count comparison holds the two paths equal.
-- ---------------------------------------------------------------------

local WINDOW_DEFAULTS = NS.ProfileDefaults.profile.window
local BASE = "window"
-- The leaves in the library's order, for the degraded path only.
local LEAVES = { { "fade", "bool" }, { "fadeIn", "number" }, { "fadeOut", "number" },
                 { "toolScale", "number" } }

-- What Tool window scale's tooltip names (LibKa0s#179): the library windows this addon opens and no
-- others, so one added here one day joins the list. No masterScale: a frameless addon has no such row.
local TOOL_SCALE = { windows = { "debugConsole", "copy", "skinPicker" } }

local OptionsLib = LibStub and LibStub("LibKa0s-Options-1.0", true)

local function windowStore()
    local db = PrettyChat.db
    return db and db.profile and db.profile.window
end

--- The library's rows, or the degraded leaves.
local function fadeRows()
    if OptionsLib and type(OptionsLib.FadeRows) == "function" then
        return OptionsLib.FadeRows({ base = BASE, page = "General", owner = addonName,
                                     toolScale = TOOL_SCALE })
    end
    local out = {}
    for i, leaf in ipairs(LEAVES) do
        out[i] = { path = BASE .. "." .. leaf[1], key = leaf[1], type = leaf[2], page = "General",
                   group = "Window" }
    end
    return out
end

--- Adds the window.* rows through settings/Schema.lua's addRow.
function Schema.InstallWindowRows(addRow)
    for _, row in ipairs(fadeRows()) do
        local leaf = row.key
        row.leaf      = leaf
        row.category  = "General"
        row.kind      = "window"
        row.noReapply = true
        -- The host's declared default, which equals the library's (tests/test_window_tab.lua).
        row.default   = WINDOW_DEFAULTS[leaf]
        row.get       = function()
            local store = windowStore()
            local v = store and store[leaf]
            if v == nil then return WINDOW_DEFAULTS[leaf] end
            return v
        end
        row.set       = function(v)
            local store = windowStore()
            if store then store[leaf] = v end
        end
        addRow(row)
    end
end
