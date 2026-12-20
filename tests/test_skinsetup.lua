-- tests/test_skinsetup.lua — the LibKa0s-Skin-1.0 seam (core/SkinSetup.lua, skinning-§1 to §3).
--
-- What this addon owes the skin engine, and nothing the library pins itself: the owner is
-- registered under the folder name with this addon's read and write seams and its two owner
-- tokens; the eight skin.* keys default to the client's default skin and are skipRender schema rows on the
-- General page's Skin tab (group "Appearance"); a skin write changes no chat string, so it skips
-- the ApplyStrings pass (decision D8); the profile's skin is applied right after AceDB exists and
-- on every profile event; one pick, from this addon's tab or from another addon's copy, is ONE
-- effective SetChoice (one OnLooksChanged), however many store writes follow it; and the degraded
-- facade answers every name the live one carries, with Ka0s Default's values.
--
-- Every case builds its own instance (tests/loader.lua), so no case inherits another's skin.

local ctx  = _G.PC_TEST
local t    = ctx.t
local test = ctx.test

local OWNER = "PrettyChat"
-- The client's default skin under the active kit profile (LibKa0s v1.94.0, skinning-§2): WoW Forever
-- on forever, Ka0s Default on retail. Pinned from the profile, never read back from the addon.
local CLIENT_SKIN = dofile(ctx.root .. "/tests/_kit/mock_client.lua").current() == "forever" and "forever" or "ka0s"

