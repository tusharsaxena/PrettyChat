-- tests/wow_mock.lua
--
-- PrettyChat's EXTENDER over the shared kit's mock_base (testing-§1). The base
-- builder owns everything universal — LibStub with a real NewLibrary, AceDB's
-- merge-in-place copyDefaults, AceConsole's :Print clobber, the AceGUI widget
-- recorder, the Settings registrars, the timer queue. This file overwrites the
-- handful of keys PrettyChat genuinely needs differently, and adds the ones the
-- base deliberately omits.
--
-- ── Why this is an extender and not a swap ──────────────────────────────────
--
-- The base's own README names the divergence that forces most of what follows:
-- its `CreateTexture` / `CreateFontString` answer from the frame stub's
-- metatable and therefore return THE FRAME ITSELF. PrettyChat's debug console
-- hangs three distinct FontStrings off one title bar (the title, the ON/OFF
-- toggle label, the line counter) and asserts on each independently, so an
-- aliased FontString would make `frame.debugToggle.text` read back the window
-- TITLE and the header-label case would pass on the wrong string. WhatGroup's
-- and KickCD's mocks make them distinct for the same reason and the kit README
-- agrees they are right; this is the third.
--
-- The documented overrides, each with the reason it cannot come from the base:
--
--   1.  CreateFrame           — a registry (`_frames.all` / `.byName`) so a suite
--                               can reach `PrettyChatDebugWindow` by its global
--                               name, which is the only handle on a window the
--                               console keeps private.
--   2.  frame CreateFontString / CreateTexture
--                             — distinct objects (see above).
--   3.  frame Show/Hide       — FIRE the OnShow/OnHide scripts and hooks. The
--                               base tracks `__shown` only; every settings page
--                               builds its body on first OnShow, so a Show that
--                               did not fire would leave the whole panel layer
--                               untestable.
--   4.  frame setters/getters — SetText/GetText, SetSize/GetWidth/GetHeight and
--                               GetTextColor return real values (fidelity rule 2):
--                               the header divider tints from `titleFS:GetTextColor()`.
--   5.  ScrollingMessageFrame — AddMessage/Clear recording into `.messages`, plus
--                               numeric GetMaxScrollRange/GetScrollOffset, so the
--                               console's scroll sync walks its whole body.
--   6.  DEFAULT_CHAT_FRAME    — records `.messages`. The base's stub frame answers
--                               AddMessage from the metatable and keeps nothing,
--                               which would silence every chat assertion in the suite.
--   7.  Settings              — records categories / subcategories / addonCategories
--                               and OpenToCategory calls, so a suite can assert WHICH
--                               category the panel-open asked for, and how many times.
--                               The base records only the last main panel.
--   8.  SettingsPanel = nil   — the base ships a stub frame whose metatable answers
--                               every PascalCase key with a self-returning function, so
--                               the library's private category-tree walk would appear to
--                               SUCCEED against a stub rather than take the guarded
--                               fallback a live client can actually hit.
--   9.  AceAddon NewAddon     — the kit's own (revision 17), handed the name and the
--                               mixin list so it takes its faithful path: it names
--                               the object, registers it for GetAddon and embeds
--                               AceConsole, whose RegisterChatCommand records into
--                               AceConsole.commands. Only `Print` is layered on
--                               top: the kit's mixin writes to the harness
--                               process's DEFAULT_CHAT_FRAME global, which is never
--                               set, so a missing reclaim would print NOTHING and
--                               test_libka0s's reclaim case would read the last
--                               [PC] line in the transcript and pass.
--  10.  AceGUI Create         — adds `:Fire(name, ...)` beside the base's `__fire`
--                               and mirrors creation order into `_widgets`.
--  11.  C_AddOns / GetAddOnMetadata
--                             — deliberately absent from the base so a Compat shim's
--                               fallback branch stays drivable; added here, where this
--                               addon's own tests manage them.
--  12.  StaticPopup_Show      — records into `_popupsShown`; the base no-ops it.
--  13.  GameTooltip AddLine   — records into `.lines` so a tooltip body is assertable.
--  14.  YES / NO / GameFont*  — plain globals the base has no reason to carry.
--  15.  frame RegisterEvent / UnregisterEvent
--                             — RECORDED into `_events`, for the reason the base gives
--                               for recording AceEvent's: the combat watcher in
--                               modules/Override.lua registers its two events only
--                               while a combat-scoped General visibility is stored, and
--                               that gating is invisible to a test unless the frame
--                               remembers what is currently registered. The base's
--                               frame stub answers both from its PascalCase catch-all
--                               and keeps nothing.
--  16.  AceDBOptions / AceConfig / AceConfigDialog
--                             — the Profiles page's three libraries (settings/Profiles.lua),
--                               which the base deliberately omits. The options table
--                               remembers the db it was built over, the registry what was
--                               registered under which app name, and the dialog COUNTS its
--                               Opens, which is how a case tells a page that redrew from one
--                               that did not. Modeled on ConsumableMaster's and MultiMeters'.
--  17.  _G = M               — see below.
--
-- ── `_G` is the mock table itself ───────────────────────────────────────────
--
-- PrettyChat's whole feature is rewriting `_G[GLOBALNAME]`, and `tests/loader.lua`
-- builds a FRESH mock per instance, so pointing `_G` back at the mock is what
-- gives each loaded instance its own isolated global-string table: a write in
-- ApplyStrings lands in the same table the suite reads back through `inst.env`.
-- The kit loader's env resolves unknown keys to the real `_G`, which stays the
-- home of the standard Lua library and nothing else.

