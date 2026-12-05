# P-6-N1-01 — Manifest

- Event: 共同介面首次 MATLAB Batch 失敗
- Event date: 2026-12-05
- Status: FAIL
- Branch context: experiment/stage3-section001-v2; archive preparation based on HEAD 92095057323f13418a5b8c78692ac45592ca280d
- MATLAB version when applicable: R2026a
- Simulator when applicable: Sirius170/TwoStageIntersectionSimulation, commit 6e42dee5410ea7913260eb15cd0c345415990655
- Method: 執行共同 Decoder 驗收時，在第一個 baseline decode case 因 decoder_case 呼叫端及回傳數量不一致而停止。
- Parameters: 原定 8 項 Decoder 測試；[15 15 15 15] 及 [14 16 15 15] 兩個模擬方案在失敗 batch 中均未執行。
- Result: MATLAB R2026a Exit Code=1；錯誤 MATLAB:TooManyOutputs；Simulator calls=0；Solver calls=0；Cost 未產生。path、RNG 與原有 figures 還原旗標為真。
- Local evidence alias: LOCAL_N1_FAIL=OpenTrafficLab_P6N1_Evidence_20261205_01
- Raw evidence disposition: source files remain local and were not moved or deleted; only explicitly listed safe CSVs are copied into this archive.
- Limits: 這份 FAIL 證據保留，不被第二次成功結果覆蓋或改判。

## Local source evidence SHA-256

| Relative file in local evidence alias | Bytes | SHA-256 |
|---|---:|---|
| p6n1_summary.txt | 712 | 1144DE5D7963563F6AA881B4F0EAAF5C7020F27EE91BF3C955382E2AFC23820C |
| matlab_exit_code.txt | 3 | F1B2F662800122BED0FF255693DF89C4487FBDCF453D3524A42D4EC20C3D9C04 |
| matlab_batch.log | 911 | F463C2BD63CCCE1FF01F214647FD40A5C45138C51A84AA9DF5BCB36F4CD2463C |
| decoder_checks.csv | 74 | F312824AEA541849E582D259BF3E8E14C7CE7FCFC7B59B877D0EF346142A79D7 |
