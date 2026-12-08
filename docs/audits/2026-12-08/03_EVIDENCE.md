# 03 — Evidence: Ka0s Aura Master (2026-12-08)

Every command below ran from the repo root at `cd2c50e` on a clean tree, on 2026-12-08. Each one states
what it swept and what it left out. Each `file:line` citation was re-read before it was written down, and
the quoted text is what the line actually says.

## E-1 — The TOC-derived load list (the runtime scope)

```sh
loadlist() { find . -maxdepth 1 -name '*.toc' -exec cat {} + | tr -d '\r' | grep -v '^#' | grep -iE '\.lua[[:space:]]*$' \
  | sed 's|\\|/|g; s/[[:space:]]*$//' | grep -v '^libs/' | sort -u; }
loadlist | wc -l      # -> 71
```

**Scope.** The authored `.lua` files the root TOC loads. It excludes `libs/`, every `tests/` file and
every `tools/` file, none of which the client loads. Every runtime grep below (E-5, E-6) runs over this
list.

## E-2 — The standard source

```
git -C ../WowAddonStandards status --porcelain            # (empty)
git -C ../WowAddonStandards rev-parse HEAD                # 969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
git -C ../WowAddonStandards ls-remote origin refs/heads/master   # 969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
head -1 ../WowAddonStandards/standards/standards/../STANDARDS.md # "# Ka0s WoW Addon Standard (v2.127.0, 2026-12-07)"
```

`standards/ADDONS.md:20`:
`| Ka0s Aura Master | ../../AuraMaster/ | … | Retail · Forever | Enabled · Locked · Test mode | test | none |`

## E-3 — Lint and the headless suite

```
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
  -> Total: 0 warnings / 0 errors in 239 files                         (exit 0)
~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
  -> 2618 passed, 0 failed, 1 skipped, 2619 total (16 shards)          (exit 0)
KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
  -> 2617 passed, 0 failed, 2 skipped, 2619 total (16 shards)          (exit 0)
~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua --list | diff -q - docs/test-cases.md
  -> (identical)
```

**`.luacheckrc`.**

- `:9`: `exclude_files = { "libs/", "tests/_kit/", "docs/audits/", "docs/reviews/", "docs/automated-tests/", "_dev/" }`. The test tree is in scope apart from the kit.
- `:43-45`: `files["core/AuraMaster.lua"] = { ignore = { "212/self" }, }`. This is a per-file stanza; there is no top-level `ignore`.
- `:49-52`: `files["tests/"] = { globals = { "AM_TEST" }, … }`. The harness global sits in the test stanza.

`README.md:7`: `![Tests](https://img.shields.io/badge/Tests-2618%2F2618_passing-green)`.

## E-4 — Vendored payloads against the provenance tag (anti-patterns #45 and #48)

`CLAUDE.md:36`: `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
`CLAUDE.md:37`: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, ph:question, reset, settings, volume-high.`

```
grep -n 'Bundles \[LibKa0s\]' README.md         -> (none)
grep -n 'LibKa0s sounds' CLAUDE.md              -> (none; the declaration is none)
git -C ../LibKa0s archive v1.124.1 LibKa0s testkit | tar -x -C $S
diff -r $S/LibKa0s libs/LibKa0s
  -> Only in $S/LibKa0s/media/sounds: callout   (an undeclared voice pack, rightly pruned)
diff -r $S/LibKa0s libs/LibKa0s | grep media/icons | grep -v "^Only in $S"   -> (none)
diff -r $S/testkit tests/_kit                    -> (empty)
find libs/LibKa0s/media/icons -type f            -> the 13 declared icons, CREDITS.txt,
                                                    LICENSE-open-iconic.txt, phosphor/LICENSE-phosphor.txt
```

**Scope.** Each diff covers the whole folder, every module included. The sibling repo `../LibKa0s` is
at `e61a8c7`, but the comparison used tag `v1.124.1` through `git archive`, not the sibling's HEAD.

`tests/_kit/framework.lua:20`: `Kit.VERSION = 68`.

