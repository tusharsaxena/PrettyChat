# PrettyChat: debug coverage, fix list, 2026-12-30

Ten findings: 5 block a release (2 unsafe, 3 missing) and 5 do not (all missing). All are for both clients. The newest
audit (`docs/audits/2026-12-30/`) lists none of them, and there is no earlier bundle.

## Blocks a release

### DC-1: Count a reset's changed settings only while logging is on

- **Id:** `DEBUG:unsafe:modules/Override.lua:ResetAll`
- **Flow:** F6. **Where:** `modules/Override.lua:484`, `core/PrettyChat.lua:177`. **Rule:** debug-logging-§4
- **Before:** *Reset all settings* reads all 212 settings twice, only to put a row count in one log line, with logging off too.
- **After:** The count is taken only while logging is on. The line does not change: `[Set] reset profile 'Default' to defaults (3 rows)`
- **How often:** once per reset. No change to the line counts.
- **Test:** logging off, a reset: no count. Logging on: the same line, once, also when the reset raises.

The parked record also tells the addon that the reset was logged, and the report prints it (`modules/Diagnostics.lua:102`). It
has to stay when no count is taken.

### DC-2: Stop building debug text while logging is off

- **Id:** `DEBUG:unsafe:core/PrettyChat.lua:OnProfileCopied`
- **Flow:** F5, F7, F8, F14. **Where:** `core/PrettyChat.lua:153`, `modules/Override.lua:492`, `settings/Schema.lua:396`,
  `:774`, `settings/Panel.lua:824`, `:942`. **Rule:** debug-logging-§4
- **Before:** A profile copy, a reset stopped by an error, a format refused for its values, a page part that raised, and each
  category page drawn turn values into text before anything checks whether logging is on.
- **After:** They pass plain values, or build the text behind the check. The lines read as they do now. The page timer gets its
  label from a list made once.
- **How often:** once per such event. No change to the line counts.
- **Test:** logging off, each path played: no text is made for the debug call. Logging on: the same lines.

The cost of DC-1 and DC-2 is too small to notice. They block because the standard blocks every row of this kind.

### DC-3: Say what a change did to the messages, and why it did nothing

- **Id:** `DEBUG:missing:modules/Override.lua:ApplyStrings`
- **Flow:** F2, F4. **Where:** `settings/Schema.lua:649`, `:896`, `modules/Override.lua:315`, `:373`. **Rule:** debug-logging-§8
- **Before:** `[Set] Money.YOU_LOOT_MONEY.format = Money: %s!`, and nothing more, though Money was off and the text was not used. The
  same with visibility at Never.
- **After:** one more line, only when the outcome differs from the last one logged:
  `[Apply] applied 86 restored 8 (off: Money)`, `[Apply] applied 0 restored 94 (visibility 'never')`,
  `[Apply] applied 0 restored 94 (stood down)`, `[Apply] applied 93 restored 1 (1 message off)`
- **How often:** on change. The first change after logging is turned on always states it. By reading the measured session it adds about a dozen
  lines to the 72, and none to the steady state.
- **Test:** each reason played, one line each; 100 re-applies and 20 format edits with the same outcome add nothing; logging off
  builds nothing.

A combat edge and a profile switch already carry these counts in their own line and write no second one.

### DC-4: Let the upgrade's lines reach the log, and say why a step failed

- **Id:** `DEBUG:missing:core/Database.lua:RunMigrations`
- **Flow:** F1, F14. **Where:** `core/Database.lua:202`, `:186`, `:227`. **Rule:** debug-logging-§8
- **Before:** The saved data is upgraded at login, when logging is always off, so its lines never land. A step that fails is
  named in chat only, and later log lines read as if the upgrade had just stopped at v2.
- **After:** The lines wait and appear once when logging is turned on: `[Migrate] v1→v3 (2 steps)`,
  `[Migrate] pruned 2 stored keys with no schema row`, `[Migrate] step v3 failed: <reason>; data stays at v2`
- **How often:** once per login that upgrades, prunes or fails. A current store writes nothing.
- **Test:** an old store upgraded with logging off, then on: the lines are there once; a failing step gives its reason, once
  however many profile switches repeat it.

`docs/debug.md:105` says such a line could never land. The console has had a queue for it since, and the launcher uses it.

### DC-5: Say when a profile is deleted

- **Id:** `DEBUG:missing:core/PrettyChat.lua:OnInitialize:OnProfileDeleted`
- **Flow:** F7. **Where:** `core/PrettyChat.lua:79`. **Rule:** debug-logging-§8, data mutations
- **Before:** Nothing. Switching, copying and resetting a profile each have a line; deleting one does not.
- **After:** `[Set] deleted profile 'Alt'`
- **How often:** once per deletion. One line added.
- **Test:** the fakes do not announce a deletion, so the case calls the handler with the arguments AceDB passes.

## Does not block

### DC-6: Name the profile switched to

