# P-5B GA Fixture-only 首次失敗紀錄

- 研究事件日期：2026-11-30
- ActualExecutionStatus: FAIL
- CostType: GA_Fixture_SyntheticCost
- RealSimulatorCalls: 0
- 記錄性質：歷史失敗證據的文字索引；原始輸出留在本機隔離資料夾。
- Notion 紀錄：[P-5B GA Fixture-only 失敗紀錄](https://app.notion.com/p/428a020471e381c9bf7aeaeab5c91f82)

## 測試設定

MATLAB R2026a Update 5；MATLAB ga；PopulationSize=6；MaxGenerations=1；Optimizer seed=12；InitialPopulationMatrix 首列為 [15 15 15 15]；搜尋界限 [10 10 10 10] 至 [15 15 15 15]；UseParallel=false；UseVectorized=false；HybridFcn=[]。Fitness 是四維整數投影後對 [12 12 12 12] 的平方距離，僅為合成測試值，不是交通停等秒數。

## 已完成部分

- GA 求解器實際執行一代，控制台記錄 Func-count=12。
- 候選 CSV 中包含初始候選 [15 15 15 15]，其合成 Cost 為 36。
- 控制台回報最佳合成 Cost 為 9；候選 CSV 的 Eval 12 亦記錄 Cost 9。
- Solver MAT 保存 x、fval、exitflag、output、population、scores；Runner 的立即載入及六項輸出相等檢查已通過。
- Convergence CSV 已保存一筆 Generation 1 記錄，Best=9、FunEval=12。

## 失敗與未完成驗收

- Candidates CSV 的 rawX 讀回精確比較失敗，錯誤為「Candidate CSV rawX differs.」。目前未確認差異元素及幅度；不能直接歸因於 CSV 精度截斷。
- MATLAB_PREFDIR_Restored=False；根因未知。
- Convergence 的主流程讀回驗證未完成。
- Summary MAT 不存在。
- RNG、MATLAB path、pwd、figure 的完整恢復驗收未完成。
- MATLAB 退出碼為 1。

本次失敗是候選 CSV 驗收及環境恢復紀錄未通過，不能改判為 PASS。這不是 GA × Section_001 真實整合結果；本次沒有呼叫 adapter、Mock simulator 或真實交通 simulator。之後若有修復，須以新識別另行保存，不得覆寫本紀錄。

## 原始證據

原始 Runner、Launcher、cleanup helper、Solver/Candidates/Convergence/Error MAT、CSV、stdout、stderr、命令及退出碼均留在本機 P-5B 隔離資料夾。Git 只保存本 README、Manifest 與 Evidence Index，不含原始執行資料。
