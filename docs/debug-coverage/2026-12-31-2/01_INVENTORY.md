# PrettyChat: debug coverage, inventory, 2026-12-31, second run

- **Standard:** v2.154.0
- **Evaluated:** 98ab2204775cc5c3a11ab2f407be51af89400392
- **Clients:** Retail and WoW Forever, one code path with no client branches, so every row is for both
- **LibKa0s:** v1.152.0, vendored
- **The standard's text** was read from the sibling checkout, clean and equal to `origin/master` (e0d5927b). Its `debug-logging` and
  `releasing` sections have not changed since v2.153.1, the version of the last bundle. Of `debug-logging`, §4 and §8 to §10 were read again;
  the rest of the standard was compared by its diff.

This is the second check of the day, after `docs/debug-coverage/2026-12-31/`. `main` marks a class debug-logging-§8 names. The rest is
`minor`.

## What changed since the last bundle

- The New format box is AceGUI's own box again: Enter or Okay hands the text to the write seam at once. A stored text leaves `[Set]`,
  and a refused one its reason, as before (`settings/Panel.lua:456`, `settings/Schema.lua:405`).
- No text waits unsaved in the addon any more, so a reset and a profile switch have none to drop.
- The list of messages of a category is built once and kept (`settings/Panel.lua:574`). No new flow.
- LibKa0s v1.152.0 removes the settings save box. Its diff touches no debug or trace line.
- No debug line and no report section of the addon was added, changed or removed. Line numbers below are of the commit above.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: saved data opened, upgraded, pruned; Blizzard's texts remembered; the launcher | `core/PrettyChat.lua:16`, `:241`, `:272`, `core/Database.lua:235` | main |
| F2 | The rewrite: 94 of the client's texts set to PrettyChat's or put back, and why each is not rewritten (addon off, visibility, category off, message off) | `modules/Override.lua:374`, `:313`, `:453`, `settings/Schema.lua:670`, `:898` | main |
| F3 | Combat edges, when visibility depends on combat; the watcher armed, disarmed or refused | `modules/Override.lua:180`, `:198`, `:234` | main |
| F4 | Turned off and on, by switch, command or profile | `modules/Override.lua:333`, `:347`, `core/LifecycleSetup.lua` | main |
| F5 | A setting written; a format refused (wrong values, blank, broken percent sign) | `settings/Schema.lua:372`, `:405` | main |
| F6 | Resets: one message, the Categories page, everything | `modules/Override.lua:545`, `:466`, `:520`, `settings/Schema.lua:923` | main |
| F7 | A profile switched, copied, reset, deleted | `core/PrettyChat.lua:145`, `:165`, `:208`, `:157` | main |
| F8 | Settings opened, a category tab, a message picked in the list | `settings/Panel.lua:943`, `:987`, `:761` | main |
| F9 | Settings refused in combat | the library, through `settings/OptionsSetup.lua:328` | minor |
| F10 | Commands, and commands that say no | `settings/Slash.lua:677`, `:422`, `:459`, `:581`, `:618` | minor |
| F11 | The sample report, and the skin picker's sample | `settings/Panel.lua:271`, `:254` | minor |
| F12 | The first-run skin picker and the one-time skin notice | `core/PrettyChat.lua:262`, `core/SkinSetup.lua:453`, `:430` | minor |
| F13 | A look chosen or changed | `core/SkinSetup.lua`, `settings/SchemaSkin.lua` | minor |
| F14 | Errors a `pcall` of the addon caught | `core/Util.lua:77`, `settings/Schema.lua:795`, `settings/Panel.lua:831`, `core/Database.lua:179` | minor |

The addon has no `OnUpdate` and no simulator. Its timers are the library's, and one next-frame layout pass on the settings pages.
Its test mode is the sample report.

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Migrate]` | `core/Database.lua:213`, `:215`, `:222`, `:241` | versions and steps; keys pruned; a failed step and its reason; data from a newer version | when it happened; held until logging is on |
| `[Set]` | `core/PrettyChat.lua:158`, `:167`, `:213`, `:216`, `modules/Override.lua:531`, `settings/Schema.lua:410`, `:412` | deleted, copied, reset, reset stopped by an error, a format refused | an event |
| `[Apply]` | `modules/Override.lua:457` | how many texts are rewritten and put back, and why | on change |
| `[Profile]` | `core/PrettyChat.lua:148`, `:150` | the profile switched to, with the texts applied and restored, or stopped by an error | an event |
| `[Events]` | `modules/Override.lua:201`, `:204`, `:206` | watcher armed, disarmed, an event refused | on change |
| `[Visibility]` | `modules/Override.lua:182` | combat entered or left, and the texts applied and restored | one per edge, only when visibility depends on combat |
| `[UI]` | `settings/Panel.lua:761`, `:987`, `:832`, `settings/Schema.lua:797` | tab, message picked, a page part that raised | an event, or once per error |
| `[Cmd]` | `settings/Slash.lua:37`, `:422`, `:459`, `:581`, `:618`, `:625`, `:636`, `:643`, `:654`, `:668`, `:671` | the command as typed; each refusal the addon decides | per command |
| `[Skin]` | `core/SkinSetup.lua` (`tracePicker`, `noticeStore`), `:588` | the first-run picker shown, held, queued, or its wait over; what the skin library reports for this addon | an event; the login's ones are held until logging is on |
| `[Test]` | `settings/Panel.lua:208`, `:216`, `:274` | the samples, asked for by the player and not gated | per report |

Written by the library, through the sink the addon hands it: `[Set]` from the write seam (`settings/Schema.lua:678`),
`[Cmd]` (`settings/Slash.lua:312`), `[Cfg]` (`settings/OptionsSetup.lua:328`), `[Launcher]` (`core/LauncherSetup.lua:169`,
`:175`), `[Lifecycle]` (`core/LifecycleSetup.lua:144`), `[TIMING]` (`settings/Panel.lua:762`, `:955`), and the `[Init]` summary
(`core/DebugLogSetup.lua`). All four descriptors that take the sink are given it.

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| `state` | enabled, stood down, visibility, schema, the combat watcher, refused events, a pending reset |
| `settings` | what differs from the defaults; categories and messages turned off |
| `globals` | how many of the client's texts hold what PrettyChat expects, and what each of the others holds now |
| `apply` | how many texts would be rewritten and put back now |
| `snapshot` | whether Blizzard's texts were remembered, and any this client lacks |
| `drift` | shipped and stored formats that no longer fit the client's own text |
| `render` | whether each live text can be shown with sample values |
| `ui` | pages built, console shown, launcher |
| `timing` | how long each Categories page took to draw, the library's own section |
| `addons` | known chat addons that are loaded |
