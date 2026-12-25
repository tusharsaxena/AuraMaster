# Summary: LibKa0s v1.141.0 -> v1.142.0

- **Tag:** v1.141.0 -> v1.142.0 (pushed tag, commit `5c3c73b7`), base from the CLAUDE.md provenance line (a
  provenance-only roll at `8006508`; the payload matched v1.141.0). Kit revision 81 unchanged. Moved minors: Callout
  8 -> 9, CalloutSettings 7 -> 8, WaypointArrow 5 -> 6, WaypointArrowSettings 3 -> 4, Toast 5 -> 6, Feed 5 -> 6,
  FeedModel 9 -> 10, FeedInput 3 -> 4. No cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The tag's prune removed the undeclared icons,
  `media/sounds` and the eight Forever files the copy brought back. The TOC names no `LibKa0sForever.xml` (unchanged).
  No README credit change (same icon sets), no dead stub mirror, no provenance split, no refresh file.
- **Delivered free (class A):** the four new minors load, but the addon looks up none of those majors, so nothing a
  player sees changes.
- **Blockers:** none.
- **Adopted:** none. **Deferred:** the Callout, WaypointArrow, Toast and Feed opacity/sound/tag-size settings (C1-C4),
  to the addon's next settings coverage pass. No issues filed (run instruction).
- **Gate (all through `ka0s-bounded`):** `lua tests/run.lua` 2733 passed / 0 failed / 1 skipped (2734, 16 shards);
  `KA0S_KIT_CLIENT=forever` 2732 / 0 / 2 skipped (2734); the same two with `--jobs auto` identical; `luacheck .`
  0 warnings / 0 errors in 252 files; `python3 -m pytest -q tools/spell-research` 458 passed; `lua tests/perf.lua`
  exit 0, 76 checks, 0 over on one run. Two other runs under a host load average of 13 to 18 went 1 over on
  wall-clock ms only (`previewWarm20` 10.5/10 ms, `testModeFill20` 10.0/10 ms; bytes/api/frames within budget), a
  different check each time, in no surface the moved files touch. Test count unchanged, so `docs/test-cases.md` and
  the README badge stay in step.
