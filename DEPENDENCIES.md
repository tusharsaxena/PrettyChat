# Dependencies — Ka0s Pretty Chat

Everything you need installed to build, run, test or release this addon, with the evidence for each
entry and a WSL2 / Ubuntu install command that actually works. Per `documentation-§7` of the
[Ka0s WoW Addon Standard](https://github.com/tusharsaxena/WowAddonStandards).

This file answers **what to install**. [`docs/testing.md`](./docs/testing.md) answers **how to
verify**; neither repeats the other.

Every entry below names *what needs it* and *how that is known* — a file and line, a script's
import, or a documented command. Nothing here is listed because it seemed likely.

---

## 1. Runtime (in-game) — what a player needs

**World of Warcraft, Retail or WoW Forever, and nothing else.** One codebase serves both clients.

| Requirement | Version | Evidence |
|---|---|---|
| World of Warcraft, Retail or WoW Forever | Interface `120107` (Midnight 12.1.7) and `16001` (Forever 1.60.1) | `PrettyChat.toc` — `## Interface: 120107, 16001`, Retail's number first and Forever's second (toc-file-§3) |

Every library the addon uses is **vendored and committed** under `libs/` and listed in the TOC's
`# Libraries` section, so a player installs no library packs:

- `LibStub`, `CallbackHandler-1.0`, `AceAddon-3.0`, `AceDB-3.0`, `AceConsole-3.0`, `AceGUI-3.0`,
  `LibDataBroker-1.1`, `LibDBIcon-1.0`, and the Ka0s umbrella `LibKa0s` (vendored whole from the
  sibling `../LibKa0s` checkout).
- `AceConfig-3.0` (with its `AceConfigRegistry-3.0`, `AceConfigCmd-3.0` and `AceConfigDialog-3.0`
  parts) and `AceDBOptions-3.0` serve the **Profiles page** and nothing else (`options-ui-§3`,
  `settings/Profiles.lua`). They are the same Ace3 release as the rest of the Ace libraries here
  (AceConfig-3.0 minor 3, AceDBOptions-3.0 minor 17). `settings/Profiles.lua` resolves all four it
  needs with `LibStub(…, true)`, so an install missing any of them loses that page and nothing else.
  Ace3: WoWUIDev/Ace3@ac3d1225 (untagged master; LibKa0s#76).
- The broker pair is the **launcher's** (`launcher-§1`), not LibKa0s's: `core/LauncherSetup.lua`
  builds one LibDataBroker object and hands it to LibDBIcon, so the minimap button and any broker
  display draw from the same object. `LibKa0s-Launcher-1.0` resolves both with `LibStub(…, true)`
  at `Register` time and degrades by name, so an install missing either one loads and says so
  rather than raising.

**Large data: none.** PrettyChat loads no LoadOnDemand addon and reads neither ForeverDB nor QuestieDB
(`performance-§14`); the 3.8 MB `GlobalStrings/` dump is a build artifact the TOC does not load and the
package does not ship ([docs/global-strings.md](docs/global-strings.md)). The kit's
`test_foreverdb_loads` gate runs in the suite and passes by finding no load.

The TOC's `## OptionalDeps: Ace3, LibStub, CallbackHandler-1.0, LibSharedMedia-3.0, LibDataBroker-1.1, LibDBIcon-1.0, EllesmereUI` is a **load-order
hint**, not an install requirement: if a standalone Ace3 is present it loads first, and if it is not,
the vendored copies serve. There is no `## Dependencies` line, and there is nothing for a player to
install alongside this addon.

The monospace console font (JetBrains Mono, OFL) is a **bundled asset**, not a dependency — but it
is no longer bundled *here*. It ships inside the vendored LibKa0s payload at
`libs/LibKa0s/media/fonts/JetBrainsMono-Regular.ttf`, with its license beside it as
`JetBrainsMono-OFL.txt`, and `core/MediaSetup.lua` resolves the path that `core/Constants.lua`'s
`Const.FONT_MONO` hands to the console. This repo's own `media/fonts/` is gone: six Ka0s addons
shipping the same bytes under six folders was six licenses to track and six chances for one copy to
go stale. The `.tga` logo is still genuinely ours and still ships here. Neither needs anything
installed, at runtime or at build time.

---

## 2. Development — the contributor toolchain

This is the set you need to run the gate (`lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua`,
the same two with `--jobs auto`, `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` and `python3 -m pytest -q tools/seeds`) and the complexity
report. Install all of it; it is small.

### Lua 5.1 — a hard version requirement, not a preference

| | |
|---|---|
| **Version** | **5.1 exactly.** Not 5.2, not 5.3, not LuaJIT-as-5.2. |
| **Why** | The headless harness sandboxes each loaded chunk with **`setfenv`**, which was **removed in Lua 5.2**. Evidence: `tests/loader.lua`'s `runSources` and the vendored kit's `tests/_kit/loader.lua` (`Loader.load`, `Loader.loadSource`). There is no fallback path — under 5.2+ the suite does not degrade, it fails to load the addon at all. |
| **Install** | `sudo apt install -y lua5.1` |
| **Verify** | `lua -v` → must print `Lua 5.1.x` |

If `lua` on your `PATH` is a newer Lua, invoke the tests as `lua5.1 tests/run.lua`, or put `lua5.1`
ahead of it. Do not "upgrade" to make the version banner look modern.

### luacheck — the lint half of the commit gate

| | |
|---|---|
| **Version** | **Any recent.** Verified here with 1.2.0; the config uses nothing version-specific, so pinning would be false precision. |
| **Why** | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` is one of the six green-gate commands (`CLAUDE.md`, "Green gate before every commit"; `docs/testing.md`, "The gate"). Its configuration is `.luacheckrc` (`std = "lua51"`, with `libs/`, `GlobalStrings/`, the vendored `tests/_kit/` and the frozen `docs/audits/`, `docs/reviews/` bundles excluded; the rest of `tests/` is in lint scope). |
| **Install** | `sudo apt install -y lua5.1 luarocks && sudo luarocks install luacheck` |
| **Verify** | `luacheck --version` |

`luarocks` is pulled in only as luacheck's installer — nothing in this repo calls it.

### ka0s-bounded — the bound on the lint

| | |
|---|---|
| **Version** | Whatever the installed plugin ships. It has no version of its own. |
| **Why** | `~/.claude/dev-copilot/bin/ka0s-bounded` caps a command's memory, time and concurrency (`testing-§15`). The kit bounds `lua tests/run.lua` on load, but `luacheck` loads no kit, so the lint half of the gate runs through this script (`CLAUDE.md`, "Green gate before every commit"). |
| **Install** | Install the `dev-copilot` Claude Code plugin, which puts the script there. |
| **Verify** | `ls ~/.claude/dev-copilot/bin/ka0s-bounded` |

### lizard — the complexity report

| | |
|---|---|
| **Version** | **Any recent.** Verified here with 1.24.0. The report records the version it was generated with in its own header, so a diff across versions is visible rather than silent. |
| **Why** | Drives the `complexity` suite of `tests/_kit/run-automated-tests.sh`, recorded in every run bundle (`automated-tests`). |
| **Install** | `sudo apt install -y pipx && pipx ensurepath && pipx install lizard` |
| **Verify** | `lizard --version` |

**Do not use `pip install lizard` on Ubuntu 24.04.** The system Python is marked
`EXTERNALLY-MANAGED` (PEP 668) and the command fails with an error that reads as though the package
is unavailable rather than as though the instruction is wrong. `pipx` is the working route. The
documented alternative, if you would rather not install `pipx`, is:

```sh
pip3 install --user --break-system-packages lizard
```

After `pipx ensurepath` you may need a new shell (or `source ~/.bashrc`) before `lizard` resolves.

`lizard` is **optional**: without it the complexity report is *stale*, which the report's own header
dates for you. It does not make the addon non-compliant, and it is never a commit gate
(`performance-§10`).

### git — the vendor-sync check shells out to it

| | |
|---|---|
| **Version** | Any recent. |
| **Why** | Beyond version control: the vendored gate `tests/_kit/vendor_sync.lua` (its `gitOut`) runs `io.popen('git -C "<root>/../LibKa0s" …')` to compare the vendored `libs/LibKa0s` and `tests/_kit` against the sibling checkout; `tests/test_vendor_sync.lua` is the two-statement factory call that registers it. Without `git` on `PATH` those cases report **SKIP** with that reason rather than passing — but the comparison did not run, so the four `diff` commands in [`docs/testing.md`](./docs/testing.md) stay written down. |
| **Install** | `sudo apt install -y git` |
| **Verify** | `git --version` |

### diffutils and a POSIX shell — the documented verification commands

| | |
|---|---|
| **Version** | Any recent. Present by default on Ubuntu; listed because the commands are documented and will be run. |
| **Why** | `docs/testing.md` documents `diff -r --strip-trailing-cr ../LibKa0s/LibKa0s libs/LibKa0s` (the four-diff vendor gate) and `diff --strip-trailing-cr <(lua tests/run.lua --list) docs/test-cases.md` (the test-inventory sync check). The second uses **process substitution**, so it needs `bash` or `zsh` — it fails under `dash`/`sh`. |
| **Install** | `sudo apt install -y diffutils` (both are normally already present) |
| **Verify** | `diff --version` |

### Python 3 and pytest — the seed tests in the commit gate

| | |
|---|---|
| **Version** | **Python 3.8 or newer** (the validator `tools/seeds/globalstrings.py` that the tests import); any recent pytest. Verified here with Python 3.12.3 and pytest 9.1.1. |
| **Why** | The root `CLAUDE.md` gate runs `python3 -m pytest -q tools/seeds` before every commit (SF-GATE-01), as [`docs/validate-seeds.md`](./docs/validate-seeds.md)'s `## Gate` writes it. `tools/seeds/test_globalstrings.py` is standard-library `unittest` cases with no network; pytest only collects and runs them. `python3 -m unittest discover tools/seeds` runs the same cases with nothing extra installed. |
| **Install** | `sudo apt install -y python3 python3-pytest` |
| **Verify** | `python3 -m pytest --version` |

### Not required, and deliberately not listed

- **A WoW client** is not needed for the headless suite; it is needed only for the manual
  [smoke tests](./docs/smoke-tests.md).
- **`nproc`** (coreutils) is optional: `--jobs auto` asks it how many shards to run
  (`tests/_kit/framework.lua`'s `cpuCount`, falling back to `sysctl -n hw.ncpu`). Without either,
  `auto` runs one shard, which is still a valid gate run.
- **The sibling `../LibKa0s` checkout** is not a dependency — the library is vendored and committed.
  It is needed only to *re-vendor* or to run the vendor-sync diffs above; without it those checks
  skip.
- **`AceEvent-3.0` / `AceTimer-3.0`** are not vendored and not needed — this addon `LibStub`s
  neither. `library-stack-§1`'s table now marks both mandatory only **when used**, so not vendoring
  them is compliant. The deviation row that used to record this was retired on 2026-09-08; the
  note on why is under `## Documented deviations` in
  [docs/ARCHITECTURE.md](./docs/ARCHITECTURE.md).

---

## 3. Release / assets — regenerating committed data

**None of this is needed to build or run the addon**, and testing needs only the Python 3 and pytest
of section 2 (the seed tests). Skip this whole section unless you are
re-validating the GlobalStrings data against a new client build, regenerating the GlobalStrings chunks, or the 128 launcher logo. A contributor fixing a typo installs nothing from here.

### Python 3 — two scripts, standard library only

| | |
|---|---|
| **Version** | **Python 3.8 or newer** (`tools/seeds/globalstrings.py`; the splitter alone needs 3.6, for its f-strings). Verified here with 3.12.3. |
| **Why** | `tools/seeds/globalstrings.py` is the seed validator: it checks the keys `defaults/Defaults.lua` depends on against each client's `GlobalStrings` DB2, freezes a bundle under `docs/seed-research/`, and regenerates `GlobalStrings/GlobalStrings.lua` per Retail build — the procedure is `docs/validate-seeds.md`, run through `/dev-copilot:wow-validate-seeds`. `tools/split_globalstrings.py` regenerates the twenty-eight committed `GlobalStrings/GlobalStrings_0NN.lua` chunks from Blizzard's `GlobalStrings.lua` dump. It is run **by hand after a WoW patch** — see `docs/common-tasks.md`, "Regenerate `GlobalStrings_*.lua` after a WoW patch" — and its output is committed. Nothing in the build, the TOC, the tests or the packager invokes it. It used to rewrite `PrettyChat.toc`'s `# GlobalStrings` block; since PC-R-05 dropped that block it **asserts the block's absence instead**, exiting 1 if a `# GlobalStrings` header or a `GlobalStrings\…` line returns, so a post-patch re-split cannot quietly restore the load cost. |
| **Packages** | **None.** The splitter imports `collections`, `glob`, `os`, `re`, `sys`; the validator adds `argparse`, `csv`, `gzip`, `json`, `shutil`, `subprocess`, `urllib.request` and `pathlib` (the `import` lines at the top of each) — all standard library. Its tests run under `python3 -m pytest -q tools/seeds` (pytest, `sudo apt install -y python3-pytest`) or `python3 -m unittest discover tools/seeds`, which needs nothing extra. There is no `requirements.txt`, no virtualenv, and no `pip install` step. |
| **Install** | `sudo apt install -y python3` (present by default on Ubuntu 24.04) |
| **Verify** | `python3 --version` |
| **Network** | `tools/seeds/globalstrings.py status` and a first `derive` on a build reach **wago.tools** (`https://wago.tools/api/builds` and `https://wago.tools/db2/GlobalStrings/csv?build=<version>`, about 2 MB per client build), with the User-Agent `ka0s-seed-validation`. Downloads are cached in the git-ignored `tools/seeds/.cache/`; `derive --replay`, `check`, `rule`, `report`, `apply` and the tests need no network. |
| **Run** | `python3 tools/seeds/globalstrings.py <command>` (see `docs/validate-seeds.md`); `python3 tools/split_globalstrings.py`. Every path either touches is resolved from the repo root, so both run from any working directory |

`.pkgmeta` ignores `GlobalStrings` **whole** — the ~1.7 MB source dump and the twenty-eight chunks —
and ignores `tools` whole too, which is where the splitter lives (`layout-§1`, "Where an authored
generator lives"): the program moved there, its input and output did not. Since PC-R-05 nothing in the addon loads any of it; what is left is repo-only
reference data that `tests/test_defaults.lua` reads to check every override against Blizzard's real
signature, dev-only in the same sense as `docs/` and `tests/`.

### Pillow — regenerating the 128 launcher logo, by hand

| | |
|---|---|
| **Version** | Any recent Pillow. Verified here with 10.2.0 (Ubuntu 24.04's `python3-pil`). |
| **Why** | `layout-§4`'s recipe regenerates `media/logos/prettychat.logo.128.tga` (128x128, uncompressed 32-bit TGA, image type 2) from the 2000x2000 `media/logos/prettychat.logo.png` beside it, as the logo comment in `core/LauncherSetup.lua` records. The `.tga` is committed, so the recipe is run **by hand when the source art changes**; nothing in the build, the TOC, the tests or the packager invokes it. The other logo files (`prettychat.logo.tga`, `.jpg`) and `media/screenshots/` have no regeneration recipe and are not covered by this entry. |
| **Packages** | `PIL` (Pillow), imported by the recipe's `from PIL import Image`. |
| **Install** | `sudo apt install -y python3-pil` |
| **Verify** | `python3 -c 'import PIL; print(PIL.__version__)'` |
| **Run** | `python3 -c 'from PIL import Image; Image.open("media/logos/prettychat.logo.png").convert("RGBA").resize((128, 128), Image.LANCZOS).save("media/logos/prettychat.logo.128.tga", format="TGA")'` from the repo root |

**Not needed to build, run or test the addon.** It matters only on the day the logo art changes.

### Packaging

Packaging is done by the **BigWigs/CurseForge packager on the release side**, driven by `.pkgmeta`
(`enable-nolib-creation: no`; libraries stay vendored, no externals are pulled). There is nothing to
install locally to package this addon.

---

## 4. Am I set up correctly?

Run these from the repo root. All seven should be green.

```sh
lua tests/run.lua                                     # headless suite — exits non-zero on failure
KA0S_KIT_CLIENT=forever lua tests/run.lua             # the same suite under the Forever kit profile
lua tests/run.lua --jobs auto                         # sharded across child runs, Retail — same counts as the serial run
KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto  # and sharded under the Forever profile
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .   # lint (config: .luacheckrc)
python3 -m pytest -q tools/seeds                      # the seed validator's own tests, no network
bash tests/_kit/run-automated-tests.sh --suite complexity   # sighted complexity report (automated-tests-§3)
```

The first six are the **commit gate**; the seventh is a **release** checkpoint and never gates a
commit. What each one covers, and how to read its output, is in
[`docs/testing.md`](./docs/testing.md).

---

## Keeping this file honest

This list is **checked at release** along with the rest of the doc set (`documentation-§5`). A new
script, a new import, a dropped tool, or a Lua version change edits this file **in the same change**
— not at the next audit. A dependency list that is wrong is the thing that makes a new contributor's
first hour their last (`anti-patterns` #50).
