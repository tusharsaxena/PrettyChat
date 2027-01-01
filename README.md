# Pretty Chat (Retail and Forever)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
![CurseForge Version](https://img.shields.io/curseforge/v/919766)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-820%2F820_passing-green)](docs/automated-tests/RESULTS.md)

![Pretty Chat: Loot and currency lines you can read at a glance](https://media.forgecdn.net/attachments/2505/463/prettychat-showcase-webp.webp)

World of Warcraft tells you about loot, currency, gold, reputation, experience, honor, crafting and skill-ups, new spells and collection unlocks in a stream of sentences that all look alike. PrettyChat rewrites them. The information doesn't change, but it's laid out and color-coded, so you can find the line you actually cared about while the chat window scrolls past you.

You can switch off, reword or recolor any message type, either in the in-game settings panel or from chat with `/pc`.

Supports Retail and WoW Forever.

## Screenshots

**_Chat lines you can actually read_**

![Chat lines you can actually read](https://media.forgecdn.net/attachments/2505/464/prettychat-showcase-01-jpg.jpg)

**_Same facts, laid out_**

![Same facts, laid out](https://media.forgecdn.net/attachments/2505/465/prettychat-showcase-02-jpg.jpg)

**_Your wording, your colors_**

![Your wording, your colors](https://media.forgecdn.net/attachments/2505/466/prettychat-showcase-03-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/467/prettychat-showcase-04-jpg.jpg)

## Usage

### Getting started

There's nothing to place or lock, because your chat window is the display. The next thing you loot turns up already rewritten, in whichever frame you read chat in: the stock one, ElvUI's or Glass's. The PrettyChat minimap button opens the settings, and its right-click menu switches the addon off and on or opens the skin picker. Titan Panel, Bazooka and ElvUI data texts can show the same entry as a broker, and the **Minimap button** switch on the General page's **Master controls** tab hides the minimap one.

### The Categories page

Changing how a message reads happens on the **Categories** page.

- Find the message. Pick a tab across the top (Loot, Currency, Money and so on), then a line from the list on the left. Hover a tab to see which messages it holds, or a line to see the game's own version filled in with sample values. A tab whose category switch is off is grayed, so you can see which categories are off without opening them. The editor shows the game's wording in **Original** and yours in **New**.
- Write your version in **New**, then press Enter or click **Okay** to store it. The **Preview** box then shows the result. Each `%s` previews as the word *Sample* in a green item link's color, so you can see what color your text picks up after the slot. A name (a skill, zone, faction, creature or player) or a sum of money is not a link, so its *Sample* takes your own color, as the live line will. Colors are part of the wording: to recolor a line, edit its color codes in the same box. The box shows every `|` doubled, so a code reads `||cffRRGGBB…||r`, and you type `||` for each `|` you add.
- Keep the placeholders. The `%s` and `%d` are the slots the game fills with the item name and the amount. You can stop before the original's last one, and the line comes out without whatever it carried. You can't add one, change one's type or reorder them. If you try, PrettyChat won't save your version and prints both sets of placeholders so you can see where yours differs.

### Test messages

PrettyChat puts nothing on your screen, so it has no test mode. The Preview box and `/pc test` are how you check your wording before real loot arrives: the command writes every message to the debug console twice, the game's version above yours, and leaves one line in chat saying how many it wrote. The **Test messages** button on the General page's **Master controls** tab does the same. Add `category Loot` or `formatstring LOOT_ITEM_SELF` to narrow it. Each Categories tab has a **Test this category** button beside its Enable switch that writes just that category, and says so when the category is switched off.

### The three switches

Your version is only used while three switches are on: **Enable PrettyChat** on the General page's **Master controls** tab, the category's switch on its tab, and the message's own **Rewrite this message**. Turn any of them off and the game's original comes back, with your wording still saved. `/pc disable` and `/pc enable` flip the master switch from chat. A control that depends on another says so in its tooltip. The **General visibility** dropdown next to the master switch can limit PrettyChat to combat or to the time outside it, or turn it off. While either one holds PrettyChat back, the Categories page says so in an orange line at the top.

### Skins

The first time you log in on a profile, a small window asks you to pick a skin. The skin sets the look of the debug console and, if you want, the settings pages, which keep the game's own look until you say otherwise. It never touches your chat lines. `/pc skin` opens the picker again while PrettyChat is switched on. Since PrettyChat has no window of its own, the debug console opens beside the picker with a sample of every line PrettyChat rewrites, and the eye button hides and shows it. Picking a skin previews it at once, **Apply** keeps it, and closing without applying puts back the old skin and the console as they were. The General page's **Skin** tab also sets the skin, the font and its outline. If the debug console, its copy window or the picker is too small to read or takes up too much room, change **Tool window scale** on the **Window** tab. With EllesmereUI installed, PrettyChat can wear its look instead.

Everything else is on the addon's page under Settings → AddOns, which `/pc` (or `/pc config`, or `/prettychat`) also opens, and `/pc help` (or `/prettychat help`) lists every command.

## How the rewriting works

World of Warcraft builds each system message from a named template, such as `LOOT_ITEM_SELF`: a `%s` or a `%d` with some words around it. The game looks the template up every time it prints the line. PrettyChat overwrites the templates it covers with its own wording, so the line has already changed by the time any chat window sees it, and whatever addon draws the window needs no setup.

The placeholder rule comes from the same trick. Your wording gets the same values as the game's template, in the same order. The game ignores a value nobody asked for, but throws an error on a placeholder with nothing to fill it. A wording that stops short is safe (four of PrettyChat's own do it on purpose), while one that asks for an extra value would break inside Blizzard's chat code on every matching message. That's why the check happens when you save, not in the preview. A lone `%` that starts no placeholder (`100%`) is refused for the same reason; write `%%` for a literal percent sign.

Switching a message off puts the original template back and keeps your wording for when you switch it on again. Every character starts on one shared profile, so one configuration covers every alt until you give one its own.

## FAQ

| Question | Answer |
|----------|--------|
| Does this work with ElvUI, Glass, or other chat addons? | Yes, and there's nothing to configure. PrettyChat changes the game's message templates before any chat window sees them, so whatever you use to display chat gets the tidy version automatically. |
| Why do some lines still look like the default? | Something's switched off. Check the master switch, the category, and that specific message. `/pc list` shows them all in one place. A switched-off message always shows its original. |
| Can I change the colors? | Yes, by editing the color codes in the message's **New** box. There's no separate color picker. In the box and in `/pc set` every `\|` is written doubled, so a code reads `\|\|cffRRGGBB…\|\|r`. |
| Can I preview edits while PrettyChat is switched off? | Yes. `/pc test` asks you to turn the addon back on, but each message's **Preview** and the General page's **Test messages** button keep working. |
| Where are my settings saved? | In a profile. Every character starts on the shared **Default** profile, so one configuration covers all of them. The **Profiles** page lets you create more, switch between them, copy one into another, and give a character, class, realm or faction its own. From chat, `/pc profile` lists your profiles and `/pc profile Name` switches to one you already have. The minimap button's shown or hidden choice isn't part of a profile, so switching never moves it. |
| What's the **Debug console** for? Do I need it? | No. It shows `/pc test` output and helps when you file a bug. `/pc debug` (or the General-page toggle) opens it. It fades in and out; the General page's **Window** tab turns the fade off or sets how long it takes. Logging is off by default, session-only and reset on every reload; [Reporting a bug](#reporting-a-bug) says how to turn it on. |

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| Nothing changed after installing | Make sure it's switched on by checking the master switch, the category, and the message (`/pc get General.enabled` should be `true`). Then run `/pc test`. If the preview looks formatted but real chat doesn't, another addon is changing the same messages after PrettyChat. |
| A message I edited looks broken | Your wording dropped or misused a `%s` / `%d` placeholder. Restore that message with its **Reset message** button (or `/pc reset path`), or copy the original from the panel and edit around the placeholders. |
| The settings panel won't open | `/pc config` opens it from chat. Wait until you're fully loaded in, and note that it won't open during combat. If the main page opens but a sub-page doesn't, click the sub-page's row in the settings list (**General**, **Categories** or **Profiles**). |
| I want a clean slate | For one message, use its **Reset message** button or `/pc reset path` (`/pc list` shows the paths). The Categories page's **Defaults** button resets every category tab, not only the one you're looking at. For everything, use `/pc resetall`, **Reset all settings**, or the General page's **Defaults** button. That resets the profile you're on, like **Reset Profile** on the Profiles page, and leaves your other profiles alone. The Defaults and reset-all buttons ask first. |
| A reset popup I'd already opened did nothing when I clicked it | Resets are refused during combat, even from a popup that was open before the pull. Press the button again once combat ends. |
| I opened the debug console but it's empty | The window and logging are separate switches, and opening the window (`/pc debug`) doesn't start logging. Turn logging on first with `/pc debug on` or the **Debug** toggle inside the window, then reproduce the problem. To send it in, follow [Reporting a bug](#reporting-a-bug) below. |
| The "you create an item" messages are gone from the Loot tab | They're on the **Tradeskill** tab now. Only that copy ever reached chat, and a custom wording on the old Loot copy moved over on its own. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/pc debug on` and reproduce the bug.
- Type `/pc diagnostics`.
- If the debug window isn't open, open it with `/pc debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs and feature requests are tracked on GitHub: [https://github.com/tusharsaxena/PrettyChat/issues](https://github.com/tusharsaxena/PrettyChat/issues). Please file them there rather than in a comment; that's where the to-do list lives.

## Version History

| Version | Date | Highlights |
|---------|------|------------|
| 2.3.0 | 2027-01-02 | - Added **Tool window scale** to the General page's **Window** tab. It sets the size of the debug console, its copy window and the skin picker, from half to double<br>- Fixed the Preview, `/pc test` and the skin picker's sample showing names and sums of money in an item link's green. They now take the color your wording sets<br>- On a first login the skin picker opens a few seconds after you load in, or once the fight is over if you log in during combat<br>- The **Misc** tab on the Categories page is now called **Discoveries**. Commands still use `Misc`<br>- `/pc test` says when General visibility is keeping messages from being rewritten, and `/pc diagnostics` shows the text another addon has put over one of PrettyChat's messages |
| 2.2.0 | 2026-12-26 | - Test messages, Test this category and the skin picker's sample now fill the debug console over a few frames, so clicking Test or logging in for the first time no longer hitches<br>- Picking a string in the Categories list redraws only the editor beside it, not the whole page<br>- `/pc diagnostics` started while a test report is still filling waits for it to finish |
| 2.1.0 | 2026-12-17 | - Restyled fifteen more lines: skill-ups, newly learned skills, recipes and spells, zone discoveries, and new mounts, pets, toys, heirlooms, appearances and Warband scenes<br>- Each Categories tab has a **Test this category** button beside its Enable switch, and the tab of a category you switched off is grayed out<br>- The Categories page shows its note only while Enable PrettyChat is off or General visibility is not Always, and names the setting that is keeping messages from being rewritten<br>- The debug console fades in and out, timed (or turned off) on a new **Window** tab on the General page<br>_Checked by lint, tests and complexity. The perf suite was skipped, not measured: the addon has no combat path to time, under its ratified `performance-§12` exemption._ |
| 2.0.0 | 2026-12-13 | - PrettyChat now runs on WoW Forever as well as Retail<br>- Added skins. A picker on your first login sets the look of the debug console and, if you want, the settings pages. `/pc skin`, **Open skin selector** on the minimap button's menu and a new **Skin** tab on the General page change it later<br>- The Categories list is in a more useful order with plainer names, hovering a line shows the game's own version of it, and the Preview shows each `%s` as *Sample* in a link's color<br>- A wording with a lone `%` is now refused when you save it instead of breaking the message, and both reset popups are refused during combat<br>- `/pc test` and **Test messages** leave one line in chat saying how many messages they wrote. Updated for game patch 12.1.7<br>_Checked by lint, tests and complexity. The perf suite was skipped, not measured: the addon has no combat path to time, under its ratified `performance-§12` exemption._ |
| 1.7.0 | 2026-10-09 | - A new **Profiles** page where you can create, copy, switch, delete and reset profiles<br>- `/pc profile` lists your profiles and `/pc profile name` switches to one, and both work while PrettyChat is disabled<br>- The **Defaults** button on the Categories page now asks before it resets every tab<br>- Clearing a format box and pressing Enter no longer saves a blank message; PrettyChat tells you to use **Reset** to get the default back<br>- Going back to an older PrettyChat no longer deletes the custom wordings and switched-off messages a newer version saved |
| 1.6.0 | 2026-09-27 | - A minimap button, plus a broker entry for Titan Panel, Bazooka or ElvUI data texts: left-click opens the settings, right-click offers an **Enabled** switch, and the tooltip shows the version and whether PrettyChat is on<br>- `/pc disable` turns PrettyChat off completely and puts every original chat string back; `/pc enable` turns it on again<br>- `/pc diagnostics` writes a report you can attach to a bug report, and the README has a new "Reporting a bug" section<br>- `/pc test` now writes to the debug console, as the **Test** button does, and a bare `/pc` opens the settings<br>- "You create an item" messages now live only on the Tradeskill tab (a custom wording moves over on its own), and the **Defaults** buttons reset the whole page |
| 1.5.0 | 2026-09-10 | - The rewritten strings are now a searchable list beside the editor, with **Test** next to the reset<br>- The eight category pages became eight tabs on one **Categories** page<br>- A format with a placeholder the game cannot fill is now refused when you save it, instead of failing when the message prints<br>- Updated for game patch 12.1.0 |
| 1.4.0 | 2026-07-12 | - Added an on-screen debug console (`/pc debug`, or the new General-page **Debug console** toggle), a session-only log window for troubleshooting. Fixed the per-category **Defaults** button, and made a message's **Reset** restore its on/off state too. Updated for the current game patch. |
| 1.3.0 | 2026-05-03 | - Rebuilt the settings panel: a page per category plus a General page (master Enable, Test, Reset All), a logo-and-commands landing page, and a cleaner layout for each message. Added the `/pc` commands (`help`, `list`, `get`, `set`, `reset`, `resetall`, `test`) so you can change any setting from chat, plus a `[PC]` tag on the addon's chat output. |
| 1.2.0 | 2026-04-24 | - Added a searchable reference of the game's message strings to the settings panel. |
| 1.1.0 | 2026-02-14 | - Made the game's message formats editable from the settings panel. |
| 1.0.0 | 2026-02-14 | - Updated for WoW Midnight. |
| 0.0.3 | 2023-10-05 | - Initial release. |

## Credits

The debug console's copy, clear, minimize, expand and close marks, the skin picker's settings mark and the small marks
beside skinned controls are from [Open Iconic](https://github.com/iconic/open-iconic) by Waybury, licensed under the MIT License.
Only the icons the addon draws are shipped, with their license beside them.
