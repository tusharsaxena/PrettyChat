# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20270101-022644`](20270101-022644/) | `b2939a0` | clean | 2.2.0 → 2.3.0 | 0/0 | 77 | 820/1/821 | pass (budgets 19/19) | 65853 | 1949 | 7.3 | 2.1 | 15 | 0 | **green** |
| [`20261226-134644`](20261226-134644/) | `ddeeee2` | clean | 2.1.1 → 2.2.0 | 0/0 | 77 | 780/1/781 | pass (budgets 19/19) | 63710 | 1841 | 7.2 | 2.1 | 15 | 0 | **green** |
| [`20261226-111059`](20261226-111059/) | `5eec0c0` | clean | 2.1.0 → 2.1.1 | 0/0 | 77 | 780/1/781 | pass (budgets 19/19) | 63710 | 1841 | 7.2 | 2.1 | 15 | 0 | **green** |
| [`20261217-221938`](20261217-221938/) | `6ecdcf1` | clean | 2.0.0 → 2.1.0 | 0/0 | 76 | 770/1/771 | skip | 63308 | 1780 | 7.3 | 2.1 | 15 | 0 | **green** |
| [`20261210-234155`](20261210-234155/) | `13ccad1` | clean | 1.7.0 → 2.0.0 | 0/0 | 74 | 736/1/737 | skip | 62490 | 1711 | 7.2 | 2.1 | 15 | 0 | **green** |
| [`20261209-185017`](20261209-185017/) | `7168d35` | clean | 1.7.0 | 0/0 | 74 | 736/1/737 | skip | 62490 | 1711 | 7.2 | 2.1 | 15 | 0 | **green** |
| [`20261104-042351`](20261104-042351/) | `f092704` | clean | 1.7.0 | 0/0 | 70 | 690/1/691 | skip | 59910 | 1604 | 7.2 | 2.1 | 15 | 0 | **green** |
| [`20261101-201604`](20261101-201604/) | `ff8d62e` | clean | 1.7.0 | 0/0 | 68 | 672/1/673 | skip | 59625 | 1564 | 7.2 | 2.1 | 15 | 0 | **green** |
| [`20261101-142739`](20261101-142739/) | `17a02d5` | clean | 1.7.0 | 0/0 | 67 | 658/1/659 | skip | 59517 | 1544 | 7.3 | 2.1 | 15 | 0 | **green** |
| [`20261101-025157`](20261101-025157/) | `5e74de0` | clean | 1.7.0 | 0/0 | 67 | 656/1/657 | skip | 59465 | 1535 | 7.3 | 2.1 | 15 | 0 | **green** |
| [`20261101-000814`](20261101-000814/) | `353fe21` | clean | 1.7.0 | 0/0 | 67 | 656/1/657 | skip | 59465 | 1535 | 7.3 | 2.1 | 15 | 0 | **green** |
| [`20261031-211742`](20261031-211742/) | `b77224b` | clean | 1.7.0 | 0/0 | 67 | 656/1/657 | skip | 59462 | 1534 | 7.3 | 2.1 | 15 | 0 | **green** |
| [`20261031-202238`](20261031-202238/) | `d6ac61e` | clean | 1.7.0 | 0/0 | 65 | 656/1/657 | skip | 59469 | 1538 | 7.2 | 2.1 | 15 | 0 | **green** |
| [`20261009-191724`](20261009-191724/) | `3c40352` | clean | 1.6.0 → 1.7.0 | 0/0 | 56 | 574/1/575 | skip | 57462 | 1319 | 7.3 | 2.1 | 15 | 0 | **green** |
| [`20260927-031723`](20260927-031723/) | `a663bc6` | clean | 1.6.0 | 0/0 | 53 | 518/0/518 | skip | 56489 | 1135 | 6.8 | 1.9 | 14 | 0 | **green** |
| [`20260927-030323`](20260927-030323/) | `c2faa0c` | clean | 1.5.0 → 1.6.0 | 0/0 | 51 | 518/0/518 | skip | 56455 | 1134 | 6.8 | 1.9 | 14 | 0 | **green** |
| [`20260926-193107`](20260926-193107/) | `d6e8d76` | clean | 1.5.0 | 0/0 | 51 | 518/0/518 | skip | 56455 | 1134 | 6.8 | 1.9 | 14 | 0 | **green** |
| [`20260926-160432`](20260926-160432/) | `496d2fd` | clean | 1.5.0 | 0/0 | 51 | 518/0/518 | skip | 56453 | 1134 | 6.8 | 1.9 | 14 | 0 | **green** |
| [`20260924-104049`](20260924-104049/) | `f85e6d1` | clean | 1.5.0 | 0/0 | 48 | 481/0/481 | skip | 55657 | 1038 | 6.8 | 1.9 | 14 | 0 | **green** |
| [`20260916-184747`](20260916-184747/) | unknown | unknown | 1.5.0 | 0/0 | 46 | 385/0/385 | skip | 54311 | 854 | 6.7 | 2.0 | 14 | 0 | **green** |
| [`20260916-094245`](20260916-094245/) | unknown | unknown | 1.5.0 | 0/0 | 44 | 353/0/353 | skip | 53773 | 787 | 6.7 | 2.0 | 14 | 0 | **green** |
| [`20260910-234511`](20260910-234511/) | unknown | unknown | 1.4.0 → 1.5.0 | 0/0 | 44 | 328/0/328 | skip | 53167 | 694 | 6.7 | 2.0 | 13 | 0 | **green** |
| [`20260908-181425`](20260908-181425/) | unknown | unknown | 1.4.0 | 0/0 | 43 | 323/0/323 | skip | 52962 | 688 | 6.6 | 2.0 | 13 | 0 | **green** |
| [`20260825-103457`](20260825-103457/) | unknown | unknown | 1.4.0 | 0/0 | 18 | 271/271 | skip | 51480 | 555 | 6.3 | 1.9 | 12 | 0 | **green** |
| [`20260807-114404`](20260807-114404/) | unknown | unknown | 1.4.0 | 0/0 | 17 | 260/260 | skip | 51337 | 531 | 6.4 | 1.9 | 12 | 0 | **green** |
| [`20260807-110428`](20260807-110428/) | unknown | unknown | 1.4.0 | 0/0 | 17 | 260/260 | skip | 51337 | 531 | 6.4 | 1.9 | 12 | 0 | **green** |
| [`20260807-022707`](20260807-022707/) | unknown | unknown | 1.4.0 | 0/0 | 17 | 260/260 | skip | 51337 | 531 | 6.4 | 1.9 | 12 | 0 | **green** |
| [`20260804-233338`](20260804-233338/) | unknown | unknown | 1.4.0 | 0/0 | 17 | 255/255 | skip | 51248 | 528 | 6.3 | 1.9 | 12 | 0 | **green** |
| [`20260804-214445`](20260804-214445/) | unknown | unknown | 1.4.0 | 0/0 | 17 | 255/255 | skip | 51248 | 528 | 6.3 | 1.9 | 0 | 0 | **green** |
| [`20260804-182235`](20260804-182235/) | unknown | unknown | 1.4.0 | 0/0 | 17 | 255/255 | skip | 51217 | 519 | 6.4 | 1.9 | 23 | 2 | **green** |