## E-5 — AM-41: the one-shot timers (runtime scope, E-1)

```
loadlist | xargs grep -nE 'C_Timer\.After\b'
core/AuraMaster.lua:137:        C_Timer.After(2, function() if NS.MaybeShowSkinPicker then NS.MaybeShowSkinPicker() end end)
core/SkinSetup.lua:473:    if why == "combat" and not noticeWaiting and type(_G.C_Timer) == "table" and _G.C_Timer.After then
core/SkinSetup.lua:475:        _G.C_Timer.After(NOTICE_RETRY, function()
modules/FramePicker.lua:126:            C_Timer.After(0, function()
settings/OptionsSetup.lua:436:    C_Timer.After(0, function()
```

**The retry.**

- `core/SkinSetup.lua:450`: `local NOTICE_RETRY = 5   -- seconds between asks while the player is in combat`.
- `core/SkinSetup.lua:466-470`:
  ```lua
  if NS.IsStoodDown and NS.IsStoodDown() then
      -- A stood-down addon shows nothing, but a seen record still silences the rest (SG-L3).
      O.SkinNotice(nil, noticeStore, true)
      return nil, "standdown"
  end
  ```
- `core/SkinSetup.lua:458-461`: `noticeStore`'s `set` writes `g.skinNotice = v` on `NS.db.global`.

**The library write.** `libs/LibKa0s/OptionsSkinPicker.lua:1341-1342` reads
`if lib.__noticeClaimed and lib.__noticeClaimed >= v then` / `store.set(v)`. This is read only to
establish what the addon's call reaches; the library itself is not audited here.

**The gated picker.** `core/SkinSetup.lua:403-407`, `pickerDue()`, answers `false` while `NS.IsStoodDown()`.

**Undoing them.** `C_Timer.After` returns no handle. Nothing in the load list cancels either callback.
The unregister grep finds `CancelTimer`, `:Cancel(` and `UnregisterAllEvents` only on the
`NewTimer` / AceTimer handles and frames of other modules.

## E-6 — Stand-down survivors (runtime scope, E-1)

```
loadlist | xargs grep -nE 'RegisterCallback|EventRegistry|AddTooltipPostCall|hooksecurefunc|HookScript'
core/Database.lua:295,298,299,301,303   NS.db.RegisterCallback(NS, "OnProfileChanged"|"OnProfileCopied"|"OnProfileReset"|"OnProfileShutdown"|"OnDatabaseShutdown", …)
settings/GeneralUserCategories.lua:121  panel:HookScript("OnHide", function()
settings/OptionsSetup.lua:552           panel:HookScript("OnHide", function() fireLeave(ctx) end)
loadlist | xargs grep -nE 'SendChatMessage|macrotext'      -> (none)
loadlist | xargs grep -n '"probe"'                          -> (none)
loadlist | xargs grep -nE 'WOW_PROJECT_|GetBuildInfo'       -> core/Compat.lua:23 (a comment)
```

**Readings.**

- `panel` is `ctx.panel`, the library's page canvas (`settings/OptionsSetup.lua:548-552`), not a Blizzard frame.
- The AceDB profile callbacks are named survivors under `slash-commands-§7`.
- `OnProfileShutdown` and `OnDatabaseShutdown` run `NS.HidePresetPicker`, which the stand-down has already taken down.

## E-7 — Packaging and line endings

```
packaging (a)  -> (nothing printed)
packaging (b)  -> (nothing printed; .pytest_cache is untracked and git-ignored, so it is skipped)
packaging (c)  -> (nothing printed)
(a) test -f .gitattributes                              -> present
(b) tr -d '\r' < .gitattributes | grep -n '^\* text=auto eol=\(crlf\|lf\)$'   -> 26:* text=auto eol=crlf
(c) tr -d '\r' < .gitattributes | grep -nE '^\*\.(sh|py) text eol=lf$'         -> 36:*.sh text eol=lf / 37:*.py text eol=lf
(d) tr -d '\r' < .gitattributes | grep -c ' binary$'                           -> 20
(e) git ls-files -z | xargs -0 sh -c '…' | tr -cd "\0" | wc -c                -> 0
diff <(tr -d '\r' < .gitattributes | head -n 84) <(line-endings-§5 client body) -> (identical; file is 84 lines, no appendix)
```

