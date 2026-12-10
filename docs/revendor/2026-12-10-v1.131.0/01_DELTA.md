Delta: LibKa0s v1.130.1 -> v1.131.0

Recorded for the re-vendor commit, before the copy. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools` (tag object `503b26c7`, commit `1eb4f011`). `git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints `503b26c7... refs/tags/v1.131.0`, so the tag is pushed and this is an ordinary re-vendor, not a refresh. The run is a workflow subagent (item RV-PC of Ka0sAddonsCommonTasks `docs/2026-12-10-LIBKA0S_V1_131_REVENDOR/`) on `feat/2026-12-10-v1131-revendor`, following Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.15.0) non-interactively. The lead's adoption rule decides on the owner's behalf: adopt what the changelog names this addon as an adopter of, or what is a MUST or a *What a consumer owes* obligation; decline the rest in this bundle. The run makes no GitHub writes.

## Step 0 pre-flight

Run for this addon. Its newest single-tag bundle is `docs/revendor/2026-12-10-v1.130.1`, whose line 1 reads `Delta: LibKa0s v1.130.0 -> v1.130.1`. The provenance line before its re-vendor commit `b4da613` named v1.130.0, so the check reads `ok` and no base correction is owed. The other roster rows are other repos' business in this sweep and were not run from here.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` prints `48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1 (MIT).` before the roll.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` gives `b4da613`, whose `CLAUDE.md` names v1.130.1. The two agree.
- Payload check: `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit`, diffed against `libs/LibKa0s` and `tests/_kit` with `diff -rq --strip-trailing-cr`. The only lines are `Only in <claimed>/LibKa0s/media/icons…` (the undeclared icons the last prune removed) and `Only in <claimed>/LibKa0s/media/sounds: callout` (no `LibKa0s sounds:` line, which reads as none). The kit matches. The base is **v1.130.1**.
- Range: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` lists 8 commits (`1eb4f011` the release record, `034cfdcb` v1.131.0, `7b1687f1` and `075790de` PF-LK-02, `889da520` and `75db4188` PF-LK-04, `247cee3e` PF-LK-01, and the merge `86dfe54f` of v1.130.1). `git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s testkit` reports 4 files: `OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua` and `TooltipBlock.lua`. No tag lies between the two.

## 3b/3c Per-file minors (old = this addon, new = v1.131.0)

The claimed tag (v1.130.1) and the actual minors agree (`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua`).

The 3c loop over the tag's `LibKa0s/LibKa0s.xml` (113 files) prints a difference on four:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | `MINOR` 2 | 3 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR` 12 | 13 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR` 2 | 3 |
| `Perf.lua` | `MINOR` 17 | 18 |

Every other file keeps its v1.130.1 minor. No file is new, none is removed and none is behind, so there is no cross-major skew. No `NEEDS_*` floor rises. This matches the CHANGELOG v1.131.0 *Versions in this block* line.

## 3d Diffs

Before the copy, `diff -rq <extract>/LibKa0s libs/LibKa0s` lists the four files above as differing, plus `Only in <extract>/LibKa0s/media/icons…` and `Only in <extract>/LibKa0s/media/sounds: callout`, which are the declaration working, not a fork. `diff -rq <extract>/testkit tests/_kit` is empty: the kit stays at revision 74. Neither payload has an `Only in libs/LibKa0s` or an `Only in tests/_kit` line, so nothing is deleted.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'` finds the same ten majors as the v1.130.1 bundle: Core (`core/CoreSetup.lua:41`), DebugLog (`core/DebugLogSetup.lua:69`, `core/SkinSetup.lua:300`, `settings/Panel.lua:145`), Env (`core/EnvSetup.lua:60`), Launcher (`core/LauncherSetup.lua:99`), Lifecycle (`core/LifecycleSetup.lua:69`), Media (`core/MediaSetup.lua:42`), Skin (`core/SkinSetup.lua:79`), Options (`settings/OptionsSetup.lua:17`), Schema (`settings/Schema.lua:626`) and Slash (`settings/Schema.lua:735`, `settings/Slash.lua:164`).

Moved and consumed: **Options** only (OptionsSkinPicker 13, OptionsSkinPickerQueue 3). PrettyChat does not look up `LibKa0s-TooltipBlock-1.0` or `LibKa0s-Perf-1.0` (it ships no perf harness, under its `performance-§12` exemption, `docs/ARCHITECTURE.md:66`; `ls tests/perf.lua` fails).

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua` reads 74 on both sides. Both payloads are copied whole in one commit, so the pairing rule (kit revision 11 or newer with LibKa0s v1.9.0 or newer) holds by construction.

## 3g Contract delta

Read for Options, the one consumed major that moved. `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md` (lines 15-31) supersedes the `…8.8.12.2.1.2.5.2` document (v1.130.0 – v1.130.1): every close the player makes (close control, Escape, Apply, gear, *Apply to all*) now settles a store whose `spec.get` answers no skin (nil, `""`, not a string) on `Skin:DefaultSkin()`, written through `spec.set`, after the put-back and before `onClose`. A stored skin, an unknown key, an absent or raising `get` and `O.HideSkinPicker()` are left alone (line 28). Line 31: "A host whose `get` already answers `DefaultSkin()` for an empty store sees no change."

Bound to what this addon hands over: `NS.SkinPickerSpec()` (`core/SkinSetup.lua:334`) passes `get = NS.SkinChoice`, and `NS.SkinChoice()` (`core/SkinSetup.lua:204-206`) answers `schemaGet(SKIN_PATH) or NS.DEFAULT_SKIN`, where `NS.DEFAULT_SKIN` is `Skin:DefaultSkin()` (`core/SkinSetup.lua:89`). The `get` therefore never answers no skin, the settle never fires, and the host's `onClose` (`pickerClosed`, the one `skin.pickerSeen` write) runs exactly as before. Not a blocker.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` finds no site.

### Blockers

None.

## 3h Span

The Step 3h listing (horizon 2026-08-25) prints nothing: `vendored.txt` and `recorded.txt` both hold 81 tags, and every tag this addon vendored has a bundle. No span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` gives line 49, directly under the provenance line, kept as written: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high (12 Open Iconic names). No `LibKa0s sounds:` line, which reads as none. The tag's `docs/releasing.md` diff against v1.130.1 touches only the version table, the release list and the provenance example; the *Library-drawn icons are the host's to declare* section is unchanged, and nothing in this range draws a new catalog name. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), so the owner's in-client smoke stays the backstop.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds `tests/test_libka0s.lua:558` (info.tga), `tests/test_skin_preview.lua:223` (eye.tga) and `tests/test_mediasetup.lua:75-101`, all narrowed to declared names by earlier re-vendors. No blocker.

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds nothing: no dead stub mirror.
