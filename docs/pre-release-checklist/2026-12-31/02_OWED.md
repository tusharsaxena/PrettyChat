# PrettyChat: owed before the release, 2026-12-31

## The owner, a decision

Answer these first. The fixes they allow change the build that the in-game checks run on.

**They block the release (5):**

- `DEBUG:unsafe:modules/Override.lua:ResetAll` (modules/Override.lua:484): DC-1: should Reset all settings stop counting changed settings when debug logging is off? Recommended: Yes. The standard allows no work for a log line while logging is off, so it blocks the release. A player would not notice the cost.
- `DEBUG:unsafe:core/PrettyChat.lua:OnProfileCopied` (core/PrettyChat.lua:153): DC-2: stop building debug text while logging is off? Recommended: Yes. The cost is too small to notice, but the rule has no exception, so it blocks the release.
- `DEBUG:missing:modules/Override.lua:ApplyStrings` (settings/Schema.lua:649): DC-3: should the log say how many messages a change rewrote, and why some were not? Recommended: Yes. It answers the most likely report, 'I changed a message and chat still shows the old one', without a second request to the player. Blocks the release: it is what the addon is for.
- `DEBUG:missing:core/Database.lua:RunMigrations` (core/Database.lua:202): DC-4: should an upgrade of the saved settings show in the log, with the reason when a step fails? Recommended: Yes. Without it, settings lost to an update cannot be told from settings never saved. Blocks the release.
- `DEBUG:missing:core/PrettyChat.lua:OnInitialize:OnProfileDeleted` (core/PrettyChat.lua:79): DC-5: should deleting a profile leave a log line? Recommended: Yes. One line per deletion. Blocks the release: it is data the player deletes.

**They change files, so the verdict stays blocked until each has an answer; *leave* is one (15):**

- `PC-104` (docs/ARCHITECTURE.md:413): Correct the ten stale facts in live docs and comments (05_EXECUTION_PLAN row S3-1; documentation-§5 MUST; Low)? Recommended: Yes: docs and comments only, no change in game.
- `PC-116` (tests/test_disabled.lua:296): Strengthen steps 5 and 8 of the disabled-state test (05_EXECUTION_PLAN row S2-1; slash-commands-§7 MUST; Low)? Recommended: Yes: tests only; the addon already behaves correctly.
- `PC-117` (core/PrettyChat.lua:287): Show the first-run skin picker a few seconds after login instead of during the login frame (05_EXECUTION_PLAN rows S1-1 to S1-3; performance-§13 MUST; Low)? Recommended: Yes: Ka0s KickCD already does it this way.
- `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` (docs/settings/2026-12-30/03_PROPOSAL.md:22): Adopt the drafted list of 9 things the settings panel keeps fixed on purpose, so later reviews stop asking about them? Recommended: Adopt all 9. Nothing a player sees changes.
- `SETTINGS:words:General/Master controls` (settings/Schema.lua:197): Reword the tooltips of Test messages and General visibility so they say what the two controls really do? Recommended: Yes. Both tooltips are wrong today.
- `SETTINGS:words:Categories/every tab` (settings/Schema.lua:427): Reword the tooltips on the category tabs, and gray each Enable switch while the whole addon is off? Recommended: Yes, both parts.
- `SETTINGS:words:Categories/Misc` (settings/Panel.lua:964): Show the Misc tab as Discoveries? Recommended: Yes, Discoveries.
- `DEBUG:missing:core/PrettyChat.lua:OnProfileChanged` (core/PrettyChat.lua:144): DC-6: name the profile switched to? Recommended: Yes. No line is added for a normal switch.
- `DEBUG:missing:diagnostics:globals` (modules/Diagnostics.lua:162): DC-7: should the diagnostics report show what an overwritten message holds now? Recommended: Yes. The text often gives away which addon wrote it. The report grows only when something was overwritten.
- `DEBUG:missing:diagnostics:timing` (modules/Diagnostics.lua:299): DC-8: put the page drawing times in the diagnostics report? Recommended: Yes. The library already has the section; it only has to be listed.
- `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` (core/SkinSetup.lua:378): DC-9: log what became of the first-run skin picker? Recommended: Yes, together with PC-117 if you accept that one.
- `DEBUG:missing:modules/Override.lua:ApplyStrings:untraced-flows` (docs/debug.md:101): DC-10: agree to leave six small flows out of the log, and list them in docs/debug.md? Recommended: Agree to all six. A line for any of them would not explain a bug.
- `SIM:2026-12-30:TS-2` (docs/test-sim/2026-12-30/03_FIX_LIST.md:27): Should the Test report say when General visibility is keeping messages from being rewritten? Recommended: Yes. One line, and it matches what the Categories page already says.
- `README:Tool window scale` (README.md:61 (Skins); settings/SchemaWindow.lua:47): Add one sentence to the README about Tool window scale, the new setting it never mentions? Recommended: Yes. The setting is new since 2.2.0 and a player has no other way to learn of it than opening the tab.
- `LAYOUT:settings/Panel.lua+tests/test_panel_categories.lua` (docs/automated-tests/RESULTS.md:144): Split the two files that have been over 1000 lines since 2.1.0? Recommended: No for 2.3.0: track them and split right after the release. The split moves about 600 lines of the settings page, and neither file has grown since 2.1.1.

