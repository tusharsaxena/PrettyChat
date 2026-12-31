# Scope

What's in scope, what's out, and the resolved decisions that shaped the contract. The contract itself (formatted chat output, panel UX, slash UX) is documented in [README.md](../README.md) — this doc records the *boundary* decisions so a fresh contributor can tell whether a feature request is in or out of scope without re-litigating it.

## In scope

- **GlobalString overrides** for system chat lines — loot, currency, money, reputation, experience, honor, tradeskill, and a small Misc bucket (shown as *Discoveries* on the panel). Format strings come from `defaults/Defaults.lua`; per-string user overrides live in SavedVariables.
- **Three enable layers** — addon-wide master toggle → per-category toggle → per-string toggle. Disabled strings revert to the captured Blizzard original at runtime.
- **Settings panel** integrated into Blizzard's AddOns settings via canvas-layout subcategories: a virtual `General` sub-page for the master switch / Test / Reset all controls and the Window and Skin tabs, and a `Categories` sub-page carrying one tab per message category.
- **Schema-driven slash CLI** (`/pc list / get / set / reset / resetall / profile / test / debug`) sharing one write path with the panel. Every panel-shaped operation is reachable from chat by dot path.
- **Live per-string preview** in the panel — a Preview EditBox on every string's block, always rendered, re-syncing on each commit — and a `/pc test` / Test messages button preview that walks every format regardless of enable state.
- **Retail Midnight and WoW Forever** (Interface 120107, 16001), from one codebase and one format-string list. English only.
- **Compatibility with any chat UI** (default Blizzard, ElvUI, Glass, …) by overriding `_G[GLOBALNAME]` rather than hooking chat events. The flip side is that every addon parsing those chat events sees PrettyChat's wording, which changes mid-session (and at every combat boundary under the `inCombat` / `outOfCombat` visibility modes), so a sibling parser must build its patterns from the live globals; that fix is the consumer's (handoff H-1, LootHistory), and see `## Known Limitations` in [ARCHITECTURE.md](./ARCHITECTURE.md).

## Out of scope

These have been considered and explicitly declined. A change of heart needs an issue + design discussion, not a stealth PR.

- **Per-message rewriting / chat event hooks.** Everything routes through Blizzard's `string.format(_G[GLOBALNAME], ...)` path; the addon never sees individual messages.
- **Localization plumbing for the default formats.** The shipped defaults are English. Users on other locales can rewrite any format from the panel — the override is stored verbatim — but the addon doesn't ship per-locale defaults.
- **Reordering / renaming categories.** The category set and display order live in `Schema.CATEGORY_ORDER`; the eight format-bearing categories mirror `NS.Defaults`'s top-level keys.
- **A "minimal" preset, themes, or palette swap.** The color palette is part of the default-format strings; users edit individual formats to recolor.
- **Editing format strings via slash with raw `|`.** WoW chat input interprets `|c…|r` as inline color escapes the moment Enter is pressed. `/pc set ... <format>` requires double `||`. The settings panel is the recommended editing surface; chat-side editing is a power-user fallback.

## Resolved decisions

Decisions made during requirements review and v1.x.x — these are settled, not open.

- **Master toggle wins.** When `General.enabled` is false, `ApplyStrings` restores every Blizzard original regardless of per-category and per-string state. Customizations stay in the database, just unapplied.
- **Three enable layers, evaluated in order.** addon → category → per-string. A string only renders with the user's format if all three are on. See [data-flow.md](./data-flow.md).
- **Shared `Default` profile, with a Profiles page.** `AceDB:New(..., true)` starts every character on the `Default` profile. The Profiles sub-page (AceDBOptions) switches, copies, resets and deletes profiles and sets per-character / per-class / per-realm / per-faction scoping; from chat, `/pc profile` lists the profiles and switches to an existing one. See [profiles.md](./profiles.md).
- **One page for every category, one tab each.** Three sub-pages register as `Settings.RegisterCanvasLayoutSubcategory(parent, panel, displayName)` — `General`, `Categories` and `Profiles` — and the eight message categories are tabs on the second, drawn with the library's `H.TabStrip` (options-ui-§13).

  This **replaces** the original decision, which read *"one sub-page per category ... chosen over a right-pane tab strip so each category gets the full pane width for the side-by-side Original/New edit boxes."* That argument had two halves and only one has expired. The **width** half stands and is why the strip was adopted rather than resisted: a §13 strip is horizontal chrome pinned above the body, so it costs the page a band of HEIGHT and no width at all, and the editor underneath is exactly as wide as it was. (The string list that replaced the SECONDARY strip in 2026-09-03 does take width — a 200px tree pane — which is why the editor's own fields went full width inside what is left; see the `options-ui-§13` row in ARCHITECTURE.md.) The **page-per-category** half is overturned: it put nine rows in the Blizzard left rail for one addon, eight of which were the same page with a different noun on it, and it made switching category a trip through the rail rather than a click on the page you were already looking at.
- **`General` is a virtual category.** No entry in `NS.Defaults`; built by a dedicated `buildGeneralBody()` and stored at the profile root (`db.profile.enabled` and `db.profile.visibility`, not under `db.profile.categories`). It owns the composed `Master controls` tab: the addon-wide toggle, General visibility, the debug-console toggle, the minimap-button toggle, Test, and Reset all settings. Its second tab, `Window`, holds the library's fade rows (LibKa0s#98), stored under `db.profile.window`; its third, `Skin`, is the library's (skinning-§3) and is stored under `db.profile.skin`.
- **Single write path through `Schema.Set`.** Both panel widget callbacks and `/pc set` go through the same row's `set()` closure. Panel and slash never drift.
- **Auto-clear on default match.** For `string_format` rows, writing the value back to the PrettyChat default clears the override entry instead of storing a duplicate. `db.profile.categories[Cat].strings` never collects "override that happens to equal the default".
- **Format-specifier signatures must match Blizzard's.** Each Blizzard string has a fixed signature (`%s`, `%d`, `%.1f`, `%2$s`, …); replacements must consume the same conversions in the same order or `string.format` errors at runtime. The panel's left edit box always shows Blizzard's exact original — copy from there.
- **`/pc config` refuses during combat.** Blizzard's category-switch is protected; opening it under combat lockdown taints the panel.
- **Cyan `[PC]` chat prefix on all addon output.** Every chat line goes through `NS.Print(msg)`, built from `LibKa0s-Core-1.0` in `core/CoreSetup.lua`, which prepends `|cff00ffff[PC]|r `. `Test()`'s per-category Original/Formatted report goes to the debug console instead (LibKa0s#79), with one pointer line in chat, so it can't be confused with real chat lines. Only on a degraded load without `LibKa0s-DebugLog-1.0` does it fall back to `NS.Print`, and then every line carries the prefix.

## Where the contract lives

- User-facing behavior: [README.md](../README.md) — usage, how it works, FAQ, troubleshooting.
- Engineer context: [ARCHITECTURE.md](./ARCHITECTURE.md) — design overview, module map, namespace publishing table, invariants, working environment, doc index. How to verify: [testing.md](./testing.md). The root [../CLAUDE.md](../CLAUDE.md) is the stub that points there. Accepted standard deviations live in `## Documented deviations` in [ARCHITECTURE.md](./ARCHITECTURE.md) and nowhere else (`documentation-§3`).
