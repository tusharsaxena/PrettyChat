# Pretty Chat

![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.5_and_Forever_1.60.1-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/919766)
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-736%2F736_passing-green)

Supports Retail and WoW Forever. World of Warcraft tells you about loot, currency, gold, reputation, experience, honor and crafting in a stream of sentences that all look alike. PrettyChat rewrites them. The information doesn't change, but it's laid out and color-coded, so you can find the line you actually cared about while the chat window scrolls past you.

You can switch off, reword or recolor any message type, either in the in-game settings panel or from chat with `/pc`.

## Screenshots

**_Without Pretty Chat_**

![Without Pretty Chat](https://media.forgecdn.net/attachments/1936/719/prettychat-screenshot-01-png.png)

**_With Pretty Chat_**

![With Pretty Chat](https://media.forgecdn.net/attachments/1936/720/prettychat-screenshot-02-png.png)

## Usage

There's nothing to place, size or lock on the first run, because your chat window is the display. The next thing you loot turns up already rewritten, in whichever frame you read chat in: the stock one, ElvUI's or Glass's. The PrettyChat button on your minimap opens the settings. Its right-click menu switches the addon off and on, and also opens the settings or the skin picker.

Changing how a message reads takes four steps. The first three happen on the **Categories** page.

- Find the message. Pick a kind of message from the tabs across the top (Loot, Currency, Money and so on), then a line from the list down the left. Hover a tab to see which messages it holds, or a line in the list to see the game's own version of it filled in with sample values. The editor opens beside the list, with the game's wording in **Original** and yours in **New**.
- Write your version in the **New** box. The **Preview** box shows the finished line and updates as you type. Each `%s` previews as the word *Sample* in a green item link's color, ending its own color the way a real link does, so you can see what color your text picks up after the slot. Colors are part of the wording. To recolor a line, edit its `|cffRRGGBB…|r` codes in that same box.
- Keep the placeholders. The `%s` and `%d` are the slots the game drops the item name and the amount into. You can stop before the original's last one, and the line just comes out without whatever it carried. You can't add one, change one's type or reorder them. If you try, PrettyChat won't save your version and prints both sets of placeholders so you can see where yours differs.
- Try the whole set. `/pc test` writes every message to the debug console twice, the game's version above yours. Sending it there keeps a couple of hundred lines out of your chat window: chat gets one line saying how many were written. The **Test messages** button on the **General** page's **Master controls** tab does the same run. Add `category Loot` or `formatstring LOOT_ITEM_SELF` to the command to narrow it.

There's no test mode to switch on, since PrettyChat puts nothing on your screen to try out. The Preview box and `/pc test` are how you check your wording before real loot arrives.

Your version is only used while three switches are on: **Enable PrettyChat** on the General page's **Master controls** tab, the category's switch on its tab, and the message's own **Rewrite this message**. Turn any of them off and the game's original comes back, while your wording stays saved. A control that depends on another one says so at the end of its tooltip, and names the page when that switch lives somewhere else. The **General visibility** dropdown next to the master switch can also limit PrettyChat to combat, or to the time outside it.

The first time you log in on a profile, a small window asks you to pick a skin. The skin is the look of PrettyChat's debug console, the labels of the `/pc test` report in it included, and, if you want, its settings pages. It doesn't touch your chat lines, which keep the colors in their wording. `/pc skin` opens that window again whenever you like, as long as PrettyChat is switched on. Picking a skin from its list previews it straight away, **Apply** keeps it, and closing the window without applying puts back the one you had. PrettyChat has no window of its own, so the picker previews on the debug console: while the picker is up, the console opens beside it with a sample of every chat line PrettyChat rewrites, the eye button hides and shows the console, and closing the picker puts the console back as it was. You can also change the skin any time on the General page's **Skin** tab, along with the font, its outline, and whether the settings pages keep the game's own look, which they do until you say otherwise. The Ka0s skins are built in, and with EllesmereUI installed PrettyChat can wear its look instead.

Everything else is on the addon's page under Settings → AddOns, which `/pc` (or `/prettychat`) also opens, and `/pc help` lists every command.

## How it works

World of Warcraft builds each system message from a template, which is a `%s` or a `%d` with some words around it. Those templates are global strings with names like `LOOT_ITEM_SELF`, and the game's chat code looks one up every time it prints a line. PrettyChat overwrites the templates it covers with its own wording, so the line has already changed by the time any chat window sees it. Whatever addon draws the window gets the new line without having to do anything.

The placeholder rule comes from the same mechanism. Your template is handed the same arguments the game's template gets, in the same order. `string.format` ignores an argument nobody asked for, but it raises an error on a conversion with nothing behind it. So a wording that stops short is safe, and four of PrettyChat's own shipped wordings stop short of Blizzard's last placeholder on purpose. A wording that asks for one more than the game passes would blow up inside Blizzard's chat handler, on every matching message. That's why the conversions your wording does keep must match the original's in type and order, and only the tail may go missing. It's also why the check happens when you save and not in the preview. PrettyChat refuses the write, stores nothing, and prints both sets of placeholders so you can see where yours differs. A lone `%` that starts no placeholder (`100%`) gets the same refusal, since `string.format` raises on it too. Write `%%` for a literal percent sign.

Switching a message off doesn't throw your version away. PrettyChat stops applying it and puts the original template back, and your wording is still there when you switch the message on again. Every character starts on one shared profile, so one configuration covers every alt until you give one its own.

## FAQ

| Question | Answer |
|----------|--------|
| Does this work with ElvUI, Glass, or other chat addons? | Yes, and there's nothing to configure. PrettyChat changes the game's message templates before any chat window sees them, so whatever you use to display chat gets the tidy version automatically. |
| Why do some lines still look like the default? | Something's switched off. Check the master switch, the category, and that specific message. `/pc list` shows them all in one place. A switched-off message always shows its original. |
| I edited a message and now it looks broken. | Your version is missing or misusing the `%s` / `%d` placeholders. Copy the original wording from the panel and edit around the placeholders, or turn the message off to restore it. |
| Can I change the colors? | Yes. The colors are part of the wording. Each message's text carries WoW color codes (`\|cffRRGGBB…\|r`), so you recolor a line by editing those hex values in its **New** box on the settings panel. There's no separate color picker. (Editing from chat works too, but you have to double every `\|` to `\|\|`.) |
| How do I preview my edits without waiting for real loot? | There are two ways. On the settings panel, each message has a live **Preview** that updates as you type. From chat, `/pc test` writes a before/after sample of every message to the debug console. Add a category (`/pc test category Loot`) or one string (`/pc test formatstring LOOT_ITEM_SELF`) to narrow it down. While the addon is switched off, `/pc test` asks you to turn it back on, but the Preview and the General page's **Test messages** button keep working. |
| Where are my settings saved? | In a profile. Every character starts on the shared **Default** profile, so one configuration covers all of them. The **Profiles** page lets you create more, switch between them, copy one into another, and give a character, class, realm or faction its own. From chat, `/pc profile` lists your profiles and `/pc profile Name` switches to one you already have. The minimap button's shown or hidden choice isn't part of a profile, so switching never moves it. |
| What's the **Debug console** for? Do I need it? | No. It's there to help when you're filing a bug, nothing more. `/pc debug` (or the General-page toggle) opens a small on-screen log window. It starts empty because logging is off by default, and [Reporting a bug](#reporting-a-bug) says how to turn it on and copy out what it caught. Logging is session-only and resets on every reload. |

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| Nothing changed after installing | Make sure it's switched on by checking the master switch, the category, and the message (`/pc get General.enabled` should be `true`). Then run `/pc test`. If the preview looks formatted but real chat doesn't, another addon is changing the same messages after PrettyChat. |
| A message I edited looks broken | Your wording dropped or misused a `%s` / `%d` placeholder. Restore that one message with its **Reset message** button (or `/pc reset path`), or copy the original from the panel and edit around the placeholders. The Categories page's **Defaults** button also fixes it, but it resets every category tab, so you lose your edits in the other categories too. It asks first. |
| The settings panel won't open | `/pc config` opens it from chat. Wait until you're fully loaded in, and note that it won't open during combat. If the main page opens but a sub-page doesn't, click the sub-page's row in the settings list (**General**, **Categories** or **Profiles**). |
| I want a clean slate | For one message, use its **Reset message** button or `/pc reset path` (`/pc list` shows the paths). For every category's strings, use the Categories page's **Defaults** button, which asks first and then resets every category tab, not only the one you're looking at. For everything, use `/pc resetall`, **Reset all settings**, or the **Defaults** button on the General page (both buttons ask first). That resets the profile you're on, the same as **Reset Profile** on the Profiles page, and leaves your other profiles alone. |
| A reset popup I'd already opened did nothing when I clicked it | Resets are refused during combat, even from a popup that was open before the pull. Press the button again once combat ends. |
| I opened the debug console but it's empty | The window and logging are separate switches, and opening the window (`/pc debug`) doesn't start logging. Turn logging on first with `/pc debug on` or the **Debug** toggle inside the window, then reproduce the problem. To send it in, follow [Reporting a bug](#reporting-a-bug) below. |
| The "you create an item" messages are gone from the Loot tab | They're on the **Tradeskill** tab now, and only there. They used to appear on both tabs, but only the Tradeskill copy ever reached chat. If you had customized the Loot copy, your wording moved to the Tradeskill tab the first time you logged in on this version. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/pc debug on` and reproduce the bug.
- Type `/pc diagnostics`.
- If the debug window isn't open, open it with `/pc debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs and feature requests are tracked on GitHub: [https://github.com/tusharsaxena/PrettyChat/issues](https://github.com/tusharsaxena/PrettyChat/issues). Please file them there rather than in a comment, because that's where the project's to-do list actually lives.

## Version History

| Version | Date | Highlights |
|---------|------|------------|
| Unreleased | Unreleased | - PrettyChat now runs on WoW Forever as well as Retail<br>- Skins: a picker on your first login on a profile changes the look of the debug console and, if you want, the settings pages. `/pc skin` or **Open skin selector** in the minimap button's menu brings it back<br>- A new **Skin** tab on the General page for the skin, font, font outline and texture, or EllesmereUI's look when it's installed<br>- The Categories list is in a more useful order with plainer names, hovering a line shows the game's own version of it, and each tab's tooltip says what it holds<br>- Plainer words on the settings pages: a message's switch is now **Rewrite this message**, its reset is **Reset message**, and the General page's **Test** button is **Test messages**<br>- A setting that depends on another one names it at the end of its tooltip, with the page when it lives elsewhere<br>- The Preview shows each `%s` as *Sample* in a link's color, so you can see what color your text picks up after it<br>- A wording with a lone `%` is refused when you save it, instead of breaking the message<br>- `/pc test` and **Test messages** leave one line in chat saying how many messages they wrote, and the report's labels follow your skin<br>- The Categories **Defaults** popup now lists everything it resets, and both reset popups are refused during combat<br>- `/pc resetall` now says plainly that it reset the profile you're on<br>- Updated for game patch 12.1.5 |
| 1.7.0 | 2026-10-09 | - A new **Profiles** page where you can create, copy, switch, delete and reset profiles<br>- `/pc profile` lists your profiles and `/pc profile <name>` switches to one, and both work while PrettyChat is disabled<br>- The **Defaults** button on the Categories page now asks before it resets every tab<br>- Clearing a format box and pressing Enter no longer saves a blank message; PrettyChat tells you to use **Reset** to get the default back<br>- Going back to an older PrettyChat no longer deletes the custom wordings and switched-off messages a newer version saved<br>Checked before release with lint, the automated tests and a complexity scan. The performance suite was skipped, not measured: PrettyChat does no work during combat, so it has a ratified exemption (performance-§12) and ships no performance scenarios. |
| 1.6.0 | 2026-09-27 | - A minimap button, plus a broker entry for Titan Panel, Bazooka or ElvUI data texts: left-click opens the settings, right-click offers an **Enabled** switch, and the tooltip shows the version and whether PrettyChat is on<br>- `/pc disable` turns PrettyChat off completely and puts every original chat string back; `/pc enable` turns it on again<br>- `/pc diagnostics` writes a report you can attach to a bug report, and the README has a new "Reporting a bug" section<br>- `/pc test` now writes to the debug console, as the **Test** button does, and a bare `/pc` opens the settings<br>- "You create an item" messages now live only on the Tradeskill tab (a custom wording moves over on its own), and the **Defaults** buttons reset the whole page<br>Checked before release with lint, the automated tests and a complexity scan. The performance suite was skipped, not measured: PrettyChat does no work during combat, so it has a ratified exemption (performance-§12) and ships no performance scenarios. |
| 1.5.0 | 2026-09-10 | - The rewritten strings are now a searchable list beside the editor, with **Test** next to the reset<br>- The eight category pages became eight tabs on one **Categories** page<br>- A format with a placeholder the game cannot fill is now refused when you save it, instead of failing when the message prints<br>- Updated for game patch 12.1.0 |
| 1.4.0 | 2026-07-12 | - Added an on-screen debug console (`/pc debug`, or the new General-page **Debug console** toggle), a session-only log window for troubleshooting. Fixed the per-category **Defaults** button, and made a message's **Reset** restore its on/off state too. Updated for the current game patch. |
| 1.3.0 | 2026-05-03 | - Rebuilt the settings panel: a page per category plus a General page (master Enable, Test, Reset All), a logo-and-commands landing page, and a cleaner layout for each message. Added the `/pc` commands (`help`, `list`, `get`, `set`, `reset`, `resetall`, `test`) so you can change any setting from chat, plus a `[PC]` tag on the addon's chat output. |
| 1.2.0 | 2026-04-24 | - Added a searchable reference of the game's message strings to the settings panel. |
| 1.1.0 | 2026-02-14 | - Made the game's message formats editable from the settings panel. |
| 1.0.0 | 2026-02-14 | - Updated for WoW Midnight. |
| 0.0.3 | 2023-10-05 | - Initial release. |

## Credits

The debug console's copy, clear and close marks, the skin picker's settings mark and the small marks
beside skinned controls are from [Open Iconic](https://github.com/iconic/open-iconic) by Waybury, licensed under the MIT License.
The icons ship inside the bundled LibKa0s payload, with their license beside them.
