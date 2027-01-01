# PrettyChat: debug coverage, inventory, 2026-12-30

- **Standard:** v2.153.1
- **Evaluated:** a5d383ffb751ad8431a010cac4daa8c85bd8a23d
- **Clients:** Retail and WoW Forever, one code path with no client branches, so every row is for both
- **LibKa0s:** v1.150.0, vendored
- **The standard's text** was read from the sibling checkout, clean and equal to `origin/master` (2a41941c).

`main` marks a class debug-logging-§8 names. The rest is `minor`.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: saved data opened, upgraded, pruned; Blizzard's texts remembered; the launcher | `core/PrettyChat.lua:16`, `:219`, `:230`, `core/Database.lua:222` | main |
| F2 | The rewrite: 94 of the client's texts set to PrettyChat's or put back, and why each is not rewritten (addon off, visibility, category off, message off) | `modules/Override.lua:373`, `:312`, `settings/Schema.lua:648`, `:875` | main |
| F3 | Combat edges, when visibility depends on combat; the watcher armed, disarmed or refused | `modules/Override.lua:180`, `:197`, `:233` | main |
| F4 | Turned off and on, by switch, command or profile | `modules/Override.lua:332`, `:346`, `core/LifecycleSetup.lua` | main |
| F5 | A setting written; a format refused (wrong values, blank, broken percent sign) | `settings/Schema.lua:355`, `:387` | main |
| F6 | Resets: one message, the Categories page, everything | `modules/Override.lua:505`, `:427`, `:480`, `settings/Schema.lua:900` | main |
| F7 | A profile switched, copied, reset, deleted | `core/PrettyChat.lua:142`, `:150`, `:189`, `:79` | main |
| F8 | Settings opened, a category tab, a message picked in the list | `settings/Panel.lua:930`, `:974`, `:754` | main |
| F9 | Settings refused in combat | the library, through `settings/OptionsSetup.lua:328` | minor |
| F10 | Commands, and commands that say no | `settings/Slash.lua:664`, `:422`, `:459`, `:581`, `:618` | minor |
| F11 | The sample report, and the skin picker's sample | `settings/Panel.lua:253`, `:271` | minor |
| F12 | The first-run skin picker and the one-time skin notice | `core/SkinSetup.lua:369`, `:421` | minor |
| F13 | A look chosen or changed | `core/SkinSetup.lua`, `settings/SchemaSkin.lua` | minor |
| F14 | Errors a `pcall` of the addon caught | `core/Util.lua`, `settings/Schema.lua:774`, `settings/Panel.lua:824`, `core/Database.lua:186` | minor |

The addon has no timer, no `OnUpdate` and no simulator. Its test mode is the sample report.

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Migrate]` | `core/Database.lua:205`, `:208`, `:227` | versions and steps; keys pruned; data from a newer version | when it ran, but see DC-4 |
| `[Set]` | `core/PrettyChat.lua:152`, `:194`, `:197`, `modules/Override.lua:491`, `settings/Schema.lua:393`, `:395` | copied, reset, reset stopped by an error, a format refused | an event |
| `[Profile]` | `core/PrettyChat.lua:144` | switched, with the texts applied and restored | an event |
| `[Events]` | `modules/Override.lua:200`, `:203`, `:205` | watcher armed, disarmed, an event refused | on change |
| `[Visibility]` | `modules/Override.lua:182` | combat entered or left, and the texts applied and restored | one per edge, only when visibility depends on combat |
| `[UI]` | `settings/Panel.lua:754`, `:974`, `settings/Schema.lua:774`, `settings/Panel.lua:824` | tab, message picked, a page part that raised | an event, or once per error |
| `[Cmd]` | `settings/Slash.lua:37`, `:422`, `:459`, `:581`, `:618`, `:625`, `:636`, `:643`, `:654`, `:668`, `:671` | the command as typed; each refusal the addon decides | per command |
| `[Skin]` | `core/SkinSetup.lua:551` | what the skin library reports for this addon | an event |
| `[Test]` | `settings/Panel.lua:208`, `:216`, `:274` | the samples, asked for by the player and not gated | per report |

Written by the library, through the sink the addon hands it: `[Set]` from the write seam (`settings/Schema.lua:655`),
`[Cmd]` (`settings/Slash.lua:312`), `[Cfg]` (`settings/OptionsSetup.lua:328`), `[Launcher]` (`core/LauncherSetup.lua:169`,
`:175`), `[Lifecycle]` (`core/LifecycleSetup.lua:144`), `[TIMING]` (`settings/Panel.lua:755`, `:942`), and the `[Init]` summary
(`core/DebugLogSetup.lua:242`). All four descriptors that take the sink are given it.

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| `state` | enabled, stood down, visibility, schema, the combat watcher, refused events, a pending reset |
| `settings` | what differs from the defaults; categories and messages turned off |
| `globals` | how many of the client's texts hold what PrettyChat expects, and the names of those that do not |
| `apply` | how many texts would be rewritten and put back now |
| `snapshot` | whether Blizzard's texts were remembered, and any this client lacks |
| `drift` | shipped and stored formats that no longer fit the client's own text |
| `render` | whether each live text can be shown with sample values |
| `ui` | pages built, console shown, launcher |
| `addons` | known chat addons that are loaded |
