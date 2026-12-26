# PrettyChat: version proposal, 2026-12-26

Base: 2.1.0 (TOC `## Version:` at 2.1.0-release). Version: **2.1.1 (patch)**, confirmed by the owner
(00_PLAN.md of the 2026-12-26 release, "go ahead") and written by the bump commit f470087 "Release 2.1.1".

The helper still reads minor (2.2.0) from one commit, lowered after reading the diff:

- 5904be0 "README: Usage in feature sub-sections": README.md only, a restructure of existing text: none.

No defaults or slash verbs changed. settings/Panel.lua steps the picker eye's sample into the console 50
lines a frame; settings/Schema.lua changes one comment-adjacent line; modules/Override.lua adds 4 lines. No
new setting, row or verb. `proposal.flags`: none.

| Commit | Level | Reason |
|---|---|---|
| 5904be0 README: Usage in feature sub-sections | none (helper: minor) | README restructure |
| 66d56ba held items (Schema comment, SessionSummary seam row) | patch | wording |
| fe4f899 SD-FIN-10: README review | patch | wording |
| 00cb3e1, 3a5d450, 0e796a9, 1950458, a281842, 7c589bc, 2a5585c | patch | LibKa0s re-vendors (v1.137.0 to v1.142.0) |
| b139da8 diagnostics queue behind a filling report | patch | debug console |
| f84956d review fixes; 70b764f docs and smoke rows | patch | fixes |
| 3a14dd5 a string select redraws the editor pane alone | patch | performance |
| 352b8c6 Test report and picker sample fill a step a frame | patch | performance |
| 9e3d3ec README config verb and How it works title | patch | wording |
| 2837a63, 21aae8a | none | quirks restamp, test/sim bundle |
| aa3e8f7, 69e010b, ffc7427, fcb79e6, e053140, 90fae16, 8823b1f, 6098c81, 1e21d83, a57b363, b72d193, 8fb7885, 441fc4a, 8ada025, 10e5d0b, 9fd6f86, f284e13 | none | docs, tests or record only |
| f470087 Release 2.1.1 | none | the bump itself |
