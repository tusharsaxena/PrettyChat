# PrettyChat: version proposal, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

Base: 2.2.0 (the TOC at 2.2.0-release). Proposed: **2.3.0 (minor)**. The owner confirms it.

Set by ba052b9 "RV-PC: re-vendor LibKa0s v1.148.0 and add Tool window scale". It adds a setting, `window.toolScale`, with its
own row on the Window tab. No setting or slash verb was removed or renamed and the schema did not change, so nothing asks for a
major version. `proposal.flags`: none.

The helper also ranked aa33b57 and aedc352 as minor. Against 2.2.0 they cancel out: one added a save box to New, the other took it
away. Neither sets the level.

| Commit | Level | Reason |
|---|---|---|
| a1289d6 Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 06de589 Smoke tests: the open release checks passed, the owner's word 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 382c0b5 Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 40bcb5f Record automated tests 20270101-022644 for 2.3.0 | none | touches only paths .pkgmeta ignores |
| b2939a0 SD-FIN-13: The smoke table's skin row runs STATE-9 too | none | touches only paths .pkgmeta ignores |
| d2e9c22 docs(test-sim): test and sim re-look, 2026-12-31, third run | none | touches only paths .pkgmeta ignores |
| cdc54dd Debug coverage 2026-12-31, third run: the PC-120 fix leaves no gap | none | touches only paths .pkgmeta ignores |
| fdce0b5 Settings review 2026-12-31, third run: PC-120 re-read, nothing to rule | none | touches only paths .pkgmeta ignores |
| b7c3297 PC-120: the login's queued picker job does nothing on a disabled addon | patch | player files changed, nothing new named |
| d0c1906 Pre-release: the owner's answers to the last list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 32bf067 SD-FIN-12: Bring the docs in line with the plain New box | none | touches only paths .pkgmeta ignores |
| 796a8c0 docs(test-sim): test and sim re-look, 2026-12-31, second run | none | touches only paths .pkgmeta ignores |
| ae4b826 TS-1: a case pins the Preview while New holds text not yet stored | none | touches only paths .pkgmeta ignores |
| caffd11 docs(debug): debug coverage bundle, 2026-12-31, second run, nothing to fix | none | touches only paths .pkgmeta ignores |
| 98ab220 Settings review 2026-12-31, second run: standard v2.154.0, nothing to rule | none | touches only paths .pkgmeta ignores |
| 0fa5267 PC-119: README says how a wording is stored and when the Preview shows it | patch | reads as a fix, re-vendor or wording change |
| ec3c9a9 Audit 2026-12-31, second run: standard v2.154.0, 3 deviations, one Medium | none | touches only paths .pkgmeta ignores |
| a0683b2 Docs: quirks catalogs restamped to standard v2.154.0 | none | touches only paths .pkgmeta ignores |
| a302007 Pre-release: the owner's answers to the second list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| aedc352 SB-SET: New is a plain settings box again; LibKa0s v1.152.0 | minor, lowered to patch | it puts the plain New box back, as in 2.2.0, and re-vendors LibKa0s |
| 73c528a README: say where Tool window scale is | patch | player files changed, nothing new named |
| fa661b5 SD-FIN-11: Bring the docs in line with the audit, settings and debug fixes | none | touches only paths .pkgmeta ignores |
| 3d295fa Test and sim mode re-look 2026-12-31: one missing assertion, nothing left | none | touches only paths .pkgmeta ignores |
| e542a6e Test and sim data TS-1: unsaved text in New leaves the Preview alone | none | touches only paths .pkgmeta ignores |
| 59c3d66 docs(debug): debug coverage bundle, 2026-12-31, nothing to fix | none | touches only paths .pkgmeta ignores |
| 935fe4e DC-3: The stand-down's comment says where the counts are logged now | patch | player files changed, nothing new named |
| 51f3cd6 DC-9: A login's held skin picker keeps the end of its wait; close the 2026-12-30 plan | patch | player files changed, nothing new named |
| 938802e DC-1 to DC-10: The debug log says what happened to the messages, and why | patch | player files changed, nothing new named |
| add08ee Settings review 2026-12-31: nothing left to rule; the 2026-12-30 review is closed | none | touches only paths .pkgmeta ignores |
| eec0e75 Settings D-4: the Misc tab reads Discoveries; paths and commands keep Misc | patch | player files changed, nothing new named |
| 5ff385b Settings D-3: the category tabs' tooltips, and Enable grays with the addon | patch | player files changed, nothing new named |
| efe0607 Settings D-2: Test messages and General visibility say what they do here | patch | player files changed, nothing new named |
| 66ad617 Settings D-1: the fixed-by-design register, nine rows | none | touches only paths .pkgmeta ignores |
| 8577af8 PC-104: correct the stale comments and re-take the performance sweep | patch | player files changed, nothing new named |
| 75fb7f5 SIM:2026-12-30:TS-2: the Test report says when General visibility holds messages back | patch | player files changed, nothing new named |
| acf7f64 PC-116: disabled/5 and disabled/8 assert what their steps say | none | touches only paths .pkgmeta ignores |
| 2516769 PC-117: show the first-run skin picker after login, not in the login frame | patch | player files changed, nothing new named |
| 46251d6 Audit 2026-12-31: name only the audited standard on a Standard line | none | touches only paths .pkgmeta ignores |
| daf17e5 Audit 2026-12-31: standard v2.153.1, 5 deviations, none above Low | none | touches only paths .pkgmeta ignores |
| 29fd129 Re-vendor LibKa0s v1.151.1 | patch | reads as a fix, re-vendor or wording change |
| aa33b57 SB-PC-02: the New format box stores on Enter or Save and shows whether it did | minor, lowered to none | the save box it added was taken out again by aedc352 |
| 0ecc439 SB-PC-01: re-vendor LibKa0s v1.151.0 | patch | reads as a fix, re-vendor or wording change |
| 870c343 Pre-release: LibKa0s findings filed upstream | none | touches only paths .pkgmeta ignores |
| 86e90d8 Pre-release: the owner's answers of 2026-12-31 | none | touches only paths .pkgmeta ignores |
| e821d3d Release checklist 2026-12-31: retitle the drafted notes | none | touches only paths .pkgmeta ignores |
| 23c41d7 Record release checklist 2026-12-31 | none | touches only paths .pkgmeta ignores |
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

- Added **Tool window scale** to the General page's **Window** tab. It sets the size of the debug console, its copy window and the skin picker, from half to double<br>- Fixed the Preview, `/pc test` and the skin picker's sample showing names and sums of money in an item link's green. They now take the color your wording sets<br>- On a first login the skin picker opens a few seconds after you load in, or once the fight is over if you log in during combat<br>- The **Misc** tab on the Categories page is now called **Discoveries**. Commands still use `Misc`<br>- `/pc test` says when General visibility is keeping messages from being rewritten, and `/pc diagnostics` shows the text another addon has put over one of PrettyChat's messages

The changes the notes describe have cleared smoke checks: PANEL-33, TEST-17, SKIN-36, PANEL-40, TEST-18 and DIAG-38.

Perf sentence: none. `perf` ran and passed in the 2.3.0 battery, 19 of 19 frame budgets.
