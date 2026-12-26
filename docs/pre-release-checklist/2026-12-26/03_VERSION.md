# PrettyChat: version proposal, 2026-12-26

Base: 2.1.0 (TOC `## Version:` at 2.1.0-release). Version: **2.2.0 (minor)**.

**The owner ruled 2.2.0 for every addon** (2026-12-26, after the first bumps were pushed and synced: "for all
of the addons, make them a minor version increase - so they should all be on 2.2.0 now";
Ka0sAddonsCommonTasks/docs/2026-12-26-RELEASE/00_PLAN.md, *Later rulings*). The re-version commit cf4b9c7
"Release 2.2.0" wrote it over the first bump's 2.1.1 (f470087), with a fresh `--release 2.2.0` battery. No
`2.1.1-release` tag was ever created.

releasing-§3's own reading differs. The helper proposes minor (2.2.0) from one commit, but the diff reads
patch, which is what the first bump took:

- 5904be0 "README: Usage in feature sub-sections": README.md only, a restructure of existing text: none.

No defaults or slash verbs changed. settings/Panel.lua steps the picker eye's sample into the console 50
lines a frame; settings/Schema.lua changes one comment-adjacent line; modules/Override.lua adds 4 lines. No
new setting, row or verb. `proposal.flags`: none. The owner's ruling, not the commit reading, sets 2.2.0.

| Commit | Level | Reason |
|---|---|---|
| cf4b9c7 Release 2.2.0 | none | the re-version to the owner's 2.2.0 |
| ddeeee2 REL: pre-release record after the bump and the CurseForge sync | none | record only |
| f470087 Release 2.1.1 | none | the first bump |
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