**Scope.** (e) covers the whole tracked set with no exclusions, which is 1240 files from `git ls-files`.
The gate is wired: `tests/run.lua:235` reads `{ name = "test_eol", dir = "tests/_kit/" }`, and it passes.

## E-8 — Re-vendor bundles (audit-review-history)

```
horizon=2026-09-12
git log --since="2026-09-12 00:00" --format=%H -- libs/LibKa0s tests/_kit | (provenance tag per commit) | sort -u | wc -l   -> 71
recorded (every docs/revendor/*/ bundle, by AUDIT.md's three branches)                                           -> 72
vendored, not recorded                                                                                           -> (none)
recorded, not vendored                                                                                           -> v1.45.0
```

The newest bundle is `docs/revendor/2026-12-02-v1.124.1/`, matching the vendored tag.

## E-9 — `tests/test_disabled.lua` against `slash-commands-§7`'s ten steps

| Step | Evidence | Verdict |
|---|---|---|
| 1 Baseline, `R_on` non-empty | `:209-212` `assertTrue(#sortedKeys(R_on) > 0, …)` | met |
| 2 Disable through the seam | `disable(NS)`, the enable path's write (the helper the cases share) | met |
| 3 Empty by count and name, `red under` | `:218-238`, `-- red under:` at `:222` | met |
| 4 No timer armed | `:281-330`, `-- red under: C_Timer.After …` at `:314` | met |
| 5 Frames hidden | `:332-356`, `assertTrue(#F_on > 0, …)` at `:334` | met |
| 6 Fire anyway, zero writes/prints/shows, reach ≥1 per event | `:358-397`. It fires through `mocks.__fire` and asserts `0` reached (`:380-385`); one spy proves dispatch (`:369-375`); it never calls `__fireUnconditional` | **AM-47** |
| 7 Every `NS.COMMANDS` row, both diagnostics forms | `:404-462` walks `ipairs(NS.COMMANDS)` (`:443`) and dispatches `diagnostics` and `debug diagnostics` (`:412`) | met |
| 8 Launcher Left/Right | `:489-526`, `obj.OnClick(obj, "LeftButton")` `:506`, `"RightButton"` `:513` (no key binding ships) | met |
| 9 Re-enable restores `R_on`, plus a setting changed while down | `:557-581` | met |
| 10 The latch, both orders, `red under` | `:583-611`, `-- red under:` at `:586`, the reverse order from `:600` | met |

## E-10 — Counts behind AM-43 (each recount re-run, not copied)

```
cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'     -> 30   (core/Compat.lua is the only family file)
grep -c '^ *{ *"[a-z]' settings/Slash.lua                                   -> 27   (NS.COMMANDS rows)
git ls-files core settings modules | xargs grep -ohE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0"' | sort -u | wc -l   -> 15
```

**The cited lines.**

- `docs/ARCHITECTURE.md:45`: "…and LibKa0s with fifteen modules bound by name…"
- `:351`: "Four messages, well under the more-than-ten trigger…"
- `:356`: "…`NS.COMMANDS` (`settings/Slash.lua:39`). Twenty-seven verbs…"
- `:407`: "the eleven verbs that drive its features"
- `:754`: "27 commands in `NS.COMMANDS`"
- `:757`: "30 shims in `core/Compat.lua`"
- `docs/debug.md:38`: "(27 verbs)"
- `docs/module-map.md:134`: "`NS.COMMANDS` (27 verbs)"
- `docs/module-map.md:382`: "Fifteen modules bound by name"
- `docs/settings-panel.md:4`: "(`NS.Schema`, 320 rows on a profile with no categories…"

## E-11 — Complexity (AM-31, AM-42)

