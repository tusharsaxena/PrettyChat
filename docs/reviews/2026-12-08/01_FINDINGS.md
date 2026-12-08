# 01 — Findings (PrettyChat, review of 2026-12-08)

**Verdict: minor issues.** No Critical finding. Two High findings need fixing before the next tag: a boot-time taint shape the addon's own vendored quirks catalog names, and a hole in the format-signature write gate.

**Resolved scope:** `all`, the whole repository at `11af0e6` on `feat/2026-12-08-collection-sweep`, clean tree. Every authored file under `core/`, `defaults/`, `modules/`, `settings/`, `locales/` and `tests/` was read in full or in the parts that matter, along with the TOC, `.luacheckrc`, `.gitattributes` and the living docs. `libs/` and `tests/_kit/` are vendored. They were checked for sync and read only where the addon's descriptors meet them. The frozen `docs/audits/`, `docs/reviews/`, `docs/revendor/` and `docs/automated-tests/<run>/` bundles were not reviewed.

Repo profile: `profile=wow kind=addon` (detector run in this session). Standard: **v2.127.0, 2026-12-07**. The index was fetched over the network. The section files (`slash-commands`, `events-frames-taint`, `testing`) were read from the sibling checkout at `969d90b`, which is on `feat/2026-12-08-collection-sweep` rather than `master`, so it fails the guardrail's "HEAD equals origin master" check. That is noted here and in `02`.

## Measurement run

