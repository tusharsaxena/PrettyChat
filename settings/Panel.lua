local addonName, NS = ...

-- settings/Panel.lua — the page BODIES, and nothing else.
--
-- The canvas factory, the header and its breadcrumb, the lazily-built Defaults
-- button, the AceGUI ScrollFrame with its always-shown-scrollbar patch, the
-- tooltip helper, the spacer helper, the page registry, the panel-open with its
-- combat gate and the refresh fan-out all live in LibKa0s-Options-1.0 now and are
-- reached through NS.Helpers (settings/OptionsSetup.lua). What is left here is the
-- part that is genuinely PrettyChat's: what each of its three kinds of page draws.
--
-- The landing page, the General page and the Categories page's PRIMARY strip are
-- the library's own shapes (H.TabStrip). Two things on the Categories page are
-- not, and both are documented deviations recorded in docs/ARCHITECTURE.md: the
-- per-string editor's column split (options-ui-§6, carried since PC-23), and the
-- string LIST beside it, which §13 would have as a secondary strip — see
-- buildCategoryBody for why twenty wrapped buttons stopped being one.

local PrettyChat = LibStub("AceAddon-3.0"):GetAddon("PrettyChat")
local AceGUI = LibStub("AceGUI-3.0")

local H      = NS.Helpers
local Const  = NS.Const
local Color  = Const.Color
local Schema = NS.Schema
local L      = NS.L
local CATEGORY_ORDER = Schema.CATEGORY_ORDER

local TOC_NOTES = NS.Meta("Notes") or ""

-- The path only. The SIZE is LibKa0s-Options-1.0's LANDING_LOGO, which
-- BuildLandingPage defaults to and which this file therefore does not name
-- (options-ui-§8).
local LOGO_PATH = "Interface\\AddOns\\" .. addonName
                  .. "\\media\\logos\\prettychat.logo.tga"

-- ---------------------------------------------------------------------
-- The two reset popups. The OnAccept bodies live in PrettyChat:ResetAll and
-- PrettyChat:ResetCategoriesPage, so each popup, its button and its slash
-- command share a single implementation.
--
-- REGISTERED ON FIRST USE, NEVER AT LOAD (PCS-4). A StaticPopupDialogs entry
-- written at file load is the boot-time shape the vendored client-quirks catalog
-- says has made the game menu's Logout raise ADDON_ACTION_FORBIDDEN in two other
-- repos (docs/midnight-quirks.md); its Do is "create popups on first use, not at
-- load". Never observed here; the shape is removed anyway. ensurePopups is
-- idempotent and runs at the top of both Confirm* entries, the only callers of
-- StaticPopup_Show for these names.
--
-- REFUSED IN COMBAT TWICE, THROUGH THE LIBRARY (options-ui-§2, anti-pattern #132).
-- A popup sits at DIALOG above the page's combat cover, so it can be accepted after
-- a pull starts, and the library's write seam never sees that accept. Each act asks
-- H.RefuseInCombat (Options minor 41, LibKa0s v1.130.0) on the press before
-- StaticPopup_Show, and again at the top of OnAccept; a refusal returns having
-- written nothing, and the library prints its gray notice once per combat and writes
-- the one Cfg line. No combat sentence of this addon's own, and no InCombatLockdown()
-- here. `/pc resetall` runs ResetAll directly and keeps the slash surface's own rule.
-- Only a settings page reaches these, so H is always the live instance here.
-- ---------------------------------------------------------------------

-- The Cfg line names the act as the library's own Defaults refusal does ("defaults <page>"),
-- by page key, which the locale gate reads as an identifier rather than display text.
local REFUSE_RESET_ALL  = { "defaults", "General" }
local REFUSE_CATEGORIES = { "defaults", Schema.CATEGORY_PAGE }

local function refused(subject)
    return H.RefuseInCombat(subject[1], subject[2])
end

local function ensurePopups()
    if not StaticPopupDialogs["PRETTYCHAT_RESET_ALL"] then
        StaticPopupDialogs["PRETTYCHAT_RESET_ALL"] = {
            -- THE COLLECTION'S ONE WORDING (options-ui-§12), verbatim. Addon-agnostic on
            -- purpose -- no addon enumerates its own nouns -- and explicit about the
            -- destruction. Eight phrasings of one act is how a collection reads as eight
            -- addons.
            text           = L["Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded — your other profiles are not affected."],
            button1        = YES,
            button2        = NO,
            timeout        = 0,
            whileDead      = true,
            hideOnEscape   = true,
            preferredIndex = 3,
            OnAccept       = function()
                if refused(REFUSE_RESET_ALL) then return end
                PrettyChat:ResetAll()
            end,
        }
    end
    -- The Categories page's header Defaults confirmation (PC-R-03). One click
    -- discards the edits on all eight category tabs, so the header button asks
    -- first; Accept runs the same page-wide batch the footer path runs.
    if not StaticPopupDialogs["PRETTYCHAT_RESET_CATEGORIES"] then
        StaticPopupDialogs["PRETTYCHAT_RESET_CATEGORIES"] = {
            text           = L["Restore every category tab to its defaults? Each category's Enable switch, and every message's Rewrite this message tick and format, go back to how they shipped. Your edits in every category are discarded."],
            button1        = YES,
            button2        = NO,
            timeout        = 0,
            whileDead      = true,
            hideOnEscape   = true,
            preferredIndex = 3,
            OnAccept       = function()
                if refused(REFUSE_CATEGORIES) then return end
                PrettyChat:ResetCategoriesPage()
            end,
        }
    end
end

-- The one way into the destructive path, so the confirmation cannot be walked
-- around. The composed Master controls block's `onResetAll` calls this
-- (settings/Schema.lua) rather than naming the popup, which is registered here.
function PrettyChat:ConfirmResetAll()
    if refused(REFUSE_RESET_ALL) then return end
    ensurePopups()
    StaticPopup_Show("PRETTYCHAT_RESET_ALL")
end

function PrettyChat:ConfirmResetCategories()
    if refused(REFUSE_CATEGORIES) then return end
    ensurePopups()
    StaticPopup_Show("PRETTYCHAT_RESET_CATEGORIES")
end

-- ---------------------------------------------------------------------
-- General sub-page — one tab, `Master controls`, and every addon-wide control on
-- it (options-ui-§15).
--
-- Nothing is drawn by hand here any more. The three rows — Enable PrettyChat,
-- General visibility, Debug console — are the COMPOSED block settings/Schema.lua
-- splices in at the head of this page (H.MasterControls), so this body is a strip
-- plus the group's closing acts. The bespoke SessionCheckbox that used to arrive
-- through `pairWith` is gone with it: the console toggle is a composed row like
-- every other control on the tab, and there is exactly one declaration of it.
--
-- A ONE-GROUP PAGE STILL DRAWS ITS STRIP. RenderTabbedSchema has done that since
-- OptionsWidgets minor 13, and this page is why the rule matters here: it used to
-- be the one page in the addon with no strip at all, which read as broken beside
-- the Categories page rather than as simpler.
-- ---------------------------------------------------------------------

-- The console library itself, resolved ONCE at file load: it is what tells a live
-- console from core/DebugLogSetup.lua's degraded stub, whose Add is a no-op and
-- whose Show only announces the window's absence the first time it is asked.
local DebugLogLib = LibStub and LibStub("LibKa0s-DebugLog-1.0", true)

-- The report the Test button and `/pc test` write, and where they write it.
--
-- To the DEBUG CONSOLE, not to chat: `PrettyChat:Test()` prints one line per
-- format string plus a header and a footer — a few hundred lines with every
-- category enabled — into the chat frame this addon exists to keep readable. The
-- console is a window with a scrollbar and a copy button, which is what a report
-- that long actually needs. The sink is a PARAMETER on Test rather than a redirection
-- of NS.Print, so both destinations get the same report.
--
-- A DEGRADED INSTALL FALLS BACK TO CHAT. With LibKa0s-DebugLog-1.0 absent there is
-- no console to write to: the stub's Add swallows every line, so handing Test the
-- console's writer would print nothing at all after the first run's "unavailable"
-- notice. Calling Test with NO sink instead lets its NS.Print default serve the
-- report, every run (PRETTYCHAT-R-06).
--
-- A METHOD, not a file-local, because settings/Schema.lua's MASTER_SPEC now names
-- it: the Test button is the composer's `leadButton` and its click is declared
-- beside the reset's, late-bound through PrettyChat exactly as
-- `PrettyChat:ConfirmResetAll` already is. The verb stays here, where the panel's
-- other acts are; only its declaration moved.
--
-- TAKES A FILTER, because `/pc test` routes through here too now. The button and
-- the chat verb used to disagree about where the report goes -- the button opened
-- the console, the verb printed a few hundred lines into the chat frame this addon
-- exists to keep readable -- which made them two acts wearing one name. The filter
-- is what the verb's `category` / `formatstring` forms need; the button passes
-- none, which is the `all` case.
--
-- A REPORT, through the console's D:Report (LibKa0s#79, AD-79-PC; the owner's ruling
-- of 2026-11-08): written ungated, so it lands with logging off, under a `/pc test ...`
-- header, the console opened if hidden, and exactly ONE pointer line in chat. Its
-- title is the verb as the filter reads, so the header and the pointer name what was
-- asked for. A refusal never gets here: runTest answers usage and unknown names in
-- chat itself and calls nothing (settings/Slash.lua).
--
-- `quiet` is the skin picker's eye (core/SkinSetup.lua, THE EYE): the same sample in
-- the same console, but no report header and no pointer, because the player opened
-- a picker and asked for no report. It shows the console first, as this did before
-- the report seam.
local function testTitle(filter)
    if not filter then return "test" end
    return ("test %s %s"):format(filter.kind, filter.value)
