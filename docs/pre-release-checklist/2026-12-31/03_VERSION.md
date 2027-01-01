# AuraMaster: version proposal, 2026-12-31

- Base: 2.2.0 (TOC `## Version:` at 2.2.0-release)
- Proposed: **2.3.0** (minor). The owner confirms it.
- Set by: 347de52 "RV-AM: re-vendor LibKa0s v1.148.0 and add Tool window scale"
- Flags (default keys removed): none
- Not major: no stored setting, slash verb or API member was removed or renamed. `settings/Slash.lua` did not change.

No level was raised or lowered from the helper's. Accepting the open questions can add more for players (a visibility rule per
container, for one). The level stays minor then, and the notes are drafted again.

## Every commit since 2.2.0-release

- c6914dd TS-2026-12-30: test and sim re-look, nothing to fix: none (touches only paths .pkgmeta ignores)
- 61cefba DBG-2026-12-30: debug coverage, awaiting rulings: none (touches only paths .pkgmeta ignores)
- 0efcafc Seeds: freeze Retail 12.1.7.71586 and Forever 1.60.1.71619, awaiting rulings: none (touches only paths .pkgmeta ignores)
- ee7536e Seeds (forever): rule Power Infusion out of Offensive cooldowns: none (touches only paths .pkgmeta ignores)
- 0397a21 SET-2026-12-30: settings review, awaiting rulings: none (touches only paths .pkgmeta ignores)
- 4c0b358 AUD-2026-12-30: standards audit against v2.153.1: none (touches only paths .pkgmeta ignores)
- 30e77ca Re-vendor LibKa0s v1.150.0: none (touches only paths .pkgmeta ignores)
- 76eb470 Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call: none (touches only paths .pkgmeta ignores)
- 65309a6 R2-AM: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows: patch (reads as a fix, re-vendor or wording change); patch confirmed: the wording of that row's tooltip
- efb5a69 Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch: none (touches only paths .pkgmeta ignores)
- 347de52 RV-AM: re-vendor LibKa0s v1.148.0 and add Tool window scale: minor (adds default key(s) fade, toolScale); confirmed: `settings/General.lua` shows a new row a player can set (`general.toolScale`). The helper also names `fade`, which 2.2.0 already had; only `toolScale` is new
- 51e42a2 Link the README's License, Standard and Tests badges (LibKa0s#174): patch (player files changed, nothing new named)
- 71d02ba Re-vendor LibKa0s v1.145.0: no change in game: patch (reads as a fix, re-vendor or wording change)
- 2c62b8a Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game: none (touches only paths .pkgmeta ignores)
- cd7b4af Showcase: publish to CurseForge: patch (player files changed, nothing new named)
- 2d8a747 Showcase: render the deck: none (touches only paths .pkgmeta ignores)
- 1e30eb2 Re-vendor LibKa0s v1.143.0: no visible change: patch (reads as a fix, re-vendor or wording change)

## Release notes, drafted by this check

> - Added Tool window scale on General → Window, which sizes the debug console, the copy and performance windows and the skin picker from 0.5 to 2. Your containers keep their size<br>- More settings tooltips now say what the default is, such as Master scale and a bar's Background opacity

Two highlights, not three: the rest of the range is re-vendors with no visible change, docs, tests and records. Range:
2.2.0-release..HEAD, 17 commits without merges. The wording was read against the list of machine-writing signs in documentation-§1.

- Tool window scale: 347de52, 65309a6
- Defaults in tooltips: 347de52

No perf sentence: the addon ships `tests/perf.lua`, and no battery has run for 2.3.0 yet.