local base = dofile("tests/_kit/mock_base.lua")

-- Metadata returned by C_AddOns.GetAddOnMetadata. Module-level so `ctx.mock.metadata`
-- and every built environment name the same table.
local METADATA = {
    Version     = "1.7.0",
    Notes       = "Prettier chat messages",
    Title       = "Ka0s Pretty Chat",
    IconTexture = "2056011",
}

-- ---- the richer frame stub -------------------------------------------------

local frameMethods = {}

-- The kit method names this file's own `frameMethods` has to OWN. Every one of
-- them is rawset onto the kit's stub, so it would shadow the metatable below and
-- this repo's richer version would never be reached. Cleared per frame, by name,
-- so a method the kit adds later arrives rather than being silently masked.
--
-- Everything NOT on this list is deliberately the kit's: the event methods (see
-- newFrame's comment), the enabled tracking, SetAtlas and the geometry opt-in.
local SHADOWED = {
    "Show", "Hide", "SetShown", "IsShown", "IsVisible",
    "SetScript", "GetScript", "HookScript", "__fire",
    "GetName", "GetHeight", "GetWidth",
}

-- ── WHY EVERY FRAME IS BUILT ON THE KIT'S TRACKED STUB ──────────────────────
--
-- `adopt` is the build's own `M.__stubFrame` — the kit's TRACKED frame factory,
-- captured before this file overwrites the key. Building on it puts every frame
-- this addon makes into the build's frame set, which is the only reason
-- `M.__registrations()` and `M.__shownFrames()` can see them at all.
--
-- That is not tidiness. tests/test_disabled.lua's whole subject is the
-- REGISTRATION SET (slash-commands-§7), and until this line existed the combat
-- watcher — the one frame this addon registers anything on — was invisible to the
-- kit's registry, so the suite would have asserted "nothing is registered" over a
-- table this repo's frames never reached. A stand-down suite that passes over an
-- empty survey is the draw gate wearing the test's clothes.
--
-- The EVENT methods are therefore the kit's, not this file's: `RegisterEvent`,
-- `UnregisterEvent`, `IsEventRegistered`, `RegisterUnitEvent` and
-- `UnregisterAllEvents` all record into `__frameEvents` / `__unitEvents`, which is
-- what the registry reads. `_events` stays readable as this repo's suites spell
-- it, through the metatable below rather than as a second table — a copy would go
-- stale the first time `UnregisterAllEvents` replaced the kit's.
local function newFrame(name, adopt)
    local f = adopt and adopt() or {}
    for _, key in ipairs(SHADOWED) do rawset(f, key, nil) end

    f.__adopt   = adopt
    f._name     = name
    f._shown    = true
    -- `__shown` is the kit's, and it keeps the kit's meaning: FALSE until something
    -- calls Show. `_shown` keeps this repo's, which is WoW's own default for a
    -- fresh CreateFrame. Two questions, deliberately: "is this frame visible" and
    -- "did this addon ever show it", and a stand-down suite asks the second.
    f.__shown   = f.__shown or false
    f._scripts  = f.__scripts or {}   -- script name -> primary handler; the kit's table
    f.__scripts = f._scripts
    f._hooks    = {}                  -- script name -> { handler, ... }
    f._width    = 600
    f._height   = 400
    f._children = {}
    f.messages  = {}                  -- ScrollingMessageFrame line sink

    return setmetatable(f, {
        __index = function(self, k)
            -- The kit's live event table under the name this repo's suites read.
            -- Answered rather than stored: UnregisterAllEvents REPLACES the kit's
            -- table, and an alias taken once would go on reporting the old one.
            if k == "_events" then return rawget(self, "__frameEvents") end
            local m = frameMethods[k]
            if m then return m end
            -- PascalCase => an (unmodeled) WoW method: inert, self-returning.
            -- Anything else => an addon-owned field that genuinely is nil. A
            -- catch-all answering lowercase keys with a truthy function would
            -- silently invert every `if not panel.defaultsBtn` guard in the addon.
            if type(k) == "string" and k:find("^%u") then
                return function(_) return self end
            end
            return nil
        end,
    })
