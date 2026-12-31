# Smoke tests — Ka0s Pretty Chat

These are the in-client checks the headless suite (`lua tests/run.lua`, see [testing.md](./testing.md))
cannot make. The harness runs the schema, the sample renderer, the override engine, the migrations,
the slash dispatcher, the debug console and the panel's wiring, all against mocks. It cannot see
Blizzard's chat code render a real `_G[GLOBALNAME]` format, an AceDB profile survive a `/reload`, real
panel layout, fonts, skinning, taint, a non-English client or a positional `%n$s` format. Run the
checks from a clean `/reload`, and turn logging on (`/pc debug on`) only where a step says so. Each
check says what to do and what must happen; anything that does not match is a bug. Write the outcome
on the check's `Result:` line: pass, or what you saw instead. IDs are `<THEME>-<n>` and stay stable: a
new check takes the next free number in its theme, and a retired one leaves its number unused. If you
can only reason about a change from code and cannot run it in a client, say so rather than claim it
works.

## Index

| ID range | Theme | What it covers |
|---|---|---|
| INSTALL-1 – 8 | Install, load and persistence | First load, the TOC version, reload persistence, the SavedVariables shape, the schema v2 move, the game menu's Logout untainted |
| SLASH-1 – 12 | Slash commands | Help, bare `/pc`, `list`, `get`, `set`, the format-string write gate, the blank-format refusal, the lone-percent refusal |
| PANEL-1 – 40 | Settings panel | Landing page, rail, header, General, the Categories strip, gate notice, string list and editor, panel and CLI sync, the descriptor's folder name, the item 020 layout pass, the tree fit's own watcher, the gate notice following a write, a disabled category's grayed tab, Test this category, the Window tab, a string select redrawing the editor alone, the Categories page's `[TIMING]` lines, Tool window scale, the default a composed row's tooltip says, the windows Tool window scale's tooltip names, the New format save box, its unsaved text through a redraw and a profile switch, what Test messages and General visibility say, the category tabs' tooltips with Enable grayed with the addon, and the Misc tab reading Discoveries |
| PROFILE-1 – 10 | Profiles | The Profiles page, per-profile settings, the `/pc profile` verb |
| STATE-1 – 8 | Enable and stand-down | `/pc enable` / `/pc disable`, what answers while disabled, the combat watcher standing down, the skin notice's retry canceled, and the notice waiting out combat |
| COMBAT-1 – 4 | Combat | The panel's combat refusal and cover, the launcher in combat, diagnostics in combat |
| OVR-1 – 12 | Override pipeline | The three enable layers, General visibility, one-category registration, the chat text other addons read, a real line for a changed string, the skill-up and progression lines |
| TEST-1 – 18 | Test preview | `/pc test` and the Test messages button, the filters, the report's one chat pointer, the color after a `%s`, a skill or zone name previewed as plain text, a name or a sum of money previewed in the format's color, the category-off line under a filter and beside the stood-down line, a report and the picker's eye through the console's fade, which link-slot lines arrive plain, the report and the eye's sample filling a step a frame, a fill stopped by the stand-down, Copy and a report while the sample fills, the General visibility line |
| RESET-1 – 14 | Resets | Row Reset, the Defaults buttons, `/pc reset <path>`, reset all, the one log line, the popups refused in combat |
| LAUNCH-1 – 7 | Launcher | The minimap button, its menu and tooltip, the Minimap button row, broker displays |
| DIAG-1 – 38 | Debug and diagnostics | The diagnostics report and the logging it turns on, the console and its chrome, raw locale keys, resizing the console and its copy window, the console's Diagnostics link, the library's own lines in the console, where the console layers, the console's and copy window's fade, the diagnostics report queued behind a filling Test report, what a change did to the messages and why, profiles in the log, the login's lines held until logging is on, what an overwritten message holds and the page times |
| DEGRADED-1 – 11 | Library-absent install | `libs/LibKa0s` renamed aside: fallbacks, refusals, restore |
| RV-75 – 77, RV-85 – 89, RV-107, RV-108, RV-112, RV-113, RV-129, RV-130, RV-132, RV-133, RV-134, RV-135, RV-137, RV-138 | Re-vendor checks | LibKa0s v1.75.0: the icons left after the prune, a clean load, the Options scroll position; v1.85.0: a clean load and its icons, and a clean load on the R4-L4, round 5, round 6 and sim checkbox re-cuts; v1.107.0 and v1.108.0: a clean load; v1.112.0: a clean load and the copy window's close-only title bar; v1.113.0: a clean load; v1.129.0: a clean load and the Categories gate notice's gap; v1.130.0: a clean load and every settings page opened without an error report; v1.132.0: a clean load; v1.133.0: a clean load, the console's minimize mark and its fold; v1.134.0: a clean load and the console's fade; v1.135.0: a clean load and the console's grip unchanged; v1.137.0: a clean load, the settings pages and the console's reports unchanged; v1.138.0: a clean load, window titles unclipped, settings pages' first visits and the library's 0.08 icon crop |
| SKIN-1 – 36 | Skins | Ka0s Default as before, the Skin tab, each skin live, the settings pages and the Categories tree skinned, the notes and tooltip lines, other addons stock, fonts and overrides, profiles, the first-run picker, EllesmereUI on and off, the CLI, a degraded install, the console's close mark given back, the Font outline, From skin, `/pc skin`, width parity, the v1.82.0 Skin tab, the media pickers, the skin rows' move, the v1.84.0 moved files, the one media picker, the v1.85.0 title bars, launcher tooltip, Scope-cleared rows and delete confirmation, a stored pick of the deleted Friz, no line under a window title, the picker's console eye, the console report's labels, the first-run picker's wait after login |
| FOREVER-1 – 20 | WoW Forever | The checks re-run on a live WoW Forever client: the AddOns list, a clean load, each category's lines in real play (a two-word name included), a category off, `/pc test`, the panel, profiles across a full restart, the default skin per client, the launcher and diagnostics, the color after a `%s`, the first-run picker's console eye, a First Aid skill-up, a skill name previewed as plain text, the Categories gate notice, the Window tab and the console's fade; TEST-11, TEST-12, TEST-17 and TEST-18 are written for both clients and run here as well |
| LOC-1 – 5 | Non-English client | The snapshot and restore on a localized client, one real line per category, missing globals |
| REL-LOAD-1 | Release load check | The release build loads clean on Retail and WoW Forever (releasing-§2.B7) |

## Before you start

- **Clients (clients-§6).** The addon serves Retail and WoW Forever. Every check outside the WoW Forever
  section runs on **Retail**, where its recorded result was taken. The **WoW Forever** section names the
  checks to re-run on a live **Forever** client; nothing in this addon is absent on either client, so
  there is no absence check.
- Error display on: `/console scriptErrors 1` (or BugSack). Every check assumes it.
- A character that can loot, gain XP and reputation, take money, craft and repair, and a training
  dummy nearby for COMBAT and the combat halves of other checks.
