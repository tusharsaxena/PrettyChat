# 04 Execution plan

- **FF-1** `FF-1: re-vendor LibKa0s v1.134.0`: both payloads copied whole from the tag; the provenance line rolled at `CLAUDE.md:48`; the icon declaration kept and the tag's prune re-run; the Options degraded stub's `FadeRows`; `tests/test_schema.lua`'s console-show case starting from a closed console; the docs naming the bundled version (`docs/ARCHITECTURE.md`, `docs/debug.md`, `docs/module-map.md`, `docs/testing.md`); `docs/smoke-tests.md` RV-134; this bundle. The standard's three-place reference carries no version (TOC `X-Standard` URL, the bare README badge, the CLAUDE.md compliance section), so v2.133.0 moves none of them; the quirks catalogs have not changed upstream since their vendored v2.129.0 stamp.
- **FF-2** the Window tab: `defaults/Profile.lua` `window = { fade, fadeIn, fadeOut }`, the three `window.*` rows from `O.FadeRows` on General > Window (after Master controls, before Skin), `W.RegisterFade(addonName, ...)` in `OnInitialize`, characterization cases first.

Gate per commit: `ka0s-bounded luacheck .` 0/0, `ka0s-bounded lua tests/run.lua` under both `KA0S_KIT_CLIENT` profiles, the 1500-line cap (the kit's layout gate, inside the suite).
