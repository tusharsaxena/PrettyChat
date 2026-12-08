# 05 — Execution plan (Ka0s Pretty Chat)

**Run date:** 2026-12-08 · **Standard:** v2.127.0 · Hand-off to the remediation engagement. Every step
names its deviation ID from `02_DEVIATIONS.md`. Before each commit, run the green gate:
- `lua tests/run.lua`
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`
- `ka0s-bounded luacheck .`
- `python3 -m pytest -q tools/seeds`

Both suite profiles go through `ka0s-bounded`.

**Standing instruction (owner, 2026-12-08):** an adoption decline gets no GitHub issue. It is recorded in
`docs/ARCHITECTURE.md` → `## External dependencies`, where the declines are already collated.

**Tally being closed:** 12 roots (High 0 · Medium 1 · Low 8 · Info 3) and 0 dependents. Nine roots need
changes (Sprints 1–3). The three Info items are handled in Sprint 4 or need nothing.

## Sprint 1 — the stand-down timer (code)

- [ ] **S1-1 (PC-107).** In `core/SkinSetup.lua`, replace the `noticeWaiting` / `C_Timer.After` retry
  with a `C_Timer.NewTimer` handle in a file local. Publish `NS.CancelSkinNoticeRetry()`.
- [ ] **S1-2 (PC-107).** Call `NS.CancelSkinNoticeRetry()` at the top of the Lifecycle `standDown` arm.
- [ ] **S1-3 (PC-107).** If the kit mock records only `C_Timer.After`, give the mock a recording
  `NewTimer`. The thin extender is `tests/wow_mock.lua`, not `tests/_kit/`.
- [ ] **S1-4 (PC-107).** Add the `tests/test_disabled.lua` retry case: arm in combat, disable, then assert
  zero timers and zero `db.global.skinNotice` writes, with a `-- red under:` comment.
- [ ] **S1-5 (PC-107).** Re-take `docs/performance-sweep.md`'s dated block. Add a line to
  `## The disabled state is total` and a re-check date to the `performance-§12` row.
- [ ] Gate green, then commit.

## Sprint 2 — the conformance suite and the pooled hook (tests and code)

- [ ] **S2-1 (PC-111).** In `tests/test_disabled.lua`, add the step-7 perf-hold-alone case for `test`:
  one line, the perf wording, no disabled-line match, zero `Schema.Set` calls.
- [ ] **S2-2 (PC-111).** In `tests/test_disabled.lua`, add the step-7 `skin`-while-disabled case: one
  refusal line, no picker, zero writes.
- [ ] **S2-3 (PC-112).** In `settings/Panel.lua`, move the `OnSizeChanged` fit from `ctx.scroll.frame`'s
  `HookScript` onto an addon-owned probe frame filling `ctx.body`. Drop `ctx.__pcTreeHooked`.
- [ ] **S2-4 (PC-112).** In `tests/test_panel_categories.lua`, assert that no `HookScript` lands on the
  pooled scroll frame and that the fit still runs on resize.
- [ ] **S2-5.** Regenerate `docs/test-cases.md` (`lua tests/run.lua --list > docs/test-cases.md`) and move
  the README `[tests]` badge in the same commit (`documentation-§1`, keep-in-sync).
- [ ] Gate green, then commit.

## Sprint 3 — documentation (one sync-docs pass, the hub edited once)

- [ ] **S3-1 (PC-108).** `docs/ARCHITECTURE.md:180`: name `db.global.skinNotice` (key, owner
  `core/SkinSetup.lua`, writer `noticeStore.set` via `O.SkinNotice`). Add it to `docs/schema.md`'s table
  and tree block.
- [ ] **S3-2 (PC-109).** `docs/ARCHITECTURE.md` `### Conditional`: add the *Not applicable* rows for
  `known-limitations.md`, `taint.md` and `forever-probes.md`. Fix the `midnight-quirks.md` trigger
  wording.
- [ ] **S3-3 (PC-110).** Remove the `options-ui-§15` register row (`:435`) and add a dated retired note
  citing PC-110.
- [ ] **S3-4 (PC-104).** Fix `tests/run.lua:109` and `:119-120`, then close issue #25. Fix
  `ARCHITECTURE.md:506` (sounds prune) and `:519` (CRLF carve-outs), and `docs/testing.md:288` (perf row).
  Replace the stale "26 chunks" at `ARCHITECTURE.md:429` and `:497-498` and `.pkgmeta:32` with a rule
  or a dated count.
- [ ] **S3-5 (PC-113).** Date, rule-ify or enumerate each undated tree count among E13's 80 candidates,
  starting with `ARCHITECTURE.md:7`, `:381`, `slash-dispatch.md:70` and `testing.md:72`.
- [ ] **S3-6 (PC-105).** Move `## Skins` into a Tier 3 `docs/skins.md` and register it in
  `### Addon-specific`. Collapse the retired-row narratives. Move the audit-history paragraph out of the
  map. Aim for about 400 lines.
- [ ] **S3-7.** Update the map's audit-history line to name `audits/2026-12-08/` (v2.127.0) as the most
  recent audit.
- [ ] Gate green (`test_doc_structure` and `test_register` read the hub), then commit.

## Sprint 4 — Info follow-through (no code)

- [ ] **S4-1 (PC-106).** Comment on issue #8 that the Profiles page superseded it, and relabel it
  `state:done`. No new issue.
- [ ] **S4-2 (PC-76).** At the next release, run the full `bash tests/_kit/run-automated-tests.sh` and
  write the release bundle. Check the band status of `tests/test_override.lua`.
- [ ] **S4-3 (PC-114).** No repo action. Pass the note to the standards owner's next harvest.

## Verification at the end

- [ ] Lint is 0/0, and both kit profiles are green. The suite count has grown by the PC-107, PC-111 and
  PC-112 cases, and the badge matches the inventory.
- [ ] `grep -n 'C_Timer.After(NOTICE_RETRY' core/SkinSetup.lua` is empty.
- [ ] `grep -n 'HookScript' settings/Panel.lua` is empty.
- [ ] `wc -l docs/ARCHITECTURE.md` is about 400 lines, and `## Documentation map` names every `.md` once.
- [ ] Re-audit with `/dev-copilot:wow-standards-audit`. Expected result: 0 Medium, and only Info carries.
