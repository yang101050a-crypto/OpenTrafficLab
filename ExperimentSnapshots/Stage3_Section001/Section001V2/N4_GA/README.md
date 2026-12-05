# GA 新版共同場景初步整合

- Event ID: P-6-N4-GA
- Event date: 2026-12-05
- Status: PASS_WITH_LIMITATIONS

## Method and scope

重用 MATLAB ga、原生菁英保留、重複個體 Fitness 重用，以及 N1 共用介面；沒有修改 GA 核心或 N1–N3 檔案。

## Recorded result

Objective calls=11；真實 Simulator=9；不可行候選=2；Exit Code=0；GA 到達 MaxGenerations 正常停止。最佳 rawX=[20 10 20]，effectiveX=[20 10 20 10]，真實 Cost=800.80 秒，且最佳方案已在初始族群中。

## Settings

PopulationSize=4；MaxGenerations=2；EliteCount=1；Optimizer Seed=12；初始族群沿用 N2／N3；不修改 Solver 狀態。

## Evidence and limits

Local evidence alias: LOCAL_N4=OpenTrafficLab_P6N4_GA_Evidence_20261205_01. Original files remain in their source evidence folder. The event Manifest lists selected local-only file hashes. Any copied CSV is identified in the archive Evidence Index. No original evidence was moved or deleted.

只代表新版共同介面初步串接；不代表 GA 性能或跨場景穩定性。Elapsed=222.442 seconds.
