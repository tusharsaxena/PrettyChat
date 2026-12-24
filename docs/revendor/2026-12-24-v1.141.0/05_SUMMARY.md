# Summary: LibKa0s v1.140.1 -> v1.141.0

- Base v1.140.1 (provenance line), new v1.141.0 (pushed tag, `93ce128f`). Minors: ForeverDB 10 -> 11,
  ForeverDBSpots new at 1; every other file unchanged; kit revision 81 unchanged.
- No span bundle, no base correction, no refresh file.
- Delivered for free: nothing (all changes are Forever-only files, pruned under `forever: no`). The
  shipped payload is byte-identical to v1.140.1's; only the provenance line moved.
- Contract blockers: none.
- Declarations kept: icons line unchanged (14 names), `LibKa0s forever: no.`; prune removed the eight
  Forever-only files (incl. the new ForeverDBSpots.lua and LibKa0sForever.xml); TOC has no
  LibKa0sForever.xml line (none needed). No provenance split; README credits unchanged; no dead stub
  mirrors.
- Adopted: nothing. Declined (recommended, not filed here): ForeverDB.IsToy / ForeverDBSpots, no consumer.
- Gate: see the PRR-LK commit message.
