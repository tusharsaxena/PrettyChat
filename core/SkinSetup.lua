local addonName, NS = ...

-- core/SkinSetup.lua — the LibKa0s-Skin-1.0 seam: which skin this addon wears (skinning-§1, §3).
--
-- ── WHAT IT PUBLISHES ────────────────────────────────────────────────────────────────────────
--
--   NS.Skin                 the owner's facade, `Skin:For("PrettyChat")`: the painting vocabulary
--                           and Token / Color / Resolve / OnLooksChanged. Every color this addon
--                           writes itself reads here.
--   NS.SKIN_TOKENS          this addon's owner tokens (skinning-§1, LibKa0s Skin minor 7), handed
--                           to RegisterOwner: the colors no library token holds exactly.
--   NS.SKIN_FALLBACK        the Ka0s Default tokens the DEGRADED facade answers.
--   NS.SkinColor(name)      a color token as a call site writes it (three components when opaque).
--   NS.SkinEscape(name)     a color token as a "|cffrrggbb" escape, rounded to the byte, so markup
--                           written as a literal keeps its bytes on Ka0s Default (|cffaaaaaa).
--   NS.PanelEscape(name)    the same for a settings-panel note: the token's Ka0s Default copy
--                           while the Scope's "Ignore settings panel" is ticked, so the notes stay
--                           in the client's look with the rest of the page.
--   NS.SKIN_SOURCE_OPTIONS  the source row's values, and NS.SKIN_OPTIONS the skin row's (every
--   NS.SKIN_OPTIONS         registered skin, in the library's order). settings/SchemaSkin.lua reads both.
--   NS.SkinChoice()         the stored (source, skin) pair, read through NS.Schema.Get; "ka0s" and
--                           NS.DEFAULT_SKIN before AceDB has built the profile store.
--   NS.DEFAULT_SKIN         the client's default skin, Skin:DefaultSkin(): "forever" on WoW Forever,
--                           "ka0s" on Retail and without the library.
--   NS.WriteSkinChoice(s,k,i,m) THE WRITE SEAM (architecture-§5): every half through NS.Schema.Set,
--                           the one seam `/pc set` and the panel already write through. `i`, the
--                           Scope's `{ panel, fonts }`, writes the two exceptions, and `m`, the Font
--                           and texture section's `{ font, texture }`, the two overrides ("" for the
--                           skin's own); its `outline`, when not nil, writes skin.outline.
--   NS.SkinOverride()       the stored overrides: font, texture, each an LSM key or false.
--   NS.ApplySkinChoice(s,k) moves the applied skin: `Skin:SetChoice`, which repaints every frame
--                           recorded for this owner and THEN fires OnLooksChanged. No argument
--                           applies the stored pair with the stored exceptions, overrides and outline
--                           (PrettyChat:OnInitialize, every profile event); a nil half keeps that
--                           half (each Skin tab row's onChange).
--   NS.ApplySkinIgnore(p,f) moves the applied exceptions (`Skin:SetIgnore`), live.
--   NS.ApplySkinOverride(f,t) moves the applied overrides (`Skin:SetOverride`), live.
--   NS.SkinOutline()        the stored font outline mode, "hud" until the profile store exists.
--   NS.ApplySkinOutline(m)  moves the applied font outline (`Skin:SetOutline`, LibKa0s v1.82.0,
--                           Skin minor 9, ruling D-06), live; no argument applies the stored mode.
--   NS.SKIN_OUTLINE_OPTIONS the outline row's values: "all", "hud", "off", the library's order.
--   NS.SkinPaintAceTree(c)  the AceGUI widgets under a container this addon acquired itself,
--                           painted for this owner (`Skin:PaintAceTree`, the owner bound); release
--                           restores stock.
--   NS.MaybeShowSkinPicker() the first-run skin picker (LibKa0s OptionsSkinPicker, owner ruling
--                           O3): `O.SkinPicker` while the profile's `skin.pickerSeen` is false, the
--                           addon stands up and the player is out of combat. Answers the frame, or
--                           nil, "queued" behind another Ka0s addon's picker, or nil. `true` is the
--                           login's idle job: it only ever shows, never takes a picker down.
--   NS.HideSkinPicker()     takes a shown picker down (its pending preview put back) or out of the
--                           queue WITHOUT marking it seen: the stand-down, a profile that has seen
--                           it, and first on every profile event.
--   NS.SkinPickerSpec()     the spec NS.MaybeShowSkinPicker hands O.SkinPicker.
--   NS.SkinPreview          the picker's eye, `spec.preview` mode "console" (OptionsSkinPicker minor
--                           11): the debug console with `/pc test`'s sample, entered at a show with
--                           the console hidden, toggled by the eye, taken back at every close.
--   NS.RunSkinVerb()        the reserved `/pc skin` verb's act (LibKa0s v1.82.0, ruling D-16):
--                           O.SkinVerb(NS.SkinPickerSpec()), the picker on demand whatever
--                           `pickerSeen` says; the library-absent line on nil, "absent".
--
-- ── WHERE IT LOADS ───────────────────────────────────────────────────────────────────────────
--
-- After core/CoreSetup.lua (NS.Print, which the reload line goes through at call time) and before
-- settings/Schema.lua, whose load runs settings/SchemaSkin.lua's Schema.InstallSkinRows, which
-- reads NS.SKIN_OPTIONS and NS.SKIN_SOURCE_OPTIONS.
-- Registered at FILE LOAD (skinning-§1), so the EllesmereUI provider can offer the owner before
-- EllesmereUI dispatches its skins. RegisterOwner calls `get` once, before AceDB exists, and it
-- answers Ka0s Default; the profile's choice is applied by NS.ApplySkinChoice right after AceDB:New
-- (core/PrettyChat.lua).
--
-- ── WHY A ROW'S onChange PASSES ONE HALF ─────────────────────────────────────────────────────
--
-- The Skin tab and another addon's "Copy to every Ka0s addon" both call Skin:SetChoice FIRST and
-- write the store after, one half at a time. A row reaction that re-applied the whole stored pair
-- would apply the half-written one in between: a second repaint, to a skin the player never
-- picked. Applying only the row's own half against the applied choice makes each write a no-op
-- (SetChoice is idempotent), so a pick is ONE effective SetChoice and one repaint, while a bare
-- `/pc set skin.skin obsidian` still repaints.

local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)

