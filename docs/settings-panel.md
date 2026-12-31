# Settings panel

`settings/Panel.lua` builds the settings panel directly on Blizzard's modern `Settings.RegisterCanvasLayoutCategory` / `Settings.RegisterCanvasLayoutSubcategory` API and renders body content with AceGUI. PrettyChat appears under **Ka0s Pretty Chat**; the parent page hosts the logo, tagline, and slash-command list (read-only orientation) — drawn by the library's `H.BuildLandingPage` from a spec this addon declares, not by a body of its own, and **three** sub-pages hold the actionable controls: `General` and `Categories` from `settings/Panel.lua`, then `Profiles` from `settings/Profiles.lua`. A bare `/pc` and `/pc config` both open this parent page.

**What each page covers.** This summary lived in the README until documentation-§1 dropped the settings table from it; it is the page-granularity view, above the finer per-tab and per-string detail below.

| Page | Covers |
|------|--------|
| **General** | Three tabs. **Master controls**: the master **Enable PrettyChat** switch (turn it off and every message goes back to its original wording), a **General visibility** dropdown (*Always*, *Only in combat*, *Only out of combat*, *Never* — a second master switch, so you can have PrettyChat only while you are fighting), a **Debug console** toggle (shows or hides a small on-screen log window for troubleshooting), a **Minimap button** toggle (show or hide PrettyChat's button on the minimap), a **Test messages** button that previews every message into that console, and **Reset all settings**. **Window**: whether PrettyChat's windows (the debug console and its copy window) fade in when they open and out when they close, how long each fade takes, and **Tool window scale**, the size of the debug console, copy and skin picker windows. **Skin**: the look of PrettyChat's settings pages and debug console, from the Ka0s skins or EllesmereUI, with a font and texture of your own and the choice to leave the settings panel or the fonts as the game draws them. |
| **Categories** | Everything PrettyChat rewrites, one tab per kind of message — and inside each, a list of that kind's messages down the left, so you pick the line you want to change instead of scrolling past twenty of them. |
| **Profiles** | Ace3's standard profile controls: switch to another profile, create one, copy settings from one, reset or delete one, and choose whether a character, class, realm or faction gets its own. Every setting on the other two pages belongs to the active profile; the minimap button does not. |

**Every schema page draws a strip** (options-ui-§13); `Profiles` carries no schema rows and draws none, one of the two pages §13 exempts (the landing page is the other). The `Categories` page draws one — a primary strip of message categories — and inside each of those, an AceGUI **`TreeGroup`**: that category's format strings listed in the tree pane on the left, the editor for the selected one in the content pane on the right.

| Page | Primary tabs (strip order) | Secondary tabs | Rows |
|---|---|---|---|
| `General` | `Master controls` (4), `Window` (4), `Skin` (8) | — | 16 |
| `Categories` | Loot (35), Currency (9), Money (17), Reputation (29), Experience (41), Honor (13), Tradeskill (27), Discoveries (25) | one per format string: Loot 17, Currency 4, Money 8, Reputation 14, Experience 20, Honor 6, Tradeskill 13, Discoveries 12 | 196 |

Row counts are schema rows (`Schema.RowsByCategory`), i.e. one category `enabled` plus two per format string, and are pinned by the page/tab partition case in `tests/test_schema.lua`. Every tab's controls are the same shape, so the numbers are the only thing that differs between them. **Every row carries a `page` and a `group`** — the group IS the tab it is drawn under — which `tests/test_schema.lua` also pins; a page whose rows carry no group is reported by the library and rendered strip-less.

The primary strip is `H.TabStrip`'s. The string list beside the editor is AceGUI's `TreeGroup`, and choosing a list over a second strip is a recorded `options-ui-§13` deviation — see *Why a list, not a second strip* below. The primary strip replaced eight sub-pages — one per category — in the pass recorded in [scope.md](./scope.md#resolved-decisions); what survived of that decision, and what did not, is written out there.

The `General` page drew **no strip at all** until this pass: one group, one row, `H.RenderRows`. A one-group page draws a one-tab strip as of `OptionsWidgets` minor 13, and this page is why the rule matters — it was the page that read as broken beside `Categories` rather than as simpler.

This doc covers: the canvas-layout framework, the unified per-page header, the `General` page's `Master controls` tab, its `Window` tab, its `Skin` tab and the first-run skin picker, the `Categories` page's two strips, what each category tab covers, the `Profiles` page, the per-string editor, the Test messages button, and the color palette.

## Canvas-layout framework

The panel does not go through `AceConfigDialog:AddToBlizOptions` (the older path that auto-renders an AceConfig options table inside the addon's right pane). AceConfig draws exactly one thing here, the AceDBOptions table on the `Profiles` page, and it draws it into this addon's own canvas. It is plain Blizzard `Frame`s with a unified header and an AceGUI `ScrollFrame` body — and since the LibKa0s adoption, all of that is **`LibKa0s-Options-1.0`'s**, reached through `NS.Helpers` (`settings/OptionsSetup.lua`). Every category (parent + sub-pages) shares the same header design and right-edge gutter as every other Ka0s addon, not merely as every other page here.

Registration: `settings/Panel.lua` queues one builder **per page** — two of them, `General` and `Categories` — with `H.RegisterOptionsPage(key, name, builder)` at **file load**, and `settings/Profiles.lua`, the last file the TOC loads, queues the third, `Profiles`, so it closes the rail. `NS.Config.RegisterPanels` is the library's `CreateOptionsPanel`, called from `PrettyChat:OnEnable`; it resolves AceGUI, registers the parent canvas category, and drains the queue. Each builder creates its canvas with `H.CreatePanel(nil, category, opts)`, declares how the page draws itself with `H.SetRenderer(ctx, fn)`, and returns its `Settings.RegisterCanvasLayoutSubcategory` handle.

The category handle is the library's own business now — `PrettyChat.optionsCategory` / `optionsCategoryID` are gone, and `PrettyChat:OpenConfig()` is a one-line delegate to `H.OpenOptionsPanel()`, which owns the combat gate and the left-tree expansion ([`LIBKA0S-04`](https://github.com/tusharsaxena/PrettyChat/issues/9)). A host needing a live page context uses the `H.__panelFor(pageKey)` test seam.

`SetRenderer` owns **when** a page draws: its first `OnShow` — at registration time the body's frame width is zero, and AceGUI's `List` layout sizes children against the container's current width, so building too early produces a stack of misaligned widgets — and again after a refresh flagged it dirty while hidden. It also builds the Defaults button on **every** `OnShow` (outside the rendered guard) and owns the **combat lock** (options-ui-§2, LibKa0s v1.46.x): a page shown in combat — or open when combat starts — is **covered** (`ctx.__combatCover`, a dim with the centered gray *Settings are locked during combat.*), nothing renders, and the settings window is **not closed** (nothing of Blizzard's — `SettingsPanel`, `HideUIPanel`, `ToggleGameMenu` — is touched, anti-pattern #88). One gray `COMBAT_LOCKED_NOTICE` chat line is printed per combat, writes, Defaults and tab switches are refused, and `PLAYER_REGEN_ENABLED` takes the cover down and draws the page from current state. The library registers `PLAYER_REGEN_*` only while one of its pages is on screen. There is no host-side combat guard on any settings page, tab or control, and there must not be one beside the library's. The one host act the lock cannot see is a confirmation popup, which sits at `DIALOG` above the cover and can be accepted mid-pull. So both reset popups ask the library's own refusal, `O.RefuseInCombat` (Options minor 41, LibKa0s v1.130.0), on the press before `StaticPopup_Show` and again at the top of `OnAccept` (options-ui-§2, anti-pattern #132). The notice and the `Cfg` line stay the library's.

## Unified per-page header

The library's `CreatePanel` stamps every page with the same layout, and hosts **MUST NOT** hand-build a header (options-ui-§5):

| Element | How |
|---------|-----|
| Title FontString | `GameFontNormalHuge`, anchored TOPLEFT at `(PADDING_X, -HEADER_TOP)` |
| Atlas divider | `Options_HorizontalDivider`, full-width minus padding, tinted with `titleFS:GetTextColor()` so future theme retunes follow |
| Defaults button (optional) | AceGUI `Button`, anchored TOPRIGHT at `(-PADDING_X, -HEADER_TOP)`, width `DEFAULTS_W` |

The parent page renders its title plain (`"Ka0s Pretty Chat"`) via `opts.isMain = true`. Sub-pages prefix the title to read as a breadcrumb: `"Ka0s Pretty Chat ▸ Categories"`. The chevron is an inline-atlas escape (` |A:common-icon-forwardarrow:16:16|a `) so it renders as a real texture, not a font glyph — font-agnostic and locale-safe. If a future client retires the atlas, swap to `NPE_RightClick` or `chevron-collapse` (same escape syntax, just the atlas name changes). The Blizzard left-tree label always stays unprefixed (driven by `panel.name`) so the indented tree doesn't repeat the parent name.

All panel layout dimensions live in **`LibKa0s-Options-1.0`'s `LAYOUT` table**, not in this addon — options-ui-§8 forbids a host copy, because every Ka0s panel renders identically only if every panel reads one set of values, and a host copy is the copy that goes stale. Where `settings/Panel.lua` needs one for a widget it draws itself it reads it off the instance (`NS.Helpers.ROW_VSPACER` and `NS.Helpers.SECTION_HEADING_H` today; `BUTTON_PAIR_REL` is published too, and is applied for it by `InlineButtonPair`). The tab strip's own geometry (`CHROME_GAP`, `TAB_H`, `BANNER_H`) is published on the instance for a host that lays out a strip by hand; this addon lays out none — it hands `TabStrip` a tab list and the library places the buttons — so it reads none of the three. `core/Constants.lua` keeps only `STRING_VSPACER` (the gap above the editor's Reset button, which the library has no equivalent for). `SECTION_TOP_SPACER` / `SECTION_BOTTOM_SPACER` were the last pair to leave: they existed for the landing page's own body, and that body is `H.BuildLandingPage` now.

## Always-visible scrollbar

`NS.Helpers.PatchAlwaysShowScrollbar(scroll)` — the library's `OptionsScroll.lua`, applied automatically by `EnsureScroll` — rebinds the AceGUI ScrollFrame's `FixScroll` so:

- The scrollbar (and its 20 px right-side gutter) is shown on every page, regardless of overflow. Short pages (General) and long tabs (Experience, 20 strings) line up at the same right edge.
- When content fits, the thumb parks at the top, the scrollbar grays out, and mousewheel input is inert. When content overflows, the upstream FixScroll logic runs unchanged.
- On widget release, the original FixScroll / MoveScroll / OnRelease are restored so the AceGUI pool returns clean for any subsequent acquirer.

## The `General` sub-page and its `Master controls` tab

`General` is a *virtual category* — no entry in `NS.Defaults`, no per-string rows. It is built by `buildGeneralBody(ctx)`, which hands the page to `H.RenderTabbedSchema` and draws nothing of its own. Its first tab is `Master controls`, and **every control on it is composed, not hand-written**: `H.MasterControls` (`OptionsComposeMaster`) owns the row set, its order and its wording, and `settings/Schema.lua` splices the result in at the head of the schema with the stored paths and defaults this addon already shipped.

**PrettyChat is frameless.** `grep -rn SetMovable core/ modules/ settings/` returns nothing but the two comments that say so (`modules/Override.lua`, `settings/Schema.lua`) — the addon calls it nowhere and draws no positionable frame of any kind; its two `CreateFrame` calls are the eventless-by-default `PrettyChatCombatWatcher`, which has no size, no anchor and never becomes a display frame, and the settings page's fit watcher (below), an invisible child of the panel body with no regions — so the composer omits **exactly** master scale, master alpha and lock frame, and the closing button is `Reset all settings` alone with no `Reset position` beside it. Nothing else is omitted.

| Control | Stored path | Wire-up |
|---------|-------------|---------|
| **Enable PrettyChat** (left) | `General.enabled` | Master switch. Off means the addon **stands down**, not merely that it stops drawing (`slash-commands-§7`): every Blizzard original is restored regardless of per-category settings, and the combat watcher is unregistered rather than gated. The row's own `set` writes the stored path and then drives the latch (`NS.Lifecycle`), so the checkbox, `/pc enable` / `/pc disable` and `/pc set General.enabled false` are one act. |
| **General visibility** (right) | `General.visibility` | The four canonical modes, `Always` / `Only in combat` / `Only out of combat` / `Never`. This addon's *display* is the chat text it rewrites, so the mode rides the same gate as Enable inside `ApplyStrings`: `Never` restores every original, and the two combat modes restore or re-apply at the combat boundary. Honored by `PrettyChat:IsVisible` and `PrettyChat:SyncCombatWatch` in `modules/Override.lua`; stored only when it differs from `always`. Its tooltip is the library's, with this addon's note after it (`MASTER_SPEC.notes.visibility`): "This addon has no display: here it sets when messages are rewritten." |
| **Debug console** (left; the frameless packing of LibKa0s v1.77.0 puts *Minimap button* beside it, since there is no *Lock frame*) | `state.debugConsole` (session only) | Shows/hides the debug console **window** only (`NS.DebugLog:Show()` / `:Hide()`) — the same effect as bare `/pc debug`. It does **not** touch the debug logging flag; logging on/off stays owned by the window's header toggle and `/pc debug on\|off`. `Schema.Set` skips its `ApplyStrings` re-apply for this row because it is `sessionOnly`. The window's OnShow/OnHide fire `Schema.NotifyPanelChange("General")` so the checkbox tracks visibility however it changes (this box, `/pc debug`, the close button, Esc). |
| **Minimap button** (beside Debug console) | `global.minimap.shown` (**global** store, stored as LibDBIcon's `db.global.minimap.hide`; WS-06) | The launcher's visibility (`launcher-§3`). **The row says SHOWN and the stored key says HIDDEN**, so its `get`/`set` invert in `settings/Schema.lua`'s `MASTER_WIRING`: the stored table is LibDBIcon's OWN `minimap` table, the one it writes `hide` into from its own right-click menu and `minimapPos` into when the player drags the button, and a second `show` key beside it would be one state kept in two records. The `set` writes the LEAF and then calls `NS.Launcher:SetShown`, so the button follows the checkbox immediately rather than at the next reload. **GLOBAL rather than profile**, deliberately: a profile switch must not move a player's buttons. **And the choice survives every reset the addon ships** (`launcher-§3`) — *Reset all settings* below, and a page **Defaults** button — because it is a per-installation display preference like the angle the button was dragged to, not because of where it happens to be stored. Tick it off, reset everything, and the button stays off. **Clicking the button** (`launcher-§2`, Launcher minor 4): left-click opens this panel, in either state; right-click opens a context menu titled **Ka0s Pretty Chat** with one checkbox, **Enabled**, which calls the same handler as `/pc enable` / `/pc disable` (so it writes this page's **Enable PrettyChat** row), then the library's **Open settings** row and an **Open skin selector** entry, which runs what `/pc skin` runs and is grayed while the addon is disabled. No Locked, Test mode or Show window entry: the addon is frameless and has none of those states. **Hovering the button** shows the library's status tooltip (`launcher-§1`, Launcher minor 3), enabled or disabled: `Ka0s Pretty Chat  v<version>`, `Enabled: Yes|No`, `Left-click: Open settings`, `Right-click: Options menu`. No Locked or Test mode line: the addon has neither state. |
| **Test messages** button | — | Runs `PrettyChat:Test(nil, sink)` with the debug console's writer, and opens the console. The report covers every message, switched on or not, and its tooltip says so. See [The Test preview](#the-test-preview). |
| **Reset all settings** button | — | The composer's own closing button, drawn by `Schema.masterAfterGroup`. Calls `PrettyChat:ConfirmResetAll()`, which raises the `PRETTYCHAT_RESET_ALL` StaticPopup; on confirm, `PrettyChat:ResetAll()` resets the active profile (options-ui-§12). |

`Test` sits **between** the composed rows and the canonical closing button as the composer's `leadButton`, which is the home `options-ui-§15` names for a one-shot act. It was a deviation until 2026-12-08; the row is retired in [ARCHITECTURE.md](./ARCHITECTURE.md#documented-deviations) (`PC-110`).

**What moved here, and what was deleted to make room.** `Enable PrettyChat` was a hand-written row in `settings/Schema.lua`; it is composed now, at the same stored path. The `Debug console` checkbox was a bespoke `H.SessionCheckbox` drawn through `buildGeneralBody`'s `pairWith` seam and wired to `NS.DebugLog:ConsoleCheckbox()`; that declaration is **deleted**, and the console toggle is an ordinary schema row with exactly one declaration. `Reset all to defaults` was a hand-written half of an `H.InlineButtonPair`; it is the composer's `Reset all settings` now. Four locale keys left `locales/enUS.lua` with them.

The General sub-page's header `Defaults` button (`options-ui-§5`) sits behind the **same implementation** as the in-body `Reset all settings` and `/pc resetall` (`options-ui-§12`): its `defaultsOnClick` is `PrettyChat:ConfirmResetAll()`, so it raises the `PRETTYCHAT_RESET_ALL` popup, and Accept runs `PrettyChat:ResetAll()`, the profile reset. Its tooltip is the library's `O.ResetAllTooltip()` (Options, OptionsCompose minor 11; options-ui-§12, U-04): the very text *Reset all settings* carries, "Reset the current profile to its defaults — the same thing Profiles -> Reset Profile does. Your other profiles are not affected.", with no tail, because PrettyChat ships no key bindings. The host writes no wording of its own around it, so two controls for one act cannot describe it two ways; it replaced the host's own "Reset every setting to its default." in item 020. The page's **title and sidebar name** go through `L["General"]`, like Categories and Profiles, while the page **key** handed to `RegisterOptionsPage` stays the literal `"General"` (options-ui-§5). It is never a General-only reset of the page's own rows, which would be a Defaults button doing less than the reset beside it. The minimap-button choice survives it because `db.global.minimap.hide` lives in the global store, which a profile reset does not reach (`launcher-§3`).

## The `Categories` sub-page and its two strips

`buildCategoriesBody(ctx)` draws the whole page:

1. **The primary strip** — `H.TabStrip(ctx, { tabs, value, onSelect })`, one tab per message category, in `CATEGORY_ORDER` minus the virtual `General`. The tab order is *derived* from that array rather than restated, so the strip, `/pc list` and `/pc test` cannot disagree about what comes first. Loot leads because it is what a player opens the page to change; Misc trails because it is the drawer. It is the one tab whose label is not its key: it reads **Discoveries** (`Schema.CategoryLabel`; settings review 2026-12-30, D-4), because `options-ui-§31` rules out a catch-all tab name. The saved path and the word `/pc` takes stay `Misc`.

   **A category whose Enable is off has a grayed tab** (PC-21, issue #21), so all eight states read at a glance. Each tab spec carries `muted = not IsCategoryEnabled(name)`, LibKa0s `OptionsTabs` minor 19's flag (v1.132.0): the library dims the label after measuring it, so the strip's widths and wrap (options-ui-§13) never move, and a selected muted tab keeps the selected font, dimmed, rather than reading as unselected. The label is never a color escape. The muted set is kept on the ctx as `__pcMuted` (the off categories in strip order), and a `<Cat>.enabled` write (the tab's own Enable row, `/pc set`, a category or page reset, a profile event) reaches `NS.Config.RefreshCategoriesPage` through `Schema.NotifyPanelChange`, which redraws the page exactly as it does for the gate notice below. The tab and the string on screen are ctx state (`activeTab`, `activeSubTab`), so the redraw lands on the same ones. A string or format write moves no tab and redraws nothing.
2. **The gate notice**, one line above the controls, drawn **only while a master gate is closed** and in the warning color (`pc.warn`, which follows the library's `sem.warn`, orange on Ka0s Default; PC-20, issue #20). Every switch and every format box on every tab is inert while a gate is closed, and both gates live on the other page, so a player who enables a category and sees nothing change in chat gets the reason exactly when it applies. The line names the closed gate by its on-screen label and says where it is (item 020, PRC-L05):

   | Gate | Line |
   |---|---|
   | Enable PrettyChat off | *"Messages are not rewritten while Enable PrettyChat is off (General > Master controls)."* |
   | General visibility *Never* | *"Messages are not rewritten while General visibility is Never (General > Master controls)."* |
   | General visibility *Only in combat* | *"Messages are rewritten only in combat, because General visibility is Only in combat (General > Master controls)."* |
   | General visibility *Only out of combat* | *"Messages are rewritten only out of combat, because General visibility is Only out of combat (General > Master controls)."* |

   Enable off wins: with both gates closed the page draws the first line alone. With Enable on and visibility *Always*, no line is drawn. The two combat modes say when rewriting **is** active rather than claiming it is off. The notice reflects the **setting**, never the live combat state, so a combat edge redraws nothing.

   **How it follows a change.** The page renders once and its refreshers redraw no label, so the notice is decided at render time (`gateState()`, which reads `IsAddonEnabled` and `GetVisibility`, the stored path rather than the latch: a `perf` hold is not the player's choice) and kept on the ctx as `__pcGate`. Every addon-wide notify (`Schema.NotifyPanelChange("General")` or `(nil)`: a master write, a batched reset, every profile event's `Reapply`) asks `NS.Config.RefreshCategoriesPage`, which compares the drawn notice (and the muted tabs, PC-21) with the settings and, only when they differ, calls `H.RefreshPanel(ctx, true)`: the library marks a hidden page dirty and `SetRenderer`'s `OnShow` redraws it on its next show, and redraws an open one now. A one-category notify asks it too, after that category's in-place refresher. A notify that moved neither gate nor a category's Enable (the console toggle, a skin row, a format edit) rebuilds nothing. `fitTree` measures the height above the tree, so the tree takes up the line's room when it goes. One row gap (`ROW_VSPACER`, 8) stands it off the controls under it: `TextRow`'s own `gapBelow` (LibKa0s v1.129.0, LibKa0s#127), held by `tests/test_panel_categories.lua`'s flush-note case.

   Until PC-20 this was a static gray footnote drawn on every tab whatever the gates said; item 020 left the conditional form out because it is behavior rather than layout (PRC-L06, XC-34).
3. **The active tab's body**, `buildCategoryBody(ctx, scroll, category, catData)`:
   1. **The Enable line**: one `Flow` `SimpleGroup` holding the **Enable `<Category>`** checkbox at `ENABLE_W` (0.5) and the **Test this category** button at the library's `BUTTON_PAIR_REL` (0.492) in the right half (PC-22, issue #22). The button runs `PrettyChat:TestToConsole({ kind = "category", value = <Category> })`, the call `/pc test category <name>` makes, so one category's report needs no trip to General (General's **Test messages** stays as it is). Its tooltip: "Write a sample of every `<Category>` message to the debug console. `/pc test category <Category>` writes the same report there. With Enable `<Category>` off, the report marks its messages as inactive." The report keeps that promise: a category whose Enable is off gets the line *(Enable `<Category>` is off — these formats aren't being applied to live chat)*, naming the switch as the page does, under its header, and its strings still render. The button is disabled only while the addon is stood down (`IsStoodDown`, re-read by the tab's refresher), never while the category is off, because the report is still useful then. The row and button are acquired from AceGUI past the owner proxy, so the page hands the row to `NS.SkinPaintAceTree`, as it does the tree. The checkbox is bound to the `<Cat>.enabled` schema row. It stays **above** the two columns, because it governs every string in the category rather than the one on screen. Its tooltip: "Rewrite `<Category>` messages. While it is off, every `<Category>` message uses Blizzard's original wording, whatever the switches below say. Default: on. Needs Enable PrettyChat (General > Master controls)." The tail names the parent row and, because it is on another page, where it lives (`options-ui-§21`, *Dependent rows*; settings rework 2026-12-09, P4). The checkbox is grayed while *Enable PrettyChat* is off (the row's `disabledIf`; settings review 2026-12-30, D-3), as the editor under it is; `/pc set <Category>.enabled` still writes it. The page's one verb is **rewrite** (item 020, PRC-L07): the category, the per-string switch, New and Preview all say it, where they used to say *overrides*, *rewritten* and *replacement* for one thing.
   2. A 2× row spacer.
   3. **The `TreeGroup`** — full width, `SetTreeWidth(TREE_W, false)` (200px, past AceGUI's 175 default, which clips *Item Looted Multiple (Other)*), and a height it has to be **told**, because a `TreeGroup` inside a scroll has no natural one.

      **The height is fitted to the page, not constant.** `treeHeight(#strings)` (`#strings × 18 + 20`, clamped to `[260, 380]`) is only the render-time **guess**: the settings canvas has no height until it has laid itself out, and the first page a reader opens is rendered before that happens — the library documents the same thing for *width* at its own `replaceOnResize`, and PanelMaster's page band was this bug. `fitTree(ctx)` then takes **`TREE_FILL`** (90%) of what is left under the controls above it and applies that, from the `OnSizeChanged` of an addon-owned **fit watcher** (`ctx.__pcFitWatch`): one invisible frame, a child of `ctx.body`, anchored over the scroll with `SetAllPoints(scroll.frame)`, so it takes the scroll's size whatever moves it. It used to be a `HookScript` on `ctx.scroll.frame` itself, which is an AceGUI `ScrollFrame` from the shared pool; a `HookScript` can never be undone, so on release the fit would have ridden along into whoever acquired that frame next (options-ui-§19, anti-pattern #93; PCS-11).

      **`SetAutoAdjustHeight(false)` first, or none of this survives.** AceGUI's `TreeGroup` ends every layout pass with `if self.noAutoHeight then return end; self:SetHeight((height or 0) + 20)` — it sizes itself to its *content*, which here is the editor at about 240px. Any height the page sets is overwritten on the next layout, whenever it was set, which is why the box kept coming back at ~260 while the fit below was computing 400-odd correctly. The flag is AceGUI's own way of saying the host owns this container's height.

      **The watcher alone does not do it either, and that is the part that took two passes.** `ctx.scroll.frame` is anchored `TOPLEFT`/`BOTTOMRIGHT` to `ctx.body`, so it takes its height when the page's chrome is anchored — *earlier in the same render* than the tree that creates the watcher. The one `OnSizeChanged` that mattered has already fired by the time the watcher exists, and on a panel nobody resizes no other ever arrives. The render-time call cannot cover it either: AceGUI has not laid the tree out yet, so its frame has no position to measure from. So the render also schedules **one** fit with `C_Timer.After(0, …)` — the client's own way of saying *after this frame's layout* — and that is the pass that actually sizes the box. The watcher stays for real resizes.

      Three things the fit has to get right, each of which has bitten something in this collection: it runs on the addon's **own** frame, never on the pooled `ScrollFrame`, because AceGUI drives that frame's scrollbar from its `OnSizeChanged` (a `SetScript` would replace it) and a `HookScript` there can never be undone; it reads the current tree off **`ctx.__pcTree`** rather than closing over one, because the watcher is created once per panel and the ctx outlives every render while the widget does not; and it fits only on a **change** in the wanted height, because `SetHeight` relayouts and the relayout fires the same watcher. The space above the tree is **measured** (`scrollTop − treeTop`) rather than assumed — the footnote wraps at some widths and not others. 90% rather than 100%: a box flush to the scroll's bottom edge reads as clipped rather than as sized.
   4. **The tree** — `SetTree`, one row per format string in `catData.strings`, in the curated order `NS.SortedStringNames` decides (each defaults entry's data-only `order`, then the global name; kind first, then Self before Other, then single before Multiple, odd ones last), each `{ value = GLOBALNAME, text = friendly label }`. The `value` is what `OnGroupSelected` reports back and what `ctx.activeSubTab` stores. It is the order `/pc list` and `/pc test` print, because there is one order (PRETTYCHAT-R-09); it used to be the bare global name, which the list showed by label, so it read as no order at all.

      **Hovering an entry** shows one tooltip (GameTooltip): the label as the title, the `GLOBALNAME` in gray, and Blizzard's original **rendered** with sample values (`NS.RenderSample(NS.OriginalFormat(...))`), so the hover shows the chat line as the game prints it; `(original not available)` stands in when the client defines no such global. AceGUI's own hover, which only repeated the label, is switched off (`EnableButtonTooltips(false)`), or two tooltips would draw.
   5. **One** per-string editor, added as the `TreeGroup`'s children so it lands in the content pane: the selected string's, and only that one.

### What each category tab covers

One tab per message category, in `CATEGORY_ORDER`. This is the player-facing sentence for each —
the counts beside them are in the page table at the top of this file, and the strings themselves
are `settings/Schema.lua`'s. It lived in the README until `M5-03`; `documentation-§1` now keeps no
settings table in the README at all, so both granularities live here — the page summary at the top
of this file, the per-tab breakdown below.

Since item 020 (PRC-L09) the sentence is also **the tab's tooltip** (`tabs[i].tooltip`, which
`H.TabStrip` draws under the tab's label as its title), so a player reads it on hover rather than
here, cross-tab pointers included. The tab **labels** are the category keys, all but *Discoveries* (key `Misc`), because they are the
schema path segments `/pc set`, `/pc list` and `/pc test category` take (the `localization-§1` row in
[ARCHITECTURE.md](./ARCHITECTURE.md#documented-deviations)); the Tradeskill tooltip is how the client's
own word, *Professions*, reaches the player without renaming a CLI-visible tab.

| Tab | Covers (the tab's tooltip) |
|-----|--------|
| **Loot** | Item pickups, your own and group loot, bonus rolls, refunds. Crafted items are under Tradeskill. |
| **Currency** | Currency gained and lost. Currency refunds are under Loot. |
| **Money** | Gold looted, split, refunded or rewarded. |
| **Reputation** | Faction standing going up and down. |
| **Experience** | XP from kills and quests, by rest state, solo, group or raid. Quest-reward and exploration XP lines are under Discoveries. |
| **Honor** | Honor you earn. |
| **Tradeskill** | Professions: crafting (yours and others'), opening locks, skill-ups, and recipes learned or discovered. |
| **Discoveries** | Quest-reward XP, zones explored, spells and abilities learned, and collection adds (mounts, pets, toys, heirlooms, appearances, campsites). In commands this category is called Misc. |

### Why a list, not a second strip

A category tab used to be a vertical stack of up to twenty three-row editors — Experience is twenty, Loot seventeen — so finding one string meant scrolling past every string sorted before it, and the page was a wall of identical boxes. Choosing the string instead of scrolling to it is the fix, and it was a **secondary strip** (`H.SubTabStrip`, `options-ui-§13`) first.

**A strip is packed horizontally, and twenty tabs wrap.** Names like *XP Gain (Exhausted, Group)* came out as **five rows of buttons** above the editor they select: chrome taller than its content, and a paragraph of buttons to scan for one name. The same twenty read down a column at a glance, which is what every settings window with a long subject list does. It is a recorded deviation — `options-ui-§13` in [ARCHITECTURE.md](./ARCHITECTURE.md#documented-deviations) — and what §13 is protecting survives it: the division is ordinary content **inside the scroll** rather than a second pinned band (a division that is not page-wide must not push the whole page down twice), there is no third level, and the selection is session-only.

The entry that selects a string *is* its name, which is why the `Heading` each block used to open with is gone (a heading repeating what you clicked to get here is the second name for one thing that `options-ui-§7` warns about).

**The list is AceGUI's `TreeGroup` and not a hand-built column**, and that distinction is the difference between a selector and a column of colored text. The first attempt drew one `InteractiveLabel` per string and marked the selection with the text color alone: no bordered pane, no bar behind the selected row, no row spacing. `TreeGroup` is the container every AceConfig options window with a left nav is made of, so all of that — the border round both panes, the highlight bar, the spacing, and the tree pane's own scrollbar once the list outgrows the height — is the widget's, and this addon draws none of it.

**Select first, wire second.** `SelectByValue` **fires `OnGroupSelected`** (AceGUI's `Select` does), so a callback wired before the initial selection would re-enter the page render from inside its own build. The handler also guards on the value already being the active one, which covers the click path: the handler re-renders, the re-render selects, and the selection fires again.

**The selection is the host's state.** The library reads `spec.value`, calls `spec.onSelect`, and never looks at either again. `settings/Panel.lua` keeps it as `ctx.activeSubTab`, a **table keyed by the primary tab's category** — so leaving Loot for Experience and coming back returns you to the string you were on, and each category heals its own stale pointer to its first string. Session-only, never persisted: which string you last looked at is not a setting.

**Why not `H.RenderTabbedSchema` here.** That helper partitions a page's *schema rows* by `group` and hands each partition to the flow engine. A category tab is one schema row (the Enable) followed by a bespoke tree-plus-editor pane (a 200px `TreeGroup` list beside the editor) the flow engine cannot express — the `options-ui-§6` deviation in [ARCHITECTURE.md](./ARCHITECTURE.md#documented-deviations). So the page takes its **primary strip** from the library and keeps generating its bodies per category, exactly as it did when each was a page. Every row on the page still *declares* its `page` and `group` (`settings/Schema.lua`), so the partition is readable and assertable even though the flow engine never sees it — and the day the editor can be expressed by the flow engine, the switch is a one-line change. The `General` page does go through `RenderTabbedSchema`. The tab click re-renders through the same `ClearScroll`-then-draw path `RenderTabbedSchema`'s own `onSelect` takes, and carries no combat guard for the same reason it does not: redrawing widgets inside an already-open panel was never a protected action.

**Refresher hygiene.** `Schema.refreshers` is keyed by *category*, not by page, so an entry left behind by the tab the player just left is a closure over released AceGUI widgets that the next master-toggle fan-out would still reach. `buildCategoriesBody` drops every category's entry before it draws, and the body it draws re-registers the one now on screen.

**The Defaults button** in the header is **page-wide** (`options-ui-§13`: a page's Defaults MUST NOT narrow to the visible tab). Clicking it asks first: `PrettyChat:ConfirmResetCategories()` raises the `PRETTYCHAT_RESET_CATEGORIES` StaticPopup ("Restore every category tab to its defaults? Each category's Enable switch, and every message's Rewrite this message tick and format, go back to how they shipped. Your edits in every category are discarded.", Yes/No, Escape dismisses), and nothing changes until Accept runs `PrettyChat:ResetCategoriesPage()`, which hands `Schema.ResetRows` the rows of every message category (`CATEGORY_ORDER` minus the virtual `General`) as one batch: one `ApplyStrings` pass and one `[Set] reset Categories: N rows` line. The canvas's `OnDefault` forwards to the same `defaultsOnClick`, so the Settings window's footer control reaches the same body, but **without** the popup: Blizzard's own Defaults dialog has already asked, and a second confirmation would make the player answer twice. The handler tells the two paths apart by argument count: the library calls the header button's handler as `onClick(widget, event, ...)` and the footer forwarder as `defaultsOnClick()` with no arguments. The library refuses both in combat, and the popup's press and `OnAccept` refuse again through `O.RefuseInCombat`, so a popup left open into a pull resets nothing. Its tooltip lists what it resets (`options-ui-§13`; settings rework 2026-12-09, P3): "Restore every Categories setting on this profile to its default: each category's Enable switch, and every message's Rewrite this message tick and format." Per-row reset is preserved via the per-string `Reset message` button (see below), and the master `Reset all settings` on General has the popup.

## The `Window` tab

The General page's second tab (LibKa0s#98, FF-2 of Ka0sAddonsCommonTasks
`docs/2026-12-15-FADE_AND_FOLDED_MARKER/`). Its four rows are the library's `O.FadeRows`
(OptionsWindowTab minor 2, with `toolScale`, LibKa0s#167 and #179), taken in `settings/SchemaWindow.lua` and stored at `db.profile.window`
([schema.md](schema.md#row-kinds)); the words, the range and the order are the library's, and only the
stored path and the get/set pair are this addon's. It is drawn by `H.RenderTabbedSchema` like
Master controls, from the rows' group, `Window`, and sits between Master controls and Skin because the
rows are declared there (standard v2.133.0 puts it after the schema-drawn General tabs and before Skin).

| Control | Stored path | Wire-up |
|---------|-------------|---------|
| **Fade windows and displays** | `window.fade` (default on) | Whether this addon's windows fade in when they open and out when they close. Off, they show and hide at once. |
| **Fade-in duration (s)** | `window.fadeIn` (default 0.2) | A slider, 0 to 1 s in 0.05 steps; 0 shows at once. Grayed while the fade is off. |
| **Fade-out duration (s)** | `window.fadeOut` (default 0.2) | The same range; 0 hides at once. Grayed while the fade is off. |
| **Tool window scale** | `window.toolScale` (default 1) | A slider, 0.5 to 2 in 0.05 steps: the size of the debug console, copy and skin picker windows. A change resizes the open ones at once, each around its own center. Never grayed. The tooltip is the library's, composed from the windows `settings/SchemaWindow.lua`'s `TOOL_SCALE` names: "Scales this addon's debug console, copy and skin picker windows." |

The library reads them through `W.RegisterFade("PrettyChat", ...)`, which `core/PrettyChat.lua`'s
`OnInitialize` points at `db.profile.window` right after AceDB exists. It is read at every show and
hide, so a write, a profile switch or a reset takes effect on the next open or close with nothing else
to tell. **PrettyChat builds no window of its own** (it is frameless, above), so what follows the
setting is the library's windows it shows: the debug console and the console's copy window, which
fade both ways. The first-run skin picker fades in only (OptionsSkinPicker minor 14). Escape still closes
a window at once. The rows carry `noReapply`, so a write here re-applies no chat string; the panel
refresh is what grays and un-grays the sliders.

## The `Skin` tab and the first-run skin picker

The General page's third tab is the library's own (`O.AppearanceTab`, skinning-§3), handed to
`H.RenderTabbedSchema` through `opts.tabs` in `settings/Panel.lua`'s `GENERAL_OPTS`. Its key,
`Appearance`, is the group of the eight `skipRender` `skin.*` rows ([schema.md](schema.md#row-kinds)),
so the host tab replaces that group's tab. This page has no Keybindings tab (PrettyChat binds no key),
so the Skin tab is last. `get` and `set` are `core/SkinSetup.lua`'s read and write seams, so a pick
lands through `NS.Schema.Set` like every other setting, and the tab calls `Skin:SetChoice` first, so
the live repaint is the library's. It draws **Skin source** (the Ka0s skins or EllesmereUI), the
nine skins under **Look**, **Font** and **Texture** (*Skin's default* in a new profile) with their
**Reset font** and **Reset texture** buttons, **Font outline** (*HUD text only* in a new profile since LibKa0s
v1.83.0, or *All text* or *Off*: LibKa0s v1.82.0, stored as `skin.outline`), the Scope
(**Ignore settings panel**, on in a new profile, and **Ignore fonts**, off), **Copy to every Ka0s
addon…** under its own **Other Ka0s addons** heading, and the library's note. Picking a skin that
draws a different look resets the font and texture overrides (LibKa0s v1.82.0). **Font** and **Texture** are
the library's `Ka0sMedia_*` pickers (LibKa0s v1.83.0, options-ui-§23): each entry draws in its face or
beside its bar, the leading row too, and the descriptor's `getLSM` feeds them. LibSharedMedia is not
vendored here, so with no other addon loading it they list the leading row alone; when another addon
brings it, the Ka0s faces are registered at file load or, if that addon loaded later, at `OnEnable`. They and the
skin picker's copies of them are this addon's only media pickers, and `Ka0sMedia_*` is the only picker the collection uses (LibKa0s v1.84.0): nothing here vendors AceGUI-3.0-SharedMediaWidgets. PrettyChat has no bars, so a texture override has nothing of this
addon's to draw on. On the library-absent path the stub's entry draws nothing.

**What follows the skin.** Every library surface this addon shows follows the owner with no host
code: the debug console and its copy window always (they are windows, so **Ignore settings panel**
never reaches them, while **Ignore fonts** gives every label they draw its own face back, LibKa0s
v1.81.0), and, while **Ignore settings panel** is off, the settings chrome, tab strips, composed rows,
landing page and combat cover. The rest is the host's:

- **The Categories page's AceGUI widgets.** `settings/Panel.lua` acquires the `TreeGroup` and the
  editor's check box, labels, edit boxes and button from AceGUI itself, past the Options instance's
  owner proxy, so `NS.SkinPaintAceTree(tree)` paints the whole tree after the editor is built (both
  panes, the row buttons, the selection and the tree's scroll bar, then each editor widget). Every
  widget goes back to AceGUI's pool stock when the page's next render releases it, and a skin switch
  re-renders the page, which paints the fresh ones. Under Ka0s Default the TreeGroup keeps its
  colors and takes the library's flat edge in place of AceGUI's tooltip-style one (decision X11).
- **The Profiles page** gets `NS.SkinPaintAceTree(container)` after every `AceConfigDialog:Open`
  ([profiles.md](profiles.md#the-profiles-page)).
- **The gray notes** (the GLOBALNAME caption and the landing alias row) read
  `NS.PanelEscape("pc.note")`, the Categories gate notice reads `NS.PanelEscape("pc.warn")` (PC-20), and the list entry's tooltip reads `pc.tipNote` for its gray lines and
  `gtip.value` for its title, and passes `gtip.line` as the body line's color, so what the rendered
  sample leaves uncolored follows the skin too. Under Ka0s Default these are today's `#aaaaaa`, white
  and the client's gold; every other skin draws its own. The notes are text on the settings pages, so while **Ignore settings
  panel** is on they keep the token's Ka0s Default copy (`#aaaaaa`) with the rest of the page, gated
  on the public `Skin:GetIgnore(owner)` as the library's own settings-page paints are. The tooltip
  lines are Blizzard's GameTooltip, outside the Scope, so they follow the skin whatever it says. The
  tooltip frame stays Blizzard's, and the rendered sample keeps the player's own colors.

Nothing here paints with the Scope's **Ignore settings panel** on: every `PaintAceTree` call is a
no-op for an owner that ignores its panel.

**The first-run skin picker** (owner ruling O3; LibKa0s `OptionsSkinPicker`). The library titles it
*Choose a skin* and puts this addon's label, *Ka0s Pretty Chat* (`Skin:OwnerLabel`), on its own line
above the dropdown (`frame.ownerLabel`, LibKa0s v1.81.0). While the active
profile's `skin.pickerSeen` is false, `NS.MaybeShowSkinPicker` shows the library's picker a few
seconds after login and at once after every profile event, unless the addon stands down or the player
is in combat (after a login in combat it waits for the end of the fight). PrettyChat has no
window or test mode, so the picker's **eye** previews on the debug console (`spec.preview`, mode
`"console"`, LibKa0s OptionsSkinPicker minor 11): opened with the console hidden, the picker opens it
filled with `/pc test`'s sample lines, the Test messages button's act; the eye hides and shows it again, lit
while it is up; and every close puts it back as it was, so a console the picker or the eye opened is
hidden again and one the player had open stays, its lines untouched. The **gear** opens this page on
the Skin tab (`page = "General"`, `tab = "Appearance"`). Under the dropdown it draws the Skin tab's rows (LibKa0s v1.83.0): **Font** and
**Texture** with their reset icons, **Font outline** and the Scope's two boxes, saved through the same
`NS.WriteSkinChoice`. A pick or a row change previews on whatever is open, the debug console and, with
the panel skinned, these pages; **Apply** and the gear save it, and the close control and Escape put
the stored choice back. Any of those closes marks the profile as having seen the picker (the spec's
`onClose`, the one write of `skin.pickerSeen`). A close this addon makes itself, on a stand-down or
a profile event, writes nothing, so the picker comes back. `/pc skin` opens the same picker on demand, whatever
`skin.pickerSeen` says.

## The `Profiles` sub-page

`settings/Profiles.lua`. AceDBOptions' own options table (`AceDBOptions:GetOptionsTable(NS.db)`), registered with AceConfig as `PrettyChat-Profiles` and drawn by `AceConfigDialog:Open` into an AceGUI `SimpleGroup` inside the page's canvas, under the shared header and breadcrumb. The canvas is `H.CreatePanel(nil, L["Profiles"], { pageKey = "Profiles", defaultsButton = false })`: no **Defaults** button, because "restore defaults" here would mean deleting profiles (`options-ui-§3`). The global reset's veto (`Schema.VetoedFromResetAll`, the Options descriptor's `skipRestoreAll`) names the page a second time.

The draw is the page's `H.SetRenderer` body, so the combat cover applies here as on every other page. It opens the dialog once per **profile event**, counted: a switch, copy or reset reaches `NS.Config.RefreshProfilesPage` from `core/PrettyChat.lua`'s shared adopt path, and `H.RefreshPanel(ctx, true)` redraws the page a frame later if it is on screen (never inside the event, which a change made with the page's own control fires from inside AceConfigDialog's `ActivateControl`) and on its next show if not. The library's structural fan-out does not redraw it, which would tear AceConfigDialog's tree down under an open dropdown. With any of AceDBOptions, AceConfig, AceConfigDialog or AceGUI missing, the builder returns nil and the page is absent. Detail: [profiles.md](./profiles.md).

## Per-string block

The selected format string renders in the **right-hand column** — the `TreeGroup`'s content pane, whatever width the page leaves beside the `TREE_W` (200px) tree. Its **`Heading` is gone** — the list entry that selects the string is its name now:

```
[Rewrite this message]  GLOBALNAME (gray)
Original  [disabled EditBox]
New       [editable EditBox  Save]
Preview   [disabled EditBox]
[Reset message]
```

| Row | Contents |
|-----|----------|
| 1 | `[Rewrite this message]` checkbox at `TICK_W` (50% of the pane) beside the `GLOBALNAME` caption at `CAPTION_W` (50%) — the global is long, and it is what `/pc set` and `/pc test formatstring` take. It was a bare *Enable* at 30/70 until item 020 (PRC-L08): directly under the full-width *Enable `<Category>`*, two "Enable" checkboxes were told apart only by position |
| 2 | Original format `EditBox`, full width (disabled, `:SetLabel("Original")`), seeded from `NS.OriginalFormat(PrettyChat, globalName)` — the `OnEnable` snapshot of this client's `_G`, the same source `/pc test` prints (PC-R-04) |
| 3 | New format `EditBox`, full width (editable, labeled *New*): a **save box**, stored on Enter or its **Save** button (below) |
| 4 | Preview `EditBox`, full width (disabled, `:SetLabel("Preview")`, `NS.RenderSample` output) |
| 5 | `[Reset message]` button at `RESET_W` (40% of the pane), on a row of its own, held off the fields by `Const.STRING_VSPACER` — the gap that used to separate one whole string block from the next |

The three format boxes are **full width inside the pane**, which is the width the `options-ui-§6` deviation exists to buy: they hold color-escaped format strings that a half-width cell clips. Their labels sit above each input via AceGUI's built-in label slot. **Every tooltip title on the pane is its control's label** (*Rewrite this message*, *Original*, *New*, *Preview*, *Reset message*); *Original* and *New* used to title theirs *Original Format String* and *New Format String*, two names for one control. Each control that stores something gives its default in its tooltip, New's also says how to save, and *Reset message*'s names both things it puts back: "Put this message back to PrettyChat's own format, and tick Rewrite this message again." (settings review 2026-12-30, D-3). The two dependent controls end their tooltips on the row they need (`options-ui-§21`, *Dependent rows*; settings rework 2026-12-09, P4): the tick's on "Needs Enable `<Category>`.", with the category's name interpolated as in *Enable `<Category>`*, and New's on "Needs Rewrite this message.". Preview's tooltip says what it renders and where the other half is: "Your rewritten format, rendered with sample values. Hover the entry in the list to see Blizzard's original rendered the same way." **Reset moved to the foot** — it used to sit level with the read-only Original box, which put a destructive act beside the one control that cannot change; under the three fields it undoes, it reads as what it is.

State derived per block in the block's `refresh()` closure (run on first build and on every `Schema.NotifyPanelChange`):

- `[Rewrite this message]` checkbox: `enable:SetValue(strEnabled)` and disabled when master OR category is off.
- New format `EditBox`: not touched here. It is a settings row (`newFormatRow`) whose own refresher sits on the same list: it shows the stored format unless the box holds unsaved text, and its `disabledIf` grays it when master, category, or per-string is off.
- Preview `EditBox`: always shows `NS.RenderSample(current)` — the rendered sample with sample args substituted in. The backing `InputBoxTemplate` FontString renders WoW `|c…|r` color escapes, so the preview shows with its formatting intact. On `string.format` failure, the error message is shown instead.
- `[Reset message]` button: always visible. Clicking when the value already equals the default is a harmless no-op (the schema's auto-clear-on-default short-circuits to nil).

**New is a save box** (`options-ui-§36`; `Ka0sAddonsCommonTasks` `docs/2026-12-31-SAVE_BOXES/`). It stores on Enter or a click on the **Save** button inside its right end, and on nothing else. Its edge is orange while the text is not stored and green for two seconds after a save, and the button then reads **Saved** beside a check mark. Unsaved text is kept through a click elsewhere, a refresh, a page redraw and the window closing, for the message it was typed for (`draftKey` is the format path); Escape takes it back. A profile switch, copy or reset drops it (`core/PrettyChat.lua`), and so do **Reset message**, for its own message, and the page's **Defaults**. `/pc reset` on the path moves only what is stored under it.

It is drawn by the library's text row, `H.RenderField` over the path-less row `newFormatRow` builds, and not by `H.SaveBox`, because `H.SaveBox` trims the text and the spaces at the ends of a format count: six shipped defaults end in one. A row compares and stores the text as typed. The Profiles page's **New** box is not this addon's: AceConfigDialog draws it from AceDBOptions' table, with its own **Okay** button, and it names a profile to create rather than showing a stored value.

A save goes through `NS.Schema.Set(formatPath, …)` after un-escaping `||` → `|`. The schema runs `PrettyChat:ApplyStrings()` and calls `Schema.NotifyPanelChange(category)`, which dispatches to the category's refresher (see below).

A commit whose conversion signature is not a positional prefix of the shipped default's is **refused** (see [schema.md](./schema.md)): nothing is stored, `NS.Print` names both signatures, and the rejected text stays in the box, still not saved, to be corrected or taken back with Escape. The Preview cannot stand in for this check, because it synthesizes its sample arguments from the format it is handed. A cleared box is refused the same way, by the gate's blank-format rule (`Not saved — <path>: a format can't be blank. Use Reset message to restore it.`, PC-R-02); **Reset message** is how a string goes back to its default, and the refusal names it by that label. A format holding a lone `%` that starts no conversion (`100%`) is refused too, by the gate's render check (`Not saved — <path>: a lone % is not a conversion; write %% for a literal percent sign.`, PCS-2).

## Edit-box pipe escaping

WoW's chat input interprets `|c…|r` as inline color escapes the moment Enter is pressed, so a raw `|` typed into the edit box would be eaten. The new-format input wraps `|` ↔ `||` at the UI boundary:

```lua
get = function() return ((NS.Schema.Get(formatPath) or ""):gsub("|", "||")) end
set = function(value) return NS.Schema.Set(formatPath, ((value or ""):gsub("||", "|"))) end
```

`NS.Schema` always stores raw single-`|` format strings. The disabled Original input shows the doubled form too (read-only — the user never sends it back through chat input). `/pc set` users have to type `||` themselves; see [slash-dispatch.md](./slash-dispatch.md#edit-box-pipe-escaping).

## NotifyPanelChange refresh dispatch

**Two refresher registries coexist, and `Schema.NotifyPanelChange` is the one place that knows about both.**

- Every widget the library's own makers built registered a closure on its page's `ctx.refreshers`. `NS.Helpers.RefreshScalars()` runs those — the *in-place* tier: re-read the value, `SetValue` it, no rebuild.
- The bespoke per-string editor and its string list are drawn by hand and are invisible to that registry, so `buildCategoryBody` registers one closure per category through `Schema.RegisterRefresher`.

```lua
-- settings/Schema.lua
function Schema.NotifyPanelChange(category)
    -- The library's tier first: in place, re-reads only, so it cannot recurse back
    -- into Schema.Set.
    if NS.Helpers and NS.Helpers.RefreshScalars then
        NS.Helpers.RefreshScalars()
    end

    if category == "General" or category == nil then
        for name, fn in pairs(Schema.refreshers) do runRefresher(name, fn) end
        if NS.Config and NS.Config.RefreshCategoriesPage then NS.Config.RefreshCategoriesPage() end
        return
    end
    local fn = Schema.refreshers[category]
    if fn then runRefresher(category, fn) end
    if NS.Config and NS.Config.RefreshCategoriesPage then NS.Config.RefreshCategoriesPage() end
end
```

`runRefresher` calls the refresher under `pcall`, so one broken tab cannot stop a write, and while logging is on it traces the error as a `[UI]` line, once per distinct error. `RefreshCategoriesPage` redraws the Categories page only when its gate notice or its grayed tabs no longer match the settings.

A `Schema.Set` from a panel widget or from `/pc set` reaches `Schema.NotifyPanelChange(row.category)`, which re-syncs both. `General` (or `nil`) fans out to every host refresher, because per-string disabled state depends on the master switch.

Master-toggle (`General.enabled`) changes cascade to the General and Categories pages because per-string disabled state depends on the master. Only the visible tab has a host refresher registered; the tabs behind it are rebuilt from the live DB the moment they are clicked, so there is nothing stale for them to show.

A tab that has never been drawn has no entry in `Schema.refreshers`. That's correct: it is built from the live DB the moment it is selected, so it cannot show stale state — there is nothing to refresh until it is on screen.

Programmatic `:SetValue`/`:SetText` on AceGUI widgets do **not** re-fire the user callbacks, so refresh is safe to call from inside a callback chain.

## The Test preview

Both the General page's **Test messages** button and the `/pc test` slash command go through `PrettyChat:TestToConsole(filter)` (in `settings/Panel.lua`), which writes a report through the console's `NS.DebugLog:Report("Test", title, fn)` (LibKa0s#79, the owner's report-routing ruling of 2026-11-08) and has `fn` call `PrettyChat:Test(filter, out)` (in `modules/Override.lua`) with the report's writer. The report lands ungated, under a `/pc <title>` header (`test`, `test category Loot`, `test formatstring LOOT_ITEM_SELF`), opens the console if it is hidden and prints exactly **one** chat line, the library's `REPORT_WRITTEN` pointer. The skin picker's eye calls `TestToConsole(nil, true)`: the same sample in the same console, with no header and no pointer, because the player opened a picker, not a report. The button passes no filter (every category, every string); the slash dispatcher (`runTest`) forwards `{kind="category", value=…}` or `{kind="formatstring", value=…}` for the subcommand variants. See [slash-dispatch.md](./slash-dispatch.md#command-reference) for the user-facing forms.

**They no longer differ in anything, and that is the point.** `sink` is the output function every line goes through; both callers hand it the report's writer, and both open the console and print the one pointer. The full report is a few hundred lines with every category enabled, and the chat frame is the thing this addon exists to keep readable — a window with a scrollbar and a Copy button is what a report that long actually needs, and that was as true of the verb as of the button. Until this changed they disagreed: the button opened the console, `/pc test` put a few hundred lines into chat. One name doing two things.

`sink` still **defaults to `NS.Print`**, and the default is still right: on a degraded load where `LibKa0s-DebugLog-1.0` never registered there is no console, so `TestToConsole` (which resolves that library once at file load) calls `Test(filter)` with no sink and the report goes to chat, every run, rather than into the console stub's no-op `Add`. `tests/test_libka0s.lua` pins this by running `/pc test category Loot` twice with the library absent (PRETTYCHAT-R-06). `NS.Print`'s own destination is untouched: the sink is a parameter, not a redirection, which is why the two surfaces cannot drift into two different reports. `tests/test_override_report.lua` asserts the sunk report is byte-for-byte the printed one, header to footer.

The function:

1. Walks `Schema.CATEGORY_ORDER` (so output order matches the Categories page's tab strip). Per category, the strings come in `NS.SortedStringNames` order, the same curated order the page's list shows (each entry's `order`, then the global name). The `filter` argument is applied at both layers — a category filter skips non-matching categories before iterating their strings, a formatstring filter is applied per-string and shows the global under the one category that registers it (so `LOOT_ITEM_CREATED_SELF` prints under Tradeskill).
2. For each emitted string, prints a 3-line block: `Name: <GLOBALNAME>`, `Original: <rendered Blizzard original>`, `Formatted: <rendered PrettyChat-configured value>`. Labels are green; the category header above each block (`Category: <name>`) is gold. The Original is rendered from `NS.OriginalFormat(self, globalName)` — the snapshot taken in `OnEnable`, falling back to the live `_G` — which is the same one reader the panel's Original box uses, so the two surfaces cannot disagree (PC-R-04). The Formatted side is rendered from `self:GetStringValue(category, globalName)`.
3. Both renders go through `NS.RenderSample(fmt, globalName)` — the same path the per-row Preview EditBox uses, so test output and panel preview can never drift on placeholder choices or positional-arg handling. `RenderSample` walks `%[n$][flags][width][.precision]type` conversions (positional `%n$type` is honored), produces typed placeholders (`"|cff1eff00Sample|r"` for `%s`, the word in an uncommon-quality link's green closed by its own reset, as a live item or currency link closes its color (TS-1 of `docs/test-sim/2026-12-09/`); `42` for integer types, `1.5` for floats, `65` for `%c`, `"?"` for unknowns; a slot `NS.PLAIN_SLOTS` lists for the string, a name (skill, zone, faction, creature, player), a standing, a rank or a sum of money that arrives as plain text, takes the bare word `Sample` instead, TS-1 of `docs/test-sim/2026-12-14/` and of `docs/test-sim/2026-12-30/`), strips `%%` escapes first, and `pcall`s `string.format`. On failure the rendered cell is replaced by an inline gray `(error: <msg>)` and the row counts toward the errored tally.
4. **Every line — header, category banner, body lines, blank-line separators, footer — goes through the one `sink`.** In the debug console each line is an entry under the `Test` tag; only on the degraded `NS.Print` fallback does it carry the `[PC]` prefix, which keeps the report distinguishable from real chat traffic interleaved with it. Header includes a notice when `IsStoodDown()` is true (any hold on the latch; in production only the player's switch takes one), and otherwise the Categories gate notice's own sentence (`NS.VISIBILITY_NOTES`) while General visibility is *Never*, *Only in combat* or *Only out of combat*. Footer reports both counts: `"end of test output (N strings shown, K errored)"` (the `K errored` clause is omitted when zero). When the filter matches no strings (e.g. `/pc test category General` — the virtual category has no strings) the function emits `(no matching strings)` and skips the footer.

Test output ignores the master / per-category / per-string enable toggles — the preview is for *seeing what your formats look like*, not for verifying which ones are currently applied to live chat. The toggles only affect what `ApplyStrings` writes to live `_G[GLOBALNAME]`.

`NS.RenderSample(fmt, globalName)` (also exposed from `modules/Override.lua`) is the single-string version used by the per-row Preview EditBox and the list hover, both of which pass the string's `globalName` for its plain-text slots: returns `(rendered_string)` on success or `(nil, err)` on `string.format` failure.

## Color palette

The default formats in `defaults/Defaults.lua` use this palette. Edit `defaults/Defaults.lua` directly if you want to add a category or shift a hue.

| Color (`ff…`) | Usage |
|--------------|-------|
| `ff0000` | Loot category label |
| `ff9900` | Currency category label |
| `ffff00` | Money category label |
| `00ff00` | Reputation category label |
| `00ffff` | Experience category label; also the `[PC]` chat-output prefix |
| `4a86e8` | Honor category label |
| `ff00ff` | Tradeskill category label |
| `93c47d` | "You" / self-referencing |
| `f6b26b` | Other player names / sources |
| `76a5af` | Bonus / Standing context |
| `e06666` | Negative / Refund / Lost |
| `cccccc` | Generic / secondary labels |
| `ffffff` | Default / value text |
| `ffd700` | Gold — panel string labels (per-string title) |
| `aaaaaa` | Gray — panel captions, the landing page's alias note, default-state sample line. Under Ka0s Default only: on the settings pages it is the owner token `pc.note` (and `pc.tipNote` on the list tooltip), which every other skin draws in its own muted text |

WoW color escapes use `|cAARRGGBB...|r` (AA = alpha, always `ff`). The house style for new defaults is `Category | Context | Source | +/- value`, each segment color-coded.

Addon UI escapes (slash output, `[PC]` prefix, panel gray captions, command-list colors, `/pc test` block markers) are centralized in `NS.Const.Color` (`core/Constants.lua`) — `cyan`/`reset` build the `[PC]` prefix, `yellow`/`white` color the slash-help command names + descriptions (and the gold-key / white-value `/pc list` / `get` / `set` rows), `gray` colors the `/pc test` report's error text (the panel's notes, the alias note and the per-string GLOBALNAME caption read the skin tokens above instead), `gold` is used for the `Category:` header in `/pc test` output, `green` is used for the `Name:` / `Original:` / `Formatted:` labels in the same. Those three hold only for the report sent to chat on a degraded load: the report in the debug console reads the owner tokens `pc.reportLabel`, `pc.reportHead` and `pc.note` instead, with no escape on its header and footer (owner ruling U-25, 2026-11-20; [ARCHITECTURE.md § Skins](./ARCHITECTURE.md#skins)). The mandated slash-commands-§5 output palette adds `listHead` (green "Available settings" / count headers) and `azure` (the `[Category]` group headers) — these exact codes are fixed across every Ka0s addon and must not be substituted. Edit `core/Constants.lua` to retune the addon UI palette; this table above governs the chat-message palette.

## Fixed by design

What the addon fixes on purpose, so that "not configurable" is a decision and not an omission
(`options-ui-§27`). A row comes back for a ruling when its *Re-open when* happens. Colors kept out of the
skin are in `Kit.skinValues`, not here.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Editor and list size | `settings/Panel.lua`: `TREE_W`, `TREE_MIN_H`, `TREE_MAX_H`, `TICK_W`, `CAPTION_W` | a 200 px list, at least 260 px tall and fitted to the page, beside half-width and full-width fields | The list has to fit the longest name and the panel's fixed width. | A message name no longer fits, or the panel becomes resizable. | 2026-12-31, `settings/2026-12-30` |
| Order of tabs and messages | `settings/Schema.lua`: `CATEGORY_ORDER`; `modules/Override.lua`: `NS.SortedStringNames` | a fixed tab order, and a fixed message order in each tab | The page, `/pc list` and `/pc test` agree. | A player asks for another order. | 2026-12-31, `settings/2026-12-30` |
| Sample values | `modules/Override.lua`: `CLASS_SAMPLE`, `PLAIN_SAMPLE` | *Sample*, 42 and 1.5 | One sample serves the preview, the hover and the report, so they always match. | A new message needs another kind of value. | 2026-12-31, `settings/2026-12-30` |
| The `[PC]` tag | `core/Constants.lua`: `Const.PREFIX` | on every chat line the addon prints for itself | It tells the addon's own lines from game messages. | The standard changes its tag rule. | 2026-12-31, `settings/2026-12-30` |
| Refused formats | `settings/Schema.lua`: `refusedBySignature` | a blank format, a placeholder added or changed, or a lone % sign is not saved | The game fills the placeholders in, and a wrong one raises an error in Blizzard's code. | The client stops raising on them. | 2026-12-31, `settings/2026-12-30` |
| Reach of a rewrite | `modules/Override.lua`: `PrettyChat:ApplyStrings` | every chat frame and every addon sees the new text | The game has one global string for each message. | The client offers one per chat frame. | 2026-12-31, `settings/2026-12-30` |
| Report speed | `settings/Panel.lua`: `SAMPLE_STEP_LINES` | 50 lines a frame | A full report at once would stall the game. | The report takes noticeably long. | 2026-12-31, `settings/2026-12-30` |
| First-run skin picker | `core/SkinSetup.lua`: `NS.MaybeShowSkinPicker` | opens once per profile, a few seconds after login; `/pc skin` opens it again | The standard fixes it (`skinning-§3`). | The standard changes it. | 2026-12-31, `settings/2026-12-30` |
| Profiles page inset | `settings/Profiles.lua`: `newContainer` | 8 px on each side | It lines the page up with the library's pages. | The library draws the page itself. | 2026-12-31, `settings/2026-12-30` |