- **Id:** `DEBUG:missing:core/PrettyChat.lua:OnProfileChanged`
- **Flow:** F7. **Where:** `core/PrettyChat.lua:142`. **Rule:** debug-logging-§8, §10
- **Before:** `[Profile] switched → applied 94 restored 0`. When the switch raises, no line at all, though a copy and a reset have one.
- **After:** `[Profile] switched to 'Alt' → applied 94 restored 0`, or `[Profile] switched to 'Alt' (stopped by an error)`
- **How often:** no line added, but for the error.
- **Test:** a switch names the profile; one that raises writes the marked line and still raises.

### DC-7: Show what an overwritten message holds

- **Id:** `DEBUG:missing:diagnostics:globals`
- **Flow:** F2. **Where:** `modules/Diagnostics.lua:162`. **Rule:** debug-logging-§14
- **Before:** `mismatching globals: LOOT_ITEM_SELF`
- **After:** `mismatching globals: LOOT_ITEM_SELF holds "Other addon: %s"`, or `LOOT_ITEM_SELF holds Blizzard's text`
- **How often:** in the report only, and only when a text was overwritten. The list's limit of 40 stays.
- **Test:** another addon's text, Blizzard's own, none at all and a secret; the line's own percent signs and pipes come through.

### DC-8: Put the kept page times in the report

- **Id:** `DEBUG:missing:diagnostics:timing`
- **Flow:** F8. **Where:** `modules/Diagnostics.lua:299`. **Rule:** debug-logging-§14
- **Before:** The library keeps how long each category page took to draw, with logging on or off, and this report does not print it.
- **After:** `categories:Loot: 3x, first 21.4 ms, last 6.0 ms, largest 21.4 ms`, one line per page opened, from the
  library's own section
- **How often:** in the report: 1 to 9 lines more.
- **Test:** two tabs opened, two lines; none opened, one line that says so. The report's perf ceiling moves with it.

### DC-9: Say what became of the first-run skin picker

- **Id:** `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker`
- **Flow:** F12. **Where:** `core/SkinSetup.lua:378`, `:379`, `:421`. **Rule:** debug-logging-§8, held work
- **Before:** Nothing, until the player closes it.
- **After:** `[Skin] picker shown (first run)`, `[Skin] picker held: in combat`, `[Skin] picker queued behind another addon's`
- **How often:** at most a few lines, on a new or reset profile. At login they wait for logging to be turned on.
- **Test:** each played with the picker replaced by a recorder; a profile that has seen it writes nothing.

If PC-117 of today's audit (show the picker a few seconds after login) is accepted, the same change can carry these lines.

### DC-10: Write down what is not logged on purpose

- **Id:** `DEBUG:missing:modules/Override.lua:ApplyStrings:untraced-flows`
- **Flow:** F1, F2, F6, F8, F11. **Where:** `docs/debug.md:101`. **Rule:** debug-logging-§8, *Not traced on purpose*
- **Before:** `docs/debug.md` has a paragraph of its own, *Deliberately not traced*, with no dates, and it still covers the failed
  upgrade.
- **After:** `## Not traced on purpose`, with these flows, their reasons and the date of the ruling:

| Flow | Why |
|---|---|
| Each message as it is rewritten or put back | 94 lines a pass. DC-3's line carries the counts and the report names the exceptions. |
| Remembering Blizzard's texts and registering the pages at login | The report prints the result. |
| A sample that cannot be shown | The Preview and the sample report show the error where the player is looking. |
| Which General tab or Profiles page is open | The library draws them, `[Cfg]` says the settings were opened, and every change made there has its line. |
| A sample report cut short by Clear or by turning the addon off | The act that cut it is in the log, or emptied it. |
| A reset the player cancels | Nothing happened, and an accepted one has its line. |

- **How often:** never. Words only.
- **Test:** none.

## Looked at and left alone

- A tab click writes `[UI] categories tab Money` and `[TIMING] categories:Money ...`. The second carries the time, which the
  first cannot.
- One line per combat edge with visibility at Only in combat or Only out of combat: asked for by debug-logging-§8.

## For LibKa0s

Both reach this addon and are already asked in other addons' attempt files of today. They are not asked again here, so that
one answer files one issue.

- `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` (asked by AbsorbTracker, BankLedger, ConsumableMaster and WhatGroup): a timed
  page builds its parts, heap and total text while logging is off (`libs/LibKa0s/DebugLogTiming.lua:145`). Here: 14 draws
  in the measured run, two texts each.
- `libs/LibKa0s/Slash.lua:518` and `libs/LibKa0s/Lifecycle.lua:149` build their line the same way, once per refused command and once per
  edge. Other bundles of today name them for the same report.

## Side findings

No bug was found while playing the flows. Two notes for the docs step:

- `docs/debug.md`'s table of tags leaves out `[Skin]` and `[TIMING]`.
- `docs/debug.md:14` names an old version of the console. That is already part of PC-104 in today's audit.
