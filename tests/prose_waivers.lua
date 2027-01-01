-- tests/prose_waivers.lua -- the per-file, per-word waivers the kit's prose gate reads
-- (tests/_kit/test_prose.lua, localization-§5).
--
-- WHAT IS WAIVED, AND WHY IT IS NOT THIS REPO'S ENGLISH TO CORRECT. Every entry below but one is inside
-- `GlobalStrings/`, the dump of Blizzard's own GlobalStrings extracted from the client
-- (`GlobalStrings/GlobalStrings.lua:1` says so) and cut into chunks by
-- `tools/split_globalstrings.py`. The spellings are the game's English arriving whole:
-- respelling one is a hand edit the next extraction overwrites, and it would make the fixture
-- tests/test_defaults.lua reads stop matching the client it was taken from. localization-§5 names
-- "a generated dump of the client's own strings" as a spelling that MAY be waived, per FILE and per
-- WORD, and forbids a whole-file waiver -- so each file lists exactly the words the gate found in
-- it, and a NEW British spelling arriving in any of them with the next regeneration still reddens.
--
-- WHY NOT `Kit.prose = { exempt = { "GlobalStrings/" } }`. The kit offers that folder-wide
-- carve-out, and the library's own v1.55.0 CHANGELOG records it as a deviation from
-- localization-§5 until the standard takes the amendment layout-§1 already took. It is not ratified
-- in docs/ARCHITECTURE.md's register, so it is not used here.
--
-- Measured 2026-09-23 against LibKa0s v1.55.0's gate (kit revision 25), re-measured 2026-09-24
-- against LibKa0s v1.56.0's (kit revision 26), unchanged. Re-cut 2026-11-15 when the dump was
-- regenerated from Retail 12.1.5.70783 (tools/seeds/globalstrings.py apply, bundle
-- docs/seed-research/2026-11-15-retail/): the same four words, the chunk boundaries moved, so each
-- word now sits in the chunk listed below, and still nothing outside `GlobalStrings/`.
-- Re-cut again 2026-12-30 for Retail 12.1.7.71586 (bundle docs/seed-research/2026-12-30-retail/): the
-- same four words and no new one, 28 chunks, so only the chunk numbers below moved.
--
-- ONE ENTRY OUTSIDE `GlobalStrings/`: a library's catalog name. LibKa0s v1.133.0 (DebugLogWindow
-- minor 6) draws the debug console's minimize mark from `libs/LibKa0s/media/icons/minimise.tga`,
-- cataloged under `minimise`. CLAUDE.md's `LibKa0s icons:` declaration (library-stack-§7) names it so
-- the prune keeps that file; the kit's parser and LibKa0s tools/prune-icons.lua match the name against
-- the catalog, so `minimize` there is an unknown name. CLAUDE.md is waived for that stem and nothing
-- else; this addon's own prose spells the word `minimize`.
return {
    waived = {
        ["CLAUDE.md"] = { ["minimis"] = true },
        ["GlobalStrings/GlobalStrings.lua"] = {
            ["amongst"] = true, ["cancelled"] = true, ["grey"] = true, ["travelling"] = true,
        },
        ["GlobalStrings/GlobalStrings_010.lua"] = { ["cancelled"] = true },
        ["GlobalStrings/GlobalStrings_011.lua"] = { ["cancelled"] = true },
        ["GlobalStrings/GlobalStrings_016.lua"] = { ["cancelled"] = true },
        ["GlobalStrings/GlobalStrings_017.lua"] = { ["amongst"] = true, ["grey"] = true },
        ["GlobalStrings/GlobalStrings_019.lua"] = { ["grey"] = true },
        ["GlobalStrings/GlobalStrings_020.lua"] = { ["cancelled"] = true, ["grey"] = true },
        ["GlobalStrings/GlobalStrings_024.lua"] = { ["cancelled"] = true },
        ["GlobalStrings/GlobalStrings_025.lua"] = { ["travelling"] = true },
        ["GlobalStrings/GlobalStrings_026.lua"] = { ["grey"] = true },
    },
}
