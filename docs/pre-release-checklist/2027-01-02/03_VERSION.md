# AuraMaster: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in 916af6d1. The owner confirmed it on 2027-01-02.
- Set by:
  - 0e28227e2d D-1 + D-2 + D-3: Container visibility, the fixed-by-design register and the kept grid
  - 347de5220f RV-AM: re-vendor LibKa0s v1.148.0 and add Tool window scale

The whole proposal is in the ready record: `git show 916af6d1^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Added Container visibility under Filters → Situations: show a container always, only in combat or only out of combat. General visibility still applies to every container as well
- Added Tool window scale on General → Window, which resizes the debug console, the copy and performance windows and the skin picker. Your containers keep their size
- Settings tooltips now give the default value, and settings that do nothing until another one is on are grayed out and name the one they need. A few have clearer names: Swipe darkness is now Swipe opacity
- Fixed test mode and preset previews staying active after you disabled the addon. Disabling it now ends both and puts your own containers back, after the fight if you're in combat
- Updated the list that turns a spell you type into the aura it applies, for patch 12.1.7 and the current WoW Forever build