end

-- STEPPED (PL-R-PrettyChat STEP, X-9 of Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS).
-- The full report is 394 lines, and the console's per-line append is the cost (estimated 15-40 ms
-- in the client against the 16 ms frame budget). The report half is the library's: the console is
-- `stepReports` (core/DebugLogSetup.lua), so the header lands in the click's frame and the rest a
-- step a frame. The quiet half has no header for the library to write, so it steps here, through
-- LibKa0s-Stepper-1.0: the lines are collected in the caller's frame (cheap) and written from the
-- next frame on, SAMPLE_STEP_LINES a step. That matters most just after login, where the first-run
-- picker's eye calls this in the frame that builds the picker (performance-§13). A new sample drops
-- the rest of the old one; the console's Clear (its onClear) and the stand-down drop it too.
local StepperLib = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
local SAMPLE_STEP_LINES = 50
local sample = { lines = nil, nextLine = 1 }
local sampleStepper = nil

local function sampleWriteAll()
    if sampleStepper then sampleStepper:Cancel() end
    local lines = sample.lines or {}
    for i = sample.nextLine, #lines do NS.DebugLog:Add("Test", lines[i]) end
    sample.lines, sample.nextLine = nil, 1
end

local function sampleStep()
    local lines = sample.lines
    if not lines then return true end
    local stop = math.min(#lines, sample.nextLine + SAMPLE_STEP_LINES - 1)
    for i = sample.nextLine, stop do NS.DebugLog:Add("Test", lines[i]) end
    sample.nextLine = stop + 1
    if sample.nextLine > #lines then
        sample.lines, sample.nextLine = nil, 1
        return true
    end
    return false
end

--- Drop whatever of the quiet sample is still to write. Answers the lines dropped.
function NS.CancelSample()
    if sampleStepper then sampleStepper:Cancel() end
    local left = sample.lines and (#sample.lines - sample.nextLine + 1) or 0
    sample.lines, sample.nextLine = nil, 1
    return left
end

--- True while the quiet sample still has lines to write.
function NS.SamplePending() return sample.lines ~= nil end

-- THE CONSOLE'S OWN PATHS DRAIN THE SAMPLE FIRST (PL-R-PrettyChat review). The library flushes its
-- own report queue before Copy and before the diagnostics report, and queues reports so they never
-- interleave, but this stepper is not in that queue. So Copy, a report and the diagnostics run write
-- the rest of the sample in their own frame first, as the library does for its fill: Copy carries
-- the whole sample, and a report clicked while the sample fills lands after it, never between its
-- blocks. Wrapped on the live instance only: the library-absent stub has no sample to drain.
if DebugLogLib and NS.DebugLog then
    for _, verb in ipairs({ "ShowCopy", "Report", "RunDiagnostics" }) do
        local inner = NS.DebugLog[verb]
        if type(inner) == "function" then
            NS.DebugLog[verb] = function(...)
                if sample.lines then sampleWriteAll() end
                return inner(...)
            end
        end
    end
end

local function quietSample(filter)
    NS.DebugLog:Show()
    NS.CancelSample()
    local lines = {}
    PrettyChat:Test(filter, function(line) lines[#lines + 1] = line end)
    if #lines == 0 then return end
    sample.lines, sample.nextLine = lines, 1
    if StepperLib and not sampleStepper then
        sampleStepper = StepperLib:New({
            name = "PrettyChat sample", step = sampleStep, combat = "run",
            lifecycle = NS.Lifecycle, debug = NS.Debug,
        })
    end
    -- No stepper, or none could arm (no next-frame timer): every line now, as before.
    if not (sampleStepper and sampleStepper:Start()) then sampleWriteAll() end
end

function PrettyChat:TestToConsole(filter, quiet)
    if not DebugLogLib then return PrettyChat:Test(filter) end
    if quiet then return quietSample(filter) end
    NS.DebugLog:Report("Test", testTitle(filter), function(out) PrettyChat:Test(filter, out) end)
end

-- The Master controls group's closing acts, wired as its `afterGroup`.
--
-- THIS FUNCTION IS THE COMPOSER'S HOOK AND NOTHING ELSE NOW. It used to draw Test
-- on a row of its own and then call the composer's hook, so the tab closed with
-- two stacked buttons. §15 fixes the reset's wording and the composer is the only
-- thing that writes it, so pairing them here would have meant a second copy of
-- "Reset all settings" in this addon — the drift the composer was extracted to
-- end. LibKa0s v1.25.0 (OptionsCompose minor 2) takes a `leadButton` instead, and
-- puts the verb in the pair's empty right half — the one cell §15 leaves a
-- frameless addon, which has no "Reset position" to fill it.
local function generalAfterGroup(ctx)
    Schema.masterAfterGroup(ctx)
end

-- skinning-§3: the Skin tab (key "Appearance"), the library's own entry (O.AppearanceTab): the
-- skin source, the nine skins, the Scope, the font and texture overrides, "Copy to every Ka0s
-- addon..." and the note, drawn from LibKa0s-Skin-1.0 for the owner core/SkinSetup.lua registered.
-- `get` and `set` are that file's read and write seams, so a pick lands through NS.Schema.Set like
-- every other setting; the tab calls Skin:SetChoice first, so the live repaint is the library's and
-- the rows' onChange finds nothing left to apply. A host tab keyed by a group's name replaces that
-- group's tab, so it IS the group of the skipRender skin.* rows (settings/SchemaSkin.lua). This page has
-- no Keybindings tab (PrettyChat binds no key), so `before` places it last. On the degraded path the
-- stub's entry draws nothing.
local GENERAL_OPTS = { tabs = {
    H.AppearanceTab({ owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice }),
} }

local function buildGeneralBody(ctx)
    H.ClearScroll(ctx)
    local scroll = H.EnsureScroll(ctx)
    if not scroll then return end

    -- The group NAME is the hook key (options-ui-§15). Renaming the group would
    -- detach the closing button and nothing would error, which is why the name
    -- comes off the library rather than being spelled out again here.
    H.RenderTabbedSchema(ctx, "General", { [H.MASTER_GROUP] = generalAfterGroup }, nil, GENERAL_OPTS)
end

-- ---------------------------------------------------------------------
-- Per-string editor, in the content pane of the category's TreeGroup.
--   [Rewrite this message]  GLOBALNAME (gray)      one line
--   Original  [disabled EditBox]                   full width
--   New       [editable EditBox]                   full width
--   Preview   [disabled EditBox, color rendered]   full width
--   [Reset message]
--
-- The string is chosen in the tree pane beside it, one row per string, drawn by
-- buildCategoryBody below (the options-ui-§13 row in docs/ARCHITECTURE.md). The
-- Heading this editor used to open with is GONE: a heading repeating the name of
-- the row you have selected is the label options-ui-§7 calls a second name for
-- one thing.
--
-- A tree pane beside a content pane, not the library's flow engine. This is the
-- documented deviation from options-ui-§6's 50/50 grid (PC-23, re-shaped
-- 2026-09-03 from a 40/60 three-row block), and adopting LibKa0s-Options-1.0 did
-- not change the reasoning: the pane holds full format strings with their color
-- escapes — the Blizzard original, the replacement and the live preview — at
-- FULL width, which is the width the deviation exists to buy.
--
-- RenderGrid is the library's caller-driven sibling of RenderRows and was
-- re-checked here before this was written: it lays items out two per row at
-- HALF (0.5) or full width and offers no third ratio, so it cannot express a
-- tree-plus-content pane either. The makers are still used for what they fit —
-- the category's own Enable row above the tree goes through RenderField — and
-- AttachTooltip, AddSpacer and EnsureScroll are the library's throughout.
--
-- Reset restores BOTH per-string dimensions (custom format + enable state) via
-- PrettyChat:ResetString, matching the category/all resets. The Preview EditBox
-- uses InputBoxTemplate, whose backing FontString renders WoW `|c…|r` color
-- escapes, so the rendered sample shows with its formatting intact.
-- ---------------------------------------------------------------------

-- The tree pane's width, in pixels, because that is the unit AceGUI's TreeGroup
-- takes. 200 rather than its own 175 default: the longest label this addon
-- registers is "Item Looted Multiple (Other)", which 175 clips.
local TREE_W = 200

-- The tree's line height and chrome, from AceGUI's own arithmetic
-- (AceGUIContainer-TreeGroup.lua computes its visible line count as
-- `(treeframe height - 20) / 18`). Read here so the height this page asks for is
-- a number of LINES rather than a guess that happens to fit.
local TREE_LINE_H   = 18
local TREE_CHROME_H = 20

-- The height the whole widget asks for. A TreeGroup inside a scroll has to be
-- told one -- it has no natural height.
--
-- TREE_MIN_H is the FLOOR and the render-time guess: the editor needs about this
-- much whatever the list holds, and the render cannot do better than guess
-- because the settings canvas has no height until it has laid itself out (the
-- library documents that for WIDTH at its own replaceOnResize, and it is the same
-- pass). TREE_MAX_H caps the guess so a twenty-string category does not open a
-- box taller than the panel before the fit below corrects it.
--
-- TREE_FILL is what the fit takes of the space actually under the controls above
-- it. Not 1.0: a box flush to the bottom edge of the scroll reads as clipped
-- rather than as sized, and the remainder is what says the page ends there.
local TREE_MIN_H = 260
local TREE_MAX_H = 380
local TREE_FILL  = 0.9

-- Inside the pane: the per-string tick and the GLOBALNAME caption share a line, and
-- everything else is full width. Half and half since item 020 (PRC-L08): the tick's
-- label became "Rewrite this message", which at 0.3 would wrap, and a Blizzard
-- global is long too (COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED_GROUP, the longest, is a
-- smoke check for the wrap in the gray caption font).
local TICK_W    = 0.5
local CAPTION_W = 0.5

-- How wide Reset is inside the pane. Not full width: it is one act at the foot of
-- a column of fields, and a full-width red bar under four boxes reads as the
-- subject of the pane rather than as its last control.
local RESET_W = 0.4

-- The category's Enable line (PC-22): the toggle takes the honest half (a checkbox
-- has no border to clip), and "Test this category" the inset half, BUTTON_PAIR_REL,
-- read off the library; TEST_W is its value, for a copy that does not publish it.
local ENABLE_W = 0.5
local TEST_W   = 0.492

--- The New box's row: a save box (options-ui-§36), stored on Enter or its Save button and nothing else.
---
--- A ROW, NOT `H.SaveBox`, and the spaces are why. `H.SaveBox` trims the text; the spaces at the ends of a
--- chat format count: six shipped defaults end in one, and a player may indent a line with some. Trimmed,
--- the default could not be typed back, and adding or dropping a space would read as no change. The
--- library's text row compares and stores what was typed.
---
--- Path-less, because the box shows `||` for the stored `|`: its own get and set convert, so the write is
--- still the one seam. `draftKey` names the message, so unsaved text never shows on another.
local function newFormatRow(category, globalName, formatPath)
    return {
        type = "string", dialogControl = "EditBox", draftKey = formatPath,
        label = L["New"],
        tooltip = L["Your format for this message. Press Enter or click Save to store it. Type `||` for a literal `|` (color codes use this). Default: PrettyChat's own format. Needs Rewrite this message."],
        -- Parenthesized: gsub returns (string, count), and the count must not travel (PC-R-10).
        get = function() return ((NS.Schema.Get(formatPath) or ""):gsub("|", "||")) end,
        set = function(value) return NS.Schema.Set(formatPath, ((value or ""):gsub("||", "|"))) end,
        disabledIf = function()
            return not (PrettyChat:IsAddonEnabled() and PrettyChat:IsCategoryEnabled(category)
                and PrettyChat:IsStringEnabled(category, globalName))
        end,
    }
end

--- One string's editor, into the RIGHT-hand column.
---
--- Reset restores BOTH per-string dimensions (custom format + enable state) via
--- PrettyChat:ResetString, matching the category/all resets. The Preview EditBox
--- uses InputBoxTemplate, whose backing FontString renders WoW `|c…|r` color
--- escapes, so the rendered sample shows with its formatting intact.
local function buildStringRow(pane, category, globalName, refreshers)
    local enabledPath = category .. "." .. globalName .. ".enabled"
    local formatPath  = category .. "." .. globalName .. ".format"

    -- Row 1: Rewrite this message | GLOBALNAME. Not a bare "Enable": the category's own
    -- full-width "Enable <Category>" sits right above this pane, and two checkboxes
    -- stacked with one word between them were told apart only by position (PRC-L08).
    local row1 = AceGUI:Create("SimpleGroup")
    row1:SetLayout("Flow")
    row1:SetFullWidth(true)

    local enable = AceGUI:Create("CheckBox")
    enable:SetLabel(L["Rewrite this message"])
    enable:SetRelativeWidth(TICK_W)
    enable:SetCallback("OnValueChanged", function(_, _, value)
        NS.Schema.Set(enabledPath, value and true or false)
    end)

    -- Every tooltip title on this pane is its control's label (one name per control).
    -- Each dependent row's body ends on the row it needs: the tick needs the category
    -- switch above it, and New needs the tick (options-ui-§21, Dependent rows). The
    -- category name is interpolated like `Enable %s` (the localization-§1 register row).
    H.AttachTooltip(enable, L["Rewrite this message"],
        L["Show this message in the format below. While it is off, Blizzard's original wording is used. Default: on. Needs Enable %s."]
            :format(Schema.CategoryLabel(category)))
    row1:AddChild(enable)

    -- The Blizzard GLOBALNAME, beside the tick rather than under it. It is what
    -- `/pc set` and `/pc test formatstring` take, so it is the one identifier on
    -- this pane a player has to be able to copy out of it.
    local captionLbl = AceGUI:Create("Label")
    captionLbl:SetRelativeWidth(CAPTION_W)
    captionLbl:SetText(NS.PanelEscape("pc.note") .. globalName .. Color.reset)
    row1:AddChild(captionLbl)
    pane:AddChild(row1)

    local origInput = AceGUI:Create("EditBox")
    origInput:SetLabel(L["Original"])
    origInput:SetFullWidth(true)
    origInput:SetDisabled(true)
    -- The LIVE snapshot this client took at OnEnable, through the one reader
    -- `/pc test` also uses — not the shipped GlobalStrings/ dump, which is a
    -- build artifact of one client patch and drifts from what the game says
    -- (PC-R-04).
    local origValue = NS.OriginalFormat(PrettyChat, globalName)
                     or L["(original not available)"]
    -- Parenthesized: gsub returns (string, count) and SetText would otherwise be
    -- handed the count as a second argument (PC-R-10).
    origInput:SetText((origValue:gsub("|", "||")))
    H.AttachTooltip(origInput, L["Original"],
        L["Blizzard's original format. Read-only."])
    pane:AddChild(origInput)

    -- Its refresher goes on this block's own list, not the page's: a string select swaps the editor alone.
    local newRow = newFormatRow(category, globalName, formatPath)
    H.RenderField({ refreshers = refreshers }, newRow, pane)

    local previewInput = AceGUI:Create("EditBox")
    previewInput:SetLabel(L["Preview"])
    previewInput:SetFullWidth(true)
    previewInput:SetDisabled(true)
    H.AttachTooltip(previewInput, L["Preview"],
        L["Your rewritten format, rendered with sample values. Hover the entry in the list to see Blizzard's original rendered the same way."])
    pane:AddChild(previewInput)

    -- Reset LAST, under the three fields it undoes, and held off them by the gap
    -- that used to separate one whole string block from the next. It was beside
    -- the first of the fields, where a destructive act sat level with the one
    -- control on the pane that cannot change.
    H.AddSpacer(pane, Const.STRING_VSPACER)
    local resetRow = AceGUI:Create("SimpleGroup")
    resetRow:SetLayout("Flow")
    resetRow:SetFullWidth(true)
    local resetBtn = AceGUI:Create("Button")
    -- "Reset message", not a bare "Reset" beside Preview, which can read as "reset the
    -- preview" (PRC-L14). The blank-format refusal in settings/Schema.lua names it.
    resetBtn:SetText(L["Reset message"])
    resetBtn:SetRelativeWidth(RESET_W)
    resetBtn:SetCallback("OnClick", function()
        H.DropSaveDrafts({ newRow })   -- text typed and not saved goes with the reset
        PrettyChat:ResetString(category, globalName)
    end)
    H.AttachTooltip(resetBtn, L["Reset message"],
        L["Put this message back to PrettyChat's own format, and tick Rewrite this message again."])
    resetRow:AddChild(resetBtn)
    pane:AddChild(resetRow)

    -- Refresh closure: re-syncs every widget in this block from the DB but New, whose row brings its own.
    -- Called on category-level changes (Enable toggled, Defaults pressed,
    -- /pc set, /pc reset). Programmatic SetValue/SetText on AceGUI
    -- widgets do NOT re-fire the user callbacks, so this is safe to call
    -- from within a callback chain.
    local function refresh()
        local current = NS.Schema.Get(formatPath)
        local addonEnabled = PrettyChat:IsAddonEnabled()
        local catEnabled   = PrettyChat:IsCategoryEnabled(category)
        local strEnabled   = PrettyChat:IsStringEnabled(category, globalName)

        enable:SetValue(strEnabled)
        enable:SetDisabled(not (addonEnabled and catEnabled))

        local rendered, err = NS.RenderSample(current, globalName)
        previewInput:SetText(rendered or tostring(err))
    end

    refreshers[#refreshers + 1] = refresh
    refresh()
end

-- ---------------------------------------------------------------------
-- One category's body — the category's own Enable row, then TWO COLUMNS: a list
-- of the category's format strings, and the editor for the one selected.
--
-- The Enable row is a schema row and goes through the library's checkbox maker
-- at full width; it stays ABOVE the columns, because it governs every string in
-- the category rather than the one on screen.
--
-- A LIST, NOT A SECONDARY STRIP, and that is a deviation from options-ui-§13
-- recorded in docs/ARCHITECTURE.md beside the §6 one this page already carries.
-- §13 permits a secondary strip inside one primary tab and this page had one —
-- but a strip is packed HORIZONTALLY and wraps, and Experience registers twenty
-- strings with names like "XP Gain (Exhausted, Group)". That is five rows of
-- buttons stacked above the editor they select: the chrome was taller than the
-- content and the reader had to scan a paragraph of buttons to find one. The same
-- twenty read down a column in one glance, and the pattern is the one every
-- settings window with a long subject list uses.
--
-- What §13 is protecting survives intact: the division is drawn as ordinary
-- content INSIDE the scroll rather than as a second pinned band (a division that
-- is not page-wide must not push the whole page down twice), there is no third
-- level, and the selection is session-only.
--
-- The selection is the HOST's state, kept as ctx.activeSubTab, a TABLE keyed by
-- the primary tab's category. That is what makes leaving Loot for Experience and
-- coming back return to the string you were on. Session-only, and never
-- persisted: which string you last looked at is not a setting.
--
-- The scroll is the CALLER's, not this function's. It used to own the
-- ClearScroll/EnsureScroll pair because it was a whole page; it is one tab of
-- the Categories page today, drawn under a strip and under that page's gate
-- notice when one is drawn, and a body that cleared the scroll itself would wipe the line above it.
-- ---------------------------------------------------------------------

-- Forward-declared: the secondary strip's onSelect re-renders the whole page,
-- which is the function that draws this one.
local buildCategoriesBody

-- The string on screen for one category, healed against a global that no longer
-- exists — the same stale-pointer guard activeCategory applies to the primary
-- strip, and for the same reason: a pointer at a missing string renders an empty
-- tab under a strip.
local function activeString(ctx, category, catData, sortedNames)
    ctx.activeSubTab = ctx.activeSubTab or {}
    local key = ctx.activeSubTab[category]
    if not (key and catData.strings[key]) then
        key = sortedNames[1]
    end
    ctx.activeSubTab[category] = key
    return key
end

--- The tree's rows, in the order they are offered.
local function stringTree(catData, sortedNames)
    local tree = {}
    for i, globalName in ipairs(sortedNames) do
        tree[i] = { value = globalName, text = catData.strings[globalName].label }
    end
    return tree
end

--- One list entry's hover (item 020, PRC-L04): the label as the title, the GLOBALNAME in
--- gray, and Blizzard's original RENDERED with sample values, so the hover shows the chat
--- line the game prints. It replaces AceGUI's own hover, which only repeated the label, and
--- that one is switched off where the tree is built: with both on, two tooltips draw.
--- GameTooltip, not AceGUI.tooltip, so it is the same tooltip every other control on this
--- page draws through (H.AttachTooltip).
local function showStringTooltip(owner, catData, globalName)
    local strData = globalName and catData.strings[globalName]
    if not (strData and GameTooltip) then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    -- The lines are this addon's; the frame stays Blizzard's (skinning-§7, decision X8). Read
    -- at hover, so a skin switch reaches the next one. The body keeps the sample's own colors, and
    -- what the sample leaves uncolored takes gtip.line, the client's gold on Ka0s Default.
    local note = NS.SkinEscape("pc.tipNote")
    GameTooltip:SetText(strData.label, NS.SkinColor("gtip.value"))
    GameTooltip:AddLine(note .. globalName .. Color.reset)
    local original = NS.OriginalFormat(PrettyChat, globalName)
    local body = note .. L["(original not available)"] .. Color.reset
    if original ~= nil then
        local rendered, err = NS.RenderSample(original, globalName)
        body = rendered or (note .. tostring(err) .. Color.reset)
    end
    local r, g, b = NS.SkinColor("gtip.line")
    GameTooltip:AddLine(body, r, g, b, true)
    GameTooltip:Show()
end

--- How tall the widget asks to be BEFORE the canvas has a height, in whole tree
--- lines, clamped. fitTree below replaces this with the real answer.
local function treeHeight(count)
    local wanted = count * TREE_LINE_H + TREE_CHROME_H
    if wanted < TREE_MIN_H then return TREE_MIN_H end
    if wanted > TREE_MAX_H then return TREE_MAX_H end
    return wanted
end

--- Fit the tree to the space left under the controls above it.
---
--- Reads the CURRENT tree off the ctx rather than closing over one: the watcher is
--- installed once per panel and the ctx outlives every render, while the widget
--- does not — a handler holding one tree would go on resizing it after the page
--- had been redrawn around a new one. Same rule, and the same reason, as the
--- library's own replaceOnResize.
---
--- `used` is measured rather than assumed: the gate notice is drawn only while a
--- master gate is closed (PC-20) and wraps at some widths and not others, so the
--- height above the tree is not a constant this file could write down. Both reads are guarded — a frame that has not been positioned
--- answers nil, and nil arithmetic here would take the whole render down.
local function fitTree(ctx)
    local tree   = ctx.__pcTree
    local scroll = ctx.scroll
    if not (tree and tree.frame and scroll and scroll.frame) then return end

    -- Type-guarded like the two reads below it, and for the same reason: a frame
    -- the client has not positioned answers nothing useful, and this runs from a
    -- resize watcher that fires before the canvas has settled.
    local height = scroll.frame:GetHeight()
    if type(height) ~= "number" or height <= 0 then return end

    local scrollTop, treeTop = scroll.frame:GetTop(), tree.frame:GetTop()
    local used = (type(scrollTop) == "number" and type(treeTop) == "number")
        and (scrollTop - treeTop) or 0
    local wanted = math.floor((height - used) * TREE_FILL)
    if wanted < TREE_MIN_H then wanted = TREE_MIN_H end

    -- Guarded on a CHANGE, because SetHeight relayouts and the relayout fires this
    -- same watcher: answering every event would be an endless resize.
    if ctx.__pcTreeH == wanted then return end
    ctx.__pcTreeH = wanted
    tree:SetHeight(wanted)
    if scroll.DoLayout then scroll:DoLayout() end
end

local function buildCategoryBody(ctx, scroll, category, catData)
    local refreshers = {}
    local shown = Schema.CategoryLabel(category)

    -- One Flow line: the category toggle at half width, and "Test this category" in
    -- the right half at BUTTON_PAIR_REL (PC-22, options-ui-§6). The toggle still
    -- governs everything below it; the button is an act, not a setting, and fills
    -- what was a lonely half-line with the call `/pc test category <name>` makes,
    -- so checking one category no longer needs a trip to General. The labels fit
    -- the half: the longest are "Enable Reputation" and "Enable Experience".
    local enableRow = AceGUI:Create("SimpleGroup")
    enableRow:SetLayout("Flow")
    enableRow:SetFullWidth(true)
    H.RenderField(ctx, Schema.FindByPath(category .. ".enabled"), enableRow, ENABLE_W)

    -- Disabled only while the addon is stood down, never while the category is off:
    -- the report is still worth reading then, and its block says the category's
    -- strings are inactive (modules/Override.lua). Re-read by the tab's refresher, so
    -- an Enable PrettyChat write regrays it in place.
    local testBtn = AceGUI:Create("Button")
    testBtn:SetText(L["Test this category"])
    testBtn:SetRelativeWidth(H.BUTTON_PAIR_REL or TEST_W)
    testBtn:SetCallback("OnClick", function()
        PrettyChat:TestToConsole({ kind = "category", value = category })
    end)
    H.AttachTooltip(testBtn, L["Test this category"],
        L["Write a sample of every %s message to the debug console. `/pc test category %s` writes the same report there. With Enable %s off, the report marks its messages as inactive."]
            :format(shown, category, shown))
    enableRow:AddChild(testBtn)
    scroll:AddChild(enableRow)
    -- This file acquired the row and the button from AceGUI itself, past the Options
    -- instance's owner proxy, so the skin is applied here, as for the tree below.
    NS.SkinPaintAceTree(enableRow)
    H.AddSpacer(scroll, H.ROW_VSPACER * 2)

    local function refreshTest()
        testBtn:SetDisabled(PrettyChat:IsStoodDown())
    end
    refreshers[#refreshers + 1] = refreshTest
    refreshTest()

    -- The shared cached order (modules/Override.lua). READ-ONLY: nothing below
    -- writes it; activeString and stringTree only read it.
    local sortedNames = NS.SortedStringNames(category)

    local selected = activeString(ctx, category, catData, sortedNames)

    -- ONE TreeGroup: the list of strings in its own bordered pane, and the editor
    -- for the selected one in the content pane beside it. AceGUI's own container,
    -- which is what draws this shape everywhere else in the game -- every
    -- AceConfig options window with a left nav is one of these -- so the selected
    -- row's highlight bar, the border round both panes, the row spacing and the
    -- tree pane's own scrollbar when the list outgrows it are all the widget's.
    --
    -- It replaced a hand-built column of InteractiveLabels that carried the
    -- selection in the text COLOR alone. That was a column of colored text, not a
    -- selector: no box, no bar behind the selected row, no spacing.
    local tree = AceGUI:Create("TreeGroup")
    tree:SetFullWidth(true)
    tree:SetLayout("List")
    -- THE HOST OWNS THIS CONTAINER'S HEIGHT. Without it, AceGUI's TreeGroup ends
    -- every layout pass with
    --
    --     if self.noAutoHeight then return end
    --     self:SetHeight((height or 0) + 20)
    --
    -- so the box collapses to whatever the EDITOR happens to need (about 260px)
    -- and every height set below is overwritten on the next layout, whenever it
    -- was set. The tree pane is a list of a length the page does not choose; how
    -- tall the box is is a question about the PAGE, not about its contents.
    tree:SetAutoAdjustHeight(false)
    tree:SetTreeWidth(TREE_W, false)
    tree:SetHeight(treeHeight(#sortedNames))
    tree:SetTree(stringTree(catData, sortedNames))
    -- AceGUI's hover repeats the label and nothing else; this page draws its own.
    tree:EnableButtonTooltips(false)
    tree:SetCallback("OnButtonEnter", function(_, _, value, button)
        showStringTooltip(button or tree.frame, catData, value)
    end)
    tree:SetCallback("OnButtonLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)
    scroll:AddChild(tree)

    -- SELECT FIRST, WIRE SECOND. SelectByValue fires OnGroupSelected in the real
    -- widget (AceGUIContainer-TreeGroup.lua's Select does), so a callback wired
    -- before this line would re-enter the page render from inside its own build.
    -- The guard below is the second half of that, and covers the click path: the
    -- handler re-renders, the re-render selects, and the selection fires again.
    --
    -- THE EDITOR PANE ALONE (PL-R-PrettyChat CACHE + GC, 01_AUDIT.md section 5 item 2). A string
    -- select cannot move the strip, the gate notice, the Enable row or the list, so it releases
    -- the TreeGroup's children (the editor, the usual AceGUI TreeGroup pattern) and draws the new
    -- string's editor in their place. The category's refresher list keeps its first `base`
    -- entries (the Test button's) and takes the new editor's in place of the old, so the one
    -- registered dispatcher below never reaches a released widget. It used to redraw the whole
    -- page: about 180 KB of garbage and 14 AceGUI acquires a click.
    if selected then tree:SelectByValue(selected) end
    local base = #refreshers
    tree:SetCallback("OnGroupSelected", function(_, _, value)
        if not value or value == ctx.activeSubTab[category] then return end
        ctx.activeSubTab[category] = value
        NS.Debug("UI", "%s string %s", category, value)
        local timer = NS.DebugLog:OpenTimer("categories:select", "transition")
        tree:ReleaseChildren()
        for i = #refreshers, base + 1, -1 do refreshers[i] = nil end
        buildStringRow(tree, category, value, refreshers)
        NS.SkinPaintAceTree(tree)
        timer:Done()
    end)

    if selected then
        buildStringRow(tree, category, selected, refreshers)
    end

    -- The skin (skinning-§3). This file acquires its widgets from AceGUI itself, past the Options
    -- instance's owner proxy, so the library paints none of them: the whole tree is painted here,
    -- after the editor is in it. PaintAceTree paints the TreeGroup (both panes, the row buttons,
    -- the selection and the tree's scroll bar, in nav.*; decision X11) and recurses into the editor
    -- rows. Nothing while the owner ignores its settings panel. Each widget goes back to AceGUI's
    -- pool stock when this page's next render releases it, and a skin switch re-renders the page,
    -- which paints the fresh ones.
    NS.SkinPaintAceTree(tree)

    -- Parked for the fit, which runs later and on a watcher that outlives this
    -- render. The remembered height is cleared with it: a new tree has not been
    -- fitted yet, whatever the last one measured.
    ctx.__pcTree, ctx.__pcTreeH = tree, nil

    -- THE RESIZE WATCHER IS THIS ADDON'S OWN FRAME (PCS-11, options-ui-§19, anti-pattern
    -- #93). scroll.frame is an AceGUI ScrollFrame from the shared pool: a SetScript on it
    -- would replace the one that drives its scrollbar, and a HookScript can never be
    -- undone, so on release the fit would ride along into whoever acquires the frame
    -- next. So one invisible child of ctx.body, anchored over the scroll so it takes
    -- the scroll's size whatever moves it (a body resize or a chrome-height change),
    -- carries the script instead. No regions, so it draws nothing. Created once per
    -- panel, for the same reason the handler reads the ctx -- see fitTree.
    if not ctx.__pcFitWatch and scroll.frame and ctx.body and CreateFrame then
        local watch = CreateFrame("Frame", nil, ctx.body)
        watch:SetAllPoints(scroll.frame)
        watch:SetScript("OnSizeChanged", function() fitTree(ctx) end)
        ctx.__pcFitWatch = watch
    end
    -- Best effort now, for the render that arrives after the canvas already has a
    -- height -- every one but the first.
    fitTree(ctx)

    -- AND ONE PASS NEXT FRAME, which is the one that actually sizes the box.
    --
    -- The watcher above cannot cover the first render: ctx.scroll.frame is anchored
    -- to ctx.body, so it takes its height when the page's chrome is anchored --
    -- EARLIER in this same render than this line -- and the one OnSizeChanged that
    -- mattered has fired before the watcher exists. On a panel nobody resizes, no
    -- other ever arrives. The call above cannot cover it either: AceGUI has not
    -- laid this tree out yet, so its frame has no position for fitTree to measure
    -- from.
    --
    -- A frame later, both are true. C_Timer.After(0, ...) is the client's own way
    -- of saying "after this frame's layout"; guarded because a settings page must
    -- still load on a client that answers nothing for it.
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function() fitTree(ctx) end)
    end

    -- The bespoke block is invisible to the library's ctx.refreshers, so it
    -- registers through the schema's own dispatch. Schema.NotifyPanelChange drives
    -- both registries; see the comment there.
    -- A widget refresher that raises is swallowed, and traced once per distinct error
    -- (debug-logging-§8, Diagnosis: errors caught).
    Schema.RegisterRefresher(category, function()
        for i, fn in ipairs(refreshers) do
            local ok, err = pcall(fn)
            if not ok and NS.Util.DebugOn() then
                NS.Util.TraceCaught("UI", tostring(category) .. "#" .. i, err)
            end
        end
    end)
end

-- ---------------------------------------------------------------------
-- Categories sub-page — one PRIMARY tab per message category, and inside each,
-- a TreeGroup list of its format strings beside the editor (options-ui-§13).
--
-- Every category used to be a sub-page of its own: nine rows in the Blizzard
-- left rail for one addon, eight of which were the same page with a different
-- noun on it. They are one page and one tab strip now, and the rail carries
-- General, Categories and nothing else.
--
-- NOT H.RenderTabbedSchema, and that is the one thing to understand before
-- editing this. RenderTabbedSchema partitions a page's SCHEMA ROWS by `group`
-- and hands each partition to the flow engine; a category tab is one schema row
-- (the Enable) followed by a bespoke tree-plus-editor pane the flow engine cannot express
-- (the options-ui-§6 deviation in docs/ARCHITECTURE.md). So the strip is taken
-- from the library directly through H.TabStrip and the body under it is still
-- buildCategoryBody, generated per category exactly as before. Every row on this
-- page still DECLARES its page and its group (settings/Schema.lua), so the
-- partition is readable and assertable even though the flow engine never sees it.
-- The tab click re-renders through the same ClearScroll-then-draw path
-- RenderTabbedSchema's own onSelect takes, for the same reason: redrawing
-- widgets inside an already-open panel was never a protected action, so the tab
-- click needs no combat guard and carries none.
-- ---------------------------------------------------------------------

-- The page KEY, which is the untranslated form of its display name (the rail and
-- the header show L["Categories"]). Taken off the schema rather than restated
-- here: every message-category row declares this page and this tab, and the two
-- spellings drifting apart is the kind of thing nothing would say out loud.
local CATEGORY_PAGE = Schema.CATEGORY_PAGE
-- The Categories page's ctx, once registered: NS.Config.RefreshCategoriesPage marks it.
local categoriesCtx

-- The tabs, in strip order: CATEGORY_ORDER minus the virtual "General", which
-- is a page rather than a message category. Derived rather than restated, so
-- the strip, `/pc list` and `/pc test` cannot disagree about what comes first —
-- Loot leads because it is what a player opens this page to change, and Misc
-- (Discoveries on screen) trails because it is the drawer.
local TAB_ORDER = {}
-- Each tab's timer label, made once: a page is timed with logging off too, and draws often.
local TIMER_LABELS = {}
for _, category in ipairs(CATEGORY_ORDER) do
    if category ~= "General" and NS.Defaults[category] then
        TAB_ORDER[#TAB_ORDER + 1] = category
        TIMER_LABELS[category] = "categories:" .. category
    end
end

-- What each tab covers, and where its look-alikes went, on hover (item 020, PRC-L09).
-- The labels are the category keys, the schema path segments `/pc set`, `/pc list` and
-- `/pc test category` take (the localization-§1 row in docs/ARCHITECTURE.md), so a tooltip is
-- how "Professions" reaches the player. Misc alone reads Discoveries (Schema.CategoryLabel),
-- and its tooltip gives the word the commands take.
local TAB_TOOLTIPS = {
    Loot       = L["Item pickups, your own and group loot, bonus rolls, refunds. Crafted items are under Tradeskill."],
    Currency   = L["Currency gained and lost. Currency refunds are under Loot."],
    Money      = L["Gold looted, split, refunded or rewarded."],
    Reputation = L["Faction standing going up and down."],
    Experience = L["XP from kills and quests, by rest state, solo, group or raid. Quest-reward and exploration XP lines are under Discoveries."],
    Honor      = L["Honor you earn."],
    Tradeskill = L["Professions: crafting (yours and others'), opening locks, skill-ups, and recipes learned or discovered."],
    Misc       = L["Quest-reward XP, zones explored, spells and abilities learned, and collection adds (mounts, pets, toys, heirlooms, appearances, campsites). In commands this category is called Misc."],
}

-- The visible tab, healed against a category that no longer exists — the same
-- stale-pointer guard RenderTabbedSchema applies to ctx.activeTab, and for the
-- same reason: a pointer at a missing group renders an empty page under a strip.
local function activeCategory(ctx)
    local key = ctx.activeTab
    if key and NS.Defaults[key] then return key end
    return TAB_ORDER[1]
end

-- The gate notice's words, keyed by the gate that is closed (PC-20). Enable off wins over
-- visibility, because nothing is rewritten whatever visibility says. The visibility sentences are
-- NS.VISIBILITY_NOTES (modules/Override.lua), which the Test report prints too; they quote the
-- library's dropdown labels (OptionsCompose's VISIBILITY_VALUES) as the player reads them.
local GATE_NOTES = {
    disabled    = L["Messages are not rewritten while Enable PrettyChat is off (General > Master controls)."],
    never       = NS.VISIBILITY_NOTES.never,
    inCombat    = NS.VISIBILITY_NOTES.inCombat,
    outOfCombat = NS.VISIBILITY_NOTES.outOfCombat,
}

--- Which master gate the Categories page has to explain, or nil while both are open. Reads the
--- stored settings (IsAddonEnabled, GetVisibility), never the latch or the combat state: a `perf`
--- hold is not the player's choice, and the combat modes are a setting the notice states. A
--- visibility this table does not know reads as open, as PrettyChat:IsVisible reads it.
local function gateState()
    if not PrettyChat:IsAddonEnabled() then return "disabled" end
    local mode = PrettyChat:GetVisibility()
    if GATE_NOTES[mode] then return mode end
    return nil
end

--- The categories whose own Enable is off, in strip order, as one string (PC-21): what the strip's
--- muted tabs were drawn from, kept on the ctx so a write can be compared with it. Reads the stored
--- <Cat>.enabled alone, not the master gates, which have their notice.
local function mutedState()
    local off = {}
    for _, name in ipairs(TAB_ORDER) do
        if not PrettyChat:IsCategoryEnabled(name) then off[#off + 1] = name end
    end
    return table.concat(off, ",")
end

function buildCategoriesBody(ctx)
    H.ClearScroll(ctx)
    local scroll = H.EnsureScroll(ctx)
    if not scroll then return end

    local category = activeCategory(ctx)
    ctx.activeTab = category

    -- [TIMING] (performance-§13; step 4 of the 2026-12-19 audit's rollout): the page's first render
    -- is checked against the open budget and every later one (a tab click, a gate or Enable redraw)
    -- against the transition budget, one gated line each, so `/pc debug` confirms in game what the
    -- audit could only estimate (its rows 2 and 3). The library-absent stub times nothing.
    local timer = NS.DebugLog:OpenTimer(TIMER_LABELS[category],
        ctx.__pcTimedOnce and "transition" or "open")
    ctx.__pcTimedOnce = true

    -- Every tab's blocks close over widgets this render is about to release, and
    -- Schema.refreshers is keyed by CATEGORY rather than by page, so an entry left
    -- behind by the tab we just left is a closure pointed at released AceGUI
    -- widgets that a master-toggle change would still fan out to. Dropped here, at
    -- the one place that knows a tab is being replaced; buildCategoryBody
    -- re-registers the one that is now on screen.
    for _, name in ipairs(TAB_ORDER) do
        Schema.RegisterRefresher(name, nil)
    end

    -- A category whose own Enable is off has its tab grayed (PC-21, issue #21), so all eight
    -- states read at a glance. The library's `muted` (OptionsTabs minor 19), not a color escape
    -- in the label: the dim is applied after the label is measured, so the strip's widths and
    -- wrap never move, and a selected muted tab keeps the selected font rather than reading as
    -- unselected. The label stays plain text. The strip is drawn once per render, so a
    -- <Cat>.enabled write redraws the page through NS.Config.RefreshCategoriesPage below.
    local tabs = {}
    for i, name in ipairs(TAB_ORDER) do
        tabs[i] = { key = name, label = Schema.CategoryLabel(name), tooltip = TAB_TOOLTIPS[name],
                    muted = not PrettyChat:IsCategoryEnabled(name) }
    end
    ctx.__pcMuted = mutedState()
    H.TabStrip(ctx, {
        tabs     = tabs,
        value    = category,
        onSelect = function(key)
            if key == ctx.activeTab then return end
            ctx.activeTab = key
            NS.Debug("UI", "categories tab %s", key)
            buildCategoriesBody(ctx)
        end,
    })

    -- The gate notice, above the controls rather than after them: every switch and every
    -- format box on every tab is read only while both master gates are open, and they are on
    -- another page. A player who turns a category on, sees nothing change in chat and has no
    -- sentence to explain it has been misled by the page. It names the closed gate by its
    -- on-screen label and says where it is (item 020, PRC-L05). Drawn ONLY while a gate is
    -- closed, in the warning color (PC-20, issue #20, which item 020 deferred as PRC-L06): a
    -- notice that is always there goes unread. It reflects the SETTING, never the live combat
    -- state, so a combat edge redraws nothing; a General.enabled or General.visibility write
    -- marks the page through NS.Config.RefreshCategoriesPage below. fitTree measures the
    -- height above the tree, so the tree takes up the line's room when it goes. The row gap
    -- under it is TextRow's own (`gapBelow`, OptionsWidgets minor 47, LibKa0s#127).
    local gate = gateState()
    ctx.__pcGate = gate or false
    if gate then
        H.TextRow(ctx, NS.PanelEscape("pc.warn") .. GATE_NOTES[gate] .. Color.reset, { gapBelow = true })
    end

    buildCategoryBody(ctx, scroll, category, NS.Defaults[category])
    timer:Done()
end

-- ---------------------------------------------------------------------
-- Landing page — logo, tagline, slash-command list.
--
-- The BODY is LibKa0s-Options-1.0's (H.BuildLandingPage). What stays the host's
-- half by design (options-ui-§5) is the SPEC: the logo, the tagline and the
-- command list are the three things about a Ka0s landing page that are genuinely
-- per-addon, and they are data here rather than a second renderer.
--
-- This file used to carry a hand-copy of that renderer, and the copy reproduced
-- everything except the one line that mattered. A Texture is not an AceGUI child,
-- so ReleaseChildren does not take it away with the SimpleGroup that holds it —
-- and AceGUI POOLS that group's frame. Without an OnRelease that hides the
-- texture, the next widget handed that frame inherits a 300px logo. The pool is
-- shared with every addon in the session, so the panel that grew one was usually
-- somebody else's, which is why nothing in tests/ and nothing a PrettyChat-only
-- smoke pass does could ever see it. The library sets that hook itself, in the
-- logo block of libs/LibKa0s/OptionsWidgets.lua -- a `SetCallback("OnRelease", ...)`
-- that hides the texture; that hook is the whole reason this is a call and not a
-- copy.
--
-- No logoSize is passed: the library defaults it to its own LANDING_LOGO, and a
-- host copy of a library layout constant is the copy that goes stale
-- (options-ui-§8). The two section spacers this body used to draw by hand are
-- gone with it — O.Section and BuildLandingPage emit them.
-- ---------------------------------------------------------------------

--- The Slash Commands section's rows, resolved at RENDER time because the
--- library asks for a function: commands are registered as files load, and a
--- table captured when this file ran would be missing whatever came after it.
---
--- Convergence #2: the landing page and the chat help index render the same
--- COMMANDS table through the SAME formatter, differing only in indentation
--- (slash-commands-§4). This page used to carry its own — double spaces either
--- side of the em dash, the dash explicitly white-wrapped, the description bare —
--- which is the silent drift between settings/Panel.lua and settings/Slash.lua
--- that every addon in the collection had.
---
--- The alias is the section's first row rather than a Label of its own, because
--- the renderer draws host text one TextRow per row and a spec that wanted a
--- widget between them would be asking for the copy back.
---
--- Colon: LibKa0s-Slash-1.0 declares `function Sl:LandingRows()`, so a dot call
--- passes no `self` and works only because today's body ignores it (PC-R-08).
--- The degradation stub in settings/Slash.lua is a method too.
local function landingCommandRows()
    local rows = { NS.PanelEscape("pc.note") .. L["/prettychat is an alias for /pc"] .. Color.reset }
    for _, line in ipairs(NS.SlashCommands:LandingRows()) do
        rows[#rows + 1] = line
    end
    return rows
end

local LANDING_SPEC = {
    logo     = LOGO_PATH,
    notes    = TOC_NOTES,
    sections = {
        { heading = L["Slash Commands"], rows = landingCommandRows },
    },
}

-- ---------------------------------------------------------------------
-- Page registration
--
-- Each page registers its builder at FILE LOAD; the library drains the queue at
-- CreateOptionsPanel time, after the DB is ready. Each builder creates its
-- canvas, declares how the page renders itself through SetRenderer — which owns
-- the first-OnShow deferral, the every-OnShow Defaults button and the combat
-- refusal — and hands the frame to Blizzard.
-- ---------------------------------------------------------------------

-- Two pages, registered in rail order: the addon-wide switches first, then
-- everything this addon rewrites. The eight per-category registrations this loop
-- used to run are one page with eight tabs (buildCategoriesBody above).
-- The page KEY stays the literal "General" (options-ui-§5 names the first sub-page that); the
-- title and the sidebar name are display text and go through L, like Categories and Profiles
-- (item 020, PRC-L15).
H.RegisterOptionsPage("General", "General", function(mainCategory)
    local ctx = H.CreatePanel(nil, L["General"], {
        pageKey         = "General",
        defaultsButton  = true,
        -- The library's own words for the reset, the text Reset all settings carries
        -- (options-ui-§12, U-04; item 020's PRC-L-new1). No tail: PrettyChat ships no key
        -- bindings. The degradation stub answers nil, and the button then has no tooltip.
        defaultsTooltip = H.ResetAllTooltip(),
    })

    -- options-ui-§5 gives every sub-page a header Defaults button, and §12 puts the
    -- General page's behind the SAME implementation as the composed `Reset all
    -- settings` and `/pc resetall`: the confirmation popup, then PrettyChat:ResetAll.
    -- Not a reset of the General page's own rows, which would be a Defaults button doing less than
    -- the reset beside it. The minimap choice survives because it lives in the
    -- global store, which a profile reset does not reach (launcher-§3).
    ctx.panel.defaultsOnClick = function() PrettyChat:ConfirmResetAll() end
    H.SetRenderer(ctx, buildGeneralBody)
    return Settings.RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, L["General"])
end)

H.RegisterOptionsPage(CATEGORY_PAGE, CATEGORY_PAGE, function(mainCategory)
    local ctx = H.CreatePanel(nil, L["Categories"], {
        pageKey        = CATEGORY_PAGE,
        defaultsButton = true,
        -- One button over eight tabs, and it resets all eight (options-ui-§13: a
        -- page's Defaults MUST NOT narrow to the visible tab), so the sentence names
        -- every tab rather than a category or the selected one, and lists what it
        -- resets on each: the switch, the ticks and the formats (settings rework 2026-12-09, P3).
        defaultsTooltip = L["Restore every Categories setting on this profile to its default: each category's Enable switch, and every message's Rewrite this message tick and format."],
    })

    -- Parked for the library to wire onto the Defaults button on first OnShow, and
    -- forwarded to by the panel's OnDefault so the Settings window's own footer
    -- control reaches the same body (options-ui-§1).
    --
    -- PrettyChat:ResetCategoriesPage rather than the library's row-by-row
    -- RestoreDefaults: it writes every message category's rows through the helper's
    -- batched entry (Schema.ResetRows) and re-applies in ONE pass with ONE
    -- `[Set] reset Categories: N rows` line (debug-logging-§10), where the row-by-row
    -- form would run ApplyStrings once per row.
    --
    -- The library calls this from TWO places (PC-R-03): the header button's
    -- AceGUI OnClick, as onClick(widget, event, ...), and the canvas's OnDefault
    -- forwarder for the Settings window's footer control, as defaultsOnClick()
    -- with no arguments. The header click asks first (PRETTYCHAT_RESET_CATEGORIES);
    -- the footer path has already been confirmed by Blizzard's own Defaults dialog,
    -- so it resets directly rather than asking twice. The combat refusal stays in
    -- the library on both paths.
    ctx.panel.defaultsOnClick = function(...)
        if select("#", ...) > 0 then
            PrettyChat:ConfirmResetCategories()
        else
            PrettyChat:ResetCategoriesPage()
        end
    end

    H.SetRenderer(ctx, buildCategoriesBody)
    categoriesCtx = ctx
    return Settings.RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, L["Categories"])
end)

NS.Config = NS.Config or {}
NS.Config.BuildMain      = function(ctx) H.BuildLandingPage(ctx, LANDING_SPEC) end
NS.Config.RegisterPanels = function() H.CreateOptionsPanel() end

--- The Categories page's render-time state follows the settings it was drawn from: the gate
--- notice a General.enabled or General.visibility change moves (PC-20), and the strip's muted tabs
--- a <Cat>.enabled change moves (PC-21). Called from Schema.NotifyPanelChange on every notify,
--- addon-wide (a master write, a batched reset, every profile event's Reapply) or for one category
--- (its Enable row from the page or `/pc set`, its reset). A page whose notice and muted tabs
--- already match the settings is left alone, so a notify that moved neither (the console toggle,
--- a skin row, a format edit) rebuilds nothing. Otherwise a structural refresh: H.RefreshPanel
--- marks a hidden page dirty and SetRenderer's OnShow redraws it on its next show, and redraws an
--- open one now, keeping the scroll; the tab and the string on screen are ctx state, so the
--- redraw lands on the same ones. Before the page's first render there is nothing to compare,
--- and the first show draws it.
NS.Config.RefreshCategoriesPage = function()
    local ctx = categoriesCtx
    if not (ctx and ctx.__pcGate ~= nil) then return end
    if ctx.__pcGate == (gateState() or false) and ctx.__pcMuted == mutedState() then return end
    H.RefreshPanel(ctx, true)
end
