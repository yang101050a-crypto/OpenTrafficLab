# OpenTrafficLab Stage 3: Section_001 PSO initial real integration

This archive records one controlled initial integration of the existing PSO solver with the real Section_001 simulator. These files are research snapshots, not a production multi-Section interface or a formal algorithm comparison.

## Stage 3 progress

The preliminary real integration status is 2/5 algorithms: CPO-DE and PSO are both PASS_WITH_LIMITATIONS. This count describes integration progress only. GA, SA, and GWO remain pending; no formal five-algorithm performance study is complete.

## Experiment

- Experiment ID: P4CB1_RealSection001_PSO_InitialIntegration
- Research event date: 2026-11-30
- Status: PASS_WITH_LIMITATIONS
- MATLAB: R2026a Update 5; solver: particleswarm
- PSO: nvars=4, SwarmSize=6, MaxIterations=1, optimizer seed=12, first initial particle [15 15 15 15], bounds [10 10 10 10] to [15 15 15 15], UseParallel=false, UseVectorized=false, HybridFcn=[]
- Traffic seed: 7, set inside the simulator as rng(7,'twister')
- Traffic: 78 seconds, inflow [300 300 300 300], turnWeights [20 60 20], motorcycleShare=0.35, playbackSpeed=0, showPaths=false, carFollowingModel=Gipps
- Section_001 phase order: [EW_through, EW_protected_left, NS_through, NS_protected_left]
- Objective: Section001_AccumulatedStoppedSeconds from result.totalWaitSeconds, in seconds

## Observed result

Twelve candidate evaluations produced twelve real simulator calls and twelve valid Cost returns; output.funccount=12. The initial candidate [15 15 15 15] had Cost 545.30 seconds. The lowest Cost among evaluated candidates was Eval 6: rawX [10.0728748124271, 10.6860466067804, 10.0112961675926, 10.8035837656279], effectiveX [10 11 10 11], fval 319.55 seconds. The convergence record contains Iteration 1 only, with 12 function evaluations.

## Limitations

- One PSO iteration only; exitflag=0 indicates the configured iteration limit, not a convergence proof.
- Twelve evaluations are not twelve generations.
- This is one fixed traffic setting and seed, not a repeated experiment or formal performance ranking.
- The simulation stopped at 78 seconds while vehicles remained active; Cost is accumulated stopped time within that fixed horizon, not completed-trip total delay.
- The phase bounds have not been validated for traffic safety or legal compliance.
- This Section_001 Cost is not directly comparable with START_HERE2 Cost.

## Historical relationship and dependencies

P-4B remains a real-run post-processing FAIL. P-4B-R is an offline recovery with PASS_WITH_LIMITATIONS. P-4C-B1-R3 is a synthetic Mock result with PASS_WITH_LIMITATIONS. This P-4C-B1 RealRun is the separate real simulator result with PASS_WITH_LIMITATIONS; no prior history is rewritten.

The simulator source is referenced, not included: Sirius170/TwoStageIntersectionSimulation at commit 89244ed69813172b51ebede62f01b97b69c5da97. Simulator code, map, visual assets, MAT files, full logs, Preferences, TEMP, TMP, Runner, Launcher, and command file are excluded from this archive. See Manifest.md and the Stage3 Evidence Index for local evidence aliases and hashes.