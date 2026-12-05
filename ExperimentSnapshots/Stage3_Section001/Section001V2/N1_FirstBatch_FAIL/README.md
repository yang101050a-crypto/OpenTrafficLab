# 共同介面首次 MATLAB Batch 失敗

- Event ID: P-6-N1-01
- Event date: 2026-12-05
- Status: FAIL

## Method and scope

執行共同 Decoder 驗收時，在第一個 baseline decode case 因 decoder_case 呼叫端及回傳數量不一致而停止。

## Recorded result

MATLAB R2026a Exit Code=1；錯誤 MATLAB:TooManyOutputs；Simulator calls=0；Solver calls=0；Cost 未產生。path、RNG 與原有 figures 還原旗標為真。

## Settings

原定 8 項 Decoder 測試；[15 15 15 15] 及 [14 16 15 15] 兩個模擬方案在失敗 batch 中均未執行。

## Evidence and limits

Local evidence alias: LOCAL_N1_FAIL=OpenTrafficLab_P6N1_Evidence_20261205_01. Original files remain in their source evidence folder. The event Manifest lists selected local-only file hashes. Any copied CSV is identified in the archive Evidence Index. No original evidence was moved or deleted.

這份 FAIL 證據保留，不被第二次成功結果覆蓋或改判。
