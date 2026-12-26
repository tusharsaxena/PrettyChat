# PrettyChat: pre-release check, 2026-12-26

- Standard: v2.142.0
- HEAD: 5eec0c0 on master
- Last tag: 2.1.0-release (2026-12-17), 47 commits since
- Run as `/dev-copilot:bump-version` Step 0b with `interface=120107` (owner-confirmed); B4 owed to Step 2, B12 to Step 4, B15 to Step 1b, B14 to after the bump

Verdict: ready

Proposed version: 2.1.1 (patch; the helper read minor from 5904be0, lowered: README-only), the owner confirms it

Next: `/dev-copilot:bump-version 2.1.1` (releasing-§4 step 4), then the merge and push of the bump on the owner's ask, then `/dev-copilot:wow-update-curseforge-project apply` (clears B14) and a re-run of this check.

Blockers: 10 passed / 0 blocking / 4 owed (B4, B12, B14, B15) / 2 n/a (B10, B11) / 0 not evaluated. Warnings raised: 2 (W1, W2).
