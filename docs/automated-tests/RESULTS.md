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
| [`20261226-134232`](20261226-134232/) | `318d26b` | clean | 2.1.1 → 2.2.0 | 0/0 | 252 | 2733/1/2734 | pass (budgets 76/76) | 70190 | 7471 | 8.3 | 2.4 | 15 | 0 | **green** |
| [`20261226-114238`](20261226-114238/) | `14532d7` | clean | 2.1.0 → 2.1.1 | 0/0 | 252 | 2733/1/2734 | pass (budgets 76/76) | 70190 | 7471 | 8.3 | 2.4 | 15 | 0 | **green** |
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

**2734 cases** — 2733 passed, 0 failed, 1 skipped. The generated inventory
[`20261226-134232/test-cases.md`](20261226-134232/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Unchanged from the previous run at 2734 cases.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 252 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/automated-tests/`, `_dev/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**14 scenarios** from `tests/perf.lua`; the measurements are in
[`20261226-134232/perf.json`](20261226-134232/perf.json).

| `scenario` | `iters` | `ms/iter` | `api/iter` | `bytes/iter` |
|---|---|---|---|---|
| `compile` | 2000 | 0.01424 | 0.0 | 4136.0 |
| `applyPass` | 200 | 2.52106 | 30.0 | 105379.0 |
| `restyle` | 200 | 1.98102 | 0.0 | 51306.0 |
| `restyleText` | 200 | 1.08531 | 0.0 | 32067.6 |
| `restyleTextGlow` | 200 | 4.61276 | 0.0 | 144963.6 |
| `visibilityPass` | 1000 | 0.03948 | 8.0 | 384.0 |
| `unitSwap` | 1000 | 0.00599 | 1.0 | 0.0 |
| `viewSwap` | 1000 | 0.00243 | 0.0 | 0.0 |
| `viewSwapAbsent` | 1000 | 0.00322 | 0.0 | 0.0 |
| `probeOverheadOff` | 1000 | 0.03372 | 9.0 | 384.0 |
| `probeOverheadOn` | 1000 | 0.03020 | 9.0 | 384.5 |
| `probeAbsent` | 1000 | 0.03266 | 9.0 | 384.0 |
| `unitAuraFiltered` | 1000 | 0.00020 | 0.0 | 0.0 |
| `emptyWatchAura` | 1000 | 0.00007 | 0.0 | 0.0 |

**Frame budgets: 76 of 76 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `pickerFirstOpen` | open | ok | `ms=11.658/100 bytes=1786871/1809300 api=1863/1894 dressed=4/5 engines=0/0 frames=166/169 widgets=0/0` |
| `pickerHide` | frame | ok | `ms=0.007/32 bytes=168/200 api=0/0 dressed=0/0 engines=0/0 frames=0/0 widgets=0/0` |
| `pickerReopen` | frame | ok | `ms=1.718/32 bytes=52196/53200 api=216/218 dressed=0/0 engines=0/0 frames=0/0 widgets=0/0` |
| `pickSimpleBars` | transition | ok | `ms=9.037/32 bytes=1353047/1380000 api=1534/1565 containers=3/4 dressed=3/4 engines=3/4 frames=133/136 widgets=0/0` |
| `pickIntermediateBars` | transition | ok | `ms=12.308/32 bytes=2145811/2455700 api=2096/2138 containers=8/9 dressed=4/5 engines=8/9 frames=92/94 widgets=0/0` |
| `pickHealerBars` | transition | ok | `ms=11.510/32 bytes=1242380/1277900 api=1510/1541 containers=9/10 dressed=0/0 engines=8/9 frames=17/18 widgets=0/0` |
| `pickSimpleIcons` | transition | ok | `ms=5.678/32 bytes=887647/908200 api=1076/1098 containers=3/4 dressed=3/4 engines=3/4 frames=73/75 widgets=0/0` |
| `pickIntermediateIcons` | transition | ok | `ms=12.192/32 bytes=1652581/1879900 api=1485/1515 containers=8/9 dressed=4/5 engines=8/9 frames=33/34 widgets=0/0` |
| `pickHealerIcons` | transition | ok | `ms=10.335/32 bytes=1167498/1190900 api=1482/1512 containers=9/10 dressed=0/0 engines=8/9 frames=8/9 widgets=0/0` |
| `pickEmpty` | transition | ok | `ms=3.002/32 bytes=112126/115800 api=372/380 containers=0/0 dressed=0/0 engines=0/0 frames=0/0 widgets=0/0` |
| `applySimple` | frame | ok | `ms=2.290/32 bytes=235776/244500 api=189/193 dressed=0/0 engines=3/4 frames=3/4 widgets=0/0` |
| `testModeOn` | transition | ok | `ms=8.200/32 bytes=505155/511900 api=1292/1315 dressed=4/5 engines=0/0 frames=0/0 widgets=0/0` |
| `testModeOff` | transition | ok | `ms=1.671/32 bytes=102659/103600 api=178/179 dressed=0/0 engines=0/0 frames=0/0 widgets=0/0` |
| `testModeFull` | transition | ok | `ms=12.190/32 bytes=1220853/1242400 api=1915/1954 dressed=2/3 engines=0/0 frames=107/110 widgets=0/0` |
| `aboutFirstOpen` | open | ok | `ms=0.660/100 bytes=309496/357200 api=7/8 dressed=0/0 engines=0/0 frames=0/0 widgets=32/33` |
| `generalFirstOpen` | open | ok | `ms=1.128/100 bytes=372307/378600 api=15/16 dressed=0/0 engines=0/0 frames=8/9 widgets=26/27` |
| `generalReshow` | repaint | ok | `ms=0.157/32 bytes=928/1000 api=6/7 dressed=0/0 engines=0/0 frames=0/0 widgets=0/0` |
| `generalTabPresets` | transition | ok | `ms=0.858/32 bytes=281550/319500 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=23/24` |
| `generalTabDispelcolors` | transition | ok | `ms=1.357/32 bytes=240499/327600 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=21/22` |
| `generalTabWindow` | transition | ok | `ms=1.128/32 bytes=103234/187700 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=7/8` |
| `generalTabAppearance` | transition | ok | `ms=2.836/32 bytes=499912/510000 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=48/49` |
| `generalTabMastercontrols` | transition | ok | `ms=1.630/32 bytes=283227/287700 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=24/25` |
| `containersFirstOpen` | open | ok | `ms=1.364/100 bytes=400621/407300 api=16/17 dressed=0/0 engines=0/0 frames=8/9 widgets=32/33` |
| `containersReshow` | repaint | ok | `ms=0.082/32 bytes=928/1000 api=6/7 dressed=0/0 engines=0/0 frames=0/0 widgets=0/0` |
| `railFilters` | transition | ok | `ms=1.484/32 bytes=434746/575000 api=11/12 dressed=0/0 engines=0/0 frames=3/4 widgets=39/40` |
| `filtersTabOverrides` | transition | ok | `ms=1.171/32 bytes=205486/370900 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=18/19` |
| `filtersTabSituations` | transition | ok | `ms=1.567/32 bytes=214447/379400 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=19/20` |
| `filtersTabGeneral` | transition | ok | `ms=0.668/32 bytes=41394/380000 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=0/38` |
| `railLayout` | transition | ok | `ms=1.317/32 bytes=136785/137500 api=8/9 dressed=0/0 engines=0/0 frames=0/0 widgets=10/11` |
| `layoutTabPositionandgrowth` | transition | ok | `ms=2.148/32 bytes=308486/310700 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=29/30` |
| `layoutTabMouse` | transition | ok | `ms=2.176/32 bytes=244440/540600 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=19/20` |
| `layoutTabLabel` | transition | ok | `ms=2.167/32 bytes=519728/696100 api=5/6 dressed=0/0 engines=0/0 frames=0/0 widgets=35/36` |
| `layoutTabScaleandstrata` | transition | ok | `ms=0.787/32 bytes=104251/105200 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=8/9` |
| `barsTabNametext` | transition | ok | `ms=2.455/32 bytes=377778/384200 api=5/6 dressed=0/0 engines=0/0 frames=0/0 widgets=36/37` |
| `barsTabTimetext` | transition | ok | `ms=2.302/32 bytes=513738/524000 api=5/6 dressed=0/0 engines=0/0 frames=0/0 widgets=42/43` |
| `barsTabStacktext` | transition | ok | `ms=3.094/32 bytes=705395/720000 api=5/6 dressed=0/0 engines=0/0 frames=0/0 widgets=36/37` |
| `barsTabIcon` | transition | ok | `ms=1.620/32 bytes=310021/315000 api=7/8 dressed=0/0 engines=0/0 frames=0/0 widgets=29/30` |
| `barsTabPandemic` | transition | ok | `ms=1.068/32 bytes=196177/198900 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=17/18` |
| `barsTabBar` | transition | ok | `ms=3.328/32 bytes=771644/785900 api=19/20 dressed=0/0 engines=0/0 frames=0/0 widgets=79/81` |
| `railIcons` | transition | ok | `ms=1.834/32 bytes=282823/954200 api=8/9 dressed=0/0 engines=0/0 frames=0/0 widgets=26/27` |
| `iconsTabBorder` | transition | ok | `ms=1.235/32 bytes=202816/874200 api=7/8 dressed=0/0 engines=0/0 frames=0/0 widgets=18/19` |
| `iconsTabTimetext` | transition | ok | `ms=2.804/32 bytes=425627/1101400 api=5/6 dressed=0/0 engines=0/0 frames=0/0 widgets=42/43` |
| `iconsTabStacktext` | transition | ok | `ms=1.843/32 bytes=371524/1046200 api=5/6 dressed=0/0 engines=0/0 frames=0/0 widgets=36/37` |
| `iconsTabPandemic` | transition | ok | `ms=1.259/32 bytes=189986/192600 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=17/18` |
| `iconsTabGeneral` | transition | ok | `ms=1.811/32 bytes=253257/257100 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=24/25` |
| `railText` | transition | ok | `ms=4.343/32 bytes=1290148/1316000 api=8/9 dressed=0/0 engines=0/0 frames=0/0 widgets=64/66` |
| `textTabText` | transition | ok | `ms=3.154/32 bytes=1218437/1243000 api=5/6 dressed=0/0 engines=0/0 frames=0/0 widgets=57/59` |
| `textTabIcon` | transition | ok | `ms=0.971/32 bytes=99565/100400 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=7/8` |
| `textTabPandemic` | transition | ok | `ms=0.925/32 bytes=136729/138300 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=11/12` |
| `textTabAnimation` | transition | ok | `ms=1.016/32 bytes=90154/90800 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=6/7` |
| `textTabGeneral` | transition | ok | `ms=2.629/32 bytes=604699/610100 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=62/64` |
| `reportDiagnostics` | frame | ok | `ms=12.641/32 bytes=619141/633400 api=186/191 dressed=0/0 engines=0/0 frames=18/18 lines=71/74 widgets=0/0` |
| `reportContainers` | frame | ok | `ms=0.328/32 bytes=7031/7100 api=5/6 dressed=0/0 engines=0/0 frames=0/0 lines=4/5 widgets=0/0` |
| `reportList` | frame | ok | `ms=5.378/32 bytes=249341/254400 api=0/0 dressed=0/0 engines=0/0 frames=0/0 lines=331/338 widgets=0/0` |
| `reportProfiles` | frame | ok | `ms=0.118/32 bytes=2016/2100 api=0/0 dressed=0/0 engines=0/0 frames=0/0 lines=3/4 widgets=0/0` |
| `redrawFull` | frame | ok | `ms=6.425/32 bytes=411050/437200 api=617/630 dressed=0/0 engines=0/0 frames=18/19 widgets=0/0` |
| `previewWarm20` | step | ok | `ms=6.820/10 bytes=5062940/5344200 api=5550/5645 steps=9/10 dressed=0/0 engines=0/0 frames=609/621 widgets=0/0` |
| `testModeOn20` | transition | ok | `ms=24.167/32 bytes=2220165/2487900 api=3311/3378 dressed=6/7 engines=0/0 frames=15/15 widgets=0/0` |
| `testModeFill20` | step | ok | `ms=9.022/10 bytes=1729016/1896700 api=4944/5043 steps=8/8 dressed=15/15 engines=0/0 frames=0/0 widgets=0/0` |
| `testModeFull20` | transition | ok | `ms=24.079/32 bytes=2649423/3290000 api=3558/3630 dressed=3/4 engines=0/0 frames=119/122 widgets=0/0` |
| `testModeFullFill20` | step | ok | `ms=5.749/10 bytes=12601258/13845100 api=18792/19168 steps=34/35 dressed=17/18 engines=0/0 frames=1150/1173 widgets=0/0` |
| `testModeOff20` | transition | ok | `ms=16.921/32 bytes=445466/489000 api=748/759 dressed=0/0 engines=0/0 frames=0/0 widgets=0/0` |
| `pickerOpen20` | open | ok | `ms=8.342/100 bytes=144130/156000 api=1021/1038 dressed=0/0 engines=0/0 frames=0/0 widgets=0/0` |
| `pickAdvancedBarsWrite` | transition | ok | `ms=26.134/32 bytes=2708978/2762900 api=4725/4820 containers=20/21 dressed=0/0 engines=0/0 frames=100/102 widgets=0/0` |
| `pickAdvancedIconsWrite` | transition | ok | `ms=19.400/32 bytes=1665012/1685300 api=4060/4142 containers=20/21 dressed=0/0 engines=0/0 frames=0/0 widgets=0/0` |
| `applyAdvancedWrite` | frame | ok | `ms=20.275/32 bytes=2108367/2147400 api=2683/2733 dressed=0/0 engines=0/0 frames=100/102 widgets=0/0` |
| `redrawFull20` | frame | ok | `ms=14.383/32 bytes=656462/722100 api=1630/1663 dressed=0/0 engines=0/0 frames=18/19 widgets=0/0` |
| `redrawFull20Slices` | step | ok | `ms=18.263/32 bytes=2358930/2406100 api=2595/2647 steps=5/6 dressed=0/0 engines=0/0 frames=0/0 widgets=0/0` |
| `pickAdvancedLand20` | step | ok | `ms=12.970/32 bytes=10225192/11341100 api=10003/10204 steps=11/12 dressed=19/20 engines=32/33 frames=803/820 widgets=0/0` |
| `generalTabSpellcategories` | transition | ok | `ms=9.887/32 bytes=1512122/1542300 api=97/99 dressed=0/0 engines=0/0 frames=0/0 widgets=147/150` |
| `spellCategoryPickLongest` | transition | ok | `ms=5.806/32 bytes=1824151/1860800 api=109/132 dressed=0/0 engines=0/0 frames=0/0 widgets=187/191` |
| `filtersTabCategories` | transition | ok | `ms=3.337/32 bytes=1339865/2692000 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=138/141` |
| `filtersTabHarmfulCategories` | transition | ok | `ms=2.059/32 bytes=33963/1942000 api=1/2 dressed=0/0 engines=0/0 frames=0/0 widgets=0/170` |
| `railBars` | transition | ok | `ms=3.975/32 bytes=804636/2156200 api=26/27 dressed=0/0 engines=0/0 frames=0/0 widgets=81/83` |
| `pickIntermediateLand` | step | ok | `ms=11.119/32 bytes=2334220/2565500 api=2527/2578 steps=3/4 dressed=8/9 engines=8/9 frames=129/132 widgets=0/0` |
| `pickHealerLand` | step | ok | `ms=4.851/32 bytes=2224737/2445100 api=3532/3603 steps=6/7 dressed=9/10 engines=13/14 frames=21/22 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261226-134232`](20261226-134232/) — **this run's measurement, not its diff.** Max CCN **15** across 7471
functions, **0** of them warned on; 14 file(s) in the 1000–1500 band and 0 over the 1500 cap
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
| 1000–1500 (on notice) | `core/Database_Migrations.lua` | 1298 | Accepted — in the band since the skin steps through v15 (935 → 1076), now 1213 lines with the v19 step (AM-PR04); 16 frozen `Database.MigrateV` step bodies (v2–v15, v17, v19) with their private helpers, 56 functions, max CCN 15 (`Database.MigrateV15`, at the threshold, not over it). Steps are independent and frozen once shipped, so the size is ladder length, not tangle. Carried forward at the 2.1.0 release run (`20261217-221938`), 1298 lines, unchanged: second release run in the band (2.0.0, 2.1.0). Carried forward at the 2.1.1 release run ([`20261226-114238`](20261226-114238/)), 1298 lines: **third consecutive release run Accepted** (2.0.0, 2.1.0, 2.1.1), so a fix or a tracked deviation ID is now owed (anti-pattern #53). Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1298 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and the count does not move; the fix or tracked deviation ID owed is still owed (anti-pattern #53) |
| 1000–1500 (on notice) | `defaults/Presets.lua` | 1009 | Accepted — newly in the band at this run (858 → 1009, the APR and PIT-1 preset rounds), at the band floor; preset data tables plus the pure builder, max CCN 15 (`place`, at the threshold, not over it). The role tables are data, so size is preset count, not tangle; the builder (`sizeTo`, `place`, `P.Build`) is the seam to peel into its own file if it grows. Carried forward at the 2.1.0 release run (`20261217-221938`), 1009 lines, unchanged: second release run in the band (2.0.0, 2.1.0). Carried forward at the 2.1.1 release run ([`20261226-114238`](20261226-114238/)), 1009 lines: **third consecutive release run Accepted** (2.0.0, 2.1.0, 2.1.1), so a fix or a tracked deviation ID is now owed (anti-pattern #53). Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1009 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and the count does not move; the fix or tracked deviation ID owed is still owed (anti-pattern #53) |
| 1000–1500 (on notice) | `modules/Anchors.lua` | 1377 | Accepted — newly in the band at this run (982 → 1068, the skin seam on the unlock furniture); 72 functions, max CCN 13 (`Anchors.FlowRoot`). One concern, where a container sits and its drag handle; the join and snap code are already peeled into `modules/Anchors_Attach.lua` and `modules/Anchors_Snap.lua`. Carried forward at the 2.1.0 release run (`20261217-221938`), 1373 lines (1377 at 2.0.0): second release run in the band (2.0.0, 2.1.0). Carried forward at the 2.1.1 release run ([`20261226-114238`](20261226-114238/)), 1377 lines: **third consecutive release run Accepted** (2.0.0, 2.1.0, 2.1.1), so a fix or a tracked deviation ID is now owed (anti-pattern #53). Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1377 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and the count does not move; the fix or tracked deviation ID owed is still owed (anti-pattern #53) |
| 1000–1500 (on notice) | `modules/Anchors_Snap.lua` | 1164 | Accepted — newly in the band at the 1.1.0 release run (a new file: the snap core for drag to attach, #22); 60 functions, max CCN 15 (`classify`, at the threshold, not over it). One concern, the pair pick and its geometry; `modules/Anchors_SnapRect.lua` already holds the rect reads, and the pick is the next seam if it grows. Carried forward at the 2.1.0 release run (`20261217-221938`), 1164 lines, unchanged: **third consecutive release run Accepted** (1.1.0, 2.0.0, 2.1.0), so a fix or a tracked deviation ID is now owed (anti-pattern #53). Carried forward at the 2.1.1 release run ([`20261226-114238`](20261226-114238/)), 1164 lines, unchanged: **fourth consecutive release run Accepted** (1.1.0, 2.0.0, 2.1.0, 2.1.1); the fix or tracked deviation ID owed since 2.1.0 is still owed (anti-pattern #53). Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1164 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and the count does not move; the fix or tracked deviation ID owed is still owed (anti-pattern #53) |
| 1000–1500 (on notice) | `modules/Container.lua` | 1068 | Accepted — newly in the band at this run (928 → 1020), just inside it; 64 functions, max CCN 15 (`ContainerClass.ApplyHang`, at the threshold, not over it). One cohesive class, a live container's anchor, handle and engine lifecycle, with the twin engines already in `modules/Container_Twins.lua`. Carried forward at the 2.1.0 release run (`20261217-221938`), 1051 lines (1027 at 2.0.0; the frame-pick and fade changes): second release run in the band (2.0.0, 2.1.0). Carried forward at the 2.1.1 release run ([`20261226-114238`](20261226-114238/)), 1068 lines: **third consecutive release run Accepted** (2.0.0, 2.1.0, 2.1.1), so a fix or a tracked deviation ID is now owed (anti-pattern #53). Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1068 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and the count does not move; the fix or tracked deviation ID owed is still owed (anti-pattern #53) |
| 1000–1500 (on notice) | `modules/ContainerManager.lua` | 1119 | Accepted — newly in the band at this run (956 → 1000, the preview snapshot and its exact restore, AM-PR03), at the band floor; 68 functions, max CCN 13 (`CM.FlushPending`). One concern, the live containers' lifecycle and the coalesced apply; the preview snapshot and restore is the next seam to peel if it grows. Carried forward at the 2.1.0 release run (`20261217-221938`), 1000 lines, unchanged: second release run in the band (2.0.0, 2.1.0). Carried forward at the 2.1.1 release run ([`20261226-114238`](20261226-114238/)), 1119 lines: **third consecutive release run Accepted** (2.0.0, 2.1.0, 2.1.1), so a fix or a tracked deviation ID is now owed (anti-pattern #53). Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1119 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and the count does not move; the fix or tracked deviation ID owed is still owed (anti-pattern #53) |
| 1000–1500 (on notice) | `modules/FilterCompiler.lua` | 1024 | Accepted — newly in the band at this run (999 → 1024, the Spell categories claim index of aa20bd6), just inside it; 45 functions, max CCN 11 (`FC.ExplainSpell`). One concern, compiling a container's filter into the engine's plan and explaining it; the spell explanation is the seam to peel if it grows. Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1024 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and this stays its first release run in the band |
| 1000–1500 (on notice) | `settings/Filters.lua` | 1075 | Accepted — newly in the band at this run (971 → 1018), just inside it; 49 functions, max CCN 11 (`viewWhich`). One settings page: its four tabs, their grids and the per-category help text, so size rather than tangle. Carried forward at the 2.1.0 release run (`20261217-221938`), 1040 lines (1019 at 2.0.0; the subsection headings of LibKa0s#135 S-3): second release run in the band (2.0.0, 2.1.0). Carried forward at the 2.1.1 release run ([`20261226-114238`](20261226-114238/)), 1075 lines: **third consecutive release run Accepted** (2.0.0, 2.1.0, 2.1.1), so a fix or a tracked deviation ID is now owed (anti-pattern #53). Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1075 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and the count does not move; the fix or tracked deviation ID owed is still owed (anti-pattern #53) |
| 1000–1500 (on notice) | `settings/GeneralSpells.lua` | 1030 | Accepted — newly in the band at this run (972 → 1030, the Spell categories list a page at a time, aa20bd6), just inside it; 50 functions, max CCN 10 (`candidates`). One settings page, so size rather than tangle; the paged list is the seam to peel if it grows. Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1030 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and this stays its first release run in the band |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1025 | Re-ruled 2026-12-08 (AMS-14): split planned, not accepted. Accepted at three release runs since it first entered the band at `20260926-160451`; back in at 975 → 1017 (the follow rows and the tinted choices of FS-AM-FLIP and FS-AM-FIX), 1025 lines measured 2026-12-08. The plan: the bulk bracket (`-- The bulk bracket`, debug-logging-§10) and stored-value equality move to `settings/Schema_Bulk.lua`, loaded before this file, leaving the write seam, the read seam and the carve-outs here. Trigger: the first change that adds lines to this file, or the next release run that finds it still in the band. The trigger fired at the 2.0.0 release run (`20261210-233456`, still 1025 lines), so the split is owed before the next release. **Still owed at the 2.1.0 release run (`20261217-221938`)**: 1025 lines, unchanged, and the AMS-14 split has not landed, so 2.1.0 ships with it overdue. **Still owed at the 2.1.1 release run ([`20261226-114238`](20261226-114238/))**: 1025 lines, unchanged; the AMS-14 split has not landed. Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1025 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release; the AMS-14 split has not landed and is still owed |
| 1000–1500 (on notice) | `tests/test_pages_layout.lua` | 1009 | Accepted — newly in the band at this run (979 → 1009, the settings rework and the combat-refusal cases), at the band floor; a suite file, so case count, not tangle: 53 cases, max CCN 13. Split by tab (Position and growth, Scale and strata) if it grows again. Carried forward at the 2.1.0 release run (`20261217-221938`), 1009 lines, unchanged: second release run in the band (2.0.0, 2.1.0). Carried forward at the 2.1.1 release run ([`20261226-114238`](20261226-114238/)), 1009 lines: **third consecutive release run Accepted** (2.0.0, 2.1.0, 2.1.1), so a fix or a tracked deviation ID is now owed (anti-pattern #53). Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1009 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and the count does not move; the fix or tracked deviation ID owed is still owed (anti-pattern #53) |
| 1000–1500 (on notice) | `tests/test_presetpicker.lua` | 1206 | Accepted — newly in the band at this run (932 → 1074, the six once-per-account picker cases of AM-PR20 and the reworded call-out case of AM-PR19); a suite file, so case count, not tangle: 48 cases, 99 functions, max CCN 9. Split by concern (the once-per-account latch, the call-out geometry) if it grows again. Carried forward at the 2.1.0 release run (`20261217-221938`), 1197 lines, unchanged: second release run in the band (2.0.0, 2.1.0). Carried forward at the 2.1.1 release run ([`20261226-114238`](20261226-114238/)), 1206 lines: **third consecutive release run Accepted** (2.0.0, 2.1.0, 2.1.1), so a fix or a tracked deviation ID is now owed (anti-pattern #53). Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1206 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and the count does not move; the fix or tracked deviation ID owed is still owed (anti-pattern #53) |
| 1000–1500 (on notice) | `tests/test_presets_data.lua` | 1404 | Accepted — in the band since 20261115-050232 (971 → 1365, the six round-2 layout cases of AM-PR13), now 1359 lines after round 3 (AM-PR16, AM-PR17); a suite file, so case count, not tangle: 29 cases, 67 functions, max CCN 14. The round-3 cluster cases went to their own file, `tests/test_presets_cluster.lua`, with the shared span helpers in `tests/presets_spans.lua`; split further by concern (layout, call-outs, snap range) if it grows again. Carried forward at the 2.1.0 release run (`20261217-221938`), 1404 lines, unchanged: second release run in the band (2.0.0, 2.1.0). Carried forward at the 2.1.1 release run ([`20261226-114238`](20261226-114238/)), 1404 lines: **third consecutive release run Accepted** (2.0.0, 2.1.0, 2.1.1), so a fix or a tracked deviation ID is now owed (anti-pattern #53). Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1404 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and the count does not move; the fix or tracked deviation ID owed is still owed (anti-pattern #53) |
| 1000–1500 (on notice) | `tests/test_slash_verbs.lua` | 1151 | Accepted — newly in the band at this run (950 → 1034, the five `/am preset` cases of AM-PR05); a suite file, so case count, not tangle: 88 functions, max CCN 5. Split by verb family if it grows again. Carried forward at the 2.1.0 release run (`20261217-221938`), 1151 lines, unchanged: second release run in the band (2.0.0, 2.1.0). Carried forward at the 2.1.1 release run ([`20261226-114238`](20261226-114238/)), 1151 lines: **third consecutive release run Accepted** (2.0.0, 2.1.0, 2.1.1), so a fix or a tracked deviation ID is now owed (anti-pattern #53). Carried forward at the 2.2.0 release run ([`20261226-134232`](20261226-134232/)), 1151 lines, unchanged: 2.2.0 re-versions the untagged 2.1.1 on the owner's ruling, so it is the same release and the count does not move; the fix or tracked deviation ID owed is still owed (anti-pattern #53) |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