local SOURCE_PATH, SKIN_PATH = "skin.source", "skin.skin"
local PANEL_PATH, FONTS_PATH = "skin.ignorePanel", "skin.ignoreFonts"
local FONT_PATH, TEXTURE_PATH = "skin.font", "skin.texture"
local OUTLINE_PATH = "skin.outline"
local OUTLINE_DEFAULT = "hud"
local DEFAULT = "ka0s"
-- The client's default skin (LibKa0s v1.94.0, Skin minor 18; skinning-§2): WoW Forever on the Forever
-- client, Ka0s Default on Retail. defaults/Profile.lua stores it, and a profile with no skin reads it.
NS.DEFAULT_SKIN = (Skin and type(Skin.DefaultSkin) == "function") and Skin:DefaultSkin() or DEFAULT
local LABEL = NS.BRAND_NAME

-- This addon's owner tokens (skinning-§1; Ka0sAddonsCommonTasks docs/2026-10-29-SKINNING_ROLLOUT/
-- gap PC-G2, decisions X1, X2 and X12). The settings pages and the tooltip lines PrettyChat writes
-- draw their notes in #aaaaaa (NS.Const.Color.gray), and no library token holds that value: the
-- nearest, text.muted and gtip.subtle, would move Ka0s Default by nine levels a channel. So each is
-- a name of this addon's own, `default` today's exact pixel (170/255, so NS.SkinEscape answers
-- |cffaaaaaa), following the nearest library ROLE token in every other skin and under EllesmereUI.
-- Two names rather than one, because a tooltip line follows the gtip family, which no skin
-- darkens, and a page note the text family.
--
-- The `/pc test` report's labels in the debug console (owner ruling U-25, 2026-11-20,
-- Ka0sAddonsCommonTasks docs/2026-11-20-LIBKA0S_94_97_99_100/SD_RULE.md): the console is a skinned
-- window, not a chat line, so L13 does not hold them. Each `default` is the pixel the report typed
-- (Const.Color.green 40ff40 and gold ffd700), so Ka0s Default keeps its bytes; every other skin draws
-- the role token: the labels `sem.good`, the category header `text.heading`. The gray placeholder
-- and error lines read `pc.note` (text.muted) and the white note() lines drop their escape for the
-- console's own `log.text` (modules/Override.lua, reportPalette).
--
-- The Categories page's gate notice (PC-20, issue #20): drawn only while Enable PrettyChat is off or
-- General visibility is not Always, in the warning color rather than the note gray. `pc.warn` follows
-- the library's `sem.warn`, and its `default` is that token's Ka0s Default copy, so the notice is the
-- same orange on Ka0s Default and while the Scope ignores the settings panel (NS.PanelEscape).
NS.SKIN_TOKENS = {
    ["pc.note"]        = { default = { 170 / 255, 170 / 255, 170 / 255, 1 }, follow = "text.muted" },
    ["pc.tipNote"]     = { default = { 170 / 255, 170 / 255, 170 / 255, 1 }, follow = "gtip.subtle" },
    ["pc.warn"]        = { default = { 1, 0.5, 0, 1 }, follow = "sem.warn" },
    ["pc.reportLabel"] = { default = { 64 / 255, 1, 64 / 255, 1 }, follow = "sem.good" },
    ["pc.reportHead"]  = { default = { 1, 215 / 255, 0, 1 }, follow = "text.heading" },
}

