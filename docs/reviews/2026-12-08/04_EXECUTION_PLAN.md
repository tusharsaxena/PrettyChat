# 04 — Execution plan (PrettyChat, review of 2026-12-08)

Branch: `feat/2026-12-08-collection-sweep` (versioning-git). Nothing is merged, tagged or pushed without the owner's go-ahead.

## Milestone 1: High fixes (exit: C-01 and C-02 green headless, SMK-001 and SMK-002 recorded)

| Task | Role | Implements | Files |
|---|---|---|---|
| T-1 | security-fixer | F-001 / C-01 | `settings/Panel.lua`, `tests/test_panel.lua`, `docs/ARCHITECTURE.md` (Taint Notes) |
| T-2 | refactorer + test-author | F-002, F-003 / C-02 | `settings/Schema.lua`, `locales/enUS.lua`, `tests/test_schema.lua`, `docs/test-cases.md` (regenerated), `README.md` (badge) |

**Checkpoint 1:** a human runs SMK-001 and SMK-002 in the client.

## Milestone 2: Medium fixes (exit: C-03 and C-04 green, docs inventories corrected)

| Task | Role | Implements | Files |
|---|---|---|---|
| T-3 | refactorer | F-004 / C-03 | `core/Database.lua`, the migration test file |
| T-4 | refactorer + docs | F-005 / C-04 | `core/SkinSetup.lua`, `modules/Override.lua`, `core/LifecycleSetup.lua`, `core/PrettyChat.lua`, `docs/ARCHITECTURE.md`, `tests/test_disabled.lua` |

**Checkpoint 2:** SMK-003.

## Milestone 3: Low hygiene (exit: C-05 to C-09 checks pass)

| Task | Role | Implements | Files |
|---|---|---|---|
| T-5 | docs | F-006, F-010, F-011 / C-05 | `settings/Slash.lua` (comments), `docs/slash-dispatch.md`, `core/LauncherSetup.lua` (comments), `settings/Schema.lua:787`, `docs/ARCHITECTURE.md:490` |
| T-6 | test-author | F-007 / C-06 | `tests/test_launcher_skin_entry.lua` |
| T-7 | refactorer | F-008 / C-07 | `modules/Override.lua`, `settings/Slash.lua`, `locales/enUS.lua` |
| T-8 | refactorer | F-009, F-012 / C-08 | `core/Constants.lua`, `core/DebugLogSetup.lua`, `core/LauncherSetup.lua`, `core/SkinSetup.lua`, `settings/OptionsSetup.lua`, `settings/Slash.lua`, `settings/Schema.lua` |
| T-9 | refactorer | F-013 / C-09 | `settings/Slash.lua`, `modules/Override.lua` |

## Milestone 4 (optional, cross-repo): U-1 library notice retry

- Hand off to the LibKa0s repo. Exit: a LibKa0s release, followed by a separate re-vendor commit here.
- A decline is recorded in this addon's documentation, not filed as an issue (owner's instruction, 2026-12-08).

## Concurrency map

- **Serialize:**
  - `settings/Schema.lua`: T-2, T-5, T-8.
  - `settings/Slash.lua`: T-5, T-7, T-8, T-9.
  - `modules/Override.lua`: T-4, T-7, T-9.
  - `core/SkinSetup.lua`: T-4, T-8.
  - `core/LauncherSetup.lua`: T-5, T-8.
  - `docs/ARCHITECTURE.md`: T-1, T-4, T-5.
  - `locales/enUS.lua`: T-2, T-7.
- **Parallelizable:** T-1 alongside T-3 and T-6. T-3 alongside T-6.
- Every task that moves the test count regenerates `docs/test-cases.md` and the badge in its own commit (testing-§5). Run them sequentially to avoid inventory merge conflicts.

## Commit strategy

One commit per task, each passing `luacheck` and both suite profiles (testing-§4):

1. `fix(panel): register reset popups on first use, not at load (PC-R F-001)`
2. `fix(schema): refuse a format string.format cannot render (F-002, F-003)`
3. `fix(db): prune orphans only after a complete migration walk (F-004)`
4. `fix(skin): disarm the notice combat retry on stand-down (F-005)`
5. `docs: gated verbs, launcher comments, size band (F-006, F-010, F-011)`
6. `test(launcher): drive the skin entry behaviorally (F-007)`
7. `i18n: route test-report and usage strings through L (F-008)`
8. `refactor: one brand constant, env addon name, drop NS.addon (F-009, F-012)`
9. `fix(slash): resetall reports what it reset (F-013)`
