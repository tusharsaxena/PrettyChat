# PrettyChat: version proposal, 2026-12-31

Base: 2.2.0 (the TOC at 2.2.0-release). Proposed: **2.3.0 (minor)**. The owner confirms it.

Set by ba052b9 "RV-PC: re-vendor LibKa0s v1.148.0 and add Tool window scale". It adds a setting, `window.toolScale`, with its
own row on the Window tab. The diff agrees: no setting or slash verb was removed or renamed and the schema
did not change, so nothing asks for a major version. No level was raised or lowered. `proposal.flags`: none.

| Commit | Level | Reason (the helper's) |
|---|---|---|
| cd9f65c Tests 2.3.0: green trial, one question on two long files | none | touches only paths .pkgmeta ignores |
| 521744e README check 2026-12-30: one question, no README change | none | touches only paths .pkgmeta ignores |
| 354013c PC-115: name docs/pre-release-checklist/ in the documentation map | none | touches only paths .pkgmeta ignores |
| f7a5d9c Docs: sync with the code before the release (2026-12-30) | none | touches only paths .pkgmeta ignores |
| 6220796 Test and sim data re-look 2026-12-30: one gap closed, one question | none | touches only paths .pkgmeta ignores |
| 03e7404 TS-1: names and sums of money preview in the format's own color | patch | player files changed, nothing new named |
| 193edd6 docs(debug): debug coverage bundle, 2026-12-30, ten findings awaiting rulings | none | touches only paths .pkgmeta ignores |
| a5d383f Seeds (forever): GlobalStrings re-validated against 1.60.1.71619 (2026-12-30) | none | touches only paths .pkgmeta ignores |
| 05a55d6 Seeds (retail): GlobalStrings re-validated against 12.1.7.71586 (2026-12-30) | none | touches only paths .pkgmeta ignores |
| 5f5f839 Settings review 2026-12-30: inventory, findings and proposal | none | touches only paths .pkgmeta ignores |
| 6005197 Audit 2026-12-30: standard v2.153.1, 5 deviations, none above Low | none | touches only paths .pkgmeta ignores |
| eb6d8ed Re-vendor LibKa0s v1.150.0 | none | touches only paths .pkgmeta ignores |
| 8fb3293 Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | none | touches only paths .pkgmeta ignores |
| da6ca18 R2-PC: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| f02781f Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| ba052b9 RV-PC: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | adds default key(s) toolScale |
| f0978d2 Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 879b53a Re-vendor LibKa0s v1.145.0: no change in game | patch | reads as a fix, re-vendor or wording change |
| 266962d Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| b193c14 Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| 0160e8a Showcase: render the deck | none | touches only paths .pkgmeta ignores |
| 2b47592 Re-vendor LibKa0s v1.143.0: no visible change | patch | reads as a fix, re-vendor or wording change |

## Drafted highlights for 2.3.0

Drafted by Claude in the version step, not the owner's words. They went through the de-AI pass there.

- Added **Tool window scale** to the General page's **Window** tab. It sets the size of the debug console, its copy window and the skin picker, from half to double<br>- Fixed the Preview, `/pc test` and the skin picker's sample showing names and sums of money in an item link's green. They now take the color your wording sets<br>- Tooltips on many of the General page's settings now give the default value

They cover what is committed today. The second note describes the samples only; TEST-17, which compares them with live chat, has no
result yet.

Perf sentence: none. `tests/perf.lua` ships, and perf passed in the trial (19 of 19 frame budgets). The 2.3.0 battery's manifest
decides.
