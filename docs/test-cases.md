# Test Cases

The full inventory of every headless test case in this repo, grouped by the suite file it
lives in. The `## Totals` table below counts the cases that run: its **Total** is the
authoritative pass count, and the README test badge and any count quoted in the docs must equal
it. A declared skip is listed by name in its group and counted on the `Skipped` row, never in
Total.

**Generated — do not hand-edit.** Regenerate with `lua tests/run.lua --list > docs/test-cases.md`.

### test_harness.lua (4)

- the runner fed the loader exactly the TOC's files, in the TOC's order
- every derived path exists on disk and no libs/ path leaked in
- the vendored load list is every file of LibKa0s.xml, in XML order
- every LibKa0s major actually registered in the loaded environment

### test_vendor_sync.lua (3)

- libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles
- tests/_kit is the test kit that shipped with that release
- the automated-test runner is recorded executable (100755)

### test_layout_cap.lua (13)

- layoutcap: every authored file over the 1500-line cap is named in the census
- layoutcap: no census row outlives the breach it records
- layoutcap: every over-cap census row carries one of layout-§1's three terminal states
- layoutcap: the census and the exempt set agree about which paths were exempted
- layoutcap: an empty census is written as a result rather than left standing empty
- layoutcap self-test: the parser reads the census nested under the register, and stops there
- layoutcap self-test: a census outside its register, or at the wrong level, is not read
- layoutcap self-test: an over-cap file missing from the census is reported, and an exempt one is not
- layoutcap self-test: a census row that outlives its breach is reported
- layoutcap self-test: an over-cap row that names no terminal state is reported
- layoutcap self-test: the census and the exempt set are held to naming the same paths
- layoutcap self-test: a census that states nothing is told apart from one that states none
- layoutcap self-test: the exempt set takes folders as well as paths

### test_toc_paths.lua (2)

- toc paths: every core/modules/settings path a TOC comment names exists
- toc paths: the check is falsifiable, a planted stale path fails and a live one passes

### test_lintconfig.lua (4)

- lintconfig: .luacheckrc sets no top-level ignore
- lintconfig: .luacheckrc switches no warning class off wholesale
- lintconfig: every files[...] ignore is narrowed to a file or a name
- lintconfig: no source file carries a bare inline luacheck ignore

### test_prose.lua (16)

- prose: no authored file carries a British spelling from localization-§5's published list
- prose: the gate carries localization-§5's two lists whole, and nothing of its own
- prose self-test: the carve-out suppresses the named generated folder, and only it
- prose self-test: a path the carve-out does not name is not covered by one that looks like it
- prose self-test: a carve-out that is not a set of path strings is a failure, not a silence
- prose self-test: a TOC's file lines are read as paths, and its directives and comments are not
- prose self-test: a .pkgmeta's ignore block is read, and the keys around it are not
- prose self-test: an ignore entry covers a path exactly, by folder, and by wildcard
- prose self-test: the carve-out admits a generated dump and refuses a file the TOC loads
- prose self-test: a waiver-file exclusion meets the same two refusals as the carve-out
- prose self-test: each list is refused on the matching rule its own scan uses
- prose self-test: the scan and the refusals read the added exclusions through one reader
- prose self-test: a narrowing is refused by what it suppresses, not by how it is written
- prose self-test: the disclosure names what each entry suppressed, and says when it is bounded
- prose self-test: the seed-research, test-sim and settings-rework bundles are skipped, docs/testing.md is not
- prose self-test: a malformed waived is a failure, not a silence

### test_libka0s.lua (35)

- the locale-table matcher catches both offending spellings and clears the legal one
- no seam file hands a LibKa0s descriptor the addon-wide locale table
- Core cannot express the L trap — the tripwire that stands in for a rendered case
- the secret-safe pair on NS.Util IS Core's, not a host copy beside it
- the [PC] printer renders the same bytes it did before Core owned it
- the printer is reclaimed from AceConsole's embed, not merely defined
- the console descriptor seeds the frame globals and the title we mean
- the console renders prose, not its own SCREAMING_SNAKE keys
- the console's two formatters still render the bytes the copy buffer expects
- the console's print and safeToString are call-time forwarders, not captures
- NS.Debug is the instance's bare sink, bound not wrapped
- the close button is the library's, told which addon folder is asking
- the console descriptor passes the FOLDER name, not just the frame name
- with DebugLog absent the console degrades but the flag and the ack survive
- with DebugLog absent the diagnostics report says so and writes nothing
- Options cannot express the L trap either — its own, different tripwire
- NS.Helpers IS the library instance, decorated in place
- every canvas frame carries the Blizzard OnCommit / OnDefault / OnRefresh trio
- a settings page shown in combat is covered, not drawn and not closed
- the Options descriptor passes the FOLDER name, so a help mark draws the library's art
- with Options absent the schema still loads whole — the measured stub set
- the dispatcher renders prose, not its own SCREAMING_SNAKE keys
- the COMMANDS table is the positional shape the library reads
- the format hook doubles pipes without re-implementing the value formatter
- the parse hook keeps a whole free-text value, spaces and all
- both convergences are adopted, in bytes
- with Slash absent the host verbs survive and the schema CLI says why
- with LibKa0s absent the addon still loads and still prints, saying so once
- the shared cause clause names the addon and where the library should be
- the degraded secret guard still neutralizes a protected value
- degraded SetMany is all-or-nothing
- degraded SafeRegisterEvents records a rejected name and registers the rest
- degraded Get forwards the instance id
- degraded: the DebugLog stub's Report is the live call shape, D:Report(tag, title, fn)
- degraded: /pc test category Loot prints the report to chat every time

### test_surface_parity.lua (8)

- the Core stub carries the whole live surface
- the DebugLog stub carries the whole live surface
- the Options stub carries the whole live surface
- the Lifecycle stub carries the whole live surface
- the Schema stub carries the whole live surface, library and instance
- the Slash stub carries the whole live surface
- the degraded help rows are plain `cmd  desc`, not the library's em-dash row
- the degraded DisabledLine is the library's line, byte for byte

### test_envsetup.lua (9)

- EnvSetup: NS.Meta reads THIS addon's TOC
- EnvSetup: NS.Meta asks about the addon FOLDER, not its title or its slash prefix
- EnvSetup: NS.Version prefers the TOC over this addon's own constant
- EnvSetup: NS.Version answers a string, never nil — it goes straight into a banner
- EnvSetup: every file-scope read resolved through the seam
- EnvSetup degraded: an install with no LibKa0s still reads its own TOC
- EnvSetup degraded: the fallback reads C_AddOns and never the legacy global
- EnvSetup degraded: NS.Version falls back to this addon's own constant
- EnvSetup: the deleted shim is gone from Compat

### test_constants.lua (8)

