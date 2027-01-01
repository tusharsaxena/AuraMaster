# AuraMaster: owed before the release, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

## The owner, in game

Nothing blocks. B7 and B8 were cleared on the owner's word of 2027-01-01 (e981328). No capture is owed (B11).

89 older checks are still not cleared (W1, listed in 01_CHECKLIST.md). They stop nothing. SKIN-35 (docs/smoke-tests.md:3089) and
SKIN-36 (:3093) are recorded as failed since 2026-11-02.

## The owner, a decision

No question is open in `docs/pre-release-checklist/attempt.json`.

- Confirm 2.3.0 (03_VERSION.md), or name another number.
- The interface numbers, Retail 120107 and Forever 16001, came from the chain. Say so if either client has moved on.
- Whether the owner's word of 2027-01-01 also covers the 89 older checks.
- Read the warnings: W1 (older smoke debt), W2 (open enhancements), W3 (screenshots older than the settings pages).

## A command

- `/dev-copilot:wow-screenshot-showcase` (W3), only if the owner wants new screenshots.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`. The checklist reads ready. `/dev-copilot:wow-release` runs the bump and the steps after it.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then this checklist again with `after-bump`.