```
~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
  complexity  pass  — 2 warnings (fun rate 0.00), 66877 NLOC / 7063 funcs, avg NLOC 8.4, avg CCN 2.4 (max 17) …
  verdict: green
  record:  newest bundle 20261115-144535 measured acb5545, 113 commit(s) behind HEAD — its figures describe a tree this one is no longer
git rev-list --count acb5545..HEAD   -> 113
```

**Naming the two warned functions.** `--no-bundle` prints counts only, so the same runner wrote a
bundle in a scratch clone (`git clone --no-hardlinks --depth 1`, at `cd2c50e`). Nothing was written in
this repo. From `complexity.txt`:

```
      39     17    439      0      42 (anonymous)@28-69@./tests/test_presets_look.lua
      35     16    354      0      38 (anonymous)@527-564@./tests/test_presets_data.lua
manifest.json: "blindFiles": 0, "crashedFiles": 0
```

- `tests/test_presets_look.lua:28`: `test("presets data: debuff bars color by dispel type", function()`
- `tests/test_presets_data.lua:527`: `test("presets data: side stacks grow up from their base", function()`

**The band now.** Command:
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | awk '$1>=1000'`. It covers the
authored, tracked Lua (`tests/` in, `libs/` and the kit out) and finds 11 files:

| File | Lines |
|---|---|
| `tests/test_presets_data.lua` | 1394 |
| `modules/Anchors.lua` | 1332 |
| `core/Database_Migrations.lua` | 1298 |
| `tests/test_presetpicker.lua` | 1193 |
| `modules/Anchors_Snap.lua` | 1164 |
| `tests/test_slash_verbs.lua` | 1083 |
| `settings/Schema.lua` | 1025 |
| `modules/Container.lua` | 1025 |
| `settings/Filters.lua` | 1018 |
| `defaults/Presets.lua` | 1009 |
| `modules/ContainerManager.lua` | 1000 |

None is over 1500.

**The watch list now.** `docs/automated-tests/RESULTS.md:131-141` holds 11 band rows, every one reading
*Accepted*. `:132` reads: "`defaults/Categories.lua` | 1399 | Accepted as a tracked deviation:
`docs/ARCHITECTURE.md` → `## Documented deviations`, the `layout-§1` row for this file (FX-AM-SIZE)…".
The register at `docs/ARCHITECTURE.md:783-788` carries no `layout-§1` row.

**Release history.** Read with `git show <commit>:docs/automated-tests/RESULTS.md` at each release run's
commit:

- `7d4f10b` is 1.0.0.
- `759dc5d` is 1.0.1.
- `2121729` is 1.1.0.

Each lists `defaults/Categories.lua`, `modules/Style.lua`, `settings/Schema.lua`,
`tests/test_containermanager.lua`, `tests/test_database.lua`, `tests/test_filtercompiler.lua`,
`tests/test_pages_filters.lua` and `tests/test_style.lua` as *Accepted*. That is three consecutive
release runs.

## E-12 — Layout cap census

**The heading.** `docs/ARCHITECTURE.md:790-792` reads "### Files over the 1500-line cap" / "No authored
file is over the cap; the census is measured by tests/_kit/test_layout_cap.lua."