- every color escape is a well-formed |cRRGGBB code
- the slash-commands-§5 mandated palette is exact
- the brand colors are distinct from the mandated palette
- the [PC] chat tag is cyan-wrapped and trailing-spaced
- the host's own layout constants are positive numbers
- no host copy of a library layout constant has grown back
- the library publishes the layout constants a host page needs
- FONT_MONO is whatever the media seam answers, never a literal path

### test_layers.lua (4)

- the addon's own code makes no strata, level, toplevel or raise call
- the layers table declares the frameless shape: no strata, no level band
- the combat watcher, the one frame the addon creates, is a T0 frame
- docs/ARCHITECTURE.md carries the Frame layering section and points at the table

### test_mediasetup.lua (11)

- MediaSetup: NS.Icon answers the vendored path, EXTENSIONLESS
- MediaSetup: an icon the library does not ship answers nil
- MediaSetup: NS.MediaFont answers the vendored face, and only for a face it ships
- MediaSetup: the font this addon names is one the library carries
- MediaSetup: every mark the console title bar reaches for is one the library ships
- MediaSetup: every icon CLAUDE.md declares has a file in the vendored copy, and nothing else ships
- MediaSetup: the vendored face is on disk where the seam says it is
- MediaSetup: OnEnable registers the Ka0s faces with an LSM that loaded after this file
- MediaSetup: a key LSM already holds is not offered again
- MediaSetup: with no library NS.RegisterMedia does nothing and raises nothing
- MediaSetup: with no library there is no art and no face, and that is not an error

### test_util.lua (8)

- SafeToString renders scalars and nil verbatim
- SafeToString substitutes <secret> for a value table.concat rejects
- IsConcatSafe probes concatenability via table.concat, not ..
- IsConcatSafe never raises on the value it is probing
- trim strips surrounding whitespace and is nil-safe
- trim keeps interior whitespace intact
- note and cmd wrap text in the documented slash colors
- RunAct calls onRaise once, then re-raises with the original stack

### test_locale.lua (14)

- NS.L is published as a table
- an unknown key falls back to itself verbatim
- every seeded manifest entry is an identity mapping
- the scan found the L call sites it is meant to guard
- every localized call site is in the enUS manifest
- the manifest carries no entry that nothing references
- every slash-command description is localized
- no locale string tells a player /pc test prints to chat
- the literal scan sees the sources it is meant to guard
- every user-facing literal is routed through L or recorded as residue
- every recorded residue literal is still unrouted in the file that names it
- the excluded data table holds only row labels and default format strings
- every printed literal in the report and slash files is an L key, syntax or residue
- the brand name is one literal in shipped source, and no addonName is hand-typed

### test_defaults.lua (22)

- the defaults table is non-empty and carries real entries
- every defaults category appears in CATEGORY_ORDER
- every ordered category except the virtual General has backing data
- CATEGORY_ORDER lists General first and has no duplicates
- every category declares a boolean enabled flag and a strings table
- every key is a Blizzard-style UPPERCASE global name
- every entry carries a non-empty label and default
- every entry carries a positive integer order, unique within its category
- the item 020 labels read noun first and name the chat line
- labels are unique within their category
- every default format string renders with sample arguments
- every default's conversion sequence is a positional prefix of Blizzard's
- no default carries a raw newline or tab
- no Blizzard global is registered under two categories
- the schema builds exactly the rows the defaults imply
- every string registration has both of its schema rows
- each format row's schema default is the defaults-table default
- defaults are declared only in defaults/Profile.lua
- PC-23: the skill-up line is rewritten under both of its keys, with one default
- no money, reputation, experience or honor line previews in link green (TS-1 of 2026-12-30)
- another player's name previews plain and the item beside it as a link (TS-1 of 2026-12-30)
- every plain-slot hint names a %s that Blizzard passes

### test_schema.lua (49)

- resolves known setting paths and returns nil for unknown ones
- resolves categories case-insensitively and by prefix
- master toggle round-trips through the single write path
- Set on a format pushes the override to _G via ApplyStrings
- re-setting a format to its default auto-clears the stored override
- a format write with a surplus conversion is refused
- a format whose conversions prefix the default's is stored
- a blank or whitespace-only format write is refused (PC-R-02)
- a format with a bare % that string.format raises on is refused (PCS-2)
- the write gate's verdict agrees with string.format on every probe (PCS-3)
- Set on an unknown path is a no-op returning false
- load-time schema path validation resolved every path
- the four row kinds are built with their documented shape
- exactly one addon-wide row exists, under the virtual General category
- the Master controls block is the composed one, in canonical order
- every schema row on every page carries a group
- no color row exists, and none may appear without its class-color companion
- the visibility row is the canonical four-mode dropdown, not a boolean
- the debug console row is session-only and re-applies nothing
- RowsByCategory returns only that category, in registration order
- the load-time duplicate check finds no global registered twice
- an exact category name beats any prefix interpretation
- an ambiguous prefix resolves to nothing rather than guessing
- a non-string or empty category name resolves to nothing
- FormatValue renders nil, bools, strings and numbers
- Set returns true and coerces bool rows to real booleans
- row.set closures are pure DB writes with no side effects
- NotifyPanelChange calls only the affected category's refresher
- a General or unscoped change refreshes every registered page
- a refresher that errors cannot break the write path
- an unregistered category is a silent no-op, not an error
- every page's tabs hold the designed number of rows
- the partition is total and disjoint — every row on exactly one tab
- the Categories tabs are CATEGORY_ORDER minus the virtual General
- seam: one write stores, re-applies once, refreshes once, logs one [Set] line, answers true
- seam: a format write renders its [Set] value through the shared formatter
- seam: a session-only write refreshes the panel but re-applies nothing
- seam: a raising row store propagates, and nothing after it runs
- seam: /pc set of a surplus-conversion format is refused once and stores nothing
- seam: /pc reset of a format row restores the shipped default
- seam: resetting the console row through ApplyDefault or /pc reset closes the console
- seam: CountChangedRows counts stored rows off their default, never the console
- seam: FindByPath, Get and AllRows answer the one schema
- seam: the host's names ARE the library instance's members
- seam: the schema passes the library's shape check with nothing to report (JC-13)
- seam: the [Set] line is written before the re-apply (JC-4)
- seam, library absent: /pc disable and /pc enable still write the master switch
- seam, library absent: a category reset and the format gate still work
- the stored setting paths and their defaults match the pinned snapshot

### test_render.lua (16)

