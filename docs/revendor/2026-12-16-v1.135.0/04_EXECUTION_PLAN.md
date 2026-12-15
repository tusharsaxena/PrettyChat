# 04 Execution plan

- **R8B-RV1** `R8B-RV1: re-vendor LibKa0s v1.135.0`: both payloads copied whole from the tag; the provenance line rolled at `CLAUDE.md:48`; the icon declaration kept and the tag's prune re-run; the docs naming the bundled version (`docs/ARCHITECTURE.md`, `docs/debug.md`, `docs/module-map.md`, `docs/testing.md`); `docs/smoke-tests.md` RV-135; this bundle. The standard's three-place reference carries no version (TOC `X-Standard` URL, the bare README badge, the CLAUDE.md compliance section), so v2.134.0 moves none of them; the quirks catalogs have not changed upstream since their vendored v2.129.0 stamp (`git -C ../WowAddonStandards diff --stat v2.133.0 v2.134.0` touches no quirks file).
- **R8B-GRIP**: skipped. PrettyChat has no grip of its own.

Gate per commit: `ka0s-bounded luacheck .` 0/0, `ka0s-bounded lua tests/run.lua` under both `KA0S_KIT_CLIENT` profiles, `python3 -m pytest -q tools/seeds`, the 1500-line cap (the kit's layout gate, inside the suite).
