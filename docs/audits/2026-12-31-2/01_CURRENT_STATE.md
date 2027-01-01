# 01 — Current state: Ka0s Aura Master (2026-12-31, second run)

## The run

- **Standard:** Ka0s WoW Addon Standard **v2.153.1 (2026-12-30)**, `master` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`.
- **Source:** the sibling checkout `../WowAddonStandards` at that commit. `git status --porcelain` printed nothing, and `rev-parse HEAD` equals `ls-remote origin refs/heads/master`. `AUDIT.md` is from the same commit.
- **Repository:** `AuraMaster` on `feat/2026-12-30-pre-release` at `2f892548556cd3436c7d8f6746b914bbf10e2a1b`, clean tree.
- **Kind:** **Addon** (root `AuraMaster.toc`; a row in `standards/ADDONS.md`). The whole standard applies.
- **Clients:** `Retail · Forever`.
- **Previous audit:** `docs/audits/2026-12-31/`, at `b8f736b`, against the same standard commit. IDs are reused. New: `AM-58`, `AM-59`.
- **Mode:** one step of a `/dev-copilot:wow-pre-release` chain. Only this folder and the chain's attempt file were written.

## How this run was scoped

The standard has not moved since the last run, so no rule changed. The addon has: 17 commits. This run

- ran every gate again, and the greps and censuses listed in `03_EVIDENCE.md`,
- read the changed lines of the addon's own Lua outside `locales/`,
- probed the disabled state again from sixteen starting points (E-2, E-3),
- traced each frame-budget breach to its commit (E-4).

Where a section's files did not change and no check is named here, the readings of 2026-12-30 and 2026-12-31 stand.
They were not taken again.

## What changed since the last audit

- **The four fixes the owner ruled in:** AM-52 with AM-55, AM-53, AM-25 and AM-42. All are in the tree and hold (E-5).
- **Container visibility**, a combat rule for each container (`container.filter.visibility`, starting at *Always*).
- **Settings words:** every row says its default, and rows that do nothing while a switch is off gray and say why.
- **Debug coverage** DC-1 to DC-16: the log says why a container is hidden, where it landed and why an act was refused.
- **`settings/Schema.lua`** is split; its bulk bracket is in `settings/Schema_Bulk.lua`.
- **LibKa0s v1.152.0** (`CLAUDE.md:36`). Text boxes on settings pages are AceGUI's own again, by the owner's ruling. No save-box code, text or test is left in the addon.

## Layout, TOC and packaging

- The TOC lists all 72 of the addon's own Lua files, and nothing else of its own.
- No authored file is over the 1500-line cap. The largest is `modules/Anchors.lua` at 1414. The hub's census says none.
- `## Interface: 120107, 16001`, no load-gating line, which is the dual-client shape.
- `.gitattributes` has the CRLF pin and both shebang carve-outs. 0 of 1656 tracked files disagree with it.
- `.pkgmeta` ignores every dev-only entry. `.pytest_cache` is on disk, untracked and ignored, so it owes no line.

## Libraries

- **LibKa0s v1.152.0**, icons line `CLAUDE.md:37`, `LibKa0s forever: no.` The ship folder differs from the tag only by the undeclared icons, the undeclared voice pack and the ten Forever files that line prunes. `tests/_kit/` (revision 84) is identical to the tag's `testkit/`.
- **v1.152.0 is a local tag.** `ls-remote` does not list it. It has to be pushed before this addon is released.
- 96 tags vendored since the first re-vendor bundle, none unrecorded.

## Shared subsystems: descriptor plus stub

The debug console (`core/DebugLogSetup.lua:185`), options toolkit (`settings/OptionsSetup.lua:410`), dispatcher
(`settings/Slash.lua:615`), performance harness (`core/PerfSetup.lua:30`), launcher (`core/LauncherSetup.lua:87`),
lifecycle latch (`core/LifecycleSetup.lua:216`) and skin owner (`core/SkinSetup.lua:643`) all come from LibKa0s. The test
framework is the vendored kit. The addon owns none of them, which is the compliant state. The Options stub lost the
three save-box members with the library, and `tests/test_surface_parity.lua` passes.

## The disabled state, measured again

- **What holds.** One latch with two holds. Out of combat the registration set is empty in every state tried, apart from the settings page's own `ContainersChanged` refresh, which `slash-commands-§7` records and does not rule on. The preset picker leaves nothing now. In combat one `PLAYER_REGEN_ENABLED` stays until the hiding can finish, which the rule allows. No feature timer is left armed. No `OnUpdate` runs, and nothing the addon draws is left up.
- **What does not.** Test mode, and a preview started on General → Presets, are still on underneath and come back with the addon (`AM-57`). The owner has ruled it in; the chain's `fixes` step has not reached it.
- Every reserved verb, `config`, the bare `/am` and the schema CLI answer while disabled. Feature verbs give the one refusal line.
- The settings controls that start a feature now refuse too, with the line that fits the hold (`settings/Slash.lua:703`).
- `tests/test_disabled.lua` carries all ten steps, and now opens the preset picker. It does not disable with test mode or a preview up (`AM-57`).

## Shared art

`media/` holds logos and project-page images only, so there is no private copy of shipped art. There is no `SetAtlas` call,
and no control outside the settings panel draws a word, a glyph or a Blizzard atlas where the catalog has a mark.

## Settings and documents

- 325 schema rows over seven page keys. Every page heading in `docs/settings-panel.md` and the count in `docs/schema.md` agree.
- *Container visibility* has its default, tooltip, schema line, README words, test and a smoke row (FILT-71) with a blank `Result:`.
- `docs/settings-panel.md` ends with `## Fixed by design`, twelve rows.
- README: H1 `# Aura Master (Retail and Forever)`, three linked badges, no numbered list, no library inventory. Usage is 1373 words in seven sub-sections, the longest 275. Credits name both shipped icon sets.
- The hub is 341 lines, and its longest section is the 57-line Documentation map. The map has its four tables, with no missing or dangling `.md`.
- Both quirks blocks match the v2.153.1 catalogs line for line.
- The register has five rows. No trigger has fired.
- The five probes in `docs/forever-probes.md` have blank `Result:` lines. They are the owner's.

## Gates run

| Check | Result |
|---|---|
| Suite, Retail profile | 2784 passed, 0 failed, 1 declared skip |
| Suite, WoW Forever profile | 2783 passed, 0 failed, 2 declared skips |
| `luacheck .` | 0 warnings, 0 errors in 256 files |
| Seed-contract tests | 458 passed |
| Complexity, sighted | 0 functions over CCN 15, max 15, 71599 NLOC, 7614 functions |
| Frame budgets | **5 of 76 over** (`AM-58`) |

## Release record

`2.2.0-release` is on `dee3e52` locally and on the remote. The newest test bundle, `20261226-134232`, is 56 commits behind
HEAD. That is normal mid-cycle, and this chain's battery runs later.
