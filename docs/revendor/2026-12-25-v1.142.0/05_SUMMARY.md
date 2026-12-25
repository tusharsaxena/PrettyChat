# Summary: LibKa0s v1.141.0 -> v1.142.0

- Base v1.141.0 (provenance line), new v1.142.0 (pushed tag, `5c3c73b7`). Minors moved: Callout 8 -> 9,
  CalloutSettings 7 -> 8, Feed 5 -> 6, FeedInput 3 -> 4, FeedModel 9 -> 10, Toast 5 -> 6,
  WaypointArrow 5 -> 6, WaypointArrowSettings 3 -> 4. Every other file is unchanged, and the kit
  revision stays at 81.
- No span bundle, no base correction, no refresh file.
- Delivered for free: nothing visible. The eight moved files are not consumed here.
- Contract blockers: none.
- Declarations kept: the icons line is unchanged (14 names) and `LibKa0s forever: no.` stays. The
  prune removed the 362 undeclared icon and sound files and the eight Forever-only files. The TOC has
  no LibKa0sForever.xml line, and needs none. No provenance split, no change to the README credits
  (Open Iconic only) and no dead stub mirrors.
- Adopted: nothing. Deferred to the next settings coverage pass: the opacity, sound and tag-size
  settings for the call-out, waypoint arrow, toast and feed. None is drawn by this addon, and no
  issue is filed.
- Gate: see the PRR2-LK commit message.
