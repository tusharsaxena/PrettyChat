# Performance sweep

The evidence behind the `performance-§12` no-combat-path exemption that [performance.md](./performance.md)
summarizes and the `performance-§12` row of
[`## Documented deviations`](./ARCHITECTURE.md#documented-deviations) ratifies: the committed
whole-repo sweep that proves criterion (a), and the one load-time cost that was measured and removed.
Moved here from `performance.md` so that page fits one screen (`documentation-§3`); the prose moved
verbatim. The result block below was last re-taken on 2026-12-31, on the LibKa0s v1.151.1 tree, by running the
command after the fixes of that day's audit (PC-104): forty-nine lines, the two new ones in the save box
tests' helper, `tests/save_box_bench.lua`, the rest unchanged but for moved line numbers; and once more that day, after
the settings review's changes, which moved only `settings/Panel.lua`'s three lines; and a third time, after the
debug coverage fixes (DC-1 to DC-9), which moved line numbers and nothing else. Before that it was
re-taken on 2026-12-30, on the LibKa0s v1.150.0 tree, in the pre-release docs sync: forty-seven lines, with
only `settings/Panel.lua`'s three moved. Before that it was re-taken on 2026-12-20, on the LibKa0s v1.137.0 tree, by running
the command, in PL-R-PrettyChat's docs commit (the perf, loads and windows run): the same forty-seven lines,
with line numbers moved by that run's edits and nothing added, because the stepped console fill's timer is
the library's (below). Before that it was re-taken on 2026-12-08, on the LibKa0s v1.129.0 tree, in the commit that moved the skin notice's combat retry into the library's
`O.SkinNoticeArm` (PCS-25), which takes its two call-site lines out of the block. It was taken
earlier the same day on the v1.124.1 tree in the commit that made the retry cancelable (PCS-1), and
again when PCS-22 peeled `tests/test_override.lua`'s report cases into
`tests/test_override_report.lua`, which matches nothing.

## The sweep — criterion (a), proven rather than asserted

`performance-§12` makes criterion (a) — *no `OnUpdate` handler, no repeating ticker, and no event
handler doing more than occasional work while the player is in combat* — provable only by a
**committed whole-repo sweep**. This is it. Re-run it from the repo root; it is the thing to re-run
before trusting this page.

```sh
grep -rEn 'RegisterEvent|RegisterUnitEvent|RegisterAllEvents|SetScript\("On(Update|Event)"|C_Timer|ScheduleRepeatingTimer|ScheduleTimer|NewTicker' \
  . --exclude-dir=.git --exclude-dir=libs --exclude-dir=_kit --exclude-dir=GlobalStrings \
    --exclude-dir=docs
```

`docs/` is excluded **because this page is inside it**. Without that exclusion the sweep matches its
own prose, and every edit to the page shifts the line numbers the page prints — a result that cannot
reproduce by construction, which is exactly the failure this page exists to prevent. The frozen
evidence bundles that used to be excluded by name (`audits/`, `reviews/`, `automated-tests/`) live
under `docs/` and are covered by it. The rest are the vendored payloads (`libs/`, `tests/_kit/`) and
the generated data (`GlobalStrings/`). **Nothing that ships is excluded**, and `tests/` is deliberately
still in scope.

Result, verbatim, as re-taken on 2026-12-31 — **forty-nine lines across fourteen files**, sorted
by file and line:

```
.luacheckrc:61:    "C_Timer",
core/CoreSetup.lua:54:    -- and the three one-rung Util.SafeRegisterEvent / SafeRegisterUnitEvent /
core/CoreSetup.lua:55:    -- SafeRegisterEvents bodies (tests/test_surface_parity.lua pins the set).
core/CoreSetup.lua:114:    function Util.SafeRegisterEvent(target, event, handler, rejected)
core/CoreSetup.lua:115:        local ok = pcall(target.RegisterEvent, target, event, handler)
core/CoreSetup.lua:119:    function Util.SafeRegisterUnitEvent(frame, event, rejected, unit1, unit2)
core/CoreSetup.lua:120:        local ok = pcall(frame.RegisterUnitEvent, frame, event, unit1, unit2)
core/CoreSetup.lua:124:    function Util.SafeRegisterEvents(target, events, handler, rejected)
core/CoreSetup.lua:127:            if Util.SafeRegisterEvent(target, event, handler, rejected) then n = n + 1 end
core/CoreSetup.lua:140:Util.SafeRegisterEvent     = lib.SafeRegisterEvent
core/CoreSetup.lua:141:Util.SafeRegisterUnitEvent = lib.SafeRegisterUnitEvent
core/CoreSetup.lua:142:Util.SafeRegisterEvents    = lib.SafeRegisterEvents
core/LifecycleSetup.lua:41:-- notice's combat retry (the C_Timer.NewTimer O.SkinNoticeArm arms), canceled (NS.CancelSkinNoticeRetry). There is
core/LifecycleSetup.lua:42:-- nothing else — this addon arms no AceTimer, no C_Timer ticker and no OnUpdate, it registers no message and no
core/SkinSetup.lua:392:-- hand-roll (PCS-1's C_Timer.NewTimer). A stand-down must leave nothing armed (slash-commands-§7):
modules/Override.lua:166:-- Registration goes through LibKa0s-Core's SafeRegisterEvents (bound as
modules/Override.lua:167:-- NS.Util.SafeRegisterEvents by core/CoreSetup.lua): the C_EventUtils.IsEventValid
modules/Override.lua:241:        combatWatcher:SetScript("OnEvent", onCombatEdge)
modules/Override.lua:253:    traceWatch(true, NS.Util.SafeRegisterEvents(combatWatcher, WATCH_EVENTS, nil, NS.RejectedEvents))
settings/Panel.lua:827:    -- A frame later, both are true. C_Timer.After(0, ...) is the client's own way
settings/Panel.lua:830:    if C_Timer and C_Timer.After then
settings/Panel.lua:831:        C_Timer.After(0, function() fitTree(ctx) end)
settings/Profiles.lua:148:--- redrawn a frame later (the header above says why). Without C_Timer, which a live client
settings/Profiles.lua:155:    if not (shown and C_Timer and C_Timer.After) then
settings/Profiles.lua:161:    C_Timer.After(0, redrawNextFrame)
tests/save_box_bench.lua:79:    local create, hook, after = gui.Create, env.hooksecurefunc, env.C_Timer.After
tests/save_box_bench.lua:101:    env.C_Timer.After = function(delay, fn)
tests/test_disabled.lua:28:-- arms no AceTimer, no C_Timer ticker and no OnUpdate, registers no message and no
tests/test_disabled.lua:253:-- red under: C_Timer.After retry (the one-time skin notice's combat retry was an
tests/test_disabled.lua:254:-- uncancelable C_Timer.After: it survived the stand-down, and when it fired its
tests/test_libka0s.lua:850:test("degraded SafeRegisterEvents records a rejected name and registers the rest", function()
tests/test_libka0s.lua:852:    -- (the call raises on nil), call target:RegisterEvent without the pcall (the bad
tests/test_libka0s.lua:863:    local ok, n = pcall(Util.SafeRegisterEvents, frame, events, nil, rejected)
tests/test_libka0s.lua:875:    t.eq(Util.SafeRegisterEvents(frame, events, nil, rejected), 1, "a second walk answers the same")
tests/test_libka0s.lua:877:    t.falsy(Util.SafeRegisterEvent(frame, "PLAYER_REGEN_DISABLED"), "one name answers false with no list")
tests/test_libka0s.lua:878:    t.truthy(Util.SafeRegisterUnitEvent(frame, "UNIT_HEALTH", rejected, "player"), "the unit form registers")
tests/test_libka0s.lua:879:    t.falsy(Util.SafeRegisterUnitEvent(frame, "PLAYER_REGEN_DISABLED", rejected, "player"),
tests/test_override.lua:231:-- Both names go through NS.Util.SafeRegisterEvents (LibKa0s-Core), so a name the
tests/test_override.lua:235:-- A fresh instance whose client refuses `name` at the frame's RegisterEvent and,
tests/test_override.lua:264:test("IsEventValid rejects a name without calling RegisterEvent", function()
tests/test_override.lua:276:    t.nilv(live.PLAYER_REGEN_ENABLED, "the gated name never reached RegisterEvent")
tests/test_panel_categories.lua:382:-- red under: dropping the C_Timer.After, or scheduling it per render without the
tests/test_surface_parity.lua:111:        SafeRegisterEvent     = instance.NS.Util.SafeRegisterEvent,
tests/test_surface_parity.lua:112:        SafeRegisterUnitEvent = instance.NS.Util.SafeRegisterUnitEvent,
tests/test_surface_parity.lua:113:        SafeRegisterEvents    = instance.NS.Util.SafeRegisterEvents,
tests/test_surface_parity.lua:121:                          "SafeRegisterEvent", "SafeRegisterUnitEvent", "SafeRegisterEvents" }) do
tests/wow_mock.lua:72:--  15.  frame RegisterEvent / UnregisterEvent
tests/wow_mock.lua:141:-- The EVENT methods are therefore the kit's, not this file's: `RegisterEvent`,
tests/wow_mock.lua:142:-- `UnregisterEvent`, `IsEventRegistered`, `RegisterUnitEvent` and
```

Reconciled, so a future drift is visible rather than arguable. Each group is named by file and symbol,
not by line, because the lines move between re-takes and the block above already prints them. One is a
lint declaration (`C_Timer` in `.luacheckrc`'s `read_globals`). Nineteen are the pattern names appearing
**inside comments** — `core/CoreSetup.lua`'s two above the degraded `Util.SafeRegister*` arm, the
two in the header of `core/LifecycleSetup.lua`, the one above `core/SkinSetup.lua`'s notice handle, the two above `modules/Override.lua`'s `WATCH_EVENTS`
registration, the comment above `fitTree`'s hop in `settings/Panel.lua`, the doc comment above the
redraw in `settings/Profiles.lua`, the header of `tests/test_disabled.lua` and the two `red under:`
lines of its *disabled/4b: the skin notice's combat retry is canceled at stand-down*, the comment in
`tests/test_libka0s.lua`'s *degraded SafeRegisterEvents records a rejected name and registers the
rest*, the two above `tests/test_override.lua`'s *IsEventValid rejects a name without calling
RegisterEvent*, the `red under:` line of `tests/test_panel_categories.lua`'s *the render schedules a
fit for the frame after the layout*, and the three in `tests/wow_mock.lua`'s header — which describe
the discipline rather than doing anything; the harness mock no longer defines its own `RegisterEvent`,
because the frame event methods are the kit's. Nine are `core/CoreSetup.lua`'s `SafeRegisterEvent` /
`SafeRegisterUnitEvent` / `SafeRegisterEvents` surface (the degraded arm's one-rung `Util.*` bodies,
and the three binds to `LibKa0s-Core`'s own): wrappers that subscribe nothing until a caller hands
them a frame, and the only caller is the combat watcher. Twelve are suite code that drives those
wrappers or pins the watcher (`tests/test_libka0s.lua`, `tests/test_override.lua`,
`tests/test_surface_parity.lua`); the `tests/test_libka0s.lua` lines are all the one test *degraded
SafeRegisterEvents records a rejected name and registers the rest*, so find it by that name. Two are
`tests/save_box_bench.lua`, a test helper that swaps the mock's `C_Timer.After` for a recorder; it is never
shipped. The
remaining **six are call sites in shipped code**, and they are the first three of the four sections
below: the combat watcher, one next-frame layout fit in the settings panel and the Profiles page's
next-frame redraw. The fourth, the skin notice's combat retry, is armed by the library on this addon's
behalf (`O.SkinNoticeArm`, LibKa0s v1.129.0), so its timer sits under `libs/`, which the grep excludes;
it is listed so the timer is still accounted for.

One thing the grep does *not* return, said out loud so nobody re-adds it: `combatWatcher:UnregisterAllEvents`
in `PrettyChat:SyncCombatWatch` **does not match**, because the pattern spells `RegisterAllEvents` with a
capital R and `UnregisterAllEvents` spells it lowercase. An earlier revision of this page printed that
line inside its result block; the command above cannot produce it, and a result block holding a line
its own command cannot return is worse than no result block at all. Nor does it return the settings
page's fit watcher (`settings/Panel.lua`, `ctx.__pcFitWatch`, PCS-11): its script is `OnSizeChanged`,
which fires on a layout change of a panel that combat covers, never per frame and never on a game event.

**Zero `SetScript("OnUpdate"`, zero ticker, zero repeating timer** anywhere in `core/`, `defaults/`,
`locales/`, `modules/`, `settings/` or the TOC. That is the part of the old claim that survives.
What does not survive is *"zero `C_Timer` call"*: `.luacheckrc` declares `C_Timer` in
`read_globals`, and since 2026-09-03 that declaration has had a real consumer, since 2026-09-29 two.

### The combat watcher — `modules/Override.lua`, `PrettyChat:SyncCombatWatch`

Both hits are `PrettyChat:SyncCombatWatch`, and what matters about them is *when they are reached*:

- the frame is **created lazily**, on the first write that stores `General.visibility` as `inCombat`
  or `outOfCombat`. A default install (`always`) creates no frame and registers no event, so on the
  shipped configuration this half of the sweep's runtime answer is still zero;
- both events are **unregistered** the moment the mode leaves that pair (`combatWatcher:UnregisterAllEvents`, in the same function),
  so the subscription tracks the setting rather than outliving it;
- the handler fires at the combat **boundary** — `PLAYER_REGEN_DISABLED` on entry,
  `PLAYER_REGEN_ENABLED` on exit — at most twice per fight, and never *during* one. Its whole body is
  one `ApplyStrings` pass (~170 table writes, no allocation per string) and one gated debug line.

`tests/test_override.lua` pins all three: no frame on a default load, both events registered on a
combat-scoped write, both dropped on the way back out.

### The settings panel's next-frame fit — `settings/Panel.lua`, `fitTree`

**A guarded one-shot `C_Timer.After(0, …)` on the settings-panel render path, and nothing else.** It
arrived on 2026-09-03 with the string-list revamp (`92c43f5`), after this page's sweep was last taken,
which is why the page went on asserting zero. Its disposition:

- **Where it is reached from.** `buildCategoryBody` only — the render of a Categories page inside the
  options panel. Not `OnInitialize`, not `OnEnable`, not `ApplyStrings`, not the combat watcher.
  Reaching it at all takes a player opening the settings panel and selecting a category, and
  `LibKa0s-Options-1.0`'s `OpenOptionsPanel` refuses to open under `InCombatLockdown()`, and a page
  reached from the sidebar in combat is covered and never renders
  ([ARCHITECTURE.md § Taint Notes](./ARCHITECTURE.md#taint-notes)), so no render reaches it during a
  fight.
- **What it is for.** The AceGUI `TreeGroup` cannot be sized during the render that builds it: the
  scroll frame takes its height when the page's chrome is anchored, *earlier in the same render*, and
  AceGUI has not laid the tree out yet, so there is no position to measure from. `C_Timer.After(0, …)`
  is the client's own idiom for *after this frame's layout*, and it is the pass that actually sizes
  the box. The two-pass reasoning is at [settings-panel.md](./settings-panel.md) and in-code above
  the call.
- **What it costs.** One callback, one frame later. `fitTree` reads two heights and does at most one
  `SetHeight`, behind a change guard so re-rendering the same tree does not queue a stack of resizes.
  It is guarded on `C_Timer and C_Timer.After` so the panel still loads on a client that answers
  nothing for the API.
- **Why it does not touch criterion (a).** Criterion (a) names three things: an `OnUpdate` handler, a
  repeating ticker, and an event handler doing more than occasional work while the player is in
  combat. A one-shot next-frame hop off a UI render is none of the three. Even in the one residual
  case — a panel already open when a pull starts, re-rendered mid-fight — the work is a single
  deferred layout measurement, not per-frame and not repeating, and it schedules exactly one
  callback per render rather than one per category click.

`tests/test_panel_categories.lua`'s *the render schedules a fit for the frame after the layout* pins it: the render schedules exactly one fit for the following frame, and
the case goes red if the hop is dropped or if the change guard stops holding.

### The Profiles page's next-frame redraw — `settings/Profiles.lua`, `NS.Config.RefreshProfilesPage`

**A guarded one-shot `C_Timer.After(0, …)`, queued only when a profile event lands while the
Profiles page is on screen.** It arrived on 2026-09-29 (`4f26883`). Its disposition:

- **Where it is reached from.** `NS.Config.RefreshProfilesPage` only, which `core/PrettyChat.lua`'s
  shared profile adopt path calls after an AceDB profile callback: a switch, copy or reset the player
  made. It is an AceDB callback, not a game event, and not `OnInitialize`, `OnEnable`,
  `ApplyStrings` or the combat watcher. A page that is not built or not shown queues nothing: it is
  marked and draws on its next show. `/pc profile <name>` refuses to switch in combat, and the page's
  own controls sit under the library's combat cover, so the residual case is a `/pc resetall` or a
  `/run` typed mid-fight with the page open, which queues one callback.
- **What it is for.** A change made with the page's own AceDBOptions control fires the profile event
  from inside AceConfigDialog's `ActivateControl`, which reads the control's userdata after the
  callback returns. Re-opening the page synchronously would release that control under the live
  callback (`options-ui-§11`). The hop moves the redraw to the next frame. The full reasoning is in
  the header of `settings/Profiles.lua` and in [profiles.md](./profiles.md).
- **What it costs.** One callback, one frame later, and one AceConfigDialog redraw of the page. A
  `redrawQueued` flag coalesces any number of profile events in one frame into a single callback. It
  is guarded on `C_Timer and C_Timer.After`; without them the redraw happens at once.
- **Why it does not touch criterion (a).** It is not an `OnUpdate` handler, not a repeating ticker,
  and not a game-event handler. It runs once per player-made profile change, never per frame.

`tests/test_profiles.lua`'s *Profiles: a change from the page's own control never re-opens the page
under its callback* pins it: three profile events in one frame queue one redraw, nothing
opens while the control's callback is running, and the next frame draws the page once. The case goes
red if the redraw becomes synchronous or if the one-pass guard is dropped.

### The skin notice's combat retry — `core/SkinSetup.lua`, `NS.MaybeShowSkinNotice`

**A guarded one-shot, queued only while `LibKa0s`'s skin notice answers `combat`, and canceled at
stand-down, armed by the library's `O.SkinNoticeArm` (OptionsSkinPickerQueue minor 2, LibKa0s
v1.129.0).** It arrived with the skinning rollout (the library's `O.SkinNotice`) as a `C_Timer.After`;
PCS-1 (2026-12-08) made it a `C_Timer.NewTimer` handle, because a stand-down must leave nothing armed
(`slash-commands-§7`) and an `After` cannot be canceled; PCS-25 (the same day) handed the handle to the
library, which owns the same retry for every addon that copied it. What the code does:

- **Where it is reached from.** `NS.MaybeShowSkinNotice` only, which the first-run skin picker path
  (`NS.MaybeShowSkinPicker`) calls; it builds the handle on its first ask and answers `notice.Ask()`.
  The login's ask runs from the library's idle queue, which waits out combat itself (PC-117), so in
  practice a retry is armed only by a profile event in combat.
  A stood-down addon arms nothing (the handle's `isStoodDown` reads `NS.IsStoodDown`), and
  `PrettyChat.StandDown` (`modules/Override.lua`) calls `NS.CancelSkinNoticeRetry` first, the handle's
  `Cancel`, so a retry armed before the stand-down never fires after it; one that fires stood down does
  nothing at all.
- **What it is for.** The notice is a window, and it is not shown in combat. When the library answers
  `combat`, the retry asks again 5 seconds later (the library's default `retry`) instead of dropping
  the notice.
- **What it costs.** One callback per 5 s while the notice waits on combat, and never more than one
  queued at a time (the handle holds one). Each retry is one `O.SkinNotice` call; once combat ends the
  library stops answering `combat` and no further retry is armed. The library guards it on
  `C_Timer.NewTimer`.
- **Why it does not touch criterion (a)** (the owner's ruling, 2026-11-06: not a combat path, and the
  exemption stands). It is not an `OnUpdate` handler and not a game-event handler. It does re-arm
  while combat lasts, one 5 s one-shot at a time, but only in the session in which the account's
  skin notice is still pending, and each tick is one library call that shows nothing in combat; once
  the notice is shown or recorded it never runs again.

`tests/test_disabled.lua`'s *disabled/4b: the skin notice's combat retry is canceled at stand-down*
pins it: one retry armed in combat, none live after the stand-down, and no write to
`db.global.skinNotice` when the queue is fired. `tests/test_skinsetup.lua`'s *Skin notice* cases pin
the rest: one retry for repeated asks, the retry asking again in combat and arming nothing after it,
and a stood-down ask that records a claimed notice and arms nothing.

The addon's other lifecycle hooks are the two AceAddon callbacks in [performance.md](./performance.md)'s runtime table. Both run at login, neither
repeats, and neither can be reached while the player is in combat.


### The stepped console fill — armed by `LibKa0s-Stepper-1.0`, not a combat path

Not in the grep, because both timers sit under `libs/`: the Test report's fill (the console's
`stepReports`, `core/DebugLogSetup.lua`) and the skin picker eye's quiet sample (`settings/Panel.lua`,
its own stepper), each a one-run fill of 50 console lines a frame, eight frames for the full 394-line
report (PL-R-PrettyChat STEP). It is started only by a report the player asked for or by the picker's
eye, never by a game event, and it ends on its own; it steps in combat too (`combat = "run"`), because the
console is not protected and a report asked for should not wait out a fight. Occasional work, by
criterion (a)'s own words, so the exemption stands. The stand-down cancels both (`D:CancelReport()`,
`NS.CancelSample()`), and the console's Clear drops both.

## The one load-time cost that was measured, and removed (PC-R-05)

`performance-§9` is about what an addon makes the client do at load, and this addon had exactly one
such cost worth naming: `PrettyChat.toc` eagerly loaded the 26 generated `GlobalStrings/` chunks —
1.89 MB, 22,879 entries — to populate `NS.GlobalStrings`. Its **only** reader was the settings
panel's read-only "Original" box, which now reads this client's `OnEnable` snapshot instead
(PC-R-04). Zero readers, full cost, at every login.

Measured before removal on the repo's own toolchain (`lua5.1`, mean of five cold runs; the client
runs the same Lua 5.1, so read these as the order of magnitude rather than as client figures):

| | Before | After |
|---|---|---|
| The addon's own files in the TOC (excluding `libs/`) | 43 | 17 |
| Bytes of those files parsed at load | 2.01 MB | 123 KB |
| `loadfile` over the 26 chunks | 24.3 ms | — |
| Executing the 26 chunks | 2.1 ms | — |
| **Load-time total attributable to the dump** | **26.4 ms** | **0 ms** |
| Resident Lua heap for `NS.GlobalStrings` | ~1.25 MB | 0 |
| Rebuild of one full addon instance in the harness (chunks already compiled) | 3.4 ms | 0.7 ms |

Reproduce the harness figure with `tests/loader.lua`: build N instances with and without the
`GlobalStrings/` entries in the TOC-derived file list and compare `os.clock()`. The compile figure is
`loadfile` over `GlobalStrings/GlobalStrings_0NN.lua`, cold, averaged.

Nothing about what the panel can display changed: the snapshot covers every key `NS.Defaults`
mentions, which is every key any surface draws. See [global-strings.md](./global-strings.md).

