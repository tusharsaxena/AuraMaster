# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20261217-221938`](20261217-221938/) | `01fb6cc` | clean | 2.0.0 → 2.1.0 | 0/0 | 244 | 2679/1/2680 | pass | 68485 | 7218 | 8.4 | 2.4 | 15 | 0 | **green** |
| [`20261210-233456`](20261210-233456/) | `1aaa5ea` | clean | 1.1.0 → 2.0.0 | 0/0 | 243 | 2664/1/2665 | pass | 68040 | 7178 | 8.4 | 2.4 | 15 | 0 | **green** |
| [`20261209-221736`](20261209-221736/) | `2fef346` | clean | 1.1.0 | 0/0 | 243 | 2662/1/2663 | pass | 68022 | 7174 | 8.4 | 2.4 | 15 | 0 | **green** |
| [`20261209-191535`](20261209-191535/) | `f096c4e` | clean | 1.1.0 | 0/0 | 243 | 2661/1/2662 | pass | 67995 | 7168 | 8.4 | 2.4 | 23 | 2 | **green** |
| [`20261115-144535`](20261115-144535/) | `acb5545` | clean | 1.1.0 | 0/0 | 226 | 2519/1/2520 | pass | 63807 | 6723 | 8.4 | 2.4 | 15 | 0 | **green** |
| [`20261115-123413`](20261115-123413/) | `317a515` | clean | 1.1.0 | 0/0 | 226 | 2508/1/2509 | pass | 63489 | 6698 | 8.3 | 2.4 | 15 | 0 | **green** |
| [`20261115-050232`](20261115-050232/) | `ffc8e8e` | clean | 1.1.0 | 0/0 | 224 | 2499/1/2500 | pass | 63065 | 6664 | 8.3 | 2.4 | 15 | 0 | **green** |
| [`20261115-024639`](20261115-024639/) | `9c6bfd2` | clean | 1.1.0 | 0/0 | 224 | 2491/1/2492 | pass | 62743 | 6635 | 8.3 | 2.4 | 15 | 0 | **green** |
| [`20261115-021129`](20261115-021129/) | `01f7833` | clean | 1.1.0 | 0/0 | 224 | 2490/1/2491 | pass | 62714 | 6633 | 8.3 | 2.4 | 15 | 0 | **green** |
| [`20261114-184120`](20261114-184120/) | `aef646a` | clean | 1.1.0 | 0/0 | 224 | 2470/1/2471 | pass | 61926 | 6548 | 8.3 | 2.4 | 15 | 0 | **green** |
| [`20261114-183056`](20261114-183056/) | `73dabd9` | clean | 1.1.0 | 0/0 | 224 | 2469/1/2470 | fail | 61902 | 6546 | 8.3 | 2.4 | 15 | 0 | **amber** |
| [`20261114-104251`](20261114-104251/) | `5ff012f` | clean | 1.1.0 | 0/0 | 213 | 2377/1/2378 | pass | 58589 | 6234 | 8.3 | 2.3 | 15 | 0 | **green** |
| [`20261104-042114`](20261104-042114/) | `c9c3a97` | clean | 1.1.0 | 0/0 | 207 | 2355/1/2356 | pass | 56743 | 6195 | 8.2 | 2.3 | 15 | 0 | **green** |
| [`20261102-004743`](20261102-004743/) | `7bd52a2` | clean | 1.1.0 | 0/0 | 206 | 2343/1/2344 | pass | 56543 | 6150 | 8.3 | 2.3 | 15 | 0 | **green** |
| [`20261101-210026`](20261101-210026/) | `ce2e6cc` | clean | 1.1.0 | 0/0 | 205 | 2336/1/2337 | pass | 56414 | 6139 | 8.3 | 2.3 | 15 | 0 | **green** |
| [`20261101-201519`](20261101-201519/) | `72c566c` | clean | 1.1.0 | 0/0 | 205 | 2335/1/2336 | pass | 56403 | 6138 | 8.3 | 2.3 | 15 | 0 | **green** |
| [`20261101-145411`](20261101-145411/) | `1b80e05` | clean | 1.1.0 | 0/0 | 204 | 2282/1/2283 | pass | 56050 | 6075 | 8.3 | 2.3 | 15 | 0 | **green** |
| [`20261101-025540`](20261101-025540/) | `31133dc` | clean | 1.1.0 | 0/0 | 201 | 2253/1/2254 | pass | 55274 | 6003 | 8.3 | 2.3 | 15 | 0 | **green** |
| [`20261101-001140`](20261101-001140/) | `b37c794` | clean | 1.1.0 | 0/0 | 201 | 2253/1/2254 | pass | 55273 | 6003 | 8.3 | 2.3 | 15 | 0 | **green** |
| [`20261031-212339`](20261031-212339/) | `16cf393` | clean | 1.1.0 | 0/0 | 201 | 2249/1/2250 | pass | 55169 | 5992 | 8.3 | 2.3 | 15 | 0 | **green** |
| [`20261031-202022`](20261031-202022/) | `472da8f` | clean | 1.1.0 | 0/0 | 193 | 2249/1/2250 | pass | 55057 | 5977 | 8.3 | 2.3 | 15 | 0 | **green** |
| [`20261009-191725`](20261009-191725/) | `ad636a2` | clean | 1.0.1 → 1.1.0 | 0/0 | 174 | 2058/1/2059 | pass | 49857 | 5459 | 8.3 | 2.3 | 15 | 0 | **green** |
| [`20260927-214918`](20260927-214918/) | `b5208f3` | clean | 1.0.0 → 1.0.1 | 0/0 | 146 | 1702/0/1702 | pass | 41031 | 4472 | 8.2 | 2.3 | 15 | 0 | **green** |
| [`20260927-214805`](20260927-214805/) | `4e03d41` | clean | 1.0.0 → 1.0.1 | 0/0 | 146 | 1701/0/1702 | pass | 41031 | 4472 | 8.2 | 2.3 | 15 | 0 | **red** |
| [`20260927-015127`](20260927-015127/) | `28c1ee3` | clean | 0.1.0 → 1.0.0 | 0/0 | 144 | 1665/0/1665 | pass | 40071 | 4367 | 8.2 | 2.3 | 15 | 0 | **green** |
| [`20260926-193601`](20260926-193601/) | `8f7fcfb` | clean | 0.1.0 | 0/0 | 144 | 1661/0/1661 | pass | 39990 | 4352 | 8.2 | 2.3 | 15 | 0 | **green** |
| [`20260926-160451`](20260926-160451/) | `e5bb12c` | clean | 0.1.0 | 0/0 | 140 | 1660/0/1660 | pass | 39928 | 4349 | 8.2 | 2.3 | 15 | 0 | **green** |
| [`20260924-185738`](20260924-185738/) | `79d4f80` | clean | 0.1.0 | 0/0 | 119 | 1350/0/1350 | pass | 31677 | 3492 | 8.1 | 2.3 | 15 | 0 | **green** |
| [`20260916-184324`](20260916-184324/) | unknown | unknown | 0.1.0 | 0/0 | 95 | 943/0/943 | pass | 21163 | 2446 | 7.9 | 2.2 | 15 | 0 | **green** |
| [`20260916-094427`](20260916-094427/) | unknown | unknown | 0.1.0 | 0/0 | 93 | 914/0/914 | pass | 20604 | 2381 | 7.9 | 2.2 | 15 | 0 | **green** |
| [`20260912-020433`](20260912-020433/) | unknown | unknown | 0.1.0 | 0/0 | 62 | 245/0/245 | pass | 9511 | 1029 | 7.5 | 2.7 | 15 | 0 | **green** |
| [`20260912-015750`](20260912-015750/) | unknown | unknown | 0.1.0 | 0/0 | 62 | 244/0/244 | pass | 9483 | 1026 | 7.5 | 2.7 | 15 | 0 | **green** |
| [`20260912-004826`](20260912-004826/) | unknown | unknown | 0.1.0 | 0/0 | 62 | 233/0/233 | pass | 9178 | 981 | 7.6 | 2.8 | 15 | 0 | **green** |
| [`20260911-141809`](20260911-141809/) | unknown | unknown | 0.1.0 | 0/0 | 62 | 154/0/154 | pass | 6820 | 676 | 6.6 | 2.8 | 15 | 0 | **green** |

