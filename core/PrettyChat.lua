local addonName, NS = ...

-- core/PrettyChat.lua — the core AceAddon object + lifecycle. The override engine (snapshot / ApplyStrings / Test)
-- lives in modules/Override.lua; the /pc dispatcher in settings/Slash.lua. This file owns
-- registration, OnInitialize/OnEnable, the shared chat printer, and the combat-gated
-- panel open. Methods defined in the other files hang off this same PrettyChat object.

-- Pass the NS table as the AceAddon object (architecture-§2) so the addon
-- object and the bootstrap namespace are one table. AceConsole's :Print embed
-- therefore lands on NS and clobbers the cyan printer — which is why
-- core/CoreSetup.lua, the file that builds that printer from LibKa0s-Core-1.0,
-- is the very next entry in the TOC and reclaims the name (anti-pattern #36).
-- Keep that order: NewAddon here, the reclaim immediately after.
local PrettyChat = LibStub("AceAddon-3.0"):NewAddon(NS, addonName, "AceConsole-3.0")

function PrettyChat:OnInitialize()
    -- Start from the profile defaults (defaults/Profile.lua) and merge
    -- Database's `global` defaults (schemaVersion) so AceDB provisions both
    -- the profile and global namespaces.
    --
    -- A FRESH TABLE, not an alias onto NS.ProfileDefaults. `local defaults =
    -- NS.ProfileDefaults` followed by a write is the same table under two names,
    -- and the published one then means "the profile defaults" before this line
    -- and "the profile defaults plus whatever Database wanted merged" after it.
    -- Nothing else reads NS.ProfileDefaults today, which is precisely why the
    -- divergence would sit there until the first reader arrived. The copy is
    -- shallow on purpose: AceDB is handed the same `profile` sub-table either
    -- way, so what is being protected here is the published table's KEY SET.
    -- `global` is NS.GlobalDefaults (defaults/Profile.lua, the one declaration
    -- site savedvariables-§2 names); defaults/ loads after core/, which is why it
    -- is assembled here at OnInitialize rather than at file scope.
    local defaults = {}
    for k, v in pairs(NS.ProfileDefaults) do defaults[k] = v end
    defaults.global = NS.GlobalDefaults

    self.db = LibStub("AceDB-3.0"):New("PrettyChatDB", defaults, true)

    if NS.Database and NS.Database.RunMigrations then
        NS.Database.RunMigrations(self.db)
    end

    -- The skin the active profile names (core/SkinSetup.lua), right after the store exists and
    -- before any settings page or the debug console is built, so the first paint is already the
    -- profile's skin. RegisterOwner ran at file load with Ka0s Default.
    NS.ApplySkinChoice()

    -- The fade (LibKa0s#98): the library's windows this addon shows (the debug console, its copy
    -- window) read the General > Window tab's settings through this owner. A function, so it is
    -- read at every show and hide and a profile switch or reset needs nothing else. Right after the
    -- store exists, before anything can show a window. No library, nothing to fade.
    local W = LibStub("LibKa0s-Widgets-1.0", true)
    if W and W.RegisterFade then
        W.RegisterFade(addonName, function() return self.db.profile.window end)
    end

    -- PROFILE CALLBACKS, and this addon had none.
    --
    -- Every override this addon applies is READ from db.profile and WRITTEN onto a
    -- Blizzard global. Switching, copying or resetting a profile replaces every
    -- stored value at once, and nothing here reacted: the chat strings on screen
    -- stayed the OUTGOING profile's until something else happened to call
    -- ApplyStrings, and an open settings panel kept showing values that were no
    -- longer stored. It went unnoticed because nothing in this addon switched
    -- profiles -- until options-ui-§12 made the GLOBAL RESET a profile reset,
    -- which fires the same event and needs the same reaction.
    --
    -- The load pass runs first. It is NOT what lifts an incoming profile's shape:
    -- the OnInitialize run above already lifted EVERY stored profile (a profile step
    -- walks db.sv.profiles, core/Database.lua), so a switched-to or copied profile is
    -- already current, and one created since is built from the current defaults.
    -- Here the migration walk is an idempotent no-op (the stamp is at target); what
    -- does work is the orphan repair, Database.PruneOrphans, on the incoming profile.
    --
    -- ONE BODY, THREE LINES. The work is identical for all three events (the
    -- shared reloadProfile below); only the one debug line differs, worded by the
    -- event (debug-logging-§10). Each handler is a method so a suite can drive it
    -- with AceDB's real callback arguments. A deletion changes nothing this addon
    -- applied, so its handler writes its line and reloads nothing.
    if self.db.RegisterCallback then
        self.db.RegisterCallback(self, "OnProfileChanged", function(...) self:OnProfileChanged(...) end)
        self.db.RegisterCallback(self, "OnProfileCopied",  function(...) self:OnProfileCopied(...) end)
        self.db.RegisterCallback(self, "OnProfileReset",   function(...) self:OnProfileReset(...) end)
        self.db.RegisterCallback(self, "OnProfileDeleted", function(...) self:OnProfileDeleted(...) end)
    end

    self:RegisterChatCommand("pc", "OnSlashCommand")
    self:RegisterChatCommand("prettychat", "OnSlashCommand")
end

-- The reaction every profile event shares: bring the incoming profile forward,
-- re-arm the combat watcher, re-apply every string and redraw the panel. Returns
-- ApplyStrings' (applied, restored) counts.
local function reloadProfile(self)
    if NS.Database and NS.Database.RunMigrations then
        NS.Database.RunMigrations(self.db)
    end
    -- FIRST, the first-run skin picker down, quietly (core/SkinSetup.lua): a showing belongs to the
    -- profile it opened on, and taking it down puts back a pending preview (the stored skin,
    -- through the library's revert), so it lands before the re-apply below and the new profile's
    -- whole choice is the last skin written. A new or reset profile shows it again, fresh, below.
    if NS.HideSkinPicker then NS.HideSkinPicker() end
    -- The incoming profile's skin, with its Scope and overrides (skinning-§2: a profile switch,
    -- copy or reset re-applies the choice). Skin:SetChoice repaints this owner's recorded frames
    -- and the library re-renders a shown settings page a frame later; it is idempotent, so a
    -- profile with the same skin repaints nothing. Before the latch: the skin is setup, not a
    -- feature, and a stood-down addon still wears it.
    NS.ApplySkinChoice()
    -- THE LATCH FIRST, because a profile switch can flip the enable path with no
    -- verb and no checkbox touched, and slash-commands-§7 makes re-evaluating it on
    -- these three callbacks a MUST — a player switching to a profile where the addon
    -- is enabled expects it to come up. `Set` takes or releases the `disabled` hold
    -- from the INCOMING profile's stored value; `Reevaluate` then fires an arm only
    -- if the new profile actually disagrees with the old one, and nothing at all if
    -- it does not. Neither is a bare stand-up: a `perf` hold taken for this session
    -- survives the switch and keeps the addon down, which is the trap the latch
    -- exists for.
    NS.Lifecycle:Set(NS.HOLD_DISABLED, not self:IsAddonEnabled())
    NS.Lifecycle:Reevaluate()
    -- The first-run skin picker (core/SkinSetup.lua): a new or reset profile starts from the
    -- defaults, `skin.pickerSeen` false, so it shows; one that has seen it stays down. After the
    -- latch, so a profile with the addon switched off shows nothing.
    if NS.MaybeShowSkinPicker then NS.MaybeShowSkinPicker() end
    -- Then the rest of the incoming profile, which the latch knows nothing about:
    -- the visibility mode the combat watcher has to be armed for, and every
    -- per-string format. Reapply is idempotent and is the same body both latch arms
    -- run, so on an edge this is a second pass over settings that already agree
    -- rather than a second mechanism that might not.
    local applied, restored = self.Reapply()
    -- Reapply's NotifyPanelChange puts every schema-drawn widget back to the incoming
    -- profile's values. The Profiles page is not schema-drawn: AceConfigDialog re-reads the
    -- active profile only when it is fed again, so it is told separately, and it redraws
    -- a frame later if it is on screen or on its next show if not (settings/Profiles.lua).
    if NS.Config and NS.Config.RefreshProfilesPage then NS.Config.RefreshProfilesPage() end
    return applied, restored
end

local function activeProfile(self)
    local db = self.db
    return db and db.GetCurrentProfile and db:GetCurrentProfile() or "?"
end

-- A switch rewrites no rows, so it keeps its [Profile] trace, naming the profile now
-- active, and the apply counts (debug-logging-§10). A reload that raises writes the
-- line marked, as the copy and the reset below do.
function PrettyChat:OnProfileChanged()
    local applied, restored
    NS.Util.RunAct(function() applied, restored = reloadProfile(self) end, function()
        NS.Debug("Profile", "switched to '%s'%s", activeProfile(self), NS.Util.STOPPED)
    end)
    NS.Debug("Profile", "switched to '%s' \226\134\146 applied %d restored %d",
             activeProfile(self), applied, restored)
    self.ForgetApply()
end

-- AceDB fires OnProfileDeleted(event, db, profileKey) for a profile that is not the
-- active one: data the player deleted (debug-logging-§8), and nothing to re-apply.
function PrettyChat.OnProfileDeleted(_, _, _, name)
    NS.Debug("Set", "deleted profile '%s'", name)
end

-- AceDB fires OnProfileCopied(event, db, sourceProfileKey); the copy lands in the
-- active profile. One [Set] line, and nothing else logs the copy; TraceApply adds
-- what chat shows now when that changed. A reload that raises still writes the [Set]
-- line, ending in Util.STOPPED, and the error goes on up.
function PrettyChat:OnProfileCopied(_, _, source)
    local function line(suffix)
        NS.Debug("Set", "copied profile '%s' \226\134\146 '%s'%s",
                 source, activeProfile(self), suffix)
    end
    local applied, restored
    NS.Util.RunAct(function() applied, restored = reloadProfile(self) end,
                   function() line(NS.Util.STOPPED) end)
    line("")
    self.TraceApply(applied, restored)
end

--- N for the profile-reset line: the rows the wipe ACTUALLY rewrote.
---
--- MEASURED, NOT PREDICTED, and the difference is the point. The parked count is
--- taken before the wipe, because nothing can count a change after it has
--- happened — but it counts every stored row that differed from its default, and
--- a PROFILE reset does not reach every stored row. `global.minimap.shown` is
--- stored (as db.global.minimap.hide) outside the profile deliberately
--- (launcher-§3): a player's minimap-button choice is a per-installation display preference, in the same
--- class as the angle they dragged the button to, and it survives this reset. A
--- line claiming the reset rewrote that row is the ledger saying the opposite of
--- what the store says, and it read `(2 rows)` for a one-row reset whenever the
--- button was hidden.
---
--- So the answer is the parked count less what still differs once the wipe has
--- landed. That needs no list of which rows are out of reach and stays right when
--- the next one is added — and it is the formula modules/Override.lua's ResetAll
--- already uses on the path where this handler never ran, so the two spellings of
--- one number become one.
local function rowsRewritten(pending)
    local ok, left = pcall(NS.Schema.CountChangedRows)
    if not ok then return pending.rows end
    return math.max(0, pending.rows - left)
end

-- A profile reset's one line, written here whether the reload finishes or raises
-- (then ending in Util.STOPPED). PrettyChat:ResetAll parks `pendingReset` before it
-- starts: the count of rows the wipe changes, which by now has happened, and a
-- `logged` flag this sets so ResetAll never writes a second line. A reset AceDB
-- starts on its own has no count, and the line omits it rather than guess
-- (debug-logging-§10: where cheap); a reset with logging off parked none, and its
-- line goes nowhere.
function PrettyChat:OnProfileReset()
    local pending = self.pendingReset
    local function line(suffix)
        if pending then pending.logged = true end
        if pending and pending.rows then
            NS.Debug("Set", "reset profile '%s' to defaults (%d rows)%s",
                     activeProfile(self), rowsRewritten(pending), suffix)
        else
            NS.Debug("Set", "reset profile '%s' to defaults%s", activeProfile(self), suffix)
        end
    end
    local applied, restored
    NS.Util.RunAct(function() applied, restored = reloadProfile(self) end,
                   function() line(NS.Util.STOPPED) end)
    line("")
    self.TraceApply(applied, restored)
end

--- Take this client's pristine value for every registered global.
---
--- Its own method rather than four lines inside OnEnable because the snapshot is
--- what modules/Override.lua's restore arm consults, and a restore is only ever
--- as good as what was recorded here.
---
--- TWO TABLES, AND THE SECOND ONE IS THE POINT (PC-R-07). `originalStrings` holds
--- the values; `snapshotKeys` holds the fact that the pass looked. They cannot be
--- one table, because the pristine value of a global THIS client does not define
--- is nil, and nil is also what an absent entry looks like. The restore arm used
--- to read the value's truthiness and so could not tell "the client never had
--- this string" from "we never recorded it" -- and answered the first with the
--- behavior owed to the second, leaving the override in place until a /reload.
--- Blizzard retires and renames GLOBALNAMEs every expansion, so that is the
--- ordinary case on any client older or newer than the defaults were written for.
function PrettyChat:SnapshotOriginals()
    self.originalStrings = {}
    self.snapshotKeys    = {}
    for _, catData in pairs(NS.Defaults) do
        for globalName in pairs(catData.strings) do
            self.originalStrings[globalName] = _G[globalName]
            self.snapshotKeys[globalName]    = true
        end
    end
end

-- THE FIRST-RUN SKIN PICKER WAITS FOR IDLE (performance-§13, *Never stacked on the login,
-- world-entry or regen frame*; PC-117). OnEnable runs in PLAYER_LOGIN's frame, which every addon's
-- setup already fills, and the picker builds its window and, for its preview, the debug console, with
-- no player action asking for either. LibKa0s-Stepper-1.0's idle queue runs the ask IDLE_DELAY (5)
-- seconds after PLAYER_ENTERING_WORLD, out of combat, once a session. The job re-reads the profile
-- and the latch then, so an addon that is off by then shows nothing and writes nothing. The queue's frame and timer are
-- the library's, shared by every Ka0s addon, so they are not this addon's to stand down. A profile
-- event and `/pc skin` are the player's own act and show the picker at once. Without the library
-- the picker is asked for in this frame, as before.
NS.FIRST_RUN_IDLE_KEY = "PrettyChat.firstRunPicker"

-- The login's ask, on either route. A stood-down addon does not ask at all (slash-commands-§7, PC-120):
-- the library's stood-down ask records a notice another addon claimed, a SavedVariables write from a
-- login. Not in NS.MaybeShowSkinNotice, whose other caller is a profile event, the player's own act.
local function askFirstRunPicker(fromIdle)
    if PrettyChat.IsStoodDown() then return end
    NS.MaybeShowSkinPicker(fromIdle)
end

local function queueFirstRunPicker()
    if not NS.MaybeShowSkinPicker then return end
    local Stepper = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
    if not (Stepper and type(Stepper.WhenIdle) == "function") then
        askFirstRunPicker()
        return
    end
    Stepper.WhenIdle(NS.FIRST_RUN_IDLE_KEY, function() askFirstRunPicker(true) end)
end

function PrettyChat:OnEnable()
    -- LibSharedMedia is not vendored here, so an addon that embeds it may have loaded after
    -- core/MediaSetup.lua's file-load call. First, so the first-run picker below sees the faces.
    NS.RegisterMedia()

    self:SnapshotOriginals()

    -- THE LATCH, ARMED FROM THE STORED PATH (slash-commands-§7). `disabled` is the
    -- persisted hold — surviving a /reload is the entire point of the setting — so
    -- it is re-taken here, at load, from `General.enabled`. This is not a special
    -- case: it is the same `Set` call the checkbox and `/pc enable` make.
    --
    -- Then the bring-up, and the guard on it is load-bearing. Taking the hold
    -- already fired `standDown` (empty -> non-empty is an edge); an empty hold set
    -- is NOT an edge, so nothing ran, and something has to arm the combat watcher
    -- and write the overrides for the enabled install. Calling the arm directly is
    -- safe here and nowhere else, because `IsDown()` has just answered false — the
    -- thing §7 forbids is a stand-up that IGNORES a hold somebody else is holding.
    NS.Lifecycle:Set(NS.HOLD_DISABLED, not self:IsAddonEnabled())
    if not NS.Lifecycle:IsDown() then
        -- A stored General visibility of `inCombat` / `outOfCombat` arms the combat
        -- watcher for this session; `always` and `never` arm nothing at all, so the
        -- default install still registers no combat event (modules/Override.lua).
        self.StandUp()
    end

    -- Settings.RegisterCanvasLayoutCategory is allowed in OnEnable for a
    -- non-LoD addon (OnEnable fires after the Settings API is live and
    -- after PLAYER_LOGIN). Folding panel registration into the AceAddon
    -- lifecycle removes Panel.lua's parallel PLAYER_LOGIN bootstrap.
    if NS.Config and NS.Config.RegisterPanels then
        NS.Config.RegisterPanels()
    end

    -- The launcher (launcher-§1). REGISTERED HERE rather than in
    -- core/LauncherSetup.lua, where the object is built, because Register
    -- resolves the broker libraries and the `minimap` table at CALL time and
    -- db.global.minimap does not exist until AceDB has run in OnInitialize
    -- above. Idempotent, so this cannot build a second button over the first.
    --
    -- Guarded on NS.Launcher rather than answered by a stub: nothing else in
    -- this addon calls into the launcher except settings/Schema.lua's minimap
    -- row, which guards the same way (see core/LauncherSetup.lua's header).
    --
    -- Deliberately OUTSIDE IsAddonEnabled: the button and the dispatcher are
    -- SETUP, not features. A disabled addon that drew no button would leave the
    -- player the settings panel they were trying not to open as the only way
    -- back (slash-commands-§2's one-way-switch rule, and the same reason
    -- OnInitialize registers /pc unconditionally).
    if NS.Launcher then NS.Launcher:Register() end

    -- The first-run skin picker (owner ruling O3, core/SkinSetup.lua), on a profile that has not
    -- closed it: queued for the idle moment above, never built in this frame. A login in combat
    -- shows it once the fight is over.
    queueFirstRunPicker()
    -- No boot-summary debug line here: the session-only debug flag is off at load, so it
    -- would never render. The self-identifying [Init] summary rides the DebugLog:SetEnabled
    -- seam instead (debug-logging-§5/§8).
end

-- The panel-open is LibKa0s-Options-1.0's, and this is a one-line delegate rather
-- than a second implementation beside it — options-ui-§2 is explicit that the
-- combat gate lives INSIDE the panel-open function so every caller is gated, and
-- that a host MUST NOT wire a second, un-gated open path around it. The library's
-- version refuses under lockdown with the same gray notice this addon printed
-- (byte for byte — Color.gray IS |cffaaaaaa), logs through the descriptor's debug
-- hook, and does the same private-API category-tree expansion inside a pcall.
--
-- Two host diagnostics were dropped with the old body, both deliberately and both
-- recorded in this repo's GitHub issues (LIBKA0S-04, issue #9): the "could not
-- open settings panel" line on a false return from Settings.OpenToCategory, and
-- the one-time "could not auto-expand the sub-tree" notice. The library reports
-- neither, and inventing a second open path to keep them is the thing
-- options-ui-§2 forbids.
function PrettyChat:OpenConfig()
    NS.Helpers.OpenOptionsPanel()
end
