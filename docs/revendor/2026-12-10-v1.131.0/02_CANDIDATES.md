# 02 Candidates

Range: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` lists 8 commits in one CHANGELOG block, v1.131.0 (PF-LK-01, PF-LK-02, PF-LK-04). Sources:

- that block (LibKa0s@v1.131.0 `CHANGELOG.md`, `## v1.131.0 — 2026-12-10`), including its three *What a consumer owes* lines;
- the API documents new in the range: `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`, `docs/api/Perf/version-18.1.1.14-docs.md` and `docs/api/TooltipBlock/version-3-docs.md`, each against the document it supersedes.

The changelog names no adopter in PrettyChat: PF-LK-02's adopters are Item Search, Loot History and Trade Craft, and PF-LK-01 and PF-LK-04 reach "every perf host" and "every picker host" on the re-vendor.

## Class A: reached the addon on the re-vendor alone (delivered, not offered)

- **A skin picker closed with no choice leaves the client's default skin** (PF-LK-04, OptionsSkinPicker 13, OptionsSkinPickerQueue 3). Options document lines 24-31. Delivered on the copy, with no visible change here: PrettyChat's `get` (`NS.SkinChoice`, `core/SkinSetup.lua:204-206`) already answers `NS.DEFAULT_SKIN` (`Skin:DefaultSkin()`, `core/SkinSetup.lua:89`) for an empty store, which the document's line 31 says sees no change. *What a consumer owes*: re-pin a suite pinning `MODULES.OptionsSkinPicker` 12 or `MODULES.OptionsSkinPickerQueue` 2. `grep -rnE 'MODULES|KIT_VERSION' tests --include='*.lua' | grep -v _kit` finds no pin, so nothing is owed. The preset half of the ruling is each host's; PrettyChat has no preset picker (`grep -rniE 'preset' core settings --include='*.lua'` is empty).
- **The OptionsFlow minor 4 stray-row report**, checked because the lead's rule names it: `tests/test_flow_report.lua` opens every settings page and every tab headless with a recording error handler, and passes ("every settings page and every tab opens with no stray-row report"). Nothing to fix.

## Class B: host change required (candidates)

None that applies. The one new descriptor field in the range, TooltipBlock's `perfParent` (TooltipBlock document, `NewBlock`), belongs to a major this addon does not consume (class C below).

## Class C: whole-module adoption

- **TooltipBlock** (minor 3): not looked up (01_DELTA 3e). Settled by `docs/revendor/2026-12-01-v1.124.0/02_CANDIDATES.md:27`: "PrettyChat paints into no tooltip another addon owns". `perfParent` does not move that premise.
- **Perf** (minor 18, `(no bucket fired)` for an empty bucket table): not looked up. Settled by the addon's `performance-§12` exemption (`docs/ARCHITECTURE.md:66`, no `tests/perf.lua`). The change is report formatting only and does not move that premise.

The other unconsumed majors are settled by earlier bundles (`docs/revendor/2026-12-01-v1.124.0/`, `2026-12-08-v1.129.0/`, `2026-12-09-v1.130.0/`) and none of their files changed here. GitHub was not queried, because this run makes no GitHub writes.
