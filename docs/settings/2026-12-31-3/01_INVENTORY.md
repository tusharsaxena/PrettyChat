# Settings review 2026-12-31, third run: inventory

- **Addon:** Ka0s Pretty Chat 2.2.0 (`PrettyChat.toc`), branch `feat/2026-12-30-pre-release`, read at `b7c3297`.
- **Vendored LibKa0s:** v1.152.0 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.154.0
- **Standard's source:** the sibling checkout `../WowAddonStandards`, clean, at `e0d5927`, equal to `origin/master`.
- **Clients:** `retail+forever`.
- **Follows:** `docs/settings/2026-12-31-2/`, which is closed. Its inventory is the start of this one: only what the
  commits after `98ab220` can affect was read again, and everything not named here stands as written there.
- **How it was read:** from `git diff 98ab220 b7c3297`. No file under `settings/`, `modules/`, `defaults/`, `locales/`
  or `libs/` differs, so the rows were not listed again.
- **Requests:** open issues #2, #19, #24, #3 and #6, as before.

## What changed since the last inventory

| Change | Commit | What a player meets | Read again |
|---|---|---|---|
| The login's queued picker job returns at once while the addon is off (PC-120) | `b7c3297` | the one-time skin notice may show once more in a later session, if it was claimed while this addon was off | the first-run picker and its register row |

`core/PrettyChat.lua` is the only addon code file that changed. The rest is tests, docs and the README.

## Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua --jobs 4` | 820 passed, 0 failed, 1 skipped | 820 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 77 files | the same run |
| `lua tests/perf.lua` | 19 checks, 0 over | 19 checks, 0 over |

## The renderer's rules

Unchanged: the vendored library is the same.

## Density (options-ui-§34) and the two-line floor (options-ui-§13)

Unchanged.

## Settings rows

Unchanged: the same 212 rows on both clients.

## Elements and knobs that changed

| Element | Knob | Mark | Where |
|---|---|---|---|
| First-run skin picker | when it opens | `F`, and the row still reads true: once per profile, a few seconds after login | `core/PrettyChat.lua`: `askFirstRunPicker` |

A disabled addon showed no picker before this change either. The profile-event route and `/pc skin` are untouched.
