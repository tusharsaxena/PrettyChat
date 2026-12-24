# Candidates: LibKa0s v1.140.1 -> v1.141.0

Source: `CHANGELOG.md` block `## v1.141.0 — 2026-12-24` and `docs/api/ForeverDB/version-11.4.3.1-docs.md`.

## Class A (delivered on the copy)

- Nothing reaches this addon: the only changes are in Forever-only files, pruned here (`forever: no`).

## Class B (host change required)

- `ForeverDB.IsToy(itemID)` (ForeverDB minor 11). Not a candidate here: Pretty Chat reformats chat
  messages and has no item-classification or toy feature; it does not consume ForeverDB at all.

## Class C (whole-module adoption)

- `LibKa0s-ForeverDB-1.0` (and ForeverDBSpots). Structurally not applicable: the addon declares
  `LibKa0s forever: no.` and has no Forever-database use. Recommendation: decline (never).
