# Candidates: LibKa0s v1.149.0 -> v1.150.0

Read from the library's `CHANGELOG.md` block v1.150.0, `docs/api/ForeverDB/version-12.6.3.1.1.2-docs.md` and
`docs/api/testkit/version-84-docs.md`.

## Delivered by the copy alone

- Kit revision 84: `assertDegradation` holds a ForeverDB stub's `RecipeTaught` to nil. No suite here stubs ForeverDB, so
  nothing changes in what the suites check.

## Candidates

None for this addon.

| Surface | What it is | Files here | Kind |
|---|---|---|---|
| `F.RecipeTaught(spellID)` (TradeCraft#8) | Who and what teaches a recipe | none | Forever-only file, pruned under `LibKa0s forever: no.`; this addon shows no recipes |

No module joined the library in this range, so the modules this addon does not use stand as the v1.148.0 bundle left them.
