-- tests/save_box_bench.lua — AceGUI EditBoxes that behave as the client's do, for the save box cases
-- (tests/test_save_boxes.lua). The kit's fake has no real edit frame, so on it a settings row's text
-- box falls back to a plain box with no state.
--
-- Not a suite: it registers no case and is not in tests/run.lua's list. Called with ONE instance's
-- environment, which it changes for good (tests/loader.lua builds a fresh one per call):
--
--   local bench = dofile(ctx.root .. "/tests/save_box_bench.lua")(inst.env)
--   bench.type(widget, "text")           -- the player clicks into the box and types
--   bench.press(widget, "Enter")         -- or "Escape"
--   bench.click(widget)                  -- the Save button inside the box
--   bench.leave(widget)                  -- the keys go elsewhere
--   bench.wait()                         -- the two green seconds pass
--   bench.edge(widget), bench.word(widget)
--
-- Modeled, because the save box leans on it: SetText fires OnTextChanged, HookScript chains, focus moves
-- only on a change, hooksecurefunc runs its hook on an edit box, and a container releases its children.

return function(env)
    local B, green = {}, {}

    local function fire(eb, name, ...)
        local script = eb.__sb.scripts[name]
        if script then script(eb, ...) end
    end

    local function editFrame()
        local eb = env.CreateFrame("EditBox")
        local sb = { scripts = {}, text = "", focus = false }
        eb.__sb = sb
        rawset(eb, "SetScript", function(_, name, fn) sb.scripts[name] = fn end)
        rawset(eb, "GetScript", function(_, name) return sb.scripts[name] end)
        rawset(eb, "HookScript", function(_, name, fn)
            local had = sb.scripts[name]
            sb.scripts[name] = function(...)
                if had then had(...) end
                return fn(...)
            end
        end)
        rawset(eb, "SetText", function(self, text)
            sb.text = tostring(text)
            fire(self, "OnTextChanged", false)
        end)
        rawset(eb, "GetText", function() return sb.text end)
        rawset(eb, "SetTextInsets", function(_, ...) sb.insets = { ... } end)
        rawset(eb, "HasFocus", function() return sb.focus end)
        rawset(eb, "SetFocus", function(self)
            if sb.focus then return end
            sb.focus = true
            fire(self, "OnEditFocusGained")
        end)
        rawset(eb, "ClearFocus", function(self)
            if not sb.focus then return end
            sb.focus = false
            fire(self, "OnEditFocusLost")
        end)
        return eb
    end

    -- AceGUIWidget-EditBox.lua's own methods and scripts, the ones the save box meets.
    local function editBox(w)
        local eb, base = editFrame(), w.SetDisabled
        w.editbox = eb
        w.SetText = function(_, text) eb:SetText(text or "") end
        w.GetText = function() return eb:GetText() end
        w.SetFocus = function() eb:SetFocus() end
        w.ClearFocus = function() eb:ClearFocus() end
        w.DisableButton = function(self, off) self.disablebutton = off end
        w.SetDisabled = function(self, off)
            if base then base(self, off) end
            self.disabled = off
            if off then eb:ClearFocus() end
        end
        eb:SetScript("OnEnterPressed", function() w:Fire("OnEnterPressed", eb:GetText()) end)
        eb:SetScript("OnEscapePressed", function() eb:ClearFocus() end)
    end

    local gui = env.LibStub("AceGUI-3.0", true)
    local create, hook, after = gui.Create, env.hooksecurefunc, env.C_Timer.After
    gui.Create = function(self, wtype)
        local w = create(self, wtype)
        if wtype == "EditBox" then editBox(w) end
        w.ReleaseChildren = function(group)
            local kids = group.children or {}
            group.children = {}
            for _, kid in ipairs(kids) do gui:Release(kid) end
            return group
        end
        return w
    end
    env.hooksecurefunc = function(target, name, fn)
        if type(target) ~= "table" or target.type ~= "EditBox" then return hook(target, name, fn) end
        local had = target[name]
        target[name] = function(...)
            local a = had(...)
            fn(...)
            return a
        end
    end
    -- The green seconds alone are held here; every other timer stays the kit's (env.__fireTimers).
    env.C_Timer.After = function(delay, fn)
        if delay == 2 then green[#green + 1] = fn else return after(delay, fn) end
    end

    function B.type(w, text)
        w.editbox:SetFocus()
        w.editbox.__sb.text = text
        fire(w.editbox, "OnTextChanged", true)
    end
    function B.press(w, key) fire(w.editbox, "On" .. key .. "Pressed") end
    function B.leave(w) w.editbox:ClearFocus() end
    function B.wait()
        local due = green
        green = {}
        for _, fn in ipairs(due) do fn() end
    end

    local function face(w) return rawget(w.editbox, "__lkSaveBox").face end
    function B.click(w) local b = face(w).save; b:GetScript("OnClick")(b) end
    function B.edge(w) return face(w).edge:IsShown() end
    function B.word(w) return face(w).label:GetText() end

    return B
end