**It blocks nothing (1):**

- `SETTINGS:gap:LibKa0s:texture row without bars` (libs/LibKa0s/OptionsAppearance.lua:142): Ask LibKa0s to leave the Texture row out of the Skin tab for an addon that draws no bars? Recommended: Yes, as a low-priority library item.

**To confirm or read:**

- The version, 2.3.0 (03_VERSION.md). An accepted answer that changes something a player sees means drafting the notes again.
- W1: 9 older open smoke checks, listed in 01_CHECKLIST.md.
- W2: 2 open enhancements, #24 and #19. The seed check built for `GlobalStrings` may already cover #24.
- W3: the `01-test-all` capture shows sample colors this version changes.
- PC-118, on GitHub: relabel issue #25 from `state:untriaged` to `state:done`, and note on #5 that the addon also targets WoW Forever.

## A command

- B4 and B15: `/dev-copilot:wow-pre-release PrettyChat`, once the questions are answered. It applies the answers, then records the 2.3.0 battery.
- B18: the same run applies the approved rows (by hand, `/dev-copilot:wow-debug-coverage fix`).
- B13: `/dev-copilot:sync-docs`, for the tags `Skin` and `TIMING` missing from docs/debug.md:71-86. Run it by hand: pre-release skips its docs step while nothing else has changed. The stale comments wait for PC-104.
- B16: README.md:61, `/dev-copilot:wow-readme apply`, which the same pre-release run does once `README:Tool window scale` is answered.
- W3, if you want it: `/dev-copilot:wow-screenshot-showcase`.

## The owner, in game

Run these after the accepted fixes are in, on that build. The fixes may add checks.

| Check | Where | Clients | Blocks | What |
|---|---|---|---|---|
| REL-LOAD-1 | docs/smoke-tests.md:1718 | Retail and Forever | B7 | log in and `/reload` with no Lua error; the last pass, 2026-12-25, is older than the 2.2.0 tag |
| SLASH-3 | docs/smoke-tests.md:129 | Retail | B8 | `/pc list` prints 212 settings in 222 lines |
| PANEL-35 | docs/smoke-tests.md:422 | Retail and Forever | B8 | the tooltip of Tool window scale names the right windows |
| TEST-17 | docs/smoke-tests.md:716 | Retail and Forever | B8 | names and sums of money in chat have the color the Preview shows |

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once a record reads ready (`/dev-copilot:wow-release` runs it).

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist again with `after-bump`.
