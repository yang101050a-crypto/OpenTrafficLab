# P-5C GA × P-3R Adapter Mock 首次解析失敗

- 研究事件日期：2026-11-30
- ActualExecutionStatus: FAIL
- CostType: GA_AdapterMock_SyntheticCost
- ActualFitnessEvaluations: 0
- AdapterCalls: 0
- MockSimulatorCalls: 0
- RealSimulatorCalls: 0
- 記錄性質：首次執行失敗的文字索引；原始檔案及程序輸出留在本機隔離資料夾。

## 測試目的

原定驗證 MATLAB ga → GA ObjectiveFcn → P-3R Adapter → 合成 Mock Simulator 的資料交換與呼叫鏈。本次是介面驗證，並非真實交通模擬；沒有產生有效的 GA Cost 或最佳解。

## 實際執行與失敗

- MATLAB R2026a batch 實際啟動一次，退出碼為 1；stdout 為空。
- MATLAB 在 Runner 第 221 行、Column 16 發生解析錯誤：Global or persistent variables must be declared in the same scope where they are first used. Move the declaration for variable 'P5C_MOCK_STATE' to the outermost function before its first use.
- 錯誤位置是在巢狀 objectiveFcn 內再次宣告 global P5C_MOCK_STATE；外層函式已先宣告同一 global。這與巢狀函式及外層共享 global 宣告衝突。
- MATLAB 未進入 Runner 主體；GA、ObjectiveFcn、Adapter、Mock 及真實 Section_001 simulator 呼叫均為 0。
- 沒有產生 GA Solver、Candidates、Convergence 或 Summary 結果。
- 後續巢狀函式是否另有作用域問題，因 MATLAB 在此解析錯誤停止，尚未驗證。

## 核准與環境紀錄

第一次命令核准請求因命令換行格式比對問題，在 MATLAB 啟動前停止。之後經正式介面重新核准，實際啟動一次 MATLAB batch。失敗後沒有修改或重跑。

Launcher 紀錄 MATLAB_PREFDIR_Unchanged=True、TEMP_Unchanged=True、TMP_Unchanged=True，且 MATLABProcessStillRunning=False。這些是父程序環境及程序殘留檢查；Runner 未執行，因此不代表 Runner 內部 cleanup、path、RNG、pwd 或圖形恢復已通過。

## 後續待處理

需在新的隔離版本處理 P5C_MOCK_STATE 的作用域宣告，再另行申請解析／Mock 驗證。此歸檔不代表修復、串接成功或真實交通測試。

原始 Runner、Mock、Launcher、cleanup helper、source manifest、命令、stdout、stderr、退出碼與環境紀錄均保留於本機 P-5C 隔離資料夾，並以 Manifest 中的雜湊追溯。Git 僅保存本摘要、Manifest 與 Evidence Index，不含原始程式或執行輸出。