# Stage 2 return handoff — 2026-12-06

## Phase status

1. Stage 1, personal development environment and research-data protection, is formally complete.
2. Stage 2, algorithm stabilization, is next. Formal S-0 through S-9 verification has not started. All five algorithms remain in scope: GA, PSO, SA, GWO, and CPO-DE.
3. Stage 3 has only had limited early integration exploration. Branch 2 verified the common fixed-cycle interface and performed small initial probes for CPO-DE, PSO, GA, and SA. Formal Stage 3 integration is incomplete. GWO integration is assigned to a teammate and is not yet accepted.
4. Stage 4 formal experiments and analysis have not started.

The sequence of limited Stage 3 exploration followed by a return to Stage 2 does not mean Stage 2 or Stage 3 is complete.

## Branch roles

- Main at 1769bcd6e5ed93a4a1dd080f39374502f4df9ce0 preserves the formal research version and Stage 1 closeout.
- Branch 1, experiment/stage3-section001, at 92095057323f13418a5b8c78692ac45592ca280d preserves prior CPO-DE, PSO, and GA exploration, the old Section_001 scene, and variable-cycle work. It remains an independent branch.
- Branch 2, experiment/stage3-section001-v2, started from the same tree as Branch 1 and explores the newer Section_001 fixed-cycle common baseline. It does not replace Branch 1.

No Stage 2 branch is selected in this handoff. Do not begin S-0 automatically.

## Branch 2 scene and observations

The pinned external simulator commit is 6e42dee5410ea7913260eb15cd0c345415990655. The shared scene uses four phases, three decision variables, integer green times from 10 to 30 seconds, fixed total green of 60 seconds, a 78-second full cycle, 120 simulated seconds, traffic seed 7, and result.totalWaitSeconds. The baseline [15 15 15 15] recorded 833 seconds.

| Probe | Best observed plan | Cost (seconds) | Solver evaluations | Real simulator calls |
|---|---|---:|---:|---:|
| CPO-DE | [20 10 19 11] | 799.80 | 12 | 11 |
| PSO | [24 10 10 16] | 744.80 | 12 | 7 |
| GA | [20 10 20 10] | 800.80 | 11 | 9 |
| SA | [24 10 12 14] | 746.80 | 10 | 10 |

These are preliminary integration observations only. Different search behavior and infeasibility handling make them unsuitable as a formal ranking. GWO has no accepted result yet.

## Return-to-Stage-2 direction

Keep the long-term architecture direction: algorithms remain separate from traffic scenes; scene configuration and the shared decoder own search dimension, bounds, phase count, cycle mode, and signal constraints. Keep the fixed-cycle baseline first, with variable-cycle work retained in Branch 1 and considered later.

Stage 2 should include all five algorithms and follow the planned S-0 to S-9 sequence. Preserve original baselines and successful, failed, interrupted, and repaired evidence. Track optimizer RNG separately from traffic RNG, verify returned best solutions against candidate ledgers, and compare actual function evaluations and runtime rather than treating equal iteration counts as equal budgets. Do not claim global optimality for heuristic results.

A later formal report should consult the read-only legacy Notion history, the current research-and-development records, Git history for Main/Branch 1/Branch 2, and local/independent raw evidence. This handoff does not start S-0 or choose the Stage 2 development branch.

## Research record references

- Research direction and Branch 2 decision: record ID 42da020471e381e2b052d5592fe02abb.
- Four-algorithm initial integration milestone: record ID 42da020471e38167a43edfca897342e4.
