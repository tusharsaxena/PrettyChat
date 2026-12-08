local _, NS = ...

-- core/Constants.lua — NS.Const: the chat colors, the [PC] prefix, the string row spacing
-- and the monospace font every other file reads instead of retyping a literal.

NS.Const = NS.Const or {}
local Const = NS.Const

-- The brand, in plain text: `Ka0s <Name>` (launcher-§1). Typed once, here, because
-- this file loads before every file that hands it to a LibKa0s descriptor (the
-- skin owner's and the launcher's `label`, the console's and the slash library's
-- `brandName`, the panel's `parentTitle`), so they cannot disagree. No escape
-- sequences, ever: a broker display prints it raw. Not the folder name (`addonName`,
-- each file's first vararg) and not the TOC's rainbow `## Title`.
NS.BRAND_NAME = "Ka0s Pretty Chat"

-- The panel layout constants that used to live here — PANEL_PADDING_X,
-- PANEL_HEADER_TOP, PANEL_HEADER_HEIGHT, PANEL_DEFAULTS_W, BUTTON_PAIR_REL,
-- SECTION_HEADING_H and ROW_VSPACER — are gone, and MUST NOT come back.
-- They are LibKa0s-Options-1.0's `LAYOUT` table now, and options-ui-§8 is
-- explicit about why: every Ka0s panel renders identically because every panel
-- reads ONE set of values, and a host copy is the copy that goes stale. Where
-- settings/Panel.lua needs one for a widget it draws itself, it reads it off the
-- instance (`NS.Helpers.ROW_VSPACER`, `NS.Helpers.SECTION_HEADING_H`).
--
-- The one below stays, because it is not the library's.

-- SECTION_TOP_SPACER and SECTION_BOTTOM_SPACER went the same way, and later: the
-- landing page's body was the host's half of the panel and drew its own heading
-- spacers, so those two were the last pair with a reason to live here. That body is
-- LibKa0s-Options-1.0's BuildLandingPage now and draws them from LAYOUT, so the
-- pair is the library's like the seven above, and MUST NOT come back either.

-- Per-string entry — vertical gap that bottoms each string entry and
-- keeps adjacent strings from butting against each other. Specific to the
-- per-string editor in the content pane of settings/Panel.lua's TreeGroup; the
-- library has no equivalent.
Const.STRING_VSPACER = 14

-- Single source for the chat-color escapes used across PrettyChat.lua
-- (slash output, [PC] prefix, Test header/footer) and settings/Panel.lua (panel
-- captions, alias label). `cyan` is the [PC] prefix color — the cyan
-- /reset pair is the addon's brand mark and must not change without a
-- visual review.
Const.Color = {
    gold   = "|cffffd700",
    gray   = "|cffaaaaaa",
    red    = "|cffff5050",
    yellow = "|cffffff00",   -- also the slash-commands-§5 schema-path/key color (ffff00)
    white  = "|cffffffff",   -- also the slash-commands-§5 value color (ffffff)
    cyan   = "|cff00ffff",
    green  = "|cff40ff40",   -- brand green (Test labels + existing UI)
    -- slash-commands-§5 mandated schema-output palette. These exact codes are a MUST —
    -- they read identically across every Ka0s addon, so MUST NOT be substituted. Note the
    -- header green (33ff99) is deliberately distinct from the brand green above (40ff40).
    listHead = "|cff33ff99",  -- `list` "Available settings" header
    azure    = "|cff3399ff",  -- `list` [category] group headers
    reset  = "|r",
}

-- Shared cyan [PC] chat tag. Single source for every module's chat
-- output — NS.Print prepends it. Cyan is the addon's brand mark.
Const.PREFIX = Const.Color.cyan .. "[PC]" .. Const.Color.reset .. " "
NS.PREFIX    = Const.PREFIX

-- Monospace font for the on-screen debug console (debug-logging-§2). The face is
-- JetBrains Mono (OFL) and it now arrives inside the LibKa0s payload this repo already
-- vendors — core/MediaSetup.lua resolves it — rather than from a second copy of the same
-- bytes under this addon's own media/fonts/. It is handed to LibKa0s-DebugLog-1.0 as the
-- console descriptor's `font` (core/DebugLogSetup.lua), which applies it to the log, the
-- line counter and the copy box.
--
-- THE FALLBACK IS A REAL CLIENT FONT, deliberately. `SetFont` accepts a path to a file that
-- is not there, fails to load it, and the text simply does not draw — so a degraded install
-- (no LibKa0s, hence no payload and no face) gets Blizzard's own STANDARD_TEXT_FONT and a
-- readable console in a proportional face, never a dead path.
--
-- LibSharedMedia registration is no longer this file's business either: the library
-- registers every face it ships, from core/MediaSetup.lua's RegisterLSM call. PrettyChat
-- does not vendor LibSharedMedia-3.0, so that call does nothing until some other addon
-- brings LSM (PrettyChat:OnEnable repeats it for one that loads later), and nothing here
-- has to decide.
Const.FONT_MONO_NAME = "JetBrains Mono"
Const.FONT_MONO      = NS.MediaFont and NS.MediaFont(Const.FONT_MONO_NAME) or _G.STANDARD_TEXT_FONT

-- Frame layering (frame-layering-§5): the addon's one layers table, EMPTY BY DESIGN.
--
-- PrettyChat is a frameless addon. Its output is text in Blizzard's chat frames, and its
-- only visual surfaces belong to someone else, so it sets no strata and no frame level of
-- its own and MUST NOT call SetFrameStrata, SetFrameLevel, SetToplevel or Raise
-- (tests/test_layers.lua pins that over core/, modules/ and settings/). The stack it relies
-- on, every tier owned by the library, Blizzard or Ace3 (frame-layering-§6):
--
--   T0  none               PrettyChatCombatWatcher, the library's probe and event frames
--   T1  MEDIUM, level 8    the LibDBIcon minimap button (fixed by LibDBIcon)
--   T4  HIGH               Blizzard's Settings panel; every canvas, body, tab strip and AceGUI
--                          widget inherits it, levels relative (tab buttons and tree buttons
--                          +1, the library's combat cover max(panel + 100, deepest + 1))
--   T6  DIALOG             the PRETTYCHAT_RESET_* StaticPopups (toplevel, Blizzard) and the
--                          LibKa0s debug console (toplevel from v1.77.0; it re-raises a shown
--                          StaticPopup on show, so a confirmation is never buried)
--   T7  FULLSCREEN         the LibKa0s copy window, one strata over the console it opens from
--   T8  FULLSCREEN_DIALOG  AceGUI dropdown pullouts (General visibility, Profiles)
--   T9  TOOLTIP            GameTooltip, AceGUITooltip, and AceConfigDialog's Profiles
--                          confirmation at level 100
--
-- The first strata or level this addon sets itself gets a key here, a §1 tier key in STRATA
-- or a named offset in LEVEL, and tests/test_layers.lua's frameless case is changed in the
-- same commit.
Const.LAYERS = {
    STRATA = {},
    LEVEL  = {},
}
