# 01 — Current state: Ka0s Aura Master (2026-12-30)

## The run

- **Standard:** Ka0s WoW Addon Standard **v2.153.1 (2026-12-30)**.
- **Source:** the sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`. `git status --porcelain` printed nothing, and `rev-parse HEAD` equals `ls-remote origin refs/heads/master`. No network copy was fetched, so there was nothing to diff. `AUDIT.md` is from the same commit.
- **Repository:** `AuraMaster` on `feat/2026-12-30-pre-release` at `30e77cacf978e007513e40e51eb2f3707c86bf51`, clean tree.
- **Kind:** **Addon** (root `AuraMaster.toc`; `standards/ADDONS.md:20`). The whole standard applies.
- **Roster row:** Clients `Retail · Forever`; launcher entries `Enabled · Locked · Test mode`; skin picker preview `test`; last column `none`.
- **Previous audit:** `docs/audits/2026-12-08/`, against v2.127.0. The `AM-` prefix and recurring IDs are reused. New IDs start at `AM-52`.
- **Mode:** one step of a `/dev-copilot:wow-pre-release` chain. Nothing outside this folder and the chain's attempt file was written.

## Layout, TOC and packaging

- Source folders load as `locales/` → `core/` → `defaults/` → `modules/` → `settings/`. Every tracked authored `.lua` outside `tests/`, `tools/` and `libs/` is in the TOC, and every TOC path exists.
- No authored file is over the 1500-line cap. The largest is `tests/test_presets_data.lua` at 1404 lines. `test_layout_cap` runs from the kit, and the hub's census heading says none.
- `## Interface: 120107, 16001`, no load-gating line, the dual-client shape. `## IconTexture` is the addon's own 128 TGA. `EllesmereUI` is an optional dependency only.
- `.gitattributes` is identical to the client-bound variant in `line-endings-§5`. No tracked file disagrees with the pin.
- `.pkgmeta` ignores every dev-only dot entry, `docs`, `tests`, `tools`, `CLAUDE.md`, `DEPENDENCIES.md` and the project-page images.

## Libraries

- **LibKa0s v1.150.0** (`CLAUDE.md:36`), icons line `:37`, `LibKa0s forever: no.` `:38`. The ship folder differs from the tag only by the undeclared icons, the undeclared voice pack and the Forever data files the declaration prunes. No file differs and nothing is extra. `tests/_kit/` is identical to the tag's `testkit/`.
- The TOC lists `libs\LibKa0s\LibKa0s.xml` once. The README has no provenance line.
- Every vendored tag since the first bundle has a re-vendor record (93 vendored tags, none unrecorded).

## Shared subsystems: descriptor plus stub

The debug console (`core/DebugLogSetup.lua:176`), options toolkit (`settings/OptionsSetup.lua:410`), dispatcher (`settings/Slash.lua:597`), performance harness (`core/PerfSetup.lua:30`), launcher (`core/LauncherSetup.lua:87`), lifecycle latch (`core/LifecycleSetup.lua:216`) and skin owner (`core/SkinSetup.lua:641`) are all consumed from LibKa0s. The test framework is the vendored kit. The addon owns none of them, which is the compliant state. `tests/test_surface_parity.lua` pins the stubs and passes.

- The Slash and Launcher descriptors pass the gated `debug` sink. The launcher passes `debugAtEnable`.
- `COMMANDS` has 27 rows; `skin` follows `config`; `diagnostics` has both forms and no alias.

## The disabled state, measured again

It was read from the code and probed on the kit's recording mocks, not carried over from an earlier bundle.

- One latch, two holds (`disabled`, `perf`). `standDown` unregisters the lifecycle events and every module's subscriptions, cancels the timers, and hides the frames at step 0 of the show ladder (`modules/Container.lua:752`).
- **Probe, picker never opened:** 27 registrations enabled. After a disable the addon's only one left is the settings panel's `ContainersChanged` refresh (`settings/OptionsSetup.lua:471`), which `slash-commands-§7` records and does not rule on. The other three are LibKa0s frames whose one login event the headless run does not deliver.
- **Probe, picker opened once in the session:** two more survive the disable. That is `AM-52`.
- No timer is armed after a disable, and firing every baseline event writes, prints and shows nothing.
- Every reserved verb, `config`, the bare `/am` and the schema CLI answer while disabled. Feature verbs give the one refusal line. Two settings-page controls do not refuse; that is `AM-53`.
- `tests/test_disabled.lua` carries all ten steps. Step 6 asserts that each fired event reached at least one handler (`:455-456`), so `AM-47` is closed. The gap it leaves is `AM-55`.

## Shared art

`media/` holds logos and screenshots only, so there is no private copy of shipped art. There is no `SetAtlas` call, and no control outside the settings panel draws a word, a glyph or a Blizzard atlas where the catalog has a mark. The drag strip and the preset picker take their marks from the library. The bar spark (`Interface\CastingBar\UI-CastingBar-Spark`) is art, not a control. The `x` in `settings/PresetPicker.lua` is the close button's library-absent fallback.

## Settings, skin and windows

- 324 schema rows over seven page keys. The composed Master controls, *Window* tab (four rows, *Tool window scale* included) and *Skin* tab come from the library. No vocabulary grep of AUDIT.md check (l) hits a label.
- Skin adoption is complete. Icon crops go through the library. No raw strata or level literal.
- The preset picker is a companion window (`standalone-windows`, ruling D7), so it owes no minimize mark. Its footer, header marks and test marker are the library's.
- **Coverage and words lenses:** no `docs/settings/` bundle exists, so `options-ui-§25` to `§35` give items, not findings, for older rows. Two for the first `/dev-copilot:wow-settings` run: *Show the spark on auras without a duration* is 42 characters against the 40 budget; the Filters page's Categories tab holds 40 schema rows and no reason is recorded for `options-ui-§34`. *Tool window scale*, the one setting added since v2.138.0, has its label, tooltip, default, schema line, test and smoke row (FADE-12).

## Documents

- `docs/` has every Tier 1 file and answers every Tier 2 trigger. Both quirks blocks match the v2.153.1 catalogs. The documentation map has its four tables and no missing or dangling `.md`.
- The hub is 414 lines, and `## Event Subscriptions` is 87 of them (`AM-25`).
- The register has five rows, all with a decision date and an unfired trigger.
- `docs/forever-probes.md` still has five blank `Result:` lines, P1 to P5. They are the owner's.

## Gates run

| Check | Result |
|---|---|
| Suite, Retail profile | 2738 passed, 0 failed, 1 declared skip |
| Suite, WoW Forever profile | 2737 passed, 0 failed, 2 declared skips |
| `luacheck .` | 0 warnings, 0 errors in 252 files |
| Seed-contract tests | 458 passed |
| Complexity, sighted | 0 functions over CCN 15, max 15, 70282 NLOC, 7479 functions |
| Frame budgets, four runs | 76 of 76 twice; 75 of 76 twice, each a time figure on a loaded machine (E-7) |

## Release record

`2.2.0-release` is on `dee3e52`, the commit of the post-bump record, and matches the remote tag. The release run `20261226-134232` and the *ready* record `docs/pre-release-checklist/2026-12-26/` are in its tree. The newest test bundle is 21 commits behind HEAD. That is normal mid-cycle, and this chain's battery step runs later, so `AM-31` is not filed.
