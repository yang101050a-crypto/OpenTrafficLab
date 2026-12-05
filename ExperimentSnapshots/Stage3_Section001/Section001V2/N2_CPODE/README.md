# CPO-DE 新版共同場景初步整合

- Event ID: P-6-N2-CPODE
- Event date: 2026-12-05
- Status: PASS_WITH_LIMITATIONS

## Method and scope

重用 CPO_DE_Optimizer.m 和 N1 共用場景 Decoder／ObjectiveFcn；未修改核心。

## Recorded result

Solver FEs=12；Objective calls=12；真實 Simulator=11；不可行候選=1；Simulator failures=0。最佳 rawX=[20 10 19]，effectiveX=[20 10 19 11]，真實 Cost=799.80 秒。

## Settings

PopulationSize=4；MaxFEs=12；F=0.5；CR=0.8；RandomSeed=12；Traffic Seed=7；初始族群四列；不設定 MaxIterations。

## Evidence and limits

Local evidence alias: LOCAL_N2=OpenTrafficLab_P6N2_CPODE_Evidence_20261205_01. Original files remain in their source evidence folder. The event Manifest lists selected local-only file hashes. Any copied CSV is identified in the archive Evidence Index. No original evidence was moved or deleted.

一次小規模串接，不是正式穩定化或效能結論。文字證據未單獨保存 batch elapsed 數值。
