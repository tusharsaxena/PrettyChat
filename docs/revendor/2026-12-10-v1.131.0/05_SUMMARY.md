# 05 Summary

Written 2026-12-10 by a workflow subagent (RV-PC) on `feat/2026-12-10-v1131-revendor`, following Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s` non-interactively.

- **Tag:** v1.130.1 -> v1.131.0. The base came from the `CLAUDE.md` provenance line, and Step 0 read `ok` for this addon. Four minors moved: TooltipBlock 2 -> 3, OptionsSkinPicker 12 -> 13, OptionsSkinPickerQueue 2 -> 3, Perf 17 -> 18. The other 109 files keep their v1.130.1 minors. The kit stays at revision 74. No file was added or removed, there is no cross-major skew, and no `NEEDS_*` floor rose.
- **Span bundle and base correction:** none owed.
- **Free (class A):** the skin picker's close now settles an empty store on `Skin:DefaultSkin()`. PrettyChat's `get` already answers that default, so nothing changes here. The OptionsFlow stray-row report over every page and tab is clean.
- **Contract blocker:** none (01_DELTA 3g).
- **LibKa0s icons:** the line was kept as written (12 Open Iconic names). The prune removed the 362 callout sound files the copy restored and no icon beyond those the copy re-added. README credits unchanged. No provenance split, no dead stub mirror, and no README provenance line to remove.
- **Adopted:** nothing. No *What a consumer owes* item left work here (no `MODULES` pin), and the changelog names no PrettyChat adoption.
- **Declined:** TooltipBlock `perfParent` and Perf's `(no bucket fired)`, both on majors this addon does not consume. Recorded in 03_DECISIONS; no GitHub issue, by the lead's rule.
- **Skipped or unreached:** none.
- **Gates (re-vendor commit `607c5b3`):** luacheck 0/0 over 74 files. `lua tests/run.lua`: 736 passed, 0 failed, 1 skipped, and the same under `KA0S_KIT_CLIENT=forever`. Seed tests: 21 passed.
- **Smoke owed (owner):** optional. On a new profile, close the first-run skin picker without choosing and confirm the client's default skin stays applied (Ka0s Default on Retail, WoW Forever on Forever). This is expected to behave as before, because the addon's `get` already answers the default.
