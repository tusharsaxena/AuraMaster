Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK (AuraMaster) of Ka0sAddonsCommonTasks' pre-release remediation round 2 (branch
`feat/2026-12-25-pre-release-remediation-2`). The tag is pushed (`git -C ../LibKa0s ls-remote --tags origin v1.142.0`
prints `fbbd6953…`, commit `5c3c73b7`), so this is a new re-vendor, not a refresh.

## Base (3a, 3b)

- `grep -n '[Bb]undles' CLAUDE.md` -> `CLAUDE.md:36` named v1.141.0 before this run.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `ec45e14` (LN-RV2-AuraMaster: re-vendor LibKa0s v1.140.1),
  whose `CLAUDE.md` names v1.140.1. `git log ec45e14..HEAD -- CLAUDE.md` shows `8006508` (PRR-LK: re-vendor LibKa0s
  v1.141.0), a provenance-only roll: v1.141.0 moved only files `LibKa0sForever.xml` loads, which `forever: no` prunes.
- Payload against the claimed tag (`git -C ../LibKa0s archive v1.141.0 LibKa0s testkit`, `diff -rq --strip-trailing-cr`):
  the only differences are the declared prunes (undeclared icons, `media/sounds`, the eight `LibKa0sForever.xml`
  files). Kit: no difference. `payload-matches`: the base is v1.141.0.
- Step 0 for this addon: newest single-tag bundle `2026-12-24-v1.141.0` states base v1.140.1; the provenance at
  `8006508^` names v1.140.1. ok, no base correction.

## Range

`git -C ../LibKa0s log --oneline v1.141.0..v1.142.0`: 19 commits, all `PIL-COV-LK` / `PIL-BLD-LK` (the library's
settings coverage pass, LibKa0s#164) plus the v1.141.0 merge.

`git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit tools`:

    LibKa0s/Callout.lua               | 53 ++++++++++++++++++++++++++++-------
    LibKa0s/CalloutSettings.lua       | 22 ++++++++++++++-
    LibKa0s/Feed.lua                  |  8 +++++-
    LibKa0s/FeedInput.lua             | 12 ++++++--
    LibKa0s/FeedModel.lua             |  7 ++++-
    LibKa0s/Toast.lua                 | 59 +++++++++++++++++++++++++++++++++++----
    LibKa0s/WaypointArrow.lua         | 25 +++++++++++++++--
    LibKa0s/WaypointArrowSettings.lua | 17 +++++++++--

## Per-file minors (3c)

The 3c loop over the tag's `LibKa0s.xml`, rows whose constants differ:

| File | Old | New |
|---|---|---|
| Callout.lua | Callout-1.0 8 | 9 |
| CalloutSettings.lua | SETTINGS_MINOR 7 | 8 |
| WaypointArrow.lua | WaypointArrow-1.0 5 | 6 |
| WaypointArrowSettings.lua | SETTINGS_MINOR 3 | 4 |
| Toast.lua | Toast-1.0 5 | 6 |
| Feed.lua | Feed-1.0 5 | 6 |
| FeedModel.lua | MODEL_MINOR 9 | 10 |
| FeedInput.lua | INPUT_MINOR 3 | 4 |

Every other file at its v1.141.0 minor. No cross-major skew (whole-folder copy).

## Diffs (3d)

After the copy and before the prune: no `differ` line and no `Only in libs/LibKa0s` line against the extract, in
either payload, content or bytes. After the prune (`diff -rq` of the extract against `libs/LibKa0s`) the only lines are
`Only in <scratch>/LibKa0s` for undeclared icons, `media/sounds` and the eight Forever files (1654 lines, none
outside those). `diff -rq <scratch>/testkit tests/_kit` is empty.

## Consumption, kit, contract (3e, 3f, 3g)

- `grep -rhoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0"' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit
  --exclude-dir=tests .`: the addon looks up Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options,
  Perf, Pool, Schema, Skin, Slash, Stepper and Widgets. None of the four majors that moved (Callout, WaypointArrow,
  Toast, Feed) is looked up, and no addon test pins their minors
  (`grep -rnE 'Callout|Toast|WaypointArrow|Feed' tests --exclude-dir=_kit` finds only the addon's own preset
  call-out helpers).
- Kit: `Kit.VERSION = 81` on both sides, unchanged; the pairing rule holds by the whole-folder copy.
- `grep -rn '__Attach[A-Za-z]*' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` -> 0 sites.

**Blockers:** none.

## Span (3h)

Every vendored tag since the store's horizon has a bundle; no span bundle.

## Icons, tests, Forever (3i, 3j, 3k)

- `LibKa0s icons:` at `CLAUDE.md:37`, the next line under the provenance line, kept unchanged.
- 3j: `tests/test_optionssetup.lua:501` opens `info.tga`, a declared name; nothing assumes the whole folder.
- `LibKa0s forever: no.` at `CLAUDE.md:38`, kept (no ForeverDB/Recipes/GatherNodes reader in the addon). The tag's
  `tools/prune-icons.lua` reads the line and removed all eight listed files. `AuraMaster.toc:29` loads
  `libs\LibKa0s\LibKa0s.xml` only: unchanged.
