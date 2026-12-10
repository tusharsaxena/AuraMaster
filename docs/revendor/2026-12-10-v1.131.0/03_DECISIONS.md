# 03 Decisions

No owner was present. The run's brief (PF-RV-AM, Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`) decided: adopt nothing beyond what the run needs (PF-LK-01/02/04), and record every other candidate as declined in this bundle. This run makes no GitHub writes.

| # | Candidate | Decision | Ruling | Commit |
|---|---|---|---|---|
| A1 | Perf 18 `(no bucket fired)` | delivered | class A, no host change | the PF-RV-AM re-vendor |
| A2 | Skin picker close default (OptionsSkinPicker 13, Queue 3) | delivered, pinned | class A; host `get` already answers `DefaultSkin()`; two host cases pin it | the PF-RV-AM re-vendor |
| C1 | TooltipBlock (incl. v1.131.0's `perfParent`) | declined (not consumed) | this addon writes no block into another frame's tooltip; premise unchanged | none |

No issues filed. Would-be issues: none (C1's premise is structural, the same as at earlier tags).