- renders basic %s + %d and collapses %% escapes
- positional %n$s formats degrade gracefully under stock Lua
- empty or nil format returns nil
- malformed conversion surfaces as nil + error string
- each conversion class gets a correctly typed sample argument
- upper-case conversions are typed from their lower-case form
- flags, width and precision are parsed, not mistaken for arguments
- multiple conversions are filled in order
- a %s brings its own color and reset, as a live link does (TS-1)
- a format with no conversions renders as itself
- %% is not mistaken for a conversion next to a real one
- a non-string format is rejected like an empty one
- a real Blizzard-style default renders without error
- a plain-text slot previews in the format's own color (TS-1 of 2026-12-14)
- a link slot and a nameless render keep the link placeholder
- every plain-slot hint names a shipped string and one of its %s slots

### test_apply.lua (11)

- override is applied by default when all three layers are on
- master toggle off restores original, back on reapplies
- category toggle off restores original, back on reapplies
- per-string toggle off restores original, back on reapplies
- the cascade is a conjunction — every layer must be on to apply
- a disabled category leaves other categories applied
- a string with no snapshot is left alone rather than blanked
- a global this client does not define is restored to nil, not left overridden
- repeated applies are idempotent across the whole surface
- ResetString clears both the custom format and the per-string disable
- the Tradeskill format is the one that reaches _G for LOOT_ITEM_CREATED_SELF

### test_override.lua (31)

- GetStringValue falls back to the defaults table until overridden
- IsAddonEnabled treats an absent flag as default-true
- IsAddonEnabled answers true with no stored key
- GetVisibility answers always with no stored key
- IsCategoryEnabled falls back to the category's shipped default
- IsStringEnabled is true unless the string is explicitly disabled
- EnsureCategoryDB creates the sub-table once and reuses it
- ApplyStrings returns applied/restored counts that sum to the surface
- a disabled category shifts its own strings from applied to restored
- visibility `never` restores every original, exactly as Enable off does
- the two combat modes read the player's combat state, in both directions
- the combat watcher is armed only while a combat mode is stored
- the combat boundary re-applies the strings
- a stored visibility arms the watcher at login, not only on a write
- a rejected combat event is recorded and the other still registers
- IsEventValid rejects a name without calling RegisterEvent
- toggling visibility twice does not duplicate a rejected name
- the [Init] summary names a rejected event
- a category's batched reset drops the whole category table
- ResetAll clears the master flag and every category at once
- a category's batched reset: one pass, one [Set] reset line counting the rows written
- ResetString: one pass, one [Set] reset line, both of the string's rows cleared
- a reset counts only the rows it changed, and still logs once when none
- a reset that raises between its writes logs one marked line, then raises
- a reset whose re-apply raises logs one marked line counting every row written
- both resets write through the helper's batched entry, Schema.ResetRows
- ResetRows runs inside the runtime's bracket
- an all-already-default reset still logs `[Set] reset Loot: 0 rows`
- a reset list with no eligible row logs nothing and returns 0
- a reset counts a row by read-back: General.enabled stored false counts 1
- a visibility equal to the default stores nothing at all

### test_override_report.lua (26)

- Test prints a header, a per-category block, and a counted footer
- Test writes every line to the sink it is given, and nothing to chat
- Test previews the Blizzard original from the OnEnable snapshot
- OriginalFormat answers nil for a global the client never defined, even after ApplyStrings
- /pc test's Original line for that global reads (original not available)
- a formatstring filter narrows the report to one string
- a filter that matches nothing says so instead of printing an empty report
- Test warns when the addon is disabled but still previews
- Test says when General visibility holds messages back, in the Categories page's words
- Test says nothing about General visibility on Always, or while the addon is off
- Test notes a category whose Enable is off, under its header, and still previews
- the category-off note follows a formatstring filter into its one block
- stood down with a category off, both notes print, the addon's first
- an unrenderable override is reported as an error line, not a crash
- every Test line routes through the [PC] printer
- /pc test never shows the player's real name, on the console or in chat
- the curated order names every shipped string exactly once
- SortedStringNames ranks by order, then GLOBALNAME, and puts unranked names last
- the /pc test report lists each category's strings in the curated order
- SortedStringNames answers the same curated table on every call
- a formatstring-filtered report does not shrink the cached list
- the console report's labels follow the skin through pc.reportLabel
- the console report's category header follows the skin through pc.reportHead
- the console report's header and footer carry no escape, so they draw log.text
- the console report's placeholder follows the skin through pc.note
- the chat report keeps the chat escapes under every skin (L13)

### test_database.lua (30)

- NS.Database and the db.global namespace exist
- a fresh DB is stamped at the current schema version
- re-running migrations is idempotent
- RunMigrations tolerates a db without a .global namespace
- an older DB is upgraded to the current version
- the schema version is a positive integer the defaults start below
- a DB with no recorded version is treated as version 0
- RunMigrations tolerates nil and a db without .global
- a stamp ahead of the target is left unchanged
- the load pass drops strings/disabledStrings keys that have no schema row
- the load pass prunes the tables its repair empties
- a category reset after the load pass leaves no category table
- a profile switch runs the repair on the incoming profile
- the repair traces once when it drops keys, and stays silent otherwise
- a profile written by a newer build keeps its overrides and its stamp
- the repair tolerates a db with no profile or no categories
- migrating emits no debug noise when nothing ran
- a profile-scoped step lifts every stored profile, not only the active one
- a raising step leaves the stamp where it was
- a step after a failed one does not run
- a failed walk prunes nothing, so the retry still finds its source keys (PCS-5)
- a non-numeric stamp is read as version 0 (PCS-5)
- a profile step runs again safely on an already-lifted profile
- migration v2 moves a Loot-only override onto Tradeskill
- migration v2 keeps an existing Tradeskill override and drops Loot's copy
- migration v2 does not lift a value equal to Tradeskill's default
- migration v2 drops Loot's disabledStrings and prunes what empties
- migration v2 run a second time changes nothing
- migration v2 lifts an inactive stored profile too
- migration v3 moves a stored Ka0s Friz Quadrata TT to Ka0s Ubuntu in every profile, Blizzard's Friz kept

### test_lifecycle.lua (12)

- the addon object and the bootstrap namespace are one table
- OnInitialize provisions both AceDB namespaces
- OnInitialize merges into a fresh table, never into NS.ProfileDefaults
- OnInitialize registers /pc and its /prettychat alias
- OnEnable snapshots a Blizzard original for every registered global
- OnEnable applies the overrides so live chat is rewritten at load
- NS.Print prepends the cyan [PC] tag to every line
- NS.Print neutralizes a value the concat probe rejects
- OpenConfig refuses during combat without touching the Settings API
- OpenConfig opens the registered category out of combat
- OpenConfig is silent on the paths the library does not report
- OpenConfig is a silent no-op when the Settings API is unavailable

### test_debuglog.lua (33)

