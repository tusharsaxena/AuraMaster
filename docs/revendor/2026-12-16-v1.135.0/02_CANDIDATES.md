# 02 Candidates: LibKa0s v1.134.0 -> v1.135.0

Sources: `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`, the `## v1.135.0 — 2026-12-16` block of LibKa0s `CHANGELOG.md`, LibKa0s `docs/releasing.md` step 8's v1.135.0 paragraph, and the run's grip brief (Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/plan-data/grip-brief.md`).

## Class A: reached the addon on the re-vendor alone (delivered, not offered)
- The library's own resizable windows (the debug console, the perf panel) carry Core 22's grip; neither takes a host lock here.

## Class B: host change required
- **B1. A locked window hides its resize grip** (R8B-LK1, Core 22 `isLocked` + `SyncResizeGrips`): adopted only where a host builds a lockable resizable window. This addon builds no resize grip of its own (`grep -rnE 'MakeResizable|resizeGrip|StartSizing|SetResizable|gripShown|SetGrip|opts\.resize' core modules settings` prints nothing; the brief's table lists AuraMaster under "all others: no grip of their own"). Not applicable.

## Class C: whole-module adoption
None. No major is new.

## Blockers (3g)
None.
