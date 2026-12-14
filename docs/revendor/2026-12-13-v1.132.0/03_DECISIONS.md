# 03 Decisions

No owner was present. The run's brief (RV-AM, Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, with its `plan-data/m1-adoption-notes.md` "Aura Master (LK-FP)" section) decided: adopt the frame picker, apply LibKa0s#138 wherever test or sim would draw the player, and fix this addon's open LibKa0s#135 rows. This run makes no GitHub writes, so nothing is filed; would-be issues are listed below.

| # | Candidate | Decision | Ruling | Commit |
|---|---|---|---|---|
| A1 | Perf 19 `client:` line | delivered | class A, no host change | the RV-AM re-vendor |
| A2 | Kit revision 75 real-name guard | delivered | class A | the RV-AM re-vendor |
| B1 | `W.FramePick` (LK-FP) | adopt | the run's brief | `RV-AM + LK-FP` |
| B2 | `Sim.SampleYou` (LibKa0s#138) | not applicable | no test-mode or sim path here reads `UnitName("player")`, `UnitFullName`, `GetRealmName`, `GetNormalizedRealmName`, `CharacterKey` or `RealmKey` (grep over `core modules settings defaults locales`: nothing; the only hits are in `libs/` and `tests/_kit/`). The test-mode placeholders draw spell icons, names and timers, never a unit name. Pinned by a kit-75 case wrapping test mode in `T.assertNoRealName` | `RV-AM + LK-FP` |
| B3 | Minimize mark and `W.Fold` (LK-137) | not now | no standalone window with a header here; the collection rollout is the run's follow-up issue | none |
| B4 | Muted tab (LK-TABS) | never (as it stands) | no tab stands for a section with its own enable switch | none |

Would-be issues (not filed; this run makes no GitHub writes): none. B3 is covered by the run's own follow-up issue for the minimize rollout; B4's premise is structural.