- FONT_MONO points at the vendored JetBrainsMono TTF
- pure line formatters render plain and colored lines
- /pc debug on|off drives the session flag through the SetEnabled seam
- color-coded chat ack: ON green, OFF red, via [PC]
- enable emits the [Init] session summary after the bracket
- bare /pc debug toggles the window without changing the flag
- header toggle click flips state through the same seam
- NS.Debug is a no-op when off and appends one line when on
- Schema.Set emits one [Set] line, and a session-only row no [Apply] line after it
- the console line and the copy buffer describe the same event
- the plain buffer never carries color escapes of its own
- NS.Debug neutralizes a protected value inside its format args
- NS.Debug passes a bare message through without formatting it
- NS.Debug keeps argument types so numeric conversions still work
- the buffer is capped and drops its oldest lines first
- Clear empties both the buffer and the console view
- the line counter reports buffered lines against the cap
- the Copy window is filled with the plain-text buffer
- both console windows register for Esc-to-close
- neither console window draws a line under its title (R4-SEP)
- Show, Hide and Toggle drive the window's visibility
- IsShown is false before the console has ever been built
- the header label tracks the session flag in the debug-logging-§5 state colors
- SessionSummary self-identifies the build, schema and profile
- disabling logging still writes its closing bracket line
- ResetAll logs one [Set] reset profile line counting the rows it rewrote
- /pc resetall is one debug line in total
- a profile reset AceDB starts on its own is one line, without a count
- a profile copy logs one [Set] copied line and nothing else
- the copy line names AceDB's source profile and the active one
- a profile switch keeps its one [Profile] line
- a profile reset that raises logs its one line marked, exactly once
- a profile copy that raises logs its one line marked

### test_launcher.lua (40)

- Launcher: the broker object's icon IS the file the TOC's IconTexture names
- Launcher: that file is on disk, 128x128 uncompressed 32-bit TGA
- Launcher: the broker label is the BRAND NAME in plain text, not the Title
- Launcher: OnEnable registers the one object, under the FOLDER name
- Launcher: LibDBIcon is handed db.global.minimap ITSELF, not a copy
- Launcher: Register is idempotent — a second call builds no second button
- Launcher: LEFT-click opens the settings panel, through the gated path
- Launcher: RIGHT-click opens the options menu, titled with the brand, entry `Enabled` only
- Launcher: the menu's Enabled entry IS `/pc disable` — same write, same echo
- Launcher: the entry routes through NS.SetAddonEnabled, handed the state it moves TO
- Launcher: DISABLED — the menu still opens, Enabled is live and turns the addon back on
- Launcher: a client with no context-menu API degrades RIGHT-click to the panel
- Launcher: no toggle hides behind the left button — the menu holds the only one
- Launcher tooltip: the library draws it — brand, TOC version, status, the two fixed hints
- Launcher tooltip: the version is the TOC's metadata, never a hand-typed copy
- Launcher tooltip: Enabled is green Yes, and red No while disabled — shown either way
- Launcher tooltip: the status is read on every show, never cached
- Launcher tooltip: isEnabled does NOT gate the left click, and nothing prints a refusal
- Launcher: the Minimap button row is composed, stored, and defaults to SHOWN
- Launcher: the row's get/set INVERT onto LibDBIcon's hide key
- Launcher: /pc get global.minimap.shown answers true on a fresh install, and /pc set global.minimap.shown false stores hide = true
- Launcher: global.minimap.hide is no longer a settings path
- Launcher: a LEGACY store keeps its choice under the renamed path
- Launcher: the write moves the BUTTON, not just the store
- Launcher: the write is a LEAF write — minimapPos survives a toggle
- Launcher: the row is the FOURTH of the composed block, after the console
- Launcher: `Reset all settings` does not un-hide the button
- Launcher: `/pc resetall` counts the rows it rewrote, and not the minimap row
- Launcher: a hidden minimap button survives the General page's real Defaults button
- Launcher: the Categories page's Defaults does not reach the row either
- Launcher: a reset does not RE-HIDE a shown button either
- Launcher: /pc enable and /pc disable write the Enable row's own stored path
- Launcher: the verbs hold NO state of their own — the long form is the same write
- Launcher: the verbs drive the OVERRIDES, because they take the one write seam
- Launcher: THE SWITCH IS NOT ONE-WAY — the dispatcher answers while disabled
- Launcher: the launcher is registered while disabled, for the same reason
- Launcher: DEGRADED — no LibDataBroker and no LibDBIcon, and nothing raises
- Launcher: DEGRADED — the row still reads and writes, so the choice is kept
- Launcher: DEGRADED — LibDataBroker present, LibDBIcon absent: the plugin, no button
- Launcher: DEGRADED — no LibKa0s at all: no launcher, and the row survives

### test_launcher_skin_entry.lua (2)

- Launcher: the menu's Open skin selector entry runs NS.RunSkinVerb once
- Launcher: Open skin selector is grayed while disabled and runs nothing

### test_slash.lua (55)

- Schema.FormatValue formats bools and doubles pipes in strings
- NS.Print emits the cyan [PC] tag (reclaimed after the AceConsole embed)
- a bare /pc opens the settings panel through config
- a whitespace-only /pc is bare too
- COMMANDS is the fifteen verbs, in their order, and help prints one row each
- /pc help prints the help index
- /pc help lists every command with its description
- the resetall help row says it resets every setting
- an unknown verb says so and then prints the help index
- the verb is lower-cased but the argument keeps its case
- extra whitespace around the verb is tolerated
- /pc version prints the tagged version line
- /pc config routes to the combat-gated panel opener
- /pc get echoes the gold-key/white-value FormatKV line
- /pc get with no path prints usage
- /pc get on an unknown path reports it as not found
- /pc get doubles the pipes in a format string so escapes read as text
- /pc set accepts every documented truthy bool spelling
- /pc set accepts every documented falsy bool spelling
- /pc set rejects an unparseable bool without touching the value
- /pc set stores a format string and echoes the stored value
- /pc set echoes the value the DB actually kept, not the input
- /pc set with no path prints usage, and with no value refuses by path
- /pc set refuses a format the game cannot fill, and names why
- /pc set on an unknown path reports it as not found
- /pc set keeps the whole remainder, spaces and all
- /pc set and /pc get round-trip a pipe through the || escape
- /pc set keeps a multi-word value's interior spacing and unescapes ||, trimming only the edges
- /pc list prints the green header and azure category groups
- /pc list emits every schema row exactly once
- /pc list category lists the category names alphabetically
- /pc list formatstring lists every Category.GLOBALNAME pair
- /pc list <Category> narrows to that category's rows
- /pc list resolves a category case-insensitively and by prefix
- /pc list on an unknown category lists the valid ones
- /pc reset takes a schema PATH and resets exactly that setting
- /pc reset <Category> answers with the deprecation and both replacements
- /pc reset with no argument prints the library's usage line
- /pc reset on a name that is neither path nor category reports not found
- /pc resetall clears every override and confirms
- /pc resetall prints no confirmation when ResetAll did nothing (no db)
- /pc test writes to the debug console and leaves the chat frame alone
- /pc test and /pc test all preview the whole surface
- /pc test category resolves the name and narrows the report
- /pc test formatstring upper-cases the name before matching
- /pc test surfaces usage for each malformed filter
- /pc test rejects unknown filter values by name
- /pc test category refuses General as unknown and never offers it
- /pc debug rejects an argument that is neither on, off, nor a toggle
- every slash line carries the cyan [PC] tag
- disabled: a feature verb refuses on ONE line naming /pc enable, and does not act
- disabled: only the feature verbs refuse -- every verb is driven to find out
- disabled: the schema CLI still reads and REPAIRS, and the panel still opens
- disabled: the gate LIFTS the moment the addon is enabled again
- disabled: the panel's Test button is NOT gated -- the refusal is the dispatcher's