-- The Ka0s Default tokens the DEGRADED facade answers, limited to the ones this addon reads: its
-- owner tokens' defaults, and the library tokens a call site names, each copied from the library's
-- Ka0s Default. tests/test_skinsetup.lua holds every entry to the live library's value for this
-- owner, so a copy that drifts goes red. A surface converted to a token adds it here in the same
-- change.
NS.SKIN_FALLBACK = NS.SKIN_FALLBACK or {}
for name, def in pairs(NS.SKIN_TOKENS) do NS.SKIN_FALLBACK[name] = def.default end
-- The list entry's tooltip title (settings/Panel.lua, decision D2): WHITE, the 1, 1, 1 it typed.
NS.SKIN_FALLBACK["gtip.value"] = { 1, 1, 1, 1 }
-- The list entry's tooltip body (settings/Panel.lua, cause L2): the client's gold.
NS.SKIN_FALLBACK["gtip.line"] = { 1, 0.82, 0, 1 }

--- A color token's components AS A CALL SITE WRITES THEM: r, g, b for an opaque color and r, g, b,
--- a otherwise, so a site that passed three components before it read a token still passes three
--- on Ka0s Default. nil for a token the skin leaves alone. Read through NS.Skin at call time.
function NS.SkinColor(name)
    local r, g, b, a = NS.Skin.Color(name)
    if r == nil then return nil end
    if a == nil or a == 1 then return r, g, b end
    return r, g, b, a
end