end

function frameMethods:SetScript(script, handler)
    self._scripts[script] = handler
    return self
end

function frameMethods:GetScript(script)
    return self._scripts[script]
end

function frameMethods:HookScript(script, handler)
    self._hooks[script] = self._hooks[script] or {}
    table.insert(self._hooks[script], handler)
    return self
end

-- Run a script + every hook attached to it, in registration order.
function frameMethods:FireScript(script, ...)
    local primary = self._scripts[script]
    if primary then primary(self, ...) end
    for _, h in ipairs(self._hooks[script] or {}) do h(self, ...) end
    return self
end

-- The kit's own name for the same thing, so a suite written to the kit idiom
-- and one written to this repo's drive the same handler.
frameMethods.__fire = frameMethods.FireScript

-- BOTH flags move together. `_shown` is this repo's (WoW's default-visible frame);
-- `__shown` is the kit's, which `M.__shownFrames()` surveys. Writing one and not
-- the other would leave a stand-down suite reading a screen nobody drew on.
function frameMethods:Show()
    self._shown, self.__shown = true, true
    return self:FireScript("OnShow")
end

function frameMethods:Hide()
    self._shown, self.__shown = false, false
    return self:FireScript("OnHide")
end

function frameMethods:SetShown(v)
    if v then return self:Show() end
    return self:Hide()
end

function frameMethods:IsShown() return self._shown and true or false end
function frameMethods:IsVisible() return self._shown and true or false end

function frameMethods:GetName() return self._name end

function frameMethods:SetText(text) self.text = text; return self end
function frameMethods:GetText() return self.text end

function frameMethods:SetWidth(w)  self._width  = w; return self end
function frameMethods:SetHeight(h) self._height = h; return self end
function frameMethods:SetSize(w, h) self._width, self._height = w, h; return self end
function frameMethods:GetWidth()  return self._width  end
function frameMethods:GetHeight() return self._height end

function frameMethods:GetTextColor() return 1, 1, 1, 1 end