### test_disabled.lua (19)

- disabled/1: the enabled baseline registers something for the stand-down to remove
- disabled/3: every registration is UNREGISTERED, not gated
- disabled/4: no timer, ticker or OnUpdate is left armed
- disabled/4b: the skin notice's combat retry is canceled at stand-down (PCS-1)
- disabled/4c: a Test report and the eye's sample still filling are canceled at stand-down
- disabled/5: nothing is drawn — and for THIS addon that is the globals
- disabled/6: firing the baseline events anyway writes nothing and says nothing
- disabled/7: every reserved verb answers normally, and the bare /pc opens the panel
- disabled/7: the addon's own FEATURE verb refuses on one line and reaches no write seam
- disabled/7: under the perf hold alone a feature verb prints the perf line and reaches no write seam
- disabled/7: with both holds taken the disabled line wins over the perf line
- disabled/7: the reserved skin verb refuses on one line, shows no picker, reaches no write seam
- disabled/7: both diagnostics forms write the whole report while disabled, and stand nothing up
- disabled/8: the launcher works while disabled — panel on LEFT, menu on RIGHT, no writes
- disabled/9: re-enabling rebuilds the same registration set
- disabled/9: the rebuild reads the settings as they are NOW, not as they were
- disabled/10: releasing one hold does not resurrect an addon the other holds down
- disabled/10: and the same with the holds taken in the other order
- disabled/10: the perf hold is session-only and the disabled hold is stored

### test_diagnostics.lua (20)

- diagnostics: /pc diagnostics is a COMMANDS row and writes the report
- diagnostics: `debug diagnostics` is tested before the other debug words
- diagnostics: the debug usage line names diagnostics, and `diag` is an ordinary unknown word
- diagnostics: the markers carry the plain-text brand and the host sections run
- diagnostics: General.enabled and General.visibility always print, even at their defaults
- diagnostics: a format override prints with its escapes doubled, never stripped
- diagnostics: a disabled category and a disabled string are named
- diagnostics: the live-global audit names a global that is not what the addon wrote
- diagnostics: a mismatching global is printed with what it holds
- diagnostics: the report prints how long each category page took to draw
- diagnostics: patch drift lists a client original whose conversions no longer match
- diagnostics: the render check reports a live global string.format cannot render
- diagnostics: would-apply and would-restore match what ApplyStrings then does
- diagnostics: stood down, every section still runs and the header says so
- diagnostics: a known chat-rewriting addon that is loaded is named
- diagnostics: a pending profile reset is reported
- diagnostics: a raising section costs exactly one line and the report still ends
- diagnostics: an over-cap report ends in the truncated line, then the end marker
- diagnostics: a secret value in the store or in a global does not raise
- diagnostics: the report writes nothing, anywhere, and clears nothing

### test_panel.lua (34)

