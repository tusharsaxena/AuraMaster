# 01 — Current state: Ka0s Aura Master (2026-12-08)

## The run

- **Standard:** Ka0s WoW Addon Standard **v2.127.0 (2026-12-07)**.
- **Source:** a sibling checkout, `../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`. All three sibling checks passed:
  - `git status --porcelain` printed nothing;
  - `rev-parse HEAD` equals `ls-remote origin refs/heads/master` (both `969d90b`);
  - no network copy was fetched, so there was nothing to diff against.
- **Playbook:** `AUDIT.md` at the same SHA.
- **Repository audited:** `AuraMaster` on `feat/2026-12-08-collection-sweep` at `cd2c50e`, clean tree.
- **Kind resolved:** **Addon**. The repo has a root `.toc` (`AuraMaster.toc`), and `standards/ADDONS.md:20` lists it in the addon table. The whole standard and the whole playbook apply.
- **Clients value:** `Retail · Forever` (`ADDONS.md:20`).
- **Launcher menu entries:** `Enabled · Locked · Test mode`.
- **Skin picker preview:** `test`.
- **Sim mode checkbox:** `none`.
- **Previous audit:** `docs/audits/2026-10-07/`, against v2.76.1. The `AM-` prefix is reused, and new IDs start at `AM-41`.
- **Bundle folder:** no folder for today existed, so this run is `docs/audits/2026-12-08/`, not `-2`.

## Layout (layout-§1)

- **Source folders, in TOC order:** `locales/` → `core/` → `defaults/` → `modules/` → `settings/`.
- **The TOC loads 71 authored `.lua` files.** Command: `loadlist | wc -l` (E-1).
- **Tracked authored Lua:** 239 files, from `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`. `tests/` is included and `libs/` and `tests/_kit/` are excluded.
- **Nothing is over the 1500-line cap.** The largest file is `tests/test_presets_data.lua` at 1394 lines (E-12).
- **The census heading** `### Files over the 1500-line cap` sits under `## Documented deviations` (`docs/ARCHITECTURE.md:790-792`) and says no file is over the cap.
- **The kit's cap gate is wired:** `tests/run.lua:236` declares `{ name = "test_layout_cap", dir = "tests/_kit/" }`.
- **Generators** sit under `tools/spell-research/` (Python). `.pkgmeta` ignores `tools`, and the TOC does not list them.
- **No `Bindings.xml`.** The addon has no *Show window* launcher entry, so `launcher-§6` does not apply.

## TOC (toc-file)

