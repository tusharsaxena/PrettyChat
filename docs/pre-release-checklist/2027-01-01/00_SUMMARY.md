# PrettyChat: release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0
- HEAD: 06de589 on feat/2026-12-30-pre-release
- Last tag: 2.2.0-release (2026-12-26), 67 commits since (merges left out)

Verdict: blocked by B4 alone, and only its quick half: the commit gate was not run at this HEAD. B7 and B8 are cleared by the owner's word of 2027-01-01. No question is open.

Proposed version: 2.3.0 (minor); the owner confirms it. See 03_VERSION.md

Next: run the commit gate at HEAD and this checklist again (`/dev-copilot:wow-release-checklist commit`, releasing-§4 step 1)

Blockers: 13 passed / 0 failing / 2 owed (B12, B14) / 2 n/a (B10, B11) / 1 not evaluated (B4, which blocks). Warnings raised: 3 (W1, W2, W3).
