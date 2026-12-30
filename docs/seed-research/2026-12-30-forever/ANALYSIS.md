# Analysis — GlobalStrings re-validation, WoW Forever 1.60.1.71619 (2026-12-30)

Hand-written. The second run of `/dev-copilot:wow-validate-seeds PrettyChat forever`, made in the
pre-release chain, against wago.tools product `wowf`, build `1.60.1.71619`, the live WoW Forever build on
2026-12-30. The run before it was against `1.60.1.70938` (2026-11-15). The Retail run of the same day
came first, so the reference copy is Retail 12.1.7.71586.

## What was checked

- **All 94 keys `defaults/Defaults.lua` depends on are FrameXML strings on the Forever build**, each with
  text identical to the Retail copy's. 15 of them were added after the last run and are checked here
  for the first time. Every default's conversion sequence holds on Forever unchanged.
- **0 flags, so nothing to rule.**

Between the two Forever builds the whole table moved by 4 new keys (`COD_DISABLED`, `PREFER_TCP`,
`OPTION_TOOLTIP_PREFER_TCP`, `SPELL_FAILED_CUSTOM_ERROR_6017`) and 3 reworded health tooltips
(`STAT_HEALTH_TOOLTIP`, `STAT_HEALTH_PET_TOOLTIP`, `STAT_WARLOCK_HEALTH_PET_TOOLTIP`). None is a chat
line this addon covers. The table has 25,949 FrameXML rows.

## What was applied

Nothing is written for Forever, which has no copy. `docs/ARCHITECTURE.md`'s measurement now names this
bundle. It also said that none of the keys is a Warband string. `ERR_LEARN_WARBAND_SCENE_S`, added since,
is one, so the sentence now says so. Forever defines it with Retail's text.

## What a later run should re-check

- **The reopen trigger**: a dependent key `gone` or `reworded` on Forever, as the 2026-11-15 analysis says.
- **The strings for Retail features** (`ERR_LEARN_WARBAND_SCENE_S`, `ERR_LEARN_TRANSMOG_S`,
  `ERR_LEARN_HEIRLOOM_S`). Being in the table does not show that Forever ever prints them. They are the
  likeliest to go, and going is harmless (PC-R-07).
