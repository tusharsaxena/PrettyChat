# 04 Execution plan

One commit, `RV133-PC: re-vendor LibKa0s v1.133.0`: both payloads copied whole from the tag; the provenance line rolled at `CLAUDE.md:48`; `expand` and the minimize art added to the `LibKa0s icons:` line at `CLAUDE.md:49` and the tag's prune re-run; `tests/prose_waivers.lua` waiving that catalog name's stem in `CLAUDE.md` only; the README's `## Credits` naming the new marks; the docs naming the bundled version (`docs/ARCHITECTURE.md`, `docs/debug.md` with the console's new title bar and its API document link, `docs/module-map.md`, `docs/testing.md` with the waiver); `docs/smoke-tests.md` (RV-133 new, the index row, the owed paragraph); and this bundle.

Gate: `ka0s-bounded luacheck .` 0/0, `ka0s-bounded lua tests/run.lua` under both `KA0S_KIT_CLIENT` profiles, and the 1500-line cap (the kit's layout gate, inside the suite). Line endings follow `git check-attr eol`.
