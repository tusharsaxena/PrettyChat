# Decisions

Decided by Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/` (`03_SPEC.md` section 4), so nothing was asked again and
no decline is filed.

| Candidate | Decision |
|---|---|
| Scale tooltip | Adopted now |
| `debugEnabled` | Not used here: no verdict host |
| Charts `valueW` | Not used here: no chart is drawn |
| ForeverDB reads | Not used here: `LibKa0s forever: no.` |

## The windows Tool window scale names

The library windows that take the scale are the ones that call `W.ApplyToolScale`. Which of them this addon opens:

| Key | Here | Evidence |
|---|---|---|
| `debugConsole` | yes | `core/DebugLogSetup.lua:211` builds it, `settings/Slash.lua:574` toggles it (`/pc debug`) |
| `copy` | yes | The console's own Copy button (`libs/LibKa0s/DebugLog.lua`, `EnsureCopyWindow`) |
| `skinPicker` | yes | `core/SkinSetup.lua:438` (`/pc skin`), and the first run |
| `export` | no | No `LibKa0s-Export-1.0` looked up in `core`, `modules` or `settings` |
| `simulator` | no | No `LibKa0s-Sim-1.0` looked up in `core`, `modules` or `settings` |
| `performance` | no | No `LibKa0s-Perf-1.0` looked up in `core`, `modules` or `settings` |
| `icon` | no | No `LibKa0s-IconBrowser-1.0` looked up in `core`, `modules` or `settings` |

No `masterScale`: this addon is frameless (`MASTER_SPEC`, `settings/Schema.lua`), so the composer leaves Master scale out. No row of the
running schema is labelled "Master scale".