- **`## Interface: 120105, 16001`.** It carries no load-gating line, which is the dual-client shape (`toc-file-§3`, `clients-§2`).
- **`## Title: Ka0s Aura Master`.**
- **`## X-Standard`** is present.
- **`## X-Curse-Project-ID: 1698345`** is real (the README's CurseForge badge uses the same id).
- **`## IconTexture`** points at `media\logos\auramaster.logo.128.tga`. The TGA header reads type 2 (uncompressed), 128×128, 32-bit (E-13).
- **`## OptionalDeps`** names `EllesmereUI` (`skinning-§5`). The TOC has no `## Dependencies` line.
- **Libraries.** Ace3 loads first, then `libs\LibKa0s\LibKa0s.xml` once (`toc-file-§4`/`§5`).
- **Position annotations.** Every load-bearing position carries a `LOAD-BEARING:` comment naming what resolves, and conventional positions are marked `Conventional:`.
- **TOC path gate.** `test_toc_paths` is declared (`tests/run.lua:242`, kit revision 68) and passes.

## Libraries (library-stack)

- **Vendored LibKa0s:** v1.124.1, per the provenance line at `CLAUDE.md:36`.
- **Icons line.** `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, settings, volume-high.` sits on the next line (`CLAUDE.md:37`).
- **No `LibKa0s sounds:` line,** so the declared sound set is `none`.
- **Fifteen majors bound by name.** A grep of `core/`, `settings/` and `modules/` finds 15 distinct `LibStub("LibKa0s-*-1.0")` lookups (E-10): Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Skin, Slash, Widgets.
- **The ship payload matches the tag.** `diff -r` against tag v1.124.1 prints one line, `Only in <tag>/LibKa0s/media/sounds: callout`, which is the undeclared voice pack the sound subset rightly prunes. The icons tree matches the declared list exactly.
- **The test kit matches the tag.** `diff -r <tag>/testkit tests/_kit` is empty, and the kit is revision 68 (`tests/_kit/framework.lua:20`).

## Shared subsystems (descriptor plus stub, not addon code)

Each LibKa0s major is wired by a setup file: `core/CoreSetup.lua`, `core/DebugLogSetup.lua`, `core/LifecycleSetup.lua`, `core/PerfSetup.lua`, `core/LauncherSetup.lua`, `core/SkinSetup.lua`, `core/MediaSetup.lua`, `core/EnvSetup.lua`, `core/PoolSetup.lua`, `core/Bus.lua`, `core/Compat.lua`, `settings/OptionsSetup.lua`, `settings/Slash.lua` and `settings/Schema.lua`.

- **Every stub's surface** is pinned by `Kit.assertSurfaceParity` in `tests/test_surface_parity.lua` and `tests/test_launcher.lua`.
- **No hand-rolled console, dispatcher, widget maker or test framework** exists in the addon (anti-pattern #47).

## Settings (options-ui, architecture-§5, savedvariables)

- **The schema.** `NS.Schema` drives the panel, the CLI and the resets through one write seam, `NS.SetByPath`.
- **Registries and named non-setting state** are named in `docs/schema.md`, linked from the hub at `docs/ARCHITECTURE.md:281-297`.
- **Pages.** The General page's first tab is `Master controls`, composed by `H.MasterControls` (`settings/General.lua:54`). The panel has three tree pages (General, Containers, Profiles), and Containers carries a five-entry section rail.
- **Skinning is adopted.** `RegisterOwner` sits in `core/SkinSetup.lua`. The picker preview spec has `mode = "test"` (`core/SkinSetup.lua:356-361`), matching the roster. `stockDefault` and `EllesmereUIDB` do not appear.
- **Display characters.** The non-ASCII characters in string literals are 197 em dashes and 15 ellipses, both in `localization-§7`'s safe set. The one `→` hit is in a comment (E-15).

## Slash (slash-commands)

- **`NS.COMMANDS` holds 27 rows** (`settings/Slash.lua:39`).
- **Reserved verbs.** `enable` and `disable` write the enable path through the seam, and `skin` comes directly after `config`. The addon has no `probe` verb and owes none (`slash-commands-§2`, v2.127.0).
- **Disabled state.** One `LibKa0s-Lifecycle-1.0` latch holds two holds, `disabled` and `perf`.
  - The stand-down unregisters the 12 lifecycle events and every module's frames and targets.
  - Eleven feature verbs refuse while disabled, and everything else answers (`tests/test_disabled.lua:429-456`).
- **Survivors.** The AceDB profile callbacks (`core/Database.lua:294-303`) are `slash-commands-§7`'s sanctioned survivors. The two `HookScript("OnHide")` calls hook the library's own page canvas, which is setup, not Blizzard code.
- **Two one-shot `C_Timer.After` callbacks can still run after a stand-down.** Both are filed as AM-41.

## Debug (debug-logging)

- **Diagnostics.** `/am diagnostics` and `/am debug diagnostics` both reach `RunDiagnostics`.
- **Library debug lines.** The Launcher, Slash, Options and Lifecycle descriptors pass `debug`, and the Launcher passes `debugAtEnable` (`core/LauncherSetup.lua:139-143`).
- **Migration lines.** The ladder's lines now go through `NS.DebugLog.DebugAtEnable` (`core/Database.lua:356-530`), which closes AM-39.

## Tests (testing, automated-tests)

- **`lua tests/run.lua`:** 2618 passed, 0 failed, 1 skipped, 2619 total.
- **`KA0S_KIT_CLIENT=forever lua tests/run.lua`:** 2617 passed, 0 failed, 2 skipped.
- **`luacheck .`:** 0/0 over 239 files. `exclude_files` narrows the test tree to `tests/_kit/` only, and there is no top-level `ignore`.
- **Inventory.** `docs/test-cases.md` matches `lua tests/run.lua --list` byte for byte. The README badge reads `2618/2618`.
- **Complexity.** The sighted suite reports 2 warnings, max CCN 17, 0 blind files and 0 crashed files. The newest bundle, `20261115-144535`, measured `acb5545`, 113 commits behind HEAD (AM-31).

## Performance (performance)

- **The harness is wired.** `core/PerfSetup.lua` takes the Lifecycle instance, so the perf hold is the latch's second hold.
- **Docs.** `docs/performance.md` and `docs/perf-analysis/README.md` are present.

## Packaging (packaging)

- **The three `.pkgmeta` checks print nothing** (E-7).
- **Ignored:** `.claude`, `.superpowers`, `tools`, `media/screenshots`, `CLAUDE.md` and `DEPENDENCIES.md`. This closes AM-35 and AM-40.

## `.gitattributes` (line-endings)

- **Pin, verbatim:** `* text=auto eol=crlf` (line 26).
- **Carve-outs:** `*.sh text eol=lf` (line 36) and `*.py text eol=lf` (line 37).
- **Binary lines:** 20.
- **Body.** The file is 84 lines and byte-identical to `line-endings-§5`'s client-bound body, with no appendix.
- **Working tree.** Check (e) counts **0** files disagreeing with the pin.
- **The gate.** `tests/_kit/test_eol.lua` is declared (`tests/run.lua:235`) and passes.

## Root doc set (documentation-§1/§2/§7)

- **`README.md`.**
  - The H1 is `# Aura Master`. Dropping the brand is allowed, because the TOC title and the launcher label both carry `Ka0s Aura Master`.
  - Five badges in order. The Standard badge is bare, and the dual-client badge reads `Midnight_12.1.5_and_Forever_1.60.1`.
  - The supported-clients sentence opens the description.
  - No logo, no library inventory and no numbered list.
  - `## Usage` names `/am skin`.
  - `## Reporting a bug` is verbatim.
  - `## Credits` names Open Iconic and Phosphor and no font credit.
- **`CLAUDE.md`.** A stub with `## Standards compliance (read first)`, the provenance line (`:36`) and the icons line (`:37`).
- **`DEPENDENCIES.md`.** It covers runtime, development and release. It does not name `pytest`, which `CLAUDE.md`'s green gate runs (AM-46).

## `docs/`

- **Present:** the trio, all six Tier 1 docs, and the Tier 2 docs `slash-dispatch`, `midnight-quirks`, `forever-quirks`, `compat-layer`, `profiles`, `debug`, `known-limitations` and `perf-analysis/README`.
- **Absent, with trigger state:**
  - `message-bus.md`: Not applicable (4 messages).
  - `taint.md`: no row, though its trigger has not fired.
  - `forever-probes.md`: its trigger has fired (AM-44).
- **Both quirks blocks are whole.** Each is stamped v2.127.0, and each diffs empty against `client-quirks.md` / `forever-quirks.md` once CR is stripped (E-14).
- **The hub, `docs/ARCHITECTURE.md`,** is 792 lines. Module Map runs 232 lines and Slash Commands 71 (AM-25).
- **The register holds four rows,** all ratified (02, *Recorded deviations*).
- **Re-vendor store.** Every vendored tag since the store's horizon (2026-09-12) is recorded: 71 tags vendored, 0 unrecorded (E-8). This closes AM-21.
- **Retired names.** There is no `docs/pending/`, `TODO.md`, `CHANGELOG.md`, `file-index.md`, `conventions.md`, `complexity.md`, `perf-runs/` or `agent-context.md`.

## Issue store (audit-review-history)

- **Contents:** 28 issues, every one with a `state:` and a `severity:` label, and no `[status]` title prefix.
- **#22** now reads `state:done`, which closes AM-36.
- **Three `state:will-not-do` issues:**
  - **#5:** a feature the client makes impossible.
  - **#8:** a declined feature.
  - **#20:** a declined adoption of the `LibKa0s-Bus-1.0` stand-down record. `library-stack-§7` does not require it, so no register row is owed. The decline is already written into the hub's `## Message Bus` (`docs/ARCHITECTURE.md:339-340`).
