# Test and sim mode re-look — 03 Fix list (2026-12-09)

Ranked by priority. **No P1**: no MUST finding on a preview surface, no fidelity break, no currency
error (02, the standards check). The addon is frameless and ships no simulator, so the list is about
the one-shot previews only. Nothing here is executed until the owner approves it.

## The fix list

### TS-1 (P2) — a `%s` that carries a link previews as plain text

| Field | Value |
|---|---|
| Closes | 02, R15 (`—` on both clients) |
| Evidence | `modules/Override.lua:530-534` (`CLASS_SAMPLE.string = "Sample"`), `:606-615` (one placeholder per class for every `%s`); `tests/test_sample_names.lua:92-98` (pins `Sample receives loot: Sample.`); the shipped defaults restate `\|cffffffff` after each `%s` (`defaults/Defaults.lua:19-35`), a hedge against the live link's own color and reset that no preview shows |
| What the player meets live | An item or currency link in its quality color, closed by its own `\|r`. A player who writes `\|cff00ff00+ %s and more` sees green `and more` in the Preview, while live the color after the link is whatever the client does after the link's reset. README.md:30 says the Preview "shows the finished line". |
| Fix kind | **data** (the string-class sample), **smoke**, **doc** |
| Options | (a) the bare word in a link's color with its own reset, `\|cff1eff00Sample\|r` (uncommon-quality green), for every `%s`: shows that a slot brings its own color and reset, claims no link shape, names nothing new. (b) the same, link-shaped, `\|cff1eff00[Sample]\|r`: closer to an item line, but a bracketed `[Sample]` in a person slot reads more like a name. (c) keep the bare word; add only the smoke rows and a README line saying `%s` shows a placeholder, not the game's link. **Recommended: (a).** |
| Files | `modules/Override.lua` (`CLASS_SAMPLE`, its comment); `tests/test_render.lua`, `tests/test_sample_names.lua`, `tests/test_panel_categories.lua`, `tests/test_override_report.lua` (expectations that read the bare word); `README.md:30,56`; `docs/scope.md:11`; `docs/slash-dispatch.md:131`; `docs/testing.md:242`; `locales/enUS.lua` only if the Preview tooltip's "sample values" changes (it need not) |
| Characterization test | `tests/test_render.lua`: `NS.RenderSample("\|cffff0000+ %s after")` equals `"\|cffff0000+ \|cff1eff00Sample\|r after"`. `-- red under:` the bare-word placeholder (renders `\|cffff0000+ Sample after`). Seen red before the data changes. |
| Smoke owed | Two rows, Results blank: **TEST-8** (Retail) and **FOREVER-15** (Forever): in Loot ▸ `LOOT_ITEM_SELF` set New to `\|cff00ff00+ %s and more`, read the Preview (`Sample` in green-quality color, `and more` in the frame's default), then loot an item and compare the live line's color after the link. **Fail:** the Preview and the live line disagree about the color after the slot. |
| Clients | both |
| Write gate | unaffected: `settings/Schema.lua:373` renders a candidate against `NS.SampleArgs` only to catch a raise; an escape-wrapped string raises nothing new |

### TS-2 (P3) — the skin picker's eye has no Forever smoke row

| Field | Value |
|---|---|
| Closes | 02, R18's Forever `M` cell |
| Evidence | SKIN-34 runs the eye on Retail only (`docs/smoke-tests.md`, SKIN-34); Forever's first-run picker opens on its own default skin (`core/SkinSetup.lua:23`, `NS.DEFAULT_SKIN`), checked by FOREVER-12, which does not open the eye |
| Fix kind | **smoke** |
| Files | `docs/smoke-tests.md` (the WoW Forever section and its index row) |
| Characterization test | none owed: the eye's code is one path for both clients and `tests/test_skin_preview.lua` (11 cases) is green under `KA0S_KIT_CLIENT=forever`; this row is the in-game read only |
| Smoke owed | **FOREVER-16**, Results blank: on a fresh Forever profile with the console closed, the first-run picker opens the debug console holding `/pc test`'s sample with no report header and no chat pointer; the eye hides and shows it without a second sample; Apply closes the console the picker opened. |
| Clients | Forever |

(If TS-1 is declined, TS-2's row takes the ID FOREVER-15.)

## Considered and not proposed

- **R25, the protected-value cases on `Kit.secret`.** `tests/test_debuglog.lua:156` and
  `tests/test_diagnostics.lua:259` feed a hand-rolled table that raises on `..` and `tostring`. The
  kit's wrapper (`tests/_kit/secrets.lua`, kit revision 38) traps arithmetic, indexing and calls but not
  `tostring`, and Lua 5.1 cannot trap the `==` against a string the diagnostics report guards with
  `rawequal` (`modules/Diagnostics.lua:169-170`) with either. Moving would trade the one trap the guard
  depends on for traps neither path exercises, and neither is a render path. Covered as it stands.
- **R16, value width.** Nothing PrettyChat draws changes with the width of a value: the chat frame wraps
  and the Preview is a full-width box.
- **R3, a global this client never defined.** Reached only on a client that lacks one of the 79; both
  shipped clients resolve all of them (FOREVER-9). Covered headless, which is where it belongs.
- **A test mode, a held state word or a scenario.** None applies: frameless, no event of the addon's own
  to replay (02, *Event-driven features with no scenario step*).

## Trade-offs

| Trade-off | Choice and why |
|---|---|
| One data set against many states | One builder, unchanged in shape. The previews already show each string on demand (P1, the `formatstring` filter); a state word has nothing to hold in a frameless addon. |
| Overflow without noise | Not applicable: the report's length is the console's to scroll (TEST-1); no PrettyChat layout fills or overflows. |
| Determinism | Kept: TS-1 replaces one constant with another constant; no `math.random`. |
| A scenario against a suite case | No scenario: there is no handler to deliver to. TS-1 is a data change plus one case; TS-2 is a smoke row. |
| Per-client scenarios | Not applicable; TS-1's data names no game content, so it is valid on both clients by construction. |
| Test churn | TS-1 changes every expectation that reads the bare word: `tests/test_render.lua` (`:11`, `:38`, `:57`, `:63`, `:73`), `tests/test_sample_names.lua:92`, `tests/test_panel_categories.lua:541`, and any `tests/test_override_report.lua` line asserting a rendered `Sample`. The case count moves by one (the characterization case), so `docs/test-cases.md` and the README badge regenerate. TS-2 changes no case. |

## Side findings (reported, left alone)

- **`docs/ARCHITECTURE.md:140` under-lists `NS.RenderSample`'s readers**: it names
  `settings/Panel.lua` (per-string Preview) only; the report (`modules/Override.lua:692-711`), the list
  hover (`settings/Panel.lua:490`) and the diagnostics report (`modules/Diagnostics.lua:242`) read it
  too. A `/dev-copilot:sync-docs` item.
- **`docs/ARCHITECTURE.md:403` says "Ten of LibKa0s's twenty-nine majors"**; LibKa0s v1.129.0 carries
  thirty-one (standard v2.128.0, library-stack-§7). A `/dev-copilot:sync-docs` item.

## Upstream items

- **Standard (P4, v2.129.0): a type-class placeholder in a person slot.** preview-mode, *Sample
  characters*, rules 1 and 6, are silent on a frameless addon's format preview whose one `%s`
  placeholder fills a person slot as well as item and money slots. The bare word `Sample` meets rule 1's
  shape and sits where a name sits (`Sample receives loot: Sample.`, `tests/test_sample_names.lua:92-98`),
  while rule 6 reserves every named sample person "in a preview" for the library. Recorded in
  `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/PrettyChat.md`. Nothing here
  changes until it is ruled; TS-1's option (a) keeps the bare word either way.
- **Library:** none. Nothing the library owns (the strip, the step panel, `Sim.SAMPLE`, the crowd, the
  kit's simulator) is drawn or needed by this addon's previews.

## Deferred carry-overs

None: this is the first `docs/test-sim/` bundle, and no release `ANALYSIS.md` carries a
`## Preview and simulation data` answer yet (1.7.0 predates the rule).

## Open decisions for the owner

1. **TS-1: take it, and which option?** Recommended: take it, option (a), `|cff1eff00Sample|r` for
   every `%s`, with TEST-8 and FOREVER-15.
2. **TS-2: take it?** Recommended: take it (a smoke row, no code).
