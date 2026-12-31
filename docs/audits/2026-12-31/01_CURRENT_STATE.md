# 01 — Current state: Ka0s Aura Master (2026-12-31)

## The run

- **Standard:** Ka0s WoW Addon Standard **v2.153.1 (2026-12-30)**, `master` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`.
- **Source:** the sibling checkout `../WowAddonStandards` at that commit. `git status --porcelain` printed nothing, and `rev-parse HEAD` equals `ls-remote origin refs/heads/master`. `AUDIT.md` is from the same commit.
- **Repository:** `AuraMaster` on `feat/2026-12-30-pre-release` at `b8f736b2a3215ef74514c443ff7578dd0ed56286`, clean tree.
- **Kind:** **Addon** (root `AuraMaster.toc`; `standards/ADDONS.md:20`). The whole standard applies.
- **Roster row:** Clients `Retail · Forever`; launcher entries `Enabled · Locked · Test mode`; skin picker preview `test`; last column `none`.
- **Previous audit:** `docs/audits/2026-12-30/`, against the same standard commit. IDs are reused; the new one is `AM-57`.
- **Mode:** one step of a `/dev-copilot:wow-pre-release` chain. Nothing outside this folder and the chain's attempt file was written.

## How this run was scoped

The standard is the same commit as the last run's, so no rule moved. The addon's code moved: the save boxes, LibKa0s v1.151.0 and v1.151.1, and the spell lists (E-1). This run therefore

- ran every gate, census and grep below again,
- read every changed line of authored Lua outside the generated spell tables,
- probed the disabled state again, from more starting points than last time (E-2, E-3).

For a section whose files did not change and for which no check is named here, the 2026-12-30 reading stands.

## What changed since the last audit

- **Save boxes.** The settings text boxes store on Enter or on a button inside the box, and show whether they did. The library draws them (`H.SaveBox`, `settings/GeneralUserCategories.lua`). The addon owns two answers: `set` says whether a value was stored, and `applyDefault` says whether a row was reset (`settings/OptionsSetup.lua:196`).
- **Profile changes** drop unsaved settings text first (`core/AuraMaster.lua:263`).
- **LibKa0s v1.151.1** (`CLAUDE.md:36`), from v1.150.0.
- **Spell lists** re-validated against Retail 12.1.7.71586 and Forever 1.60.1.71619.
- **AM-54 is closed** (E-6).

## Layout, TOC and packaging

- Every tracked authored `.lua` outside `tests/`, `tools/` and `libs/` is in the TOC.
- No authored file is over the 1500-line cap. The largest is `tests/test_presets_data.lua` at 1404 lines, and the hub's census says none.
- `## Interface: 120107, 16001`, no load-gating line, which is the dual-client shape.
- `.gitattributes` has the CRLF pin and both shebang carve-outs. No tracked file disagrees with the pin (0 of 1635).
- `.pkgmeta` ignores every dev-only entry.

## Libraries

- **LibKa0s v1.151.1**, icons line `CLAUDE.md:37`, `LibKa0s forever: no.` `:38`. The ship folder differs from the tag only by the undeclared icons, the undeclared voice pack and the Forever data files that line prunes. No file differs and nothing is extra. `tests/_kit/` (revision 84) is identical to the tag's `testkit/`.
- **v1.151.0 and v1.151.1 are local tags.** Both comparisons ran against `../LibKa0s` on this machine. The tags have to be pushed before this addon is released.
- Every vendored tag since the first bundle has a re-vendor record (95 tags, none unrecorded).
- The README has no provenance line.

## Shared subsystems: descriptor plus stub

The debug console (`core/DebugLogSetup.lua:176`), options toolkit (`settings/OptionsSetup.lua`), dispatcher (`settings/Slash.lua:597`), performance harness (`core/PerfSetup.lua:30`), launcher (`core/LauncherSetup.lua:87`), lifecycle latch (`core/LifecycleSetup.lua:216`) and skin owner (`core/SkinSetup.lua:641`) all come from LibKa0s. The test framework is the vendored kit. The addon owns none of them, which is the compliant state. The Options stub gained the three save-box members with the re-vendor, and `tests/test_surface_parity.lua` passes.

## The disabled state, measured again

It was probed on the kit's recording mocks, not carried over. Nine starting states were disabled and compared (E-2): plain, unlocked, test mode full, skin picker, preset picker, frame pick, Presets tab preview, panel open, and a container with a timeless filter.

- **What holds.** One latch with two holds. The registrations go in all nine states, apart from the settings panel's own `ContainersChanged` refresh, which `slash-commands-§7` records and does not rule on, and the preset picker's two (`AM-52`). No timer is left armed, and no frame is left up.
- **What does not.** Three things:
  - the preset picker's two subscriptions stay (`AM-52`);
  - two settings controls start a feature while disabled (`AM-53`);
  - test mode, and a preview started on the Presets tab, are still on underneath and come back with the addon (`AM-57`, new).
- Every reserved verb, `config`, the bare `/am` and the schema CLI answer while disabled. Feature verbs give the one refusal line.
- `tests/test_disabled.lua` carries all ten steps. Step 6 asserts that each fired event reached a handler (`:455-456`). It never opens the preset picker (`AM-55`) and never disables with test mode or a preview up (`AM-57`).

## Shared art

`media/` holds logos and project-page images only, so there is no private copy of shipped art. There is no `SetAtlas` call. No control outside the settings panel draws a word, a glyph or a Blizzard atlas where the catalog has a mark. The bar spark is art, not a control.

## Settings and documents

- 324 schema rows over seven page keys, and every page heading in `docs/settings-panel.md` agrees.
- README: H1 `# Aura Master (Retail and Forever)`, three linked badges, no numbered list, no library inventory, `/am skin` named in Usage. Usage is 1313 words in seven sub-sections, the longest 261.
- `docs/` has every Tier 1 file and answers every Tier 2 trigger. Both quirks blocks match the v2.153.1 catalogs line for line. The documentation map has its four tables, with no missing or dangling `.md`.
- The hub is 414 lines, and `## Event Subscriptions` is 87 of them (`AM-25`).
- The register has five rows, all dated. No trigger has fired.
- `docs/forever-probes.md` still has five blank `Result:` lines. They are the owner's.

## Work the chain already holds, not counted here

Two bundles of 2026-12-30 list gaps against the standard's settings and debug sections. The owner ruled on each on 2026-12-31, and the chain's `settings` and `debug` steps carry them out after this one. Filing them again would ask the same question twice.

- `docs/settings/2026-12-30/`: SC, SL and SR rows, 11 rulings waiting.
- `docs/debug-coverage/2026-12-30/`: DC-1 to DC-16, 16 rulings waiting. DC-1 to DC-6 block a release under their own row.

## Gates run

| Check | Result |
|---|---|
| Suite, Retail profile | 2772 passed, 0 failed, 1 declared skip |
| Suite, WoW Forever profile | 2771 passed, 0 failed, 2 declared skips |
| `luacheck .` | 0 warnings, 0 errors in 254 files |
| Seed-contract tests | 458 passed |
| Complexity, sighted | 0 functions over CCN 15, max 15, 70804 NLOC, 7581 functions |
| Frame budgets | 76 of 76 |

## Release record

`2.2.0-release` is on `dee3e52` locally and on the remote. The newest test bundle, `20261226-134232`, is 38 commits behind HEAD. That is normal mid-cycle, and this chain's battery runs later.
