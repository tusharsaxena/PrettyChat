# Architecture

Orient-yourself map for **Ka0s Pretty Chat**. This file is the high-level index; topic detail lives alongside it in `docs/`.

## Overview

A WoW addon that overrides Blizzard's `GlobalStrings.lua` format strings — `LOOT_ITEM_SELF`, `COMBATLOG_XPGAIN_*`, `FACTION_STANDING_INCREASED`, etc. — to reformat system chat lines (loot, currency, money, reputation, XP, honor, tradeskill, misc) into a color-coded `Category | Context | Source | +/- value` layout. WoW's chat code reads `_G[GLOBALNAME]` lazily on every line, so overrides take effect uniformly across any chat UI (default Blizzard, ElvUI, Glass, …) without per-message hooks. Eight format-bearing categories (79 strings, 178 schema rows — 166 of them the categories', plus the four-row composed `Master controls` block and the eight `skin.*` rows) are addressed via a flat schema + `/pc` slash CLI + three Blizzard-panel sub-pages: `General`, whose two tabs are `Master controls` and the library's `Skin` tab; a `Categories` page carrying one tab per category and, inside each, a list of that category's format strings beside the editor for the one selected; and `Profiles`, AceDBOptions' own profile UI ([profiles.md](./profiles.md)).

```
defaults/Defaults.lua  ─▶ NS.Defaults (categories + format strings + per-cat enabled)
                    │
                    ├─▶ settings/Schema.lua ─▶ NS.Schema  (rows[], LibKa0s-Schema-1.0 write seam)
                    │                       │
                    │                       ├─▶ /pc set / get / list / reset   (settings/Slash.lua)
                    │                       └─▶ Panel widget get/set           (settings/Panel.lua)
                    │
                    └─▶ modules/Override.lua ApplyStrings()
                                │
                                ▼
                          _G[GLOBALNAME]   ◀── WoW chat code reads lazily on every line
                                                (no addon hooks, no per-message rewriting)

GlobalStrings/   ─▶ NOT LOADED (PC-R-05). Repo-only reference data; tests/test_defaults.lua
                    reads it to check every override against Blizzard's real signature

OnEnable snapshot ─▶ addon.originalStrings ─▶ NS.OriginalFormat(addon, GLOBALNAME)
                       ├─▶ settings/Panel.lua "Original" disabled input
                       └─▶ /pc test's Original line
```

## Module Map

Modular layout (`core/`, `defaults/`, `locales/`, `modules/`, `settings/`) — the single Ka0s layout (`layout-§1`). Load order is `PrettyChat.toc` (dependency, not alphabetical): libraries first — **including `libs\LibKa0s\LibKa0s.xml`, after Ace3** — then `locales/enUS → core/EnvSetup → core/MediaSetup → core/Constants → core/Namespace → core/State → core/Util → core/Database → core/PrettyChat → core/CoreSetup → core/SkinSetup → core/DebugLogSetup → core/LifecycleSetup → core/LauncherSetup → defaults/Profile → defaults/Defaults → modules/Override → modules/Diagnostics → settings/SchemaStub → settings/SchemaSkin → settings/Schema → settings/OptionsSetup → settings/Slash → settings/Panel → settings/Profiles`.

**Seven positions in that order are load-bearing and are pinned by tests, not by convention:**

- `core/EnvSetup.lua` sits **before** `core/Namespace.lua`, and therefore before `settings/Slash.lua` and `settings/Panel.lua` too, because all three read the TOC at FILE SCOPE — `NS.version`, `VERSION` and `TOC_NOTES` each resolve once at load and keep the answer for the whole session. All three call the seam unguarded, so a seam published later raises on the first load instead of pinning the reported version to a literal for good; `tests/test_envsetup.lua` pins what each of the three actually resolved to, which no raise can tell you.

- `core/MediaSetup.lua` sits **before** `core/Constants.lua`, because `Const.FONT_MONO` is resolved through `NS.MediaFont` at load. A seam published afterwards would leave every install silently on `STANDARD_TEXT_FONT` — a console that reads perfectly well in the wrong face, which is the kind of regression nobody files.

- `core/Util.lua` sits **after** `core/Constants.lua`, because `Color` is taken there as a file-scope upvalue off `NS.Const` — resolved once, at load, and kept for the session. There is no guard and no fallback, so a `Util` that loaded first indexes a nil `NS.Const` and raises during load; nothing asserts this one directly because the harness cannot build an instance at all when it is wrong, which is a louder failure than an assertion.

- `core/CoreSetup.lua` sits **immediately after** `core/PrettyChat.lua`, because that file passes `NS` to `AceAddon:NewAddon` and AceConsole embeds its own `:Print` over the namespace — CoreSetup's last two lines are the reclaim (anti-pattern #36). It also sits **before** `settings/Schema.lua`, the only load-time `NS.Print` caller. Nothing in the repo takes the printer as a file-scope upvalue, so the window between those two is wide.
- `core/DebugLogSetup.lua` sits after Constants (the mono font path), State (the flag) and CoreSetup (the printer), and before every module that calls `NS.Debug` (debug-logging-§1).
- `settings/OptionsSetup.lua` sits after `settings/Schema.lua`, whose runtime members (`NS.SchemaRuntime.Get`/`Set`/`ApplyDefault`/`AllRows`, taken as values at file load) and `RowsByCategory` its descriptor reads, and before `settings/Panel.lua`, which takes the instance as a file-scope upvalue and registers its pages at file load (options-ui-§1).
- `settings/Profiles.lua` sits **last**, and what it pins is the sidebar rather than a load-time read: pages are drawn in registration order and `options-ui-§3` puts Profiles last in the rail, so its `H.RegisterOptionsPage` has to follow `settings/Panel.lua`'s two. It also reads `NS.Helpers` at file scope, which keeps it below `settings/OptionsSetup.lua`. `tests/test_profiles.lua` asserts both the rail position and that the TOC loads the file last.

Six more positions resolve something at file load and are annotated in the TOC as load-bearing (re-read against `toc-file-§5`'s whole-listing denominator at standard v2.77.0, 2026-10-07; the fourth added with the skin seam, 2026-10-29; the last two with `FX-PC-SIZE`, 2026-10-31). The section order already pins all but those two, which keep their place inside the Settings section by their TOC notes, and no test names any of them: `core/SkinSetup.lua` (registers the `LibKa0s-Skin-1.0` owner at file load, skinning-§1, and publishes the skin option lists `settings/SchemaSkin.lua`'s `skin.*` rows read while `settings/Schema.lua` loads), `modules/Override.lua` (`GetAddon("PrettyChat")`, and `NS.Const.Color` and `NS.L` as upvalues), `modules/Diagnostics.lua` (`GetAddon("PrettyChat")`), `settings/SchemaStub.lua` (`settings/Schema.lua` reads `NS.SchemaStub` at file load when the library is absent), `settings/SchemaSkin.lua` (`GetAddon("PrettyChat")` and `NS.ProfileDefaults` at file scope, and `settings/Schema.lua` calls `Schema.InstallSkinRows` while it builds its rows) and `settings/Schema.lua` (`GetAddon("PrettyChat")`, and every row built from `NS.Defaults` / `NS.GeneralDefaults` / `NS.GlobalDefaults` and sorted through `modules/Override.lua`'s `NS.SortedStringNames`). `core/Namespace.lua` (`NS.Meta`) and `core/Constants.lua` (`NS.MediaFont`) are covered by the `core/EnvSetup.lua` and `core/MediaSetup.lua` notes above them.

### The shared cause clause

`core/CoreSetup.lua` publishes **`NS.LIBKA0S_MISSING`** — *"The LibKa0s library is missing from this installation of Ka0s Pretty Chat (expected in libs/LibKa0s)"* — outside its own library-absent branch, because the three later seams read it on **both** paths. Each appends its own consequence and its own terminal punctuation: `", so the debug console window is unavailable."`, `", so the settings panel is unavailable."`, `", so the settings CLI is unavailable."`, and Core's own fallback printer announces once, on the first line the addon prints, with `"; running on reduced built-in fallbacks."`. The schema runtime's stub (`settings/SchemaStub.lua`) carries a fifth tail, `", so the schema was not checked."`, for its `Validate`, which nothing in the addon calls at runtime. This is a **cross-file contract five seams depend on**, not an implementation detail of one file: a degraded install says the same thing about *why* at every site and a different thing about *what* at each one, across every Ka0s addon a user has open.

| Module | Publishes on `NS` | Role |
|--------|-------------------|------|
| `core/EnvSetup.lua` | `NS.Meta`, `NS.Version` | The `LibKa0s-Env-1.0` seam. Reads one field of this addon's own TOC manifest, and answers its version string (the TOC first, then `NS.version`, then `"?"`), telling the library which addon FOLDER is asking — a vendored copy cannot work that out for itself. Falls back to `C_AddOns.GetAddOnMetadata` (then nil) when the library is absent, so a degraded install still reads its own TOC. Replaced `core/Compat.lua`, which held nothing but the same reader. |
| `core/Constants.lua` | `NS.Const`, `NS.PREFIX` | `Const.Color` palette (incl. `azure` / `listHead` slash-output codes), `Const.STRING_VSPACER`, `Const.FONT_MONO_NAME` / `Const.FONT_MONO` (JetBrains Mono, resolved through `NS.MediaFont` from the LibKa0s payload, falling back to `STANDARD_TEXT_FONT`), and the shared cyan `[PC]` chat prefix. Carries **no** panel layout constants — those are `LibKa0s-Options-1.0`'s `LAYOUT` table (options-ui-§8). Side-effect-free. |
| `core/Namespace.lua` | `NS.name`, `NS.version` | Identity bootstrap — records the addon name + version so any module can read them without re-querying the TOC. |
| `core/State.lua` | `NS.State` | Session-only runtime state (`{ debug = false }`); never persisted, reset every reload/login. |
| `core/Util.lua` | `NS.Util` | Pure string helpers `trim` / `note` / `cmd` (slash dispatcher). The secret-safe pair `SafeToString` / `IsConcatSafe` is **published onto this same table by `core/CoreSetup.lua`**, bound to `LibKa0s-Core-1.0`'s own function objects. |
| `core/Database.lua` | `NS.Database` | `SCHEMA_VERSION`, `RunMigrations(db)` (`SCHEMA_VERSION` 3: v2 lifts a Loot-only `LOOT_ITEM_CREATED_SELF[_MULTIPLE]` override onto Tradeskill — PRETTYCHAT-R-02; v3 moves a stored `Ka0s Friz Quadrata TT`, which LibKa0s v1.85.0 deleted, to `Ka0s Ubuntu` — R3-FRIZ; a profile-scoped step runs on every stored profile, and the stamp advances only past a step that succeeded) and the load-pass repair `PruneOrphans(db)`, which it runs last and only after a walk that reached `SCHEMA_VERSION` (PCS-5). |
| `core/MediaSetup.lua` | `NS.Icon`, `NS.MediaFont` | The `LibKa0s-Media-1.0` seam. Answers a texture path (extensionless) or a font path for a name in the library's catalog, telling the library which addon FOLDER is asking — a vendored copy cannot work that out for itself. Both answer `nil` when the library is absent or the name is not one it ships; `nil` is a real answer and is never routed around by concatenation. Ends with `NS.RegisterMedia()` at file load, and `PrettyChat:OnEnable` repeats it. LibSharedMedia-3.0 is not vendored here, so each call does nothing unless another addon has brought LSM; the second catches an addon that loaded after this file. |
| `core/CoreSetup.lua` | `NS.Print`, `NS.Format`, `NS.LIBKA0S_MISSING`, `NS.MakeCloseButton`, `NS.Util.SafeToString`, `NS.Util.IsConcatSafe`, `NS.Util.SafeRegisterEvent` / `SafeRegisterUnitEvent` / `SafeRegisterEvents` | The `LibKa0s-Core-1.0` seam. Builds the cyan `[PC]` printer from the descriptor (`prefix` as a function, `sep = ""` because the tag carries its own trailing space), reclaims `NS.Print` from AceConsole's embed, and owns the library-absent fallbacks. |
| `core/SkinSetup.lua` | `NS.Skin`, `NS.SKIN_TOKENS`, `NS.SKIN_FALLBACK`, `NS.SkinColor`, `NS.SkinEscape`, `NS.PanelEscape`, the skin option lists, the read and write seams, the `Apply*` seams, the AceGUI paint helpers, `NS.SkinPickerSpec` / `NS.SkinPreview` / `NS.MaybeShowSkinPicker` / `NS.HideSkinPicker` | The `LibKa0s-Skin-1.0` seam (skinning-§1). Registers the owner `PrettyChat` at file load with its four owner tokens (`pc.note`, `pc.tipNote`, `pc.reportLabel`, `pc.reportHead`), and answers every facade name from a host copy of Ka0s Default when the library is absent. Owns the first-run skin picker's wiring. See [§ Skins](#skins). |
| `core/DebugLogSetup.lua` | `NS.DebugLog`, `NS.Debug` | The `LibKa0s-DebugLog-1.0` seam. Supplies the frame-name prefix, the title, the mono font, the `isEnabled`/`setEnabled` pair over `NS.State.debug`, the `[Init]` session summary, the visibility callback, and the diagnostics report's `brandName` and `diagnostics` field (the sections are `modules/Diagnostics.lua`'s); the window, both formatters, the buffer, the scroll sync and the `SetEnabled` seam are the library's. |
| `core/LifecycleSetup.lua` | `NS.Lifecycle`, `NS.HOLD_DISABLED`, `NS.HOLD_PERF` | The `LibKa0s-Lifecycle-1.0` seam, and the whole of what *disabled* means here (`slash-commands-§7`): one latch with two named holds, `disabled` (taken from the stored `General.enabled` path) and `perf` (which this addon never takes, under its `performance-§12` exemption). Both arms are `PrettyChat.Reapply`. **Stubbed when LibKa0s is absent**, because `OnEnable`, the profile callbacks and the enable row call it unguarded, and a nil latch would be a master switch that does nothing. Detail: `## The disabled state is total` below. |
| `core/LauncherSetup.lua` | `NS.Launcher` | The `LibKa0s-Launcher-1.0` seam (`launcher-§1`). Builds the **one** LibDataBroker-1.1 object — `type = "launcher"`, the addon's own 128×128 logo, the label a broker display prints — and hands it to LibDBIcon-1.0, so the minimap button and a broker row are one object registered twice rather than two features. Supplies the FOLDER name (LibDBIcon keys the button's saved position by it), the icon path, `openSettings` (`PrettyChat:OpenConfig`, the one combat-gated open) and a **function** answering `db.global.minimap`, resolved at `Register` time because AceDB has not run when this file loads. **Both buttons are the library's** (Launcher minor 4, `launcher-§2` as of standard v2.67.0): left-click opens the settings panel in either state, right-click opens the client's context menu. The menu has **one entry, Enabled**, which is the standard's `ADDONS.md` row for this addon: the descriptor passes `isEnabled` (`PrettyChat:IsAddonEnabled()`) and `setEnabled`, which calls `NS.SetAddonEnabled` — the very function `/pc enable` and `/pc disable` call, published by `settings/Slash.lua` — so the menu is the same write through the same seam with the same echo. The addon is frameless, so it passes no lock, test-mode or window pair. **The hover tooltip is the library's** (Launcher minor 3, `launcher-§1`), drawn enabled or disabled: `Ka0s Pretty Chat  v<version>`, `Enabled: Yes|No`, `Left-click: Open settings`, `Right-click: Options menu`, from `version` (the TOC's `## Version`, through `NS.Version()`) and `isEnabled`. It passes no `onTooltipShow` (no line of its own), and none of the retired `onClick` / `leftClickLabel` / `disabledLine`. **It has no degradation stub and needs none**: its only two call sites (`OnEnable`'s `Register`, and the `global.minimap.shown` row's `set`) both guard on `NS.Launcher`, and the row reads and writes the store either way. `Register()` is called from `PrettyChat:OnEnable`, not here. |
| `core/PrettyChat.lua` | the AceAddon object | AceAddon registration (the `NS` table itself — passed to `:NewAddon`, architecture-§2) + lifecycle (`OnInitialize` / `OnEnable`), and `OpenConfig`, now a one-line delegate to the library's combat-gated `OpenOptionsPanel`. |
| `defaults/Profile.lua` | `NS.ProfileDefaults` | The one default declaration site (savedvariables-§2): the AceDB `profile` defaults table (`{ profile = { categories = {} } }`), `NS.GlobalDefaults` (the AceDB `global` defaults: `schemaVersion = 0`, LibDBIcon's `minimap`) and `NS.GeneralDefaults` (`enabled = true`, `visibility = "always"`). `OnInitialize` assembles the first two before `AceDB:New`. |
| `defaults/Defaults.lua` | `NS.Defaults` | Category → format-string default table (label + default per string; per-category `enabled`). |
| `locales/enUS.lua` | `NS.L` | Localization table with English-key fallback (`__index` returns the key). Seeds the enUS UI-string manifest. |
| `modules/Override.lua` | `NS.RenderSample`, `NS.OriginalFormat` | The override engine — `ApplyStrings`, the enable-cascade predicates, `ResetString` / `ResetCategoriesPage` (both through `Schema.ResetRows`) / `ResetAll`, the Test / sample renderer, and the one reader of Blizzard's pristine format (`OriginalFormat`), shared with the panel's Original box. `ResetAll` is a **profile reset** (`options-ui-§12`): one `db:ResetProfile()`, with the re-apply and the one `[Set] reset profile '<name>' to defaults (N rows)` line landing on `core/PrettyChat.lua`'s `OnProfileReset` handler — the same reload a profile switch takes. |
| `modules/Diagnostics.lua` | `NS.Diagnostics` | The sections of the diagnostics report (`debug-logging-§14`), which `core/DebugLogSetup.lua` hands `LibKa0s-DebugLog-1.0` through the descriptor's `diagnostics` field: the master switch, latch and apply gate, the combat watcher (read through `PrettyChat.CombatWatchState`), the settings that differ from their defaults (format strings with `\|` doubled, never stripped), the live-global audit, the snapshot, patch drift, the render check and the would-apply counts, the settings pages and launcher, and any known chat-rewriting addon that is loaded. A read only: it writes no global, no setting, no registration and no hold. |
| `settings/Schema.lua` | `NS.Schema`, `NS.SchemaRuntime`, `NS.SchemaLib` | Builds `rows` from `NS.Defaults` and makes the `LibKa0s-Schema-1.0` runtime over them (or the host's write-completing, log-silent stub with LibKa0s absent); single write path (`Schema.Set`, the runtime's `Set`) and its batched entry (`ResetRows`), `AllRows`, `ApplyDefault`, `FormatValue`, load-time path validator and duplicate-registration check (`Schema.duplicateGlobals`), the `NotifyPanelChange` fan-out that drives **both** refresher registries, and the Profiles page's key (`Schema.PROFILES_PAGE`) with the global reset's one veto (`Schema.VetoedFromResetAll`: the Profiles page and every profile-backed row, `options-ui-§3`/`§12`). |
| `settings/SchemaStub.lua` | `NS.SchemaStub` | The host's write-completing, log-silent degradation stub for `LibKa0s-Schema-1.0`, peeled out of `settings/Schema.lua`, which takes it as the library when the library is absent. |
| `settings/SchemaSkin.lua` | `Schema.InstallSkinRows` | The eight `skin.*` rows, peeled out of `settings/Schema.lua`, which calls this at the point they have always been declared, so the row order did not move. |
| `settings/OptionsSetup.lua` | `NS.Helpers` | The `LibKa0s-Options-1.0` seam — the instance itself, decorated in place. Supplies the brand, the main canvas name, the `get`/`set`/`applyDefault` write seam, the per-page row lookup, the landing-page hook, `skipRestoreAll` (`Schema.VetoedFromResetAll`), and `resetProfile` (`PrettyChat:ResetAll`) with `profilesPage = true`, which make the global reset a profile reset and give **Reset all settings** the tooltip that names Profiles → Reset Profile. |
| `settings/Slash.lua` | `NS.COMMANDS`, `NS.SlashCommands`, `NS.SetAddonEnabled` | The ordered `COMMANDS` table (positional triples, the host's), the `LibKa0s-Slash-1.0` descriptor with its `format` and `parse` hooks, its `liveVerbs` (the library's set plus `profile`) and its `profiles` store (`PrettyChat.db`, for the library's `profile` verb), and the five host-owned verbs: `list`'s sub-keywords and category filter, `reset`'s category-misuse redirect, `resetall`, `test`, `debug`. |
| `settings/Panel.lua` | `NS.Config.RegisterPanels`, `NS.Config.BuildMain` | The page **bodies** and nothing else, for the addon's three kinds of page: the `General` page (`H.RenderTabbedSchema` over its composed `Master controls` tab, closed by the composer's button pair — `Test` as its `leadButton`, then `Reset all settings` — which the group's `afterGroup` hook hands straight to `Schema.masterAfterGroup`, and the library's Skin tab), the `Categories` page (an `H.TabStrip` of the eight message categories, a footnote, then per tab a library-made Enable row, an AceGUI `TreeGroup` — that category's format strings in its tree pane beside **one** editor for the selected string), and the landing page (a spec — logo, tagline, one `Slash Commands` section — handed to the library's `H.BuildLandingPage`, which owns the body and, in `OptionsWidgets.lua`'s `landingLogo`, the `OnRelease` that keeps the logo texture out of AceGUI's shared frame pool). The primary strip is the library's; the tree and the editor beside it are the `options-ui-§13` and `§6` deviations. The canvas factory, the header, the Defaults button, the scroll container and the page registry are the library's. |
| `settings/Profiles.lua` | `NS.Config.RefreshProfilesPage` | The Profiles sub-page (`options-ui-§3`), last in the rail: AceDBOptions' own table, registered with AceConfig as `PrettyChat-Profiles` and drawn by AceConfigDialog into an AceGUI `SimpleGroup` on the library's canvas (`H.CreatePanel`, `defaultsButton = false`, `H.SetRenderer`). The one use of AceConfig in the addon. It redraws once per profile event and once per change of the owner's looks, counted, and never on the library's structural fan-out, and paints what `Open` drew for the skin; the global reset's veto (`Schema.VetoedFromResetAll`, the descriptor's `skipRestoreAll`) names it. Detail: [profiles.md](./profiles.md). |

Topic detail: [module-map.md](./module-map.md).

## Per-client features

The addon serves Retail and WoW Forever (clients-§1; the roster's Clients value is `Retail · Forever`).
**All features serve both clients.** No module, settings page or tab, slash verb, launcher entry or event
registration carries a `clients` declaration, and the addon never asks which client it is on. The one
thing that differs is the default skin a fresh profile wears, and that answer is the library's
(`NS.DEFAULT_SKIN`, [Skins](#skins)).

**One format-string list serves both clients, and that is measured.** The 79 GLOBALNAMEs in
`defaults/Defaults.lua` are the client's own UI string names, not per-client game data with differing
ids (clients-§5's seeds). Every one of them exists in WoW Forever's enUS GlobalStrings with text and
placeholders byte-identical to Retail's, compared on 2026-11-08 between Ketho/BlizzardInterfaceResources
`forever` (1.60.1, build 70532) and `live` (12.1.5, build 70448), both dated 2026-10-22,
`Resources/GlobalStrings/enUS.lua`. Re-measured on 2026-11-15 from each client's own `GlobalStrings` DB2
(wago.tools `wowf` 1.60.1.70938 against `wow` 12.1.5.70783), with the same result
([seed-research/2026-11-15-forever/](./seed-research/2026-11-15-forever/)), and re-measured on every new
Forever build by `/dev-copilot:validate-seeds PrettyChat forever` ([validate-seeds.md](./validate-seeds.md)).
None of them is a Warband, crafting-order or Delve string. So there
is no second list and no client branch. What reopens it: a string missing or reworded on Forever, found
in game (LOC-4's `(original not available)` placeholder, or a `/pc test` `Original:` line that differs
from Retail's). A string the client does not define is already tolerated: `SnapshotOriginals` records it
as nil and `ApplyStrings` restores it to nil (PC-R-07, pinned by `tests/test_apply.lua` and
`tests/test_override.lua`).

Character names on Forever can be two words ("Traxex Silentshot"). PrettyChat only rewrites format
strings and never parses a name, so a name flows through its `%s` unchanged on either client.

The headless suite runs under both kit profiles (clients-§6), and the kit's missing-globals suite checks
the tracked source against both clients' API sets.

## Namespace publishing pattern

Every file opens by destructuring the two values WoW passes each chunk — the addon FOLDER name and the addon-wide namespace table. Eleven files read both and spell the header `local addonName, NS = ...`: `core/Namespace.lua`, `core/CoreSetup.lua`, `core/SkinSetup.lua` (which registers the folder name as the LibKa0s-Skin-1.0 owner, skinning-§1), `core/EnvSetup.lua`, `core/MediaSetup.lua`, `core/DebugLogSetup.lua`, `core/PrettyChat.lua` (which hands the folder name to `:NewAddon`), `core/LifecycleSetup.lua` (which names the latch's owner in both of its descriptors), `core/LauncherSetup.lua` (which builds the broker object's `ICON_PATH` and its `name` from it) `settings/OptionsSetup.lua` (which passes it as the Options descriptor's `addonName`, so a help mark can draw the library's own `info` art; LibKa0s#42) and `settings/Panel.lua` (which builds `Interface\\AddOns\\<folder>` from it). The other fourteen never read the folder name and open `local _, NS = ...` — `M4c-06` corrected them when the blanket `211/addonName` suppression that had been hiding them came out of `.luacheckrc`. A copied header naming a value the file does not use is dead code, not a convention. Modules publish their public surface onto `NS`; nothing is exported through a global. The addon object **is** that same `NS` table (`core/PrettyChat.lua` passes `NS` to `:NewAddon`, architecture-§2), so the AceAddon methods hang off it and `LibStub("AceAddon-3.0"):GetAddon("PrettyChat")` returns the very same table.

| Member | Set by | Used by |
|--------|--------|---------|
| `NS.Meta`, `NS.Version` | `core/EnvSetup.lua` | `core/Namespace.lua`, `settings/Slash.lua`, `settings/Panel.lua` (metadata access, all three at FILE SCOPE) |
| `NS.Icon`, `NS.MediaFont` | `core/MediaSetup.lua` | `core/Constants.lua` (`FONT_MONO`, at file scope). **`NS.Icon` has no host caller today** — the marks a player sees are drawn by the library's own console windows, told the folder name through `core/DebugLogSetup.lua`'s descriptor; the seam is published so the first window this addon builds asks the catalog rather than typing a path |
| `NS.MakeCloseButton` | `core/CoreSetup.lua` | **No host caller today**, for the same reason — published so the next window this addon builds does not have to remember the folder name at its call site. The live three-argument wrapper is covered by `tests/test_libka0s.lua`; that the DEGRADED arm publishes the key at all (PC-A-05) is `tests/test_surface_parity.lua`'s Core case |
| `NS.Skin` / `NS.SKIN_TOKENS` / `NS.SKIN_FALLBACK` / `NS.SkinColor` / `NS.SkinEscape` / `NS.PanelEscape` / `NS.SKIN_OPTIONS` / `NS.SKIN_SOURCE_OPTIONS` / `NS.SkinChoice` / `NS.WriteSkinChoice` / `NS.SkinOverride` / `NS.SkinOutline` / `NS.SKIN_OUTLINE_OPTIONS` / `NS.ApplySkinChoice` / `NS.ApplySkinIgnore` / `NS.ApplySkinOverride` / `NS.ApplySkinOutline` / `NS.SkinPaintAceTree` / `NS.SkinPickerSpec` / `NS.SkinPreview` / `NS.MaybeShowSkinPicker` / `NS.HideSkinPicker` / `NS.RunSkinVerb` | `core/SkinSetup.lua` (the LibKa0s-Skin-1.0 seam: the owner `PrettyChat`, registered at file load with the owner tokens `pc.note`, `pc.tipNote`, `pc.reportLabel` and `pc.reportHead`; a host facade when the library is absent) | `settings/SchemaSkin.lua` (the eight `skin.*` rows read the option lists while `settings/Schema.lua` loads and call the `Apply*` seams in their `onChange`), `settings/Panel.lua` (the General page's Skin tab takes `NS.SkinChoice` / `NS.WriteSkinChoice` as `get` / `set`), `core/PrettyChat.lua` (`OnInitialize` and the shared profile adopt path call `NS.ApplySkinChoice()`; `OnEnable` and the adopt path call `NS.MaybeShowSkinPicker()`, and the adopt path `NS.HideSkinPicker()` first), `settings/Panel.lua` also for the page notes (`NS.PanelEscape("pc.note")`), the list entry's tooltip lines (`pc.tipNote`, `gtip.value`) and `NS.SkinPaintAceTree` over the Categories tree, `settings/Profiles.lua` (`NS.SkinPaintAceTree` after every `Open`, and `NS.Skin.OnLooksChanged`), `modules/Override.lua` (the stand-down calls `NS.HideSkinPicker()`). |
| `NS.Const` / `NS.PREFIX` | `core/Constants.lua` | `core/Util.lua`, `core/CoreSetup.lua`, `core/DebugLogSetup.lua`, `modules/Override.lua`, `settings/Panel.lua`, `settings/Slash.lua` (palette/spacers/font/prefix) |
| `NS.name` / `NS.version` | `core/Namespace.lua` | identity bootstrap (published for any module) |
| `NS.State` | `core/State.lua` | `core/DebugLogSetup.lua`, `settings/Slash.lua` (session-only `debug` flag; reset every reload/login) |
| `NS.Util` | `core/Util.lua` (`trim` / `note` / `cmd`) + `core/CoreSetup.lua` (`SafeToString` / `IsConcatSafe`, bound to Core's) | `settings/Slash.lua`, `modules/Override.lua`, `core/DebugLogSetup.lua` |
| `NS.Database` | `core/Database.lua` | `core/PrettyChat.lua` (`OnInitialize` and the three profile callbacks run migrations) |
| `NS.LIBKA0S_MISSING` | `core/CoreSetup.lua` | `core/DebugLogSetup.lua`, `settings/OptionsSetup.lua`, `settings/Slash.lua`, `settings/SchemaStub.lua` (the schema runtime stub's `Validate` line) — the shared cause clause every degraded seam appends its own consequence to |
| `NS.Lifecycle` / `NS.HOLD_DISABLED` / `NS.HOLD_PERF` | `core/LifecycleSetup.lua` | `core/PrettyChat.lua` (`OnEnable` arms the `disabled` hold from the stored path; the three profile callbacks re-evaluate it), `settings/Schema.lua` (the `General.enabled` row's `set` drives it), `modules/Override.lua` (`IsStoodDown` reads the latch, and `SyncCombatWatch` / `ApplyStrings` read that) |
| `NS.Launcher` | `core/LauncherSetup.lua` | `core/PrettyChat.lua` (`OnEnable` calls `Register`) and `settings/Schema.lua` (the `global.minimap.shown` row's `set` calls `SetShown`) — **two callers, both guarded on the member being non-nil**, which is why this seam ships no stub |
| `NS.DebugLog` / `NS.Debug` | `core/DebugLogSetup.lua` | every file (the `LibKa0s-DebugLog-1.0` console + its gated `Debug` sink, bound bare; `SetEnabled` seam driven by `/pc debug`) |
| `NS.Print` / `NS.Format` | `core/CoreSetup.lua` | `NS.Print` — every file (secret-safe cyan `[PC]` chat-output chokepoint, built by `LibKa0s-Core-1.0`). **`NS.Format` has no host caller today** — published on both the library and the degraded path so the first caller added later is not nil in exactly the install the fallback exists for |
| `NS.ProfileDefaults` | `defaults/Profile.lua` | `core/PrettyChat.lua` (`OnInitialize` copies it into the table it hands `AceDB:New`) |
| `NS.GlobalDefaults` | `defaults/Profile.lua` | `core/PrettyChat.lua` (`OnInitialize` sets it as the AceDB `global` defaults: `schemaVersion = 0` and LibDBIcon's `minimap = { hide = false }`), `settings/Schema.lua` (`minimapDefaultDeclared`, the load-time validator's check on the minimap row) |
| `NS.GeneralDefaults` | `defaults/Profile.lua` | `settings/Schema.lua` (`MASTER_SPEC.defaults` and the `General.visibility` row's clearing `set`), `modules/Override.lua` (`IsAddonEnabled` / `GetVisibility` answer a nil stored key with it) — `enabled = true`, `visibility = "always"`, declared once (savedvariables-§2, PC-94) |
| `NS.Defaults` | `defaults/Defaults.lua` | `settings/Schema.lua`, `modules/Override.lua`, `settings/Slash.lua`, `settings/Panel.lua` |
| `NS.L` | `locales/enUS.lua` | `settings/Panel.lua`, `settings/Slash.lua`, `settings/Schema.lua` (UI strings — the `General.enabled` row's label and tooltip) |
| `NS.OriginalFormat` | `modules/Override.lua` | `settings/Panel.lua` (the Original box), `modules/Override.lua` (`/pc test`'s Original line) — one reader of Blizzard's pristine format for both surfaces |
| `NS.RenderSample` | `modules/Override.lua` | `settings/Panel.lua` (per-string Preview) |
| `NS.Schema` | `settings/Schema.lua` | `settings/Slash.lua` (slash), `settings/Panel.lua` (widgets) |
| `NS.SchemaRuntime` / `NS.SchemaLib` | `settings/Schema.lua` | `settings/OptionsSetup.lua` and `settings/Slash.lua` (the descriptors take the runtime's `Get` / `Set` / `ApplyDefault` / `AllRows` / `FindRow` as values). `NS.SchemaLib` is the `LibKa0s-Schema-1.0` library or the host stub, and has no host caller: `tests/test_surface_parity.lua` reads it to pin the stub's surface |
| `NS.COMMANDS` / `NS.SlashCommands` | `settings/Slash.lua` | `settings/Panel.lua` reads **`NS.SlashCommands`** (the landing page renders `NS.SlashCommands:LandingRows()`). **`NS.COMMANDS` has no consumer in the addon's own source** — the descriptor is handed the file-local `COMMANDS` upvalue, and the published copy is read only by the suite (`tests/test_slash.lua`, `test_panel.lua`, `test_libka0s.lua`, `test_locale.lua`, `test_debuglog.lua`, `test_diagnostics.lua`, `test_disabled.lua`), which is where the host-owns-its-verbs contract is actually pinned |
| `NS.SetAddonEnabled` | `settings/Slash.lua` | `core/LauncherSetup.lua` — the launcher menu's `setEnabled`, resolved at click time. It IS the file-local handler `/pc enable` and `/pc disable` call (`launcher-§2`: a menu entry calls the verb's own handler), so the menu, the verbs and the General page's Enable row are one write with one echo |
| `NS.SchemaStub` | `settings/SchemaStub.lua` | `settings/Schema.lua` (the `LibKa0s-Schema-1.0` fallback, published as `NS.SchemaLib` on a load with no LibKa0s) |
| `NS.Helpers` | `settings/OptionsSetup.lua` | `settings/Panel.lua` (the `LibKa0s-Options-1.0` instance itself), `settings/Schema.lua` (`RefreshScalars`), `core/PrettyChat.lua` (`OpenOptionsPanel`) |
| `NS.Config.RegisterPanels()` | `settings/Panel.lua` | `core/PrettyChat.lua` (`OnEnable`) |
| `NS.Config.RefreshProfilesPage()` | `settings/Profiles.lua` | `core/PrettyChat.lua` (the shared profile adopt path, after the re-apply): redraws the Profiles page a frame later if it is on screen, on its next show if not |

## Invariants

Break one of these and the addon misbehaves in ways no test or lint will name.

- **Single write path.** Every settings mutation goes through `NS.Schema.Set(path, value)`, which is `LibKa0s-Schema-1.0`'s instance `Set` bound under the host's name: the panel widget callbacks (`settings/Panel.lua`), `/pc set` and `/pc reset <path>` (`settings/Slash.lua`). The Categories-page and per-string resets (`PrettyChat:ResetCategoriesPage` / `:ResetString` in `modules/Override.lua`) take its batched entry, `Schema.ResetRows(rows, label)`, which writes each row's default through the same `row.set` behind the same gates. `Set` runs `PrettyChat:ApplyStrings()` and `Schema.NotifyPanelChange()` once per write, through the runtime's `announce`, `ResetRows` once per batch, and together they keep panel and slash from drifting. Never write `db.profile.categories[…]` directly from outside a row's `set()` closure. The one other writer is `PrettyChat:ResetAll`, the options-ui-§12 profile reset (`db:ResetProfile()`), which architecture-§5 exempts as a wholesale replacement.
- **Master toggle wins.** With `General.enabled` false, `ApplyStrings` restores every Blizzard original regardless of per-category and per-string state. Three enable layers, evaluated in order: addon → category → per-string ([data-flow.md](./data-flow.md)).
- **Format-specifier signatures must match Blizzard's — and the write seam enforces it.** Each Blizzard string has a fixed signature (`%s`, `%d`, `%.1f`, `%2$s`, …); a replacement must consume the same conversions in the same order or `string.format` errors at runtime, inside Blizzard's chat handler rather than here. Since PC-R-01 the write seam refuses any `string_format` value whose conversion sequence is not a positional **prefix** of the shipped default's. The check is each format row's `validate`, which the runtime's `Set` runs on every entry, `ApplyDefault` and both value-bound descriptors included. It is not a wrapper in front of the seam, which `ApplyDefault` would bypass — shorter is safe (`string.format` ignores surplus arguments), longer or class-mismatched is the raise. The walk skips a `%` that starts no conversion (`100%`, `%s %`, `a %! b %s`), so a prefix-clean value is then rendered with `pcall(string.format, value, NS.SampleArgs(default))` and refused if that raises (PCS-2); the oracle in `tests/test_schema.lua` is `string.format` itself, not the walk. `NS.ConversionSequence(fmt)` in `modules/Override.lua` is the one walk the Preview, the gate and `tests/test_defaults.lua` all read; it used to exist only in the test suite, which is why the shipped code had nothing to ask. Copy the signature from the panel's left (Original) edit box.
- **Overrides only ever happen in `ApplyStrings`, and the snapshot only in `OnEnable`.** `OnEnable` runs after Blizzard has populated `_G`, and its pre-override snapshot (iterating `NS.Defaults` deterministically) is the one chance to capture pristine values for the runtime restore-on-disable path. It records **two** tables — `addon.originalStrings` for the values and `addon.snapshotKeys` for the fact that it looked — because the pristine value of a global this client does not define is `nil`, which is also what an unrecorded entry looks like; the restore arm reads the key set, so an absent global is restored to `nil` rather than left overridden (PC-R-07). Never assign `_G[GLOBALNAME]` from anywhere but `ApplyStrings`, which walks `CATEGORY_ORDER` plus sorted names so the write order is stable. No global is registered under two categories, so each `_G` key has exactly one writer; `settings/Schema.lua` reports a second registration loudly at load (`Schema.duplicateGlobals`, PRETTYCHAT-R-02).
- **All chat output goes through `NS.Print`; all developer logging through `NS.Debug`.** `NS.Print` (`core/CoreSetup.lua`, built by `LibKa0s-Core-1.0`) prepends the cyan `NS.PREFIX` (`|cff00ffff[PC]|r `) — **no raw `print(...)` and no direct `DEFAULT_CHAT_FRAME:AddMessage`** anywhere, including `Test()` in `modules/Override.lua`, whose every body line is prefixed. `NS.Debug(tag, fmt, …)` is a zero-alloc no-op while off, gated on the session-only `NS.State.debug` flag whose single owner is `NS.DebugLog:SetEnabled(on)` (`/pc debug on|off`, the console header toggle). Console **visibility** is a separate concern (`:Show()` / `:Hide()` / `:Toggle()` / `:IsShown()`, bare `/pc debug` and the General-page checkbox); the window's OnShow/OnHide fire `Schema.NotifyPanelChange("General")` so the checkbox tracks it. `SetEnabled` prints the color-coded ack, writes the `[Debug] logging enabled|disabled` bracket, and on enable appends the one-line `[Init]` session summary (`PrettyChat v<ver>, schema v<n>, profile '<key>'`) — the visible boot summary, since the flag is off at login. Traces are **one gated line per event, never per string**: `[Init]`, `[Migrate]` (`core/Database.lua`, only when a step runs, plus one line when the load-pass repair drops keys), `[Set] <path> = <value>` (`Schema.Set`, the single settings-change seam — no `[Apply]` re-echo), one `[Set] reset <scope>: N rows` per category or string reset (`Schema.ResetRows`, N the rows it changed — debug-logging-§10: a bulk reset is one `[Set]` line, never one per row), one line per profile event from `core/PrettyChat.lua`'s handlers, worded by the event (`[Set] reset profile '<name>' to defaults (N rows)`, `[Set] copied profile 'A' → 'B'`, `[Profile] switched → applied N restored M`); a reset or copy that raises partway still writes its one line, ending ` (stopped by an error)`, then re-raises (the profile events through `NS.Util.RunAct`, `Schema.ResetRows` through the schema runtime's `BulkRun` / `BulkAdd` bracket); `[Cfg]` (the library's panel-open — opened/refused). `ApplyStrings` returns `(applied, restored)` and stays silent so its caller emits the summary.
- **`libs/` is never edited, and a misfit is a finding rather than a patch.** `libs/LibKa0s/` and `tests/_kit/` are vendored whole from the sibling `../LibKa0s` checkout. A local edit is a fork nobody knows about, and the next re-vendor reverts it silently — so a library problem is fixed upstream and re-vendored back. `tests/test_vendor_sync.lua` — a call into the shared, vendored gate `tests/_kit/vendor_sync.lua` — compares both folders against the released tag the root [CLAUDE.md](../CLAUDE.md)'s provenance line says this addon bundles whenever that checkout is present (kit revision 9 moved that line out of the player-facing README, and reads it with no fallback), and [testing.md](./testing.md) carries the four diffs the release path uses.
- **A LibKa0s descriptor is never handed `NS.L`.** The locale table answers *every* key with the key itself (the standard mandates the metatable fallback), so a module handed it would render raw `SCREAMING_SNAKE` keys in place of English — for every key at once, visible only in game. `tests/test_libka0s.lua` greps every seam file for the three spellings and drives the matcher against all of them. Translate by passing a **plain** table of just the keys you translate.
- **User-facing strings go through `NS.L`.** `locales/enUS.lua` exports an English-key metatable (missing keys fall back to the key). Wrap new static UI strings in `L["…"]` and add them to the enUS manifest.

## Settings Schema

`NS.Defaults` is the source data; `settings/Schema.lua` turns it into an ordered `rows` list keyed by dot path. Eight row kinds:

- `General.enabled` — addon-wide master toggle (bool). `General` is a **virtual category** with no entry in `NS.Defaults`; stored as `db.profile.enabled` at the profile root.
- `General.visibility` — when the overrides apply (`always` / `inCombat` / `outOfCombat` / `never`); stored as `db.profile.visibility`, cleared back to nil on `always`.
- `state.debugConsole` — the debug console window's visibility (bool); `sessionOnly`, stores nothing.
- `global.minimap.shown` — the minimap button's visibility (bool), stored as `db.global.minimap.hide` (the path names the row's sense, the store keeps the library's key: WS-06, anti-pattern #81; no migration), in `db.global.minimap`, which is **LibDBIcon's own table** (`launcher-§3`). Global rather than profile on purpose: a profile switch must not move a player's buttons. **And it survives a reset as a *property* of the setting rather than as a consequence of that scope** (`launcher-§3`): a minimap-button choice is a per-installation display preference, like the angle the player dragged the button to, so neither options-ui-§12's *Reset all settings* nor a page-scoped **Defaults** button may un-hide it or re-hide a shown one. **Neither reaches it here** — the global reset is `db:ResetProfile()` and this addon has a real `profile` section for it to empty, the General page's **Defaults** button is bound to that same reset-all path (`PrettyChat:ConfirmResetAll` → `ResetAll`, `options-ui-§12`), and the Categories page's (`PrettyChat:ResetCategoriesPage`) walks only the message categories, never the virtual `General` this row is wired onto. No exemption is needed and none is declared; `tests/test_launcher.lua` drives both resets and reads the store back. The row's sense is **inverted** against the stored key — the label says shown, `hide` says hidden — so its `get`/`set` negate at the single write seam.
- `<Category>.enabled` — per-category toggle (bool).
- `<Category>.<GLOBALNAME>.enabled` — per-string toggle (bool).
- `<Category>.<GLOBALNAME>.format` — per-string format string.
- `skin.<leaf>` — the eight skin keys (`source`, `skin`, `ignorePanel`, `ignoreFonts`, `font`, `texture`, `outline`, `pickerSeen`), stored at `db.profile.skin`, `skipRender` rows the library's Skin tab draws, each `noReapply` so a skin write runs no `ApplyStrings` pass ([§ Skins](#skins)).

Every row write from `/pc set`, `/pc reset <path>` and the panel widgets goes through `NS.Schema.Set(path, value)`, the **single write path**; the Categories page's Defaults button and the per-string Reset message button go through its batched entry `Schema.ResetRows(rows, label)`. **The seam is `LibKa0s-Schema-1.0`'s** (adopted at v1.55.0). `settings/Schema.lua` makes one runtime instance over `rows`, `NS.SchemaRuntime`, with no `resolveRoot` because every row carries its own `get` / `set`. `Schema.Set`, `Get`, `FindByPath`, `AllRows`, `ApplyDefault` and `CountChangedRows` are its members bound under the host's names, and the Options and Slash descriptors take the same members as values. With LibKa0s absent the instance comes from the host's write-completing, log-silent degradation stub, so `/pc enable`, `/pc disable`, Reset All and the gate still work, and only the debug lines are dropped. `tests/test_surface_parity.lua` pins the stub's surface against the live instance and the library. Row `set()` closures are pure DB writes, each wrapped in `PrettyChat.Batch` where it is built. The runtime writes the `[Set]` line, then runs `announce` (`PrettyChat:ApplyStrings()` + `Schema.NotifyPanelChange()`). The conversion-signature gate is each format row's `validate`, which the runtime runs on every entry before anything is stored. A refusal returns `false, err, why` and refreshes the panel so the box shows what actually **is** stored. `Schema.ResetRows` asks the same gates, writes each row's default through its `set()`, then runs one `ApplyStrings` pass, one `NotifyPanelChange` and one `[Set] reset <label>: N rows` line for the whole batch, N the rows it changed (debug-logging-§10). Every stored row **auto-clears** on a default match (a value equal to the default deletes the stored key), and a `set()` that empties a `strings` / `disabledStrings` / category table drops it, so SavedVariables holds only what a player changed. At load, `Schema.validation` records that every row path resolves to a backing default (loud `NS.Print` warn on any miss). Settings persist in `PrettyChatDB` via AceDB, every character starting on the shared `Default` profile (`AceDB:New(..., true)`); the Profiles page switches, copies, resets and deletes profiles ([profiles.md](./profiles.md)); the `profile` defaults come from `defaults/Profile.lua` (`NS.ProfileDefaults`) and `db.global.schemaVersion` is stamped by `Database.RunMigrations`. Detail: [schema.md](./schema.md).

**Structural registries (architecture-§5): none.** Storage keys: none qualify. `db.profile.categories` is keyed by the fixed `Schema.CATEGORY_ORDER` names, and each category's `strings` / `disabledStrings` by the fixed Blizzard GLOBALNAME set in `NS.Defaults`. The player never adds or removes a member, and every stored leaf has a row path (the load pass enforces this, below), so no collection passes the three-part test. Writer: none is needed. `PrettyChat:EnsureCategoryDB` (`modules/Override.lua`) only creates an empty category table on the first write from a row's `set()` closure, which is a traversal accessor, not a writer. Load pass: `Database.RunMigrations` (`core/Database.lua`), called from `OnInitialize` and from the `OnProfileChanged` / `OnProfileCopied` / `OnProfileReset` callbacks in `core/PrettyChat.lua`. It stamps `db.global.schemaVersion`, which is bookkeeping and not a row, and writes two other things. The first is the one migration step, `migrations[2]` (PRETTYCHAT-R-02), which runs on every stored profile: it moves a Loot-only `LOOT_ITEM_CREATED_SELF[_MULTIPLE]` override to the same key under `Tradeskill.strings` (unless Tradeskill has its own, or the value is Tradeskill's default), deletes both globals from Loot's `strings` / `disabledStrings`, and prunes what that empties. It runs before the repair, so a Loot override is lifted before it could be pruned as an orphan. The second is the repair `Database.PruneOrphans`. The repair drops any `strings` / `disabledStrings` key no schema row owns, such as an override for a global string a later version removed, then prunes the tables that empties (savedvariables-§1). This is why a category reset, which writes rows, always leaves no category table behind. The repair runs only after a complete walk: when a step raises, the stamp stays below the target and nothing is pruned, because the keys the next load's retry has to move (a v1 Loot copy is `migrations[2]`'s source, and no Loot row owns it any more) would otherwise be dropped as orphans (PCS-5). A non-numeric stamp reads as version 0. A stored stamp ahead of `SCHEMA_VERSION` means a newer build wrote the DB (a rollback): the load pass then writes nothing at all, no step, no restamp and no prune, and logs one `[Migrate]` line, so overrides for globals only the newer build has rows for survive. `PrettyChat:ResetAll` is the options-ui-§12 profile reset (`db:ResetProfile()`), a wholesale replacement and not a registry write.

**Named non-setting state (architecture-§5): one key.** `db.global.skinNotice`, owner `core/SkinSetup.lua`, in the class *a vendored library's own writes into a table the addon hands it*: the one-time skin notice's account-wide record, a number, the `lib.SKIN_NOTICE_VERSION` this account has seen or been told of. Its writer is `noticeStore.set`, which `core/SkinSetup.lua` hands to LibKa0s's `O.SkinNotice`; the library calls it when this addon claims and shows the notice, or records one another addon claimed. No row owns it, no reset reaches it (it is global, and `/pc resetall` resets the profile), and nothing forgets it. Named here since PCS-6 (2026-12-08); the 2026-09-12 sweep against Standard v2.44.0 predated the notice. Nothing else in `PrettyChatDB` falls in any of the four classes. The addon is frameless, so no geometry is drag-written; the debug console's drag (`libs/LibKa0s/DebugLog.lua`) moves the window for the session and writes nothing to SavedVariables. No view is remembered across sessions: the Categories tree's selection and fitted height live on the panel `ctx` (`ctx.__pcTree`, `ctx.__pcTreeH`) and die with it. The addon learns and records nothing else. No other vendored library is handed an addon table to write into (LibDBIcon's `db.global.minimap` is the `global.minimap.shown` row's backing store); AceDB's `profileKeys` / `profiles` bookkeeping is the store itself, not state inside it. Every other stored leaf is therefore a row, written through `Schema.Set` / `Schema.ResetRows` (or moved from Loot to its Tradeskill row path by the load pass's v2 migration), or the load pass's `db.global.schemaVersion` stamp. That also means there is no forget, purge or delete of learned or recorded data for debug-logging-§8 to trace; the only deletions are row resets, which the `[Set]` lines already cover.

**Resets.** `PrettyChat:ResetCategoriesPage` (the Categories page's Defaults button, page-wide per `options-ui-§13`; the header click confirms first through `PrettyChat:ConfirmResetCategories` and the `PRETTYCHAT_RESET_CATEGORIES` popup, the footer control resets directly because Blizzard has already asked) hands `Schema.ResetRows` every message category's rows in one batch. The General page's Defaults button is `PrettyChat:ConfirmResetAll`, the profile reset below. `PrettyChat:ResetString` (the per-string Reset message button) hands it that string's `.enabled` and `.format` rows. `/pc reset <path>` and the library's `applyDefault` hook (wired in `settings/Slash.lua` and `settings/OptionsSetup.lua`) go through `Schema.ApplyDefault` → `Schema.Set`, bare `/pc reset <category>` only prints guidance, and `/pc resetall` is the profile reset above.

## Message Bus

**There is none, because the addon sits below `architecture-§4`'s threshold** (Standard v2.65.0): the closed-bus MUST binds two or more feature modules, or a feature module whose game events a second feature module must react to. PrettyChat has **one** feature module, `modules/Override.lua`, and no second feature module reacts to its events — the combat watcher's two edges are heard only by the module that registers them. The AceAddon shell's `OnInitialize` / `OnEnable` handlers in `core/PrettyChat.lua` are not a feature module, and the watcher is a private frame that module owns (`events-frames-taint-§1`'s boundary-watcher carve-out), both of which the rule names as below the threshold.

The addon also publishes no named message. A whole-repo sweep of `core/ defaults/ modules/ settings/ locales/` returns zero `SendMessage`, zero `RegisterMessage` and zero `AceEvent` — AceEvent-3.0 is deliberately not vendored (`library-stack-§1` makes it mandatory only when used; the retired row's note is under `## Documented deviations`), so there is no bus to publish on and no sender/payload/consumer triple to tabulate.

What stands in its place is a **direct, synchronous fan-out inside the single write path**. `Schema.Set` (the runtime's `announce`, after the store and the `[Set]` line) and, once per batch, `Schema.ResetRows` call `Schema.NotifyPanelChange()`, which drives **both** refresher registries: `LibKa0s-Options-1.0`'s per-page `ctx.refreshers`, and this addon's own `Schema.RegisterRefresher(category, fn)` list — the one the bespoke per-string blocks in `settings/Panel.lua` sign up to, because a hand-built block is invisible to the library's registry. Each refresher runs under `pcall`, so a page whose AceGUI widgets have been released cannot take a `/pc set` down with it. Sender, payload and consumers are a function call and its closure rather than a message name; detail in [schema.md](./schema.md).

**Re-check trigger:** a second feature module, or one that must react to the watcher's events. Either crosses `architecture-§4`'s threshold and the bus MUST exist from that change on. The first `LibStub("AceEvent-3.0")` in this addon is a trigger too: it means there are named messages, which belong in a table here, and it ends the watcher's carve-out (`## Event Subscriptions`).

## Slash Commands

`/pc` and `/prettychat` dispatch through one ordered `COMMANDS` table in `settings/Slash.lua` (help text is generated from the same table). Verbs: `help`, `config`, `skin`, `version`, `list`, `get`, `set`, `reset`, `resetall`, `profile`, `test`, `debug`, `diagnostics`, `enable`, `disable`. The last two are the reserved **aliases** (`slash-commands-§2`): they write `General.enabled` — the Master-controls *Enable PrettyChat* row's own stored path — through the same `NS.Schema.Set` seam the checkbox writes through, and hold no state of their own. `/pc` keeps working while the addon is disabled, so the pair is never one-way: `OnInitialize` registers the chat command unconditionally and nothing unregisters it. **The disabled surface is the full reserved set** (`slash-commands-§2`, `§7`): `help`, `config`, `version`, `enable`, `disable`, `debug`, `perf`, `diagnostics` and the schema CLI (`get`, `set`, `list`, `reset`, `resetall`) all answer normally, and so does this addon's own `profile`; the **bare `/pc` opens the settings panel** — the case that settled the rule when v2.56.0's narrowing was reversed at v2.57.0. What a disabled addon *does* refuse is a verb that drives its FEATURES: one tagged line naming `/pc enable`, and nothing else. **The gate is the library's** (`LibKa0s-Slash-1.0`, the vendored minor — 20 as of LibKa0s v1.75.0): the descriptor passes `isEnabled` (asked at dispatch time, never cached), `brandName`, and a `liveVerbs` built at load from `lib.LIVE_VERBS` plus `profile`, and the wording is `lib.DISABLED_LINE_FORMAT`, so neither the reserved set nor the line is restated here. `liveVerbs` *replaces* the set rather than adding to it, which is why it is built from the library's list rather than written out; `profile` is a host verb the library leaves off its list (Slash minor 17), and switching to a profile where the addon is on is a repair. The feature verbs refused are `test` and `skin` (the reserved skin-picker verb, LibKa0s v1.82.0's `O.SkinVerb` through `NS.RunSkinVerb`); the General page's Test button is not a verb and is not gated. A bare `/pc` runs `config`, which opens the parent settings page; `/pc help` prints the command list (slash-commands-§4). `NS.COMMANDS` is published as positional triples so the landing page renders the same list through `Sl:LandingRows()` — one formatter, two surfaces. Dispatch, help, the schema verbs, the `key = value` pair and the parser are `LibKa0s-Slash-1.0`'s; this addon adds a `format` hook (the `||` doubling) and a `parse` hook (the `||` unescape on the way in; the library keeps a free-text value whole). `reset` takes a **path**, not a category. Chat input requires `||` for a literal `|`. Detail: [slash-dispatch.md](./slash-dispatch.md).

## Event Subscriptions

**Two, and only while the player has asked for them.** PrettyChat registers no chat filters and hooks no chat frames — the entire mechanism is overriding `_G[GLOBALNAME]` and letting WoW's chat code read it lazily (which is why every other addon reading those chat events sees PrettyChat's wording too: `## Known Limitations`, handoff H-1) — and the only lifecycle hooks are the AceAddon callbacks `OnInitialize` (DB + migrations + slash registration) and `OnEnable` (snapshot Blizzard originals → arm the combat watcher → `ApplyStrings` → register panels).

| Event | Registered by | When it is registered | What it does |
|---|---|---|---|
| `PLAYER_REGEN_DISABLED` | `PrettyChatCombatWatcher` (`modules/Override.lua`) | only while the addon is **stood up** AND `General.visibility` is `inCombat` or `outOfCombat` | one `ApplyStrings` pass + one `[Visibility] combat entered (<mode>) → applied N restored M` line (`left` on exit) |
| `PLAYER_REGEN_ENABLED` | the same frame | the same condition | the same |

The watcher frame is **created lazily on the first combat-scoped write** and its events are dropped again the moment either condition stops holding (`PrettyChat:SyncCombatWatch`), so a default install — `visibility = "always"` — creates no frame and registers nothing at all, and a **disabled** install registers nothing whatever the visibility says. That gating is what keeps the `performance-§12` exemption below intact, and it is pinned by `tests/test_override.lua` and `tests/test_disabled.lua`. Adding an unconditional event subscription or a chat filter would change the addon's compatibility contract. (What the addon has instead of a bus is under `## Message Bus` above.)

**Registration goes through `NS.Util.SafeRegisterEvents`** (LibKa0s-Core's helper, bound in `core/CoreSetup.lua`): the `C_EventUtils.IsEventValid` front gate, then a `pcall`, so a name a future client retires costs only itself instead of raising through `SyncCombatWatch` and leaving the watcher deaf. A refused name is recorded once in `NS.RejectedEvents`, logged as one `[Events] rejected …` line beside the change-gated `[Events] combat watch armed: N/2 events` line (so once per arming, never once per re-registration, debug-logging-§9), and appended to the `[Init]` session summary as `, rejected events: <names>` (`core/DebugLogSetup.lua`); on a current client the list stays empty and the summary is unchanged (`events-frames-taint-§1`, PC-85).

**The watcher is `events-frames-taint-§1`'s boundary-watcher carve-out** (Standard v2.65.0), not a deviation, so it has **no** `## Documented deviations` row: PrettyChat embeds no AceEvent-3.0 anywhere, and this is its one private frame, carrying only the non-unit combat edges, created lazily, and fully unregistered (`UnregisterAllEvents`) on stand-down from the latch's disable path (PC-84).

## The disabled state is total

**Disabled means this addon is not running** — not hidden, not quiet, not skipping a repaint (`slash-commands-§7`). Until the latch landed, *disabled* here was a **draw gate**: `IsAddonEnabled()` was one rung of `ApplyStrings`' ladder, so the Blizzard originals came back and nothing else changed. `PrettyChatCombatWatcher` stayed registered for `PLAYER_REGEN_DISABLED` / `PLAYER_REGEN_ENABLED` whenever a combat-scoped visibility was stored, and every combat boundary went on waking the addon up to walk 79 globals and decide to restore them again, on an addon the player had switched off. From outside that is indistinguishable from standing down, which is how the shape survived every audit (anti-pattern #85).

**One latch, two named holds.** `core/LifecycleSetup.lua` publishes `NS.Lifecycle`, a `LibKa0s-Lifecycle-1.0` instance. `disabled` is taken from the stored `General.enabled` path — at load in `OnEnable`, from the row's `set` (so the checkbox, `/pc enable` / `/pc disable` and `/pc set General.enabled false` all drive it), and re-evaluated on AceDB's three profile callbacks, because a profile switch can flip the path with nothing else touched. `perf` is the hold `LibKa0s-Perf-1.0` takes for a capture's suspended arm; **this addon never takes it**, under the recorded `performance-§12` exemption below. The latch is wired anyway, because the point of it is that **releasing one hold must not stand up an addon the other is still holding down** — and `/pc enable` is a live verb, so a player can hit it mid-capture.

**What stands down.** The combat watcher's two event registrations, actually **unregistered** — `SyncCombatWatch` reads the latch as its *first* term, so the ladder answers no **at the source** and a later visibility change cannot re-arm it behind the switch's back. And every `_G[GLOBALNAME]` override restored to this client's pristine value, which for a frameless addon whose display *is* the chat text is the whole of "nothing is drawn". And the one timer this addon arms, the one-time skin notice's combat retry (a `C_Timer.NewTimer` handle in `core/SkinSetup.lua`), canceled first through `NS.CancelSkinNoticeRetry`, so a retry armed before the switch never fires after it and never records `db.global.skinNotice` on a disabled addon (PCS-1; `tests/test_disabled.lua`'s *disabled/4b* pins it). There is nothing else: no AceTimer, no `C_Timer` ticker, no `OnUpdate`, no message, no bucket, no hook of any kind, and no secure or attribute work — so `§7`'s combat-lockdown carve-out has nothing to defer, and no `PLAYER_REGEN_ENABLED` completion is held pending. The first-run skin picker, if it is up, goes down too, without marking the profile as having seen it (`modules/Override.lua`'s stand-down calls `NS.HideSkinPicker`), and it is never shown while the latch is down.

**What survives, because it is SETUP and not a feature.** The `/pc` and `/prettychat` chat commands and the whole dispatcher; the settings-category registration and its panel body; the AceDB handle, the single write seam and the three profile callbacks; and the launcher's broker object and minimap button. The skin is setup as well: a disabled addon still wears its stored skin, and the Skin tab still writes and applies it. Neither launcher button is refused (`launcher-§2`, Launcher minor 4): left-click opens the settings panel, which `§7` itself keeps standing, and right-click opens the options menu, whose **Enabled** entry stays live so the addon can be switched back on from it. Opening either writes no SavedVariables. The hover tooltip stays too, and reads `Enabled: No`.

**The seam is one mechanism, not two.** `PrettyChat.Reapply` is both latch arms: it asks the state as it is *now* and makes the client agree, which is the honest implementation of going down and of coming back up. A second teardown path beside it would be two mechanisms that must agree about what inert means, and they diverge on the first module added after the second one is written. `standUp` therefore rebuilds **from current state**, never from a snapshot — a visibility changed while the addon was off is honored the moment it comes back (`performance-§6`).

The conformance suite is `tests/test_disabled.lua` (`§7`). Every assertion is made against the **registration set**, through the kit's recording mock, and never against a handler's return value: a suite that called a handler and asserted it returned early would certify the draw gate it exists to catch.

## Frame layering

**PrettyChat is a frameless addon and owns no strata** (`frame-layering-§5`). Its output is text in Blizzard's chat frames, and every visual surface belongs to someone else: settings widgets inherit the Settings canvas (`HIGH`), the debug console and copy window are LibKa0s's (`DIALOG` and `FULLSCREEN`; the console is toplevel from v1.77.0 and re-raises a shown confirmation), the reset confirmations are Blizzard StaticPopups, and pullouts, tooltips and the minimap button are AceGUI's, Blizzard's and LibDBIcon's. So `core/`, `modules/` and `settings/` call no `SetFrameStrata`, `SetFrameLevel`, `SetToplevel` or `Raise`, which `tests/test_layers.lua` pins. The addon's tiers, all of them inherited, are stated once in the header of `NS.Const.LAYERS` (`core/Constants.lua`), whose `STRATA` and `LEVEL` maps are empty by design; the library-owned values are `frame-layering-§6`'s, not copied here.

## Skins

PrettyChat wears a skin (skinning-§3; Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items
PC-01 to PC-04, and its library follow-ups `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, which re-vendored
LibKa0s v1.81.0 with nothing to delete here) through `LibKa0s-Skin-1.0`, with this addon as the **owner** `PrettyChat`. It draws
no frame of its own, so almost everything a skin changes is a library surface that follows the owner
with no host code: the settings chrome, tab strips and composed rows, the combat cover, the debug
console and its copy window, the Skin tab and the first-run picker. What is the host's:

- **The seam.** `core/SkinSetup.lua` registers the owner at file load with its read and write seams
  (`NS.SkinChoice`, `NS.WriteSkinChoice`, both through `NS.Schema`) and four owner tokens. `pc.note`
  and `pc.tipNote` are the `#aaaaaa` gray the settings notes and the list tooltip's lines drew, exact
  under Ka0s Default and following `text.muted` and `gtip.subtle` in every other skin (decisions X1,
  X2 and X12). `pc.reportLabel` and `pc.reportHead` are the `/pc test` report's green labels and gold
  category header in the debug console, `#40ff40` and `#ffd700` under Ka0s Default and following
  `sem.good` and `text.heading` in every other skin (owner ruling U-25, 2026-11-20). With the library absent its facade answers every name from `NS.SKIN_FALLBACK`, which
  `tests/test_skinsetup.lua` holds to the library's values.
- **The choice.** Eight profile keys under `skin.*`: `source`, `skin` (a new profile's is
  `NS.DEFAULT_SKIN`, `Skin:DefaultSkin()`: WoW Forever on the Forever client, Ka0s Default on Retail;
  LibKa0s v1.94.0, skinning-§2), the Scope's `ignorePanel`
  (**Ignore settings panel**, on in a new profile, so the settings pages stay the client's) and
  `ignoreFonts`, the `font` and `texture` overrides, the **Font outline** `outline` (LibKa0s v1.82.0,
  ruling D-06 of Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`: `all`, `hud`, the default since v1.83.0, or `off`,
  stored through the same write seam as the overrides and applied with `Skin:SetOutline`), and
  `pickerSeen`. Each is a `skipRender` schema
  row on General's Skin tab, carrying `noReapply` so a skin write skips the format re-apply
  ([schema.md](schema.md#row-kinds)). `NS.ApplySkinChoice()` applies the whole stored choice after
  `AceDB:New` and first on every profile event (`core/PrettyChat.lua`).
- **What the host paints.** The settings notes (the GLOBALNAME caption, the Categories footnote, the
  landing page's alias row) read `NS.PanelEscape("pc.note")`: the skin's `pc.note` while the Scope
  skins the panel, and the token's Ka0s Default copy (`#aaaaaa`) while **Ignore settings panel** is
  ticked, so they stay in the client's look with the rest of the page. The list entry's GameTooltip
  lines read `pc.tipNote` and the title `gtip.value` whatever the Scope says, and the tooltip frame
  stays Blizzard's (X8). `NS.PanelEscape` is the host-side gate the library's Scope asks of a host
  that paints a settings-page surface from tokens itself (decision D-03 of the follow-ups): it reads
  the public `Skin:GetIgnore(owner)`. A token the facade does not resolve takes its `NS.SKIN_FALLBACK` copy, so
  an escape is never nil. The
  Categories `TreeGroup` and its editor widgets, and the Profiles page's AceConfigDialog tree, are
  acquired past the Options owner proxy, so `NS.SkinPaintAceTree` paints them after every build
  while the Scope skins the panel. Under Ka0s Default the TreeGroup keeps its colors and takes the
  library's flat edge (X11).
- **The `/pc test` report in the console** (owner ruling U-25 of 2026-11-20, Ka0sAddonsCommonTasks
  `docs/2026-11-20-LIBKA0S_94_97_99_100/SD_RULE.md`). The report lives in the skinned debug console,
  not in chat, so the chat-line ruling L13 does not hold its colors. `modules/Override.lua`'s
  `reportPalette` reads, when the report is written, `pc.reportLabel` for the `Name:`, `Original:`
  and `Formatted:` labels, `pc.reportHead` for the `Category:` header and `pc.note` for the gray
  `(original not available)` and `(error: ...)` lines; the header and footer carry no escape, so they
  draw the console's own `log.text`. Ka0s Default keeps the report's bytes apart from those two
  lines' white. Only a degraded load with no console sends the report to chat, and that report
  keeps `NS.Const.Color`. A line already in the console keeps the colors it was written in, as any
  message's own escapes do there; the next report reads the new skin.
- **The first-run picker** (owner ruling O3). `NS.MaybeShowSkinPicker` shows `O.SkinPicker` at
  the end of `OnEnable` and after every profile event while the profile's `pickerSeen` is false,
  the addon stands up and the player is out of combat; a login in combat skips it until the next.
- **The picker's eye** (LibKa0s OptionsSkinPicker minor 11, `spec.preview`; the owner's answer in
  Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`, which replaces decision X6's no-eye).
  PrettyChat has no window, test mode or unlock mode, so its preview mode is `"console"`:
  `NS.SkinPreview` is the debug console filled with `/pc test`'s sample lines. `isActive` and
  `isShown` read `NS.DebugLog:IsShown()`, the state the General page's console checkbox and
  `/pc debug` move. A fresh showing with the console hidden calls `enter`, which runs
  `PrettyChat:TestToConsole(nil, true)` (the Test button's and `/pc test`'s act, quiet: no report
  header and no chat pointer, AD-79-PC); the eye calls `exit`
  (`NS.DebugLog:Hide()`) and `enter` again, and is lit while the console is up; every close (Apply,
  Apply to all, the gear, the close control, Escape, `NS.HideSkinPicker`) puts the console back as it
  was at the open, through the library's restore. A console the player already had open is left
  alone, and an `enter` after the eye hid it, or the restore of one, only shows it again: one sample
  per showing, never written into the player's own console. Nothing is stored, so a /reload with
  the picker up leaves the console closed. The `eye` icon is declared beside the `settings` gear. The library titles it *Choose a skin*, with the owner label on its own line above the
  dropdown (v1.81.0), and under it the Skin tab's rows (v1.83.0): Font, Texture, Font outline and the
  Scope, which preview and are written only by Apply or the gear. Its `onClose` is the one write of
  `pickerSeen`; `NS.HideSkinPicker` (the stand-down, a profile event) takes it down without writing it.
  `/pc skin` (`NS.RunSkinVerb`, the library's reserved verb `O.SkinVerb`, ruling D-16) opens the same
  window whatever `pickerSeen` says.
- **No HUD.** Nothing here has a bar, icon, glow or HUD style row, so there is no `fromSkin`
  companion and no one-time reset to the skin (owner ruling O2 has nothing to reset; PC-03 is a
  recorded exception of the rollout). For the same reason v1.81.0's HUD rulings (Ignore fonts
  reaching HUD text, a HUD face per skin) and its retired stock look under Ka0s Default reach nothing
  of this addon's.
- **No font setting** (checked for v1.82.0, ruling D-07 of Ka0sAddonsCommonTasks
  `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, item PC-01). Every font setting must carry size, color
  with a class-color option, flags with *From skin* as the default, and shadow; PrettyChat has none to
  hold to that set. Its output is chat lines in the chat frame's own font, and the one face it names,
  the debug console's JetBrains Mono (`NS.Const.FONT_MONO`), is the console's mono role, handed to
  the library and never outlined. So there are no stored flags to move onto *From skin* and no HUD size
  to scale (`S.HudFontSize`). The degraded facade still answers `FontFlags` and `HudFontSize`, so the
  facade parity holds. The Skin tab's **Font outline** (`skin.outline`, above) is the one font choice,
  and it reaches only the library's surfaces.

Left alone on purpose: chat output, the `[PC]` tag and the slash-commands-§5 palette (X7); the
`/pc test` report's markup when it goes to chat on a degraded load (D3; the console's report reads
the skin, U-25, above); the shipped and player formats
and their rendered samples (the addon's content, not chrome); the reset StaticPopups, GameTooltip's
frame, the LibDBIcon button and its tooltip; and the brand art.

## Taint Notes

- The panel-open guards on `InCombatLockdown()` before `Settings.OpenToCategory` — the protected category-switch taints the panel for the session if called under combat lockdown. The guard lives **inside the library's `OpenOptionsPanel`** rather than in the slash dispatcher, so every caller is gated; `PrettyChat:OpenConfig` is a one-line delegate and there is deliberately no second open path (options-ui-§2).
- The category-tree expansion reaches into private `SettingsPanel` internals (`GetCategoryList`, `GetCategoryEntry`, `SetExpanded`) inside a `pcall`. That code is `LibKa0s-Options-1.0`'s now, and it is silent when the private API moves — see [LIBKA0S-04](https://github.com/tusharsaxena/PrettyChat/issues/9).
- The always-show-scrollbar patch reaches into AceGUI ScrollFrame internals and restores stock behavior on widget release so the shared AceGUI pool isn't polluted for other addons. Also the library's (`OptionsScroll.lua`).
- `SetRenderer` puts the **combat lock** on the page itself, because the Blizzard AddOns sidebar reaches a panel without going through the panel-open at all — the path a user is most likely to take mid-fight. Since LibKa0s v1.46.x (options-ui-§2, anti-pattern #88) a page shown in combat is **covered, not closed**: nothing renders, nothing of Blizzard's settings window is touched, one gray `COMBAT_LOCKED_NOTICE` line is printed per combat, and writes / Defaults / tab switches are refused until `PLAYER_REGEN_ENABLED` draws the page. The lock is the library's alone — this addon has no host-side combat guard on the settings surface.
- The two reset StaticPopups (`PRETTYCHAT_RESET_ALL`, `PRETTYCHAT_RESET_CATEGORIES`) are **registered on first use, never at load** (PCS-4): `settings/Panel.lua`'s `ensurePopups` runs at the top of `PrettyChat:ConfirmResetAll` and `:ConfirmResetCategories`, with `preferredIndex = 3`. A `StaticPopupDialogs` entry written at file load is the boot-time shape the vendored client-quirks catalog ([midnight-quirks.md](./midnight-quirks.md)) says has made the game menu's Logout raise `ADDON_ACTION_FORBIDDEN` in two other repos. Never observed here; `tests/test_panel.lua` pins the lazy shape and smoke INSTALL-8 is the in-client check.
- No `SecureHook`, no protected-frame creation, no combat-sensitive writes beyond the guarded panel open and the library's combat lock.

## Known Limitations

- **Retail and WoW Forever** (`## Interface: 120105, 16001`), one codebase and no client branching:
  every feature serves both clients ([Per-client features](#per-client-features)). No Classic flavor.
- **Snapshot is load-time.** `OnEnable` snapshots Blizzard originals only for strings mentioned in `NS.Defaults` (79). Adding a new `globalName` needs a `/reload` for the snapshot to capture its pristine value.
- **A skin switch does not recolor a report already in the console.** The `/pc test` report's labels
  read the skin when the report is written (U-25, [§ Skins](#skins)), and the console keeps each
  line's own escapes when it redraws on a switch. Run the report again, or reopen the skin picker's
  eye in a new showing, to see the new skin's labels.
- **Positional format rendering is WoW-only.** `%n$s` specifiers rely on WoW's extended `string.format`; the headless test harness (stock Lua 5.1) can't render them and asserts graceful degradation instead.
- **The rewritten text is every addon's text (handoff H-1).** Overriding `_G[GLOBALNAME]` changes the payload Blizzard's chat code builds, so the `CHAT_MSG_LOOT`, `CHAT_MSG_CURRENCY`, `CHAT_MSG_MONEY` and `CHAT_MSG_COMBAT_*` (XP, honor, faction) lines reach **every** addon in PrettyChat's format, not only the chat frame. A parser that compiles match patterns from those globals must build them from the live global, or re-check them against it on each parse; a pattern compiled once goes stale silently. The globals change mid-session on any settings write, a profile change and a stand-down, and under `General.visibility` `inCombat` or `outOfCombat` at **every combat boundary** (`## Event Subscriptions`). Known consumer: LootHistory, which now keeps beside each compiled pattern set the exact source globals it was compiled from and rebuilds the set when PrettyChat rewrites them (LootHistory `core/Util.lua`, `Util.ParseSelfLoot` / `Util.ParseSelfCurrency` / `Util.ParseRollWon`). It used to compile those patterns once per session and stop recording self-loot and currency in the other state until `/reload`; that stale-cache defect was fixed in LootHistory@79131e3 (handoff H-1, PRETTYCHAT-R-01). The fix is LootHistory's; PrettyChat adds no API, bus message or chat filter for it. In-client check: OVR-9 in [smoke-tests.md](./smoke-tests.md#ovr).

## Documentation map

Every `.md` under `docs/` appears in exactly one table below (`documentation-§3`). Frozen and
generated directories are named once each and never enumerated per run: `docs/audits/`, `docs/reviews/`, `docs/automated-tests/`, `docs/revendor/`, `docs/superpowers/`,
`docs/seed-research/` (one bundle per seed-validation run, [validate-seeds.md](./validate-seeds.md)).

**Audit and review history.** The most recent compliance audit is [audits/2026-10-07/](./audits/2026-10-07/)
(audited against Standard **v2.76.1**); the most recent engineering review is
[reviews/2026-10-07/](./reviews/2026-10-07/). Earlier audit bundles are kept for history:
[2026-09-23](./audits/2026-09-23/) (Standard **v2.64.0**), [2026-09-08](./audits/2026-09-08/) (Standard **v2.39.0**), [2026-09-07](./audits/2026-09-07/) (Standard **v2.38.0**), [2026-08-05](./audits/2026-08-05/)
(**v2.21.0**), [2026-08-04](./audits/2026-08-04/) (**v2.17.1**), [2026-07-18](./audits/2026-07-18/)
(**v2.7.0**, its open MUST/SHOULD items remediated in `1c0248a`) and [2026-07-12](./audits/2026-07-12/),
which predates the modular restructure and carries the only `06_EXECUTION_OUTCOME`. Re-audit with
`/dev-copilot:wow-standards-audit`.

**There is no `docs/agent-context.md`, and it MUST NOT be created** (the standard deleted it in
v2.17.0; shipping it is anti-pattern #49). The root `CLAUDE.md` stub is the repo's only agent brief.
Older audit bundles, review bundles and plans under `docs/` predate v2.17.0 and still name the file,
and some describe a four-file or an `agent-context.md`-based set. Those are **frozen history** —
never a live requirement, and never a reason to "restore" the file.

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `scope.md` | What the addon restyles in chat, and what it leaves to Blizzard |
| `module-map.md` | Every non-vendored file, its responsibility, and load order |
| `schema.md` | The persisted shape, every default, and the migration seam |
| `settings-panel.md` | The panel tree, per-option behavior, and the write seam |
| `data-flow.md` | Message in → override pipeline → what the player reads |
| `common-tasks.md` | Recipes for the changes made most often here |

### Conditional (documentation-§3, Tier 2)

| Doc | Status | Trigger |
|---|---|---|
| `slash-dispatch.md` | Present | 15 verbs in the command table |
| `midnight-quirks.md` | Present | Clients value `Retail · Forever` includes Retail (client-quirks-§1): the vendored client-quirks catalog (client-quirks-§1); the addon's own section holds the two-client Interface line entry |
| `forever-quirks.md` | Present | Clients value `Retail · Forever` (forever-quirks-§1): the vendored Forever quirks catalog; the addon's own section is empty |
| `message-bus.md` | Not applicable | The addon defines no cross-module messages |
| `compat-layer.md` | Not applicable | Not applicable — compat's applicability condition (Standard v2.65.0): PrettyChat calls no deprecated or version-variant client API outside LibKa0s's majors, so it carries no `core/Compat.lua`. Its one former shim, `Compat.GetAddOnMetadata`, is now `LibKa0s-Env-1.0` behind `core/EnvSetup.lua` |
| `profiles.md` | Present | The Profiles page (AceDBOptions, `settings/Profiles.lua`) makes AceDB profiles user-visible |
| `debug.md` | Present | The diagnostics report (`/pc diagnostics`, `debug-logging-§14`) is a debug surface beyond the library console, so this trigger fires in every Ka0s addon. The page documents the report and the tags the console carries |
| `perf-analysis/README.md` | Not applicable | No performance harness is wired — see `performance.md` |
| `forever-probes.md` | Not applicable | Required when Clients includes Forever **and** the addon carries an unanswered WoW Forever probe. Clients is `Retail · Forever`, but PrettyChat has never carried an unanswered probe: the own section of [forever-quirks.md](./forever-quirks.md) is empty (measured 2026-12-08) |
| `known-limitations.md` | Not applicable | Required when `## Known Limitations` above passes roughly 60 lines; it is 12 lines (measured 2026-12-08) |
| `taint.md` | Not applicable | Required when `## Taint Notes` above passes roughly 60 lines; it is 8 lines (measured 2026-12-08) |

### Verification and record

| Doc | Covers |
|---|---|
| `testing.md` | How to run the harness and lint; the green commit gate |
| `smoke-tests.md` | The in-game smoke-test suite |
| `test-cases.md` | The generated case inventory (authoritative pass count) |
| `performance.md` | The addon performance page |
| `automated-tests/README.md` | What the automated-test record is and how to produce it |
| `automated-tests/RESULTS.md` | One row per run; generated, never hand-edited |

### Addon-specific (documentation-§3, Tier 3)

| Doc | Covers |
|---|---|
| `global-strings.md` | The GlobalStrings sub-tree: what is overridden, how it is generated, and why the dump is exempt from the 1500-line cap (the three `layout-§1` conditions and what the gate checks) |
| `validate-seeds.md` | The seed-validation contract `/dev-copilot:validate-seeds` runs: the 79 dependent keys checked against each client's `GlobalStrings` DB2, and the copy regenerated per Retail build (`tools/seeds/globalstrings.py`) |
| `performance-sweep.md` | The committed `performance-§12` sweep behind the exemption, and the PC-R-05 load-time measurement |

## Documented deviations

Every ratified deviation from the Ka0s WoW Addon Standard lives here and **only** here
(`documentation-§3`). A decision may be *reasoned* at length in this repo's GitHub issues
or in an audit bundle, and the row cites that id — but **a deviation not in this table is not
ratified**, and an audit that cannot find a decision here re-files it as an open MUST.

**Re-check trigger** is the condition that ends the deviation, written so a reader can tell whether it
has already fired. A row whose cited rule the standard has since changed — so the behavior is now
mandated or permitted outright — is **retired**, not kept.

A `PC-NN` id in a **Why** cell is a deviation an audit filed and resolves in `docs/audits/`; a
`PC-R-NN` id is a review finding and resolves in `docs/reviews/2026-08-05/` as `F-0NN`. The short
form is this repository's own shorthand — it is used in code comments and suites as well as here —
and the expansion is stated once, so a reader who has only ever seen the short form can follow it.
`PC-R-05` is that bundle's `F-005`; `PC-R-06` is its `F-006`.

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| `performance-§12` | No perf harness is wired: no `core/PerfSetup.lua`, no `PrettyChatPerfDB`, no `perf` verb registration, no `tests/perf.lua`, no `docs/perf-analysis/`. The **stand-down capability exists** (`NS.Lifecycle`, above) — what is absent is a probe to take the `perf` hold, so the latch carries exactly one hold in production | **Criterion (a) holds**, proven by the committed whole-repo sweep in [`performance-sweep.md`](./performance-sweep.md), last re-taken in PCS-1's commit, 2026-12-08. **Both (b) and (c)** apply, as [`performance.md`](./performance.md) states. Reasoned at length as [`LIBKA0S-12`](https://github.com/tusharsaxena/PrettyChat/issues/10) | 2026-08-05, re-checked 2026-09-02, 2026-09-08 (the 2026-09-02 sweep predated the settings-panel timer by one day) 2026-09-24 (PC-23, on the LibKa0s v1.56.0 tree) 2026-09-29 (SP-PC-02R, on the LibKa0s v1.63.0 tree, which adds the Profiles page's next-frame redraw) 2026-10-01 (DG-PC-01, on the LibKa0s v1.65.0 tree, line numbers only) 2026-10-09 (the sync-docs pass, on the LibKa0s v1.71.0 tree, line numbers only) and 2026-11-06 (the sync-docs re-take, on the LibKa0s v1.85.0 tree, which adds the skin notice's combat retry in `core/SkinSetup.lua`; the owner ruled it not a combat path, so the exemption stands) and 2026-12-08 (PCS-1, on the LibKa0s v1.124.1 tree: the skin notice's retry became a cancelable `C_Timer.NewTimer`, canceled at stand-down; same call site, line numbers moved) | **The first `OnUpdate` handler, repeating ticker, or event handler that runs DURING combat rather than at its boundary re-arms the full wiring MUST.** Re-run the sweep in `performance-sweep.md`: it now returns the watcher, the settings panel's next-frame fit, the Profiles page's next-frame redraw and the skin notice's combat retry, and the question to ask of any new hit is whether it fires while the player is fighting |
| `layout-§2` | `GlobalStrings/` is a **PascalCase, root-level** folder outside the mandated `core/ defaults/ settings/ locales/ modules/` skeleton (`layout-§1`), holding 26 machine-generated chunks (~22,879 Blizzard reference strings) plus the 23,842-line source dump `GlobalStrings/GlobalStrings.lua` | The modular layout has no home for bulk generated reference data. **Nothing ships and nothing loads:** since PC-R-05 the whole folder is `.pkgmeta`-ignored and `PrettyChat.toc` carries no chunk line, so it is repo-only reference data that `tests/test_defaults.lua` reads to check every override against Blizzard's real signature. Chunks stay cut by entry count, not by first letter, and each is under 1000 lines so the generated data stays out of `layout-§1`'s on-notice band (PC-49). Regenerate with `python3 tools/split_globalstrings.py` (the generator moved to `tools/` under `layout-§1`, "Where an authored generator lives"; its output stays here), which now REFUSES to run if the TOC has started loading the chunks again. **What is left in this row is the folder's NAME and PLACE, and nothing else.** It used to carry the dump's 1500-LOC breach too; `layout-§1` was revised on 2026-09-08 (standard v2.39.0) to cap generated non-shipping data at its generator rather than at its output, so the dump is exempt **by rule** and is recorded under *Files over the 1500-line cap* below rather than deviating here | 2026-08-05, cap half retired 2026-09-08 | **The old trigger has half fired and is replaced.** What ends this row now is a `layout-§2` revision permitting a PascalCase non-source folder at the root, **or** the folder moving under `tests/` now that it is a fixture rather than shipped data — which would settle the casing and the placement in one move. The `toc-file-§5` half of this pair was already closed; the cap half closed with the revision |
| `toc-file-§1` | `## Title:` keeps its rainbow `\|cRRGGBB…\|r` escapes and `## Author:` keeps its stylized `aDd1kTeD2Ka0s` casing | The color escapes and the casing are the addon's brand mark, kept deliberately rather than normalized to `Ka0s Pretty Chat` / `add1kted2ka0s` | 2026-07-12, narrowed 2026-09-24 | A decision to retire the brand mark |
| `options-ui-§6` | A category tab is an AceGUI `TreeGroup` — a 200px tree pane beside a content pane — instead of the schema-driven 50/50 two-column grid | The pane holds full color-escaped format strings — the Blizzard original, the user's replacement and the live preview — at FULL width, which is the width the deviation exists to buy; a 50/50 grid clips them, and `LibKa0s-Options-1.0`'s caller-driven `RenderGrid` offers `HALF` (0.5) or full width and no third ratio, so it cannot express a tree-plus-content pane at all (`LIBKA0S-06`). Justified in-code above `buildCategoryBody`. **Re-shaped 2026-09-03**: it was a 40/60 THREE-ROW editor (`LEFT_W` / `RIGHT_W`), with the string chosen from a secondary strip above it. The strip became the left column (see the `§13` row below) and the editor's three fields became full width inside the right one, so the split moved from inside the editor to the page — the ratio is still not one the flow engine has | 2026-07-31, re-shaped 2026-09-03 | `RenderGrid` gaining a third width ratio (`LIBKA0S-06`), or the pane no longer needing to show three format strings at full width |
| `options-ui-§13` | Inside a category tab, the format strings are chosen from a **vertical list** — AceGUI's `TreeGroup` — rather than from a secondary tab strip | `§13` permits a secondary strip inside one primary tab, and this page had one. A strip is packed **horizontally** and wraps: Experience registers twenty strings with names like *XP Gain (Exhausted, Group)*, which came out as **five rows of buttons** above the editor they select — chrome taller than its content, and a paragraph of buttons to scan for one name. The same twenty read down a column at a glance. What `§13` is protecting is intact: the division is ordinary content **inside the scroll** rather than a second pinned band, there is no third level, and the selection is session-only (`ctx.activeSubTab`, keyed per category). The widget is AceGUI's own `TreeGroup` — the container behind every AceConfig left nav — so the bordered panes, the selected row's highlight bar, the row spacing and the tree pane's scrollbar are all its, not this addon's. Justified in-code above `buildCategoryBody` | 2026-09-03 | An `options-ui` revision that names a vertical form for a secondary division — at which point this is permitted outright and the row retires — or the longest category shrinking to a strip that does not wrap |
| `testing-§1` | `tests/wow_mock.lua` is the thin extender over `tests/_kit/mock_base.lua` the rule asks for, but **`tests/loader.lua` survives** beside `tests/_kit/loader.lua` | The kit builds one shared environment whose `__newindex` writes through to the real `_G`. This addon's entire feature is rewriting `_G[GLOBALNAME]` and half the suite asserts on what landed there, so a shared environment would let one suite's overrides answer another suite's reads. `tests/loader.lua` is reduced to exactly that isolation need — a fresh mock per instance, `_G` pointed back at it, chunks compiled once — and takes everything else from the kit (`Loader.makeEnv`, `Loader.tocFiles`, `Loader.xmlFiles`). Reported upstream as `LIBKA0S-01` | 2026-08-02 | `tests/_kit/loader.lua` gaining an isolated-environment mode (`LIBKA0S-01`), after which `tests/loader.lua` is deleted outright |
| `localization-§1` | **PrettyChat ships English only.** `locales/` holds `enUS.lua` and nothing else, and the category names interpolated into two routed strings (`Enable %s`, `Rewrite %s messages. When off, every %s message uses Blizzard's original wording, whatever the switches below say.`) are English identifiers that no locale file can translate | The routing SHOULD is **largely satisfied**, and this row now carries the part that is not. Until M4-21 this cell claimed `tests/test_locale.lua` made an unwrapped string red. It did not and could not: the scan built its candidate set from a `gmatch` of `L["…"]`, so it could only ever find strings that were **already** wrapped — `testing-§12`'s own failure mode, sitting inside the check for this rule, which is how `settings/Slash.lua`'s usage lines stayed English through four audits with nothing going red. The suite now scans the same TOC-derived sources for string LITERALS and requires every unrouted one to be **recorded, with its reason**, in the residue register at the foot of `tests/test_locale.lua`; a new bare sentence in a settings file is red, and so is a register entry that has stopped matching the tree. Ten `settings/Slash.lua` and three `modules/Override.lua` lines were routed in that pass, byte for byte — `L` falls back to the key, so nothing a player sees moved. What the register holds is three kinds of thing: the shared degraded-install stem (`core/CoreSetup.lua`, `NS.LIBKA0S_MISSING`) and the five per-site tails that five whole-sentence keys would each duplicate; the lines whose prose is split across two mandated color spans (`slash-commands-§4`/`§5`), where one key would have to carry `|c…|r` escapes inside translatable text and two keys would re-create the fragments PC-R-06 removed; and the brand name and the descriptor fields crossing to LibKa0s, which must never be handed `NS.L` (LibKa0s `README.md`, "The `L` trap"). Below the register's floor sit the **one-word labels** — `Category: `, `Name: `, `Original: ` and `Formatted: ` in the `/pc test` report, and the 79 display labels in `defaults/Defaults.lua` — which read the same as a table key to any mechanical test and are unrouted; translating those is the localization pass no translator has yet asked for. What is recorded here is the shipping decision — no second locale file — and the one residue routing cannot reach. There were **four** such strings until the eight category pages became one tabbed page: `Reset all %s strings to defaults.` lost its caller, because one Defaults button over eight tabs cannot carry a wording fixed at panel-build time. The residue shrank; the deviation did not change. A category name is a **schema path segment** (`Loot.enabled`, `/pc set Loot.enabled false`), so translating the display name would either desynchronize it from the path a user types or need a second display-name table that only a translator can populate; neither is worth building before a translator exists. `localization-§3` makes this a terminal compliant state once it is a row here, and an audit **MUST NOT** re-file the routing SHOULD against it | 2026-08-05 | **The first non-English locale file added to `locales/`.** That fires both halves: the new file gets the four `%s` sentences, and the category display-name question becomes real and needs the second table |

**Retired on 2026-12-08, one row, because its re-check trigger fired.**

- **`options-ui-§15` — `[Test] [Reset all settings]` as the Master controls tab's closing pair.**
  Retired because `options-ui-§15` now names the home of a one-shot act: "a one-shot act is the
  composer's `leadButton`, not an extra", and that is exactly where `Test` already sits
  (`MASTER_SPEC` in `settings/Schema.lua`, drawn by the composer). Audit 2026-12-08 `PC-110`.

**Retired on 2026-09-08, two rows, both because the collision they recorded was upstream.**

- **`toc-file-§5` — `# Locales` immediately after `# Libraries`.** Retired because `layout-§1` and
  `toc-file-§5` now state the same Libraries → Locales → Core → Defaults → Modules → Settings order
  this TOC already follows, the trigger (WowAddonStandards#2) having fired on 2026-08-06. `PC-61`.
- **`library-stack-§1` — AceEvent-3.0 and AceTimer-3.0 not vendored.** Retired because the table now
  reads "mandatory" as mandatory **when used**, and this addon `LibStub`s neither, so leaving them
  out is compliant (`library-stack-§3`). `PC-52`.

**Retired and narrowed on 2026-09-24, one row and one half-row, each because what it recorded was compliant.**

- **`debug-logging-§2` — monospace console font with no LibSharedMedia registration.** Retired because
  `core/MediaSetup.lua` calls `Media.RegisterLSM(addonName)` and the font arrives as `Const.FONT_MONO`;
  LibSharedMedia-3.0 is unvendored, and the Skin tab's pickers read it through `getLSM` when another addon brings it. `PC-88`.
- **`toc-file-§1` — the `X-Wago-ID` half.** Narrowed out because the field is a MAY for Wago-listed
  addons and PrettyChat is on CurseForge only; add neither it nor a placeholder (issue #7 stays
  `state:will-not-do`). `PC-73`.

### Files over the 1500-line cap

`layout-§1` caps every **authored** `.lua` file this repository tracks at 1500 lines — `tests/`
included, and never mind that only five folders hold source — and carves out exactly two things:
vendored code (`libs/`, `tests/_kit/`), which is audited in the repository that writes it, and
**generated non-shipping data**, which is capped at its generator rather than at its output. A file
over the cap that neither carve-out reaches has three terminal states: peeled, an open issue naming
the seam a peel would follow, or a ratified row in the register above carrying a re-check trigger.
What the rule does not allow is a fourth — a file over the cap that nothing anywhere remarks on,
"the count sitting in a bundle manifest that no document reads". This table is the remark, and it
is why an audit **MUST NOT** re-file `layout-§1` against the file in it.

Measured 2026-09-08, re-measured 2026-09-23 and 2026-09-24 (unchanged for the dump), and re-measured
2026-11-15 after the dump was regenerated from Retail 12.1.5.70783 ([validate-seeds.md](./validate-seeds.md)), with

```sh
git ls-files '*.lua' | grep -v '^libs/' | grep -v '^tests/_kit/' | xargs wc -l | sort -rn
```

| File | Lines (2026-11-15) | Disposition |
|---|---|---|
| `GlobalStrings/GlobalStrings.lua` | 24,736 | `exempt` — `layout-§1`'s generated-data carve-out, handed to the gate as `Kit.layoutCap = { exempt = { "GlobalStrings/" } }` in `tests/run.lua`. Not a breach, so it carries none of the three terminal states; the three conditions ([global-strings.md](./global-strings.md#the-cap-exemption)) are the auditor's to re-check |

**This addon has no cap breach.** One file is over 1500 lines and it is the generated dump, which
the carve-out reaches. Nothing here is peeled, and nothing needed to be.

**Why the exemption holds, and what the gate does and does not check:** the three `layout-§1`
conditions, their re-check against the generator's move to `tools/` (`PC-83`), and the kit gate's
reach are reasoned in [global-strings.md](./global-strings.md#the-cap-exemption).

**The line count is dated because it drifts, and nothing asserts it.** What the gate asserts is the
*membership* of this table, in both directions: a file that crosses 1500 and is not listed here
turns the suite red, and so does a row for a file that has fallen back under the cap or been
deleted. The figure in that column is a measurement, not a claim about today.

**The 1000-1500 band is on notice, not in breach**: no file is in it on 2026-10-31.
`settings/Schema.lua` (1225; 1087 on 2026-09-27 and 998 at the v1.56.0 re-vendor, grown by the
remediation items and the skin rows that followed it) left it the same day, when `FX-PC-SIZE`
peeled the degradation stub into `settings/SchemaStub.lua` (228) and the skin rows into
`settings/SchemaSkin.lua` (121), by pure moves, and it fell to 903. `tests/test_panel.lua` (1125; 1053 on 2026-09-23) left it on
2026-09-27, one release run short of anti-pattern #53's limit: the Categories page's cases moved to
`tests/test_panel_categories.lua` (653) and it fell to 480, with the helpers both call in
`tests/panel_fixture.lua`. The 26
generated chunks are deliberately cut by entry count to stay under 1000 (PC-49) so a regeneration
cannot walk them into the band. The band is named here so a later reader can tell it was looked at
rather than missed; nothing in it needs a disposition until it crosses.

## External dependencies

Vendored under `libs/` (the BigWigs packager pulls nothing — no `externals`): LibStub, CallbackHandler-1.0, AceAddon-3.0, AceDB-3.0, AceConsole-3.0, AceGUI-3.0, **AceConfig-3.0** (Registry, Cmd, Dialog) and **AceDBOptions-3.0** (the Profiles page and nothing else, `options-ui-§3`), **LibDataBroker-1.1** and **LibDBIcon-1.0** (the launcher's pair, `launcher-§1` — neither is LibKa0s's dependency; it resolves both with `LibStub(…, true)` at `Register` time and degrades by name), and **[LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1** (`libs/LibKa0s/`, listed in the TOC as `libs\LibKa0s\LibKa0s.xml` after Ace3).

Ten of LibKa0s's twenty-nine majors are adopted: **Core**, **Env**, **Media**, **DebugLog**, **Slash**, **Options**, **Launcher**, **Lifecycle** (`core/LifecycleSetup.lua`, the stand-down latch of `slash-commands-§7`), **Schema** (`settings/Schema.lua`, the settings schema's runtime, since v1.55.0) and **Skin** (`core/SkinSetup.lua`, the look of every surface this addon owns, since v1.80.0; [§ Skins](#skins)). **Compat** and **Bus** are declined as structural misfits: the addon reads no spell, specialization or secret value, and it publishes no message (`## Message Bus`). Each decline is a `state:will-not-do` issue, recorded in `docs/revendor/2026-09-23-v1.55.0/`. **Perf is declined** under a recorded `performance-§12` no-combat-path exemption — the register row above, with its sweep in [performance-sweep.md](./performance-sweep.md) and its reasoning at [LIBKA0S-12](https://github.com/tusharsaxena/PrettyChat/issues/10). **Item**, **Pool**, **Widgets**, **Glow**, **Sim**, **Toast**, **Charts**, **IconBrowser**, **Role**, **Callout**, **WaypointArrow**, **Tooltip**, **ForeverDB**, **Verdict**, **Feed** and **TooltipBlock** are not consumed by this addon's own code: nothing PrettyChat authors `LibStub`s any of the sixteen (Glow and Sim arrived at v1.75.0, Toast at v1.79.0, Charts at v1.84.0, IconBrowser at v1.86.0, Role at v1.95.0, Callout at v1.96.0, WaypointArrow at v1.99.0, Tooltip at v1.105.0, ForeverDB at v1.114.0, Verdict at v1.119.0, Feed at v1.121.0 and TooltipBlock at v1.123.0, and adoption of none is required of any addon; this one has no frame to glow, nothing to simulate, no notice to raise, no chart to draw, no icon to choose, no group role to read, no call-out to show, no waypoint to point at, no item database to query, no gear to rate, no row feed to stream and no item tooltip to extend). The v1.124.0 re-vendor adopted nothing new: its one candidate, Tooltip minor 2's `ShowLines` / `HideFor` on the Categories list hover, was declined because it would make that hover's anchor and color tokens differ from every `O.AttachTooltip` hover on the same page ([`docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md`](./revendor/2026-12-01-v1.124.0/03_DECISIONS.md)). The surfaces that arrived inside adopted majors in that range (`Core.PixelSize`, the Options icon chooser row, the header mark badges, the DragHandle place spec) have no subject here: PrettyChat draws no pixel-snapped frame of its own, has no icon setting, no header button strip and no drag handle. Vendored LibKa0s files do resolve some of them internally (as of v1.75.0, `DebugLog.lua` and `SimPanel.lua` reach Widgets, `OptionsNav.lua`, `OptionsTabs.lua` and `OptionsWidgets.lua` reach Pool, and `OptionsIds.lua` and `OptionsIdList.lua` reach Item), which is the library's business, not this addon's. Every LibKa0s file is vendored, used or not, because the folder is copied whole and never file by file, except `media/icons/`, which is pruned to the `LibKa0s icons:` declaration under the root [CLAUDE.md](../CLAUDE.md)'s provenance line (`library-stack-§7`; here `chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high`: the debug console's `clear, close, copy`, the first-run skin picker's gear (`settings`) and its eye (`eye`, the console preview of [§ Skins](#skins)), and the marks the library draws itself, which kit revision 49's vendor gate requires of every addon (`chevron-down, chevron-up, close, confirm, info, move, reset, volume-high`)).

The debug console's log font is fixed monospace on purpose (JetBrains Mono, reaching `LibKa0s-DebugLog-1.0` as `Const.FONT_MONO`): aligned log output reads the same whatever face a player prefers elsewhere. The skin does not move it (decision D4 of the skinning rollout): the descriptor's `font` reaches the log and the line count, and every skin's chrome around them (title, buttons, toggle) takes the skin's own face. The **Font** and **Texture** overrides are the only media pickers here, on the Skin tab and in the skin picker, and the font override too leaves the log monospaced.

The shared test kit is vendored separately to `tests/_kit/` — **never** to `libs/`, which is the ship payload.

## Testing

Headless harness under `tests/` (stock Lua 5.1, no client): `lua tests/run.lua` + `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`. Suites register named `test(name, fn)` cases; `lua tests/run.lua --list` prints the generated case inventory ([test-cases.md](./test-cases.md), testing-§5) — the authoritative pass count, mirrored by the README `tests` badge. Manual in-game validation: [smoke-tests.md](./smoke-tests.md). Full verification guide and the commit gate: [testing.md](./testing.md).

## Working environment

- **Dual-path WSL.** `/home/tushar/GIT/PrettyChat/` and `/mnt/d/Profile/Users/Tushar/Documents/GIT/PrettyChat/` are the same repo via symlink.
- **`.gitattributes`** forces CRLF on disk for all text files — hence the `--strip-trailing-cr` in the inventory diff ([testing.md](./testing.md)).
- **`.gitignore`** covers OS/editor cruft and `.claude/`. `libs/` is tracked (vendored Ace3), as are `GlobalStrings/`, `tools/` (the chunk splitter, and the seed validator `tools/seeds/`, whose `.gitignore` keeps its download `.cache/` out), `media/`, all `.lua` source, `tests/`, `.luacheckrc` and `.pkgmeta`.
- **Case-insensitive `/mnt/d`.** `libs/` was renamed from `Libs/` on disk; with `core.ignorecase=true`, recording a case flip in git needs `git mv -f Libs libs` even though the working tree already reads lowercase.

