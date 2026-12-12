# Third-party and license notices

- `LICENSE.txt` is copied unchanged from the OpenTrafficLab project root and is included so the shared MATLAB sources retain the project license notice and conditions.
- This package does **not** contain source files from `TwoStageIntersectionSimulation`, and no Simulator files were modified. `getSignalOptimizationConfig.m`, `evaluateSignalPlan.m`, and `runWuProjectV2Simulation.m` are resolved from the Simulator checkout supplied by the user. Obtain and use that checkout under its own applicable license and permissions; this package does not grant permission to redistribute it.
- MATLAB, Global Optimization Toolbox, and Optimization Toolbox are not bundled. Use them under the applicable MathWorks license.
- `MANIFEST.csv` is a delivery inventory only. It is not a license or runtime lock. `run_experiment.m` separately records optional Git metadata and before/after SHA-256 source manifests; these records do not require a Git checkout or a clean worktree.
- ../cpode_optimizer.m preserves/adapts CPO-DE code distributed under the BSD license by Ali Ahmed Hussein Mohamed, Copyright (c) 2026. The full original license is included unchanged as CPO-DE-2.0.0-license.xml; retain its notice, conditions, and disclaimer when redistributing.