## Test suite

**2680 cases** — 2679 passed, 0 failed, 1 skipped. The generated inventory
[`20261217-221938/test-cases.md`](20261217-221938/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **2665 → 2680** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 244 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/automated-tests/`, `_dev/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**14 scenarios** from `tests/perf.lua`; the measurements are in
[`20261217-221938/perf.json`](20261217-221938/perf.json).

| `scenario` | `iters` | `ms/iter` | `api/iter` | `bytes/iter` |
|---|---|---|---|---|
| `compile` | 2000 | 0.00958 | 0.0 | 4136.0 |
| `applyPass` | 200 | 1.87649 | 30.0 | 107059.0 |
| `restyle` | 200 | 1.48866 | 0.0 | 50682.0 |
| `restyleText` | 200 | 0.95304 | 0.0 | 32067.6 |
| `restyleTextGlow` | 200 | 3.91576 | 0.0 | 144963.6 |
| `visibilityPass` | 1000 | 0.02925 | 8.0 | 384.0 |
| `unitSwap` | 1000 | 0.00360 | 1.0 | 0.0 |
| `viewSwap` | 1000 | 0.00236 | 0.0 | 0.0 |
| `viewSwapAbsent` | 1000 | 0.00233 | 0.0 | 0.0 |
| `probeOverheadOff` | 1000 | 0.02363 | 9.0 | 384.0 |
| `probeOverheadOn` | 1000 | 0.03060 | 9.0 | 384.5 |
| `probeAbsent` | 1000 | 0.02518 | 9.0 | 384.0 |
| `unitAuraFiltered` | 1000 | 0.00020 | 0.0 | 0.0 |
| `emptyWatchAura` | 1000 | 0.00005 | 0.0 | 0.0 |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261217-221938`](20261217-221938/) — **this run's measurement, not its diff.** Max CCN **15** across 7218
functions, **0** of them warned on; 12 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/Database_Migrations.lua` | 1298 | Accepted — in the band since the skin steps through v15 (935 → 1076), now 1213 lines with the v19 step (AM-PR04); 16 frozen `Database.MigrateV` step bodies (v2–v15, v17, v19) with their private helpers, 56 functions, max CCN 15 (`Database.MigrateV15`, at the threshold, not over it). Steps are independent and frozen once shipped, so the size is ladder length, not tangle. Carried forward at the 2.1.0 release run (`20261217-221938`), 1298 lines, unchanged: second release run in the band (2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `defaults/Presets.lua` | 1009 | Accepted — newly in the band at this run (858 → 1009, the APR and PIT-1 preset rounds), at the band floor; preset data tables plus the pure builder, max CCN 15 (`place`, at the threshold, not over it). The role tables are data, so size is preset count, not tangle; the builder (`sizeTo`, `place`, `P.Build`) is the seam to peel into its own file if it grows. Carried forward at the 2.1.0 release run (`20261217-221938`), 1009 lines, unchanged: second release run in the band (2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `modules/Anchors.lua` | 1373 | Accepted — newly in the band at this run (982 → 1068, the skin seam on the unlock furniture); 72 functions, max CCN 13 (`Anchors.FlowRoot`). One concern, where a container sits and its drag handle; the join and snap code are already peeled into `modules/Anchors_Attach.lua` and `modules/Anchors_Snap.lua`. Carried forward at the 2.1.0 release run (`20261217-221938`), 1373 lines (1377 at 2.0.0): second release run in the band (2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `modules/Anchors_Snap.lua` | 1164 | Accepted — newly in the band at the 1.1.0 release run (a new file: the snap core for drag to attach, #22); 60 functions, max CCN 15 (`classify`, at the threshold, not over it). One concern, the pair pick and its geometry; `modules/Anchors_SnapRect.lua` already holds the rect reads, and the pick is the next seam if it grows. Carried forward at the 2.1.0 release run (`20261217-221938`), 1164 lines, unchanged: **third consecutive release run Accepted** (1.1.0, 2.0.0, 2.1.0), so a fix or a tracked deviation ID is now owed (anti-pattern #53) |
| 1000–1500 (on notice) | `modules/Container.lua` | 1051 | Accepted — newly in the band at this run (928 → 1020), just inside it; 64 functions, max CCN 15 (`ContainerClass.ApplyHang`, at the threshold, not over it). One cohesive class, a live container's anchor, handle and engine lifecycle, with the twin engines already in `modules/Container_Twins.lua`. Carried forward at the 2.1.0 release run (`20261217-221938`), 1051 lines (1027 at 2.0.0; the frame-pick and fade changes): second release run in the band (2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `modules/ContainerManager.lua` | 1000 | Accepted — newly in the band at this run (956 → 1000, the preview snapshot and its exact restore, AM-PR03), at the band floor; 68 functions, max CCN 13 (`CM.FlushPending`). One concern, the live containers' lifecycle and the coalesced apply; the preview snapshot and restore is the next seam to peel if it grows. Carried forward at the 2.1.0 release run (`20261217-221938`), 1000 lines, unchanged: second release run in the band (2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `settings/Filters.lua` | 1040 | Accepted — newly in the band at this run (971 → 1018), just inside it; 49 functions, max CCN 11 (`viewWhich`). One settings page: its four tabs, their grids and the per-category help text, so size rather than tangle. Carried forward at the 2.1.0 release run (`20261217-221938`), 1040 lines (1019 at 2.0.0; the subsection headings of LibKa0s#135 S-3): second release run in the band (2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1025 | Re-ruled 2026-12-08 (AMS-14): split planned, not accepted. Accepted at three release runs since it first entered the band at `20260926-160451`; back in at 975 → 1017 (the follow rows and the tinted choices of FS-AM-FLIP and FS-AM-FIX), 1025 lines measured 2026-12-08. The plan: the bulk bracket (`-- The bulk bracket`, debug-logging-§10) and stored-value equality move to `settings/Schema_Bulk.lua`, loaded before this file, leaving the write seam, the read seam and the carve-outs here. Trigger: the first change that adds lines to this file, or the next release run that finds it still in the band. The trigger fired at the 2.0.0 release run (`20261210-233456`, still 1025 lines), so the split is owed before the next release. **Still owed at the 2.1.0 release run (`20261217-221938`)**: 1025 lines, unchanged, and the AMS-14 split has not landed, so 2.1.0 ships with it overdue |
| 1000–1500 (on notice) | `tests/test_pages_layout.lua` | 1009 | Accepted — newly in the band at this run (979 → 1009, the settings rework and the combat-refusal cases), at the band floor; a suite file, so case count, not tangle: 53 cases, max CCN 13. Split by tab (Position and growth, Scale and strata) if it grows again. Carried forward at the 2.1.0 release run (`20261217-221938`), 1009 lines, unchanged: second release run in the band (2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `tests/test_presetpicker.lua` | 1197 | Accepted — newly in the band at this run (932 → 1074, the six once-per-account picker cases of AM-PR20 and the reworded call-out case of AM-PR19); a suite file, so case count, not tangle: 48 cases, 99 functions, max CCN 9. Split by concern (the once-per-account latch, the call-out geometry) if it grows again. Carried forward at the 2.1.0 release run (`20261217-221938`), 1197 lines, unchanged: second release run in the band (2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `tests/test_presets_data.lua` | 1404 | Accepted — in the band since 20261115-050232 (971 → 1365, the six round-2 layout cases of AM-PR13), now 1359 lines after round 3 (AM-PR16, AM-PR17); a suite file, so case count, not tangle: 29 cases, 67 functions, max CCN 14. The round-3 cluster cases went to their own file, `tests/test_presets_cluster.lua`, with the shared span helpers in `tests/presets_spans.lua`; split further by concern (layout, call-outs, snap range) if it grows again. Carried forward at the 2.1.0 release run (`20261217-221938`), 1404 lines, unchanged: second release run in the band (2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `tests/test_slash_verbs.lua` | 1151 | Accepted — newly in the band at this run (950 → 1034, the five `/am preset` cases of AM-PR05); a suite file, so case count, not tangle: 88 functions, max CCN 5. Split by verb family if it grows again. Carried forward at the 2.1.0 release run (`20261217-221938`), 1151 lines, unchanged: second release run in the band (2.0.0, 2.1.0) |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

