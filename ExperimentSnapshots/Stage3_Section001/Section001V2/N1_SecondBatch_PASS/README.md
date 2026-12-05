# 共同介面第二次 MATLAB Batch 成功

- Event ID: P-6-N1-02
- Event date: 2026-12-05
- Status: PASS

## Method and scope

在 decoder_case 回傳簽章修正後，執行一次 MATLAB R2026a batch。

## Recorded result

8 項 Decoder 驗證通過；兩次真實 Simulator 呼叫：基準 [15 15 15 15] Cost=833 秒，替代 [14 16 15 15] Cost=832 秒。Solver calls=0；Exit Code=0；path、RNG、figures 還原旗標為真。

## Settings

新版 Simulator commit 6e42dee5410ea7913260eb15cd0c345415990655；固定週期 78 秒、模擬 120 秒；Traffic Seed=7；enableVisualization=false。

## Evidence and limits

Local evidence alias: LOCAL_N1_PASS=OpenTrafficLab_P6N1_Evidence_20261205_02. Original files remain in their source evidence folder. The event Manifest lists selected local-only file hashes. Any copied CSV is identified in the archive Evidence Index. No original evidence was moved or deleted.

僅驗證共同場景介面，不是最佳化結果。Batch wall elapsed=50.803 seconds; internal reported elapsed=42.7302652 seconds.
