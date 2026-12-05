# SA 新版共同場景初步整合

- Event ID: P-6-N5-SA
- Event date: 2026-12-06
- Status: PASS_WITH_LIMITATIONS

## Method and scope

使用 simulannealbnd 和合法整數交換鄰域；共用 N1 Decoder／ObjectiveFcn；OutputFcn 在安全門檻停止。

## Recorded result

Objective calls=10；真實 Simulator=10；不可行候選=0；Exit Code=0。最佳 rawX=[24 10 12]，effectiveX=[24 10 12 14]，真實 Cost=746.80 秒，比共同介面基準 833 秒低 86.20 秒。OutputFcn 在 funccount=10 停止；exit message 表示由 output／plot function 停止，不代表數學收斂。

## Settings

Optimizer Seed=12；Proposal Seed=101；InitialTemperature=1500；TemperatureFcn=temperatureexp；AcceptanceFcn=acceptancesa；ReannealInterval=40；MaxIterations=10；MaxFunctionEvaluations=11；硬上限 12；Traffic Seed=7。

## Evidence and limits

Local evidence alias: LOCAL_N5=OpenTrafficLab_P6N5_SA_Evidence_20261206_01. Original files remain in their source evidence folder. The event Manifest lists selected local-only file hashes. Any copied CSV is identified in the archive Evidence Index. No original evidence was moved or deleted.

安全停止符合預算設計；單次小規模初步整合，不與其他演算法作正式比較。Elapsed=224.710 seconds.