**The tree.** It agrees (E-11's band command: the largest file is 1394 lines).

**The gate.** `tests/run.lua:236` reads `{ name = "test_layout_cap", dir = "tests/_kit/" }`.

## E-13 — TOC fields

- `AuraMaster.toc:1`: `## Interface: 120105, 16001`.
- `:6`: `## IconTexture: Interface\AddOns\AuraMaster\media\logos\auramaster.logo.128.tga`.
- `:8`: `## OptionalDeps: Ace3, LibStub, CallbackHandler-1.0, LibSharedMedia-3.0, LibDataBroker-1.1, LibDBIcon-1.0, EllesmereUI`.

```
od -A d -t u1 -N 18 media/logos/auramaster.logo.128.tga
0000000   0   0   2   0   0   0   0   0   0   0   0   0 128   0 128   0
0000016  32   8
```

The header reads type 2, width 128, height 128, 32 bits per pixel.

## E-14 — `docs/` shape (AM-25, AM-44, AM-45)

**Section lengths.** Command:
`awk '/^## /{…}' docs/ARCHITECTURE.md`; the file is 792 lines.

| Section | Lines | Length |
|---|---|---|
| Overview | 6-48 | 43 |
| **Module Map** | **49-280** | **232** |
| Settings Schema | 281-298 | 18 |
| Locale routing | 299-305 | 7 |
| Filter priority | 306-331 | 26 |
| Message Bus | 332-352 | 21 |
| **Slash Commands** | **353-423** | **71** |
| Launcher | 424-438 | 15 |
| Event Subscriptions | 439-500 | 62 |
| The disabled state | 501-509 | 9 |
| Skins | 510-619 | 110 |
| Frame layering | 620-644 | 25 |
| Tooltip placement | 645-689 | 45 |
| Taint Notes | 690-702 | 13 |
| Known Limitations | 703-729 | 27 |
| Documentation map | 730-780 | 51 |
| Documented deviations | 781-792 | 12 |

Within Module Map, `### Presets` runs `:89-248` and `### Per-client features` runs `:249-280`.

**The map's registration.**

- `### Conditional` (`:751-760`) lists `perf-analysis/README.md`, `slash-dispatch.md`, `midnight-quirks.md`, `forever-quirks.md`, `compat-layer.md`, `message-bus.md` (Not applicable), `profiles.md` and `debug.md`.
- There is no row for `taint.md` or `forever-probes.md`.
- `:778`, in `### Addon-specific`: "| `known-limitations.md` | Every known limitation: …".

**Orphans and dangling rows.** Every `.md` under `docs/` outside the frozen stores is registered, and
every row resolves.

**Forever probes.**

- `docs/smoke-tests.md:3672-3674`: "The token and flag checks (FOREVER-6 to FOREVER-10) are measurements: record what drew, matched or not, because whether a Blizzard token ever matches on Forever cannot be seen offline. A token that never matches is gated to Retail as a follow-up, with that `Result:` line as its evidence."
- `docs/known-limitations.md:473`: "**On WoW Forever the token and flag categories are unmeasured.**"
- `docs/forever-probes.md` does not exist.

**Quirks blocks.**

```
diff <(sed -n '6,324p' docs/midnight-quirks.md | tr -d '\r') standards/standards/client-quirks.md   -> (identical)
diff <(sed -n '6,312p' docs/forever-quirks.md | tr -d '\r') standards/standards/forever-quirks.md   -> (identical)
```

The stamps sit at `docs/midnight-quirks.md:5` and `docs/forever-quirks.md:5`, both v2.127.0.

## E-15 — Display characters (`localization-§7`)

```
grep -rnoP '"[^"]*[^\x00-\x7F][^"]*"' --include='*.lua' core modules settings locales | grep -oP '[^\x00-\x7F]' | sort | uniq -c
    197 —
     15 …
      1 →          (settings/OptionsSetup.lua:192, a comment line)
```

**Scope.** String literals in the four authored source folders. The decimal-escape grep finds one hit,
`settings/Slash.lua:31`, the stub's em dash (`\226\128\148`).

## E-16 — Undated count sweep (AM-43)

```
git ls-files 'docs/*.md' README.md CLAUDE.md DEPENDENCIES.md \
  | grep -vE '^docs/(audits|reviews|revendor|superpowers|spell-research|automated-tests/2|perf-analysis/2)' | grep -v test-cases.md \
  | xargs grep -niE '\b(two|three|…|twenty[- ]?[a-z]*|thirty|[0-9]{1,3}) (verbs|commands|modules|messages|shims|…|pages|tabs|suites|setup files)\b' \
  | grep -viE 'as measured|measured on|20[0-9]{2}-[0-9]{2}-[0-9]{2}' | wc -l      -> 49
```

**Scope.** The 24 live docs. The frozen stores and the generated `test-cases.md` are excluded. This is
a finder, not the finding: E-10 lists the sites read and confirmed.

## E-17 — `docs/superpowers/` files added after 2026-10-07 (AM-48)

```
git log --since='2026-10-08 00:00' --diff-filter=A --name-only --format= -- docs/superpowers | sort -u   -> 25 paths
(filtered against specs/<date>-<topic>-design.md, plans/<date>-<topic>.md, research/…)
docs/superpowers/specs/2026-10-16-text-glow-addendum-glyph-glow.md
docs/superpowers/specs/2026-11-14-presets/advanced-source.md
docs/superpowers/plans/2026-10-15-text-glow.checkpoints.tsv
docs/superpowers/plans/2026-11-14-auramaster-forever-port/{RESUME.md,checkpoints.tsv,exceptions.tsv,items.tsv,resume-state.sh}
docs/superpowers/plans/2026-11-14-auramaster-presets/{RESUME.md,checkpoints.tsv,exceptions.tsv,items.tsv,resume-state.sh}
plan with no matching spec: docs/superpowers/plans/2026-11-15-retail-seed-revalidation.md
```

## E-18 — AM-46: `pytest`

```
grep -n -i pytest DEPENDENCIES.md docs/testing.md CLAUDE.md docs/validate-seeds.md
CLAUDE.md:34: Green gate before every commit: … and `python3 -m pytest -q tools/spell-research` …
docs/validate-seeds.md:215: python3 -m pytest -q tools/spell-research
```

`DEPENDENCIES.md:14`: "| Release / assets | … | Python **3.8+** (the spell-research generator, …) … Not needed to build, run or test. |"

## E-19 — Issue store and register

```
gh issue list --state all --limit 200 --json number,title,state,labels
  -> 28 issues; every one carries a state: and a severity: label; no [status] prefix
     will-not-do: #5 (minimum duration filter), #8 (aura-name autocomplete cache), #20 (Bus stand-down record)
     #22 CLOSED state:done
```

- `docs/ARCHITECTURE.md:339-340`: "`NS.NewBusTarget()` stays this addon's own untracked factory, not the major's stand-down record: every receiver stands down in its own module (issue #20)."
- The register rows sit at `docs/ARCHITECTURE.md:785` (`options-ui-§17`), `:786` (`frame-layering-§3`), `:787` (`skinning-§9`) and `:788` (`documentation-§6`).
- AUR-Z10 resolves to `Ka0sAddonsCommonTasks/docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/inputs/strata/AuraMaster.md`, and SF-AM-1 to `Ka0sAddonsCommonTasks/docs/2026-11-01-SMOKE_FEEDBACK/items.tsv`.
- `tests/test_docs.lua:14-19` still states the citation checks.

## E-20 — Closed items

| ID | Evidence |
|---|---|
| AM-21 | E-8: 0 tags unrecorded |
| AM-35 | `.pkgmeta`: `  - .claude          # dev-only: agent tooling (.claude/commands/); never loaded by the client` |
| AM-36 | #22 CLOSED, `state:done` |
| AM-37 | `git grep -iE "launcher'?s? left[- ]click"` finds only true statements: left-click opens the panel (`docs/testing.md:90`, `tests/test_disabled.lua:489`) |
| AM-38 | `settings/Slash.lua:486` is the only `FormatRow` hit, a comment saying the stub does not copy it |
| AM-39 | `core/Database.lua:356`: "THE LADDER LOGS THROUGH NS.DebugLog.DebugAtEnable, NOT THE GATED NS.Debug." |
| AM-40 | `.pkgmeta`: `  - media/screenshots # project-page images …` |

## Mechanical checks recorded as not applicable or not run

- **Kit gates.** All are present, so the hand checks in their place were not needed:
  - `test_toc_paths` (kit 68+);
  - `test_lizard_sighted` (kit 35+, `tests/run.lua:238`);
  - `test_eol` (kit 15+);
  - `test_skin_values` and `test_skin_switch`.
- **Blizzard hooks (`events-frames-taint-§9`/`§10`).** Not applicable. The addon calls no
  `hooksecurefunc` and no `HookScript` on a Blizzard frame, so no `wow-ui-source` pin was needed.
- **Preview release re-look.** Not applicable. The newest release bundle (`20261009-191725`, 1.1.0)
  predates v2.87.0 (2026-10-23), so it owes nothing.
