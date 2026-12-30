local addonName, NS = ...

-- settings/OptionsSetup.lua — wires the addon into LibKa0s-Options-1.0.
--
-- What moved: the canvas factory and its header, the breadcrumb, the lazily-built
-- Defaults button, the always-shown-scrollbar patch, the AceGUI ScrollFrame, the
-- tooltip helper, the spacer helper, the page registry, the panel-open with its
-- combat gate, and the refresh fan-out. All of that was ~233 lines of
-- settings/Panel.lua and is now shared.
--
-- What stayed the host's, and why, is recorded per item below the descriptor.
--
-- TOC slot: after settings/Schema.lua, whose Get/Set/RowsByCategory the descriptor
-- reads, and before settings/Panel.lua, which takes this instance as a file-scope
-- upvalue and registers its pages at file load (options-ui-§1).

local lib = LibStub and LibStub("LibKa0s-Options-1.0", true)

if not lib then
    -- The ONE documented exception to the member-answering stub every other Ka0s
    -- setup file uses (options-ui-§1). The rule there is about WHEN the missing
    -- code is reached: a page file that calls a helper inside a schema-row literal
    -- at FILE LOAD raises with the member nil, its rows never register, and a third
    -- of the schema silently disappears — taking `list`, `get`, `set` and `reset`
    -- with it.
    --
    -- PrettyChat's measured load-time set is exactly ONE member: MasterControls.
    -- settings/Schema.lua builds the rest of the schema from defaults/Defaults.lua
    -- and touches nothing here, and settings/Panel.lua reaches this table only
    -- inside page builders, which run at CreateOptionsPanel time — but the General
    -- page's Master controls block is COMPOSED, and the composer is reached at the
    -- bottom of this file. tests/test_libka0s.lua pins the set by loading with the
    -- library absent and comparing the row count against a full load: those two
    -- numbers agreeing is the whole thing standing between this stub and a silent
    -- half-load, and the reason the set is measured rather than reasoned about.
    --
    -- So everything here is a no-op or one honest line, and NOTHING copies a widget
    -- maker, the flow engine, the header or a layout constant (anti-pattern #47).
    local missing = NS.LIBKA0S_MISSING .. ", so the settings panel is unavailable."

    -- ONE announce per ENTRY POINT, not one for the whole seam. CreateOptionsPanel
    -- is called automatically from PrettyChat:OnEnable, so a single shared token is
    -- always spent at login — and `/pc config`, the one path a user actually asks
    -- for, would then be a silent no-op for the rest of the session. That is worse
    -- than saying it twice: slash-commands-§1 requires every lost verb to NAME the
    -- missing library rather than go quiet.
    --
    -- The load-time notice still fires once; the user-initiated verb answers the
    -- first time it is used, and once only thereafter.
    local function announcer()
        local said = false
        return function()
            if said then return end
            said = true
            if NS.Print then NS.Print(missing) end
        end
    end
    local sayAtLoad, sayOnConfig = announcer(), announcer()

    NS.Helpers = {
        CreatePanel          = function() return { refreshers = {} } end,
        EnsureDefaultsButton = function() end,
        EnsureScroll         = function() return nil end,
        ClearScroll          = function() end,
        AddSpacer            = function() end,
        Section              = function() end,
        AttachTooltip        = function() end,
        InlineButtonPair     = function() end,
        RenderField          = function() end,
        SessionCheckbox      = function() end,
        RenderRows           = function() end,
        RenderSchema         = function() end,
        RenderGrid           = function() end,
        TextRow              = function() end,
        -- A label's font (LibKa0s v1.85.0, OptionsWidgets minor 43), owed by every Options stub.
        LabelFont            = function() end,
        SetRenderer          = function() end,
        -- The landing page's whole body. It is a no-op rather than a lookalike for
        -- the reason every other renderer here is: the alternative is a second copy
        -- of the logo/notes/sections layout in the host, which is what the live path
        -- stopped carrying (anti-pattern #47, options-ui-§1). Nothing is lost on this
        -- arm — CreateOptionsPanel is a no-op too, so there is no main page to draw a
        -- body into, and the announcer above has already said why.
        BuildLandingPage     = function() end,
        -- Options minor 13/14 — the tabbed page and the page banner. TabStrip is
        -- reached for real on the live path now (settings/Panel.lua's Categories
        -- page draws its strip with it), and it is reached AFTER the EnsureScroll
        -- guard, so the degraded page returns before any of these are called.
        -- Declared anyway, and as no-ops rather than as lookalikes: a stub that
        -- placed tabs would be a second layout engine, which options-ui-§1 and
        -- anti-pattern #47 both forbid.
        SetChromeHeight      = function() end,
        TabStrip             = function() return nil end,
        PageBanner           = function() return nil end,
        RenderTabbedSchema   = function() return {} end,
        -- OptionsTabbed 4 (LibKa0s v1.137.0, kept tabs). With no library there is no kept
        -- body: ViewSwitch only runs the host's change of view, as the live one does around
        -- it, and ForgetTabs has nothing to let go.
        ViewSwitch           = function(ctx, fn) if type(fn) == "function" then fn(ctx) end end,
        ForgetTabs           = function(_ctx) end,
        -- OptionsTabbed 5 (LibKa0s v1.138.0): with no kept body there is nothing to probe.
        KeepProbe            = function(_ctx, _fn) end,
        -- OptionsTabbed 6 (LibKa0s v1.139.0): no body is recorded, so KeepOwn records
        -- nothing (the live one answers false outside a recorded draw), and KeepDefer's
        -- part just runs the fill, as the live one does with no body.
        KeepOwn              = function(_ctx, _hooks) return false end,
        KeepDefer            = function(_ctx)
            return function(fn) if type(fn) == "function" then fn() end return true end, function() end, false
        end,
        -- OptionsCompose 15 (LibKa0s v1.84.0): this addon is frameless and composes no
        -- Position block, so the stub answers no rows and no hook.
        PositionBlock        = function() return {}, nil end,
        -- OptionsWidgets 13 — the page-header block and the SECONDARY strip the
        -- Categories page draws one of per string. Both sit after the same
        -- EnsureScroll guard, so the degraded page returns before either is
        -- reached; declared as no-ops rather than lookalikes, for the reason
        -- above. __releaseSubTabs is the ledger drain ClearScroll calls, and
        -- ClearScroll is a no-op here, so this is too.
        PageHeader           = function() return nil end,
        SubTabStrip          = function() return nil end,
        __releaseSubTabs     = function() end,
        -- The library's own pure arithmetic, published for a host that lays out a
        -- strip of its own. This addon lays out none — it hands TabStrip a tab list
        -- and the library does the placing — so these answer the shape their live
        -- counterparts answer and nothing more. Zero is the honest degraded band:
        -- with no AceGUI there is no chrome to reserve.
        __scrollTopInset     = function() return 0 end,
        __bannerBand         = function() return 0 end,
        __tabBand            = function() return 0 end,
        __layoutTabs         = function() return {} end,
        __tabPlacement       = function() return {}, 0 end,
        -- The strip's measured row pitch and the seam that forgets it. Zero is
        -- the honest degraded answer for the same reason __tabBand's is: with no
        -- AceGUI there is no tab art to measure.
        __tabArtHeight       = function() return 0 end,
        __resetTabArtHeight  = function() end,
        -- OptionsWidgets 16 — the choice grid and the id-entry widgets, with the
        -- resolver and candidate helpers behind them. Nothing in this addon calls
        -- any of them (`grep -rn "ChoiceGrid\|IdInput\|IdList\|ResolveId" core
        -- settings modules` finds only this stub), so they are all render time
        -- and inert here: no widget drawn, no id resolved. A stub resolver would be
        -- a second copy of the library's lookup order (anti-pattern #47), and an
        -- empty hint table is the honest degraded answer, because the live one is
        -- the library's own English.
        ChoiceGrid           = function() return nil end,
        IdInput              = function() return nil end,
        IdList               = function() return nil end,
        ResolveId            = function() return nil end,
        UnnamedCandidates    = function() return nil end,
        ID_NAME_HINT         = {},
        -- SelectTab, new at LibKa0s v1.36.0: reached only from a tab click on an
        -- already-rendered page. This addon does not adopt tab-scoped refresh, so
        -- the same inert no-op applies.
        SelectTab            = function() end,
        -- NavRail, new at LibKa0s v1.61.0 (OptionsNav minor 1): drawn only by a page
        -- render, and no page here draws a rail, so the same inert no-op applies.
        NavRail              = function() end,
        -- SideTabs, new at LibKa0s v1.100.0 (OptionsNav minor 7): the one-tab side strip,
        -- drawn only by a page render, and no page here draws one, so the same inert
        -- no-op applies.
        SideTabs             = function() end,
        -- Drawer, new at LibKa0s v1.73.0 (Options minor 29 attaches OptionsDrawer minor 1):
        -- drawn only by a page render, and no page here draws a drawer, so the same inert
        -- no-op applies.
        Drawer               = function() end,
        -- KeybindingsTab and KeybindRows, new at LibKa0s v1.77.0 (OptionsKeybinds
        -- minor 2), and StrataTooltip (OptionsCompose minor 8): this addon has no key
        -- binding and no strata row, so nothing here calls any of them, and the same
        -- inert no-op applies. KEYBINDS_UNCHANGED is the library's English and is not
        -- copied here (tests/test_surface_parity.lua lists it as live-only).
        KeybindingsTab       = function() return nil end,
        KeybindRows          = function() return nil end,
        StrataTooltip        = function() return nil end,
        -- ResetAllTooltip, new at LibKa0s v1.77.0 after the tag moved (OptionsCompose
        -- minor 11): the tooltip a General-page header Defaults carries, read only by a
        -- page render. No page here draws that header yet, so the same inert no-op
        -- applies.
        ResetAllTooltip      = function() return nil end,
        -- The Skin tab (LibKa0s v1.78.0, OptionsAppearance minor 1; labeled "Skin" since
        -- minor 3, the key stays "Appearance"). Without the library there is no skin to
        -- pick: the tab entry renders nothing and AppearanceRows draws nothing.
        AppearanceTab        = function()
            return { key = "Appearance", label = "Skin", render = function() end }
        end,
        AppearanceRows       = function() return nil end,
        -- The Window tab's fade rows (LibKa0s v1.134.0, OptionsAppearance minor 9). Without the
        -- library there is no window to fade, and no row is drawn: an empty list.
        FadeRows             = function() return {} end,
        -- The first-run skin picker (LibKa0s v1.79.0, OptionsSkinPicker minor 1).
        -- SkinPicker draws nothing and answers nil (never the live one's second value,
        -- "queued": there is no queue); HideSkinPicker is a no-op.
        SkinPicker           = function() return nil end,
        HideSkinPicker       = function() end,
        -- The reserved `skin` verb (LibKa0s v1.82.0, OptionsSkinPicker minor 3): no
        -- picker on this path, so SkinVerb opens nothing and answers nil, "absent".
        SkinVerb             = function() return nil, "absent" end,
        SkinNotice = function() return nil, "unavailable" end,
        -- The save box (LibKa0s v1.151.0, OptionsSaveBox minor 1). Each answers what the live
        -- member answers with nothing to act on: no box made, no state, no unsaved text to drop.
        SaveBox              = function() return nil end,
        SaveBoxState         = function() return nil end,
        DropSaveDrafts       = function(_rows) end,
        -- ── the ONE stub member that is reached at LOAD ──────────────────
        --
        -- options-ui-§1's degradation rule is LOAD-COMPLETING, and the measured
        -- set above is no longer empty: settings/Schema.lua composes the General
        -- page's Master controls block through this member, at the moment this
        -- file finishes. A no-op here would delete `General.enabled` and
        -- `General.visibility` from a degraded install's schema — and with them
        -- `/pc set General.enabled false`, which is this addon's off switch and
        -- has nothing to do with whether a panel can be drawn.
        --
        -- It emits the LEAVES and the stored shape (path, type, and the DEFAULTS
        -- THE CALLER HANDED IN) and nothing the library presents with: no label,
        -- no tooltip, no visibility value table, no order / group / startsLine.
        -- Those are OptionsCompose.lua's own copy and a stub copy of them is
        -- exactly the nine-way drift it was extracted to end (anti-pattern #47).
        -- Nothing on this path could render them anyway — there is no panel, and
        -- the settings CLI is equally absent — so these rows exist to be read and
        -- written, not shown. The closing button hook is a no-op for the same
        -- reason InlineButtonPair above is.
        MasterControls       = function(spec)
            spec = spec or {}
            local keys, defaults, omit = spec.keys or {}, spec.defaults or {}, spec.omit or {}
            local out = {}
            local function leaf(name, rowType)
                if omit[name] then return end
                out[#out + 1] = {
                    path    = (spec.prefix or "") .. (keys[name] or name),
                    type    = rowType,
                    default = defaults[name],
                }
            end
            leaf("enabled", "bool")
            leaf("visibility", "string")
            if not spec.frameless then
                leaf("scale", "number")
                leaf("alpha", "number")
                leaf("locked", "bool")
            end
            out[#out + 1] = {
                path        = spec.debugConsolePath or "state.debugConsole",
                type        = "bool",
                sessionOnly = true,
                default     = defaults.debugConsole,
            }
            -- The minimap row (OptionsCompose minor 7). Emitted here for the same
            -- reason `enabled` and `visibility` are: it is a SETTING, and a
            -- degraded install still stores, reads and writes it. Dropping it would
            -- delete `global.minimap.shown` from the schema and with it the only
            -- surface left for showing the button again once LibKa0s returns.
            --
            -- STORED, so no `sessionOnly` -- and the leaf carries the composer's
            -- own `true`, which is the row's SHOWN sense, not LibDBIcon's `hide`.
            -- Opt-in on the path exactly as the live composer is, so an addon that
            -- has not adopted the launcher emits nothing here either.
            if spec.minimapPath then
                out[#out + 1] = {
                    path    = spec.minimapPath,
                    type    = "bool",
                    default = true,
                }
            end
            return out, function() end
        end,
        RegisterOptionsPage  = function() end,
        RefreshAllPanels     = function() end,
        -- Options minor 8. Two parameters it never reads, so the degraded shape matches
        -- the live one rather than a zero-arity lookalike (PC-R-08).
        RefreshPanel         = function(_ctx, _structural) end,
        RefreshScalars       = function() end,
        LSMValues            = function() return function() return {} end end,
        __pages              = function() return {} end,
        __panels             = function() return {} end,
        __panelFor           = function() return nil end,
        CreateOptionsPanel   = function() sayAtLoad() end,
        OpenOptionsPanel     = function() sayOnConfig() end,
        -- Kept REAL even though it is call-time (options-ui-§1 SHOULD): a user whose
        -- panel will not open is exactly the user who needs "reset everything", and
        -- the schema loaded fine, so the reset still works with no panel at all.
        RestoreAllDefaults   = function()
            local addon = LibStub and LibStub("AceAddon-3.0", true)
            addon = addon and addon:GetAddon("PrettyChat", true)
            if addon and addon.ResetAll then addon:ResetAll() end
        end,
        -- No ROW_VSPACER / SECTION_HEADING_H / BUTTON_PAIR_REL here. options-ui-§1
        -- forbids carrying the library's layout constants into the stub and
        -- options-ui-§8 forbids a host copy of them anywhere, precisely because a
        -- host copy is the copy that goes stale.
        --
        -- What keeps the nil from reaching anything is ONE guard, not a no-op maker:
        -- every page body in settings/Panel.lua opens with `local scroll =
        -- H.EnsureScroll(ctx)` followed by `if not scroll then return end`, and the
        -- stub's EnsureScroll returns nil. Both consumers sit AFTER that return —
        -- `H.AddSpacer(scroll, H.ROW_VSPACER * 2)` in buildCategoryBody, which would
        -- raise on `nil * 2` rather than no-op, and `heading:SetHeight(
        -- H.SECTION_HEADING_H)` on the landing page. So a body that ever draws
        -- before its EnsureScroll guard raises on this path; keep the guard first,
        -- and keep the constants out of the stub. H.TabStrip, H.SubTabStrip,
        -- H.RenderTabbedSchema and H.MASTER_GROUP all sit after the same guard,
        -- which is why the strips need no second one.
    }

    -- The composed Master controls rows, spliced into the schema at the head of
    -- the General page — on THIS path too, through the stub above, because those
    -- rows are SETTINGS rather than widgets and a degraded install still stores,
    -- reads and writes them. See Schema.InstallMasterControls.
    NS.Schema.InstallMasterControls(NS.Helpers)
    return
end

-- The instance IS the namespace member (options-ui-§1), decorated in place rather
-- than copied across: settings/Panel.lua's own page code calls NS.Helpers.RenderRows
-- beside NS.Helpers.EnsureScroll, and a suite that swaps a member out to spy on it
-- must be swapping the one the library's own callers see.
NS.Helpers = lib:New({
    parentTitle = NS.BRAND_NAME,

    -- The main canvas gains a frame name, where settings/Panel.lua deliberately left
    -- every panel anonymous. That comment was right about sub-pages and wrong about
    -- this one: an anonymous main canvas is a frame /framestack cannot attribute to
    -- this addon, and two addons can collide on it. It is the only descriptor field
    -- the library validates, and it raises rather than defaulting, for exactly that
    -- reason. Sub-pages stay anonymous — settings/Panel.lua passes nil.
    mainPanelName = "PrettyChatOptionsPanel",

    -- The FOLDER name (the first vararg), not a display label: OptionsIdList builds
    -- the help-mark art path from it through Media.Icon, and falls back to the
    -- client glyph when it is missing or not a loaded addon (LibKa0s#42).
    addonName = addonName,

    print = function(line) NS.Print(line) end,
    debug = function(tag, fmt, ...) NS.Debug(tag, fmt, ...) end,

    -- The single write seam (options-ui-§1). A panel checkbox takes exactly the path
    -- `/pc set` takes: the same [Set] debug line, the same ApplyStrings re-apply, the
    -- same panel refresh. The schema runtime's members (LibKa0s-Schema-1.0), handed
    -- over AS VALUES: they are dot-called closures for exactly this, and there is no
    -- gate in front of the seam to keep a wrapper for. The PC-R-01 format check is
    -- each format row's own `validate`, which Set runs on every entry, this one and
    -- ApplyDefault's included (settings/Schema.lua).
    get          = NS.SchemaRuntime.Get,
    set          = NS.SchemaRuntime.Set,
    applyDefault = NS.SchemaRuntime.ApplyDefault,

    -- The page key IS the category name, so no translation layer is needed.
    rowsForPage = function(pageKey) return NS.Schema.RowsByCategory(pageKey) end,
    allRows     = NS.SchemaRuntime.AllRows,

    -- The landing page's body — the logo, the tagline and the command list — is the
    -- host's half by design (options-ui-§5), handed over as a hook so the library
    -- still owns WHEN it draws (first OnShow, against a container that has a width
    -- by then).
    buildMain = function(ctx)
        if NS.Config and NS.Config.BuildMain then NS.Config.BuildMain(ctx) end
    end,

    -- The global reset's veto (options-ui-§3, §12): the Profiles page and every
    -- profile-backed row. The reset every control here reaches is PrettyChat:ResetAll,
    -- a profile reset, and never this library's row walk; the veto is passed anyway so
    -- that a RestoreAllDefaults reached from anywhere cannot walk into the Profiles page
    -- or write profile rows one by one. Named once, in settings/Schema.lua.
    skipRestoreAll = NS.Schema.VetoedFromResetAll,

    -- RESET ALL SETTINGS IS A PROFILE RESET (options-ui-§12), and these two fields
    -- tell the library so. What they change today is the Master controls "Reset all
    -- settings" tooltip (Options minor 18): with both, it names the current profile,
    -- says the other profiles are not affected, and names the equivalence with
    -- Profiles -> Reset Profile, since settings/Profiles.lua ships that page. Without
    -- them the composer keeps the pre-profile wording, "Restore every setting in this
    -- addon to its default", which overstates what the reset touches. The reset the
    -- button reaches is still PrettyChat:ResetAll through the confirmation popup, and
    -- nothing on the live path calls the library's RestoreAllDefaults; `resetProfile`
    -- is the real act anyway, so the field is accurate if that is ever reached — the
    -- library then sweeps the sessionOnly rows, calls this, and refreshes the panels,
    -- and ResetAll's own OnProfileReset line stays the one [Set] line (no bulk
    -- bracket is passed, so the library adds none). Late-bound: ResetAll lives in
    -- modules/Override.lua. tests/test_profiles.lua pins the tooltip.
    resetProfile = function() NS:ResetAll() end,
    profilesPage = true,

    -- The Skin tab's Font and Texture are media pickers (the library's Ka0sMedia_* rows,
    -- options-ui-§23). This is what O.LSMValues reads and what loads every face on the panel's show,
    -- so each row draws in its own face on first open. LibSharedMedia is not vendored here: it answers
    -- nil until some other addon has loaded it, and the library takes that. Asked at call time.
    getLSM = function() return LibStub and LibStub("LibSharedMedia-3.0", true) end,

    -- Deliberately NOT passed, each for a reason worth writing down rather than
    -- leaving as an absence:
    --
    --   colorDecode / colorEncode — this addon has no color rows at all. The schema
    --     is bool, string and number only, so there is no stored color shape to declare.
    --   scheduleTimer             — no color pickers, and the Window tab's two sliders (FF-2)
    --     commit on release, never live, so nothing reaches it.
    --   afterRestoreAll — the global reset is PrettyChat:ResetAll, which wipes the
    --     profile in one pass; the library's row-by-row RestoreAllDefaults is not on
    --     the path (see settings/Panel.lua), so there is nothing to run after it.
    --   validate                  — settings/Schema.lua already runs its integrity
    --     check at file load and stashes the counts on Schema.validation, which the
    --     suite asserts. A second pass at panel-build time would report the same
    --     thing later and quieter.
    --   onAceGUI                  — settings/Panel.lua resolves AceGUI itself, at
    --     file load, and has since before the adoption.
})

-- The Master controls block (options-ui-§15). Composed HERE rather than in
-- settings/Schema.lua because the composers live on the INSTANCE and the instance
-- is this file's — which is also why this line sits after `lib:New`, and why the
-- degraded branch above carries the same call against its own stub. The rows land
-- at the head of the General page's schema; the hook that draws the group's
-- closing button comes back on Schema.masterAfterGroup, and settings/Panel.lua
-- wires it as that group's `afterGroup`.
NS.Schema.InstallMasterControls(NS.Helpers)
