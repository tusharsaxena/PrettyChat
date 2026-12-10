# 04 Execution plan

Nothing was adopted, so there is no candidate commit to plan. The run made two commits:

1. **`b4da613`** (`SF-RV: Re-vendor LibKa0s v1.130.1 and kit revision 74`): both payloads copied whole from the tag, the prune, the provenance roll at `CLAUDE.md:48`, the docs that name the bundled version as current, and `01_DELTA.md`.
2. **This bundle's completion**: `02_CANDIDATES.md` to `05_SUMMARY.md`, documentation only.

Each commit is gated by `ka0s-bounded luacheck .` at 0/0, `ka0s-bounded lua tests/run.lua` green under both `KA0S_KIT_CLIENT` profiles, `python3 -m pytest -q tools/seeds`, the 1500-line cap (the kit's `test_layout_cap`, inside the suite), and `docs/test-cases.md` plus the README badge wherever the count moves. The count does not move here. Line endings follow `git check-attr eol`: CRLF, except the kit's `run-automated-tests.sh`, which is LF.