--- A color token as a "|cffrrggbb" escape, each channel rounded to the nearest byte, so markup a
--- call site wrote as a literal keeps its bytes on Ka0s Default. Every call site concatenates the
--- answer, so it is never nil: a token the facade does not resolve (an owner-token definition
--- RegisterOwner refused, or a skin entry that leaves the token alone) takes its Ka0s Default copy
--- in NS.SKIN_FALLBACK, and a token with no copy answers "" (the text in the frame's own color).
local function escape(r, g, b)
    local function byte(v) return math.floor(v * 255 + 0.5) end
    return ("|cff%02x%02x%02x"):format(byte(r), byte(g), byte(b))
end

function NS.SkinEscape(name)
    local r, g, b = NS.Skin.Color(name)
    if r == nil then
        local c = NS.SKIN_FALLBACK[name]
        if not c then return "" end
        r, g, b = c[1], c[2], c[3]
    end
    return escape(r, g, b)
end

--- A settings-panel note's escape. The notes are text on the settings pages, so the Scope's "Ignore
--- settings panel" (a new profile's default) keeps them in the client's look with every other
--- piece of the page: the token's Ka0s Default copy, today's #aaaaaa. Otherwise NS.SkinEscape.
--- Read at build time; a Scope change re-renders the open pages a frame later (OptionsScroll).
--- Not for the list tooltip's lines, which are Blizzard's GameTooltip and outside the Scope.
function NS.PanelEscape(name)
    local c = NS.SKIN_FALLBACK[name]
    if c and Skin and type(Skin.GetIgnore) == "function" and (Skin:GetIgnore(addonName)) then
        return escape(c[1], c[2], c[3])
    end
    return NS.SkinEscape(name)
end

NS.SKIN_SOURCE_OPTIONS = {
    { value = "ka0s", text = NS.L["Ka0s skins"] },
    { value = "eui",  text = "EllesmereUI" },
}

-- The font outline modes (LibKa0s-Skin-1.0 minor 9's OUTLINE_MODES, ruling D-06), with the Skin
-- tab's words: where the skin outlines this addon's text. `/pc set skin.outline` validates against
-- them.
NS.SKIN_OUTLINE_OPTIONS = {
    { value = "all", text = NS.L["All text"] },
    { value = "hud", text = NS.L["HUD text only"] },
    { value = "off", text = NS.L["Off"] },
}

-- The skin row's values: every registered skin, Ka0s Default first. Without the library the one
-- skin the degraded facade can draw.
NS.SKIN_OPTIONS = NS.SKIN_OPTIONS or {}
if Skin and type(Skin.Skins) == "function" then
    for _, def in ipairs(Skin:Skins()) do
        NS.SKIN_OPTIONS[#NS.SKIN_OPTIONS + 1] = { value = def.key, text = def.label or def.key }
    end
end
if #NS.SKIN_OPTIONS == 0 then NS.SKIN_OPTIONS[1] = { value = DEFAULT, text = "Ka0s Default" } end

-- The schema's read and write, nil-safely: NS.Schema is settings/Schema.lua's and NS.db AceDB's,
-- and neither exists while this file loads. Dot calls: settings/Schema.lua binds the runtime's
-- members as values (Schema.Get = S.Get).
local function schemaGet(path)
    local S = NS.Schema
    if not (NS.db and S and S.Get) then return nil end
    return S.Get(path)
end

--- The stored pair: the client's default skin until the profile store exists.
function NS.SkinChoice()
    return schemaGet(SOURCE_PATH) or DEFAULT, schemaGet(SKIN_PATH) or NS.DEFAULT_SKIN
end

--- A stored override as the profile keeps it: the LSM key, or "" for the skin's own.
local function storedKey(v)
    if type(v) == "string" and v ~= "" then return v end
    return ""
end

--- The write seam: every half through NS.Schema.Set (validate, store, the [Set] line, onChange).
function NS.WriteSkinChoice(source, skin, ignore, media)
    local S = NS.Schema
    if not (NS.db and S and S.Set) then return end
    if source ~= nil then S.Set(SOURCE_PATH, source) end
    if skin ~= nil then S.Set(SKIN_PATH, skin) end
    if type(ignore) == "table" then
        S.Set(PANEL_PATH, ignore.panel == true)
        S.Set(FONTS_PATH, ignore.fonts == true)
    end
    if type(media) == "table" then
        S.Set(FONT_PATH, storedKey(media.font))
        S.Set(TEXTURE_PATH, storedKey(media.texture))
        if media.outline ~= nil then S.Set(OUTLINE_PATH, media.outline) end
    end
end

--- The stored font outline mode: the default's until the profile store exists.
function NS.SkinOutline()
    return schemaGet(OUTLINE_PATH) or OUTLINE_DEFAULT
end

--- The stored overrides: each an LSM key, or false for the skin's own.
function NS.SkinOverride()
    local font, texture = storedKey(schemaGet(FONT_PATH)), storedKey(schemaGet(TEXTURE_PATH))
    return font ~= "" and font or false, texture ~= "" and texture or false
end

--- The stored exceptions: the defaults' own until the profile store exists.
local function storedIgnore()
    if not NS.db then return true, false end
    return schemaGet(PANEL_PATH) == true, schemaGet(FONTS_PATH) == true
end

-- ── the first-run skin picker (LibKa0s OptionsSkinPicker, owner ruling O3, the console eye) ───
--
-- WHEN. Once after login, a few seconds after the world has loaded and out of combat, and again
-- after every profile event (core/PrettyChat.lua's shared adopt path), because a new, copied or
-- reset profile carries its own `pickerSeen`. Never while the addon stands down, and never in combat.
--
-- WHY THE LOGIN ONE WAITS (performance-§13, PC-117). PrettyChat:OnEnable queues it on
-- LibKa0s-Stepper-1.0's idle queue, because the picker and the console its eye opens are two windows
-- built with no player action, and the login frame is every addon's. The queue waits out combat, so
-- a /reload mid-fight shows the picker after the fight. The event frame and the timer are the
-- library's, shared by every Ka0s addon: this addon still registers no event for the picker, and the
-- one timer it arms itself is the one-time skin notice's combat retry below, which the stand-down
-- cancels (core/LifecycleSetup.lua; tests/test_disabled.lua pins both). A profile event asks at once,
-- and one in combat shows nothing: `pickerSeen` is still false, so the next login shows it.
--
-- SEEN. The library calls `onClose` once per showing, by any route the player takes (Apply, its
-- close control, the gear, Escape), and once for a picker still queued behind another Ka0s addon's
-- when that addon's "Apply to all Ka0s addons" dismisses it unshown; that is the one write of
-- `skin.pickerSeen`, through NS.Schema.Set. A close this addon makes itself (NS.HideSkinPicker:
-- the stand-down, a profile event) is not the player's and writes nothing.
--
-- THE EYE (LibKa0s OptionsSkinPicker minor 11, `spec.preview`, mode "console"; the owner's answer
-- "Debug console sample", Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND6/, which replaces
-- decision X6's no-eye). PrettyChat has no window, test mode or unlock mode, so its preview is the
-- debug console filled with `/pc test`'s sample lines. The mode is on while the console is shown:
-- `isActive` and `isShown` both read NS.DebugLog:IsShown(), the state the General page's console
-- checkbox and `/pc debug` move. A fresh showing with the console hidden calls `enter`, which runs
-- PrettyChat:TestToConsole(nil, true), the act the Test button and `/pc test` run, quiet (no report
-- header and no chat pointer: the player opened a picker, not a report), so the console opens with
-- the sample; the eye calls `exit` (NS.DebugLog:Hide(), the checkbox's own) and `enter` again; and
-- every close takes back what the picker and its eye moved (the library's restore). A console the
-- player already had open is the player's: the picker enters nothing, and a later `enter` (the
-- eye, or the restore of a console the eye hid) only shows it again, never writing a second
-- sample (`sampled`, cleared at each close). Nothing here is stored and the console has no combat
-- refusal, so a /reload while the picker is up leaves the console closed.
-- A pick previews on the open settings pages and the debug console, which follow the skin live.
--
-- QUEUED. One picker is up at a time across every Ka0s addon: while another addon's is up,
-- O.SkinPicker queues this one and answers nil, "queued", which is passed through.

local PICKER_PATH = "skin.pickerSeen"
local quietClose = false -- true while NS.HideSkinPicker takes the picker down
local sampled = false    -- this showing's console holds the sample, or is the player's own

local function consoleShown()
    local log = NS.DebugLog
    return (log and log:IsShown()) and true or false
end

--- The eye's mode on: the console shown, with `/pc test`'s sample the first time in a showing.
--- Nothing without the DebugLog library, whose absent console would send the sample to chat.
local function previewEnter()
    if not (LibStub and LibStub("LibKa0s-DebugLog-1.0", true)) then return end
    if sampled then
        NS.DebugLog:Show()
        return
    end
    sampled = true
    LibStub("AceAddon-3.0"):GetAddon(addonName):TestToConsole(nil, true)
end

--- The eye's mode off: the console hidden. A console hidden here is never sampled again this
--- showing, so the player's own console the eye hid comes back without the sample in it.
local function previewExit()
    sampled = true
    NS.DebugLog:Hide()
end

NS.SkinPreview = {
    mode = "console",
    enter = previewEnter, exit = previewExit,
    isActive = consoleShown, isShown = consoleShown,
}

--- The player's close: the picker seen, and nothing else. The library's put-back already wears the
--- stored choice (it reads `get` at the close), so the skin is not this callback's to move. Every
--- close, this addon's own included, runs after the library's preview restore, so the next showing
--- samples again.
local function pickerClosed()
    sampled = false
    if quietClose then return end
    local S = NS.Schema
    if not (NS.db and S and S.Set) then return end
    S.Set(PICKER_PATH, true)
end

function NS.SkinPickerSpec()
    return {
        owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice,
        -- The gear opens the General page (its own subcategory) on the Skin tab, whose key is
        -- "Appearance" (settings/Panel.lua's GENERAL_OPTS).
        page = "General", tab = "Appearance",
        -- The eye's mode (THE EYE, above); no one-shot onPreview beside it.
        preview = NS.SkinPreview,
        onClose = pickerClosed,
    }
end

--- True while this profile has not closed the picker and the addon stands up.
local function pickerDue()
    if not (NS.db and NS.Schema and NS.Schema.Get) then return false end
    if NS.Lifecycle and NS.Lifecycle:IsDown() then return false end
    return schemaGet(PICKER_PATH) == false
end

function NS.HideSkinPicker()
    local O = NS.Helpers
    if not (O and type(O.HideSkinPicker) == "function") then return end
    quietClose = true
    local ok, err = pcall(O.HideSkinPicker)
    quietClose = false
    if not ok then error(err, 0) end
end

--- Show the picker when this profile has not seen it: answers O.SkinPicker's frame, or nil, "queued"
--- while another Ka0s addon's picker is up (it shows when that one closes), or nil, "combat".
--- `fromIdle` (OnEnable's idle job, core/PrettyChat.lua) only ever shows: on a profile that has seen
--- the picker it leaves alone one the player opened with `/pc skin` since the loading screen.
function NS.MaybeShowSkinPicker(fromIdle)
    local O = NS.Helpers
    if not (O and type(O.SkinPicker) == "function") then return nil end
    if not pickerDue() then
        if not fromIdle then NS.HideSkinPicker() end
        return nil
    end
    local inCombat = _G.InCombatLockdown
    if inCombat and inCombat() then return nil, "combat" end
    return O.SkinPicker(NS.SkinPickerSpec())
end

-- ── the one-time skin notice (LibKa0s OptionsSkinPicker minor 9, SG-L3) ────────────────────────
-- A release that wants every account to learn skins exist raises lib.SKIN_NOTICE_VERSION. The first
-- addon to ask in a session claims the notice and shows the picker; every other addon records the
-- version and stays quiet. The record is `db.global.skinNotice`, a number: account-wide, so a profile
-- switch never shows it twice. In combat nothing is claimed; it asks again every 5 seconds until combat ends.
-- THE ONE TIMER THIS ADDON ARMS, and since LibKa0s v1.129.0 the library arms it: O.SkinNoticeArm
-- (OptionsSkinPickerQueue minor 2, PCS-25) owns the cancelable combat retry this file used to
-- hand-roll (PCS-1's C_Timer.NewTimer). A stand-down must leave nothing armed (slash-commands-§7):
-- PrettyChat.StandDown calls NS.CancelSkinNoticeRetry first, which is the handle's Cancel, and a
-- retry that fires stood down does nothing at all. The handle is built on the first ask, when the
-- library is known to be present; without it the ask answers nil, "unavailable".
local notice = nil
-- The sink the hold's line went to (skinSink, below), from an ask that combat held until the notice is
-- recorded or canceled; nil when nothing is held. The end goes where the hold went, so the log has both.
local heldSink = nil

--- The login's ask (`fromIdle`) comes while logging is always off, so its lines wait in the console's
--- at-enable queue; a profile event's is an event, and gated like any other.
local function skinSink(fromIdle) return fromIdle and NS.DebugLog.DebugAtEnable or NS.Debug end

--- Cancel the pending combat retry, if one is armed. Called by the stand-down.
function NS.CancelSkinNoticeRetry()
    heldSink = nil
    if notice then notice.Cancel() end
end

local function noticeGlobal()
    local d = NS.db
    return d and d.global or nil
end

local noticeStore = {
    get = function() local g = noticeGlobal(); return g and g.skinNotice or nil end,
    -- The library's own retry answers its outcome to nobody, but it records the notice here once combat
    -- is over, so a hold in the log gets its end (debug-logging-§8, held work) and claims no more.
    set = function(v)
        local g = noticeGlobal()
        if g then g.skinNotice = v end
        if heldSink then heldSink("Skin", "picker asked for again: combat ended") end
        heldSink = nil
    end,
}

--- Ask for the notice. A stood-down addon shows nothing, but a seen record still silences the rest
--- (SG-L3): the library records a notice another addon claimed and answers nil, "standdown".
function NS.MaybeShowSkinNotice()
    local O = NS.Helpers
    if not (O and type(O.SkinNoticeArm) == "function" and noticeGlobal()) then return nil, "unavailable" end
    notice = notice or O.SkinNoticeArm(function() return NS.SkinPickerSpec() end, noticeStore, {
        isStoodDown = function() return (NS.IsStoodDown and NS.IsStoodDown()) and true or false end,
    })
    return notice.Ask()
end

--- What became of the ask, one [Skin] line (debug-logging-§8, held work); nothing when the profile has
--- seen the picker.
local function tracePicker(fromIdle, due, frame, why)
    local write = skinSink(fromIdle)
    if frame then
        write("Skin", "picker shown (%s)", due and "first run" or "one-time skin notice")
    elseif why == "queued" then
        write("Skin", "picker queued behind another addon's")
    elseif why == "combat" then
        write("Skin", "picker held: in combat")
    end
end

local pickerFirstRun = NS.MaybeShowSkinPicker
function NS.MaybeShowSkinPicker(fromIdle)
    local due = pickerDue()
    local frame, why = NS.MaybeShowSkinNotice()
    if not frame and why ~= "queued" then
        heldSink = why == "combat" and skinSink(fromIdle) or nil
        frame, why = pickerFirstRun(fromIdle)
        if heldSink then why = "combat" end
    end
    tracePicker(fromIdle, due, frame, why)
    return frame, why
end

--- The reserved `/pc skin` verb's act (LibKa0s v1.82.0, OptionsSkinPicker minor 3, ruling D-16):
--- O.SkinVerb with the spec the first-run start builds, so it shows the picker a new profile shows
--- whatever skin.pickerSeen says. The library prints its own lines (combat on every call, queued,
--- unavailable); without LibKa0s the stub answers nil, "absent" and this prints the library-absent
--- line. The dispatcher refuses the verb while the addon is disabled (a feature verb, not on the
--- live set). Answers the picker's frame, or nil and the reason.
function NS.RunSkinVerb()
    local O = NS.Helpers
    local win, why
    if O and type(O.SkinVerb) == "function" then
        win, why = O.SkinVerb(NS.SkinPickerSpec())
    else
        why = "absent"
    end
    if win == nil and why == "absent" and NS.Print then
        NS.Print(("%s is unavailable: the LibKa0s library did not load."):format("/pc skin"))
    end
    return win, why
end

-- ── the degraded arm ─────────────────────────────────────────────────────────────────────────

if not Skin then
    local function color(name)
        local c = NS.SKIN_FALLBACK[name]
        if c then return c[1], c[2], c[3], c[4] or 1 end
    end
    local function noop() end
    local S = { owner = addonName, apiVersion = 3, FROM_SKIN = "@skin" }
    -- Every vocabulary name answers, as a no-op that never raises: this addon draws no frame of its
    -- own, so no primitive has a host meaning here. The list is LibKa0s-Skin-1.0's VOCAB;
    -- tests/test_skinsetup.lua holds this table to the live facade key for key.
    for _, name in ipairs({
        "Shell", "Panel", "Inset", "FadeRegions", "FadeNineSlice", "Button", "WhiteButtonLabel",
        "StateButtonLabel", "EditBox", "Checkbox", "Dropdown", "ScrollBar", "Tab", "SetTabSelection",
        "CloseButton", "PageButton", "SquareIcon", "SortHeaderBar", "Font", "White", "ApplyBarFill",
        "GetAccentColor", "GetPanelColor", "GetFont",
        "TitleBar", "Divider", "Footer", "Card", "Slider", "NavItem", "Drawer", "ListRow", "MenuFrame",
        "Tooltip", "Strip", "Cover", "Text", "ChartStyle", "BarStyle", "IconBorder", "GlowColor",
        "BarTexture", "FontFlags", "HudFontSize", "Mark",
        -- LibKa0s v1.85.0: nil is each getter's degraded answer, and BarGloss draws nothing.
        "HudTextColor", "HudLabelColor", "BarFillColor", "HudShadow", "BarGloss", "HoverArt",
        -- LibKa0s v1.85.0 (Skin minor 16, R5-L3): Band answers nil, there being no band frame,
        -- and Header places nothing.
        "Band", "Header",
    }) do S[name] = noop end
    -- The two answers a font setting draws with (LibKa0s v1.82.0, SkinPaintExtras minor 7), never
    -- nil, so a caller's SetFont never reads "no flags" or "no size": a picked flag as stored; From
    -- skin or nothing stored through the stored Font outline, as the library reads it ("OUTLINE"
    -- under "all", "" under "off", and under "hud" "OUTLINE" for the HUD but "" for
    -- `where == "window"`); a stored size above 0 as is, else 12. PrettyChat draws no font of its own.
    S.FontFlags = function(value, where)
        if type(value) == "string" and value ~= S.FROM_SKIN then return value end
        local mode = NS.SkinOutline()
        if mode == "off" or (mode == "hud" and where == "window") then return "" end
        return "OUTLINE"
    end
    S.HudFontSize = function(size)
        local n = tonumber(size)
        if n and n > 0 then return n end
        return 12
    end
    -- LibKa0s v1.85.0 (SkinPaintExtras minor 9): a string a caller concatenates, so never nil. The
    -- same markup in the art's own color, there being no tint to read.
    S.MarkText = function(path, size)
        size = size or 14
        return ("|T%s:%d:%d|t"):format(path, size, size)
    end
    -- LibKa0s v1.85.0 (SkinPaintExtras minor 14, the Options document's stub): the one member that
    -- must draw. Unused here, since PrettyChat has no HUD, but the facade owes it whole.
    S.HudFont = function(fs, opts)
        opts = type(opts) == "table" and opts or {}
        local face = opts.face
        if type(face) ~= "string" or face == "" then face = _G.STANDARD_TEXT_FONT end
        if type(face) ~= "string" then return nil end
        fs:SetFont(face, S.HudFontSize(opts.size), S.FontFlags(opts.flags))
        local on = opts.shadow and true or false
        fs:SetShadowColor(0, 0, 0, on and 1 or 0)
        fs:SetShadowOffset(on and 1 or 0, on and -1 or 0)
    end

    -- LibKa0s v1.85.0 (SkinPaintExtras minor 16): the stored three as handed, there being no skin to
    -- defer to. Unused here, since PrettyChat draws no bar, but a no-op would answer no style.
    S.BarBorder = function(style, show, size) return style, show, size end

    S.Token = function(name) return NS.SKIN_FALLBACK[name] end
    S.Color = color
    -- LibKa0s v1.129.0 (Skin minor 19, LIB-TC-35): `text` wrapped in the token's escape, the
    -- library's `|cffRRGGBB<text>|r` from the Ka0s Default copy, and tostring(text) alone for a
    -- token with no copy, as the live facade answers a token the skin leaves alone.
    S.Escape = function(token, text)
        local r, g, b = color(token)
        if r == nil then return tostring(text) end
        return escape(r, g, b) .. tostring(text) .. "|r"
    end
    S.Resolve = function(kind, value, fromSkin)
        if fromSkin or value == S.FROM_SKIN then return S.Token(kind) end
        return value
    end
    S.OnLooksChanged = function(fn) return fn end   -- the skin never changes without the library
    S.IsEnabled = function() return false end
    S.GetStyle = function() return "ka0s:" .. DEFAULT end

    NS.Skin = S
    function NS.ApplySkinChoice() return false, false end
    function NS.ApplySkinIgnore() return false, false end
    function NS.ApplySkinOverride() return false end
    function NS.ApplySkinOutline() return false end
    -- Nothing to paint an AceGUI row with: stock AceGUI, as the client draws it.
    function NS.SkinPaintAceTree() return 0 end
    return
end

-- ── the live seam ────────────────────────────────────────────────────────────────────────────

NS.Skin = Skin:For(addonName)
Skin:RegisterOwner(addonName, {
    label  = LABEL,
    get    = NS.SkinChoice,
    set    = NS.WriteSkinChoice,
    tokens = NS.SKIN_TOKENS,
    -- A refused owner-token definition is logged once, to the debug console rather than the
    -- client's error handler. Late-bound: NS.Debug is core/DebugLogSetup.lua's, a line below.
    log    = function(line) if NS.Debug then NS.Debug("Skin", "%s", tostring(line)) end end,
})

-- The one line a reload request earns on the path that has no popup of its own (a profile event
-- leaving an EllesmereUI that painted this session). The Skin tab raises the library's popup for
-- its own picks.
local RELOAD_LINE = NS.L["Reload your interface (/reload) to finish changing the skin."]

-- The AceGUI rows (SkinAce.lua). It guards on the member, so a copy whose SkinAce secondary did
-- not attach paints nothing.
function NS.SkinPaintAceTree(container)
    if type(Skin.PaintAceTree) ~= "function" then return 0 end
    return Skin:PaintAceTree(addonName, container)
end

--- No argument applies the stored exceptions; a nil half keeps that half.
function NS.ApplySkinIgnore(panel, fonts)
    if type(Skin.SetIgnore) ~= "function" then return false, false end
    if panel == nil and fonts == nil then panel, fonts = storedIgnore() end
    local changed, reload = Skin:SetIgnore(addonName, panel, fonts)
    if reload and NS.Print then NS.Print(RELOAD_LINE) end
    return changed, reload
end

--- No argument applies the stored overrides; a nil half keeps that half, false or "" clears it.
function NS.ApplySkinOverride(font, texture)
    if type(Skin.SetOverride) ~= "function" then return false end
    if font == nil and texture == nil then font, texture = NS.SkinOverride() end
    return Skin:SetOverride(addonName, font, texture)
end

--- No argument applies the stored outline; the library reads an unknown mode as "hud".
function NS.ApplySkinOutline(mode)
    if type(Skin.SetOutline) ~= "function" then return false end
    if mode == nil then mode = NS.SkinOutline() end
    return Skin:SetOutline(addonName, mode)
end

--- No argument applies the stored pair AND the stored exceptions, overrides and outline; a nil half
--- keeps that half and leaves the rest alone (each Skin tab row).
function NS.ApplySkinChoice(source, skin)
    local whole = source == nil and skin == nil
    if whole then source, skin = NS.SkinChoice() end
    local changed, reload = Skin:SetChoice(addonName, source, skin)
    if reload and NS.Print then NS.Print(RELOAD_LINE) end
    if whole then
        NS.ApplySkinIgnore()
        NS.ApplySkinOverride()
        NS.ApplySkinOutline()
    end
    return changed, reload
end
