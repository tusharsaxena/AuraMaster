# AuraMaster: version proposal, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

- Base: 2.2.0 (TOC `## Version:` at 2.2.0-release)
- Proposed: **2.3.0** (minor). The owner confirms it.
- Set by: 0e28227 "D-1 + D-2 + D-3: Container visibility, the fixed-by-design register and the kept grid" and
  347de52 "RV-AM: re-vendor LibKa0s v1.148.0 and add Tool window scale"
- Flags (default keys removed): none
- Not major: no stored setting, settings row or slash verb was removed. No level was raised or lowered from the helper's.

## Every commit since 2.2.0-release

- d2c9a8d Record release checklist 2027-01-01: none (touches only paths .pkgmeta ignores)
- e981328 Smoke tests: the open release checks passed, the owner's word 2027-01-01: none (touches only paths .pkgmeta ignores)
- 74bc536 Docs: regenerate test-cases.md for the current file count: none (touches only paths .pkgmeta ignores)
- 5a98602 Docs: correct the shim, category and filter-group counts: none (touches only paths .pkgmeta ignores)
- 299b9b1 Record release checklist 2027-01-01: none (touches only paths .pkgmeta ignores)
- 6ee950a Record automated tests 20270101-035054 for 2.3.0: none (touches only paths .pkgmeta ignores)
- bf0df85 AM-59: set the new re-check trigger for ContainerManager.lua: none (touches only paths .pkgmeta ignores)
- b4b0379 AUD-2026-12-31-3: standards audit against v2.154.0, no new finding: none (touches only paths .pkgmeta ignores)
- 450e078 Docs: the quirks catalogs carry the standard's v2.154.0 stamp: none (touches only paths .pkgmeta ignores)
- 5164a88 Pre-release: the owner's answers to the last list, 2026-12-31: none (touches only paths .pkgmeta ignores)
- 307fd1f Docs: sync with the code after the stand-down, settings and save-box commits: none (touches only paths .pkgmeta ignores)
- b2fb25a TS-2026-12-31-2: test and sim re-look; the docs say a stand-down ends test mode: none (touches only paths .pkgmeta ignores)
- 834ad8c DBG-2026-12-31-2: debug coverage after the stand-down fix, nothing to fix: none (touches only paths .pkgmeta ignores)
- 7fde535 SETTINGS: review the panel once more after the save boxes came out, nothing to rule: none (touches only paths .pkgmeta ignores)
- 7534711 D-1 (2026-12-31): the name label's font rows and the glow's skin color say what they need: patch (player files changed, nothing new named)
- 85bdcdb AM-58: the five frame-budget ceilings, each looked into and re-pinned: none (touches only paths .pkgmeta ignores)
- bfce4ce AM-57: a stand-down ends test mode and a Presets tab preview: patch (player files changed, nothing new named)
- dc9d69d AUD-2026-12-31-2: standards audit against v2.153.1, two small new findings: none (touches only paths .pkgmeta ignores)
- 2f89254 Pre-release: the owner's answers to the second list, 2026-12-31: none (touches only paths .pkgmeta ignores)
- bc0b1b1 SB-SET: Re-vendor LibKa0s v1.152.0; the settings text boxes are plain again: patch (reads as a fix, re-vendor or wording change)
- 1a0fa09 README names the addon-wide sliders and the text animation; one comment corrected: patch (player files changed, nothing new named)
- 8998250 README: the description in two paragraphs (documentation-§1 item 3): patch (player files changed, nothing new named)
- c73ba48 Docs: sync with the code after the debug, settings and split commits: none (touches only paths .pkgmeta ignores)
- 0192ad5 TS-2026-12-31: test and sim re-look, nothing to fix: none (touches only paths .pkgmeta ignores)
- 9e2d53e DBG-2026-12-31: debug coverage after the fixes, nothing to fix: none (touches only paths .pkgmeta ignores)
- 1faa3ef DC-1 to DC-16: build the debug coverage rows the owner approved: patch (player files changed, nothing new named)
- 44e630d SETTINGS: review the panel again after its last decisions and the save boxes: none (touches only paths .pkgmeta ignores)
- baf1dfd D-5 to D-11: settings rows say what switches them off, gray with it, and read plainly: patch (player files changed, nothing new named)
- 0e28227 D-1 + D-2 + D-3: Container visibility, the fixed-by-design register and the kept grid: minor (adds default key(s) visibility); confirmed: a new row a player can set (`filter.visibility`)
- ff8552b D-4: every settings row says its default in the tooltip: patch (player files changed, nothing new named)
- a29dfaf DEAD:core/Constants.lua:C.FONT_MONO_NAME: remove the unused constant: patch (player files changed, nothing new named)
- 8c169ed AM-42: split settings/Schema.lua and track the other eleven watch-list files: patch (player files changed, nothing new named)
- 890896b AM-25: move the event table out of the hub into docs/data-flow.md: none (touches only paths .pkgmeta ignores)
- 5dd2dff AM-52: the preset picker drops its two subscriptions with its window: patch (player files changed, nothing new named)
- 4199454 AM-53: the Presets tab and Pick a frame refuse while the addon is stood down: patch (player files changed, nothing new named)
- 082e1bb AUD-2026-12-31: standards audit against v2.153.1, one new finding: none (touches only paths .pkgmeta ignores)
- b8f736b Re-vendor LibKa0s v1.151.1; Defaults keeps unsaved text in Name: patch (reads as a fix, re-vendor or wording change)
- 3a11397 Spell categories: re-validation against Retail 12.1.7.71586 and Forever 1.60.1.71619 (2026-12-30): patch (player files changed, nothing new named)
- fa150e7 SB-REV: the older smoke steps for the category boxes describe the save boxes: patch (player files changed, nothing new named)
- dcdead8 SB-AM-04: name one test function the complexity reader could not see: none (touches only paths .pkgmeta ignores)
- a240d3f SB-AM-03: the category name boxes store on Enter or their button and show whether they did: patch (player files changed, nothing new named)
- c20968d SB-AM-02: the panel's text rows keep unsaved text per container and show a save: patch (player files changed, nothing new named)
- 1f50da7 SB-AM-01: re-vendor LibKa0s v1.151.0: patch (reads as a fix, re-vendor or wording change)
- 89da45a Docs: the pre-release docs step, held for the seed rulings: none (touches only paths .pkgmeta ignores)
- 2951dfd Pre-release: LibKa0s findings filed upstream: none (touches only paths .pkgmeta ignores)
- 84006e5 Pre-release: the owner's answers of 2026-12-31: none (touches only paths .pkgmeta ignores)
- 350df3b Record release checklist 2026-12-31: none (touches only paths .pkgmeta ignores)
- c6914dd TS-2026-12-30: test and sim re-look, nothing to fix: none (touches only paths .pkgmeta ignores)
- 61cefba DBG-2026-12-30: debug coverage, awaiting rulings: none (touches only paths .pkgmeta ignores)
- 0efcafc Seeds: freeze Retail 12.1.7.71586 and Forever 1.60.1.71619, awaiting rulings: none (touches only paths .pkgmeta ignores)
- ee7536e Seeds (forever): rule Power Infusion out of Offensive cooldowns: none (touches only paths .pkgmeta ignores)
- 0397a21 SET-2026-12-30: settings review, awaiting rulings: none (touches only paths .pkgmeta ignores)
- 4c0b358 AUD-2026-12-30: standards audit against v2.153.1: none (touches only paths .pkgmeta ignores)
- 30e77ca Re-vendor LibKa0s v1.150.0: none (touches only paths .pkgmeta ignores)
- 76eb470 Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call: none (touches only paths .pkgmeta ignores)
- 65309a6 R2-AM: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows: patch (reads as a fix, re-vendor or wording change)
- efb5a69 Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch: none (touches only paths .pkgmeta ignores)
- 347de52 RV-AM: re-vendor LibKa0s v1.148.0 and add Tool window scale: minor (adds default key(s) fade, toolScale); confirmed: a new row, `general.toolScale`. The helper also names `fade`, which 2.2.0 already had
- 51e42a2 Link the README's License, Standard and Tests badges (LibKa0s#174): patch (player files changed, nothing new named)
- 71d02ba Re-vendor LibKa0s v1.145.0: no change in game: patch (reads as a fix, re-vendor or wording change)
- 2c62b8a Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game: none (touches only paths .pkgmeta ignores)
- cd7b4af Showcase: publish to CurseForge: patch (player files changed, nothing new named)
- 2d8a747 Showcase: render the deck: none (touches only paths .pkgmeta ignores)
- 1e30eb2 Re-vendor LibKa0s v1.143.0: no visible change: patch (reads as a fix, re-vendor or wording change)

## Release notes, drafted by the chain's version step

> - Added Container visibility under Filters → Situations: show a container always, only in combat or only out of combat. General visibility still applies to every container as well<br>- Added Tool window scale on General → Window, which resizes the debug console, the copy and performance windows and the skin picker. Your containers keep their size<br>- Settings tooltips now give the default value, and settings that do nothing until another one is on are grayed out and name the one they need. A few have clearer names: Swipe darkness is now Swipe opacity<br>- Fixed test mode and preset previews staying active after you disabled the addon. Disabling it now ends both and puts your own containers back, after the fight if you're in combat<br>- Updated the list that turns a spell you type into the aura it applies, for patch 12.1.7 and the current WoW Forever build

The version step ran the wording check of documentation-§1; the text is copied here unchanged. Range: 2.2.0-release..HEAD, 64 commits
without merges.

- Container visibility: 0e28227
- Tool window scale: 347de52, 65309a6
- Defaults, grayed rows and names: ff8552b, baf1dfd, 7534711
- Test mode and previews end on disable: bfce4ce
- The cast-to-aura list: 3a11397

No perf sentence: the perf suite ran and passed for 2.3.0.
