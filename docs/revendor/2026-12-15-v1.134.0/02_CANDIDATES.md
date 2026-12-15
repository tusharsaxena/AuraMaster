# 02 Candidates: LibKa0s v1.133.0 -> v1.134.0

Sources: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`, the `## v1.134.0 — 2026-12-15` block of LibKa0s `CHANGELOG.md`, `docs/api/Widgets/version-32.4.7.19.3.8.8.9.6.2.3.1.1-docs.md`, `docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2-docs.md`, and the run's host brief (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/plan-data/api-brief.md`).

## Class A: reached the addon on the re-vendor alone (delivered, not offered)
- **The library's own windows fade** (LK-FADE): the debug console and its copy window, the perf panel, fading in and out with the library defaults until the host registers its config (FF-2 registers it); the skin picker and the icon browser fade in.

## Class B: host change required
- **B1. The fade on this addon's own frames and the Window tab** (LK-FADE, LibKa0s#98, calls C1-C5, C8): `W.RegisterFade`, `O.FadeRows{ base = "general" }` on a General > Window tab, defaults in `defaults/Profile.lua`, and `W.FadeShow` / `W.FadeHide` / `W.FadeShown` on the preset picker window and each container's anchor.
- **B2. The fold's mode marker** (LK-FOLD, call C6): adopted where a host hand-builds a folded mode word. This addon builds no `W.Fold` and no folded word (`grep -rn 'W.Fold\|modeBadge' core modules settings` prints nothing; its containers are HUD displays with no title band, ruling D8 of the 2026-12-13 minimize rollout). Not applicable.

## Class C: whole-module adoption
None. No major is new.

## Blockers (3g)
None after the Options stub's `FadeRows` line.
