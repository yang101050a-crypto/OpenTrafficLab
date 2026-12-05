# PSO 新版共同場景初步整合

- Event ID: P-6-N3-PSO
- Event date: 2026-12-05
- Status: PASS_WITH_LIMITATIONS

## Method and scope

重用 MATLAB particleswarm 與 N1 共用場景介面；沒有 PSO 核心或 N1／N2 程式修改。

## Recorded result

Solver funccount=12；真實 Simulator=7；不可行候選=5；至少一個初始族群後的合法候選完成模擬。最佳 rawX 約 [24.3007 10.4099 10.0541]，effectiveX=[24 10 10 16]，真實 Cost=744.80 秒。

## Settings

nvars=3；SwarmSize=4；MaxIterations=2；Optimizer Seed=12；UseParallel=false；UseVectorized=false；HybridFcn=[]；Traffic Seed=7。

## Evidence and limits

Local evidence alias: LOCAL_N3=OpenTrafficLab_P6N3_PSO_Evidence_20261205_01. Original files remain in their source evidence folder. The event Manifest lists selected local-only file hashes. Any copied CSV is identified in the archive Evidence Index. No original evidence was moved or deleted.

五個不可行候選以 Inf 表示並消耗 Solver 評估而不呼叫 Simulator；Inf 會影響族群平均統計。一次串接結果，不作排名。Elapsed=167.463 seconds.
