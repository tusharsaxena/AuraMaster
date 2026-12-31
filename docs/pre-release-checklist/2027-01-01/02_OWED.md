# AuraMaster: owed before the release, 2027-01-01

## The owner, in game

Run these on the final build, after the doc fix.

- INSTALL-12 on Retail (docs/smoke-tests.md:150, result at :156): last passed 2026-12-25, before the 2.2.0 tag (B7).
- INSTALL-12 on WoW Forever (the same lines): last passed 2026-12-25 (B7).

The 20 blank rows (B8):

- INSTALL-13 (docs/smoke-tests.md:158), blank: the schema file split loads. New since the tag.
- STATE-6 (docs/smoke-tests.md:495), blank: settings that start something, while disabled. New since the tag.
- STATE-7 (docs/smoke-tests.md:504), blank: disabling ends test mode. New since the tag.
- STATE-8 (docs/smoke-tests.md:511), blank: disabling ends a Presets tab preview. New since the tag.
- DIAG-24 (docs/smoke-tests.md:735), blank: a container that cannot attach says what it waits for. New since the tag.
- DIAG-25 (docs/smoke-tests.md:742), blank: what shows, and why not. New since the tag.
- DIAG-26 (docs/smoke-tests.md:752), blank: a preset is one log line, and combat says what waits. New since the tag.
- DIAG-27 (docs/smoke-tests.md:760), blank: a setting and a refused word name what they mean. New since the tag.
- DIAG-28 (docs/smoke-tests.md:767), blank: the settings upgrade is in the login's log. New since the tag.
- FILT-71 (docs/smoke-tests.md:1555), blank: Container visibility. New since the tag.
- SETLAYOUT-11 (docs/smoke-tests.md:2737), blank: every row says its default. New since the tag.
- SETLAYOUT-12 (docs/smoke-tests.md:2745), blank: Use the skin's color says what wins. New since the tag.
- SETLAYOUT-13 (docs/smoke-tests.md:2751), blank: a text's rows gray with its Show. New since the tag.
- SETLAYOUT-14 (docs/smoke-tests.md:2756), blank: Layout's Mouse and Label rows. New since the tag.
- SETLAYOUT-15 (docs/smoke-tests.md:2762), blank: bar and icon names. New since the tag.
- SETLAYOUT-16 (docs/smoke-tests.md:2768), blank: the Pandemic tabs. New since the tag.
- SETLAYOUT-17 (docs/smoke-tests.md:2773), blank: swipe and effect names. New since the tag.
- SETLAYOUT-18 (docs/smoke-tests.md:2779), blank: the name label's font rows and the glow's skin color. New since the tag.
- FOREVER-11 (docs/smoke-tests.md:4028), blank: a gated category is absent (WoW Forever only). Its opening line changed since the tag.
- FADE-14 (docs/smoke-tests.md:4195), blank: Tool window scale names its four windows. New since the tag.

FADE-11 (docs/smoke-tests.md:4170) does not block, but its steps are new, so it is worth running with FADE-14.

No capture is owed (B11).

## The owner, a decision

No question is open in `docs/pre-release-checklist/attempt.json`.

- Confirm 2.3.0 (03_VERSION.md), or name another number.
- The interface numbers, Retail 120107 and Forever 16001, came from the chain. Say so if either client has moved on.
- Read the warnings: W1 (older smoke debt), W2 (open enhancements), W3 (screenshots older than the settings pages).

## A command

- `/dev-copilot:sync-docs` (B13): docs/module-map.md:70, 26 shims to 29.
- `/dev-copilot:wow-screenshot-showcase` (W3), only if the owner wants new screenshots.
- `/dev-copilot:wow-pre-release AuraMaster`, once the rows above are clear.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once the checklist reads ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then this checklist again with `after-bump`.
