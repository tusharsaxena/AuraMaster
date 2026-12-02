Delta: LibKa0s v1.109.0 -> v1.113.0 (span: v1.109.0 v1.111.0 v1.112.0 v1.113.0)

Written 2026-12-01 by RV124-AM, beside `../2026-12-01-v1.124.0/`. A records-only back-fill: the tags this addon vendored after its newest bundle (`../2026-11-20-v1.108.0/`) without a bundle of their own. No code, library or kit file moved because of it.

## Listing

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)   # 2026-09-12
# the audit's walk over libs/LibKa0s and tests/_kit since the horizon, plus the CLAUDE.md commits that roll the line
grep -vxF -f recorded.txt vendored.txt
```

Output:

```
v1.109.0
v1.111.0
v1.112.0
v1.113.0
```

The re-vendor commits, from `git log --format='%h %s' -- CLAUDE.md`:

- v1.109.0: d21c58b "FU-RV-AM: Re-vendor LibKa0s v1.109.0 (kit revision 59) and standard v2.117.0", base v1.108.0; re-copied from the re-cut tag by 7ca6bb7.
- v1.111.0: 816730a "SRC-AM-01: Re-vendor LibKa0s v1.111.0 (a strip's right-click opens what its gear opens)", base v1.109.0 (v1.110.0 was never vendored here).
- v1.112.0: ab85d03 "FB-AM-01: Re-vendor LibKa0s v1.112.0 (preview stand-in, FollowColor, companion header, High Contrast HUD shadow)", base v1.111.0.
- v1.113.0: ae9b208 "FB2-AM-01: Re-vendor LibKa0s v1.113.0 (sim start shows the panel, selected row color, sample crowd)", base v1.112.0; re-copied from the re-cut tag by 5d2bf4f.
