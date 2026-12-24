Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK (AuraMaster) of Ka0sAddonsCommonTasks' pre-release remediation run (branch
`feat/2026-12-24-pre-release-remediation`). The tag is pushed (`git -C ../LibKa0s ls-remote --tags origin v1.141.0`
prints `10822a12…`), so this is a new re-vendor, not a refresh.

## Base (3a, 3b)

- `grep -n '[Bb]undles' CLAUDE.md` -> `CLAUDE.md:36` named v1.140.1 before this run.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `ec45e14` (LN-RV2-AuraMaster: re-vendor LibKa0s v1.140.1),
  whose `CLAUDE.md` names v1.140.1. The two agree. No CLAUDE.md commit since rolled the line.
- Payload against the claimed tag (`git -C ../LibKa0s archive v1.140.1 LibKa0s testkit`, `diff -rq --strip-trailing-cr`):
  the only differences are the declared prunes (undeclared icons, the 362 voice-pack files, the seven
  `LibKa0sForever.xml` files under `forever: no`). Kit: no difference.
- Step 0 for this addon: newest single-tag bundle `2026-12-23-v1.140.1` states base v1.140.0; the provenance at
  `ec45e14^` names v1.140.0. ok, no base correction.

## Range

`git -C ../LibKa0s log --oneline v1.140.1..v1.141.0`:

    93ce128f LK-TOY-REC: v1.141.0's release record
    e26471e9 LK-TOY-REL: v1.141.0
    efb3c099 LK-TOY-1: ForeverDB.IsToy (ForeverDB 11), with the world-to-map peel (ForeverDBSpots 1, key 11.4.3.1)
    df4c0da9 Merge branch 'feat/2026-12-23-load-notices'

`git -C ../LibKa0s diff --stat v1.140.1 v1.141.0 -- LibKa0s testkit tools`:

    LibKa0s/ForeverDB.lua      | 313 +++-----
    LibKa0s/ForeverDBSpots.lua | 324 ++++++++ (new)
    LibKa0s/LibKa0sForever.xml |   1 +

## Per-file minors (3c)

The 3c loop over the tag's `LibKa0s.xml` prints no row whose old and new constants differ: every file
`LibKa0s.xml` loads is at its v1.140.1 minor. The moved files are all in `LibKa0sForever.xml` (ForeverDB 10 -> 11,
ForeverDBSpots new at 1), which this addon prunes. No cross-major skew.

## Diffs (3d)

Before the prune, `diff -r --strip-trailing-cr` and `diff -r` of the extract against `libs/LibKa0s` and
`tests/_kit` were all empty. After the prune the only differences are the undeclared icons, `media/sounds/callout`
and the eight Forever files (3k).

## Consumption, kit, contract (3e, 3f, 3g)

- No major this addon looks up moved a minor. ForeverDB is not looked up
  (`grep -rnE 'ForeverDB|Recipes|GatherNodes' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` -> no hits).
- Kit: `Kit.VERSION = 81` on both sides (`grep -n 'Kit.VERSION'`), unchanged; the pairing rule holds by the
  whole-folder copy.
- `grep -rn '__Attach[A-Za-z]*' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` -> 0 sites.

**Blockers:** none.

## Span (3h)

`vendored.txt` minus `recorded.txt` is empty: no span bundle.

## Icons, tests, Forever (3i, 3j, 3k)

- `LibKa0s icons:` at `CLAUDE.md:37`, the next line under the provenance line, kept unchanged.
- No suite assumes the whole icon folder beyond what the v1.138.0 run already settled.
- `LibKa0s forever: no.` at `CLAUDE.md:38`, kept. No ForeverDB/Recipes/GatherNodes reader in the addon, so `no` is
  right. The tag's `LibKa0sForever.xml` now lists `ForeverDBSpots.lua` too; the tag's `tools/prune-icons.lua` reads the
  line and removed all eight listed files (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
  `ForeverDBSpots.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`).
  `AuraMaster.toc:29` loads `libs\LibKa0s\LibKa0s.xml` only and names no `LibKa0sForever.xml`: unchanged.
