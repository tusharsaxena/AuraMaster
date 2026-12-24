# Summary: LibKa0s v1.140.1 -> v1.141.0

- **Tag:** v1.140.1 -> v1.141.0 (pushed tag, commit `10822a12`), base from the CLAUDE.md provenance line, agreeing
  with the last payload commit `ec45e14`. Kit revision 81 unchanged. Every file `LibKa0s.xml` loads is at its v1.140.1
  minor; the moved files (ForeverDB 10 -> 11, new ForeverDBSpots 1) load only through `LibKa0sForever.xml`. No
  cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The tag's prune removed the 362 voice-pack files
  and the undeclared icons the copy brought back, and the eight Forever files, `ForeverDBSpots.lua` new among them. The
  TOC names no `LibKa0sForever.xml` (unchanged). After the prunes the shipped payload is byte-identical to the one
  before, so the commit carries the provenance line and this bundle only. No README credit change, no dead stub
  mirror, no provenance split, no refresh file.
- **Delivered free (class A):** nothing that loads here.
- **Blockers:** none.
- **Adopted:** none. **Declined:** C1 ForeverDB 11 / ForeverDBSpots 1 (`IsToy`), never, structural (no item, toy or
  map-spot surface; `forever: no`, settled at v1.138.0). Not filed by this run; the lead files issues.
- **Gate (all through `ka0s-bounded`):** `lua tests/run.lua` 2733 passed / 0 failed / 1 skipped (2734, 16 shards);
  `KA0S_KIT_CLIENT=forever` 2732 / 0 / 2 skipped (2734); the same two with `--jobs auto` identical; `luacheck .`
  0 warnings / 0 errors in 252 files; `python3 -m pytest -q tools/spell-research` 458 passed; `lua tests/perf.lua`
  exit 0, 76 checks, 0 over on two runs. Two earlier runs under a host load average of about 26 went 1 over on
  wall-clock ms only (`testModeFill20` 11.2/10 ms; every bytes/api/frames figure within budget), with no loaded file
  changed. Test count unchanged, so `docs/test-cases.md` and the README badge stay in step.
