# PrettyChat: owed before the release, 2026-12-26

## The owner, a decision

- Confirm the version: 2.1.1 proposed (patch). See 03_VERSION.md.
- W1: 10 older open smoke checks: INSTALL-8 :111 (blank), SLASH-3 :129 (pending), SLASH-5 :143 (pending), SLASH-12 :181 (blank), PANEL-26 :342 (blank), TEST-1 :580, TEST-3 :592, TEST-7 :610 (pending), FOREVER-9 :1485 (pending), SKIN-22 :1335 (not run).
- W2: 2 open enhancements (#24, #19); no medium or low bugs.

## The bump

- B4 (battery), B12 (version everywhere), B15 (test and sim re-look): `/dev-copilot:bump-version 2.1.1`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, once the bump commit is on master and pushed (releasing-§4), then a re-run of this check.
