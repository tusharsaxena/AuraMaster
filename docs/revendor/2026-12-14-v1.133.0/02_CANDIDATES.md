# 02 Candidates: LibKa0s v1.132.0 -> v1.133.0

Sources: `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0` (4 commits, all LK-139), the `## v1.133.0 — 2026-12-14` block of LibKa0s `CHANGELOG.md`, and `docs/api/DebugLog/version-24.17.2.6-docs.md`.

## Class A: reached the addon on the re-vendor alone (delivered, not offered)
- **The debug console's minimize mark and fold** (LK-139, LibKa0s#139, ruling D9; DebugLogWindow minor 6). `/am debug`'s console title bar reads Copy | Clear | minimize | settings | close, and the mark folds the console to its title bar for the session (the log, scrollbar, footer and grip hide; the width never moves; no saved state). The host passes nothing new. Its two faces need `expand` and `minimise` on the `LibKa0s icons:` line, added in the re-vendor commit (01_DELTA.md, 3i).

## Class B: host change required
None. The M6 rollout's adoption (the stock mark on a host's own titled windows) does not apply here: the survey carved every surface of this addon out. The containers are HUD displays with no title band (ruling D8), and the preset picker is a popup (ruling D7).

## Class C: whole-module adoption
None. No major is new.

## Blockers (3g)
None.