--- Ka0s Default by name, for a case that pins its values: under the forever kit profile a fresh
--- instance wears WoW Forever (the client's default skin).
local function onKa0s(Skin)
    Skin:SetChoice(OWNER, "ka0s", "ka0s")
end

--- A fresh live instance, its Skin library, and a repaint counter on its facade.
local function live()
    local inst = ctx.loadAddon()
    local Skin = inst.env.LibStub("LibKa0s-Skin-1.0")
    local counter = { looks = 0 }
    inst.NS.Skin.OnLooksChanged(function() counter.looks = counter.looks + 1 end)
    return inst, Skin, counter
end

--- Run a `/pc` line with the chat transcript silenced.
local function slash(inst, line)
    local cf = inst.env.DEFAULT_CHAT_FRAME
    local add = cf.AddMessage
    cf.AddMessage = function() end
    local ok, err = pcall(inst.addon.OnSlashCommand, inst.addon, line)
    cf.AddMessage = add
    if not ok then error(err, 0) end
end

local SKIN_PATHS = {
    "skin.source", "skin.skin", "skin.ignorePanel", "skin.ignoreFonts", "skin.font", "skin.texture",
    "skin.outline", "skin.pickerSeen",
}

-- ── the owner ────────────────────────────────────────────────────────────────────────────────

test("Skin seam: the owner is the folder name, and NS.Skin is its facade", function()
    -- red under: registering under the brand or a typo (the library keys every frame and every
    -- listener by owner), or publishing a facade of some other owner.
    local inst, Skin = live()
    t.truthy(Skin:IsOwner(OWNER), "core/SkinSetup.lua did not register the owner")
    t.truthy(rawequal(inst.NS.Skin, Skin:For(OWNER)), "NS.Skin is not Skin:For(\"PrettyChat\")")
    t.eq(inst.NS.Skin.owner, OWNER)
    t.eq(Skin:OwnerLabel(OWNER), "Ka0s Pretty Chat", "the copy confirmation names the addon by its brand")
end)

test("Skin seam: the read answers the client's default skin before the profile store exists", function()
    -- RegisterOwner calls `get` at FILE LOAD, before AceDB:New; a getter that raised there would be
    -- a visible Lua error on every login.
    local inst = live()
    local NS = inst.NS
    local db = NS.db
    NS.db = nil
    local ok, source, skin = pcall(NS.SkinChoice)
    NS.db = db
    t.truthy(ok, "NS.SkinChoice raised without a store: " .. tostring(source))
    t.eq(source, "ka0s")
    t.eq(skin, CLIENT_SKIN, "WoW Forever on Forever, Ka0s Default on Retail")
end)

test("Skin seam: the owner tokens keep Ka0s Default's #aaaaaa and follow the skin elsewhere", function()
    -- X1/X2/X12: pc.note and pc.tipNote are today's exact gray on Ka0s Default, and the nearest
    -- library ROLE token in every other skin. red under: a token snapped to text.muted on Ka0s
    -- Default (|cffb3b3b8), a name the library refuses (a library family), or no follow.
    local inst, Skin = live()
    local NS = inst.NS
    onKa0s(Skin)
    t.eq(NS.SkinEscape("pc.note"), "|cffaaaaaa", "the page note on Ka0s Default")
    t.eq(NS.SkinEscape("pc.tipNote"), "|cffaaaaaa", "the tooltip note on Ka0s Default")
    local r, g, b = NS.SkinColor("pc.note")
    t.eq(select("#", NS.SkinColor("pc.note")), 3, "an opaque token is three components")
    t.truthy(math.abs(r - 170 / 255) < 1e-6 and r == g and g == b, "pc.note is 170/255 gray")
    Skin:SetChoice(OWNER, "ka0s", "obsidian")
    local obsidian = Skin:ResolveSkin("obsidian")
    local pr, pg, pb = NS.Skin.Color("pc.note")
    local m = obsidian["text.muted"]
    t.truthy(pr == m[1] and pg == m[2] and pb == m[3], "pc.note follows text.muted under Obsidian")
    local tr, tg, tb = NS.Skin.Color("pc.tipNote")
    local s = obsidian["gtip.subtle"]
    t.truthy(tr == s[1] and tg == s[2] and tb == s[3], "pc.tipNote follows gtip.subtle under Obsidian")
end)

-- ── the keys and the rows ────────────────────────────────────────────────────────────────────

test("Skin seam: the eight skin keys default to the client's default skin, as skipRender Skin-tab rows", function()
    -- red under: a default other than today's look, a row that renders itself on top of the
    -- library's tab, or a row on some other page or tab.
    local inst = live()
    local NS = inst.NS
    local d = NS.ProfileDefaults.profile.skin
    t.eq(d.source, "ka0s")
    t.eq(d.skin, CLIENT_SKIN, "WoW Forever on Forever, Ka0s Default on Retail")
    t.eq(d.ignorePanel, true, "a new profile leaves the settings panel the client's")
    t.eq(d.ignoreFonts, false, "and skins the fonts")
    t.eq(d.font, "")
    t.eq(d.texture, "")
    t.eq(d.outline, "hud", "D-10: HUD text only")
    t.eq(d.pickerSeen, false, "O3: the first-run picker shows on every profile")
    for _, path in ipairs(SKIN_PATHS) do
        local row = NS.Schema.FindByPath(path)
        t.truthy(row ~= nil, path .. " is not a schema row")
        t.eq(row.page, "General", path .. ": page")
        t.eq(row.group, "Appearance", path .. ": group, the key O.AppearanceTab answers")
        t.eq(row.category, "General", path .. ": category")
        t.truthy(row.skipRender == true, path .. ": the tab draws it, so it must be skipRender")
        t.eq(NS.Schema.Get(path), row.default, path .. ": reads its default on a fresh profile")
    end
end)

test("Skin seam: the skin row's values are every registered skin, in the library's order", function()
    local inst, Skin = live()
    local values = inst.NS.Schema.FindByPath("skin.skin").values
    local skins = Skin:Skins()
    t.eq(#values, #skins, "one value per registered skin")
    for i, def in ipairs(skins) do t.eq(values[i].value, def.key, "value " .. i) end
    t.eq(values[1].value, "ka0s", "Ka0s Default first")
end)

test("Skin seam: /pc list category never offers skin as a message category", function()
    -- D7: the rows are stored under the virtual General category, so the category list is
    -- CATEGORY_ORDER's and nothing else.
    local inst = live()
    for _, c in ipairs(inst.NS.Schema.CATEGORY_ORDER) do
        t.neq(c:lower(), "skin", "CATEGORY_ORDER carries a skin category")
    end
end)

-- ── the write seam ───────────────────────────────────────────────────────────────────────────

test("Skin seam: /pc set refuses an unknown skin and applies a registered one, one repaint", function()
    local inst, Skin, counter = live()
    local NS = inst.NS
    slash(inst, "set skin.skin no-such-skin")
    t.eq(NS.db.profile.skin.skin, CLIENT_SKIN, "an unknown skin was stored")
    t.eq(counter.looks, 0, "a refused set repainted")
    slash(inst, "set skin.skin obsidian")
    t.eq(NS.db.profile.skin.skin, "obsidian", "a registered skin was refused")
    t.eq(select(2, Skin:GetChoice(OWNER)), "obsidian", "a bare set must move the applied skin")
    t.eq(counter.looks, 1, "one set, one repaint")
end)

test("Skin seam: a skin write re-applies no chat string (D8), and still refreshes the panel", function()
    -- red under: the announce tail running ApplyStrings for a skin.* row, a pass over every
    -- format global for a write that changes none of them.
    local inst = live()
    local NS, addon = inst.NS, inst.addon
    local apply, applied = addon.ApplyStrings, 0
    addon.ApplyStrings = function(...) applied = applied + 1; return apply(...) end
    local notify, notified = NS.Schema.NotifyPanelChange, 0
    NS.Schema.NotifyPanelChange = function(...) notified = notified + 1; return notify(...) end
    local ok, err = pcall(function()
        NS.Schema.Set("skin.skin", "glass")
        NS.Schema.Set("skin.ignoreFonts", true)
        t.eq(applied, 0, "a skin write ran ApplyStrings")
        t.truthy(notified >= 2, "a skin write must still refresh the panel")
        NS.Schema.Set("General.enabled", true)
    end)
    addon.ApplyStrings, NS.Schema.NotifyPanelChange = apply, notify
    if not ok then error(err, 0) end
end)

test("Skin seam: WriteSkinChoice writes every half through the schema, and the overrides as keys", function()
    local inst, Skin = live()
    local NS = inst.NS
    local set, seen = NS.Schema.Set, {}
    NS.Schema.Set = function(path, v) seen[#seen + 1] = path; return set(path, v) end
    local ok, err = pcall(NS.WriteSkinChoice, "ka0s", "ember", { panel = false, fonts = true },
        { font = "Oxanium", texture = false })
    NS.Schema.Set = set
    if not ok then error(err, 0) end
    t.eq(table.concat(seen, ","),
        "skin.source,skin.skin,skin.ignorePanel,skin.ignoreFonts,skin.font,skin.texture",
        "every half lands through NS.Schema.Set, the seam /pc set writes through")
    local s = NS.db.profile.skin
    t.eq(s.skin, "ember")
    t.eq(s.ignorePanel, false)
    t.eq(s.ignoreFonts, true)
    t.eq(s.font, "Oxanium")
    t.eq(s.texture, "", "false is the skin's own, stored as \"\"")
    t.eq(select(2, Skin:GetChoice(OWNER)), "ember", "the skin row's onChange applied its half")
    local font, texture = NS.SkinOverride()
    t.eq(font, "Oxanium")
    t.eq(texture, false)
end)

-- ── the tab ──────────────────────────────────────────────────────────────────────────────────

--- Show General, click its Skin tab, and answer the CheckBox whose label ends with `name`.
local function skinTabChoice(inst, name)
    local env = inst.env
    for _, sub in ipairs(env._settings.subcategories) do
        if sub.name == "General" then sub.frame:Show() end
    end
    local page = inst.NS.Helpers.__panelFor("General")
    local mark = #env._widgets
    for _, b in ipairs(page.__tabLayout.buttons) do
        if b.text == "Skin" then b:FireScript("OnClick") end
    end
    t.eq(page.activeTab, "Appearance", "the Skin tab opened")
    for i = mark + 1, #env._widgets do
        local w = env._widgets[i]
        local label = tostring(w.labelText or "")
        if w.type == "CheckBox" and label:sub(-#name) == name then return w end
    end
end

test("Skin seam: one Skin tab pick is one effective SetChoice and one repaint", function()
    -- The tab calls SetChoice first, then the write seam, which writes both rows through
    -- NS.Schema.Set; each row's onChange applies only its own half and finds it applied already.
    -- red under: an onChange that re-applies the whole stored pair (two repaints, the first to a
    -- half-written skin), or a seam that writes the profile around NS.Schema.Set.
    local inst, Skin, counter = live()
    local cb = skinTabChoice(inst, "Obsidian")
    t.truthy(cb ~= nil, "the Skin tab drew no Obsidian choice")
    cb:SetValue(true)
    cb:Fire("OnValueChanged", true)
    t.eq(counter.looks, 1, "one pick must repaint exactly once")
    local source, skin = Skin:GetChoice(OWNER)
    t.eq(source, "ka0s")
    t.eq(skin, "obsidian", "the pick did not move the applied skin")
    t.eq(inst.NS.db.profile.skin.skin, "obsidian", "the pick did not reach the profile")
end)

test("Skin seam: another addon's copy to every Ka0s addon repaints PrettyChat once", function()
    -- The library's copy calls SetChoice for each other owner, then WriteChoice, which reaches this
    -- addon's registered setter.
    local inst, Skin, counter = live()
    Skin:SetChoice(OWNER, "ka0s", "ember")
    t.truthy(Skin:WriteChoice(OWNER, "ka0s", "ember"), "the copy's write did not reach this addon's setter")
    t.eq(counter.looks, 1, "a copy must repaint this addon exactly once")
    t.eq(inst.NS.db.profile.skin.skin, "ember", "the copy did not land in the profile")
end)

-- ── the profile events ───────────────────────────────────────────────────────────────────────

test("Skin seam: a profile switch, copy and reset each apply the incoming profile's skin", function()
    -- skinning-§2. red under: a profile callback that never re-applies the choice.
    local inst, Skin, counter = live()
    local db = inst.addon.db
    db:SetProfile("SkinProbe")
    db.profile.skin.skin = "glass"
    db:SetProfile("Default")
    t.eq(select(2, Skin:GetChoice(OWNER)), CLIENT_SKIN, "back on Default, Default's skin")
    counter.looks = 0
    db:SetProfile("SkinProbe")
    t.eq(select(2, Skin:GetChoice(OWNER)), "glass", "the switch did not move the applied skin")
    t.eq(counter.looks, 1, "one switch, one repaint")
    db:SetProfile("Default")
    db:CopyProfile("SkinProbe")
    t.eq(select(2, Skin:GetChoice(OWNER)), "glass", "the copy did not apply the copied skin")
    db:ResetProfile()
    t.eq(select(2, Skin:GetChoice(OWNER)), CLIENT_SKIN, "the reset did not put the default skin back")
end)

test("Skin seam: a profile's stored exceptions and overrides are applied with its skin", function()
    -- OnInitialize and the profile events call NS.ApplySkinChoice() with no argument.
    -- red under: applying the stored pair and not the Scope or the overrides.
    local inst, Skin = live()
    local s = inst.NS.db.profile.skin
    s.ignorePanel, s.ignoreFonts, s.font = false, true, "Oxanium"
    inst.NS.ApplySkinChoice()
    local panel, fonts = Skin:GetIgnore(OWNER)
    t.eq(panel, false, "the stored panel exception")
    t.eq(fonts, true, "the stored fonts exception")
    t.eq((Skin:GetOverride(OWNER)), "Oxanium", "the stored font override")
end)

test("Skin seam: a skin write still lands while the addon is stood down", function()
    -- The skin is setup, not a feature (the stand-down latch, slash-commands-§7).
    local inst, Skin = live()
    inst.NS.Schema.Set("General.enabled", false)
    slash(inst, "set skin.skin ember")
    t.eq(select(2, Skin:GetChoice(OWNER)), "ember", "a stood-down addon refused a skin")
    inst.NS.Schema.Set("General.enabled", true)
end)

-- ── the one-time skin notice ─────────────────────────────────────────────────────────────────
--
-- Characterization of NS.MaybeShowSkinNotice's answers, written before its combat retry moved to
-- the library's O.SkinNoticeArm (LibKa0s v1.129.0, PCS-25), and held through the move. The
-- stand-down cancel is tests/test_disabled.lua's disabled/4b.

--- A live instance whose InCombatLockdown answers `state.combat`, with the notice unseen and
--- unclaimed this session and no retry pending.
local function noticeInstance(state)
    local inst = ctx.loadAddon({ mock = function(m) m.InCombatLockdown = function() return state.combat end end })
    inst.addon.db.global.skinNotice = nil
    inst.env.LibStub("LibKa0s-Options-1.0").__noticeClaimed = nil
    -- OnEnable may have asked in combat and armed a retry: cancel it through the host seam the
    -- stand-down uses, so each case counts only what it arms itself.
    inst.NS.CancelSkinNoticeRetry()
    return inst
end

test("Skin notice: in combat repeated asks arm one retry, and the retry asks again once combat ends",
function()
    -- red under: a retry armed per ask (two timers), or a retry that re-arms out of combat.
    local state = { combat = true }
    local inst = noticeInstance(state)
    local _, why = inst.NS.MaybeShowSkinNotice()
    t.eq(why, "combat", "in combat the notice waits")
    local _, again = inst.NS.MaybeShowSkinNotice()
    t.eq(again, "combat")
    t.eq(#inst.env.__timers(), 1, "two asks in combat arm exactly one retry")

    t.eq(inst.env.__fireTimers(), 1, "a retry still in combat asks again")
    t.eq(#inst.env.__timers(), 1, "and arms the next one")

    state.combat = false
    t.eq(inst.env.__fireTimers(), 1, "the retry after combat runs once")
    -- The picker it showed samples the console a step a frame (PL-R-PrettyChat STEP): that fill is
    -- the one timer left, and it ends on its own.
    for _ = 1, 50 do
        if not inst.NS.SamplePending() then break end
        inst.env.__fireTimers()
    end
    t.eq(#inst.env.__timers(), 0, "and arms nothing more out of combat")
    t.eq(inst.addon.db.global.skinNotice, inst.env.LibStub("LibKa0s-Options-1.0").SKIN_NOTICE_VERSION,
        "the notice this addon claimed is recorded")
end)

test("Skin notice: stood down it shows nothing, and records a notice another addon claimed", function()
    -- SG-L3: a seen record still silences the rest. red under: a stood-down ask that shows the
    -- picker, arms a retry, or drops the record.
    local state = { combat = false }
    local inst = noticeInstance(state)
    inst.NS.Schema.Set("General.enabled", false)
    local Opt = inst.env.LibStub("LibKa0s-Options-1.0")
    Opt.__noticeClaimed = Opt.SKIN_NOTICE_VERSION
    local frame, why = inst.NS.MaybeShowSkinNotice()
    t.nilv(frame, "no picker")
    t.eq(why, "standdown")
    t.eq(inst.addon.db.global.skinNotice, Opt.SKIN_NOTICE_VERSION, "the claimed notice is recorded")
    t.eq(#inst.env.__timers(), 0, "and nothing is armed")
    inst.NS.Schema.Set("General.enabled", true)
end)

test("Skin notice: without the library it answers unavailable", function()
    local b = ctx.loadAddon({ skip = { "libs/LibKa0s/Core.lua" } })
    local frame, why = b.NS.MaybeShowSkinNotice()
    t.nilv(frame)
    t.eq(why, "unavailable")
end)

-- ── the degraded arm ─────────────────────────────────────────────────────────────────────────

local bare = ctx.loadAddon({ skip = { "libs/LibKa0s/Core.lua" } })

test("Skin seam: the library-absent load has no Skin major and falls back to the host facade", function()
    t.nilv(bare.env.LibStub("LibKa0s-Skin-1.0", true), "the degraded arm has no Skin major")
    t.truthy(type(bare.NS.Skin) == "table", "and NS.Skin is the host's table")
    t.eq(bare.NS.Skin.owner, OWNER)
    t.eq(bare.NS.SkinEscape("pc.note"), "|cffaaaaaa", "the degraded facade answers Ka0s Default")
end)

test("Skin seam: the degraded facade answers every name the live facade carries", function()
    -- A facade is per owner and built by `For`, so this is the two-table form, key for key, with
    -- nothing ignored: a vocabulary name the library adds fails here until the stub answers it.
    local inst = live()
    ctx.assertSurfaceParity(inst.NS.Skin, bare.NS.Skin, "Skin facade vs host stub", {})
end)

test("Skin seam: the degraded Escape wraps text as the live facade does", function()
    -- Skin minor 19 (LibKa0s v1.129.0) added S.Escape to the facade. Parity sees the name only, so
    -- this pins the bytes: the token's escape, the text, the reset, and the bare text for a token
    -- with no copy. red under: a no-op stub, a missing |r, or nil for an unknown token.
    local inst = live()
    t.eq(bare.NS.Skin.Escape("pc.note", "x"), "|cffaaaaaax|r", "the degraded facade's Ka0s Default")
    t.eq(inst.NS.Skin.Escape("pc.note", "x"), inst.NS.SkinEscape("pc.note") .. "x|r",
        "the live facade: the client's default skin, as NS.SkinEscape reads it")
    t.eq(bare.NS.Skin.Escape("pc.unknown", 7), "7", "no copy: the text alone")
end)

test("Skin seam: the degraded HudFont draws and MarkText answers a string", function()
    -- Parity sees names only, and HudFont is the one v1.85.0 member a no-op breaks. red under: a
    -- no-op stub, flags passed raw to SetFont, a shadow arm left unwritten, no client-face
    -- fallback, a SetFont with no face (the Options document, section 7), another MarkText size.
    local S = bare.NS.Skin
    local calls = {}
    local fs = {
        SetFont = function(_, face, size, flags)
            calls.fonts = (calls.fonts or 0) + 1
            calls.face, calls.size, calls.flags = face, size, flags
        end,
        SetShadowColor = function(_, _, _, _, a) calls.alpha = a end,
        SetShadowOffset = function(_, x, y) calls.x, calls.y = x, y end,
    }
    S.HudFont(fs, { face = "Fonts\\X.ttf", size = 0, flags = S.FROM_SKIN, shadow = true })
    t.eq(calls.face, "Fonts\\X.ttf", "the host's face")
    t.eq(calls.size, 12, "a size not above 0 takes 12")
    t.eq(calls.flags, "OUTLINE", "the sentinel never reaches SetFont")
    t.eq(calls.alpha, 1, "a stored shadow's color")
    t.eq(calls.x, 1)
    S.HudFont(fs, { face = "Fonts\\X.ttf", size = 14, flags = "", shadow = false })
    t.eq(calls.alpha, 0, "the off arm clears")
    t.eq(calls.y, 0)
    t.eq(S.MarkText("a\\b", 10), "|Ta\\b:10:10|t", "the art's own color, no tint to read")
    t.eq(S.MarkText("a\\b"), "|Ta\\b:14:14|t", "no size takes 14")

    calls.face = nil
    S.HudFont(fs, { size = 14 })
    t.eq(calls.face, bare.env.STANDARD_TEXT_FONT, "no face goes straight to the client's")

    -- With no face at all it leaves the string alone and answers nil. Read before the restore, so
    -- a failure here cannot strand the shared instance without the global.
    local clientFace = bare.env.STANDARD_TEXT_FONT
    calls.fonts = 0
    bare.env.STANDARD_TEXT_FONT = nil
    local answer = S.HudFont(fs, { size = 14 })
    bare.env.STANDARD_TEXT_FONT = clientFace
    t.nilv(answer, "no face at all answers nil")
    t.eq(calls.fonts, 0, "and never reaches SetFont")
end)

test("Skin seam: the degraded BarBorder answers the stored three it is handed", function()
    -- Parity sees names only. red under: a no-op, which answers no style.
    local inst = ctx.loadAddon({ skip = { "libs/LibKa0s/Core.lua" } })
    local style, show, size = inst.NS.Skin.BarBorder("Solid", false, 2, true)
    t.eq(style, "Solid")
    t.eq(show, false)
    t.eq(size, 2)
end)

test("Skin seam: the degraded FontFlags and HudFontSize answer real values, never nil", function()
    -- Parity checks names and types only, so a regression to the no-op (nil, which SetFont
    -- refuses) would pass it. These are the values, in the library's own shape: a picked flag as
    -- stored; From skin (or nothing stored) through the Font outline, with `where == "window"`
    -- reading the window text's half.
    local inst = ctx.loadAddon({ skip = { "libs/LibKa0s/Core.lua" } })
    local S = inst.NS.Skin
    t.eq(S.FontFlags("THICKOUTLINE"), "THICKOUTLINE", "a picked flag answers as stored")
    t.eq(S.FontFlags(""), "", "a picked none answers as stored")
    t.eq(S.FontFlags(nil), "OUTLINE", "the HUD under the default, HUD only (D-10)")
    t.eq(S.FontFlags(nil, "window"), "", "window text under the default, HUD only (D-10)")
    inst.NS.Schema.Set("skin.outline", "all")
    t.eq(S.FontFlags(S.FROM_SKIN), "OUTLINE", "From skin under All text")
    t.eq(S.FontFlags(nil), "OUTLINE", "nothing stored under All text")
    t.eq(S.FontFlags(nil, "window"), "OUTLINE", "window text under All text")
    inst.NS.Schema.Set("skin.outline", "hud")
    t.eq(S.FontFlags(S.FROM_SKIN), "OUTLINE", "the HUD under HUD only")
    t.eq(S.FontFlags(S.FROM_SKIN, "window"), "", "window text under HUD only")
    t.eq(S.FontFlags("MONOCHROME", "window"), "MONOCHROME", "a picked flag wins under HUD only")
    inst.NS.Schema.Set("skin.outline", "off")
    t.eq(S.FontFlags(nil), "", "the HUD under Off")
    t.eq(S.FontFlags(nil, "window"), "", "window text under Off")
    t.eq(S.HudFontSize(18), 18, "a stored size above 0 as is")
    t.eq(S.HudFontSize(0), 12, "0 counts as none")
    t.eq(S.HudFontSize(-3), 12, "a negative size counts as none")
    t.eq(S.HudFontSize("x"), 12, "a non-number counts as none")
    t.eq(S.HudFontSize(nil), 12, "nothing stored")
end)

test("Skin seam: the seam publishes the same NS members on both paths", function()
    local inst = live()
    for _, name in ipairs({
        "Skin", "SKIN_TOKENS", "SKIN_FALLBACK", "SkinColor", "SkinEscape", "PanelEscape", "SKIN_SOURCE_OPTIONS",
        "SKIN_OPTIONS", "SkinChoice", "WriteSkinChoice", "SkinOverride", "ApplySkinChoice",
        "ApplySkinIgnore", "ApplySkinOverride", "SkinOutline", "ApplySkinOutline", "SKIN_OUTLINE_OPTIONS",
        "SkinPaintAceTree", "RunSkinVerb",
    }) do
        t.truthy(inst.NS[name] ~= nil, "live: NS." .. name)
        t.eq(type(bare.NS[name]), type(inst.NS[name]), "degraded: NS." .. name)
    end
    t.eq(bare.NS.SkinChoice(), "ka0s", "the degraded read answers Ka0s Default")
    t.falsy((bare.NS.ApplySkinChoice()), "nothing to apply without the library")
end)

test("Skin seam: each host-copy skin token is the live library's Ka0s Default value", function()
    -- The degraded facade answers Ka0s Default from NS.SKIN_FALLBACK. A copy is the thing that
    -- drifts, so every entry is held to the library's value for THIS owner (its owner tokens
    -- resolve only for a registered owner).
    local inst, Skin = live()
    onKa0s(Skin)
    local n = 0
    for name, c in pairs(bare.NS.SKIN_FALLBACK) do
        n = n + 1
        local want = inst.NS.Skin.Token(name)
        t.truthy(type(want) == "table", name .. " is not a Ka0s Default color token for this owner")
        for i = 1, 4 do
            local a, b = c[i] or 1, want[i] or 1
            t.truthy(math.abs(a - b) < 1e-6, ("%s[%d]: host copy %s, library %s"):format(name, i, a, b))
        end
    end
    t.truthy(n > 0, "the host copy is empty, so this case asserts nothing")
end)