- A second Ka0s addon installed for PANEL-6, DIAG-18, DIAG-20, DIAG-26 and DEGRADED-1 (BankLedger or PanelMaster, which
  both draw wide AceGUI groups). Ka0s Loot History for OVR-9. A broker display (Titan Panel, Bazooka or
  ElvUI's data texts) for LAUNCH-7; skip that check if you run none.
- Back up `WTF/Account/<acct>/SavedVariables/PrettyChatDB.lua` before INSTALL-1 (it deletes the file)
  and keep a pre-v2 copy for INSTALL-7.
- Unless a check says otherwise, start on the `Default` profile, enabled, with every setting at its
  default (`/pc resetall`). Most steps use `LOOT_ITEM_SELF` (Categories ▸ Loot ▸ *Item Looted (Self)*):
  loot an item yourself to see its chat line.
- For SKIN-14, EllesmereUI installed and enabled; SKIN-15 is run without it. For SKIN-6 and SKIN-12, a
  second skinned Ka0s addon (Ka0s Loot History) and another AceGUI addon with a tree (any addon whose
  options open through AceConfigDialog with a tree on the left).
- For DEGRADED, quit the game and rename `Interface/AddOns/PrettyChat/libs/LibKa0s` to
  `libs/LibKa0s.off`; DEGRADED-10 renames it back.

Which checks to run. Every row after the first also runs the routine row's four checks.

| What changed | Run |
|---|---|
| Routine (one format string, a doc edit, a small panel tweak) | INSTALL-2, TEST-1, OVR-10 for the changed string, PANEL-16 on its row |
| `OnEnable`, `ApplyStrings` or `settings/Schema.lua` | INSTALL, STATE, OVR, SLASH-1 |
| `settings/Panel.lua` | PANEL, RESET, DIAG-9 – 18, INSTALL-6, INSTALL-8, LAUNCH-6, OVR-8 |
| The slash surface in `settings/Slash.lua` | SLASH, STATE-3 – 4, PANEL-19 – 21, INSTALL-6, RESET-5, RESET-10, COMBAT-1, COMBAT-4, DIAG-1 – 8 |
| `modules/Diagnostics.lua`, the `diagnostics` row, the `debug` word or a trace line | DIAG-1 – 8, DIAG-11 – 15, DIAG-35 – 38, COMBAT-4 |
| A reset path (`ResetString` / `ResetCategoriesPage` / `ResetAll`) or a Reset / Defaults button | RESET |
| `core/DebugLogSetup.lua`, `media/`, or panel chrome (fonts, textures, borders) | DEGRADED, DIAG-9 – 21, PANEL-1 – 9, PANEL-14, RESET-3 – 7, RESET-10, COMBAT-1 – 2, INSTALL-2, OVR-8 |
| `core/LauncherSetup.lua`, the minimap row, `media/logos/` or the TOC's `## IconTexture` | LAUNCH, STATE, COMBAT-3 |
| The Profiles page or `/pc profile` | PROFILE, LAUNCH-6, SKIN-9 |
| `core/SkinSetup.lua`, a `skin.*` row, the Skin tab or picker wiring, a skin token at a call site, or `NS.SkinPaintAceTree` in `settings/Panel.lua` / `settings/Profiles.lua` | SKIN, PANEL-7, SLASH-3, DIAG-16 – 18, STATE-7 – 8 |
| A re-vendor of `libs/LibKa0s/`, or a `core/*Setup.lua` seam file | DEGRADED, DIAG-16 – 21, PANEL-1 – 9, PANEL-14, RESET-3 – 7, RESET-10, COMBAT-1 – 2, INSTALL-2 |
| `ApplyStrings`, the combat watcher or `General.visibility`, or a sibling addon that parses loot or currency chat | OVR-4 – 6, OVR-9, STATE-5 – 6 |
| Before a tag, or after a client patch | Everything; after a patch also regenerate `GlobalStrings/` per [global-strings.md](./global-strings.md#regenerating-chunks-after-a-wow-patch) |

When a check fails, capture the exact steps, the chat output and any Lua error, note the client build
(`/dump GetBuildInfo()`), name the invariant in [ARCHITECTURE.md](./ARCHITECTURE.md) it breaks, and
file or update an issue per [README.md § Issues and feature requests](../README.md#issues-and-feature-requests).
Find the cause before changing anything; a fix that only makes the check pass is not a fix.

## INSTALL

- **INSTALL-1. Clean first load.** Quit, delete `PrettyChatDB.lua` (backed up), log in → no Lua error
  and no `[PC] schema not ready yet` line. `/pc test` fills the debug console with a block for every
  category. Result: pass (owner-marked 2026-10-10)
- **INSTALL-2. The version comes from the TOC.** `/reload` → no Lua error. Then `/pc version` and
  `/pc help` → both print the version on the TOC's `## Version:` line and agree with each other.
  **Fail:** a stale version rather than an error, which means a file-scope read ran before
  `core/EnvSetup.lua`. Result: pass (owner-marked 2026-10-10)
- **INSTALL-3. Overrides survive a reload.** Edit one Loot format on the panel and untick one Loot
  string's Enable, `/reload`, `/pc list Loot` → both changes are still there; the edited string's chat
  line uses the override and the unticked one uses Blizzard's wording. Result: pass (owner-marked 2026-10-10)
- **INSTALL-4. The master switch survives a reload.** `/pc set General.enabled false`, `/reload` → chat
  lines are still Blizzard's wording. `/pc set General.enabled true` → formatting returns at once,
  with no second reload. Result: pass (owner-marked 2026-10-10)
- **INSTALL-5. Only changes are stored.** From defaults, untick *Item Looted (Other)* (`LOOT_ITEM`)
  and nothing else. `/reload` and open `PrettyChatDB.lua` →
  `profiles.Default.categories.Loot.disabledStrings = { LOOT_ITEM = true }`, nothing else under Loot,
  and no `enabled = true` key anywhere (a nil reads as on). Result: pass (owner-marked 2026-10-10)
- **INSTALL-6. A value set back to its default is cleared.** On Loot ▸ `LOOT_ITEM_SELF` copy the New
  box's text, change it and press Enter (`/pc get Loot.LOOT_ITEM_SELF.format` returns the change),
  then paste the copied text back and press Enter. `/reload` and open the file →
  `profiles.Default.categories.Loot.strings` has no `LOOT_ITEM_SELF` entry, or there is no `strings`
  table at all. Result: pass (owner-marked 2026-10-10)
- **INSTALL-7. Schema v2 moves a Loot-only override onto Tradeskill.** Put back a pre-v2
  `PrettyChatDB.lua` whose Loot category holds an override for `LOOT_ITEM_CREATED_SELF` and has nothing
  under Tradeskill, log in → the override shows on the Tradeskill tab, and
  `/pc get Tradeskill.LOOT_ITEM_CREATED_SELF.format` returns it. Result: pass (owner-marked 2026-10-10)
- **INSTALL-8. The game menu's Logout is not tainted.** Retail. `/console taintLog 1`, then `/reload`
  with only PrettyChat and its libraries enabled. Without opening PrettyChat's settings, open the game
  menu and click Logout (cancel the countdown), then Settings and Macros → no `ADDON_ACTION_FORBIDDEN`
  dialog, and `Logs/taint.log` holds no line naming PrettyChat. Then `/pc config` → General → *Reset
  all settings* → the confirmation shows; click No. **Fail:** a forbidden-action dialog naming
  PrettyChat; a reset popup is being written at load again (PCS-4). `/console taintLog 0`. Result:

## SLASH

- **SLASH-1. Both prefixes and the help index.** `/pc help`, then `/prettychat help` → identical
  output; the header reads `v<version> — slash commands (/prettychat is an alias for /pc)`; fifteen
  commands in this order: `help`, `config`, `skin`, `version`, `list`, `get`, `set`, `reset`, `resetall`,
  `profile`, `test`, `debug`, `diagnostics`, `enable`, `disable`; the `skin` row reads *Choose a skin:
  open the skin picker*. (Re-opened by PC-01 of Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, 2026-10-30: the
  `skin` verb; it passed with fourteen on 2026-10-10.) Result: Owner reported pass, 2026-10-31
- **SLASH-2. Bare `/pc` and an unknown verb.** `/pc`, then `/pc` followed by a few spaces → each opens
  the settings panel on the Ka0s Pretty Chat landing page, as `/pc config` does, and prints no help.
  `/pc bogus` → `unknown command 'bogus'` and then the help index. Result: pass (owner-marked 2026-10-10)
- **SLASH-3. `/pc list`.** → `Available settings`, then nine bracketed group headings and 212 setting
  rows, 222 lines in all: `[General]` first with its four Master controls rows, then its four `window.*`
  rows (`window.fade`, `window.fadeIn`, `window.fadeOut`, `window.toolScale`) and then its eight
  `skin.*` rows (`skin.source`, `skin.skin`, `skin.ignorePanel`, `skin.ignoreFonts`, `skin.font`,
  `skin.texture`, `skin.outline`, `skin.pickerSeen`), then `[Loot]` and the rest in category order, each
  category its `.enabled` row and then an `.enabled` and a `.format` row per string. (Amended by PC-05 of
  the skinning rollout, 2026-10-29: the seven skin rows. Re-opened by PC-01 of
  Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, 2026-10-30: `skin.outline` the eighth; it passed with
  seven on 2026-10-30. Amended by PC-23, 2026-12-14: 178 rows and 188 lines before its fifteen strings.
  Amended by FF-2, 2026-12-15: 208 rows and 218 lines before the three window rows. Amended by
  RV-PC, 2026-12-28: 211 rows and 221 lines before `window.toolScale`.)
  Result: pending (amended 2026-12-15 at FF-2 and 2026-12-28 at RV-PC; passed with 178 rows, owner reported 2026-10-31)
- **SLASH-4. `/pc list <Category>`.** `/pc list loot`, `/pc list LOOT`, `/pc list Loot` → three
  identical Loot listings. `/pc list nope` → `unknown category 'nope'. Valid: General, Loot, Currency, …`.
  Result: pass (owner-marked 2026-10-10)
- **SLASH-5. `/pc list category` and `/pc list formatstring`.** `/pc list category` → `Categories (9)`
  then the nine names in alphabetical order (Currency, Experience, General, Honor, Loot, Misc, Money,
  Reputation, Tradeskill). `/pc list formatstring` → `Format strings (94)` then 94
  `Category.GLOBALNAME` pairs sorted by category and then name, from `Currency.CURRENCY_GAINED` to
  `Tradeskill.TRADESKILL_LOG_THIRDPERSON`. Neither falls through to the unknown-category line, and each
  header's count matches its list. Result: pending (amended 2026-12-14 at PC-23: 79 became 94; passed with 79,
  owner-marked 2026-10-10)
- **SLASH-6. `/pc get` for every row kind.** `/pc get General.enabled`, `/pc get Loot.enabled`,
  `/pc get Loot.LOOT_ITEM_SELF.enabled` → `General.enabled = true`, `Loot.enabled = true` and
  `Loot.LOOT_ITEM_SELF.enabled = true`. `/pc get Loot.LOOT_ITEM_SELF.format` →
  `Loot.LOOT_ITEM_SELF.format = ` and then the format, unquoted, with single pipes
  (`|cffff0000Loot|cffffffff | …`). `/pc get Nope.bogus.path` → `Setting not found: Nope.bogus.path`.
  No Lua error. Result: pass (owner-marked 2026-10-10)
- **SLASH-7. `/pc set` boolean spellings.** `/pc set Loot.enabled` with each of `true`, `false`, `on`,
  `off`, `1`, `0`, `yes`, `no` → each lands and echoes `Loot.enabled = …`. `/pc set Loot.enabled bogus`
  → `Invalid value for Loot.enabled` with `expected true/false/on/off/1/0/yes/no` under it, and the
  value is unchanged. Finish on `/pc set Loot.enabled true`. Result: pass (owner-marked 2026-10-10)
- **SLASH-8. `/pc set` takes a format string.** `/pc set Loot.LOOT_ITEM_SELF.format ||cff00ff00CustomLoot||r %s`,
  then loot an item → the echo confirms it, and the chat line shows `CustomLoot` in green followed by
  the item link. `/pc reset Loot.LOOT_ITEM_SELF.format`. Result: pass (owner-marked 2026-10-10)
- **SLASH-9. A surplus conversion is refused.** `/pc set Loot.LOOT_ITEM_SELF.format Loot: %s %s` (one
  `%s` more than the default) → `Not saved — Loot.LOOT_ITEM_SELF.format asks for [string,string];
  LOOT_ITEM_SELF supplies [string]. …`, then `Invalid value for Loot.LOOT_ITEM_SELF.format` with
  `conversion signature` under it, in place of the echo. `/pc get Loot.LOOT_ITEM_SELF.format` →
  unchanged. On the panel, type a format with an extra conversion into the New box and press Enter →
  refused the same way, and the text stays in the box, orange, until you press Escape. **Fail:** a surplus
  conversion that saves; some write path bypasses `Schema.Set`, and the raise would then land in Blizzard's
  chat handler on every matching message. Result:
- **SLASH-10. Fewer conversions are allowed.** `/pc set Loot.LOOT_ITEM_SELF.format Loot: %s`, loot → it
  saves and the line renders. `/pc set Loot.LOOT_ITEM_SELF.format Loot happened` (no conversion at
  all), loot → it saves and the line reads `Loot happened`; `/pc test formatstring LOOT_ITEM_SELF`
  renders it with no `errored` count in the footer. **Fail:** a refusal here means the gate tests
  equality rather than a positional prefix. `/pc reset Loot.LOOT_ITEM_SELF.format`. Result: pass (owner-marked 2026-10-10)
- **SLASH-11. A blank format is refused.** `/pc config` → Categories → Loot, select any string, clear
  its New box and press Enter → `Not saved — Loot.<GLOBAL>.format: a format can't be blank. Use Reset
  message to restore it.`, and the box stays empty with an orange edge. `/pc test category Loot` → in the
  debug console, that message still prints formatted, not blank. Press Escape in the box → the stored format
  is back. **Fail:** the test line is blank; the cleared box stored `""` (PC-R-02). Result:
- **SLASH-12. A lone `%` is refused.** `/pc config` → Categories → Loot → `LOOT_ITEM_SELF`, type
  `+5% %s` into the New box and press Enter → `Not saved — Loot.LOOT_ITEM_SELF.format: a lone % is not a
  conversion; write %% for a literal percent sign.`, and the text stays in the box, orange; press Escape. Repeat
  with `/pc set Loot.LOOT_ITEM_SELF.format Loot 100%` → the same refusal. Then set `100%% %s`, loot an
  item → it saves and the chat line reads `100% ` followed by the item link. `/pc reset
  Loot.LOOT_ITEM_SELF.format`. Repeat the first step on WoW Forever. **Fail:** a format with a lone `%`
  that saves; the matching chat line then raises inside Blizzard's chat handler (PCS-2). Result:

## PANEL

- **PANEL-1. The landing page.** `/pc config` → Ka0s Pretty Chat selected in the left list and its
  landing page shown, headed `Ka0s Pretty Chat` with no breadcrumb. The logo sits top left (not blank,
  not a checkerboard), then the tagline **Prettier chat messages** (the TOC's `## Notes:`), then every
  slash command, `profile` included. Each command row has single spaces around the em dash, no color
  on the dash and a white description. **Fail:** a missing-texture box means the `.tga` was not
  packaged or `LOGO_PATH` in `settings/Panel.lua` drifted; a missing tagline means a file-scope TOC
  read missed the Env seam. Result: pass (owner-marked 2026-10-10)
- **PANEL-2. The tree expands itself.** With the AddOns list collapsed, `/pc config` → the rail shows
  General, Categories, then Profiles last, without a click on the arrow. The eight message categories
  are tabs on the Categories page and do not appear in the rail. **Fail:** a collapsed tree; a patch
  renamed `GetCategoryList` / `GetCategoryEntry` / `SetExpanded` and the `pcall` hides it
  ([`LIBKA0S-04`](https://github.com/tusharsaxena/PrettyChat/issues/9)). Result: pass (owner-marked 2026-10-10)
- **PANEL-3. The sub-page header.** Open each sub-page → `Ka0s Pretty Chat ▸ General`,
  `Ka0s Pretty Chat ▸ Categories`, `Ka0s Pretty Chat ▸ Profiles`, the separator a small gold arrow
  texture, and under the title a divider in the same gold. **Fail:** raw
  `|A:common-icon-forwardarrow:16:16|a` text or a missing-texture box means the atlas was retired; the
  fix is `BREADCRUMB_SEP` upstream in LibKa0s, never the vendored copy. Result: pass (owner-marked 2026-10-10)
- **PANEL-4. Blizzard fonts only.** On any sub-page → the title in the large gold options font
  (`GameFontNormalHuge`), descriptions and headings in normal Blizzard fonts, no custom typeface
  anywhere on the panel and no raw `|A…|a` text. Result: pass (owner-marked 2026-10-10)
- **PANEL-5. The scrollbar gutter.** Visit every page, short or long → the scrollbar gutter is reserved
  on each, with the bar grayed and inert where the content fits, and the Defaults button sits top right
  at the same inset on every page that has one. Result: pass (owner-marked 2026-10-10)
- **PANEL-6. The landing logo stays on its own page.** With another addon's AceGUI panel loaded, open
  the landing page, page to the other addon's settings without closing the window, and go back and
  forth three or four times through every page of both. Close, `/reload`, repeat once → the logo is on
  PrettyChat's landing page and nowhere else, with no ghost image and no unexplained 300px gap on any
  page of either addon. **Fail:** the landing body is drawing its own logo again instead of
  `H.BuildLandingPage`, or the library's `OnRelease` is no longer set (AceGUI pools that frame across
  every addon). Result: pass (owner-marked 2026-10-10)
- **PANEL-7. The General page.** Open General → three tabs, **Master controls**, **Window** and then **Skin** (PANEL-30
  covers the second, SKIN-2 the third), in the same band and art as the Categories strip, and on Master controls: *Enable PrettyChat · General visibility*, then *Debug
  console · Minimap button* on one line (the frameless packing, LibKa0s v1.77.0), then **Test messages** · **Reset all settings** on one row with Test messages on the
  left. The paired controls sit at a true 50/50, and nothing but the strip is above them. **Fail:** no
  strip; a tab named `General`; Test messages or Reset missing; the button reading a bare **Test**; Test messages and Reset on separate rows; the Skin tab
  missing or not last. (Amended by PC-05 of the skinning rollout, 2026-10-29: the Skin tab; by FF-2, 2026-12-15: the Window tab.) Result: pass (owner-marked 2026-12-16)
- **PANEL-8. The Categories tab strip.** Open Categories → eight tabs in the order Loot, Currency,
  Money, Reputation, Experience, Honor, Tradeskill, Discoveries (the order `/pc list` and `/pc test` print,
  where the last one is Misc).
  The selected tab reads as attached to the page and does not highlight on hover; the others do. Click
  Currency, Discoveries, Currency → the body swaps to that category's Enable row, string list and editor, with
  no flicker of the previous tab's rows. Narrow the Settings window until the strip wraps → two flush
  rows, and the first control sits below the whole strip. **Fail:** every tab on its own row, or a
  second copy of a category's controls under the first. Result: pass (owner-marked 2026-10-10)
- **PANEL-9. The tab strip survives pooling.** On Categories cycle every tab three times, ending on
  the first, watching the label (the tab's own), the selection (the tab you pressed) and the band
  height (it does not move). Esc, reopen `/pc config` and walk the strip once more. **Fail:** a label
  carried over, a highlight on the wrong button, a body under the wrong tab, or a band that changes
  height; each is the library's pool handing back a frame it did not finish dressing. Result: pass (owner-marked 2026-10-10)
- **PANEL-10. The Categories gate notice (PC-20, issue #20).** With *Enable PrettyChat* on and *General
  visibility* **Always**, open Categories → no line above *Enable Loot* on any tab: the tab strip, then the
  checkbox. Then, one gate at a time, from the General page's **Master controls** tab, opening Categories
  after each and walking a few tabs → the first thing on every tab, above *Enable Loot*, is one orange line:
  untick *Enable PrettyChat* → "Messages are not rewritten while Enable PrettyChat is off (General > Master
  controls)."; tick it again and set *General visibility* to **Never** → "Messages are not rewritten while
  General visibility is Never (General > Master controls)."; **Only in combat** → "Messages are rewritten
  only in combat, because General visibility is Only in combat (General > Master controls)."; **Only out
  of combat** → "...only out of combat, because General visibility is Only out of combat (General > Master
  controls)."; back to **Always** → the line is gone. With both gates closed (Enable off and Never) → the
  Enable line alone. The line stands one row gap off *Enable Loot*, and the string box below grows into the
  room when the line goes. On **Only in combat**, enter and leave combat with the page open → the line stays
  as it is (it reports the setting, not the combat state). On a non-default skin with **Ignore settings
  panel** unticked → still orange. Hover *Enable Loot* → its tooltip ends "Needs Enable PrettyChat (General
  > Master controls)."; hover the editor's *Rewrite this message* → "Needs Enable Loot."; hover *New* →
  "Needs Rewrite this message.". **Fail:** a line while both gates are open, a gray line, two lines, a
  combat mode worded as off, or a line that needs a tab click to appear. Result: pass (owner-marked 2026-12-16)
- **PANEL-11. The string list.** Categories ▸ Loot → below *Enable Loot*, a bordered two-pane box
  (AceGUI's `TreeGroup`, as in any AceConfig window). The 200px left pane lists 17 entries by friendly
  name in the curated order PANEL-23 spells out, and the selected one carries a highlight bar. The right pane holds one editor
  with no heading. Click through several entries → the editor swaps, the highlight follows and the
  page does not shift. **Fail:** a wrapping strip of buttons; a bare column of colored text with no
  box; the longest label clipped (AceGUI's 175px default came back); a heading repeating the entry's
  name. Result: pass (owner, 2026-10-24)
- **PANEL-12. The box fills the page.** On a fresh login open Categories before any other page → the
  box takes about 90% of the space under the Enable row, with a margin at the bottom. Drag the Settings
  window's edge → both panes follow, and the tree's scrollbar comes and goes with the height. **Fail:**
  a box stuck near 260px with the page empty below it (the next-frame fit is not running, or
  `SetAutoAdjustHeight(false)` was dropped), or an editor clipped at the bottom. Result: pass (owner-marked 2026-10-10)
- **PANEL-13. Long lists and the remembered string.** Open Experience (twenty entries) → one column,
  and the tree pane scrolls itself rather than growing the page. Pick a string there, go to Loot → the
  Loot string you left is selected. Close and reopen the panel → every category is back on its first
  string (the pointer is session-only by design). Result: pass (owner-marked 2026-10-10)
- **PANEL-14. The editor layout.** Pick any string → `[Rewrite this message]` beside the gray
  `GLOBALNAME` caption (half the pane each), then **Original** (disabled), **New** and **Preview** (disabled), each
  full pane width with its label above, then **Reset message** on its own row at 40% of the pane. **Fail:**
  format boxes narrower than the pane. Result: pass (owner, 2026-10-24)
- **PANEL-15. The Preview renders color.** Loot ▸ `LOOT_ITEM_SELF`, read Preview → colored text (red
  `Loot`, green `You`), not raw `|cffff0000Loot|r`. **Fail:** raw escape codes; `InputBoxTemplate`'s
  color handling changed and the Preview needs a label-in-a-frame fallback. Result: pass (owner-marked 2026-10-10)
- **PANEL-16. Enter commits, and the row's switch acts at once.** In `LOOT_ITEM_SELF`'s New box add a
  word at the front and press Enter → the Preview re-renders with the new format, and the next item you
  loot uses it. Untick the row's **Rewrite this message** and loot again → that line is Blizzard's own
  `You receive loot: …` at once, with no `/reload`. Tick it again and loot → your edited format is
  back. Press the row's **Reset message**. **Fail:** the looted line keeps PrettyChat's format after the untick
  until a `/reload`, or the edit is gone after the re-tick. Result: pass (owner, 2026-10-24)
- **PANEL-17. The pipe convention.** Read `LOOT_ITEM_SELF`'s New box → color codes show doubled pipes
  (`||cffff0000`). `/pc get Loot.LOOT_ITEM_SELF.format` → single pipes (`|cffff0000`), the stored form.
  Result: pass (owner-marked 2026-10-10)
- **PANEL-18. A disabled category grays its strings.** On Loot untick *Enable Loot* → the string's
  *Rewrite this message* checkbox and New box are disabled, Original stays disabled, and *Reset
  message* stays clickable. Tick it
  again. Result: pass (owner, 2026-10-24)
- **PANEL-19. A master change reaches every tab.** Leave Categories ▸ Loot open and
  `/pc set General.enabled false` → the Loot tab grays without a click, and every tab you then click is
  already gray. `/pc set General.enabled true` → the visible tab is live again, and so is each tab you
  visit after. Result: pass (owner-marked 2026-10-10)
- **PANEL-20. A slash write reaches the open panel.** Leave Loot ▸ `LOOT_ITEM_SELF` open and
  `/pc set Loot.LOOT_ITEM_SELF.enabled false` → its *Rewrite this message* checkbox unticks and New is disabled
  without a reopen. Set it back to `true`. Result: pass (owner, 2026-10-24)
- **PANEL-21. A panel write reaches the CLI.** Change a value on the panel and press Enter, then
  `/pc get` its path → the new value. Result: pass (owner-marked 2026-10-10)
- **PANEL-22. The panel still opens with the folder name on its descriptor.** `settings/OptionsSetup.lua`
  now passes `addonName` to the Options library (LibKa0s#42). PrettyChat draws no help marks, so nothing
  should look different. `/pc debug on`, `/reload` → no Lua error on load. `/pc config`, then open every
  page: the landing page, General, each Categories tab and Profiles → each renders as before. The debug
  console shows no `[Cfg] help art:` line. **Fail:** a Lua error, a page that is blank or laid out
  differently, or a `help art:` line. `/pc debug off`. Result: pass (owner-marked 2026-10-10)
- **PANEL-23. The curated string list, and its hover (item 020).** Categories ▸ Loot → the list reads
  *Item Looted (Self)*, *Item Looted Multiple (Self)*, *Item Looted (Other)*, *Item Looted Multiple
  (Other)*, then the same four for *Item Pushed* and *Bonus Roll*, then *Battle Pet Loot*,
  *Disenchant Credit*, *Item Refund*, *Item Refund (Multiple)*, *Currency Refund*. Money opens on
  *Money Looted (Self)* and ends on *Money Gained (Quest Reward)*, *Money Gained (Generic)*; Honor opens
  on *Honor Gain*; Tradeskill reads *Created Item* (Self, then Other), *Tradeskill Log* (Self, then
  Other), *Open Lock* (Self, then Other). Experience shows *XP Gain (Kill, No Bonus)* and *XP Gain (No
  Source)* (each with Group and Raid) and ends on *XP Loss*, with no *First Person* or *Unnamed* label
  left. `/pc test category Loot` → the console's `Name:` lines come in the same order as the list.
  Hover a list entry → **one** tooltip: the entry's label as the title, its `GLOBALNAME` in gray, and
  Blizzard's original rendered with sample values; move off it → the tooltip goes. Then the settings
  check: change one string's New format and untick another's checkbox, `/reload`, reopen → both
  changes are still there, and `/pc get` on each path answers the same as before the update. **Fail:**
  two tooltips stacked (AceGUI's own hover came back), a hover with no rendered line, a list in
  global-name order, or a setting lost or reset by the update. Result: pass (owner, 2026-10-24)
- **PANEL-24. The Categories page's words (item 020).** Categories → hover each of the eight tabs → each
  shows its name and one sentence of what it covers (Loot points at Tradeskill for crafted items,
  Currency at Loot for refunds, Experience at Discoveries, Tradeskill opens "Professions:"); the tab labels
  are Loot, Currency, Money, Reputation, Experience, Honor, Tradeskill, Discoveries. Hover *Enable Loot*
  → "Rewrite Loot messages. While it is off, every Loot message uses Blizzard's original wording, whatever the
  switches below say. Default: on." and the row it needs. Pick Experience ▸ *XP Gain (No Source, Group)*, whose global
  `COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED_GROUP` is the longest → *Rewrite this message* and the gray
  global share one line with neither wrapped nor clipped; record the window width you checked at.
  Hover each control in the editor → the tooltip titles read *Rewrite this message*, *Original*,
  *New*, *Preview* and *Reset message*, the same as the controls, and New's body says "Your format for
  this message", Preview's "Your rewritten format". Clear New and press Enter → the refusal ends "Use Reset message to restore it."
  Then the settings check: `/reload`, and every value you set before the update still reads the same
  on the page and in `/pc get`. **Fail:** a wrapped or clipped first line, a tooltip title that differs
  from its control, a tab without a tooltip, or a setting lost or moved. Result: pass (owner, 2026-10-24)
- **PANEL-25. The General page after item 020.** Open General → the sidebar entry and the page title
  both read **General**, and the page is the Master controls tab PANEL-7 describes. Hover the header
  **Defaults** and then **Reset all settings** → the two tooltips read the same sentence, word for word.
  Then the settings check: note *Enable PrettyChat*, *General visibility* and *Minimap button*, `/reload`
  → all three read the same. **Fail:** a different tooltip on the two reset controls, a blank title,
  or a value that did not survive the reload. Result: pass (owner, 2026-10-24)
- **PANEL-26. The tree fit rides the addon's own watcher.** On a fresh login open Categories → the
  box fills about 90% of the space under the Enable row, as PANEL-12. Drag the Settings window's edge
  taller and shorter → the box follows each time. Then open another addon's options page that uses an
  AceGUI scroll frame, drag its window edge, and come back → no Lua error, and PrettyChat's box still
  follows a resize. **Fail:** the box stops following the window edge (the watcher is not sized with
  the scroll), or an error naming `fitTree` (PCS-11). Result:
- **PANEL-27. The gate notice follows a slash write, open or hidden (PC-20, issue #20).** Leave Categories
  ▸ Loot open with both gates open, and `/pc set General.visibility never` → the orange line appears at the
  top of the open page without a click, and the editor still shows the string you had selected.
  `/pc set General.visibility always` → it goes. Now open General (so Categories is hidden),
  `/pc disable`, then open Categories → the Enable line is there on first sight. `/pc enable` and switch to a
  profile whose visibility is **Only out of combat**, then open Categories → that profile's line. Showing
  the debug console with `/pc debug` and closing it with its × while Categories is open redraws nothing (the selected string and the list's
  scroll stay put). **Fail:** a line that is stale until a tab click or `/reload`, a Lua error, or the
  page jumping back to the first string after a write that moved no gate. Result: pass (owner-marked 2026-12-16)
- **PANEL-28. A disabled category's tab is grayed (PC-21, issue #21).** On both clients, open Categories ▸ Loot
  with every category on → all eight tabs read plain. Select the second string in the list, then uncheck
  **Enable Loot** → the Loot tab's label grays at once, Loot stays the selected tab (raised and brighter than
  a grayed unselected tab, never looking unselected), the same string stays selected in the list, and no tab
  moves or rewraps. Check it again → the tab is plain. With the page open, `/pc set Honor.enabled false` →
  Honor's tab grays without a click; `/pc reset Honor` → plain again. Open General (Categories hidden),
  `/pc set Misc.enabled false`, then open Categories → Discoveries (the Misc category) is gray on first sight. Switch to a skin other
  than Ka0s Default and back: the grayed tab stays gray under each. Editing a format or toggling **Rewrite
  this message** redraws nothing (the list's scroll stays put). **Fail:** a tab that stays plain until a tab
  click or `/reload`, a selected disabled tab that looks unselected, tabs shifting width, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **PANEL-29. Test this category beside Enable (PC-22, issue #22).** On both clients, open Categories ▸ Loot →
  the first line holds *Enable Loot* in the left half and a **Test this category** button in the right half,
  on one line, with the button's right edge clear of the scroll bar. Walk every tab → *Enable Reputation* and
  *Enable Experience* read in full, not cut off. Hover the button → title *Test this category*, and a body
  naming Loot, the debug console, `/pc test category Loot`, and that with Enable Loot off its messages are
  marked inactive. Click it → the debug console opens with a `/pc test category Loot` header and only the
  Loot block, and chat gets the one `test: N lines written ...` pointer. Untick *Enable Loot* → the button
  stays live; click it → under `Category: Loot` the line `(Enable Loot is off — these formats aren't being
  applied to live chat)`, then every Loot string still rendered. Tick it again. `/pc disable` → the button
  grays; `/pc enable` → it is live again. Switch to a skin other than Ka0s Default → the button wears the
  skin like *Reset message* below it. **Fail:** the button on a line of its own, a clipped label or button,
  a report for another category or for all of them, a button grayed while only the category is off, or a
  Lua error. Result: pass (owner-marked 2026-12-16)
- **PANEL-30. The Window tab (FF-2, LibKa0s#98).** On both clients, open General → the strip reads
  **Master controls**, **Window**, **Skin**, in that order. Click **Window** → the fade's three rows (the fourth, Tool window scale, is PANEL-33's): *Fade windows and
  displays* (ticked), *Fade-in duration (s)* and *Fade-out duration (s)*, each slider at 0.2, running 0 to 1 in
  0.05 steps. Hover each → a tooltip that says what it does (0 shows or hides at once). Untick the fade → both
  sliders gray out; tick it → they come back. Drag *Fade-in duration (s)* to 0.5 → `/pc get window.fadeIn`
  prints 0.5; `/reload` → still 0.5, still on the Window tab's slider. Switch to another profile on the Profiles
  page → the new profile's values show; switch back. Header **Defaults** on General, or *Reset all settings*,
  accepted → all three back to on, 0.2, 0.2. **Fail:** the tab missing or out of order, a row missing or worded
  differently, sliders that stay live while the fade is off, a value lost on `/reload`, or a Lua error.
  Result: pass (owner-marked 2026-12-16)
- **PANEL-31. A string select redraws the editor alone (PL-R-PrettyChat CACHE + GC).** On both clients, open
  Categories ▸ **Experience**, scroll its list down so the first rows are out of view, and click a string near
  the bottom → the highlight moves to it, the editor shows that string's GLOBALNAME, Original, New and Preview,
  and **the list keeps its scroll position** (it is no longer rebuilt). Click through five strings quickly →
  no flicker of the tab strip or the *Enable Experience* row above. Tick *Rewrite this message* off and on and
  type a new format with Enter on the selected string → `/pc get Experience.<GLOBALNAME>.format` reads it, and
  the Preview follows. Pick a skin other than Ka0s Default, then select another string → the new editor wears
  the skin. Hover a list entry → its tooltip, as before. **Fail:** the list jumping back to the top, a write
  landing on the previously selected string, an unskinned editor, two editors in the pane, or a Lua error.
  Result: owner reported pass (2026-12-25)
- **PANEL-32. The Categories page's [TIMING] lines (PL-R-PrettyChat review).** On both clients, `/reload`,
  `/pc debug on`, then open Settings ▸ Categories → the console shows `[TIMING] categories:<tab> (first): … ms`;
  click **Money** → `[TIMING] categories:Money: … ms`; select another string in the list →
  `[TIMING] categories:select: … ms`. Write the three figures in the Result: the first should read under 50 ms,
  the other two under 16 ms (a line ending `(over the … ms budget)` is a finding). `/pc debug off`, then click a
  tab → no new `[TIMING]` line. **Fail:** a line missing with logging on, a line with logging off, or a Lua error.
  Result: owner reported pass (2026-12-25)
- **PANEL-33. Tool window scale (RV-PC, LibKa0s#167).** On both clients: Settings → Ka0s Pretty Chat → General →
  Window → a fourth row, **Tool window scale**, 0.5 to 2, at 1. Set it to 1.5 with the debug console open (`/pc
  debug`) → the console grows around its own center. Open the copy window (the console's **Copy**)
  and the skin picker (`/pc skin`) → all are larger, and each opens where it did
  before. `/pc get window.toolScale` prints the value. Fold the console → its title bar stays put. Set the row
  back to 1 → every open one returns to its size. At scale 2, on the smallest screen you use, the console's
  title bar and close mark can still be reached; drag it, `/reload`, open it → it is on screen. **Fail:** a
  window that jumps, one that opens somewhere else or off screen, a close mark out of reach, or a Lua error.
  Result: pass (owner-marked 2026-12-29)
- **PANEL-34. A composed row's tooltip says its default (RV-PC, LibKa0s#168).** On both clients: Hover three
  rows the library composes: General → Master controls → Enable PrettyChat ("Default: on."), General → Window →
  Fade-in duration ("Default: 0.2 seconds.") and Tool window scale ("Default: 1."). Each tooltip gives the
  default once, and before any "Needs ..." line. **Fail:** no default, the default twice, or a Lua error.
  Result: pass (owner-marked 2026-12-29)
- **PANEL-35. Tool window scale names this addon's windows (R2-PC, LibKa0s#179).** On both clients: General →
  Window → hover **Tool window scale** → "Scales this addon's debug console, copy and skin picker windows.",
  then "Default: 1.". Open each: `/pc debug`, the console's **Copy** and `/pc skin`. **Fail:** an export,
  simulator, performance or icon window named, Master scale named, one of the three missing, or a Lua error.
  Result:
- **PANEL-36. New is a save box (SB-PC, LibKa0s v1.151.0).** Both clients. Categories → Loot →
  `LOOT_ITEM_SELF`: New reads the stored format with a plain edge, a check mark and **Saved** inside its right end;
  Original and Preview have no button. Add a word at the front → orange edge, lit **Save**, the Preview unchanged. Click
  elsewhere, pick another message and come back, close and open the window → the text is still there, still orange.
  Press **Escape** → the stored format is back. Change it and press **Enter** → green edge for two seconds, then
  **Saved**, and the Preview follows. Change it again and click **Save** → the same. Type a space at the very
  end → orange; save it → **Saved**, and the space is still there. Clear the box and press **Enter** → the refusal in
  chat, the box still empty and orange. Click **Reset message** → the default is back, not orange. Untick
  **Rewrite this message** → the box and its button are grayed out, and a click on the button does nothing.
  **Fail:** a format stored or lost by clicking away, a state whose edge and word disagree, the button over the text,
  or a Lua error. Result:
- **PANEL-37. Unsaved text through a redraw and a profile switch (SB-PC, LibKa0s v1.151.0).** Both clients.
  Type in New on two Loot messages and save neither. `/pc set Money.enabled false`, which draws the page again → both
  texts are still in their own boxes, orange, and no other message shows either. Set it back to `true`. Switch to
  another profile on the Profiles page and return to Categories → no box is orange, and each reads what that profile
  stores. Switch back → the same. Type again, then use **Reset Profile** on a spare profile → the text is gone. Type
  again and accept the page's header **Defaults** → gone. Type again and `/reload` → gone. **Fail:** text
  shown on another message or carried into another profile, or a Lua error. Result:
- **PANEL-38. What Test messages and General visibility say (settings review 2026-12-30, D-2).** Both clients.
  General → Master controls: hover **Test messages** → "Write a sample of every message this addon covers to
  the debug console, switched on or not, ...". Turn *Enable Loot* off on the Categories page and click **Test
  messages** → the Loot messages are still in the report; turn it on again. Hover **General visibility** →
  "When this addon's display is shown at all. This addon has no display: here it sets when messages are
  rewritten. Default: Always.". **Fail:** the word *active* in the first, the note missing or after the
  default, or a Lua error. Result:
- **PANEL-39. The category tabs' tooltips, and Enable grayed with the addon (settings review 2026-12-30,
  D-3).** Both clients. Categories → Loot, hover each: **Enable Loot** and **Rewrite this message** each say
  "Default: on." before their "Needs ..." ending; **New** says "Press Enter or click Save to store it." and "Default:
  PrettyChat's own format."; **Reset message** says it puts the message back to PrettyChat's own format and
  ticks **Rewrite this message** again; **Test this category** says *message* and *messages*, never *string*; the page's
  **Defaults** opens "Restore every Categories setting on this profile to its default". Untick **Rewrite this
  message**, click **Reset message** → it is ticked again. On General turn **Enable PrettyChat** off, go back → *Enable Loot* is
  gray with the editor under it, on every tab. `/pc set Loot.enabled false` → the box unticks and stays gray; set
  it back to `true`. Turn **Enable PrettyChat** on → the box is live again. With the addon on and only *Enable Loot* off,
  the box stays live. **Fail:** a gray box while the addon is on, a live one while it is off, a tooltip too long
  to read, or a Lua error. Result:
- **PANEL-40. The Misc tab reads Discoveries (settings review 2026-12-30, D-4).** Both clients. Before you
  update, untick **Enable Misc** and give *Zone Explored* a format of your own. After: Categories → the last
  tab reads **Discoveries**, on one line, with that switch still off, now **Enable Discoveries**, and your
  format still there. Hover the tab → its text ends "In commands this category is called Misc."; hover
  **Experience** → "... are under Discoveries."; hover **Rewrite this message** on the last tab → "Needs Enable
  Discoveries.". Click **Test this category** there → the console's header reads *Category: Misc*, and the line
  under it says *Enable Discoveries* is off. `/pc set Misc.enabled true` → the box ticks and the tab is no longer gray.
  `/pc list misc` and `/pc test category Misc` still work. **Fail:** *Misc* on the tab or its switch, a setting
  lost by the rename, or a Lua error. Result:

## PROFILE

- **PROFILE-1. The Profiles page.** Settings ▸ AddOns ▸ Ka0s Pretty Chat ▸ Profiles → last in the rail,
  under the breadcrumb header, with no Defaults button and no tab strip. AceDB's profile controls are
  drawn inside the page, not in a floating window: the current profile (`Default`), New, Existing
  Profiles, Copy From, Delete a Profile and Reset Profile. Result: pass (owner-marked 2026-10-10)
- **PROFILE-2. A new profile starts from defaults.** On `Default` set a custom `LOOT_ITEM_SELF` format
  and untick *Enable Loot*. On the Profiles page type `Alt` into New and press Enter → at once, with no
  `/reload`, looted items use PrettyChat's default format and Categories ▸ Loot shows Enable ticked and
  the default text. Choose `Default` under Existing Profiles → the custom format and the unticked
  Enable are back. Keep `Alt` for PROFILE-3 to 10. Result: pass (owner-marked 2026-10-10)
- **PROFILE-3. Enable is per profile.** Choose `Alt` and untick *Enable PrettyChat* → chat goes back to
  Blizzard's wording. Choose `Default` → formatted again. Choose `Alt` → Blizzard's wording. Tick it on
  `Alt` and choose `Default`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-4. One debug line per profile act.** `/pc debug on`, open the console. Switch profile on the
  page → exactly one `[Profile] switched to '<name>' → applied N restored M` line (DIAG-36 checks the name). Create `Scratch`, and on it use
  Copy From ▸ `Default` → exactly one `[Set] copied profile 'Default' → 'Scratch'` line. Press Reset
  Profile → exactly one `[Set] reset profile 'Scratch' to defaults` line. `/pc resetall` → exactly one
  `[Set] reset profile 'Scratch' to defaults (N rows)` line. Choose `Default`, delete `Scratch`,
  `/pc debug off`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-5. `/pc profile` lists.** With `Default` and `Alt` present, `/pc profile` → a `Profiles`
  header, one row per profile sorted without regard to case with the current one suffixed
  `(current)`, then `/pc profile <name> switches profile`. No line ends in a colon. Result: pass (owner-marked 2026-10-10)
- **PROFILE-6. `/pc profile <name>` switches.** On `Alt` give `LOOT_ITEM_SELF` a visibly different
  format, then choose `Default`. With Categories ▸ Loot ▸ `LOOT_ITEM_SELF` open, `/pc profile Alt` →
  `Switched to profile 'Alt'.`; the New box shows `Alt`'s format without a reopen, and the next loot
  line uses it, exactly as choosing `Alt` on the page does. `/pc profile Alt` again →
  `Already on profile 'Alt'.` and nothing changes. The Profiles page shows `Alt` as current.
  `/pc profile Default` to go back. Result: pass (owner-marked 2026-10-10)
- **PROFILE-7. An unknown name is refused, never created.** `/pc profile Nope` →
  `No profile named 'Nope'.` then the list, and Existing Profiles on the page has no `Nope`.
  `/pc profile alt` → refused the same way, with `Did you mean 'Alt'?` before the list (names are
  case-sensitive). Result: pass (owner-marked 2026-10-10)
- **PROFILE-8. Quotes and spaces.** Create `My Alt` on the page and choose `Default`.
  `/pc profile "My Alt"` → switched to `My Alt`. `/pc profile 'Default'` → switched back. Delete
  `My Alt`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-9. The verb answers while disabled.** On `Default`, `/pc disable`. `/pc profile` → the list,
  not the disabled line. `/pc profile Alt` → switched, and looted items are formatted again (`Alt` is
  enabled, so the addon comes back up). `/pc profile Default` → stood down again. `/pc enable`.
  Result: pass (owner-marked 2026-10-10)
- **PROFILE-10. No switch in combat.** Pull the training dummy. `/pc profile Alt` →
  `Can't switch profiles in combat.` and the profile does not change. `/pc profile` → the list still
  prints. Leave combat and delete `Alt`. Result: pass (owner-marked 2026-10-10)

## STATE

- **STATE-1. Disabling restores every original.** With a custom `LOOT_ITEM_SELF` format set,
  `/pc disable` (the same write as `/pc set General.enabled false`) → the echo
  `General.enabled = false`, in the shape `/pc set` uses. Loot an item and gain XP → both lines are
  Blizzard's wording. `/pc enable` → formatting returns and the custom format is still there. Result: pass (owner-marked 2026-10-10)
- **STATE-2. The verbs are the checkbox.** After `/pc disable`, open General → *Enable PrettyChat* is
  unticked. Tick it → formatting returns at once, as after `/pc enable`, and nothing prints to chat
  (the `General.enabled = true` echo belongs to the verbs; the panel writes through the schema).
  Result: pass (owner-marked 2026-10-10)
- **STATE-3. Settings verbs answer while disabled.** `/pc disable`, then `/pc`, `/pc help`,
  `/pc version`, `/pc get General.visibility`, `/pc list Loot`, `/pc set Loot.enabled true`,
  `/pc reset Loot.enabled` → each answers as it does when enabled (bare `/pc` opens the panel), and the
  minimap button is still there. `/pc enable`. **Fail:** any of these going quiet makes the switch
  one-way, reachable only through the panel. Result: pass (owner-marked 2026-10-10)
- **STATE-4. `/pc test` is refused while disabled.** `/pc disable`, `/pc test` → exactly one line,
  `Ka0s Pretty Chat is disabled — enable it with /pc enable` with the command in gold, and nothing is
  written to the console. `/pc enable`. **Fail:** the console opens and fills after the refusal.
  Result: pass (owner-marked 2026-10-10)
- **STATE-5. Disabled means not running.** Set *General visibility* to *Only out of combat*,
  `/pc debug on`, and `/dump PrettyChatCombatWatcher:IsEventRegistered("PLAYER_REGEN_DISABLED")` →
  `true`. `/pc disable`, dump again → `false`. Enter and leave combat twice → no `[Visibility]` line in
  the console and no change in chat wording. `/pc enable`, dump → `true`. **Fail:** `true` while
  disabled means a draw gate, not a stand-down. Result: pass (owner-marked 2026-10-10)
- **STATE-6. Re-enabling reads the current setting.** `/pc disable`, set *General visibility* to *Only
  in combat*, `/pc enable` → out of combat loot is Blizzard's wording, in combat it is PrettyChat's.
  **Fail:** the watcher armed for the mode you left (the stand-up replayed a snapshot). Set it back to
  *Always*. Result: pass (owner-marked 2026-10-10)
- **STATE-7. A stand-down cancels the skin notice's combat retry.** Retail. With the account's skin
  notice pending (`/run PrettyChatDB.global.skinNotice = nil`, then `/reload` while in combat on a
  training dummy, with no other Ka0s addon enabled), stay in combat, `/pc disable`, then leave combat
  and wait ten seconds → no skin picker shows, no Lua error, and `/dump PrettyChatDB.global.skinNotice`
  still prints `nil`. `/pc enable`. **Fail:** the picker shows, or the dump prints a number; the retry
  outlived the stand-down and recorded the notice on a disabled addon (PCS-1; since PCS-25 the retry
  is the library's `O.SkinNoticeArm`). Result: owner reported pass (2026-12-25)
- **STATE-8. The skin notice waits out combat and shows once (PCS-25).** Retail. With the account's skin
  notice pending (`/run PrettyChatDB.global.skinNotice = nil`, then `/reload` while in combat on a
  training dummy, with no other Ka0s addon enabled), stay in combat about fifteen seconds → no picker
  shows and no Lua error. Leave combat → within about five seconds the skin picker shows, once, and
  `/dump PrettyChatDB.global.skinNotice` prints a number. Close it and wait another ten seconds → it
  does not come back. **Fail:** the picker shows in combat, never shows after combat, or shows twice;
  the library's retry (LibKa0s v1.129.0) is not asking as the hand-rolled one did. Result: owner reported pass (2026-12-25)

## COMBAT

- **COMBAT-1. `/pc config` is refused in combat.** In combat, `/pc config`, then
  `/run LibStub("AceAddon-3.0"):GetAddon("PrettyChat"):OpenConfig()` → both print the gray
  `cannot open settings during combat — Blizzard's category-switch is protected` and open nothing.
  Leave combat → `/pc config` works. Result: pass (owner-marked 2026-10-10)
- **COMBAT-2. A page opened from the sidebar in combat is covered.** In combat, open the Settings window
  from the game menu and click Ka0s Pretty Chat in the AddOns list → the window stays open; the page
  shows a dim cover reading *Settings are locked during combat.*, nothing under it can be clicked or
  scrolled, and chat gets one gray `settings are locked during combat — changes are refused until it
  ends` (clicking General as well adds no second line). No `ADDON_ACTION_BLOCKED` or taint error. Drop
  combat → the cover goes and the page draws from current state without a reopen. Result: pass (owner-marked 2026-10-10)
- **COMBAT-3. The minimap button in combat.** In combat, left-click the minimap button → the same gray
  refusal as COMBAT-1, and nothing opens. Result: pass (owner-marked 2026-10-10)
- **COMBAT-4. Diagnostics in combat.** In combat, `/pc diagnostics` → no Lua error, and the report's
  identity header reads `InCombatLockdown=true`. Result: pass (owner-marked 2026-10-10)

## OVR

- **OVR-1. A category off.** `/pc set Loot.enabled false`, then loot an item and gain XP → the loot line
  is Blizzard's, the XP line PrettyChat's. `/pc set Loot.enabled true` → loot formatting returns.
  Result: pass (owner-marked 2026-10-10)
- **OVR-2. One string off.** `/pc set Loot.LOOT_ITEM_SELF.enabled false`, then loot an item yourself and
  watch a group member loot one → `LOOT_ITEM_SELF` is Blizzard's wording while `LOOT_ITEM` is still
  PrettyChat's. Set it back to `true` → formatted again. Result: pass (owner-marked 2026-10-10)
- **OVR-3. The layers: addon over category over string.** Turn the master off with the category and
  string on → every line is Blizzard's. Master on, one string off → that string is Blizzard's, the rest
  formatted. Everything on → every line formatted. Result: pass (owner-marked 2026-10-10)
- **OVR-4. General visibility, Always and Never.** On *Always*, loot → PrettyChat's line. Set *Never*
  → the next loot line and every other category's are Blizzard's, with no `/reload`, and
  `/pc get General.visibility` reads `never`. Set *Always*. Result: pass (owner-marked 2026-10-10)
- **OVR-5. Only in combat.** Set *Only in combat*. Out of combat, loot → Blizzard's. In combat (open a
  container from your bags) → PrettyChat's. Drop combat, loot → Blizzard's again; each flip happens
  live at the combat boundary. Set *Always*. Result: pass (owner-marked 2026-10-10)
- **OVR-6. Only out of combat.** Set *Only out of combat* and repeat OVR-5 → the reverse: PrettyChat's
  out of combat, Blizzard's in combat. **Fail:** a combat mode that only takes effect after a
  `/reload` (`SyncCombatWatch` never armed, or its events went on the wrong frame). Set *Always*.
  Result: pass (owner-marked 2026-10-10)
- **OVR-7. `LOOT_ITEM_CREATED_SELF` lives under Tradeskill only.** Give
  `Tradeskill.LOOT_ITEM_CREATED_SELF.format` a visible custom format and create an item → the chat line
  uses it. `/pc test category Tradeskill` lists `LOOT_ITEM_CREATED_SELF` once, `/pc test category Loot`
  does not list it, and the Loot tab has no entry for it. Its Enable tooltip on Tradeskill is one line
  with no note naming another category. Result: pass (owner-marked 2026-10-10)
- **OVR-8. The chat frame keeps its own look.** Note your chat font (Blizzard's, or Prat's or ElvUI's),
  then loot an item and gain XP → the rewritten lines are in the same font, size and backdrop as every
  other chat line; only their colors and layout differ. PrettyChat adds no border, background or font
  change to the chat window. Result: pass (owner-marked 2026-10-10)
- **OVR-9. The chat text other addons read.** With Ka0s Loot History installed and its browser open on
  the current session, `/pc set General.visibility inCombat` and `/etrace` filtered to
  `CHAT_MSG_LOOT`. Loot one item out of combat, one in combat (open a container at the dummy), and one
  after combat → `CHAT_MSG_LOOT`'s arg1 is Blizzard's wording (`You receive loot: …`) out of combat and
  PrettyChat's (`Loot | You | + …`) in combat. Before Loot History's H-1 fix it records only the items
  looted in the state its first loot happened in, which is the known limitation and not a PrettyChat
  regression; after the fix it records all three. **Fail:** arg1 that does not change with combat
  state (the watcher is not re-applying the globals). `/pc set General.visibility always`. Result: pass (owner-marked 2026-10-10)
- **OVR-10. A real line for the string you changed.** Trigger the chat event the changed string
  formats (loot an item, gain XP, take money, and so on) and read the line in chat → PrettyChat's
  layout with the real values filled in, the shape the Preview and `/pc test` show, with no literal
  `%s` or `%d` and no Lua error. Result: pass (owner-marked 2026-10-10)
- **OVR-11. The skill-up and tradeskill progression lines (PC-23, issue #23).** On both clients, raise a
  profession or (on Forever) a weapon or First Aid skill by one point → the line reads `Tradeskill | Skill Up |
  <skill> | <new rank>` in Tradeskill's magenta, with no literal `%s` or `%d`. The game sends this sentence
  under one of two keys, `SKILL_RANK_UP` or `ERR_SKILL_UP_SI`, and both carry the same default: on
  Categories ▸ Tradeskill give *Skill Up* a visible custom format, skill up, and note whether the line
  changed; then reset it, give *Skill Up (Alternate)* the custom format, skill up again, and note the same.
  Record which key the client used (one of the two, or both on different skills). Where you can, also learn a
  new profession or skill (`Tradeskill | New Skill | + …`), learn a recipe from a trainer or a recipe item
  (`Tradeskill | Recipe | + …`) and, on Retail, make a profession discovery (`Tradeskill | Discovery | + …`).
  Categories ▸ Tradeskill lists the old eight and then *Skill Up*, *Skill Up (Alternate)*, *Skill Gained*,
  *Recipe Learned*, *Recipe Discovered*; hovering the Tradeskill tab names skill-ups and recipes. **Fail:**
  the stock sentence with every Tradeskill switch on, a raw placeholder, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **OVR-12. Exploration, learning and collection lines on Discoveries (PC-23, issue #23).** Discover a new
  subzone that gives no XP (or at max level) → `Discovery | <zone>`; learn a spell, ability or passive from
  a trainer or a level-up → `Learned | Spell | + …` (or *Ability*, *Passive*), one line per spell, never
  wrapped. On Retail, add a mount, pet, toy, heirloom or appearance to your collection → `Collection |
  Mount | + …` (or *Pet*, *Toy*, *Heirloom*, *Appearance*); loot or vendor-learn a stack of appearances at
  once → one rewritten line each, each on one line. The Campsite (warband scene) line is Retail-only content:
  check it only if you unlock one. On Forever, the heirloom, toy, appearance and campsite keys exist in the
  client's strings but those systems may never fire them; that is not a failure. Categories ▸ Discoveries lists
  *Quest Reward XP*, *Zone Explored XP*, *Zone Explored*, the three *Learned* rows and the six *Collected*
  rows; hovering the tab names them. **Fail:** a stock sentence with *Enable Discoveries* on, a raw placeholder, a
  line that wraps where the stock one did not, or a Lua error. Result: pass (owner-marked 2026-12-16)

## TEST

- **TEST-1. `/pc test` writes to the console.** `/pc test` → the debug console opens and fills: the line
  `sample of every format string (preview ignores enable toggles):`, then per category a gold
  `Category: <name>` header and a three-line block per string (green `Name:`, `Original:`,
  `Formatted:`) followed by a blank line, then the footer `end of test output (N strings shown)`. Every
  line is `[Test]`-tagged, the first one the report's header `/pc test`, and chat gets exactly one line,
  `test: N lines written to the debug console. Use Copy to share it.` (amended at AD-79-PC, LibKa0s#79).
  **Fail:** the report in chat (the sink was dropped), or no pointer line. Result: pending (amended
  2026-11-18; passed as first written, owner-marked 2026-10-10)
- **TEST-2. The Test messages button.** General ▸ **Test messages** → the same report in the console, with only the one
  `test: N lines written ...` pointer in chat, and the console's copy mark gives you all of it, as plain
  text. **Fail:** the console opens empty (the report was written before the window existed). Result: owner reported pass (2026-12-25)
  pending (amended 2026-11-18 at AD-79-PC; passed as first written, owner-marked 2026-10-10)
- **TEST-3. The preview ignores the toggles.** Untick *Enable Loot*, `/pc test category Loot` → the Loot
  block still prints with its `Formatted:` lines, and the line under its `Category: Loot` header is
  `(Enable Loot is off — these formats aren't being applied to live chat)` (PC-22). Tick it again. `/pc disable`, then General ▸ **Test messages**
  → the report still writes, and its second line is `(addon is currently disabled — these formats
  aren't being applied to live chat)`. `/pc enable`. Result: pending (amended 2026-12-14 at PC-22; passed
  as first written, owner-marked 2026-10-10)
- **TEST-4. The category filter.** `/pc test all` → the same as bare `/pc test`.
  `/pc test category Loot` → only the Loot block, footer count 17, with no `LOOT_ITEM_CREATED_SELF`.
  `/pc test category loo` → the same (case-insensitive prefix). `/pc test category General` →
  `(no matching strings)` and no footer. Result: pass (owner-marked 2026-10-10)
- **TEST-5. The format-string filter.** `/pc test formatstring CURRENCY_GAINED` → only the Currency
  header and the `CURRENCY_GAINED` block, footer count 1. `/pc test formatstring currency_gained` → the
  same. `/pc test formatstring LOOT_ITEM_CREATED_SELF` → only the Tradeskill header with that one block,
  footer count 1. Result: pass (owner-marked 2026-10-10)
- **TEST-6. Bad filters.** `/pc test category nope` → `unknown category 'nope'. Valid: General, Loot, …`
  and no report. `/pc test formatstring NOPE_NOPE` →
  `unknown format string 'NOPE_NOPE' — try /pc list formatstring` and no report. `/pc test bogus` → the
  usage line naming the four forms. No Lua error in any. Result: pass (owner-marked 2026-10-10)
- **TEST-7. The report's pointer, with logging off and on.** `/pc debug off`, close the console, then
  `/pc test category Loot` → the console opens holding `/pc test category Loot` as its first new line, then
  the Loot block, and chat gets exactly one line, `test category Loot: N lines written to the debug
  console. Use Copy to share it.`, where N counts the header. `/pc debug on` and run it again → the same,
  one pointer line again. `/pc test category nope` → the refusal in chat, no pointer and nothing new in the
  console. Open the skin picker (`/pc skin`) with the console closed → the console opens with the sample
  and chat gets no pointer line (the eye is not a report). **Fail:** a second chat line, a missing
  pointer, a pointer for the refusal, or a pointer when the picker opens. Result: pending (added
  2026-11-18, AD-79-PC)
- **TEST-8. The color after a `%s` (TS-1 of `docs/test-sim/2026-12-09/`).** In Categories ▸ Loot select
  `LOOT_ITEM_SELF`, tick *Rewrite this message* and set **New** to `|cff00ff00+ %s and more` (type it in
  the panel, where a single `|` is right) → the **Preview** reads `+ ` in green, `Sample` in the game's
  uncommon-item green, and `and more` in the box's default color, not green. Hover the entry in the list →
  the tooltip renders Blizzard's original with the same green `Sample`. Then loot any item → the live line
  shows the item link in its quality color, and `and more` is colored the same way the Preview showed it.
  Restore the string with **Reset message**. **Fail:** the Preview shows `and more` in green while the live
  line does not (or the reverse), or `Sample` draws with a visible `|c` or `|r`. Result: pass (owner-marked 2026-12-10)
- **TEST-9. A skill or zone name previews as plain text (TS-1 of `docs/test-sim/2026-12-14/`).** In
  Categories ▸ Tradeskill select **Skill Up** (`SKILL_RANK_UP`) → the **Preview** shows `Sample` in the
  orange the default gives the skill name, not in the uncommon-item green a link slot shows. Set **New** to
  `|cff00ff00%s|r rose to %d` (type it in the panel) → the Preview's `Sample` turns green with it. Hover
  the entry in the list → the tooltip's Blizzard original shows `Sample` uncolored, not green. Skill up any
  profession → the live line draws the skill name in the color the Preview showed. Restore the string with
  **Reset message**. Then, for each other new line you meet live (a spell, ability, recipe, discovery,
  mount, pet, toy, heirloom, appearance or campsite), record here whether its name arrived in a link's own
  color or as plain text in the format's color. **Fail:** the Preview's slot color and the live line's
  disagree, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **TEST-10. The category-off line under a filter and while stood down (TS-3 of
  `docs/test-sim/2026-12-14/`).** Untick *Enable Loot*, then `/pc test formatstring LOOT_ITEM_SELF` → the
  console shows the Loot header, the line "(Enable Loot is off — these formats aren't being applied to live
  chat)" under it, and the one `LOOT_ITEM_SELF` block. Then `/pc disable` and press General ▸ **Test
  messages** → the report's second line is the stood-down line "(addon is currently disabled — …)", and the
  Loot block further down opens with its category-off line. `/pc enable` and tick *Enable Loot* again.
  **Fail:** a missing line, the two lines in the other order, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **TEST-11. A report and the picker's eye through the console's fade (TS-1 of
  `docs/test-sim/2026-12-16/`).** On both clients, set General ▸ Window's **Fade in** and **Fade out** to 1.
  Open the console with `/pc debug`, close it with `/pc debug`, and while it fades out press Categories ▸
  Loot ▸ **Test this category** → the fade turns round, the console comes back to full strength with the
  Loot report in it, and General's *Debug console* box ends ticked. Close it, wait for it to go, then
  `/pc test` → the console fades in with the whole report. Close it again, then `/pc skin` → the console
  fades in with the sample; click the eye twice quickly → the console fades out and back in, the eye ends
  lit, and the sample is written once. Close the picker and put both durations back to 0.2. **Fail:** a
  report that lands in a console that then hides, a second sample, an eye lit over a closed console (or
  dim over an open one), or a Lua error. Result: pass (owner-marked 2026-12-17)
- **TEST-12. Which link-slot PC-23 lines arrive plain, recorded (TS-2 of `docs/test-sim/2026-12-16/`).** A
  record row, on both clients, kept open across play. For each of `ERR_LEARN_SPELL_S`,
  `ERR_LEARN_ABILITY_S`, `ERR_LEARN_PASSIVE_S`, `ERR_LEARN_RECIPE_S`, `ERR_PROFESSIONS_RECIPE_DISCOVERY_S`,
  `ERR_LEARN_MOUNT_S`, `ERR_LEARN_COMPANION_S`, `ERR_LEARN_TOY_S`, `ERR_LEARN_HEIRLOOM_S`,
  `ERR_LEARN_TRANSMOG_S` and `ERR_LEARN_WARBAND_SCENE_S` you meet live (a learned spell, ability, passive,
  recipe or discovery, a mount, pet, toy, heirloom, appearance or campsite), look at the name in the line:
  in a link's own color (a link) or in the format's color (plain text). Write `<KEY>: link` or
  `<KEY>: plain` in the Result, with the client. A line never met stays unrecorded; Forever may never fire
  the collection adds (OVR-12). **Fail:** a key whose name arrives plain while its Categories **Preview**
  shows it in the uncommon-item green; record it, and it becomes a `PLAIN_SLOTS` change
  (`modules/Override.lua`) for the owner. Result: pass (owner-marked 2026-12-17)
- **TEST-13. The full Test report fills a step a frame (PL-R-PrettyChat STEP, perf, loads and windows run).**
  On both clients, `/pc debug on`, then press General ▸ **Test messages** → the console opens with the
  `/pc test` header at once and fills to the `end of test output (… strings shown)` footer within a fraction of
  a second, with no hitch on the click; while it fills the console's status line reads `… lines  writing … more...`.
  Chat gets exactly one line, `test: N lines going to the debug console, K still to write. Use Copy to share it.`
  Press **Copy** straight after a second run → the copy window holds the whole report, footer included. Then
  `Test this category` on Loot (about 90 lines) → one `test category Loot: N lines written to the debug
  console.` pointer, as before. `/pc debug off`. **Fail:** a frame hitch on the click, a report missing lines or
  out of order, two reports interleaved, a second chat line, a Copy without the footer, or a Lua error.
  Result: owner reported pass (2026-12-25)
- **TEST-14. The picker eye's sample arrives after the picker (PL-R-PrettyChat STEP).** On both clients, with
  the console closed, `/pc debug on` and close the console again, then `/pc skin` → the picker shows, the
  console opens beside it and the sample (no `/pc test` header, no chat pointer) fills over a few frames to its
  footer, written once. The last line is `[TIMING] PrettyChat sample: 8 steps, … ms of steps in all, largest
  step … ms`; the largest step should read under 5 ms (write the figure in the Result). Close the picker. On a
  profile that has not seen the picker (Profiles ▸ new profile), `/reload` → the login shows no hitch for the
  sample and the console fills after the loading screen. Switch back to your profile, `/pc debug off`.
  **Fail:** a sample written twice, a hitch at login, the `[TIMING]` line missing with logging on, or a Lua error.
  Result: owner reported pass (2026-12-25)
- **TEST-15. A stand-down stops a report still filling (PL-R-PrettyChat STEP).** Make a macro with two lines,
  `/pc test` then `/pc disable`, and press it → the console holds the header, at most a step of the report,
  and one `<n> report line(s) not written: stopped` line; nothing more arrives afterwards. `/pc enable`, then
  `/pc test` → the whole report, as in TEST-13. Press the console's **Clear** straight after another `/pc test`
  → the console stays empty. **Fail:** report lines arriving after `/pc disable` or after Clear, a missing
  `stopped` line, or a Lua error. Result: owner reported pass (2026-12-25)
- **TEST-16. Copy and a report while the eye's sample fills (PL-R-PrettyChat review).** On both clients, with
  the console closed, `/pc skin`, then press the console's **Copy** at once → the copy window holds the whole
  sample, footer included. Close it and the picker, `/pc skin` again, and run `/pc test` at once (a macro
  with `/pc skin` then `/pc test`) → the console holds the whole sample, then the `/pc test` header and the
  report after it, never blocks of the two alternating. **Fail:** a Copy without the sample's footer, report
  lines between sample lines, or a Lua error. Result: owner reported pass (2026-12-25)
- **TEST-17. A name or a sum of money previews in the format's color (TS-1 of `docs/test-sim/2026-12-30/`).**
  On both clients, `/pc test category Reputation` → no `Sample` in the uncommon-item green on any line, and in
  each `Formatted:` line the faction's `Sample` wears the color before its slot. The same for Money, Experience
  and Honor. `/pc test formatstring LOOT_ITEM` → the player's `Sample` is orange and the item's is green. Then
  in play, on each client: gain reputation, loot money, kill a creature for experience (below the level cap),
  and in a group see another player's loot line → each name or sum in chat has the color the Preview gives it
  in Categories, and the item keeps its quality color. **Fail:** a live name or sum in a color of its own, a
  green `Sample` where the live line has none, or a Lua error. Result:
- **TEST-18. The report names General visibility (TS-2 of `docs/test-sim/2026-12-30/`).** On both clients, set
  General ▸ *General visibility* to **Never**, then `/pc test` → the line under the report's first line reads
  *Messages are not rewritten while General visibility is Never (General > Master controls).*, the words the Categories page
  shows, and every message still previews below it. **Only in combat** and **Only out of combat** → each one's
  own line, once. `/pc disable`, then General ▸ **Test messages** → the disabled line is there instead, with no
  visibility line. `/pc enable`, back to **Always**, `/pc test` → neither. **Fail:** a missing, doubled or stale line,
  wording that differs from the Categories page, or a Lua error. Result:

## RESET

Every reset wipes each dimension it owns (a custom format and the enable flag), re-applies through
`ApplyStrings`, refreshes the panel, and writes one `[Set]` line counting the rows it changed
(debug-logging-§10).

- **RESET-1. The row's Reset message is always there.** Open Categories ▸ Loot → every string's editor shows
  **Reset message**. Click it on a string already at its default → it stays visible, nothing changes, no error.
  Result: pass (owner, 2026-10-24)
- **RESET-2. The row's Reset message restores format and switch.** On `LOOT_ITEM_SELF` edit New and press Enter,
  then untick its *Rewrite this message*. Click **Reset message** → the checkbox is ticked again, New holds the default text and is
  editable, Preview re-renders it, and your own loot line uses PrettyChat's default (not Blizzard's).
  `/pc get Loot.LOOT_ITEM_SELF.enabled` → `true`, `.format` → the default. **Fail:** the checkbox stays
  unticked; the `disabledStrings` clear regressed. Result: pass (owner, 2026-10-24)
- **RESET-3. The Categories Defaults button asks, then covers every tab.** Edit a Loot format, untick a
  Loot string and edit a Money format. On Loot click the header **Defaults** → a popup: *Restore every
  category tab to its defaults? Each category's Enable switch, and every message's Rewrite this message
  tick and format, go back to how they shipped. Your edits in every category are discarded.*
  **No** → every edit stays. Click **Defaults** again, **Yes** → Loot and Money both revert;
  `/pc list Loot` and `/pc list Money` read all defaults. Hovering Defaults reads "Restore every
  category tab to its defaults: each category's Enable switch, and every message's Rewrite this message
  tick and format." **Fail:** Money keeps its edit (the handler narrowed to the visible tab). Result: owner reported pass (2026-12-25)
  pass (owner-marked 2026-12-10)
- **RESET-4. The Settings window's footer control does the same.** Set the RESET-3 edits up again and
  use the Blizzard Settings window's own footer defaults control → Blizzard's own confirmation, once,
  and accepting it gives the same result as RESET-3 with no second PrettyChat popup. **Fail:** nothing
  happens (the canvas lost its `OnDefault`), or the PrettyChat popup appears as well. Result: pass (owner-marked 2026-10-10)
- **RESET-5. `/pc reset <path>` resets one row.** Edit two Loot formats and untick one Loot string.
  `/pc reset Loot.LOOT_ITEM_SELF.format` → `Loot.LOOT_ITEM_SELF.format = ` and then the default, with
  single pipes as `/pc get` shows it, and `/pc list Loot` shows that row at default and the others
  still changed. `/pc set Loot.enabled false`, `/pc reset Loot.enabled` → only that row resets,
  echoing `Loot.enabled = true`. Result: pass (owner-marked 2026-10-10)
- **RESET-6. A category name explains the change.** `/pc set Loot.enabled false`, then `/pc reset Loot` →
  nothing resets, and three lines print: that `reset` now takes a setting path, not a category; the
  `/pc reset <path>` replacement with a pointer to `/pc list Loot`; and the Categories page's Defaults
  button and `/pc resetall` as the wider ones. `/pc reset loot` and `/pc reset Curr` → the same answer,
  resolving the name as `/pc list` does. `/pc set Loot.enabled true`. Result: pass (owner-marked 2026-10-10)
- **RESET-7. An unknown path.** `/pc reset zzz` and `/pc reset Bogus` → `Setting not found: zzz` and
  `Setting not found: Bogus`; nothing changes. Result: pass (owner-marked 2026-10-10)
- **RESET-8. Reset all settings asks first.** Edit formats in two categories, untick a string and
  `/pc disable`. General ▸ **Reset all settings** → a popup: *Reset this profile to the addon's
  defaults? Everything you have configured or added in it is discarded — your other profiles are not
  affected.* Nothing changes until you accept. **Yes** → the addon is enabled, every override cleared,
  every string ticked; `/pc list` reads all defaults. Result: pass (owner-marked 2026-10-10)
- **RESET-9. General's Defaults button is the same reset.** Edit a Loot format and set *General
  visibility* to *Never*. On General click the header **Defaults** → the same popup as RESET-8, and
  **Yes** → Loot at default, visibility *Always*. Hovering Defaults reads exactly what hovering *Reset all
  settings* reads: "Reset the current profile to its defaults — the same thing Profiles -> Reset
  Profile does. Your other profiles are not affected." **Fail:** no popup. Result: pass (owner, 2026-10-24)
- **RESET-10. `/pc resetall`.** Scatter changes across categories and `/pc disable`, then
  `/pc resetall` → `profile reset to defaults` (the active profile's scope, as the popup says; it
  read `all settings reset to defaults` before PCS-21), `/pc get General.enabled` → `true`, and
  `/pc list` reads all defaults. Result: owner reported pass (2026-12-25)
- **RESET-11. Nothing lingers after a reset.** Untick `LOOT_ITEM_SELF` and edit its format, clear both
  with the row's **Reset message**, and `/reload`. Repeat three times, clearing them with the Categories Defaults
  button, with `/pc reset Loot.LOOT_ITEM_SELF.enabled` followed by
  `/pc reset Loot.LOOT_ITEM_SELF.format`, and with `/pc resetall` → each time, before the `/reload`,
  `/pc list Loot` reads all defaults, and after it `profiles.Default.categories.Loot` in
  `PrettyChatDB.lua` is absent or empty. **Fail:** a leftover `disabledStrings` entry or override
  after any one of the four. Result: pass (owner, 2026-10-24)
- **RESET-12. One log line per reset.** `/pc debug on`, open the console, then a row's **Reset message**, the
  Categories Defaults button, the Settings window's footer defaults control and `/pc resetall` →
  exactly one line each and nothing else: `[Set] reset Loot.LOOT_ITEM_SELF: N rows`,
  `[Set] reset Categories: N rows` (for the button and again for the footer control), and
  `[Set] reset profile 'Default' to defaults (N rows)`. N counts only rows that differed, so a reset of
  untouched rows reads `0 rows`. No `[Reset]` line. **Fail:** a line ending ` (stopped by an error)`;
  the reset raised partway, and the error it names is a bug. Result: pass (owner, 2026-10-24)
- **RESET-13. A reset shows in an open panel.** Leave Categories ▸ Loot ▸ `LOOT_ITEM_SELF` open, untick
  its *Rewrite this message* and edit its format, then from chat `/pc reset Loot.LOOT_ITEM_SELF.enabled` and
  `/pc reset Loot.LOOT_ITEM_SELF.format` → the checkbox ticks and New shows the default, with no reopen.
  Change it again and `/pc resetall` → the visible tab refreshes the same way. Result: pass (owner, 2026-10-24)
- **RESET-14. A reset popup left open into a pull resets nothing.** Edit a Loot format. On General click **Reset all
  settings** and leave the popup up; pull a training dummy, and once in combat click **Yes** → nothing resets (the Loot
  format keeps your edit) and one gray *settings are locked during combat* line prints, the library's, once for the
  combat. Do the same with the Categories page's header **Defaults** popup → same result, no second gray line. Out
  of combat, click **Reset all settings** again and accept → the reset runs. **Fail:** a reset in combat, a combat
  sentence in PrettyChat's own words, or two gray lines in one combat.
  Result: pass (owner-marked 2026-12-10)

## LAUNCH

- **LAUNCH-1. The button wears the logo.** Log in and look at the minimap ring → a PrettyChat button
  showing the addon's logo, not a blank square, a Blizzard icon or a question mark. The same art is
  beside Ka0s Pretty Chat in the AddOns list. **Fail:** a blank or checkerboard button means
  `media/logos/prettychat.logo.128.tga` is missing or not TGA type 2, 32 bpp (layout-§4's recipe
  regenerates it). Result: pass (owner-marked 2026-10-10)
- **LAUNCH-2. Left-click opens settings.** Left-click the button → the settings panel on its landing
  page, as `/pc config` opens it; nothing is toggled or printed. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-3. The options menu.** Right-click the button → a menu titled Ka0s Pretty Chat with one
  ticked checkbox, Enabled, and nothing else (no Locked, Test mode or Show window). Untick it → chat
  prints `General.enabled = false` exactly as `/pc disable` does, chat lines go back to Blizzard's
  wording, and General's *Enable PrettyChat* is unticked. Right-click again → Enabled unticked and still
  clickable; tick it → the same line `/pc enable` prints, and formatting returns. **Fail:** right-click
  opens the panel; a grayed Enabled while disabled; an echo that differs from `/pc disable`'s. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-4. The tooltip.** Hover the button → `Ka0s Pretty Chat  v<version>`, `Enabled: Yes` in
  green, `Left-click: Open settings`, `Right-click: Options menu`, and nothing else. `/pc disable`,
  hover → the same four lines with `Enabled: No` in red. `/pc enable`. **Fail:** no tooltip, a second
  title or second set of hints, or an Enabled line that lags until `/reload`. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-5. The Minimap button row.** General ▸ untick *Minimap button* → the button goes at once.
  `/reload` → still gone. Tick it → back at the angle it had. Drag it a third of the way round the ring,
  untick and tick → it returns where you dragged it. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-6. A hidden button stays hidden.** Create `Alt` on the Profiles page. Untick *Minimap
  button*, `/reload`. `/pc profile Alt`, then `/pc profile Default`, then General ▸ **Reset all
  settings** ▸ Yes, then General's header **Defaults** ▸ Yes → the button stays hidden through every
  one. Tick it again and delete `Alt`. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-7. Broker displays.** With a broker display installed, add PrettyChat from its plugin list →
  the row wears the same logo and the label Ka0s Pretty Chat, with no empty value cell (the object is a
  `launcher`, not a data source). Left-click opens the settings panel and right-click the same Enabled
  menu. Result: pass (owner-marked 2026-10-10)

## DIAG

- **DIAG-1. The report lands after the trace.** `/reload` with the console closed. `/pc debug on`,
  `/pc test category Loot`, then `/pc diagnostics` → in the console the trace is still there, above
  `[Diag] ==== Ka0s Pretty Chat diagnostics begin ====`; the report ends with
  `[Diag] ==== Ka0s Pretty Chat diagnostics end: N line(s) ====`; one chat line says
  `Diagnostic report written to the debug console: N lines. Use Copy to share it.` with the same N. The
  sections run in the order [debug.md](./debug.md) lists, `[State]` to `[Addons]`, and none reads
  `section <name> failed`. **Fail:** the trace is gone (the report path cleared the console). Result: pass (owner-marked 2026-10-10)
- **DIAG-2. The globals line.** Read the report's `[Globals]` line → `mismatch=0` on a clean install.
  With another chat addon loaded, any mismatching names are ones it rewrites, and `[Addons]` names it.
  **Fail:** a mismatch with no other chat addon; `ApplyStrings` and the report disagree about `_G`.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-3. Pipes survive the paste.** `/pc set Loot.LOOT_ITEM_SELF.format ||cff00ff00Loot:||r %s`, then
  `/pc diagnostics` → the `[Set]` row for that path shows the pipes doubled (`||cff00ff00`), neither
  stripped nor rendered as color. Press the copy mark and paste into a text editor → the trace, both
  reports and both markers, and no `|c` escape except the doubled ones. Paste the doubled value back
  into `/pc set` → it round-trips. `/pc reset Loot.LOOT_ITEM_SELF.format`. Result: pass (owner-marked 2026-10-10)
- **DIAG-4. Diagnostics turns logging on for the session.** `/reload`, then `/pc debug` → the header
  reads `Debug: OFF`. `/pc diagnostics` → the whole report lands, with `[Debug] logging enabled` and
  the `[Init]` line just above its begin marker; the color-coded `debug logging ON` ack prints in chat,
  the header now reads `Debug: ON`, and changing a setting writes a `[Set]` line. `/pc diagnostics`
  again → a second report and no second `logging enabled` line. `/reload`, then `/pc debug` → the
  header reads `Debug: OFF` again and changing a setting writes nothing. Repeat from that `/reload`
  with the console's **Diagnostics** link (DIAG-22) in place of `/pc diagnostics` → the same.
  **Fail:** a missing report, a header still at `Debug: OFF` after the run, a second enable line, or
  logging still on after the `/reload`. Result: pass (owner-marked 2026-10-10)
- **DIAG-5. Every spelling of the report.** `/pc debug diagnostics`, `/prettychat diagnostics` and
  `/prettychat debug diagnostics` → each writes the same report. Result: pass (owner-marked 2026-10-10)
- **DIAG-6. No short alias.** `/pc debug diag` → `usage: /pc debug [on | off | diagnostics]` and no
  report. `/pc diag` → `unknown command 'diag'` and the help index, no report. Result: pass (owner-marked 2026-10-10)
- **DIAG-7. The report while disabled.** `/pc disable`, then `/pc diagnostics` and
  `/pc debug diagnostics` → both write a full report rather than the disabled line; `[State]` reads
  `enabled(stored)=false stoodDown=true`, and the combat-watcher line says it is stood down.
  `/pc enable`. Result: pass (owner-marked 2026-10-10)
- **DIAG-8. The README's bug-report steps.** `/reload`, leave the console closed, and follow the
  README's `## Reporting a bug` word for word → every step works as written, and the paste holds the
  trace and the whole report. Result: pass (owner-marked 2026-10-10)
- **DIAG-9. The Debug console checkbox drives the window only.** `/pc debug on`. On General tick *Debug
  console* → the window appears, its header still reads `Debug: ON`, and no `debug logging ON/OFF` ack
  prints. Untick it → the window hides and logging stays on. **Fail:** an ack, or a flipped header (the
  box is driving `SetEnabled` rather than show and hide). Result: pass (owner-marked 2026-10-10)
- **DIAG-10. The checkbox follows the window.** Tick *Debug console*, then close the window with its
  close mark or Esc → the checkbox unticks itself. `/pc debug` → the window opens and the checkbox ticks
  itself. Result: pass (owner-marked 2026-10-10)
- **DIAG-11. The console's first open.** `/pc debug on`, then `/pc debug` → the header toggle reads
  `Debug: ON` in green, the close mark and Esc both close it, and no Lua error fires. **Fail:** a blank
  header or a dead Esc (the initial sync threw mid-build). Result: pass (owner-marked 2026-10-10)
- **DIAG-12. The line counter.** Read the footer → a right-aligned `N / 3000 lines` in the log's
  monospace font. Run `/pc test all` a few times → N climbs on every append and pins at
  `3000 / 3000 lines`. **Fail:** a counter that never moves. Result: pass (owner-marked 2026-10-10)
- **DIAG-13. The scrollbar.** With the log overflowing, spin the wheel over it → the thumb tracks, top
  for the oldest lines and bottom for the newest. Drag the thumb → the log follows, with no jitter.
  **Fail:** `attempt to call a nil value` on open (old C getters, anti-pattern #41), or top meaning
  newest. Result: pass (owner-marked 2026-10-10)
- **DIAG-14. Copy at a full buffer.** With the counter at `3000 / 3000 lines`, click the copy mark → the
  copy window opens without a noticeable hitch, holds all 3000 lines, and Ctrl+A, Ctrl+C and scrolling
  stay responsive. Result: pass (owner-marked 2026-10-10)
- **DIAG-15. Clear.** Click the clear mark (the middle of the three) → the log empties, the counter
  reads `0 / 3000 lines`, and the scrollbar goes inert but stays visible, with the gutter width
  unchanged. Result: pass (owner-marked 2026-10-10)
- **DIAG-16. The console's font and chrome.** `/pc debug` and make a few lines → the log is monospaced
  (columns line up), the window has a dark backdrop and a thin border with no missing-texture boxes, and
  the title reads `Pretty Chat — Debug`. The copy window's text is monospaced too. **Fail:**
  proportional text means `NS.MediaFont` answered nil and the font fell back to `STANDARD_TEXT_FONT`
  (check `libs/LibKa0s/media/fonts/JetBrainsMono-Regular.ttf` shipped and `core/MediaSetup.lua` loads
  before `core/Constants.lua`); no text at all means the fallback was replaced by a path. Result: pass (owner-marked 2026-10-10)
- **DIAG-17. The title-bar marks.** Look at the right end of the console's title bar → copy, clear and
  close marks, three small square icons of one size and pitch, off-white, brightening on hover, with no
  tooltip on any of them (by design: it would cover the first log line). The copy window has the same
  close mark. **Fail:** a × with the words Copy and Clear means `addonName` is no longer passed beside
  `name` in `core/DebugLogSetup.lua`'s descriptor; some marks missing means
  `libs/LibKa0s/media/icons/{copy,clear,close}.tga` did not ship. Result: pass (owner-marked 2026-10-10)
- **DIAG-18. The window edge matches the collection's.** Open another Ka0s addon's console beside this
  one → a hard black 1px outer border with a lighter gray 1px line inside it, background
  `0.06, 0.06, 0.08` at 92% alpha, a gold title (no line under the title bar since LibKa0s R4-SEP, SKIN-33), and the same
  close mark on both; the copy window wears the same edge. Side by side the two differ only in title.
  **Fail:** different art on the two means one addon is on an older LibKa0s payload. Result: pass (owner-marked 2026-10-10)
- **DIAG-19. No raw locale key on screen.** Walk `/pc config` (landing page, General, Categories and
  its eight tabs with the Defaults button and, with a master gate closed, the gate notice, Profiles), the console (title, the
  `Debug: ON` / `Debug: OFF` toggle, the Diagnostics link, the counter, the copy window's title), the *Debug console*
  checkbox's tooltip, and `/pc help`, `/pc list`, `/pc get General.enabled`,
  `/pc set General.enabled maybe`, `/pc reset nonsense` → no string matches `^[A-Z][A-Z0-9_]+$`, in
  particular none of `DEFAULTS_LABEL`, `DEBUG_ON`, `DEBUG_OFF`, `DIAGNOSTICS`, `CLEAR`, `COPY`, `COPY_TITLE`, `LINES`,
  `CHECKBOX_LABEL`, `CHECKBOX_TOOLTIP`, `LIST_HEADER`, `LIST_GROUP`, `HELP_HEADER`, `NOT_FOUND`,
  `INVALID`, `USAGE_GET`, `USAGE_SET`, `USAGE_RESET`, `ERR_BOOL`, `ERR_STRING`. Result: pass (owner-marked 2026-10-10)
- **DIAG-20. The console resizes, for the session only.** `/pc debug` and make enough lines to scroll
  → the console opens at its default size (700 × 344) with a size grip in its bottom-right corner, drawn
  above the log and clear of the line counter. Drag the grip out on both axes → the log, scrollbar and
  status bar follow the new edge, the counter keeps its count, the title-bar marks stay at the right
  end, and the scroll position holds. Drag it in as far as it goes → it stops at a minimum where the
  title and all three marks still fit and a few log lines show. Close and reopen the console (close
  mark, then `/pc debug`) → it comes back at the size you left it. `/reload` and `/pc debug` → the
  default size is back, whether or not you also dragged the window by its title bar. Open another Ka0s
  addon's console → it opens at its own size, untouched by this one. **Fail:** no grip, a grip under the
  counter's digits, marks clipped at the minimum, a scrollbar whose range stops tracking the log after
  a resize, or a size that survives the `/reload`. Result: pass (owner-marked 2026-10-10)
- **DIAG-21. The copy window resizes on its own.** With lines in the console, click the copy mark → the
  copy window opens at its default size with a grip in its bottom-right corner. Drag it larger and
  smaller → the text area's width follows the window (no wrap stuck at the old width, no horizontal
  clipping), the scrollbar's bottom button stays above the grip, and it stops at a minimum with the
  title and close mark clear. Close it and click copy again → the size you left. Resize the console
  itself → the copy window keeps its own size. `/reload` → both open at their defaults. Result: pass (owner-marked 2026-10-10)
- **DIAG-22. The Diagnostics link.** `/pc debug` → in the title bar, top left, the word
  **Diagnostics** sits just right of the `Debug: ON` / `Debug: OFF` label with a small gap, drawn
  orange in the same plain text as that label: no button art, border or background. Hover it → it
  brightens; move off → orange again. Click it → the diagnostics report is written into the console,
  begin to end marker as in DIAG-1, with the one chat line giving its line count, exactly as
  `/pc diagnostics` writes it (and, with logging off, it turns logging on, as DIAG-4 checks). Toggle
  the label between ON and OFF → the gap after it holds for either word. Drag the console in as far
  as it goes (DIAG-20) → the link still fits beside the label and the title, and the three marks stay
  clear of it. **Fail:** a control drawn as a button, no gap, a link over the title, or a click that
  writes nothing. Result: pass (owner-marked 2026-10-10)
- **DIAG-23. A Slash refusal shows in the console.** `/pc debug on`, then `/pc disable` → then
  `/pc test` → chat prints the one refusal line naming `/pc enable`, and the console gains two lines:
  `[Cmd] /pc test (stood down: disabled)` and, right after it, `[Cmd] refused test: disabled`. Then
  `/pc frobnicate` → chat prints the unknown-command help, and the console gains
  `[Cmd] refused frobnicate: unknown verb` after the command line. `/pc enable` to finish.
  **Fail:** a refusal with no `refused` line in the console, or the same refusal written twice.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-24. A Lifecycle edge shows in the console.** `/pc debug on`, then `/pc disable` → the console
  gains exactly one `[Lifecycle] stood down: added disabled (holds: disabled)` line, followed by
  `[Set] General.enabled = false`. `/pc disable` again → no new `[Lifecycle]` line. `/pc enable` → exactly
  one `[Lifecycle] stood up: released disabled (holds: none)` line. **Fail:** no `[Lifecycle]` line,
  two lines for one edge (a second `stood down → holds: …` line in the old arrow shape), or a line for
  the repeated `/pc disable`. Result: pass (owner-marked 2026-10-10)
- **DIAG-25. The launcher's state line lands when logging is turned on.** `/reload`, then
  `/pc debug on` → after `[Debug] logging enabled` and the `[Init]` summary, the console carries one
  `[Launcher] registered` line (or, on an install missing the broker libraries, the one line naming
  the missing library). `/pc debug off`, `/pc debug on` → it is not written again. **Fail:** no
  `[Launcher]` line after the first enable, or one on every enable. Result: pass (owner-marked 2026-10-10)
- **DIAG-26. The console comes forward when clicked (LibKa0s v1.77.0, frame-layering-§4).** Open
  PrettyChat's console (`/pc debug`) and the second Ka0s addon's console, and drag them so they
  overlap. Click whichever is behind → it comes in front of the other. Click the other → that one comes
  forward. With `/pc config` open, the console still draws over the Settings window. **Fail:** a
  clicked console stays behind its peer (the console is not toplevel), or the console draws under the
  Settings window. Result: pass (owner, 2026-10-24)
- **DIAG-27. A reset confirmation is never buried by the console (LibKa0s v1.77.0, frame-layering-§4).**
  `/pc config` ▸ General ▸ **Reset all settings** → the confirmation shows; do not answer it. With the
  console closed, type `/pc debug` in chat → the console opens, and the confirmation still draws on top
  of it wherever the two overlap. Click **No** → nothing is reset. **Fail:** the console covers the
  confirmation when it opens (the console's show did not re-raise the shown StaticPopup). Result: pass (owner, 2026-10-24)
- **DIAG-28. The report names Charts (LibKa0s v1.84.0).** `/pc diagnostics` → the identity header's
  library list carries `Charts` between `Toast` and `Media`, and no line raises an error. **Fail:** the
  name is missing, or the report stops early. Result: owner reported pass (2026-12-25)
- **DIAG-29. The console fades in and out at the Window tab's durations (FF-2, LibKa0s#98).** On both
  clients, set General ▸ Window *Fade-in duration (s)* and *Fade-out duration (s)* to 1. `/pc debug` → the
  console fades in over about a second, to full strength; `/pc debug` → it fades out over about a second, then
  is gone, and the General page's *Debug console* box clears the moment the fade-out starts. Put both back to
  0.2 → the fades are short again. **Fail:** a console that appears or vanishes at once with the fade on, one
  that stays faint, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **DIAG-30. A second press during the fade-out reverses it (FF-2).** With both durations at 1, open the
  console, then `/pc debug` twice in quick succession (or untick and tick *Debug console*) → the fade-out
  turns round partway and the console comes back to full strength, never hiding; the checkbox ends ticked.
  **Fail:** the console hides anyway, flickers to invisible and back, or ends faint. Result: pass (owner-marked 2026-12-16)
- **DIAG-31. 0 s means at once (FF-2).** Set both durations to 0 → `/pc debug` shows the console at once and
  `/pc debug` hides it at once, with no fade either way. Put both back to 0.2. **Fail:** any fade at 0, or a Lua
  error. Result: pass (owner-marked 2026-12-16)
- **DIAG-32. The fade off (FF-2).** Untick *Fade windows and displays* → the console and its Copy window show
  and hide at once, whatever the sliders say. Tick it → they fade again. **Fail:** a fade while the setting is
  off, or none once it is back on. Result: pass (owner-marked 2026-12-16)
- **DIAG-33. The console's copy window follows the setting (FF-2).** With the fade on and both durations at
  1, open the console and press its Copy button → the copy window fades in over about a second; close it with
  its x → it fades out. Escape closes it at once. **Fail:** no fade on the copy window while the console fades,
  or a Lua error. Result: pass (owner-marked 2026-12-16)
- **DIAG-34. The diagnostics report queues behind a filling Test report (IR-R-PrettyChat, LibKa0s#154).** On both
  clients, `/pc debug` and press *Clear*. Type `/pc test` and, in the same breath, `/pc diagnostics` (a macro with
  both lines does it in one frame) → chat reads `Diagnostics: N lines written, M to come`; the console shows the whole
  Test report, ending `end of test output`, and only then the `==== Ka0s Pretty Chat diagnostics begin ====` block,
  whole, ending with its `diagnostics end` line; no diagnostics line sits between two Test report lines. Then press
  *Clear* and run `/pc diagnostics` alone → chat reads `Diagnostic report written to the debug console: N lines`, as
  before. **Fail:** the two reports interleave, either is cut short, the chat line is wrong, or a Lua error.
  Result: owner reported pass (2026-12-25)
- **DIAG-35. The log says what a change did, and why it did nothing (debug coverage 2026-12-30, DC-3).** Both
  clients. `/pc debug on`, then `/pc debug`. On Categories → Money untick **Enable Money** → under its `[Set]` line,
  one `[Apply] applied N restored M (off: Money)`. Edit a Money message's format → its `[Set]` line and no second `[Apply]`.
  On General set **General visibility** to *Never* → `[Apply] applied 0 restored N (visibility 'never')`. `/pc disable`
  → `... (stood down)`; `/pc enable`. Set visibility to *Only in combat*, press **Clear** and fight for a minute → one
  `[Visibility]` line as the fight starts and one as it ends, and nothing in between. Put everything back. **Fail:** a
  line for each edit, a wrong or missing reason, lines during the fight, or a Lua error. Result:
- **DIAG-36. Profiles in the log (DC-5, DC-6).** Both clients. `/pc debug on`. On the Profiles page make a profile
  *Alt* → `[Profile] switched to 'Alt' → applied N restored M`; switch back → the same with the old name. Delete *Alt* →
  `[Set] deleted profile 'Alt'`, once. **Fail:** a line without the name, no line for the deletion, or a Lua error.
  Result:
- **DIAG-37. The login's lines wait for logging (DC-4, DC-9).** Both clients. On a new profile, `/reload` with its skin
  picker left open and wait until it shows. `/pc debug on` → after the `[Init]` line, one `[Skin] picker shown (first
  run)`. `/pc debug off`, then `on` → it does not come again. Close the picker, `/reload` and `/pc debug on` → no `[Skin]`
  line and no `[Migrate]` line. **Fail:** the line missing or repeated, or a `[Migrate]` line on data that is already
  current. Result:
- **DIAG-38. What an overwritten message holds, and the page times (DC-7, DC-8).** Both clients. Open Categories and
  click three tabs. `/run LOOT_ITEM_SELF = "Other: %s"`, then `/pc diagnostics` → `mismatching globals: LOOT_ITEM_SELF
  holds "Other: %s"`, and one `[TIMING] categories:<tab>` line for each tab opened, with real times. `/reload`.
  **Fail:** the name without the text, no `[TIMING]` lines, or a Lua error. Result:

## DEGRADED

- **DEGRADED-1. Nothing errors, and the reason is said once.** With `libs/LibKa0s` renamed aside, log
  in → no Lua error at load or in any DEGRADED step. The first `[PC]` line is exactly
  `[PC] The LibKa0s library is missing from this installation of Ka0s Pretty Chat (expected in libs/LibKa0s); running on reduced built-in fallbacks.`,
  once for the whole session. Its clause before the semicolon matches another Ka0s addon's in the same
  state apart from the name. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-2. `/pc list`.** → one line ending `…(expected in libs/LibKa0s), so the settings CLI is
  unavailable.`, not a half-rendered listing. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-3. `/pc debug`.** `/pc debug on` → the color-coded `debug logging ON` ack, the flag
  flips, and one `…, so the debug console window is unavailable.` line. `/pc debug on` again → the ack
  alone. `/pc debug` → the unavailable line once more (each entry point says it once), and a second
  `/pc debug` prints nothing. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-4. `/pc config`.** → `…, so the settings panel is unavailable.` Result: pass (owner-marked 2026-10-10)
- **DEGRADED-5. `/pc resetall` still works.** Change a setting with `/pc disable`, then `/pc resetall` →
  the reset runs and chat formatting returns; the player whose panel will not open is the one who
  needs it (options-ui-§1). Result: pass (owner-marked 2026-10-10)
- **DEGRADED-6. Verbs that never needed the library.** `/pc help` → the index. `/pc test` → the report,
  in chat this time (there is no console), every line `[PC]`-prefixed. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-7. The version survives.** `/pc version` → the TOC's version, not `?` and not a stale
  literal (`core/EnvSetup.lua`'s fallback reads the TOC through `C_AddOns.GetAddOnMetadata`). Result: pass (owner-marked 2026-10-10)
- **DEGRADED-8. Diagnostics.** `/pc diagnostics` → exactly
  `[PC] /pc diagnostics is unavailable: the LibKa0s library did not load.`, and nothing is written.
  Result: pass (owner-marked 2026-10-10)
- **DEGRADED-9. `/pc profile`.** `/pc profile` and `/pc profile Default` → each the one
  `…, so the settings CLI is unavailable.` line; no profile changes. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-10. Restore.** Quit, rename `libs/LibKa0s.off` back, log in → no missing-library line,
  `/pc list` prints the full listing, and the console is monospaced with its three marks. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-11. The stub after its move.** Run this before DEGRADED-10, with `libs/LibKa0s.off` still
  renamed. The login runs with no Lua error, and `/pc disable` then `/pc enable` both take effect, which
  shows `settings/SchemaStub.lua` loaded ahead of `settings/Schema.lua`. **Fail:** an error naming
  either file, or a toggle that does nothing. Result: owner reported pass (2026-12-25)

## RV

Checks owed by the LibKa0s v1.75.0 re-vendor (`docs/revendor/2026-10-22-v1.75.0/`), whose copy
prunes `libs/LibKa0s/media/icons/` to the `LibKa0s icons: clear, close, copy.` line in `CLAUDE.md`.

- **RV-75. Icons after the v1.75.0 prune.** `/pc debug` → the console's copy, clear and close marks
  draw as three square icons (the DIAG-17 look). Open the copy window with the copy mark → its close
  mark draws, and a click on it closes the window. **Fail:** a blank control where a mark should be
  means a name the library draws was pruned because the declaration left it out; the declaration
  and `libs/LibKa0s/media/icons/` are the places to look. Result: pass (owner-marked 2026-10-23)
- **RV-76. A clean load on the new payload.** `/reload` with PrettyChat enabled → no Lua error.
  `/pc config` opens the landing page, General, Categories and Profiles; `/pc test` prints the
  preview. **Fail:** any Lua error naming a file under `libs/LibKa0s/`. Result: pass (owner-marked 2026-10-23)
- **RV-77. The Categories page keeps its scroll position (Options minor 29).** On a long Categories
  page, scroll down and change a setting that re-renders the page → the scroll position is kept, not
  reset to the top. **Fail:** the page jumps back to the top after the change. Result: pass (owner-marked 2026-10-23)
- **RV-85. A clean load on LibKa0s v1.85.0 (FS-PC-RV).** `/reload` → no Lua error naming a file under
  `libs/LibKa0s/`. Open `/pc config` and every page, `/pc debug`, the copy window and `/pc skin` → every
  mark draws. The line in `CLAUDE.md` now declares eleven icons, because the library draws its own marks
  beside skinned controls. **Fail:** a blank control where a mark should be, or a Lua error. Result: Passed (owner, 2026-11-02)
- **RV-86. A clean load on the R4-L4 re-cut of LibKa0s v1.85.0 (R4-RV3).** `/reload` → no Lua error naming a file
  under `libs/LibKa0s/`. Open `/pc config` and every page, `/pc debug`, the copy window and `/pc skin` under Ka0s Default
  → every mark draws and each window looks as in SKIN-33. PrettyChat draws no icon edge of its own, so the re-cut's HUD
  icon edge (S.IconBorder `hud`) changes nothing here. **Fail:** a Lua error, or a blank control where a mark should be.
  Result: owner reported pass (2026-12-25)
- **RV-87. A clean load on the round 5 re-cut of LibKa0s v1.85.0 (R5-RV).** `/reload` → no Lua error naming a file
  under `libs/LibKa0s/`. Under Ka0s Default open `/pc debug`, its copy window and `/pc skin` → each window's header is the
  gold title band, darker than round 4, flush inside the window edge with no strip of body color between the edge and
  the band, and the title and close button sit on the band's vertical center. In `/pc skin`, open the skin list, then
  press (a) the window body, (b) the game world and (c) the Font dropdown → each press closes the list, and (c) also
  opens the Font list. **Fail:** a Lua error, no band, a dark strip above or beside the band, a title or close off
  center, or a skin list that stays open after an outside press.
  Result: owner reported pass (2026-12-25)
- **RV-88. A clean load on the round 6 re-cut of LibKa0s v1.85.0 (R6-RV).** `/reload` → no Lua error naming a file
  under `libs/LibKa0s/`. `/pc skin` opens the picker, a pick previews on the open settings pages and the console, and
  Apply, the close control and Escape each close it, as in RV-87. Only the picker's file moved (OptionsSkinPicker minor
  11); its eye is SKIN-34's. **Fail:** a Lua error, or a picker that does not open or close.
  Result: owner reported pass (2026-12-25)
- **RV-89. A clean load on the sim checkbox re-cut of LibKa0s v1.85.0 (R6-RV2).** `/reload` → no Lua error naming a
  file under `libs/LibKa0s/`. `/pc config` ▸ General ▸ Master controls shows the rows PANEL-7 lists, as before,
  and no Sim mode row: PrettyChat has no simulation. Only OptionsCompose moved (minor 19). **Fail:** a
  Lua error, a missing row, or a Sim mode row.
  Result: owner reported pass (2026-12-25)
- **RV-107. A clean load on LibKa0s v1.107.0 (AF-RV-PC).** `/reload` with PrettyChat enabled → no Lua error naming a
  file under `libs/LibKa0s/`. Open `/pc config`, `/pc debug` and its copy window → every mark draws, as in RV-85. Only
  the drag strip's two files moved (WidgetsDragHandle minor 15, WidgetsDragHandleTip minor 2); PrettyChat is frameless and
  draws no drag strip, so nothing on screen should change. **Fail:** a Lua error, or a blank control where a mark should be.
  Result: owner reported pass (2026-12-25)
- **RV-108. A clean load on LibKa0s v1.108.0 (SD-RV-PC).** `/reload` with PrettyChat enabled → no Lua error naming a
  file under `libs/LibKa0s/`. Open `/pc config`, its Skin tab, `/pc debug` and its copy window → every mark draws, as in
  RV-85. Seventeen library files moved (the composers, bars, charts, call-out and arrow now follow the skin by default), but
  PrettyChat composes no font, border or bar group and draws no bar, chart or call-out, so nothing it draws should change.
  **Fail:** a Lua error, or a blank control where a mark should be.
  Result: passed (owner, 2026-11-24)
- **RV-112. A clean load on LibKa0s v1.112.0, and the copy window is a companion (FB-PC-01).** `/reload` with PrettyChat
  enabled → no Lua error naming a file under `libs/LibKa0s/`. Open `/pc config` and its Skin tab → every mark draws, as in
  RV-85. `/pc debug`, then its Copy mark → the copy window's title bar carries the close mark alone, no gear
  (standalone-windows *A companion window carries no settings mark*, standard v2.119.0); the console behind it keeps its
  gear, and the close mark closes the copy window only. Six library files moved (Core's preview stand-in, the disabled
  primary button, the companion header, the copy window, the icon browser, High Contrast's HUD shadow); PrettyChat has no
  class color, no disabled primary button and no HUD text, so nothing else it draws should change. **Fail:** a Lua error,
  a blank mark, or a gear on the copy window.
  Result: owner reported pass (2026-12-25)
- **RV-113. A clean load on LibKa0s v1.113.0 (FB2-PC-01).** `/reload` with PrettyChat enabled → no Lua error naming a
  file under `libs/LibKa0s/`. Open `/pc config` and its Skin tab → every mark draws, as in RV-85. Two library files moved:
  Sim minor 5 (every sim start shows the step panel, and the sample crowd) and WidgetsDropdown minor 4 (a selected row
  stands off a plain row). PrettyChat has no simulation, draws no sample person and builds no library dropdown (its
  dropdowns are AceGUI's, which keep their check mark), so nothing it draws should change. **Fail:** a Lua error, or a blank control where a mark should be.
  Result: owner reported pass (2026-12-25)
- **RV-129. A clean load on LibKa0s v1.129.0 (RV-PrettyChat).** `/reload` with PrettyChat enabled → no Lua error
  naming a file under `libs/LibKa0s/`. Open `/pc config` and its Skin tab → every mark draws, as in RV-85, and the
  skin note stands a small gap above its radio group (the library's own `gapBelow`). With a master gate closed
  (PC-20: the notice is drawn only then), open Categories → the gate notice
  stands one row gap off *Enable Loot*, as before (now `TextRow`'s `gapBelow`). `/pc test` and `/pc debug` behave as
  before. **Fail:** a Lua error, a blank control where a mark should be, or the footnote sitting flush on the checkbox.
  Result: pass (owner-marked 2026-12-16)
- **RV-130. A clean load on LibKa0s v1.130.0 (2026-12-09 addon polish, P4).** `/reload` with PrettyChat enabled → no
  Lua error naming a file under `libs/LibKa0s/`. Open `/pc config` → General (Master controls and the Skin tab), then
  Categories and each of its eight tabs, then Profiles → no Lua error report on any page: the flow engine (OptionsFlow
  minor 4) now reports a row with no subsection drawn under the one above it; a headless walk of every page and tab at the re-vendor found none.
  Every mark draws, as in RV-85. Six Options files moved; PrettyChat composes no Test mode row and no font group, so
  nothing it draws should change. **Fail:** a Lua error, an error report naming `LibKa0s-Options` and a row, or a blank
  control where a mark should be.
  Result: pass (owner-marked 2026-12-10)
- **RV-132. A clean load on LibKa0s v1.132.0 (2026-12-13 issue batch, RV-PC).** `/reload` with PrettyChat enabled →
  no Lua error naming a file under `libs/LibKa0s/`, on Retail and on WoW Forever. Open `/pc config` → General (Master
  controls and the Skin tab), then Categories and each of its eight tabs → every tab label draws as before and every
  mark draws, as in RV-85 (OptionsTabs and OptionsComposeMaster moved; PrettyChat sets no `muted` tab yet). With the
  EllesmereUI skin chosen (EllesmereUI installed), the settings checkboxes still wear its look after a `/reload`
  (SkinEUI moved). `/pc test` → the console report shows the green placeholder word in every `%s`, never your
  character's name or realm. **Fail:** a Lua error, a blank control where a mark should be, or your character's name
  in the `/pc test` report.
  Result: pass (owner-marked 2026-12-16)
- **RV-133. A clean load on LibKa0s v1.133.0, and the console folds (2026-12-13 issue batch, RV133-PC).** `/reload`
  with PrettyChat enabled → no Lua error naming a file under `libs/LibKa0s/`, on Retail and on WoW Forever. `/pc debug`
  → the console's title bar reads, left to right, Copy, Clear, the minimize mark, the gear and the close x, and the
  mark draws as a minimize icon, not a blank square or a bare `-`. Hover it → the tip says minimize; click it → the
  log, the scrollbar, the footer and the resize grip hide and the window shrinks to its title bar, which stays where
  it was; the mark now draws as the expand icon. Click again → the window comes back at the height it had, its width
  unchanged. Resize the console with its grip, fold and expand → that height comes back. Fold it, `/pc debug` twice
  (hide and show) → still folded; `/reload` → it opens expanded. The fold works in combat too. The Copy window carries
  no minimize mark (a companion, carved out). DebugLogWindow is the one file that moved (minor 6, LK-139); PrettyChat
  passes nothing for the mark and builds no titled window of its own. **Fail:** a Lua error, a blank square or a bare
  glyph for the mark, the title bar jumping on the first click, or a lost height.
  Result: pass (owner-marked 2026-12-16)
- **RV-134. A clean load on LibKa0s v1.134.0, and the console fades (fade and folded marker run, FF-1).** `/reload`
  with PrettyChat enabled → no Lua error naming a file under `libs/LibKa0s/`, on Retail and on WoW Forever. `/pc debug`
  → the console fades in over about a fifth of a second rather than appearing at once; `/pc debug` again → it fades
  out, then is gone. Open it, press its Copy button → the copy window fades in; close it with its x → it fades out.
  Escape on either window still closes it at once. The console's fold (RV-133) still works. DebugLog (minor 25) and
  the copy window (WidgetsCopyWindow minor 9) moved; PrettyChat routes nothing of its own here. **Fail:** a Lua error,
  a window that never appears or never goes, or one left on screen at partial strength.
  Result: pass (owner-marked 2026-12-16)
- **RV-135. A clean load on LibKa0s v1.135.0, and the console's grip is unchanged (owner feedback round 8b, R8B-RV1).**
  `/reload` with PrettyChat enabled → no Lua error naming a file under `libs/LibKa0s/`, on Retail and on WoW Forever.
  `/pc debug` → the console's bottom-right resize grip shows and drags the window bigger and smaller as before; fold and
  expand it → the grip comes back. The console has no lock, so v1.135.0's locked-grip rule (Core minor 22) does not
  reach it, and PrettyChat builds no resizable window of its own. Core (22), Widgets (33), WidgetsHeader (7) and
  OptionsComposeMaster (4) moved. **Fail:** a Lua error, a missing grip, or a grip that no longer resizes.
  Result: pass (owner-marked 2026-12-16)
- **RV-137. A clean load on LibKa0s v1.137.0, and the settings pages and the console's reports are unchanged (perf,
  loads and windows run, PL-RV-PrettyChat).** `/reload` with PrettyChat enabled → no Lua error naming a file under
  `libs/LibKa0s/`, on Retail and on WoW Forever. `/pc config` → every settings page opens and its tabs switch as
  before; change the skin from the Skin tab → the open page repaints in the new skin. `/pc diagnostics` → the whole
  report lands in the debug console with one chat pointer, as before. v1.137.0 adds the stepper, the ForeverDB load
  scheduler, the open timer and the search box, none adopted yet (that is PL-R-PrettyChat); Options (42),
  OptionsTabbed (4), Skin (20), Widgets (34) and DebugLog (26) moved. **Fail:** a Lua error, a page or tab that does
  not draw, a page left in the old skin, or a report cut short.
  Result: owner reported pass (2026-12-25)
- **RV-138. A clean load on LibKa0s v1.138.0, with titles unclipped and the library's icons cropped
  (IS redesign run, IR-RV-PrettyChat and IR-R-PrettyChat).** `/reload` with PrettyChat enabled → no Lua error naming
  a file under `libs/LibKa0s/`, on Retail and on WoW Forever. `/pc debug` → the console's title reads whole in its
  header, not clipped and not running under its marks; *Copy* → the copy window's title reads whole too; the same
  for the first-run skin picker's title (open it from the Skin tab). `/pc config` → the General and Categories pages
  open, every tab draws its rows (a long tab may finish a frame later, drawn above the fold first) and the tabs
  switch as before; switch profile on the Profiles page and come back → the pages show the new profile's values.
  Any game icon the library draws in this addon's windows shows with its dark border cropped (0.08); PrettyChat
  draws none of its own and its chat messages' inline icons are Blizzard's, unchanged. **Fail:** a Lua error, a
  clipped or overflowing title, a page or tab that does not draw or shows the old profile's values, or a report cut
  short.
  Result: owner reported pass (2026-12-25)

## SKIN

The skinning rollout's checks (Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items PC-01 to
PC-05, LibKa0s v1.80.0), amended for its library follow-ups (`docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`,
items PC-RV and PC-02, LibKa0s v1.81.0; a check citing them says "follow-ups"). Start from a **fresh client start** on the branch, and pick skins on `/pc config`
→ General → **Skin** unless a check says otherwise. Open the debug console (`/pc debug`) and type
`/pc test category Loot` first in any check that looks at it, so it has lines. The nine skins are Ka0s
Default, Obsidian, Azeroth, Glass, High Contrast, Ember, WoW Default, WoW Midnight and WoW Forever. Every
check also fails on a Lua error or a taint warning.

PrettyChat has **no HUD**: no bar, icon, glow or HUD style option. So the one-time reset of HUD styles to
the skin (owner ruling O2) has nothing to reset here, and no check below looks for it. The one visible
change under Ka0s Default is the library's own, on the debug console (SKIN-1). The follow-ups' HUD
rulings (Ignore fonts reaching HUD text, a HUD face of its own per skin) have nothing to act on here
for the same reason, and no check below looks at the retired stock look under Ka0s Default: PrettyChat
never asked for it, so a player who wants the client's look picks **WoW Default**, as everywhere.

- **SKIN-1. Ka0s Default looks as before (PC-01, PC-02, PC-04; follow-ups PC-02).** On a profile that has never changed
  its skin (Ka0s Default, **Ignore settings panel** on), open the landing page, General, Categories (walk
  a few tabs and list entries) and Profiles → each looks exactly as it did before the rollout: the same
  colors, edges, spacing and Friz Quadrata text, and the gray notes (the GLOBALNAME caption beside
  *Rewrite this message*, the landing page's `/prettychat is an alias for /pc`)
  still the same `#aaaaaa` gray. Hover a list entry → the title is white and the GLOBALNAME line gray, as
  before. Then the debug console → its log is still JetBrains Mono, monospaced (decision D4), and its
  chrome wears **Ka0s Default** as LibKa0s v1.83.0 draws it for an addon that registers a skin: the title
  bar text and the controls in **Prototype** with no outline (the Font outline's default is *HUD text
  only* since v1.83.0), not Friz Quadrata. Since LibKa0s v1.81.0 that includes the
  title bar's `Debug: ON` / `Debug: OFF` label and the **Diagnostics** link (decision D-13 of the
  follow-ups), and the size grip in the bottom-right corner is the client's own art, untinted. That
  face is the expected change (the owner's Ka0s Default), not a fail. **Fail:** any change on a
  settings page; a note in a lighter or bluer gray; a console log in a proportional face; Friz
  Quadrata on the console's title, its toggle label or its Diagnostics link; a tinted grip.
  (Re-opened by PC-F01, LibKa0s v1.83.0: the console's chrome loses its outline.) Result: Owner reported pass, 2026-10-31
- **SKIN-2. The Skin tab (PC-01).** General → **Skin**, the last tab → **Skin source** (*Ka0s skins*,
  EllesmereUI), the nine skins with their swatches under a **Look** heading, **Font and texture** (**Font**
  and **Texture**, both *Skin's default* in a new profile), **Scope** (**Ignore settings panel** ticked,
  **Ignore fonts** not), **Copy to every Ka0s addon…** and the note that skins change every visual element.
  No heading repeats the tab's name. **Fail:** a missing control, a Scope default other than these, or
  the tab anywhere but last. (Re-opened by PC-F01, LibKa0s v1.83.0: the wording.) Result: Owner reported pass, 2026-10-31
- **SKIN-3. Each skin, live (PC-01, PC-02; follow-ups PC-02).** With the console open, pick each skin in
  turn and then Ka0s Default again → with **no reload**, the console's backdrop, border, title bar,
  buttons, toggle and scroll bar repaint each time, its text stays readable, and the log stays
  monospaced. The size grip in the bottom-right corner takes each skin's icon tint, except under Ka0s
  Default and WoW Default, where it is the client's own art. Open the copy window from the console's
  copy mark under two of them → it wears the same skin, its grip included. On one of them, with the
  console and the copy window open, untick **Ignore settings panel** and then tick it again → both
  windows keep the skin throughout (they are windows, not the settings panel). **Fail:** a surface that keeps the old skin until `/reload`, text the skin makes
  unreadable, a grip left in the client's art under Obsidian, or a window that goes stock with
  **Ignore settings panel**. Result: pass (owner-marked 2026-10-30)
- **SKIN-4. The settings pages on a skin (PC-01, PC-04).** Untick **Ignore settings panel**, pick
  **Obsidian** → with no reload the landing page, General (both tabs), Categories and Profiles repaint:
  the page chrome, the tab strips, the check boxes, dropdowns and buttons. On Categories the string list
  (both panes, the row buttons, the selected row and the list's scroll bar) and the editor beside it
  (*Rewrite this message*, Original, New, Preview, **Reset message**) all wear Obsidian. Pick another
  list entry and another tab → the fresh widgets are skinned too. Tick **Ignore settings panel** again →
  every page goes back to the game's look, live. **Fail:** a stock control on a skinned page, a part of
  the string list left stock, or a page that needs a reload to follow. Result: pass (owner-marked 2026-10-30)
- **SKIN-5. The Categories tree under Ka0s Default, panel skinned (PC-04, decision X11).** On Ka0s
  Default, untick **Ignore settings panel** and open Categories → the string list and editor keep their
  colors (dark panes, gold entries, white selected text, the blue selection), and the list's two panes
  take a **thin flat edge** in place of the old rounded tooltip-style one, with the entries in Oxanium.
  This is the expected Ka0s Default shape (X11). The list's scroll bar track is the skin's (decision D5),
  a touch lighter than the old black. **Fail:** a color change in the list beyond the edge and the track,
  or a list entry clipped by the wider face. Result: pass (owner-marked 2026-10-30)
- **SKIN-6. The notes and tooltip lines follow the skin (PC-02).** On **Azeroth**, open Categories → the
  GLOBALNAME caption is in `#aaaaaa` while **Ignore settings panel** is ticked, like
  the rest of the page, and so is the landing page's alias row. Untick it → the open page's notes
  change to Azeroth's own muted text color, and so does the alias row. Hover a list entry, with the box
  ticked or not → the tooltip's title, the GLOBALNAME line and an "(original not available)" or error
  line take Azeroth's tooltip colors, the rendered sample keeps the colors the format writes while its
  uncolored text takes the skin's tooltip body color (FS-PC-FIX, cause L2), and the tooltip frame is the
  game's. Under Ka0s Default that uncolored text is the client's gold, as before. **Fail:** a note
  recolored while the box is ticked, a note still `#aaaaaa` with it unticked, a color the format writes
  changed by the skin, uncolored sample text that stays gold on Azeroth, or a restyled tooltip frame. Result: Passed (owner, 2026-11-02)
- **SKIN-7. Other addons stay stock (PC-04).** On a non-default skin with **Ignore settings panel** off,
  open PrettyChat's Categories page, then another AceGUI addon's options with a tree on the left, then
  PrettyChat's Profiles page, then the other addon again, a few times → PrettyChat's tree, editor and
  Profiles controls are skinned every time; the other addon's tree, buttons and boxes are **stock** every
  time (the AceGUI pool leak check). **Fail:** any skinned widget in the other addon. Result: pass (owner-marked 2026-10-30)
- **SKIN-8. Fonts, Ignore fonts and the overrides (PC-01; follow-ups PC-02).** On **WoW Forever**, with
  **Ignore settings panel** off → the console's chrome and the settings controls read in Fira Sans, the
  console's `Debug: ON` / `Debug: OFF` label and **Diagnostics** link included. Tick **Ignore fonts** →
  they go back to the game's faces live, that label and link included, the colors stay WoW Forever's,
  and the console log is still monospaced. Untick it. Pick a **Font** of your own → the skinned text takes it live; *Skin's default* puts
  it back. Pick a **Texture** → nothing of PrettyChat's changes (it draws no bars) and nothing errors.
  **Fail:** a face that does not follow, Ignore fonts losing to the Font override, or an error from the
  texture. (Re-opened by PC-F01, LibKa0s v1.83.0: the wording.) Result: Owner reported pass, 2026-10-31
- **SKIN-9. Profiles (PC-01, PC-04).** Pick **Ember** on `Default`. On the Profiles page create a
  profile `Skins` and switch to it → the console and (panel skinned) the pages go to Ka0s Default live,
  and the first-run picker appears (a new profile has not seen it); close it. Switch back to `Default` →
  Ember again, no picker. **Copy From** `Default` into `Skins` → Ember on `Skins`. **Reset Profile** on
  `Skins` → Ka0s Default and the picker again. Delete `Skins` afterwards. **Fail:** a skin that stays
  behind after a switch, or a picker on a profile that has closed it. Result: pass (owner-marked 2026-10-30)
- **SKIN-10. The first-run picker on a fresh profile (PC-04, owner ruling O3; follow-ups PC-02, ruling
  R-11).** Make a new profile and `/reload` while standing out of combat → the picker shows a few seconds after login (SKIN-36),
  high on the screen, titled *Choose a skin*, with **Ka0s Pretty Chat** whole on its own line above
  the dropdown (the window is wide enough for it; nothing cut off), a dropdown of the skin worn now and
  a **gear** and a lit **eye** beside it,
  **Apply**, **Apply to all Ka0s
  addons** (only while another skinned Ka0s addon is loaded) and a close control; the debug console has
  opened with `/pc test`'s sample (SKIN-34, R6-PV). Pick **Glass** from the dropdown → the dropdown lists the nine skins, and the console wears Glass at once, and nothing is saved yet (the Skin tab still reads the old skin). Press
  **Apply** → saved, and the console closes. `/reload` → no picker. **Fail:** the old *Choose a skin for …* title, the addon's
  name missing or cut off, no eye, a picker that comes back after Apply, or a pick that saves without
  Apply. Result: owner reported pass (2026-12-25)
- **SKIN-11. The picker's close, Escape and gear (PC-04).** On a new profile each time: pick a skin and
  close the picker → the old skin comes back and the picker stays away after `/reload`. Again with
  Escape → the same. Again with the gear → the skin is saved and the settings open on General at the
  **Skin** tab. **Fail:** a close that keeps the previewed skin, a picker that comes back after any of
  the three, or the gear opening another page. Result: pass (owner-marked 2026-10-30)
- **SKIN-12. One picker at a time across Ka0s addons (PC-04; follow-ups PC-02).** With Ka0s Loot History
  also on a fresh profile, log in → one picker shows, naming its addon on the line above the dropdown,
  then the other after it closes, naming the other addon, never both. Press **Apply to all
  Ka0s addons** on the first → both addons take that skin (source and skin only; each keeps its own
  Scope, font and texture) and the second picker never shows. **Fail:**
  two pickers on screen, or a second picker after Apply to all. Result: pass (owner-marked 2026-10-30)
- **SKIN-13. Not while stood down, and not in combat (PC-04).** On a new profile, `/pc disable` and
  `/reload` → no picker. `/pc enable` → nothing appears until the next login or profile event; `/reload`
  → the picker. With the picker up, `/pc disable` → it goes down, and after `/pc enable` and `/reload`
  it shows again (the stand-down does not mark it seen). On a new profile, `/reload` while in combat with
  the training dummy → no picker; `/reload` out of combat → the picker. The Skin tab works while
  disabled: pick a skin with the addon off → the console follows. **Fail:** a picker while disabled or
  in combat, a picker marked seen by the stand-down, or a skin pick refused while disabled. Result: pass (owner-marked 2026-10-30)
- **SKIN-14. EllesmereUI on (PC-01).** With EllesmereUI loaded and its third-party skinning on, set
  **Skin source** to EllesmereUI → the console (and the pages, panel skinned) take EllesmereUI's look
  live, and **Ka0s Pretty Chat** is listed in EllesmereUI's third-party addons. Switch PrettyChat off in
  that list → the Skin tab names the failing condition and PrettyChat wears its Ka0s skin. Set the
  source back to the Ka0s skins → a reload is asked for (*Reload now* / *Later*); after it, the Ka0s
  skin. **Fail:** EllesmereUI's look while its gate fails, no reload request on the way back, or an error.
  Result: pass (owner-marked 2026-10-30)
- **SKIN-15. EllesmereUI off (PC-01).** With EllesmereUI not installed (or disabled), set **Skin source**
  to EllesmereUI → the tab says EllesmereUI cannot skin this addon and names why, PrettyChat keeps its
  Ka0s skin, and nothing errors. Set it back. **Fail:** an error, or a look that is neither. Result: pass (owner-marked 2026-10-30)
- **SKIN-16. The CLI (PC-01).** `/pc set skin.skin obsidian` → the console repaints live, and the Skin tab
  shows Obsidian. `/pc get skin.skin` → `obsidian`. `/pc set skin.skin nope` → `Invalid value for skin.skin` and the allowed keys (`ka0s, obsidian,
  azeroth, glass, contrast, ember, wow, midnight, forever`), nothing changes. `/pc list category` → the
  nine categories, no `skin`; `/pc list General` → the eight `skin.*` rows after the Master controls rows
  (`skin.outline = hud` among them).
  `/pc reset skin.skin` → `skin.skin = ka0s`, Ka0s Default. **Fail:** a write that does not repaint, a `skin`
  message category, or an invalid skin accepted. (Re-opened by PC-01 of
  Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, 2026-10-30: eight skin rows; it passed with seven on
  2026-10-30.) Result: Owner reported pass, 2026-10-31
- **SKIN-17. A degraded install (PC-01).** With `libs/LibKa0s` renamed aside (the DEGRADED setup) → no
  picker and no error at login (there is no console or panel to skin, DEGRADED-3 and DEGRADED-4).
  `/pc resetall` → still runs with nothing raised from the skin rows. Rename it back → SKIN-1 again.
  **Fail:** any Lua error naming a skin function. Result: pass (owner-marked 2026-10-30)
- **SKIN-18. The console's close mark gets its own color back (follow-ups PC-02, ruling R-3).** With
  EllesmereUI loaded and its third-party skinning on (as in SKIN-14), pick **Obsidian** and open the
  console → its close mark wears Obsidian's close color. Set **Skin source** to EllesmereUI → the close
  mark no longer wears Obsidian's close color; whatever look EllesmereUI gives it, hovering it still
  changes it, and moving off settles it again. **Fail:** the close mark keeping Obsidian's color under
  EllesmereUI, or a close mark that no longer reacts to the pointer. Result: pass (owner-marked 2026-10-30)

The skin fonts and feedback run (Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, item PC-01, LibKa0s v1.82.0):
the re-vendor, the Font outline, the `/pc skin` verb and the new faces. Start from a fresh client start
on the branch, with **Ignore settings panel** unticked on the Skin tab so the settings pages wear the
skin, unless a check says otherwise.

- **SKIN-19. The Font outline setting (PC-01, ruling D-06).** On the Skin tab, under **Font** and
  **Texture** and their **Reset font** / **Reset texture** row, **Font outline** reads *HUD text only* on a
  fresh profile (the default since LibKa0s v1.83.0; a profile that stored *All text* keeps it), and the
  settings pages' labels and the skin picker's text are drawn with no outline (PrettyChat has no HUD
  text). Pick *All text* → those window texts take the outline at once; pick *Off* → none. `/reload` → the choice is kept. `/pc get skin.outline` names it;
  `/pc set skin.outline thick` is refused and changes nothing; `/pc set skin.outline all` puts the
  outline back live. Switch to a fresh profile → *HUD text only*; switch back → your choice. Tick **Ignore
  fonts** → the dropdown grays out. **Fail:** a choice that does not apply live, does not survive a
  reload or a profile switch, or an outline that stays under *Off*. Result: Owner reported pass, 2026-10-31
- **SKIN-20. From skin, and nothing of PrettyChat's to store (PC-01, ruling D-07).** PrettyChat has no
  font setting of its own (no font, size, color, flags or shadow row anywhere on its pages: the text it
  writes is chat lines in the chat frame's own font). Confirm that on General, Categories and Profiles.
  With **Font outline** on *All text*, the debug console's log lines (JetBrains Mono, the mono role)
  stay unoutlined in every skin. **Fail:** a font setting row on any page, or outlined console log
  lines. Result: Owner reported pass, 2026-10-31
- **SKIN-21. `/pc skin` (PC-01, ruling D-16).** On a profile that has closed the first-run picker,
  `/pc skin` → the *Choose a skin* picker opens, the same one a new profile shows; pick a skin and Apply
  → it is worn. `/pc skin` in combat (a training dummy) → a gray *cannot open the skin picker during
  combat* line on every try, and no picker. `/pc disable`, then `/pc skin` → one line saying Ka0s Pretty
  Chat is disabled, and no picker; `/pc enable`. With another Ka0s addon's picker up, `/pc skin` → it
  says the picker is queued and shows it when the other closes. **Fail:** no picker, a picker in combat
  or while disabled, or an `unknown command`. Result: Owner reported pass, 2026-10-31
- **SKIN-22. Width parity of its windows (PC-01, ruling D-08).** In each of the nine skins, with **Font
  outline** on *All text*: the debug console's title (`Ka0s Pretty Chat`) and its copy window's title fit
  their title bars; the skin picker's owner line, dropdown text and buttons fit; on the Skin tab every
  label, dropdown value and button (Reset font, Reset texture, Copy to every Ka0s addon) reads in full;
  Ka0s Default draws Prototype, Obsidian Expressway, WoW Forever Fira Sans Medium, WoW Midnight Segoe UI
  Semibold, Azeroth Open Sans Semibold, Ember Emblem, High Contrast Doris PP, Glass Avant Garde and WoW
  Default Ka0s Ubuntu (visibly unlike Prototype; LibKa0s R3-L6, Ka0s Friz Quadrata TT before R3-FRIZ). Text in each skin is
  about as wide as Ka0s Default's. **Fail:** a clipped or ellipsized label, or text in one skin visibly
  wider than the others. Result: not run (re-opened by R3-FRIZ)
- **SKIN-23. The v1.82.0 Skin tab and a clean load (PC-01).** `/reload` → no Lua error naming a file
  under `libs/LibKa0s/`. On the Skin tab: **Reset font** and **Reset texture** sit side by side under the
  dropdowns, each grayed while its half is the skin's default; the Scope check boxes line up with the
  dropdowns above; **Copy to every Ka0s addon** sits under its own **Other Ka0s addons** heading. Set a
  font override, then pick a skin with a different look → the override resets to *Skin's default*; re-pick
  the same skin → an override you set again stays. The console's copy, clear and close marks and the
  picker's settings mark still draw (the icon prune). **Fail:** an error, a misplaced control, an
  override that survives a change of look, or a blank mark. Result: Owner reported pass, 2026-10-31
- **SKIN-24. The media pickers (PC-F02; LibKa0s v1.83.0, options-ui-§23).** Fully restart the client
  (new font files) with an addon that carries LibSharedMedia enabled, then open General → **Skin**.
  Open **Font** → the leading "Skin's default (<key>)" row and every entry draw in their own face, the
  Ka0s faces among them, on the first open. Open **Texture** → the same, each entry beside its bar. Pick
  one of each → the closed row shows it, the font applies live, and a `/reload` keeps both. Repeat with
  PrettyChat and one non-Ka0s addon that embeds LibSharedMedia and loads after it (for example
  WeakAuras), no other Ka0s addon → the Ka0s faces are still in **Font**, and a skin's face draws. With no
  addon carrying LibSharedMedia, each list holds the leading row alone and nothing errors. With the
  settings panel skinned, the pull-outs wear the skin. **Fail:** a list of plain names, a blank row, a
  face that only appears on a second open, or an error. Result: Owner reported pass, 2026-10-31
- **SKIN-25. The skin rows after their move.** `settings/SchemaSkin.lua` now builds the `skin.*` rows,
  so this checks they are all still there. `/pc list` → the eight `skin.*` rows under General, after the
  Master controls rows. `/pc get skin.skin`, then `/pc set skin.outline off` → the outline goes and the
  Skin tab shows *Off*. `/pc reset skin.outline` → back to the default. On the Categories page the tree
  and its editor still wear the skin. **Fail:** a missing row, a row out of that order, an `unknown`
  path, a tree left stock, or an error. Result: owner reported pass (2026-12-25)
- **SKIN-26. The moved library files (LibKa0s v1.84.0).** `/reload` → no Lua error naming a
  `libs/LibKa0s` file. General → **Skin** → **Skin** lists all nine skins, and picking one repaints the
  console and the panel. **Font**, **Texture** and **Font outline** still draw under the dropdown. A
  General tab click and a Categories page draw as before. On a new profile the first-run picker shows
  its rows. **Fail:** a missing skin, a missing row or an error. This release moved these files without
  changing them, so anything different is a bug. Result: owner reported pass (2026-12-25)
- **SKIN-27. One media picker (LibKa0s v1.84.0, re-cut; the owner's ruling of 2026-11-01).** With an
  addon that carries LibSharedMedia enabled, open General → **Skin**. Open **Font** → every entry draws
  in its own face and the pull-out wears the skin. PrettyChat has no border row, so run the border half
  on **Texture**: every entry draws beside its bar, and the closed row sits level with the rows around
  it. Pick one of each → the closed row shows it and the list stays open until you pick. Then enable an
  addon that loads AceGUI-3.0-SharedMediaWidgets and `/reload` → both lists look the same as before.
  **Fail:** a list of plain names, an unskinned pull-out, a row that changes when that addon is on, a
  list that closes on its first entry, or an error. Result: owner reported pass (2026-12-25)
- **SKIN-28. The title bars (FS-PC-RV, LibKa0s v1.85.0, cause L9).** On Ka0s Default open the console and
  the copy window → each title bar is 30 high, 4 px taller than before, with its title and marks on the
  band's middle and the log and text area clear below it. This is the one expected change under Ka0s
  Default. Repeat on Obsidian. **Fail:** a title or mark off the band, an overlap with the log, or a
  different height on the two windows. Result: Passed (owner, 2026-11-02)
- **SKIN-29. The minimap tooltip follows the skin (LibKa0s v1.85.0, cause L1).** On Ka0s Default hover the
  minimap button → as LAUNCH-4, nothing moved. Pick Obsidian with no reload and hover again → the title
  and lines take that skin's tooltip colors, and the Yes or No word its on and off colors. **Fail:** gold
  lines on Obsidian, or a look that needs a `/reload`. Result: Passed (owner, 2026-11-02)
- **SKIN-30. The settings rows, Scope cleared (LibKa0s v1.85.0, causes L2, L5, L7).** On Obsidian with
  **Ignore settings panel** unticked: hover any control on General and in the Categories editor → the
  tooltip body takes the skin's color. On the landing page the Slash Commands rows take the skin's command
  and body colors, not gold and white. The scroll bars' small up and down buttons are Ka0s chevrons in the
  skin's color. Tick the box → the tooltip body, the command rows and the step buttons are the client's
  again. In chat, `/pc help` keeps gold and white under both. **Fail:** gold rows with the box unticked, a
  skin color with it ticked, or a chat line that changed. Result: Passed (owner, 2026-11-02)
- **SKIN-31. The delete confirmation (LibKa0s v1.85.0, cause A4).** On Obsidian with **Ignore settings
  panel** unticked, create a throwaway profile, then delete it on the Profiles page → the confirmation
  wears the skin, and its rows, labels and layout on the page do not move. Cancel, tick the box and
  delete again → the stock box. Delete a profile in a non-Ka0s addon → the stock box either way. **Fail:**
  a stock box with the box unticked, a skinned box on another addon's delete, or an error. Result: Passed (owner, 2026-11-02)
- **SKIN-32. A stored pick of the deleted Friz lands on Ka0s Ubuntu (R3-FRIZ, schema v3).** Before
  updating, set the Skin tab's **Font** to *Ka0s Friz Quadrata TT* in two profiles and log out. Update and
  fully restart the client (a new font file) → the settings chrome draws in Ubuntu and the Font row reads
  *Ka0s Ubuntu*; switch to the other profile → the same. **Fail:** the game's default face, or the row
  still naming Ka0s Friz Quadrata TT. Result: owner reported pass (2026-12-25)
- **SKIN-33. No line under a window title (R4-SEP, R4-RV2, LibKa0s v1.85.0).** On Ka0s Default open the
  console (`/pc debug`), its copy window (the copy mark) and the skin selector (`/pc skin`) → nothing
  draws between the title band and the body, as in the Skin Tester's showroom; the console's status rule
  above its footer stays. Pick Obsidian, then WoW Default, with no reload → still no line under any of the
  three titles. Under Ka0s Default each title band is the dark gold gradient (R4-L2), the selector's second
  swatch that header color. The settings pages keep their gold rule under the page title (PANEL-3): that is a page
  header, not a window's. **Fail:** a gray or tinted 1px line under any window's title in any skin, or a
  settings page that lost its rule. Result: owner reported pass (2026-12-25)
- **SKIN-34. The picker's eye is the debug console sample (R6-PV, LibKa0s v1.85.0 OptionsSkinPicker
  minor 11, mode "console").** (a) With the console closed, `/pc skin` → the debug console opens filled
  with `/pc test`'s sample (its *sample of every format string* header and *end of test output* footer),
  the picker stays in front of it, and the eye is lit; hover it → *Preview: the debug console is open.
  Click to close it.* Click the eye → the console hides, the eye dims and its tooltip reads *… is closed.
  Click to open it.*; click again → the console comes back with the
  same lines, no second sample, and the eye lights. (b) Close the picker by each route in turn, reopening
  it with `/pc skin` each time: the close control, Escape, **Apply**, the gear → after each the console
  is hidden again (the gear's settings page stays open). (c) Open the console first (`/pc debug`), note
  its last line, then `/pc skin` → the console stays as it was, with no sample written into it; close
  the picker → the console is still open. (d) With the console open, `/pc skin`, click the eye (the
  console hides), then close the picker → the console is open again, with no sample in it. Nothing is
  stored: a `/reload` with the picker up comes back with the console closed. **Fail:** a picker that
  opens no console, an empty console, a sample written into a console that was already open, an eye
  that only opens, a console left open after a close the picker opened it for, or a console of the
  player's left hidden after the close. Result: owner reported pass (2026-12-25)
- **SKIN-35. The `/pc test` report's labels follow the skin in the console (SD-SK-PC, owner ruling U-25).** (a) On
  **Ka0s Default**, `/pc test category loot` → the console's report draws as before: green `Name:`, `Original:` and
  `Formatted:` labels, a gold `Category: Loot` header, and the *sample of every format string* header and
  *end of test output* footer in the console's own white text. (b) Switch to **Obsidian** on the Skin tab,
  then `/pc test category loot` again → the new report's labels draw in Obsidian's green, its `Category:` header in
  Obsidian's heading color (a near-white, not gold), and the header and footer in the console's text
  color; the report written under Ka0s Default above keeps its old colors (a known limitation). Repeat on
  **Azeroth** and **WoW Midnight** → each new report's labels and header change with the skin and stay
  readable on its console. (c) On a string whose original is missing or whose format errors, the
  `(original not available)` or `(error: ...)` text draws in the skin's muted gray. (d) The chat lines stay
  as they were: the cyan `[PC]` pointer, slash output and `/pc list` keep their chat colors under every
  skin. **Fail:** a report whose labels or header stay green and gold under Obsidian, an unreadable label
  on any skin's console, a changed chat color, or a Lua error. Result: passed (owner, 2026-11-24)
- **SKIN-36. The first-run picker waits a few seconds after login (PC-117).** Both clients. (a) Make a new
  profile, leave its picker open, and `/reload` out of combat →
  the world appears with no picker and no debug console; about five seconds later both open, and the
  console fills with the sample. (b) `/reload` again and type `/pc disable` within those five seconds → neither
  ever opens. `/pc enable`. (c) `/reload` while fighting a training dummy → nothing opens during the fight; both open
  shortly after it ends. (d) Close the picker, `/reload` and type `/pc skin` at once → the picker opens
  at once and is still up ten seconds later. (e) Make another new profile on the Profiles page → its
  picker shows at once. **Fail:** a picker or console on screen as the world appears, one that opens in combat
  or on a disabled addon, one that never opens, one closed on its own in (d), or a Lua error. Result:

## WoW Forever

**Client: WoW Forever** (1.60.1, interface 16001), every check here. The rest of this file is Retail's;
these checks re-run its core on Forever, where the client draws its own frames and keeps its own `WTF`.
Every Retail rule above holds: zero Lua errors, the cyan `[PC]` prefix, no taint warning.

**Code:** `PrettyChat.toc` (the two-number `## Interface:` line), `defaults/Defaults.lua` (the one
format-string list both clients share, [ARCHITECTURE.md](./ARCHITECTURE.md#per-client-features)),
`core/PrettyChat.lua` (`SnapshotOriginals`), `modules/Override.lua` (`ApplyStrings`),
`core/SkinSetup.lua` (`NS.DEFAULT_SKIN`).

**Setup.** Link the checkout into the Forever client once, from an elevated Windows prompt, then fully
restart the client:
`mklink /d "G:\Games\Blizzard\World of Warcraft\_forever_\Interface\AddOns\PrettyChat" "D:\Profile\Users\Tushar\Documents\GIT\PrettyChat"`.
Forever's SavedVariables are `_forever_/WTF/Account/<ACCOUNT>/SavedVariables/PrettyChat.lua`. Props: a
character that can loot, take money, gain currency, reputation and XP (with rested XP banked), and craft;
a group member to loot beside you (a two-word Forever name such as "Traxex Silentshot" is what to look
for); honor if the character can reach it.

- **FOREVER-1. The AddOns list.** At character select → **Ka0s Pretty Chat** is listed with its logo
  and is **not** marked *Out of date*, and "Load out of date AddOns" does not need to be ticked for it
  to load. Result: passed (owner, 2026-11-08)
- **FOREVER-2. A fresh install loads clean.** With no `PrettyChat.lua` in Forever's SavedVariables, log
  in → zero Lua errors and no `[PC] schema not ready yet` line, as INSTALL-1 on Retail. Result: passed (owner, 2026-11-08)
- **FOREVER-3. Loot, yours and a group member's.** Loot an item yourself → the line is in PrettyChat's
  `Loot | You | ...` layout. In a group, let the other player loot → `Loot | <name> | ...`, and a
  two-word Forever name reads whole ("Traxex Silentshot"), not cut at the space. Result: passed (owner, 2026-11-08)
- **FOREVER-4. Money and currency.** Loot money, then gain a currency → a `Money | ...` line and a
  `Currency | ...` line, each in PrettyChat's layout and colors. Result: passed (owner, 2026-11-08)
- **FOREVER-5. Reputation and experience.** Gain reputation, then kill a mob with rested XP banked → a
  reputation line and an `XP | ... (... exp ... bonus)` line, with the rested bonus filled in and no
  literal `%s` or `%d` left. Result: passed (owner, 2026-11-08)
- **FOREVER-6. Honor.** If the character can earn honor, earn some → an honor line in PrettyChat's
  layout. If honor is out of reach, write *not reachable* here. Result: passed (owner, 2026-11-08)
- **FOREVER-7. Tradeskill.** Craft an item → the Tradeskill line in PrettyChat's layout, with no Lua
  error. Result: passed (owner, 2026-11-08)
- **FOREVER-8. A category off gives the client's line back.** `/pc set Loot.enabled false`, loot an
  item → the line is the client's own sentence. `/pc set Loot.enabled true`, loot again →
  PrettyChat's layout, with no `/reload`. Result: passed (owner, 2026-11-08)
- **FOREVER-9. `/pc test`.** `/pc test` → the debug console fills with a block per category, as TEST-1
  on Retail. Every `Original:` line is the client's sentence, none reads `(original not available)`,
  and the footer reads `end of test output (94 strings shown)`. **Fail:** a placeholder or a count
  under 94 means a string is missing on Forever; record which, because it reopens the one-list
  decision ([ARCHITECTURE.md](./ARCHITECTURE.md#per-client-features)). Result: pending (amended 2026-12-14 at
  PC-23: 79 became 94; passed with 79, owner 2026-11-08)
- **FOREVER-10. The settings panel.** Out of combat, `/pc config` → the panel opens on the landing page.
  On Categories ▸ Loot, pick a string, edit its format and tick its Enable off and on → the Preview
  box follows, and the next loot line uses the edit. Reset the row. Result: passed (owner, 2026-11-08)
- **FOREVER-11. Profiles across a full restart.** On the Profiles page create `SmokeTest`, edit one Loot
  format, then **exit the client completely** and start it again → `SmokeTest` is still active and the
  edit is still there. The Profiles page names this character's profile key with no error. Delete
  `SmokeTest` afterwards. Result: passed (owner, 2026-11-08)
- **FOREVER-12. The default skin per client.** On a fresh Forever profile (Profiles ▸ new profile, or
  FOREVER-2's empty SavedVariables) → `/pc get skin.skin` reads `forever` and the Skin tab shows
  **WoW Forever**. On Retail, a fresh profile reads `ka0s` (**Ka0s Default**). Result: passed (owner, 2026-11-08)
- **FOREVER-13. The launcher.** The minimap button shows the logo; left-click opens the settings panel;
  right-click → the menu titled Ka0s Pretty Chat with **Enabled**, which works as LAUNCH-3 describes.
  Result: passed (owner, 2026-11-08)
- **FOREVER-14. Diagnostics.** `/pc diagnostics` → the report lands in the debug console with no
  `section <name> failed` line, as DIAG-1; its `client:` line reads `version=1.60.1` and
  `interface=16001`. Result: passed (owner, 2026-11-08)
- **FOREVER-15. The color after a `%s`.** TEST-8 on this client → the same Preview, the same green
  `Sample` in the list tooltip, and a looted item's live line agrees with the Preview about the color
  after the link. **Fail:** as TEST-8. Result: pass (owner-marked 2026-12-10)
- **FOREVER-16. The first-run picker's eye (TS-2 of `docs/test-sim/2026-12-09/`).** On a fresh Forever
  profile (as FOREVER-12) with the debug console closed, let the first-run skin picker open → the debug
  console opens holding `/pc test`'s sample with no report header and no chat pointer line, and the
  picker shows **WoW Forever** selected. Click the eye → the console hides; click it again → the same
  lines come back, with no second sample written. Press **Apply** → the picker and the console it opened
  both close. **Fail:** an empty console, a report header or chat pointer, a second sample, or a console
  left open after Apply. Result: pass (owner-marked 2026-12-10)
- **FOREVER-17. A First Aid skill-up (PC-23, issue #23).** On Forever, train First Aid and make a bandage
  until the skill rises → `Tradeskill | Skill Up | First Aid | <rank>` in chat, with no Lua error, and
  OVR-11's key check recorded for this client. Result: pass (owner-marked 2026-12-16)
- **FOREVER-18. A skill name previews as plain text (TS-1 of `docs/test-sim/2026-12-14/`).** TEST-9 on
  this client, with First Aid as the skill → the same orange `Sample` in the Preview, the same green after
  the New edit, and the live skill-up line agrees with the Preview. Record the other new lines met live as
  TEST-9 does. **Fail:** as TEST-9. Result: pass (owner-marked 2026-12-16)
- **FOREVER-19. The Categories gate notice (TS-2 of `docs/test-sim/2026-12-14/`).** On Forever with the
  **WoW Forever** skin, open Categories with *Enable PrettyChat* on and *General visibility* **Always** → no
  line above the category's Enable. Untick *Enable PrettyChat* → the Enable line, in the skin's warning
  color and readable on its background. Tick it, then set *General visibility* to **Never**, **Only in
  combat** and **Only out of combat** in turn → each one's line, as PANEL-10 words them; back to **Always**
  → gone. With Categories open, `/pc set General.visibility never` → the line appears without a click;
  `/pc set General.visibility always` → it goes. **Fail:** a missing or stale line, a color that does not
  read as a warning on the WoW Forever skin, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **FOREVER-20. The Window tab and the console's fade (FF-2, LibKa0s#98).** On Forever, PANEL-30, then
  DIAG-29 to DIAG-33, on this client and the WoW Forever skin. **Fail:** as those checks. Result: pass (owner-marked 2026-12-16)

## Non-English client

Run on a client set to **deDE or frFR**, the two the collection's other locale checks use
(ConsumableMaster LOC-1, KickCD LOC-1).

This addon's whole job is overwriting localized `_G` chat format strings, which is why it needs this
section more than most. `tests/test_defaults.lua` checks every override against Blizzard's real
signature, an override may ask for fewer conversions than Blizzard passes and never more, but the
signatures come from `GlobalStrings/`, an **enUS** dump. A locale whose string for the same global
carries fewer conversions, or orders them positionally, is checked against nothing. That file's
header records what the defect looks like in the wild: `FACTION_STANDING_INCREASED_GUARDIAN` put a
name into `%d` and raised for every user on a routine reputation gain.

English output is the design, not a defect: every override replaces the client's sentence with
PrettyChat's layout, and its labels (`Loot`, `Bonus`, `You`, `Money`) are hardcoded English. On a
German client the overridden lines read in English; do not file that. What these checks look for is
an error, an artifact, or the wrong original.

- **LOC-1. The snapshot holds the client's own strings.** `PrettyChat:SnapshotOriginals`
  (`core/PrettyChat.lua`) reads `_G[globalName]` at `OnEnable`. `/pc test formatstring
  LOOT_ITEM_SELF` → the `Original:` line is the client's own German (or French) sentence. **Fail:** an
  English `Original:` line; the snapshot reads something other than `_G`, and every restore hands
  players text their client never wrote. Record the `Original:` line verbatim for `LOOT_ITEM_SELF`,
  `CURRENCY_GAINED`, `LOOT_MONEY`, `FACTION_STANDING_INCREASED_GUARDIAN`,
  `COMBATLOG_XPGAIN_FIRSTPERSON`, `COMBATLOG_HONORGAIN`, `CREATED_ITEM` and `ERR_QUEST_REWARD_EXP_I`:
  their signatures on this locale exist nowhere in this repository. Result: pass (owner-marked 2026-10-10)
- **LOC-2. Disabling gives the client's strings back.** `/pc set General.enabled false`, then loot, gain
  reputation and take money → all three lines are the client's untouched German.
  `/pc set General.enabled true` and trigger them again → PrettyChat's layout. The restore arm is
  `PrettyChat:ApplyStrings` (`modules/Override.lua`). **Fail:** English lines while disabled; the same
  defect as LOC-1 seen from the other end. Result: pass (owner-marked 2026-10-10)
- **LOC-3. One real line per category, watching for the raise.** With every category enabled, trigger
  one line from each: loot an item, receive a currency, take money, gain reputation, gain XP while
  grouped (so the guardian and exhaustion variants fire), gain honor, craft something, complete a quest
  for its XP. Watch chat and the error frame together → eight lines in PrettyChat's layout and no Lua
  error. **Fail:** `bad argument #N to 'format'` (this locale passes fewer arguments than the enUS
  signature); a literal `%s`, `%d` or `%1$s` left in a line (a conversion nothing filled, or a
  positional form the override does not carry); a line in the client's own sentence while its category
  is enabled (see LOC-4). Result: pass (owner-marked 2026-10-10)
- **LOC-4. Globals this client does not define.** General ▸ **Test messages** and scan every `Original:` line →
  none reads the gray `(original not available)`. **Fail:** any `Original:` line that reads
  `(original not available)`; the panel's Original box shows the same placeholder for that string. It
  does not crash: the override writes a global nothing reads, silently, while the panel shows it
  enabled. Record every global that shows the placeholder; the list is the finding. Result: pass (owner-marked 2026-10-10)
- **LOC-5. Nothing else moved.** Run INSTALL-1, INSTALL-3, STATE-1 and TEST-4 to TEST-6 on this client →
  the same behavior as on English. **Fail:** any Lua error (a localized string reached code that
  assumed English). Result: pass (owner-marked 2026-10-10)

No sign-off exists for LOC-1 to LOC-4 without a non-English client: `tests/test_defaults.lua` compares
against an enUS dump by construction, `tests/test_locale.lua` checks this addon's own `NS.L` manifest
and never the client's string table, and the mock defines whatever globals the cases need, in English.
Until the pass runs, record this section as unrun, not as coverage.

## Pending sign-off

On 2026-10-10 the owner marked every check in this file as passed, recorded on its
`Result:` line as `pass (owner-marked 2026-10-10)`; a check that already carried a dated owner pass
keeps it. A check added or rewritten after that date is listed here until its `Result:` line records
a pass. On 2026-10-24 the owner reported that every check of the keybindings, settings layout and
frame layering run passed (items PC-LY and PC-ZS), recorded on each `Result:` line as
`pass (owner, 2026-10-24)`.

On 2026-10-30 the owner reported that every check of the skinning rollout (Ka0sAddonsCommonTasks
`docs/2026-10-29-SKINNING_ROLLOUT/`, PC-01 to PC-05), the skin overrides and the skin library follow-ups
(Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, PC-RV and PC-02, LibKa0s v1.81.0)
passed: SLASH-3, PANEL-7 and SKIN-1 to SKIN-18, each recorded on its `Result:` line as
`pass (owner-marked 2026-10-30)`.

On 2026-10-31 the owner reported that every check of the skin fonts and feedback run
(Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, PC-01, LibKa0s v1.82.0) and the font
pickers and skin faces run (Ka0sAddonsCommonTasks `docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`,
PC-F01 and PC-F02, LibKa0s v1.83.0) passed: SLASH-1, SLASH-3, SKIN-1, SKIN-2, SKIN-8, SKIN-16 and
SKIN-19 to SKIN-24, each recorded on its `Result:` line as `Owner reported pass, 2026-10-31`.

Pending from the findings remediation (Ka0sAddonsCommonTasks
`docs/2026-10-31-FINDINGS_REMEDIATION/`, FX-PC-SIZE and FX-PC-DEAD): DEGRADED-11 and SKIN-25, and from its media picker ruling (M3-MEDIA): SKIN-27.

Owed: RV-85 and SKIN-28 to SKIN-31 (FS-PC-RV, LibKa0s v1.85.0, 2026-11-01); SKIN-6, whose expected result moved with FS-PC-FIX (cause L2).

Owed from the owner's third smoke round (R3-FRIZ, 2026-11-02): SKIN-32, new, and SKIN-22, whose WoW Default face is now Ka0s Ubuntu, so its pass mark came off.

Owed from the owner's fourth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/`, R4-SEP, 2026-11-03): SKIN-33, new. DIAG-18's gray divider under the console's title is gone with it; the rest of DIAG-18 holds. From R4-RV3: RV-86, new.

Owed from the owner's fifth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, R5-RV, 2026-11-03): RV-87, new.

Owed from the owner's sixth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`, R6-RV, 2026-11-04): RV-88, new. From R6-RV2: RV-89, new. From R6-PV: SKIN-34, new, and SKIN-10, whose picker now has an eye and opens the console, so its pass mark came off.

On 2026-11-02 the owner reported that every check on the smoke lists of the full skinning run and its smoke feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/` and `docs/2026-11-01-SMOKE_FEEDBACK/`) passed, apart from DpsRace's clock font, the skinned look of the AceGUI Dropdown and the Ka0sMedia_Font and Ka0sMedia_Statusbar pickers, FadeNineSlice and IconBorder (`docs/2026-11-02-SMOKE_ROUND3/`, R3-SMOKE). Passed, recorded on each `Result:` line as `Passed (owner, 2026-11-02)`: RV-85, SKIN-6, SKIN-28, SKIN-29, SKIN-30 and SKIN-31.

On 2026-11-08 the owner reported that every check of the WoW Forever port (W2-PC-01, Ka0sAddonsCommonTasks `docs/2026-11-07-WOW_FOREVER_PORT_STEP5/04_WAVE2_SMOKE.md`) passed, with a Retail sanity pass: FOREVER-1 to FOREVER-14, each recorded on its `Result:` line as `passed (owner, 2026-11-08)`.

Owed from the adoption feedback run (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/`, AF-RV-PC, LibKa0s v1.107.0, 2026-11-19): RV-107, new.

Owed from the skin-defaults run (Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`, SD-RV-PC, LibKa0s v1.108.0, 2026-11-20): RV-108, new. From SD-SK-PC (owner ruling U-25): SKIN-35, new.

On 2026-11-24 the owner reported that both passed (run SKIN 11-20 of the owner's smoke sheet, a copy of `Ka0sPendingSmoke-2026-11-23.csv`), recorded on the owner's word on each `Result:` line as `passed (owner, 2026-11-24)`: RV-108 and SKIN-35.

Owed from the feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/`, FB-PC-01, LibKa0s v1.112.0, 2026-11-24): RV-112, new.

Owed from round 2 of the feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md`, FB2-PC-01, LibKa0s v1.113.0, 2026-11-24): RV-113, new.

Owed from the collection sweep (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, M5, 2026-12-08): SLASH-12 (PCS-2), new; STATE-7 (PCS-1), new; INSTALL-8 (PCS-4), new.

Owed from the collection sweep's re-vendor (M6, LibKa0s v1.129.0, 2026-12-08): RV-129, new; STATE-8 (PCS-25), new; STATE-7 again, since its retry is now the library's.

Owed from the test and sim mode re-look (`docs/test-sim/2026-12-09/`, TS-1, 2026-12-09): TEST-8, new; FOREVER-15, new. From TS-2: FOREVER-16, new.

Owed from the 2026-12-09 addon polish's re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, P4, LibKa0s v1.130.0, 2026-12-09): RV-130, new; RESET-14 (`O.RefuseInCombat`), new.

On 2026-12-10 the owner marked every PrettyChat check of the 2026-12-09 addon polish's smoke list (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/SMOKE.md`) as passed, recorded on each `Result:` line as `pass (owner-marked 2026-12-10)`: PANEL-7, PANEL-10 and RESET-3 as amended by the settings rework, TEST-8, RESET-14, RV-130, FOREVER-15 and FOREVER-16.

Owed from the 2026-12-13 issue batch's re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, RV-PC, LibKa0s v1.132.0, 2026-12-13): RV-132, new.

Owed from the 2026-12-13 issue batch (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, PC-20, issue #20, 2026-12-13): PANEL-10, whose footnote is now a gate notice drawn only while a master gate is closed, in orange, so its pass mark came off; PANEL-27, new. SKIN-1 and SKIN-6 no longer name the footnote among the gray notes (it left that list, nothing else moved), so they keep their passes; RV-129 and DIAG-19 now close a gate to see the notice.

Owed from the 2026-12-13 issue batch (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, PC-21, issue #21, 2026-12-13): PANEL-28, new.

Owed from the 2026-12-13 issue batch (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, PC-22, issue #22, 2026-12-14): PANEL-29, new; TEST-3, whose Loot block now carries the category-off line, so its pass mark came off.

Owed from the 2026-12-13 issue batch (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, PC-23, issue #23, 2026-12-14): OVR-11, OVR-12 and FOREVER-17, new; SLASH-3, SLASH-5 and FOREVER-9, whose counts grew with the fifteen new strings (208 rows, 94 strings), so their pass marks came off. PANEL-23's Tradeskill and Misc lists now continue past the entries it names, and PANEL-24's Tradeskill and Misc tab tooltips name more, but nothing either check names moved, so they keep their passes.

Owed from the 2026-12-13 issue batch's re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, M6 minimize rollout, RV133-PC, LibKa0s v1.133.0, 2026-12-14): RV-133, new.

Owed from the test and sim mode re-look (`docs/test-sim/2026-12-14/`, TS-1, 2026-12-14): TEST-9, new; FOREVER-18, new.

Owed from the test and sim mode re-look (`docs/test-sim/2026-12-14/`, TS-2, 2026-12-14): FOREVER-19, new.

Owed from the test and sim mode re-look (`docs/test-sim/2026-12-14/`, TS-3, 2026-12-14): TEST-10, new.

Owed from the fade and folded marker run's re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, FF-1, LibKa0s v1.134.0, 2026-12-15): RV-134, new.

Owed from the fade and folded marker run (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, FF-2, LibKa0s#98, 2026-12-15): PANEL-30, DIAG-29 to DIAG-33 and FOREVER-20, new; PANEL-7, whose General strip now reads three tabs (Window between Master controls and Skin), so its pass mark came off. SLASH-3's counts grew by the three window rows (211 rows, 221 lines); it was already pending.

Owed from owner feedback round 8b's re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`, R8B-RV1, LibKa0s v1.135.0, 2026-12-16): RV-135, new.

Owed from the test and sim mode re-look (`docs/test-sim/2026-12-16/`, TS-1, 2026-12-16): TEST-11, new, on both clients.

Owed from the test and sim mode re-look (`docs/test-sim/2026-12-16/`, TS-2, 2026-12-16): TEST-12, new, on both clients, a record row.

Owed from the perf, loads and windows run's re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, PL-RV-PrettyChat, LibKa0s v1.137.0, 2026-12-20): RV-137, new.

Owed from the same run's fixes (PL-R-PrettyChat, 2026-12-20): TEST-13, TEST-14, TEST-15 and PANEL-31, new.

Owed from the same run's review fixes (PL-R-PrettyChat, 2026-12-20): TEST-16 and PANEL-32, new.

Owed from the IS redesign and LibKa0s #140+ run (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, IR-RV-PrettyChat and IR-R-PrettyChat, LibKa0s v1.138.0, 2026-12-22): RV-138 and DIAG-34, new.

Owed from the LibKa0s v1.148.0 re-vendor (2026-12-28; `docs/revendor/2026-12-28-v1.148.0/`, RV-PC of Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`): PANEL-33 (Tool window scale) and PANEL-34 (the default a composed row's tooltip says), new; SLASH-3's counts grew by one row (212 rows, 222 lines), and it was already pending.

Owed from the LibKa0s v1.149.0 re-vendor (2026-12-29; `docs/revendor/2026-12-29-v1.149.0/`, R2-PC of Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`): PANEL-35 (the windows Tool window scale's tooltip names), new.

Owed from the test and sim data re-look of 2026-12-30 (`docs/test-sim/2026-12-30/`): TEST-17 and TEST-18, new.

Owed from the save box run (SB-PC-01 and SB-PC-02, Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`, `docs/revendor/2026-12-31-v1.151.0/`): PANEL-36 and PANEL-37, new; SLASH-9 and SLASH-11, whose refused text now stays in the New box, so their pass marks came off; SLASH-12 says the same.

Owed from the fixes of the 2026-12-31 audit (`docs/audits/2026-12-31/`, PC-117): SKIN-36, new, on both clients.

Owed from the settings review of 2026-12-30 (`docs/settings/2026-12-30/`): PANEL-38, PANEL-39 and PANEL-40, new, on both clients.

Owed from the debug coverage fixes of 2026-12-31 (`docs/debug-coverage/2026-12-30/`): DIAG-35 to DIAG-38, new, on both clients.

## Release load check

- **REL-LOAD-1. The release build loads clean on each client (releasing-§2.B7).** With Lua errors on
  (`/console scriptErrors 1`, or BugSack), log in to the world on Retail, then `/reload`; repeat on WoW
  Forever. No Lua error and no taint warning at login or after the reload, on either client. **Fail:**
  any Lua error naming this addon or LibKa0s, at login or after the reload.
  Result: Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)
