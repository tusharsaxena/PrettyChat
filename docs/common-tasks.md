# Common tasks

Recipes for the routine modifications. For deeper context on any module, see [module-map.md](./module-map.md) and the per-topic docs.

## Add a new format string to an existing category

The single source of truth is `defaults/Defaults.lua` — the schema, the settings panel and the slash UI all derive from it.

1. In `defaults/Defaults.lua`, add a new entry under the relevant category's `strings` table:
   ```lua
   YOUR_GLOBAL_NAME = {
       order = 18,
       label = "Friendly Label (Self)",
       default = "|cffff0000Loot|cffffffff | |cff93c47dYou|cffffffff | |cffffffff+ %s|cffffffff",
   },
   ```
   - `label` is what the panel shows as the string's **row in the tree** down the left of its category tab, and the Blizzard `GLOBALNAME` is that row's `value` — what the click reports back and what the editor shows beside the *Rewrite this message* tick. There is no heading above the editor — the entry that selects the string is its name.
   - `order` is the entry's place in its category's list, which `/pc list` and `/pc test` print in too (`NS.SortedStringNames`). Display data, never a SavedVariables key: give it the slot that keeps the category's rule (kind first, then Self before Other, then single before Multiple, odd ones last) and renumber the entries after it. An entry left without one still appears, after every ranked one, by global name; `tests/test_defaults.lua` asks for one on every shipped entry, and `tests/test_override_report.lua` pins the curated order name by name.
   - `default` is the PrettyChat format. Match Blizzard's `%`-conversion signature exactly — see [Fix a broken format string](#fix-a-broken-format-string) below for what happens if you don't.
2. `/reload` in-game. The schema rebuilds at file-load, so the new row appears in `/pc list <Category>`, on the category's tab of the Categories page, and the override pipeline starts targeting `_G[YOUR_GLOBAL_NAME]`.

One thing may need code: a `%s` that is not a link in chat (a name, a sum of money) goes in `PLAIN_SLOTS` (`modules/Override.lua`), so the Preview shows it in the format's color. `tests/test_defaults.lua` fails for a new Money, Reputation, Experience or Honor string without it. The Schema row, panel widgets, slash-set parsing, Test preview, and the Categories page's **Defaults** button all pick the new entry up automatically.

## Add a new category

Categories are top-level keys in `NS.Defaults`. Adding one requires:

1. **`defaults/Defaults.lua`** — add a top-level entry:
   ```lua
   YourCategory = {
       enabled = true,
       strings = { /* one or more entries as above */ },
   },
   ```
2. **`settings/Schema.lua`** — append the category name to `CATEGORY_ORDER` (controls tab order on the Categories page and `/pc list`):
   ```lua
   local CATEGORY_ORDER = {
       "General",
       "Loot", "Currency", "Money", "Reputation",
       "Experience", "Honor", "Tradeskill", "Misc",
       "YourCategory",   -- new
   }
   ```
