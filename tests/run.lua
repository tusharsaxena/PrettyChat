-- tests/run.lua
--
-- Headless test runner for Ka0s Pretty Chat, on the shared LibKa0s test kit
-- (testing-§1). Everything generic — the case registry, the assertions, the
-- runner, the `--list` inventory renderer, the sandboxed source loader and the
-- TOC reader — comes from tests/_kit/ and is never edited here. What stays is
-- what is genuinely this addon's: the instance factory (tests/loader.lua), the
-- mock extender (tests/wow_mock.lua) and the ordered suite list below.
--
-- Run from the repo root:
--   lua tests/run.lua          -- run all suites (non-zero exit on failure)
--   lua tests/run.lua --list   -- print docs/test-cases.md's body; run nothing

local Kit  = dofile("tests/_kit/framework.lua")
local mock = dofile("tests/wow_mock.lua")

local root      = "."
local loadAddon = dofile("tests/loader.lua")(root, mock)

-- The assertion names this repo's suites were written against, aliased onto the
-- kit's. Aliases, never re-implementations: `t.eq` IS `Kit.assertEqual`, so the
-- failure messages, the caller-line reporting and the raise semantics are the
-- kit's everywhere.
--
-- `neq` is the one the kit does not carry. Kept as a thin Kit.fail wrapper (so it
-- still reports the CALLER's line) and reported upstream, rather than grown here
-- into a private assertion vocabulary.
local t = {
    eq     = Kit.assertEqual,
    truthy = Kit.assertTrue,
    falsy  = Kit.assertFalse,
    nilv   = Kit.assertNil,
    neq    = function(got, other, msg)
        if got == other then
            Kit.fail((msg or "neq") .. (" (both %s)"):format(tostring(got)), 1)
        end
    end,
}

-- The shared table every suite reaches through `_G.PC_TEST`. Kit.expose merges
-- `test` and the kit assertions in beside this repo's own keys.
_G.PC_TEST = Kit.expose{
    t         = t,
    loadAddon = loadAddon,
    mock      = mock,
    root      = root,
}

-- layout-§1's generated-data carve-out, handed to the kit's cap gate. `GlobalStrings/` is a dump
-- extracted from the client (banner at `GlobalStrings/GlobalStrings.lua:1`), loaded by nothing
-- (no `GlobalStrings\` line in PrettyChat.toc; tests/test_defaults.lua reads the chunks as data)
-- and dropped from the packaged zip by `.pkgmeta`'s `- GlobalStrings`. The gate cannot read those
-- three facts, so it takes the set from here and grades the census's `exempt` row against it; the
-- legitimacy of the exemption is the auditor's (docs/ARCHITECTURE.md, *Files over the 1500-line
-- cap*).
--
-- There is deliberately NO `Kit.prose = { exempt = ... }` beside it. localization-§5 lists a
-- generated dump of the client's strings among the spellings that MAY be waived per FILE and per
-- WORD, and forbids a whole-file waiver, so the dump's spellings are waived word by word in
-- tests/prose_waivers.lua instead.
Kit.layoutCap = { exempt = { "GlobalStrings/" } }

-- The kit's diagnostics contract (debug-logging-§14), wired to THIS addon's dispatcher: the
-- consumer facts tests/_kit/test_diagnostics_contract.lua reads. `reset` builds a fresh instance
-- before every case, so no case inherits another's console, flag or latch; the other facts read
-- that instance at call time. Every form goes through `/pc`'s own handler, and the disabled state
-- is the one a player reaches, through the single write seam.
local diagInstance
Kit.diagnostics = {
    brand       = "Ka0s Pretty Chat",
    reset       = function() diagInstance = loadAddon() end,
    dispatch    = function(line) diagInstance.addon:OnSlashCommand(line) end,
    console     = function() return diagInstance.NS.DebugLog end,
    setDebug    = function(on) diagInstance.NS.State.debug = on and true or false end,
    setDisabled = function(off) diagInstance.NS.Schema.Set("General.enabled", not off) end,
}

-- The kit's typed-value gate (skinning-§1). The one table it cannot place by shape is Const.Color,
-- the chat escapes: what reads it is NS.Print's tag, slash output, the /pc test report when it goes
-- to chat (a degraded load with no console) and the reset every markup ends on, so these are the
-- chat lines L13 leaves alone, and settings/ reads no color from it (tests/test_skin_surfaces.lua
-- holds that at the source). The report written into the debug console is not a chat line (owner
-- ruling U-25, 2026-11-20): it reads owner tokens (modules/Override.lua, reportPalette), and
-- tests/skin_surfaces.lua declares it.
local CHAT_ESCAPES = "a chat line's escape; chat is the one surface no skin reaches, by the L13 ruling"
Kit.skinValues = {
    rows = {
        { file = "core/Constants.lua", substring = 'gold   = "|cffffd700"', why = CHAT_ESCAPES, cause = "L13" },
        { file = "core/Constants.lua", substring = 'gray   = "|cffaaaaaa"', why = CHAT_ESCAPES, cause = "L13" },
        { file = "core/Constants.lua", substring = 'red    = "|cffff5050"', why = CHAT_ESCAPES, cause = "L13" },
        { file = "core/Constants.lua", substring = 'yellow = "|cffffff00"', why = CHAT_ESCAPES, cause = "L13" },
        { file = "core/Constants.lua", substring = 'white  = "|cffffffff"', why = CHAT_ESCAPES, cause = "L13" },
        { file = "core/Constants.lua", substring = 'cyan   = "|cff00ffff"', why = CHAT_ESCAPES, cause = "L13" },
        { file = "core/Constants.lua", substring = 'green  = "|cff40ff40"', why = CHAT_ESCAPES, cause = "L13" },
        { file = "core/Constants.lua", substring = 'listHead = "|cff33ff99"', why = CHAT_ESCAPES, cause = "L13" },
        { file = "core/Constants.lua", substring = 'azure    = "|cff3399ff"', why = CHAT_ESCAPES, cause = "L13" },
        -- The Preview's string placeholder stands in for an item or currency link, so it wears the
        -- game's uncommon-quality green and closes with its own reset (docs/test-sim/2026-12-09, TS-1).
        { file = "modules/Override.lua", substring = 'string = "|cff1eff00Sample|r"',
          why = "the Preview's stand-in for a link's own quality color, which the game owns and no skin reaches",
          cause = "TS-1" },
    },
}

-- The painted surfaces the kit's skin-switch test flips (tests/skin_surfaces.lua).
Kit.skinSwitch = dofile("tests/skin_surfaces.lua")(loadAddon, root)

-- Order is load-order-sensitive; keep it stable.
Kit.run{
    dir    = "tests/",
    suites = {
        "test_harness",
        "test_vendor_sync",
        -- The 1500-line cap gate (layout-§1), the kit's since revision 25 (vendored: 68). Beside
        -- test_vendor_sync because it is the same kind of case: it loads no addon and asserts
        -- nothing about behavior, it reads the repository itself and compares it against what a
        -- document claims about it. Declared by the pair (testing-§9): the bare name would wire a
        -- file of this repo's own, and this repo's hand-written copy was retired for this one.
        { name = "test_layout_cap", dir = "tests/_kit/" },
        -- The TOC comment-path gate (kit revision 68, LibKa0s v1.124.0): every repo path a
        -- PrettyChat.toc comment names must exist. Declared by the pair beside the cap gate,
        -- because it too reads the repository rather than loading the addon.
        { name = "test_toc_paths", dir = "tests/_kit/" },
        -- The "no blanket suppression" gate (lint.md, `M4-11`). Fourth of the four
        -- repository-reading gates for the same reason the other three sit here: it loads no
        -- addon and asserts nothing about behavior, it reads `.luacheckrc` and the tracked
        -- set and compares them against a rule. It is what keeps the top-level `ignore`
        -- `M4c-06` removed from being one line for anyone to re-add.
        "test_lintconfig",
        -- The US-English prose gate (localization-§5), the kit's copy, declared by the pair for
        -- the same reason; this repo's hand-written copy was retired rather than wired beside it.
        { name = "test_prose", dir = "tests/_kit/" },
        "test_libka0s",
        -- The four degradation-stub parity cases, split out of test_libka0s by M4-09 so the
        -- gate sits at the path every addon carries it at. Immediately after test_libka0s
        -- because it is the same seam read from the other side, and because it registers the
        -- surface source the by-name form resolves through.
        "test_surface_parity",
        "test_envsetup",
        "test_constants",
        -- Frame layering (frame-layering-§5): the frameless shape, beside the constants it reads.
        "test_layers",
        "test_mediasetup",
        "test_util",
        "test_locale",
        "test_defaults",
        "test_schema",
        "test_render",
        "test_apply",
        "test_override",
        -- The Test preview engine's report, peeled out of test_override by PCS-22 to keep
        -- both files out of layout-§1's 1000-1500 band. Straight after it, the same seam.
        "test_override_report",
        "test_database",
        "test_lifecycle",
        "test_debuglog",
        -- The launcher seam, the composed Minimap button row and the two reserved verbs.
        -- After test_debuglog because it is the last of the core/ seams, and BEFORE
        -- test_slash, which reads the same COMMANDS table from the dispatcher's side.
        "test_launcher",
        "test_launcher_skin_entry",
        "test_slash",
        -- The stand-down conformance suite slash-commands-§7 requires of every addon.
        -- AFTER test_slash because its step 7 drives the same dispatcher, and after
        -- test_launcher because its step 8 drives the same broker object -- both of those
        -- suites establish that the surface works AT ALL, and this one asks what it does
        -- while the addon is switched off.
        "test_disabled",
        -- The diagnostics report's PrettyChat half: its sections, both forms and the read-only
        -- guarantee. After test_disabled for the reason test_disabled follows test_slash: the
        -- verbs are established first, and this asks what one of them writes.
        "test_diagnostics",
        "test_panel",
        -- The Categories page's per-string editor cases, split out of test_panel when that file
        -- reached the 1000-1500 band's third release (anti-pattern #53). Straight after it,
        -- because it is the same page read one level down.
        "test_panel_categories",
        -- The same page's New format box as a save box (options-ui-§36), over edit boxes that behave
        -- as the client's (tests/save_box_bench.lua).
        "test_save_boxes",
        -- Every settings page and tab opened under a recording geterrorhandler: OptionsFlow minor 4
        -- (LibKa0s v1.130.0) reports a no-subgroup row drawn under the subsection above it (G-39).
        "test_flow_report",
        -- The debug console's content (debug-logging-§8/§9): the lines docs/debug.md's
        -- Coverage section lists. After the panel suites because its view-switch case
        -- drives the Categories page through the same fixture.
        "test_debug_coverage",
        -- The Profiles page and what a profile act has to reach. After the two panel suites
        -- because it is the last page in the rail and reads the panel through the same seams.
        "test_profiles",
        -- The General page's Window tab and the fade it configures (LibKa0s#98, FF-2): the
        -- window.* rows, their place in the strip, and the debug console following them. After
        -- test_profiles because it drives the same General page and a profile reset.
        "test_window_tab",
        -- The LibKa0s-Skin-1.0 seam (core/SkinSetup.lua): the owner, the skin.* rows, the
        -- General page's Skin tab, the profile events and the degraded facade. After the panel
        -- and Profiles suites because it drives the same General page and profile callbacks.
        "test_skinsetup",
        -- The font outline (LibKa0s v1.82.0): skin.outline, its row, the write seam and the apply.
        -- After test_skinsetup, whose seam it extends.
        "test_skin_outline",
        -- The colors this addon writes itself on the settings pages and on GameTooltip (PC-02):
        -- each a token through the facade. After test_skinsetup, whose seam it reads.
        "test_skin_surfaces",
        -- The first-run skin picker and this addon's own AceGUI widgets on the skin (PC-04):
        -- the picker's spec and triggers, the Categories tree and the Profiles page painted, the
        -- debug console owned. After test_skin_surfaces, which builds the same Categories page.
        "test_skin_picker",
        -- The reserved `skin` verb (LibKa0s v1.82.0's O.SkinVerb): /pc skin shows the picker on
        -- demand. After test_skin_picker, whose spec and picker queue it reads.
        "test_skin_verb",
        -- The skin picker's eye (LibKa0s OptionsSkinPicker minor 11, spec.preview, mode "console"):
        -- the debug console with /pc test's sample, toggled by the eye and put back at every close.
        -- After test_skin_verb, whose /pc skin act opens the picker in every case.
        "test_skin_preview",
        -- The display-glyph guard (kit revision 45, PC-02): every string literal outside libs/,
        -- tests/ and tools/ draws in every shipped skin face. Reads the source, loads no addon.
        "test_glyphs",
        -- One source of sample names (FB2-PC-01, LibKa0s#104): no Sample*/Mock* name literal outside
        -- tests/ and libs/. Reads the source, as test_glyphs does, and loads one addon for the preview.
        "test_sample_names",
        -- The round-2 sim and menu audits (FB2-PC-01, D2 and D3): no simulation and no menu of the
        -- addon's own, held at the source so a new one arrives with its tests.
        "test_menu_sim_scope",
        "test_doc_structure",
        "test_register",
        -- The kit has shipped one suite of its own since revision 15: the working-tree
        -- line-ending gate, over every path `git ls-files` reports. It lives where the rest
        -- of the kit lives rather than being re-typed into nine repositories, so it is
        -- declared with its own `dir`. Kit.assertSuiteInventory fails the run until it is
        -- declared, so it cannot arrive with a re-vendor and then quietly run nothing.
        { name = "test_eol", dir = "tests/_kit/" },
        -- The kit's diagnostics contract (debug-logging-§14), its own since revision 27: the
        -- dispatcher half of the report, run against this addon's dispatcher through
        -- Kit.diagnostics. Until the addon ships the report that table is unset and the suite
        -- registers one declared skip naming the rule, so the re-vendor is green on its own.
        { name = "test_diagnostics_contract", dir = "tests/_kit/" },
        -- The kit's sighted-complexity gate (automated-tests-§3), its own since revision 35: it
        -- pins the sanitizer and the parity reader the complexity suite measures its shadow
        -- through, and runs lizard end to end on a hazard fixture when lizard is on PATH (a
        -- declared skip otherwise). It needs no consumer facts.
        { name = "test_lizard_sighted", dir = "tests/_kit/" },
        -- The kit's skin gates (skinning-§1), its own since revision 50: the typed-value check and
        -- the probe-skin switch test, read off Kit.skinValues and Kit.skinSwitch above.
        { name = "test_skin_values", dir = "tests/_kit/" },
        { name = "test_skin_switch", dir = "tests/_kit/" },
        { name = "test_client_globals", dir = "tests/_kit/" },
        -- The kit's ForeverDB load gate (revision 78, performance-§14): no own ForeverDB load
        -- outside the library's scheduler. PrettyChat reads no ForeverDB, so it passes by having none.
        { name = "test_foreverdb_loads", dir = "tests/_kit/" },
    },
}
