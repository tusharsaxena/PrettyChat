# 02 Candidates

Range: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` lists 4 commits in one CHANGELOG block, v1.130.1 (SF-LIB, KC-AT-1). Sources:

- that block (LibKa0s@v1.130.1 `CHANGELOG.md`, `## v1.130.1 — 2026-12-10`), including its *What a consumer owes* line;
- `docs/api/testkit/version-74-docs.md`, the only API document new in the range (`git -C ../LibKa0s diff --stat v1.130.0 v1.130.1` touches no `docs/api/<Major>/` folder);
- no library API document, because no LibStub minor moved (01_DELTA 3c).

## Class A: reached the addon on the re-vendor alone (delivered, not offered)

- **The runner's perf suite counts and tables rows wider than five columns** (kit revision 74, `run-automated-tests.sh`). It reaches this addon on the copy. It has no effect here: PrettyChat ships no `tests/perf.lua` under its `performance-§12` exemption (`docs/ARCHITECTURE.md:66`), so the perf suite is skipped and the new predicate never runs. Per the version-74 document, a five-column table would render byte for byte as before anyway. The CHANGELOG's *What a consumer owes* line asks for the whole-folder kit re-vendor (done, `b4da613`) and a re-pin of any suite pinning `KIT_VERSION` 73. `grep -rnE 'KIT_VERSION|Kit\.VERSION' tests --include='*.lua' | grep -v _kit` finds none.

## Class B: host change required (candidates)

None. v1.130.1 adds no descriptor field, public surface, row type or seam (CHANGELOG: "No payload file changes, no major is new, and no `NEEDS_*` floor rises"; version-74 document: "no public member moves").

## Class C: whole-module adoption

None new. No major was added in the range. The majors this addon does not look up (Sim, Callout, WaypointArrow, Feed, Verdict and the rest) are settled by earlier bundles (`docs/revendor/2026-12-01-v1.124.0/02_CANDIDATES.md`, `docs/revendor/2026-12-08-v1.129.0/02_CANDIDATES.md`, `docs/revendor/2026-12-09-v1.130.0/02_CANDIDATES.md`), and none of their files changed here, so no premise moved. GitHub was not queried, because this run makes no GitHub writes.