3. (Optional) Add a category-color line to the [color palette](./settings-panel.md#color-palette) section of `docs/settings-panel.md` if you're introducing a new label color.
4. `/reload`. The category appears as a new **tab** on the Categories page, labeled with its key unless `settings/Schema.lua`'s `CATEGORY_LABELS` gives it another name (Misc reads *Discoveries*) — `settings/Panel.lua` derives its `TAB_ORDER` from `CATEGORY_ORDER`, so there is no second list to add it to — the schema picks up its rows, and `/pc list YourCategory` works. Update the page/tab partition case in `tests/test_schema.lua` with the new tab and its row count, and the page table in `docs/settings-panel.md`.

No `settings/Panel.lua` edits — `buildCategoryBody` is generic and iterates whatever's in `NS.Defaults[category].strings`.

## Fix a broken format string

A format string "breaks" when the panel-edited (or `/pc set`-edited) value's `%`-conversions don't match Blizzard's signature. Symptom: the chat line errors at `string.format` time, sometimes silently dropping the message, sometimes throwing a Lua error.

1. Open the category's tab on the Categories page, pick the string from the list below the category's Enable row, and read the **Original** disabled input in the pane beside it. That's Blizzard's exact signature as **this** client loaded it — the `OnEnable` snapshot, through `NS.OriginalFormat`, the same source `/pc test` prints (PC-R-04). If this client does not define the global, the box and `/pc test` both read **(original not available)**: a snapshotted nil is an answer, and PrettyChat's override that now sits in the live global is never shown in its place (PRETTYCHAT-R-05). Out of game, `GlobalStrings/` carries the same data for the patch it was cut from, and `tests/test_defaults.lua` checks every default against it.
2. Edit the **New** input: keep every `%`-conversion (`%s`, `%d`, `%.1f`, `%2$s`, …) in the same order, but freely change surrounding text and `|cAARRGGBB...|r` color escapes.
3. The Preview disabled `EditBox` (under the New box) renders the format with sample arguments substituted in via `NS.RenderSample` (which wraps `buildSampleArgs` from `modules/Override.lua`). It always reflects the saved value and updates after every commit (Enter, or the **Okay** button AceGUI shows in the New box), never while you type. On `string.format` failure, the preview shows the error message instead.
4. To revert: (a) click the per-string **Reset message** button (at the foot of the block — always visible, no-op when the value already equals the default — the simplest path); (b) set the format back to the PrettyChat default exactly — the auto-clear kicks in and removes the override (see [schema.md](./schema.md#auto-clear-on-default)); (c) untick the per-string *Rewrite this message* checkbox, which restores Blizzard's original via the snapshot path; or (d) the Categories page's header **Defaults** button, which resets every category at once. Nothing resets a single category, since `/pc reset` takes a setting path (`LIBKA0S-10`).

## Edit the PrettyChat default for a string

If you want the *shipped* default for a key to change (not just per-user overrides):

1. Edit the `default` field of the entry in `defaults/Defaults.lua`.
2. Existing users with a saved override won't see the change — their stored value still wins. The auto-clear on default match doesn't help retroactively (a value that was the *old* default isn't the *new* default).
3. If you want to force-reset existing users to the new default for that one string, there's no graceful path — they'd need the Categories page's **Defaults** button (clears every override in every category, not just yours) or to set the format to the new default text exactly (which then auto-clears).
4. For most cases, prefer "ship the new default; existing overrides keep working" — that's the contract.

## Regenerate `GlobalStrings_*.lua` after a WoW patch

See [global-strings.md](./global-strings.md#regenerating-chunks-after-a-wow-patch) and the contract, [validate-seeds.md](./validate-seeds.md). Short version:

1. `/dev-copilot:wow-validate-seeds PrettyChat retail`, then `forever`. `tools/seeds/globalstrings.py` flags any key `defaults/Defaults.lua` depends on that the build dropped or changed, and its `apply` regenerates `GlobalStrings.lua` from the build's DB2 and runs `tools/split_globalstrings.py`. The splitter rewrites the chunk files and asserts `PrettyChat.toc` still does not load them (PC-R-05). The chunk count changes whenever the entry count crosses a multiple of 900.
2. Re-list `tests/prose_waivers.lua` for the moved chunk boundaries, then run `lua tests/run.lua`: `tests/test_defaults.lua` reads the chunks, so a changed Blizzard signature surfaces there.
3. `/reload` in-game; verify the panel's **Original** boxes still resolve.
4. If Blizzard renamed any keys or changed signatures, update the corresponding entries in `defaults/Defaults.lua`.

## Bump the client interface

1. Move `## Interface:` in `PrettyChat.toc` (`/dev-copilot:wow-bump-interface`).
2. In the **same change**, move the README's two static `Interface` badges (Midnight, then Forever) to
   match (documentation-§1): each is a shields.io image that goes stale silently, and each MUST show the
   same client build as its slot of the TOC line.

## Add an addon-wide setting

Addon-wide settings live on the General page's first tab, `Master controls`, and that tab is **composed** — `H.MasterControls` owns its rows, their order and their wording (options-ui-§15). Do **not** hand-write a row into it.

- A row the canonical block already has (a leaf this addon omits today: master scale, master alpha, lock frame) arrives by dropping `frameless = true` from `MASTER_SPEC` in `settings/Schema.lua`, and it is only correct to do that if the addon has grown a positionable frame. Add the leaf's wiring to `MASTER_WIRING` in the same change, or the install reports it as unwired at load and the row is never registered.
- A row the canonical block does **not** have goes in `MASTER_SPEC.extra`, which the composer appends after the mandated rows and never interleaves with them.
- A setting that is not addon-wide is not a Master controls row at all; it belongs to a category.

Whatever you add, wire its `get` / `set` in `MASTER_WIRING` (keyed by the final stored path), honor it in the drawing code, and pin both ends: the row's shape in `tests/test_schema.lua`, the behavior in `tests/test_override.lua`.

## Add a new slash command

One row in the `COMMANDS` table near the top of `settings/Slash.lua`:

```lua
{"yourverb", L["Description shown in /pc help"],
    function(rest) yourFunctionBody(rest) end},
```

Positional triple, and the handler takes **`rest` alone** — `LibKa0s-Slash-1.0` dispatches with `entry[3](rest)`. A table of named fields is silently invisible to it: every verb becomes unknown and the help block renders empty.

The dispatcher, the help printer and the settings landing page all read the same table. If your command needs the schema, guard with `if not schemaReady() then return end` (the same pattern the existing schema-touching commands use).

**A new verb is REFUSED while the addon is disabled, and you do not have to do anything to make that happen.** The gate is `LibKa0s-Slash-1.0`'s (`slash-commands-§2`, `§7`): it answers the standard's thirteen reserved verbs normally and prints one line naming `/pc enable` for everything else the addon ships. So the default is gated and you opt a verb *out* through the descriptor's `liveVerbs` — which is for a verb that genuinely is not a feature. That field replaces the live set rather than adding to it, so `settings/Slash.lua` builds it from `lib.LIVE_VERBS` and appends this addon's own live verbs (today, `profile`); append the new verb there. Never use it to take something off the reserved set; that is the one thing `§7` says a host MUST NOT do. Add the verb's name to `tests/test_disabled.lua`'s step-7 `LIVE_VERBS` and to `tests/test_slash.lua`'s disabled-loop `LIVE` if it should be live.

Two follow-ups the harness enforces:

1. Wrap the description in `L[…]` **and** add that exact string to the enUS manifest in `locales/enUS.lua` — `test_locale` scans the sources for `L["…"]` call sites and fails on any that the manifest doesn't carry (and on any manifest entry nothing references). The same applies to any **sentence the verb prints**: since M4-21 `test_locale` also scans the TOC-derived sources for unwrapped string literals, so a bare line of English in a handler is red until it either goes through `L` or is added, with its reason, to the residue register at the foot of `tests/test_locale.lua`. Route it if the whole sentence fits inside one color span; record it if the prose is split across two, and say which.
2. Run the gate. `test_slash` drives the real `/pc` entry point and asserts every line carries the `[PC]` tag, so a new verb that prints raw fails immediately. If you add or rename a **test case**, also regenerate `docs/test-cases.md` and update the README `Tests` badge in the same change (testing-§5).

## Adjust the per-string panel block layout

The per-string editor lives in `settings/Panel.lua`'s `buildStringRow(pane, category, globalName, refreshers)`, which draws into the RIGHT-hand column: `[Rewrite this message] [GLOBALNAME]` on one row, then **Original**, **New** and **Preview** at full width, then **Reset message** at the foot. It attaches a `refresh()` closure to `refreshers` so subsequent DB-mutations (`/pc set`, category toggle, Defaults click) re-sync its widgets. It carries **no heading**: the list entry that selects the string is its name, and exactly one editor is drawn per category tab.

The first row is an AceGUI `SimpleGroup` with `Flow` layout holding the *Rewrite this message* tick at `TICK_W = 0.5` and the caption at `CAPTION_W = 0.5` of the pane; the three EditBoxes are full width and carry `:SetLabel("Original" / "New" / "Preview")`; Reset is `RESET_W = 0.4` of the pane. The pane itself is whatever the `TreeGroup` leaves beside its `TREE_W = 200` px tree. `STRING_VSPACER` is this block's own and lives in `NS.Const`; the shared spacing it sits beside (`ROW_VSPACER`, `SECTION_HEADING_H`) is read off `NS.Helpers`, because the library owns the layout constants now (options-ui-§8). See [settings-panel.md](./settings-panel.md).

When you add or remove a widget, also update the block's `refresh()` closure so the new widget syncs from the DB on every mutation.

## Verify a behavior change

Two layers, in order. **Headless first:** the root `CLAUDE.md` gate (`lua tests/run.lua` under both kit profiles, serial and with `--jobs auto`, `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` and `python3 -m pytest -q tools/seeds`) must be green before any commit ([testing.md](./testing.md)). The suites are data-driven — a new format string or a new category is picked up and asserted automatically (`test_defaults` cross-checks the defaults table against the schema built on top of it), so most additions need no test edit. **Then in-game**, for what stock Lua can't reach:

See [smoke-tests.md](./smoke-tests.md). Its checks are grouped by theme (INSTALL, SLASH, PANEL, PROFILE, STATE, COMBAT, OVR, TEST, RESET, LAUNCH, DIAG, DEGRADED, RV, SKIN, FOREVER, LOC, REL-LOAD), and its "Which checks to run" table under `## Before you start` maps a change, from a routine format-string edit to `OnEnable` / `ApplyStrings` / `settings/Schema.lua` / `settings/Panel.lua` / slash dispatch, to the checks it needs.

If you can only reason about a change from code and cannot test it in WoW, say so explicitly — don't claim it works.

## Cut a release

Never bump the version (`## Version:` in `PrettyChat.toc`, the README badges and Version History) without an explicit instruction from the owner. Once asked, before the tag, in the **same change** that bumps `## Version:` in `PrettyChat.toc` and rolls the README's `## Version History` forward:

1. Produce a full automated-test bundle — `tests/_kit/run-automated-tests.sh`, from the repo root — and **read its diff**: give every newly-crossed threshold a one-line disposition in [`automated-tests/RESULTS.md`](./automated-tests/RESULTS.md)'s watch list. This is a release checkpoint, **not** a commit gate. Full rules and the stale-tooling case: [testing.md](./testing.md#automated-test-records--the-consolidated-run) and `performance-§10`.
2. Re-check [`../DEPENDENCIES.md`](../DEPENDENCIES.md) against what the repo now actually needs (documentation-§5/§7) — a new script, a new import or a dropped tool belongs there already, but the release is the backstop.
3. Regenerate `docs/test-cases.md` and sync the README `Tests` badge if the suite moved (testing-§5).
