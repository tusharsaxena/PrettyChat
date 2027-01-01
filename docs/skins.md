# Skins

The look PrettyChat wears through `LibKa0s-Skin-1.0`: what the library skins on its own, and what the
host owns. Summarized in [ARCHITECTURE.md § Skins](./ARCHITECTURE.md#skins); the eight `skin.*` rows are
in [schema.md](./schema.md), and the in-client checks are the SKIN rows of
[smoke-tests.md](./smoke-tests.md).

PrettyChat wears a skin (skinning-§3; Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items
PC-01 to PC-04, and its library follow-ups `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, which re-vendored
LibKa0s v1.81.0 with nothing to delete here) through `LibKa0s-Skin-1.0`, with this addon as the **owner** `PrettyChat`. It draws
no frame of its own, so almost everything a skin changes is a library surface that follows the owner
with no host code: the settings chrome, tab strips and composed rows, the combat cover, the debug
console and its copy window, the Skin tab and the first-run picker. What is the host's:

- **The seam.** `core/SkinSetup.lua` registers the owner at file load with its read and write seams
  (`NS.SkinChoice`, `NS.WriteSkinChoice`, both through `NS.Schema`) and five owner tokens. `pc.note`
  and `pc.tipNote` are the `#aaaaaa` gray the settings notes and the list tooltip's lines drew, exact
  under Ka0s Default and following `text.muted` and `gtip.subtle` in every other skin (decisions X1,
  X2 and X12). `pc.reportLabel` and `pc.reportHead` are the `/pc test` report's green labels and gold
  category header in the debug console, `#40ff40` and `#ffd700` under Ka0s Default and following
  `sem.good` and `text.heading` in every other skin (owner ruling U-25, 2026-11-20). `pc.warn` is the
  Categories gate notice, `sem.warn`'s orange (`#ff8000`) under Ka0s Default and following `sem.warn` in
  every other skin (PC-20). With the library absent its facade answers every name from `NS.SKIN_FALLBACK`, which
  `tests/test_skinsetup.lua` holds to the library's values.
- **The choice.** Eight profile keys under `skin.*`: `source`, `skin` (a new profile's is
  `NS.DEFAULT_SKIN`, `Skin:DefaultSkin()`: WoW Forever on the Forever client, Ka0s Default on Retail;
  LibKa0s v1.94.0, skinning-§2), the Scope's `ignorePanel`
  (**Ignore settings panel**, on in a new profile, so the settings pages stay the client's) and
  `ignoreFonts`, the `font` and `texture` overrides, the **Font outline** `outline` (LibKa0s v1.82.0,
  ruling D-06 of Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`: `all`, `hud`, the default since v1.83.0, or `off`,
  stored through the same write seam as the overrides and applied with `Skin:SetOutline`), and
  `pickerSeen`. Each is a `skipRender` schema
  row on General's Skin tab, carrying `noReapply` so a skin write skips the format re-apply
  ([schema.md](schema.md#row-kinds)). `NS.ApplySkinChoice()` applies the whole stored choice after
  `AceDB:New` and first on every profile event (`core/PrettyChat.lua`).
- **What the host paints.** The settings notes (the GLOBALNAME caption and the landing page's alias
  row) read `NS.PanelEscape("pc.note")`, and the Categories gate notice, drawn only while a master gate
  is closed, reads `NS.PanelEscape("pc.warn")` (PC-20), which follows `sem.warn` and whose Ka0s Default
  copy is that token's orange: the skin's `pc.note` while the Scope
  skins the panel, and the token's Ka0s Default copy (`#aaaaaa`) while **Ignore settings panel** is
  ticked, so they stay in the client's look with the rest of the page. The list entry's GameTooltip
  lines read `pc.tipNote` and the title `gtip.value` whatever the Scope says, and the tooltip frame
  stays Blizzard's (X8). `NS.PanelEscape` is the host-side gate the library's Scope asks of a host
  that paints a settings-page surface from tokens itself (decision D-03 of the follow-ups): it reads
  the public `Skin:GetIgnore(owner)`. A token the facade does not resolve takes its `NS.SKIN_FALLBACK` copy, so
  an escape is never nil. The
  Categories `TreeGroup` and its editor widgets, and the Profiles page's AceConfigDialog tree, are
  acquired past the Options owner proxy, so `NS.SkinPaintAceTree` paints them after every build
  while the Scope skins the panel. Under Ka0s Default the TreeGroup keeps its colors and takes the
  library's flat edge (X11).
- **The `/pc test` report in the console** (owner ruling U-25 of 2026-11-20, Ka0sAddonsCommonTasks
  `docs/2026-11-20-LIBKA0S_94_97_99_100/SD_RULE.md`). The report lives in the skinned debug console,
  not in chat, so the chat-line ruling L13 does not hold its colors. `modules/Override.lua`'s
  `reportPalette` reads, when the report is written, `pc.reportLabel` for the `Name:`, `Original:`
  and `Formatted:` labels, `pc.reportHead` for the `Category:` header and `pc.note` for the gray
  `(original not available)` and `(error: ...)` lines; the header and footer carry no escape, so they
  draw the console's own `log.text`. Ka0s Default keeps the report's bytes apart from those two
  lines' white. Only a degraded load with no console sends the report to chat, and that report
  keeps `NS.Const.Color`. A line already in the console keeps the colors it was written in, as any
  message's own escapes do there; the next report reads the new skin.
- **The first-run picker** (owner ruling O3). `NS.MaybeShowSkinPicker` shows `O.SkinPicker` a few
  seconds after login and at once after every profile event, while the profile's `pickerSeen` is
  false, the addon stands up and the player is out of combat. The login ask is queued on
  `LibKa0s-Stepper-1.0`'s idle queue (`OnEnable`, `NS.FIRST_RUN_IDLE_KEY`), because the picker and the
  console it opens have no place in the login frame (`performance-§13`, PC-117); the queue waits out
  combat, so a login in combat shows the picker after the fight.
- **The picker's eye** (LibKa0s OptionsSkinPicker minor 11, `spec.preview`; the owner's answer in
  Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`, which replaces decision X6's no-eye).
  PrettyChat has no window, test mode or unlock mode, so its preview mode is `"console"`:
  `NS.SkinPreview` is the debug console filled with `/pc test`'s sample lines. `isActive` and
  `isShown` read `NS.DebugLog:IsShown()`, the state the General page's console checkbox and
  `/pc debug` move. A fresh showing with the console hidden calls `enter`, which runs
  `PrettyChat:TestToConsole(nil, true)` (the Test messages button's and `/pc test`'s act, quiet: no report
  header and no chat pointer, AD-79-PC); the eye calls `exit`
  (`NS.DebugLog:Hide()`) and `enter` again, and is lit while the console is up; every close (Apply,
  Apply to all, the gear, the close control, Escape, `NS.HideSkinPicker`) puts the console back as it
  was at the open, through the library's restore. A console the player already had open is left
  alone, and an `enter` after the eye hid it, or the restore of one, only shows it again: one sample
  per showing, never written into the player's own console. Nothing is stored, so a /reload with
  the picker up leaves the console closed. The `eye` icon is declared beside the `settings` gear. The library titles it *Choose a skin*, with the owner label on its own line above the
  dropdown (v1.81.0), and under it the Skin tab's rows (v1.83.0): Font, Texture, Font outline and the
  Scope, which preview and are written only by Apply or the gear. Its `onClose` is the one write of
  `pickerSeen`; `NS.HideSkinPicker` (the stand-down, a profile event) takes it down without writing it.
  `/pc skin` (`NS.RunSkinVerb`, the library's reserved verb `O.SkinVerb`, ruling D-16) opens the same
  window whatever `pickerSeen` says.
- **No HUD.** Nothing here has a bar, icon, glow or HUD style row, so there is no `fromSkin`
  companion and no one-time reset to the skin (owner ruling O2 has nothing to reset; PC-03 is a
  recorded exception of the rollout). For the same reason v1.81.0's HUD rulings (Ignore fonts
  reaching HUD text, a HUD face per skin) and its retired stock look under Ka0s Default reach nothing
  of this addon's.
- **No font setting** (checked for v1.82.0, ruling D-07 of Ka0sAddonsCommonTasks
  `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, item PC-01). Every font setting must carry size, color
  with a class-color option, flags with *From skin* as the default, and shadow; PrettyChat has none to
  hold to that set. Its output is chat lines in the chat frame's own font, and the one face it names,
  the debug console's JetBrains Mono (`NS.Const.FONT_MONO`), is the console's mono role, handed to
  the library and never outlined. So there are no stored flags to move onto *From skin* and no HUD size
  to scale (`S.HudFontSize`). The degraded facade still answers `FontFlags` and `HudFontSize`, so the
  facade parity holds. The Skin tab's **Font outline** (`skin.outline`, above) is the one font choice,
  and it reaches only the library's surfaces.

Left alone on purpose: chat output, the `[PC]` tag and the slash-commands-§5 palette (X7); the
`/pc test` report's markup when it goes to chat on a degraded load (D3; the console's report reads
the skin, U-25, above); the shipped and player formats
and their rendered samples (the addon's content, not chrome); the reset StaticPopups, GameTooltip's
frame, the LibDBIcon button and its tooltip; and the brand art.