- registration builds the parent category and three sub-pages
- the strip carries one tab per message category, in CATEGORY_ORDER
- the panel registry holds one ctx per page, reachable by page key
- sub-page frames start hidden and unbuilt
- registration is a no-op on a client without the canvas Settings API
- a second CreateOptionsPanel is a no-op, not a second Blizzard category
- the General page builds its controls on first show
- the General page's title and sidebar name are routed through L
- Master controls packs Debug console and Minimap button on one line
- the General page closes with [Test] [Reset all settings] on ONE row
- Test messages and General visibility say what they do here
- the General page draws a strip whose first tab is Master controls
- both pages' strips read in their pinned order, by name
- the Debug console toggle is a schema row, not a bespoke session checkbox
- a second show does not rebuild the page
- the master checkbox is seeded from the schema, not assumed true
- toggling the master checkbox writes through the single Schema path
- the Debug console checkbox drives the window, never the logging flag
- the checkbox re-syncs when the console is opened another way
- the Test button writes the report to the console, with one pointer line in chat
- /pc diagnostics started while the Test report fills queues behind it (LibKa0s#154)
- /pc test writes the same report to the same place the button does
- /pc test's refusals stay in chat and write no report
- the two reset popups are registered on first use, never at load (PCS-4)
- Reset all asks for confirmation instead of resetting immediately
- the two reset popups refuse in combat, on the press and on the accept
- the Defaults button is deferred to first show, not built at registration
- the General page declares a Defaults button whose click opens the reset-all popup
- the Categories Defaults button asks, then resets every category, not only the selected tab
- the footer OnDefault forwards to the same page-wide body, without a second popup
- the parent page lists every slash command through the one row formatter
- the landing logo is hidden when its group goes back to AceGUI's pool
- the parent page shows the TOC tagline
- a composed row's tooltip says its default once

### test_panel_categories.lua (48)

- a category tab builds a toggle, a secondary strip, and ONE string block
- the category Enable stays ABOVE the tree
- the Enable line pairs the toggle with Test this category
- clicking Test this category reports that category to the console
- Test this category stays live with the category off and grays while stood down
- the list offers the strings in the curated order
- the tree is handed one row per string, keyed by GLOBALNAME
- hovering a list entry shows its label, its GLOBALNAME and the original rendered
- the tree grows to fill the page when the canvas reports its height
- the tree is told to stop managing its own height
- the render schedules a fit for the frame after the layout
- selecting a row swaps the editor beside it
- the string you were on is remembered per category, and heals when stale
- the editor pane is Enable+name, then Original / New / Preview, then Reset
- the read-only Original row shows this client's snapshot, or degrades without it
- the per-string checkbox writes the string's enable path
- the New edit box unescapes || to | before storing
- the New box hands Schema.Set exactly (path, value)
- a cleared New box committed with Enter stores nothing (PC-R-02)
- the Preview box renders the live format with sample arguments
- the Preview of a skill-up line shows the skill name in the format's color (TS-1 of 2026-12-14)
- the Preview box surfaces an unrenderable format instead of blanking
- the per-string Reset button restores both dimensions
- disabling the category grays the per-string controls
- a master-toggle change refreshes every built page, not just its own
- a slash-command write re-syncs the open panel
- no per-string enable tooltip carries a second-category note
- the gate notice is left out while both master gates are open
- each closed gate draws its own notice, first on the page and in the warning color
- Enable off wins over a closed visibility in the notice's words
- the warning color is the skin's sem.warn, orange on Ka0s Default
- a gate write while the page is hidden redraws it on its next show, not before
- a General write that moves no gate leaves the page alone
- the notice stands one row gap off the controls under it, and no note sits flush
- PC-21: every tab is plain while every category is on
- PC-21: a category's Enable write grays its tab on the open page, and on again restores it
- PC-21: muting the selected tab keeps it selected and keeps the string on screen
- PC-21: a write while the page is hidden grays the tab on its next show
- PC-21: a category reset restores its tab
- PC-21: a string or format write leaves the strip alone
- the editor's controls say what they do, and their tooltip titles match
- the category toggle's tooltip says what off means
- a category's Enable grays with the addon, and /pc set still writes it
- every category tab carries a tooltip naming what it covers
- the Misc category reads Discoveries on the page, and commands keep Misc
- clicking a tab swaps the body and drops the tab it left
- a string select redraws only the editor pane, keeping the strip, the Enable row and the list
- the Categories first open, a tab click and a string select each write a [TIMING] line

### test_save_boxes.lua (12)

- New: typing, leaving, a refresh, a redraw and closing the window store nothing and keep the text
- New: Enter stores the format, and so does the Save button
- New: Escape puts the stored format back and lets go of the keys
- New: unsaved text stays with its message, and is there when that message is picked again
- New: a refused format is said in chat, stays in the box unsaved, and stores nothing
- New: spaces at either end of a format count, and are stored as typed
- New: a shipped format that ends in a space opens saved, and can be typed back to the default
- New: a format written elsewhere shows at once, or waits under unsaved text
- New: a profile switch, copy and reset drop the unsaved text
- New: Reset message drops that message's unsaved text, and the page's Defaults drops them all
- New: with Rewrite this message off the box is off and saves nothing
- Save boxes: every box the settings files make by hand is read-only

### test_flow_report.lua (2)

- the recorder reaches the flow engine: a stray row is reported once
- every settings page and every tab opens with no stray-row report

### test_debug_coverage.lua (42)

- each combat boundary is one line naming the edge and the state it took
- arming and disarming the combat watcher is one line each
- re-arming an armed watcher logs nothing, however often it runs
- a refused event name is logged once per arming, not once per pass
- the [Init] summary carries no state tail on a plain enabled install
- the [Init] summary names the holds of a stood-down addon
- the [Init] summary names a loaded chat-rewriting addon
- a slash command is one [Cmd] line, as typed, with pipes doubled
- a command sent with logging off leaves no line
- a command on a stood-down addon names the holds
- a refused command names the guard
- a raising refresher is one [UI] line, however many writes reach it
- a caught error seen with logging off is still reported once logging is on
- a Categories tab switch and a string selection are one [UI] line each
- the dispatcher's own refusals land in this log, one line each
- a host verb's refusal is the host's line alone
- a stand-down and a stand-up edge are the library's one line each
- a tab switch refused by the combat lock is the library's one [Cfg] line
- a Clear re-arms the watcher's change gate, and the steady state stays quiet
- the watcher armed while logging was off is stated on the first pass after enable
- a Clear re-arms the caught-error gate
- with LibKa0s absent the gated call sites write nothing and raise nothing
- the launcher's state line from OnEnable lands at the first enable, once
- a reset counts no settings while logging is off, and still words its line while it is on
- the report says a reset parked with logging off was not counted
- a refused format describes its sequences for chat alone while logging is off
- a profile copy and a caught refresher make no text while logging is off
- the Categories page's timer label is made once, not on every draw
- a change says how many messages it rewrote, and why some were not
- an unchanged outcome writes no [Apply] line, however many edits or passes
- a reset and a copy say it after their own line; a switch and a combat edge do not repeat it
- an act after a profile switch or a combat edge states its outcome again
- with logging off a pass works out no reason
- an upgrade at login waits, and lands once when logging is turned on
- a step that fails gives its reason, once however many profile switches retry it
- a store that is already current writes no [Migrate] line
- deleting a profile is one [Set] line naming it
- a profile switch names the profile, and says so when an error stopped it
- the first-run skin picker's fate is one [Skin] line: shown, held or queued
- a picker held by combat says when the wait ended
- a login held by combat and over before logging is on shows both lines
- the picker shown at login is in the log once logging is turned on

### test_profiles.lua (20)

- Profiles: the page is the last in the rail, and its file is the last the TOC loads
- Profiles: the page hosts AceDBOptions' table over the live db, with no Defaults button
- Profiles: nothing is drawn until the page is shown, then it is drawn once
- Profiles: a pooled, hidden SimpleGroup is shown before the page fills it
- Profiles: a switch made elsewhere redraws the open page, and a plain refresh does not
- Profiles: a switch while the page is hidden redraws it on its next show
- Profiles: a copy and a reset redraw the open page too
- Profiles: a switch, a copy and a reset each drop the boxes' unsaved text, before anything else
- Profiles: a change from the page's own control never re-opens the page under its callback
- Profiles: a switch takes the incoming profile's enabled flag, both ways
- Profiles: the global reset empties the active profile and nothing else
- Profiles: the global reset's veto names the page, and the library's reset is ResetAll
- Profiles: Reset all settings' tooltip says it is the same act as Profiles -> Reset Profile
- Profiles: with AceDBOptions absent the page opts out and a switch still works
- /pc profile lists the profiles, sorted, the current one marked, and creates nothing
- /pc profile <name> switches to an existing profile, and the profile handler runs once
- /pc profile refuses an unknown name, creates nothing, and offers the one case match
- /pc profile strips one pair of surrounding quotes and keeps spaces and case
- /pc profile refuses to switch in combat, and still lists
- /pc profile answers while the addon is disabled, and can bring it back up

### test_window_tab.lua (14)

- Window tab: profile.window carries the library's fade defaults
- Window tab: four General rows from O.FadeRows, in the library's order and words
- Window tab: Tool window scale is the fourth row, 0.5 to 2, default 1
- Window tab: a new Tool window scale reaches the open debug console at once
- Window tab: Tool window scale's tooltip names this addon's own tool windows, no Master scale
- Window tab: the General strip reads Master controls, Window, Skin
- Window tab: a write reaches the fader's config for this owner
- Window tab: the two sliders are disabled while the fade is off
- Window tab: a profile reset puts the defaults back
- Window tab: the console fades out over the configured time, then hides
- Window tab: the console fades in to full strength, and a show mid fade-out reverses it
- Window tab: with the fade off, or at 0 s, the console hides at once
- Window tab: a report asked for during the console's fade-out reverses it and lands its lines
- Window tab: the picker's eye reads the console closed mid fade-out, and its enter reverses without a second sample

### test_skinsetup.lua (25)

- Skin seam: the owner is the folder name, and NS.Skin is its facade
- Skin seam: the read answers the client's default skin before the profile store exists
- Skin seam: the owner tokens keep Ka0s Default's #aaaaaa and follow the skin elsewhere
- Skin seam: the eight skin keys default to the client's default skin, as skipRender Skin-tab rows
- Skin seam: the skin row's values are every registered skin, in the library's order
- Skin seam: /pc list category never offers skin as a message category
- Skin seam: /pc set refuses an unknown skin and applies a registered one, one repaint
- Skin seam: a skin write re-applies no chat string (D8), and still refreshes the panel
- Skin seam: WriteSkinChoice writes every half through the schema, and the overrides as keys
- Skin seam: one Skin tab pick is one effective SetChoice and one repaint
- Skin seam: another addon's copy to every Ka0s addon repaints PrettyChat once
- Skin seam: a profile switch, copy and reset each apply the incoming profile's skin
- Skin seam: a profile's stored exceptions and overrides are applied with its skin
- Skin seam: a skin write still lands while the addon is stood down
- Skin notice: in combat repeated asks arm one retry, and the retry asks again once combat ends
- Skin notice: stood down it shows nothing, and records a notice another addon claimed
- Skin notice: without the library it answers unavailable
- Skin seam: the library-absent load has no Skin major and falls back to the host facade
- Skin seam: the degraded facade answers every name the live facade carries
- Skin seam: the degraded Escape wraps text as the live facade does
- Skin seam: the degraded HudFont draws and MarkText answers a string
- Skin seam: the degraded BarBorder answers the stored three it is handed
- Skin seam: the degraded FontFlags and HudFontSize answer real values, never nil
- Skin seam: the seam publishes the same NS members on both paths
- Skin seam: each host-copy skin token is the live library's Ka0s Default value

### test_skin_outline.lua (11)

- Skin outline: a fresh profile stores HUD text only, the library's default
- Skin outline: the seam's own default is the library's, with no profile store
- Skin outline: a stored All text stays, never migrated to the new default
- Skin outline: the schema row is a skipRender Skin-tab row with the library's three modes
- Skin outline: the write seam stores media.outline, and leaves it alone when it is nil
- Skin outline: another addon's copy reaches the store through WriteChoice
- Skin outline: the row's write applies the mode live
- Skin outline: /pc set refuses a mode the library does not know
- Skin outline: the stored mode is applied with the stored choice
- Skin outline: a profile switch applies the incoming profile's mode, and back
- Skin outline: without the skin engine the apply is a quiet no-op and the store still takes it

### test_skin_surfaces.lua (11)

- Skin surfaces: the page notes are today's #aaaaaa under Ka0s Default
- Skin surfaces: under another skin the page notes take that skin's pc.note
- Skin surfaces: the landing page's alias row takes the skin's pc.note
- Skin surfaces: while the Scope ignores the settings panel the page notes keep #aaaaaa
- Skin surfaces: unticking Ignore settings panel recolors the open page's notes live
- Skin surfaces: a list entry's tooltip lines are Ka0s Default's exact values
- Skin surfaces: under another skin the tooltip lines take gtip.value and pc.tipNote
- Skin surfaces: the tooltip lines follow the skin whatever the Scope says
- Skin surfaces: the tooltip's rendered body line draws in gtip.line, spied at AddLine
- Skin surfaces: a note token that does not resolve still builds every page, in today's gray
- Skin surfaces: settings/ writes no typed gray and no typed tooltip color

### test_skin_picker.lua (21)

- Skin picker: the spec names this owner, its seams and the Skin tab, with no one-shot eye
- Skin picker: the login frame builds no picker, no console and no sample (PC-117)
- Skin picker: a fresh profile shows it at the idle moment after login, once
- Skin picker: disabled before the idle moment, the queued ask shows nothing
- Skin picker: the idle job never takes down a picker the player opened on a seen profile
- Skin picker: with no Stepper major it is asked for in OnEnable, as before
- Skin picker: an unseen profile shows it; a seen one does not, and takes it down
- Skin picker: never in combat; a login in combat shows it after the fight
- Skin picker: never while the addon is switched off; the stand-down takes it down unmarked
- Skin picker: a new profile and a reset profile show it again; a seen one stays down
- Skin picker: a profile event takes a shown picker down before the new skin is applied
- Skin picker: the player's close marks it seen; this addon's own hide does not
- Skin picker: a pick previews unsaved; Apply saves it through the write seam, seen
- Skin widgets: the Categories tree and its editor are painted for this owner, past the proxy
- Skin widgets: while the Scope ignores the settings panel (the default) nothing is painted
- Skin widgets: a release hands the tree back stock
- Skin widgets: the Profiles page paints what AceConfigDialog drew, and a skin switch re-opens it
- Skin tools: the debug console is owned by this addon
- Skin media: the descriptor passes getLSM, so a media list reads LibSharedMedia
- Skin media: with no LibSharedMedia a media list still answers its no-media row
- Skin media: the media rows are the Skin tab's, and no schema row is a plain media dropdown

### test_skin_verb.lua (6)

- Skin verb: the row sits right after config, with the library's help words
- Skin verb: /pc skin shows the picker on a profile that has closed it
- Skin verb: NS.RunSkinVerb hands O.SkinVerb this addon's first-run spec
- Skin verb: in combat every call prints the library's gray line and shows nothing
- Skin verb: refused while the addon is disabled, and no picker shows
- Skin verb: without LibKa0s the verb prints the library-absent line

### test_skin_preview.lua (18)

- Skin preview: the spec hands the picker a console preview and no one-shot onPreview
- Skin preview: the mode reads the console the panel's checkbox and /pc debug move
- Skin preview: the picker opened with the console hidden opens it with /pc test's sample
- Skin preview: the enter runs the Test button's and /pc test's act
- Skin preview: the eye hides the console and shows it again, without a second sample
- Skin preview: the close control hides the console the picker opened
- Skin preview: Escape hides the console the picker opened
- Skin preview: Apply hides the console the picker opened
- Skin preview: this addon's own hide (stand-down, profile event) hides the console the picker opened
- Skin preview: the gear hides the console the picker opened, the panel opened
- Skin preview: a console the eye hid and showed again is hidden at the close
- Skin preview: a console already shown is left alone, its lines untouched
- Skin preview: the player's console hidden by the eye comes back at the close, with no sample
- Skin preview: the next showing runs the sample again
- Skin preview: Copy while the sample fills carries the whole sample
- Skin preview: a Test report started while the sample fills lands after the whole sample
- Skin preview: the diagnostics report started while the sample fills lands after it
- Skin preview: CLAUDE.md declares the eye and its icon ships

### test_glyphs.lua (1)

- glyphs: display strings use only characters every shipped skin face draws

### test_sample_names.lua (3)

- sample names: the guard sees a name literal and lets an English word through
- sample names: no Sample*/Mock* name literal lives outside tests/, libs/ and the frozen bundles
- sample names: the format preview's string placeholder is the bare word, naming nobody

### test_menu_sim_scope.lua (3)

- menu/sim scope: the guards see a use and skip a comment that names it
- menu/sim scope: PrettyChat runs no simulation, so no start path owes the step panel (D2)
- menu/sim scope: PrettyChat builds or paints no menu that marks a selection (D3)

### test_doc_structure.lua (13)

- docs/ARCHITECTURE.md carries the ten sections documentation-§3 names
- every mandated hub section that has a topic doc has spilled into it
- every anchor pointing into docs/ARCHITECTURE.md resolves to a heading
- the player-facing history has the ONE home documentation-§1 allows, and no second
- README.md's top-level sections are the ones documentation-§1 names, in its order
- README.md's Reporting a bug section is documentation-§1 item 9 verbatim, with no link
- README.md carries no numbered list (documentation-§1: bullets only)
- root CLAUDE.md carries the adherence line documentation-§2 puts second
- the README's settings table is page-granular, not per-tab
- docs/smoke-tests.md carries a non-English-client section
- every TOC-loaded authored file names its own path in its first comment
- no module publishes NS.<X> with a bare table constructor
- ARCHITECTURE's load-order line names every TOC-loaded authored file in TOC order

### test_register.lua (1)

- every deviation id the register cites is assigned by a bundle in docs/audits/

### test_eol.lua (2)

- eol: every tracked file carries the terminator .gitattributes declares for it
- eol: .gitattributes is line-endings-§5's canonical body for this repo kind

### test_diagnostics_contract.lua (9)

- diagnostics contract: both forms run the report
- diagnostics contract: the debug word is matched in any case
- diagnostics contract: both markers carry the brand and the end counts the report
- diagnostics contract: the report appends after what the console already holds
- diagnostics contract: the report lands with logging off and turns it on for the session
- diagnostics contract: an addon that opts out lands the report and leaves logging off (skipped: this addon keeps the default (Kit.diagnostics.enablesLogging is not false), so its report turns logging on; the case above holds it)
- diagnostics contract: with logging already on, the report writes no second enable line
- diagnostics contract: both forms run while the addon is disabled
- diagnostics contract: no other name runs the report

### test_lizard_sighted.lua (9)

- lizard sighted: every hazard lizard loses a function over is neutralized
- lizard sighted: fields, strings, comments and look-alike names come through unchanged
- lizard sighted: a method definition is rewritten to its dot form with self
- lizard sighted: no line is added or removed, CRLF included
- lizard sighted: a multi-line loop header keeps its line count
- lizard sighted: countFunctions counts the keyword, not strings, comments or longer names
- lizard sighted: listedCounts reads the per-file table, once per file
- lizard sighted: parity names every file whose counts differ, and only those
- lizard sighted: lizard lists every function of a hazard fixture once it is sanitized

### test_skin_values.lua (3)

- skin values: every host row carries its file, substring, why and a cause id or kit row category
- skin values: no typed value outside the kit's categories and the host's rows
- skin values: the check is falsifiable, a planted value of each shape is reported

### test_skin_switch.lua (13)

- skin switch: the check is falsifiable, a surface that redraws a literal is reported
- skin switch: the check is falsifiable, a bar whose texture never moves is reported
- skin switch: the GLOBALNAME caption changes
- skin switch: the Categories gate notice changes
- skin switch: the landing page's alias row changes
- skin switch: the list hover's title and body changes
- skin switch: the list hover's title and body changes with the Scope ignored
- skin switch: the list hover's GLOBALNAME line changes
- skin switch: the list hover's GLOBALNAME line changes with the Scope ignored
- skin switch: the /pc test report in the debug console changes
- skin switch: the /pc test report in the debug console changes with the Scope ignored
- skin switch: the debug console changes
- skin switch: the debug console changes with the Scope ignored

### test_client_globals.lua (3)

- client globals: no call of a global a client lacks
- client globals: every allowlist row has a reason and a finding to excuse
- client globals: the check is falsifiable, a planted bare call is flagged for both clients

### test_foreverdb_loads.lua (3)

- foreverdb loads: no addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself
- foreverdb loads: every allowlist row has a path, a reason and a load to excuse
- foreverdb loads: the check is falsifiable, a planted load is flagged and a comment is not

## Totals

| Suite | Cases |
|-------|------:|
| test_harness.lua | 4 |
| test_vendor_sync.lua | 3 |
| test_layout_cap.lua | 13 |
| test_toc_paths.lua | 2 |
| test_lintconfig.lua | 4 |
| test_prose.lua | 16 |
| test_libka0s.lua | 35 |
| test_surface_parity.lua | 8 |
| test_envsetup.lua | 9 |
| test_constants.lua | 8 |
| test_layers.lua | 4 |
| test_mediasetup.lua | 11 |
| test_util.lua | 8 |
| test_locale.lua | 14 |
| test_defaults.lua | 22 |
| test_schema.lua | 49 |
| test_render.lua | 16 |
| test_apply.lua | 11 |
| test_override.lua | 31 |
| test_override_report.lua | 26 |
| test_database.lua | 30 |
| test_lifecycle.lua | 12 |
| test_debuglog.lua | 33 |
| test_launcher.lua | 40 |
| test_launcher_skin_entry.lua | 2 |
| test_slash.lua | 55 |
| test_disabled.lua | 19 |
| test_diagnostics.lua | 20 |
| test_panel.lua | 34 |
| test_panel_categories.lua | 48 |
| test_save_boxes.lua | 12 |
| test_flow_report.lua | 2 |
| test_debug_coverage.lua | 42 |
| test_profiles.lua | 20 |
| test_window_tab.lua | 14 |
| test_skinsetup.lua | 25 |
| test_skin_outline.lua | 11 |
| test_skin_surfaces.lua | 11 |
| test_skin_picker.lua | 21 |
| test_skin_verb.lua | 6 |
| test_skin_preview.lua | 18 |
| test_glyphs.lua | 1 |
| test_sample_names.lua | 3 |
| test_menu_sim_scope.lua | 3 |
| test_doc_structure.lua | 13 |
| test_register.lua | 1 |
| test_eol.lua | 2 |
| test_diagnostics_contract.lua | 8 |
| test_lizard_sighted.lua | 9 |
| test_skin_values.lua | 3 |
| test_skin_switch.lua | 13 |
| test_client_globals.lua | 3 |
| test_foreverdb_loads.lua | 3 |
| Skipped | 1 |
| **Total** | **831** |