## Test suite

**821 cases** — 820 passed, 0 failed, 1 skipped. The generated inventory
[`20270101-022644/test-cases.md`](20270101-022644/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **781 → 821** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 77 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `Libs`, `libs`, `GlobalStrings`, `docs/audits`, `docs/reviews`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**0 scenarios** from `tests/perf.lua`; the measurements are in
[`20270101-022644/perf.json`](20270101-022644/perf.json).

This run's `tests/perf.lua` printed no scenario table this generator could read, so the
names are in [`20270101-022644/perf.txt`](20270101-022644/perf.txt) rather than here.

**Frame budgets: 19 of 19 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `categoriesFirstOpen` | open | ok | `ms=0.783/100 bytes=619959/629900 api=19/19 frames=11/12 widgets=16/17` |
| `tabLoot` | transition | ok | `ms=0.489/32 bytes=194016/210300 api=5/5 frames=0/0 widgets=14/15` |
| `tabCurrency` | transition | ok | `ms=0.420/32 bytes=186141/191600 api=5/5 frames=0/0 widgets=14/15` |
| `tabMoney` | transition | ok | `ms=0.454/32 bytes=225120/229500 api=5/5 frames=0/0 widgets=14/15` |
| `tabReputation` | transition | ok | `ms=0.423/32 bytes=188116/189800 api=5/5 frames=0/0 widgets=14/15` |
| `tabExperience` | transition | ok | `ms=0.451/32 bytes=188895/190700 api=5/5 frames=0/0 widgets=14/15` |
| `tabHonor` | transition | ok | `ms=0.533/32 bytes=186435/188200 api=5/5 frames=0/0 widgets=14/15` |
| `tabTradeskill` | transition | ok | `ms=1.347/32 bytes=266080/272100 api=5/5 frames=0/0 widgets=14/15` |
| `tabMisc` | transition | ok | `ms=0.608/32 bytes=331616/338800 api=5/5 frames=0/0 widgets=14/15` |
| `stringSelect` | transition | ok | `ms=0.291/32 bytes=90089/92000 api=3/3 frames=0/0 widgets=9/10` |
| `categoryEnable` | repaint | ok | `ms=0.580/32 bytes=185328/191000 api=5/5 frames=0/0 widgets=14/15` |
| `formatEdit` | frame | ok | `ms=0.062/32 bytes=2936/3900 api=0/0 frames=0/0 widgets=0/0` |
| `generalFirstOpen` | open | ok | `ms=0.606/100 bytes=320247/324300 api=7/8 frames=4/5 widgets=14/15` |
| `reportList` | frame | ok | `ms=1.058/32 bytes=189972/193400 api=0/0 frames=0/0 lines=222/226 widgets=0/0` |
| `reportDiagnostics` | frame | ok | `ms=3.262/32 bytes=290493/296600 api=78/80 frames=0/0 lines=69/71 widgets=0/0` |
| `reportTest` | frame | ok | `ms=0.987/32 bytes=184696/189200 api=8/9 frames=0 lines=1/1 widgets=0` |
| `reportTestFill` | step | ok | `ms=0.421/10 bytes=163055/167200 api=827/844 steps=8/8 frames=0 lines=394/394 widgets=0` |
| `sampleQuiet` | frame | ok | `ms=0.731/32 bytes=124716/128400 api=7/8 frames=0 lines=0/0 widgets=0` |
| `sampleQuietFill` | step | ok | `ms=0.492/10 bytes=213159/218300 api=426/435 steps=8/8 frames=0 lines=395/395 widgets=0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20270101-022644`](20270101-022644/) — **this run's measurement, not its diff.** Max CCN **15** across 1949
functions, **0** of them warned on; 2 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `settings/Panel.lua` | 1171 | **Already tracked as `LAYOUT:settings/Panel.lua+tests/test_panel_categories.lua`.** Owner: Tushar Saxena, who ruled "not now" on 2026-12-31 (`docs/pre-release-checklist/attempt.json`): split after 2.3.0. 1158 at the 2.2.0 release run. Seam: the Categories page (`buildStringRow` to `buildCategoriesBody`) lifts out whole into a sibling, leaving the General page and the landing here. |
| 1000–1500 (on notice) | `tests/test_panel_categories.lua` | 1208 | **Already tracked as `LAYOUT:settings/Panel.lua+tests/test_panel_categories.lua`.** Owner: Tushar Saxena, same ruling: split after 2.3.0. 1135 at the 2.2.0 release run, past the old 1150 re-check trigger. Seam: the per-string editor cases lift out into a sibling suite. |

Left out as generated non-shipping data (`layout-§1`'s second carve-out, declared in
`Kit.layoutCap.exempt` in `tests/run.lua`, the set the cap gate reads): `GlobalStrings/GlobalStrings.lua`.

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

