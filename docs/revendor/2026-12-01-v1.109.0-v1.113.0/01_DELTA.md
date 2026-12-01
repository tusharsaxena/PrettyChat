Delta: LibKa0s v1.109.0 -> v1.113.0 (span: v1.109.0 v1.112.0 v1.113.0)

Written 2026-12-01 by RV124-PC, beside `../2026-12-01-v1.124.0/`. A records-only back-fill: the three tags this addon vendored without a bundle. No code, library or kit file moved because of it.

## Listing

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)    # 2026-08-25
# the audit's walk over libs/LibKa0s and tests/_kit, plus the CLAUDE.md commits that roll the line
# -> vendored.txt; every docs/revendor/ bundle's tags -> recorded.txt
grep -vxF -f recorded.txt vendored.txt
```

Output:

```
v1.109.0
v1.112.0
v1.113.0
```

(The full script is revendor-libka0s Step 3h.)

- v1.109.0 was vendored by `51cbc9e` (FU-RV-PC, base v1.108.0, kit revision 59).
- v1.112.0 was vendored by `b0628d2` (FB-PC-01, base v1.109.0, kit revision 60).
- v1.113.0 was vendored by `dd470e7` (FB2-PC-01, base v1.112.0, kit revision 60), and re-cut by `27db05f` (FB2-PC-02).
