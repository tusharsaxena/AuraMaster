# 01 — Current state: Ka0s Aura Master (2026-12-31, third run)

## The run

- **Standard:** Ka0s WoW Addon Standard **v2.154.0 (2026-12-31)**, `master` at `e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60`.
- **Source:** fetched from raw GitHub: `AUDIT.md`, the index and all 33 section files. The sibling checkout `../WowAddonStandards` was clean, at the same commit as `ls-remote`, and `diff` against the fetched files was empty.
- **Repository:** `AuraMaster` on `feat/2026-12-30-pre-release` at `450e078bd0973eb4c860fa9e7a529c2584dd3eea`, clean tree.
- **Kind:** **Addon** (root `AuraMaster.toc`; a row in `standards/ADDONS.md`). The whole standard applies.
- **Clients:** `Retail · Forever`.
- **Previous audit:** `docs/audits/2026-12-31-2/`, at `2f89254`, against v2.153.1. IDs are reused. No new ID was needed.
- **Mode:** one step of a `/dev-copilot:wow-pre-release` chain. Only this folder was written.

## How this run was scoped

- **The standard moved by one rule:** the save box (standalone-windows, *Typed text is saved on Enter or Save*; `options-ui-§36`; anti-pattern #151). The other changes are counts and wording. That rule was measured in full.
- **The addon moved by ten commits.** Every changed line of its own Lua, and the changed tests and living docs, were read.
- **Measured again from nothing:** every gate, both frame-budget profiles, the vendored payload, the line endings, the disabled state from sixteen starting points under each hold, and the greps in `03_EVIDENCE.md`.
- Where a section and the files it covers are both unchanged and no check is named here, the readings of 2026-12-30 and the two of 2026-12-31 stand. They were not taken again.

## What changed since the last audit

- **AM-57 fixed** (`bfce4ce`): a stand-down now ends test mode and a Presets tab preview.
- **AM-58 fixed** (`85bdcdb`): each of the five ceilings was looked into and re-pinned with its reason.
- **D-1** (`7534711`): the name label's font rows and the glow's skin color say what they need and gray with their switch.
- Records and docs from the settings, debug, test-mode and docs steps, and the quirks stamps at v2.154.0.

## Layout, TOC and packaging

- The TOC lists all 72 of the addon's own Lua files, and nothing else of its own.
- `## Interface: 120107, 16001`, no load-gating line. `## IconTexture` names the addon's own 128 px logo.
- No authored file is over the 1500-line cap. The largest is `modules/Anchors.lua` at 1414. The hub's census says none.
- `.gitattributes` has `* text=auto eol=crlf`, both shebang carve-outs and 21 binary lines. 0 of 1673 tracked files disagree with it.
- `.pkgmeta` ignores every dev-only entry.

## Libraries

- **LibKa0s v1.152.0** (`CLAUDE.md:36`), icons line `:37`, `LibKa0s forever: no.` `:38`. The tag is on the remote now, at `dab58d1d`; the last audit found it local only.
- The ship folder differs from the tag only by the undeclared icons, the undeclared voice pack and the ten Forever files. `tests/_kit/` (revision 84) is identical.
- 96 tags vendored since the first re-vendor bundle, none unrecorded.

## Shared subsystems: descriptor plus stub

The debug console (`core/DebugLogSetup.lua:185`), options toolkit (`settings/OptionsSetup.lua:410`), dispatcher
(`settings/Slash.lua:615`), performance harness (`core/PerfSetup.lua:30`), launcher (`core/LauncherSetup.lua:87`),
lifecycle latch (`core/LifecycleSetup.lua:220`) and skin owner (`core/SkinSetup.lua:643`) all come from LibKa0s, and the
test framework is the vendored kit. The addon owns none of them, which is the compliant state. No stub changed, and
`tests/test_surface_parity.lua` passes.

## Text boxes (the new rule)

The addon has six text boxes and all six are on settings pages, where `options-ui-§36` asks for AceGUI's own box: container
name, frame name, custom template, the category rename and new-category boxes, and a read-only preview line. None is
`W.SaveBox`. Its own windows (the preset picker, and the library's skin picker, console and copy window) hold no box that
stores text, so it owes no save box.

## The disabled state, measured again

- **One latch, two holds.** In all sixteen states, under each hold, the only registration left is the settings page's own `ContainersChanged` refresh, which `slash-commands-§7` records and does not rule on.
- **Test mode and previews now end.** After a disable both are off and the player's containers are stored again. A preview combat had held is restored when the fight ends, and the one pending registration goes with it.
- **No feature timer is left armed, and nothing the addon draws stays up.** What is left is listed in `03_EVIDENCE.md`, E-2.
- **Six game events sent after each disable** changed no stored value and printed nothing.
- **The slash surface:** every reserved verb, `config`, the bare `/am` and the schema CLI answer. The feature verbs give one refusal line.
- `tests/test_disabled.lua` carries all ten steps, with a `red under` comment on steps 3, 6 and 10.

## Shared art

`media/` holds logos and project-page images only, so there is no private copy of shipped art. There is no `SetAtlas` call,
and no control outside the settings panel draws a word, a glyph or a Blizzard atlas where the catalog has a mark. The plain
*x* in `settings/PresetPicker.lua` is the fallback for an install without the library.

## Documents

- README: H1 `# Aura Master (Retail and Forever)`, three linked badges, no numbered list, no library inventory. Usage is 1373 words in seven sub-sections, the longest 275. Credits name both shipped icon sets.
- The hub is 341 lines; its longest section is the 57-line Documentation map, with its four tables and no missing or dangling `.md`.
- Both quirks blocks are stamped v2.154.0 and match the published catalogs line for line.
- The register has five rows. No trigger has fired, and no cited rule changed.
- New smoke rows (STATE-7, STATE-8, SETLAYOUT-18, FADE-11) have blank results, which are the owner's to fill.

## Gates run

| Check | Result |
|---|---|
| Suite, Retail profile | 2788 passed, 0 failed, 1 declared skip |
| Suite, WoW Forever profile | 2787 passed, 0 failed, 2 declared skips |
| `luacheck .` | 0 warnings, 0 errors in 256 files |
| Seed-contract tests | 458 passed |
| Complexity, sighted | 0 functions over CCN 15, max 15, 71693 NLOC, 7624 functions |
| Frame budgets, Retail and Forever | 76 checks, 0 over, on each |

## Release record

`2.2.0-release` is on `dee3e52` locally and on the remote. The newest test bundle, `20261226-134232`, is 66 commits behind
HEAD. That is normal mid-cycle, and this chain's battery runs later.
