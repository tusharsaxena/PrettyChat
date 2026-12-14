Delta: LibKa0s v1.131.1 -> v1.131.1 (span: v1.131.1)

Written 2026-12-13 by RV-PC (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`), beside `../2026-12-13-v1.132.0/`. A records-only back-fill: the one tag this addon vendored without a bundle. No code, library or kit file moved because of it.

## Listing

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)    # 2026-08-25
# the audit's walk over libs/LibKa0s and tests/_kit, plus the CLAUDE.md commits that roll the line
# -> vendored.txt (83 tags); every docs/revendor/ bundle's tags -> recorded.txt (82 tags)
grep -vxF -f recorded.txt vendored.txt
```

Output:

```
v1.131.1
```

(The full script is revendor-libka0s Step 3h.)

- v1.131.1 was vendored by `ae11af6` (RV-1311, base v1.131.0, kit revision 74): `SimPanelRender.lua` minor 7 and the provenance line, in one commit, from the hotfix sweep of 2026-12-12.
