# Candidates: LibKa0s v1.141.0 -> v1.142.0

Source: the tag's `CHANGELOG.md` block `## v1.142.0 — 2026-12-24` and its API documents
`docs/api/Callout/version-9.1.1.8-docs.md`, `docs/api/WaypointArrow/version-6.4.1-docs.md`,
`docs/api/Toast/version-6-docs.md` and `docs/api/Feed/version-6.10.9.3.4.4-docs.md`.

## Class A (delivered on the copy)

- Nothing visible. Every change sits in a major this addon does not load a surface from, and each
  new setting defaults to the old draw.

## Class B (host change required)

v1.142.0 adds opacity, sound and tag-size settings to four widgets. Pretty Chat draws none of them,
so none applies today. All four are listed and deferred to the addon's next settings coverage pass
(`/dev-copilot:wow-settings-coverage`), which would take one up only if the addon ever grows the widget:

- Callout `alpha`, `tagScale`, `fade` (Callout minor 9, CalloutSettings minor 8): no call-out here.
- WaypointArrow `alpha` (WaypointArrow minor 6, WaypointArrowSettings minor 4): no waypoint arrow here.
- Toast `d.alpha` / `SetAlpha`, `d.channel` (Toast minor 6): no toast here.
- Feed `layout.alpha` (Feed minor 6, FeedModel 10, FeedInput 4): no feed here.

## Class C (whole-module adoption)

- Callout, WaypointArrow, Toast and Feed are not consumed. A chat-line formatter has no use for them,
  so there is nothing to adopt.
