# 05 Summary

Written 2026-12-10 by a workflow subagent on `feat/2026-12-10-side-findings`, following Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s` non-interactively.

- **Tag:** v1.130.0 -> v1.130.1. The base came from the `CLAUDE.md` provenance line, and Step 0 read `ok` for this addon. The kit moved from revision 73 to 74. **No LibStub minor moved**: all 113 files in the tag's `LibKa0s.xml` keep their v1.130.0 minors. No file was added or removed, there is no cross-major skew, and no `NEEDS_*` floor rose. After the prune the shipped `libs/LibKa0s/` is byte-identical to v1.130.0's.
- **Span bundle and base correction:** none owed. Fourteen sibling rows in Step 0 read `MISMATCH` only because their own v1.130.1 re-vendors were in progress at the same moment (01_DELTA, *Step 0 pre-flight*).
- **Free (class A):** kit revision 74's runner reads perf rows wider than five columns. It has no effect here, because there is no `tests/perf.lua` (`performance-§12` exemption) and no suite pins the kit revision.
- **Contract blocker:** none.
- **LibKa0s icons:** the line was kept as written (12 Open Iconic names). The prune removed the undeclared icons and the 362 callout sound files the copy restored, and a second run removed 0. README credits unchanged. No provenance split, no dead stub mirror, and no README provenance line to remove.
- **Adopted:** nothing. There was no new library surface to adopt.
- **Declined:** nothing, so no GitHub issue (this run makes no GitHub writes in any case).
- **Skipped or unreached:** none.
- **Gates (re-vendor commit `b4da613`):** luacheck 0/0 over 74 files. `lua tests/run.lua`: 736 passed, 0 failed, 1 skipped, and the same under `KA0S_KIT_CLIENT=forever`. Seed tests: 21 passed. The count did not move, so `docs/test-cases.md` and the README badge stay at 736.
- **Smoke owed (owner):** none new, because nothing that loads in the client changed.
