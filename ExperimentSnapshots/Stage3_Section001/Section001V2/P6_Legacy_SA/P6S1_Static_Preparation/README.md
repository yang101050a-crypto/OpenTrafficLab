# 舊版 Section_001 SA 隔離 Runner 靜態準備

- Event ID: P-6-S1
- Event date: 2026-12-05
- Status: STATIC_PREPARATION（未執行 MATLAB）

## Method and scope

隔離 SA Runner、整數鄰域、預算守門及環境保護程式已完成靜態整理；依原始 README，MATLAB、SA、Adapter 及交通 Simulator 均未執行。

## Recorded result

舊場景以四維時相 [15 15 15 15]、各相 10–15 秒且無固定總綠燈為準；初始設定 12 次 FEs 上限，另有 Proposal Seed 101。

## Settings

InitialTemperature=1500；temperatureexp；acceptancesa；ReannealInterval=40；MaxIterations=12；MaxFunctionEvaluations=12；Traffic Seed=7。這是舊場景準備，不是新版共同場景結果。

## Evidence and limits

Local evidence alias: LOCAL_P6_S1=OpenTrafficLab_P6_Isolated_20261205/P6S1_SA_Section001_OldScenario_20261205_01. Original files remain in their source evidence folder. The event Manifest lists selected local-only file hashes. Any copied CSV is identified in the archive Evidence Index. No original evidence was moved or deleted.

靜態檢視不代表 MATLAB 語法或執行驗證。來源 Runner 和外部模擬器未納入公開 Repository。
