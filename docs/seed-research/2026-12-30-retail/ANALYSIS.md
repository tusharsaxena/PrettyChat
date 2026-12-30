# Analysis — GlobalStrings re-validation, Retail 12.1.7.71586 (2026-12-30)

Hand-written. The second run of `/dev-copilot:wow-validate-seeds PrettyChat retail`, made in the
pre-release chain, against wago.tools product `wow`, build `12.1.7.71586`, the live Retail build on
2026-12-30. The run before it was against `12.1.5.70783` (2026-11-15).

## What was checked

- **The 94 keys `defaults/Defaults.lua` depends on.** The last run covered 79. The other 15 were added
  since then: `SKILL_RANK_UP`, `ERR_SKILL_UP_SI`, `ERR_SKILL_GAINED_S`,
  `ERR_PROFESSIONS_RECIPE_DISCOVERY_S`, `ERR_ZONE_EXPLORED` and the ten `ERR_LEARN_*_S` lines. This is
  their first check against a build. All 94 are FrameXML strings on the build, each with the same text
  as the copy, and every default is still a positional prefix of Blizzard's string. The four
  sanctioned truncations in `tests/test_defaults.lua` are still the only truncations. **0 flags, so
  nothing to rule.**
- **The copy, `GlobalStrings/GlobalStrings.lua`.** Against 12.1.7.71586:
  - **626 new keys.** Mostly new interface areas: `GAMEPAD_*` (57), `PROMPT_*` (52), `RADIAL_*` (42),
    `TOOLTIP_*` (40), `PHRASES_*` (36), `CONTEXT_*` (33). The `WOWHACK_*` event strings (43) and the
    old `OUTFITTER_*` frame (8), which 12.1.5 had dropped, are back.
  - **1 gone:** `HUD_EDIT_MODE_SETTING_MICRO_MENU_EYE_SIZE`.
  - **5 changed**, all interface text: `HOUSING_CLEANUP_MODE_TUTORIAL_TEXT` (a typo fixed),
    `HUD_EDIT_MODE_SETTING_STATUS_TACKING_BAR_SIZE` (*Size* became *Width*),
    `SOCIAL_UI_BATTLE_NET_FRIEND_TAGS_LABEL` (lost its `[%d]`) and the two
    `VIDEO_OPTIONS_COMPUTE_EFFECTS_*` lines.

  The new keys hold seven `ERR_*` messages (duels, saved players, party and raid invites, friend
  requests, a blocked action button). None is a loot, currency, reputation, XP, honor, tradeskill or
  learning line, so this build brings no new chat format string for any category.

## What was applied

`apply` regenerated the copy from `raw/GlobalStrings.csv.gz`: 25,357 entries and 25,361 lines. The
splitter re-cut it into 28 chunks of 873 or 874 lines (24,396 entries in the bare form it reads; it was
27 chunks and 23,771). The diff is exactly the delta: 631 lines added (626 new and 5 changed) and 6
removed (1 gone and 5 changed). A second `apply` changed nothing.

Follow-on edits, all mechanical: `tests/prose_waivers.lua` lists the same four British spellings of
Blizzard's against the new chunk numbers, and the line, entry and chunk counts in the docs are rolled.
The glyph guard found nothing new. No default changed and the copy is not shipped, so no smoke check
is added.

## What a later run should re-check

- **The four sanctioned truncations**, as the 2026-11-15 analysis says.
- **The 15 newer keys.** `SKILL_RANK_UP` and `ERR_SKILL_UP_SI` take a string and a number, so a build
  that reorders them would show up as `breaks`.
- **`WOWHACK_*` and `OUTFITTER_*` come and go between builds.** A large *New* or *Gone* count made of
  them is not a sign that the table is read wrongly.