Everything below was run fresh today from the repo root. Output went to `/tmp/claude-1000/s/260158023069/scratchpad/pc-review-20261208/`, and nothing was written into the repo. `B` is `~/.claude/dev-copilot/bin/ka0s-bounded`.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: 0 warnings / 0 errors in 72 files | `B luacheck .` |
| Headless suite, Retail profile | **pass**: 712 passed, 0 failed, 1 skipped, 713 total | `B lua5.1 tests/run.lua` |
| Headless suite, Forever profile | **pass**: 712 passed, 0 failed, 1 skipped, 713 total | `KA0S_KIT_CLIENT=forever B lua5.1 tests/run.lua` |
| `--list` inventory (both profiles) | **matches** `docs/test-cases.md` byte for byte (`diff --strip-trailing-cr` empty). Total 712 + 1 skipped | `B lua5.1 tests/run.lua --list` (and with `KA0S_KIT_CLIENT=forever`) |
| Seed tests | **pass**: 21 passed | `timeout 300 python3 -m pytest -q -p no:cacheprovider tools/seeds` |
| Offline perf runner | **not applicable**: no `tests/perf.lua`, under the ratified `performance-§12` exemption (`docs/ARCHITECTURE.md` deviations register) | — |
| Complexity (sighted, kit rev 68) | **pass**: 0 warnings, max CCN 15, 1645 functions, 62016 NLOC. No blind or crashed files reported | `B bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| `make test` | **not applicable**: no root `Makefile` | — |
| Vendor sync | **pass**: the in-suite gate is green ("libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles", "tests/_kit is the test kit that shipped with that release"). A manual diff against `git -C ../LibKa0s archive v1.124.1` shows `tests/_kit` identical. `libs/LibKa0s` differs only by 215 `media/icons/*.tga` and `media/sounds/callout`, which is the declared icon pruning. No `.lua` or `.xml` differs | `diff -r --strip-trailing-cr <archive>/LibKa0s libs/LibKa0s`, and the same for `testkit` |
| Cross-addon class 1 (slash tokens) | **clean**: 40 roots across 21 roster addons, no collision, no raw `SLASH_*` in any TOC-loaded file. PrettyChat: `pc`, `prettychat` | the two loops from the review brief, run from `GIT/` with the roster read out of `WowAddonStandards/standards/ADDONS.md` (N=21) |
| Cross-addon class 2 (minors) | **split, expected mid-sweep**: 19 addons agree (PrettyChat among them). LootHistory and TradeCraft carry Feed:5, ForeverDB:5, Recipes:1 | the minors loop |
| Cross-addon class 3 (payload bytes, ref AbsorbTracker, 202 files) | **differs only for LootHistory (v1.128.0) and TradeCraft (v1.127.0)**, which have bumped per-file minors (`DIAG_MINOR` 15→16, `HEADER_MINOR` 3→4). LibStub's higher-minor rule orders them, so this is not same-minor/different-bytes. No finding against PrettyChat | `diff -rq AbsorbTracker/libs/LibKa0s <a>/libs/LibKa0s` |
| Cross-addon class 4 (`## Interface:`) | **clean per slot**: Retail `120105` everywhere, Forever `16001` everywhere (15 two-slot, 3 Retail-only, 3 Forever-only) | the interface loop |
| Provenance tags | 19 addons at v1.124.1, LootHistory v1.128.0, TradeCraft v1.127.0. The library's newest tag is v1.128.0, so PrettyChat is behind it. That is a re-vendor question, not a fault | the provenance loop |
| Line endings (observation) | `git ls-files --eol`: the only `w/lf` files are the four `*.sh`/`*.py` carve-outs. No stragglers | — |

Committed artifacts compared with today's run:

- `docs/automated-tests/RESULTS.md`: its newest row, `20261104-042351` at `f092704`, reads 690/1/691 tests, lint over 70 files, 1604 functions. Today's run reads 712/1/713, 72 files, 1645 functions. The runner reports the bundle as 71 commits behind HEAD. That is **stale**, which is expected between releases (it regenerates at the tag). It is not a finding.
- `docs/test-cases.md` and the README badge (`712/712 passing`) **agree** with the fresh run. Excluding the skip is what testing-§5 asks for.
- `docs/ARCHITECTURE.md:490` disagrees with today's census. See F-011.

---

## High

### F-001 `[taint]` Two `StaticPopupDialogs` entries are written at file load, which is the boot-time shape PrettyChat's own quirks catalog says taints the game menu

- **Where:** `settings/Panel.lua:43` `StaticPopupDialogs["PRETTYCHAT_RESET_ALL"] = {` and `settings/Panel.lua:67` `StaticPopupDialogs["PRETTYCHAT_RESET_CATEGORIES"] = {`. Both run unconditionally while the TOC loads `settings\Panel.lua`.
- **Problem:** the vendored Retail catalog in this repo says, at `docs/midnight-quirks.md:227`: "**An addon's write to Blizzard's secure surface during boot can taint the game menu's buttons.** A `StaticPopupDialogs` entry written at file load … has made the game menu's Logout (and Settings, Macros) raise `ADDON_ACTION_FORBIDDEN … 'callback()'`, attributed to the addon, on a fresh `/reload` with no use of the addon." The catalog's *Do* line is "create popups … on first use, not at load". Neither entry carries `preferredIndex` either. The library's own lazy popup sets `preferredIndex = 3` (`libs/LibKa0s/OptionsAppearance.lua:269`), and WhatGroup ships the lazy fix as `Settings.EnsureResetPopup()` (`WhatGroup/settings/Schema.lua:751`).
- **Impact:** if the catalog's behavior holds here, a player cannot log out from the game menu after a `/reload`, and the error names PrettyChat. `docs/ARCHITECTURE.md:331` ("No `SecureHook`, no protected-frame creation, no combat-sensitive writes …") misses the exposure because its Taint Notes do not list these writes.
- **Reachability:** any Retail player with PrettyChat loaded, on every login and `/reload`. Opening the popup is not needed, because the write happens at load. The catalog records the effect in two other repos with a contested mechanism (§6). It has **not been observed in PrettyChat**, so the in-client half is in `03_SMOKE_TESTS.md` (SMK-001). Graded High rather than Critical because the effect is unverified for this addon.
- **Coverage:** no case asserts that load leaves `StaticPopupDialogs` untouched.

### F-002 `[correctness]` The format-signature write gate accepts a format that `string.format` raises on: a lone `%` with no conversion letter

- **Where:** `settings/Schema.lua:352-366` (`refusedBySignature`). After the blank check at `:354`, the only test is `:361` `if NS.SequenceIsPrefix(asked, supplied) then return false end`. The sequence comes from `modules/Override.lua:553`, `clean:gmatch("%%(%d*%$?)[%-+ #0]*%d*%.?%d*([%a])")`, which **skips** any `%` that is not followed by a conversion letter, so that `%` adds nothing to the sequence.
- **Problem:** `"100%"`, `"+5% rep %s"`, `"%s %"` and `"a %! b %s"` all yield a sequence that is a prefix of the default's, so the gate stores them. Today's Lua 5.1 probe shows that `string.format` raises on every one of them: `invalid option '%' to 'format'` for `"100%"` and `"%s %"`, and `invalid option '%!' to 'format'`. The panel's Preview (`modules/Override.lua:619`, `pcall(string.format, …)`) shows the error, but the write is already stored.
- **Impact:** this is the class of failure the gate exists to prevent. `README.md:44` promises it ("would blow up inside Blizzard's chat handler, on every matching message … PrettyChat refuses the write"), and so does `docs/ARCHITECTURE.md:156`. A player who types a literal percent sign gets a saved format that cannot render, and after that the message either errors or loses its line on every match. `modules/Diagnostics.lua`'s `render` section reports it only after the fact.
- **Reachability:** any player who saves a wording containing a bare `%` (`"100%"`, `"+5%"`) through the New box (`settings/Panel.lua:331`) or `/pc set`. This is an ordinary edit on a documented surface, on a default profile. Whether the client's own formatter raises or truncates is unverified in-client (SMK-002). The harness probe is Lua 5.1.

---

## Medium

### F-003 `[tests]` The gate's suite tests the gate against the gate's own model, so F-002 is invisible to it

- **Where:** `tests/test_schema.lua:72` ("a format write with a surplus conversion is refused"), `:89` ("a format whose conversions prefix the default's is stored") and `:101` ("a blank or whitespace-only format write is refused (PC-R-02)"). All three express the expected answer in `NS.ConversionSequence` terms.
- **Problem:** no case uses `string.format` itself as the oracle. Because the gate and its tests share the walk at `modules/Override.lua:553`, any input the walk misreads is accepted by the gate and accepted by the tests.
- **Impact:** a covered path is asleep. The suite claims the gate is protected while F-002 ships green.
- **Reachability:** only the test inventory. The shipped defect is F-002.

### F-004 `[error-handling]` A failed migration step is followed by the orphan prune, which deletes the very data the documented retry would have carried over

- **Where:** `core/Database.lua:229-231`:
  `local ran, reached = runSteps(db, from)` / `db.global.schemaVersion = reached` / `traceLoadPass(from, reached, ran, Database.PruneOrphans(db))`. The prune at `:128-129` (`if not Schema.FindByPath(path) then sub[globalName] = nil`) runs whatever `reached` is.
- **Problem:** the contract at `:16-18` says "a step that raises is printed, the walk STOPS, and the stamp stays at the last version that succeeded, so the next load retries." But if step 2 (`liftLootCreatedSelf`) raises before the active profile is lifted, the prune then drops `categories.Loot.strings.LOOT_ITEM_CREATED_SELF[_MULTIPLE]`, because no `Loot.LOOT_ITEM_CREATED_SELF.format` row exists any more. The retry then finds nothing to move. The same is true of any future step whose source keys have lost their rows.
- **Impact:** a player's customized string is silently lost, and the runner's own retry guarantee is false in the one case it exists for.
- **Reachability:** only a player whose SavedVariables makes a step raise. No input that does so is known for steps 2 and 3 today, since both type-guard their reads. The hazard grows with every new storage-shape step. Hence Medium.

### F-005 `[design]` The skin-notice combat retry is a timer that survives the stand-down, while four comments, the architecture doc and the conformance test all say the addon arms none

- **Where:** `core/SkinSetup.lua:403-409`. On `why == "combat"` it arms `_G.C_Timer.After(NOTICE_RETRY, function() … NS.MaybeShowSkinNotice() end)`, re-asking every 5 s until combat ends. Nothing cancels it: `modules/Override.lua:331-336` (`StandDown`) calls `Reapply` and `HideSkinPicker` only.
- **Problem:** a callback that fires after the player disables the addon goes down the stood-down branch at `:396-399`, `O.SkinNotice(nil, noticeStore, true)`. That branch records `db.global.skinNotice` whenever another addon has claimed the notice (`libs/LibKa0s/OptionsSkinPicker.lua:1341-1343`), which is a SavedVariables write reached from a timer while disabled. slash-commands-§7 requires every timer to be canceled on stand-down. The library's own contract says "No timer: a stand-down must leave nothing armed" (`OptionsSkinPicker.lua:1329`). The inventories deny the timer: `core/LifecycleSetup.lua:41` ("arms no AceTimer, no C_Timer ticker"), `core/SkinSetup.lua:256` ("PrettyChat arms no timer"), `core/PrettyChat.lua:275` and `docs/ARCHITECTURE.md:219` ("There is nothing else: no AceTimer, no `C_Timer` ticker …"). `tests/test_disabled.lua:214-217` asserts `#i.env.__timers == 0`, but the kit's lockdown mock is never true there, so the path is never armed under test.
- **Impact:** the stand-down is not total in one corner, and the documents a maintainer relies on to judge that say it is. The `performance-§12` row already records the owner's ruling that this retry is not a *combat path*. That ruling is about the perf exemption, not about the stand-down.
- **Reachability:** a player whose login, `/reload` or profile event happens in combat while the session's skin notice is unclaimed (the first session after a release raises `SKIN_NOTICE_VERSION`), and who then disables the addon before that combat ends. This is rare. The same block exists in 16 roster `core/SkinSetup.lua` copies (`grep -c NOTICE_RETRY`), so the root cause is collection-wide. See the upstream proposal in `02`.

---

## Low

### F-006 `[naming]` The gated-verb count drifted: three places say `test` is the only refused verb, but `skin` is refused too

- `settings/Slash.lua:122` "SO THE GATE REFUSES EXACTLY ONE VERB HERE: `test`". `docs/slash-dispatch.md:42` "`test`, the one feature verb, is still refused." `docs/slash-dispatch.md:50` "That leaves exactly **one** gated verb today — `/pc test`."
- These contradict `settings/Slash.lua:53` ("A feature verb, so the gate refuses it while disabled"), `docs/slash-dispatch.md:68`, `docs/ARCHITECTURE.md:196` ("The feature verbs refused are `test` and `skin`") and the standard (slash-commands-§2 makes the `skin` refusal a MUST). Behavior is correct and `tests/test_skin_verb.lua:101` pins it.
- **Reachability:** comments and docs only. No runtime effect.

### F-007 `[tests]` The launcher's skin entry is covered only by a source-text grep

- `tests/test_launcher_skin_entry.lua:8-13` reads `core/LauncherSetup.lua` as text and asserts that `openSkinPicker%s*=%s*function` and `RunSkinVerb` appear somewhere in it. Nothing drives the menu entry through the launcher mock to show that it reaches `NS.RunSkinVerb`. `tests/test_launcher.lua` has no skin case. A reworded body, or a call that is present but unreachable, still passes.
- **Reachability:** only the test inventory. The shipped code is correct today.

### F-008 `[locale]` Some user-facing lines bypass `NS.L`, next to lines that use it

- The `/pc test` report labels: `modules/Override.lua:682` `"Name: "`, `:690` `"Original: "`, `:694` `"Formatted: "`, `:704` `"Category: "`, and `:719` the footer. Slash usage and deprecation lines: `settings/Slash.lua:452-458` and `:568`, `:604`, `:622`, `:638`. The neighboring lines (`:755`, `:757`, `:774` in Override, and most Slash messages) go through `L`. The `localization-§1` register row covers only the interpolated category names.
- **Reachability:** none on enUS, which is the only locale shipped. It narrows the translatable surface a future translator gets.

### F-009 `[design]` The brand literal is retyped in five files, and the folder name is hand-typed once

- `"Ka0s Pretty Chat"` appears at `core/DebugLogSetup.lua:238`, `core/LauncherSetup.lua:148`, `core/SkinSetup.lua:90`, `settings/OptionsSetup.lua:295` and `settings/Slash.lua:168`. Census: `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/|GlobalStrings/)' | xargs grep -n '"Ka0s Pretty Chat"'`, shipped-source hits only, with tests excluded. Comments then promise that the five agree ("the SAME string core/LauncherSetup.lua gives …", `settings/Slash.lua:323-324`).
- `settings/Schema.lua:127` passes `addonName = "PrettyChat"`, a literal, in a codebase whose comments forbid exactly that ("never a hand-typed literal", `core/EnvSetup.lua:28`).
- **Reachability:** none today, since all copies agree. It is a rename hazard.

### F-010 `[naming]` Stale and misplaced comments in the launcher and reset paths

- `core/LauncherSetup.lua:181-186`: the comment for `isEnabled` ("The tooltip's `Enabled: Yes|No` …") sits above `openSkinPicker`. `:23` "WHAT THIS ADDON HAS TO OFFER THE MENU is one toggle" predates the skin entry. `:48` and `:129`/`:132` say "eleven addons", but the roster holds 21.
- `settings/Slash.lua:525` ("run ApplyStrings 170 times") and `settings/Schema.lua:787` ("170 passes over 79 globals") predate the eight `skin.*` rows (`settings/SchemaSkin.lua:64-120`).
- **Reachability:** comments only. No runtime effect.

### F-011 `[naming]` `docs/ARCHITECTURE.md` says the 1000–1500 band is empty, but one file is in it

- `docs/ARCHITECTURE.md:490` "no file is in it on 2026-10-31." Today's census (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>=1000'`, default scope with `tests/` in) returns `tests/test_override.lua` at **1003** lines, plus the exempt `GlobalStrings/GlobalStrings.lua` at 24736. The band is "on notice, not in breach" (layout-§1), so this is a stale doc line, not a cap breach.
- **Reachability:** doc text only.

### F-012 `[dead-code]` `NS.addon` is read but never assigned

- `core/SkinSetup.lua:384` `local d = NS.db or (NS.addon and NS.addon.db)`. No file assigns `NS.addon`, so the fallback can never answer.
- **Reachability:** none.

### F-013 `[ux]` `/pc resetall` claims "all settings reset to defaults" for what is a profile reset

- `settings/Slash.lua:526-529` prints `L["all settings reset to defaults"]` after `PrettyChat:ResetAll()`. That function is `db:ResetProfile()` on the active profile, and by design (launcher-§3) it leaves `db.global.minimap` alone, along with the other profiles. It also returns silently at `modules/Override.lua:472` when there is no db, and the success line still prints. The panel popup's wording (`settings/Panel.lua:48`) is precise ("Reset this profile …").
- **Reachability:** any player who types `/pc resetall` after hiding the minimap button. The text overstates what happened. No data effect.

---

## Upstream findings

None against vendored code. No defect was found in `libs/` or `tests/_kit/`, and vendor sync is clean. F-005's root cause is a host pattern copied into 16 addons. `02_PROPOSED_CHANGES.md` carries an **optional** additive upstream proposal for it, not an upstream defect.

## Coverage check on the High findings

- F-001: no case covers load-time popup registration. Not asleep, just absent.
- F-002: `tests/test_schema.lua:72/89/101` claim to cover the gate. The case is **asleep**, which is F-003.

## Reachability notes on what was not filed

- Taint from the `_G[GLOBALNAME]` writes (`modules/Override.lua:392`, `:402`) is reasoned in `docs/data-flow.md:139` as reaching no protected path, and marked there as unverified in-client. No new evidence either way, so it is not filed. SMK-R3 re-checks it.
- Sibling loot parsers (LootHistory `core/Util.lua`, DropWatcher `modules/LootParser.lua`) already rebuild their patterns from live globals, so PrettyChat's rewrites cause no cross-addon parse break.
- The combat watcher reads `UnitAffectingCombat("player")` (`modules/Override.lua:141-142`), which is the events-frames-taint-§2 SHOULD for a display gate at the combat-start edge.