-- GameTooltip surface: SetText lands in `text` (above) and each AddLine is
-- recorded, so a suite can read back what a tooltip would show.
function frameMethods:AddLine(text)
    self.lines = self.lines or {}
    self.lines[#self.lines + 1] = text
    return self
end

-- Distinct child objects, NOT the frame itself — the base's documented divergence.
function frameMethods:CreateFontString()
    -- Through the SAME adopter the parent was built with, so a child is surveyed
    -- by the build that made it rather than by whichever build happened to be the
    -- last one constructed.
    local fs = newFrame(nil, rawget(self, "__adopt"))
    table.insert(self._children, fs)
    return fs
end

function frameMethods:CreateTexture()
    local tex = newFrame(nil, rawget(self, "__adopt"))
    table.insert(self._children, tex)
    return tex
end

-- ScrollingMessageFrame surface. The scroll getters return real numbers so the
-- console's UpdateScrollBar walks its whole body instead of bailing at the type guard.
function frameMethods:AddMessage(msg)
    self.messages[#self.messages + 1] = msg
    return self
end

function frameMethods:Clear()
    for i = #self.messages, 1, -1 do self.messages[i] = nil end
    return self
end

function frameMethods:GetMaxScrollRange() return self._maxScroll or 0 end
function frameMethods:GetScrollOffset()   return self._scrollOffset or 0 end
function frameMethods:SetScrollOffset(v)  self._scrollOffset = v; return self end

function frameMethods:SetMinMaxValues(lo, hi)
    self._min, self._max = lo, hi
    return self
end

function frameMethods:SetValue(v) self._value = v; return self end
function frameMethods:GetValue()  return self._value end

-- ---- the builder -----------------------------------------------------------

local function build()
    local M = base()

    -- `_G` is this table. See the header.
    M._G = M
    M.__metadata = METADATA

    -- 1/2/3/4/5 — the richer frame, plus the creation registry.
    local frames = { all = {}, byName = {} }
    M._frames = frames
    -- CAPTURED BEFORE THE OVERWRITE. This is the kit's tracked factory, and every
    -- frame below is built on it (see newFrame's header) so the kit's registration
    -- and shown-frame surveys can see this addon's frames at all.
    local adopt = M.__stubFrame
    local function make(name) return newFrame(name, adopt) end
    M.__stubFrame = make
    M.CreateFrame = function(frameType, name, parent)
        local f = make(name)
        -- Recorded the way the kit's own factory records them, so a suite can ask
        -- whose child a frame is (tests/test_panel_categories.lua, the fit watcher).
        f.__frameType, f.__parent = frameType, parent
        frames.all[#frames.all + 1] = f
        if name then frames.byName[name] = f end
        return f
    end
    M.UIParent = make("UIParent")

    -- 6 — a recording chat frame.
    local chatFrame = make("DEFAULT_CHAT_FRAME")
    M.DEFAULT_CHAT_FRAME = chatFrame
    -- ALSO into the kit's own transcript, which `M.__printed()` surveys. This
    -- file's AddMessage (frameMethods, above) records into `.messages`, which is
    -- what every suite in this repo reads — and it means the kit's survey saw
    -- nothing, so "a stood-down addon printed zero lines" would have been a
    -- statement about the harness rather than about the addon
    -- (tests/test_disabled.lua step 6). Both records, one call.
    function chatFrame:AddMessage(msg)
        self.messages[#self.messages + 1] = msg
        M.__recordPrint(msg)
        return self
    end

    -- 13 — a recording tooltip.
    M.GameTooltip = make("GameTooltip")

    -- 7 — the Settings registrars, recorded.
    local settings = { categories = {}, subcategories = {}, addonCategories = {}, opened = {} }
    M._settings = settings

    local function newCategory(name, frame)
        local id = "cat:" .. tostring(name)
        return { name = name, frame = frame, GetID = function() return id end }
    end

    M.Settings = {
        RegisterCanvasLayoutCategory = function(frame, name)
            local cat = newCategory(name, frame)
            settings.categories[#settings.categories + 1] = cat
            return cat
        end,
        RegisterCanvasLayoutSubcategory = function(parent, frame, name)
            local sub = newCategory(name, frame)
            sub.parent = parent
            settings.subcategories[#settings.subcategories + 1] = sub
            return sub
        end,
        RegisterAddOnCategory = function(cat)
            settings.addonCategories[#settings.addonCategories + 1] = cat
        end,
        OpenToCategory = function(id)
            settings.opened[#settings.opened + 1] = id
            return settings.openResult
        end,
    }

    -- 8 — absent, so the private category-tree walk takes its guarded fallback.
    M.SettingsPanel = nil

    -- 12 — the confirm popup, recorded.
    M._popupsShown     = {}
    M.StaticPopup_Show = function(which) M._popupsShown[#M._popupsShown + 1] = which end

    -- 11 — the metadata surfaces the base deliberately leaves out.
    M.C_AddOns = {
        GetAddOnMetadata = function(_, key) return METADATA[key] end,
        LoadAddOn        = function() return true end,
    }
    M.GetAddOnMetadata = function(_, key) return METADATA[key] end

    -- 14 — plain globals.
    M.YES = "Yes"
    M.NO  = "No"
    -- The client's own default face, and the one core/Constants.lua falls back to when
    -- the media seam answers nil. Present here because a nil fallback would let the
    -- degraded-console case pass on nil == nil while the real client drew nothing.
    M.STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
    for _, fname in ipairs({
        "GameFontNormal", "GameFontNormalSmall", "GameFontNormalLarge", "GameFontNormalHuge",
        "GameFontHighlight", "GameFontDisable",
    }) do M[fname] = make(fname) end

    -- 9 — AceAddon: the kit's NewAddon, called through with every argument, so
    -- `NewAddon(NS, "PrettyChat", "AceConsole-3.0")` takes the faithful path (name,
    -- GetAddon, the fourteen mixins, AceConsole embedded through LibStub). The kit
    -- never reads its receiver, so wrapping it is safe. What stays is the Print
    -- override the header's item 9 explains: AceConsole's shape, green name and
    -- trailing colon, landing in THIS environment's chat frame. core/CoreSetup.lua
    -- has to reclaim it, and a case can only see a failed reclaim if it lands here.
    local AceAddon    = M.__libs["AceAddon-3.0"]
    local kitNewAddon = AceAddon.NewAddon
    AceAddon.NewAddon = function(self, ...)
        local object = kitNewAddon(self, ...)
        object.Print = function(selfOrMsg, ...)
            local parts = { "|cff33ff99" .. tostring(selfOrMsg) .. "|r:" }
            for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
            chatFrame:AddMessage(table.concat(parts, " "))
        end
        return object
    end

    -- 10 — AceGUI: creation order plus the `:Fire` alias this repo's suites drive.
    local aceGUI  = M.__libs["AceGUI-3.0"]
    local created = {}
    M._widgets = created
    local baseCreate = aceGUI.Create
    aceGUI.Create = function(gui, wtype)
        local w = baseCreate(gui, wtype)
        w.Fire = w.__fire
        -- Label / Heading expose a `.label` FontString in real AceGUI; the panel's
        -- font-object branches key off it, so model it for those two types.
        if (wtype == "Label" or wtype == "Heading") and not w.label then
            w.label = make()
        end
        -- TreeGroup's own surface, recorded rather than swallowed: the Categories
        -- page hands it the string list and reads the selection back out of it, so
        -- a no-op SetTree would leave "which strings are offered, and which is
        -- open" unanswerable from a case. SelectByValue FIRES OnGroupSelected in
        -- the real widget (AceGUIContainer-TreeGroup.lua's Select), which is why
        -- the page's handler carries a guard -- so it fires here too, or the guard
        -- would be untested.
        if wtype == "TreeGroup" then
            w.SetTree = function(self, t) self.tree = t; return self end
            w.SetTreeWidth = function(self, px, sizable)
                self.treeWidth, self.treeSizable = px, sizable; return self
            end
            -- Recorded, because the page turns AceGUI's label-only hover tooltip OFF and
            -- draws its own on OnButtonEnter (PC-LY, item 020's PRC-L04): with both on,
            -- two tooltips draw.
            w.EnableButtonTooltips = function(self, enable)
                self.buttonTooltips = enable and true or false; return self
            end
            w.SelectByValue = function(self, value)
                self.selected = value
                self:Fire("OnGroupSelected", value)
                return self
            end
        end
        created[#created + 1] = w
        return w
    end

    -- 16 — the Profiles page's libraries. Fresh per build, like everything above, so a
    -- count never carries from one instance into the next. A case that needs the page
    -- absent removes one of the three from `__libs` in its `opts.mock`.
    M.__libs["AceDBOptions-3.0"] = {
        GetOptionsTable = function(_, db)
            return { type = "group", name = "Profiles", args = {}, __db = db }
        end,
    }
    M.__libs["AceConfig-3.0"] = {
        __registered = {},
        RegisterOptionsTable = function(self, name, tbl) self.__registered[name] = tbl end,
    }
    M.__libs["AceConfigDialog-3.0"] = {
        __opens = 0,
        Open = function(self, name, container)
            self.__opens = self.__opens + 1
            self.__lastOpen = { name = name, container = container }
        end,
    }

    return M
end

-- A callable table: `dofile("tests/wow_mock.lua")()` builds an environment
-- (testing-§1's shape), while `.metadata` stays reachable for the suites that
-- assert the TOC values reached the addon.
return setmetatable({ metadata = METADATA }, { __call = build })
