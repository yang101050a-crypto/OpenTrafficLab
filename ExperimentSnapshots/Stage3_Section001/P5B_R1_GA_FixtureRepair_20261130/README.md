# P-5B-R1 GA Fixture 修復驗證

- Experiment ID: P5B_R1_GA_FixtureRepair_20261130
- Research event date: 2026-11-30
- ActualExecutionStatus: PASS_WITH_LIMITATIONS
- CostType: GA_Fixture_SyntheticCost
- CostUnit: synthetic units; not traffic seconds
- RealSimulatorCalls: 0
- AdapterCalls: 0
- MockSimulatorCalls: 0
- Notion record: [P-5B-R1 修復驗證](https://app.notion.com/p/428a020471e381c0ac62eb6067bdea1f)

## 與原始 P-5B FAIL 的關係

P-5B 首次 Fixture-only 執行仍為 FAIL，並已由 G3-5-F0 歸檔。該次 Candidates CSV 的 rawX 精確讀回比較失敗，且記錄 MATLAB_PREFDIR_Restored=False。R1 是獨立修復驗證，沒有覆寫或改判 P-5B。

原 P-5B rawX 的精確差異與 MATLAB_PREFDIR 還原旗標為 False 的確切原因，仍未查明。R1 的 CSV 修復不能證明原失敗一定由數值精度造成。

本次核准歷程：首次執行請求因缺少明確授權被拒，當時沒有啟動 MATLAB；其後使用者明確授權並完成正式核准，之後只執行一次 R1 MATLAB batch。沒有繞過核准，也沒有重跑。

## 測試設定與結果

- MATLAB solver: ga
- MATLAB release: R2026a；Runner 檢查 release 為 2026a。文字輸出未包含 Update build 字串。
- PopulationSize=6；MaxGenerations=1；Optimizer Seed=12
- InitialPopulationMatrix 首列：[15 15 15 15]
- 搜尋界限：[10 10 10 10] 至 [15 15 15 15]
- Fixture 公式：sum((round(rawX)-[12 12 12 12]).^2)
- 實際 Fitness evaluations：12；不是 12 代
- 不同 effectiveX：10 種
- 初始候選 [15 15 15 15] 的合成 Cost：36
- 最佳已評估 effectiveX：[10 12 10 11]
- Solver fval：9 個 synthetic units
- exitflag：0；GA 因達到 MaxGenerations=1 停止，不表示數學收斂
- Convergence：Generation 1、Best 9、FunEval 12
- MATLAB exit code：0；stderr 為空

此測試未呼叫 START_HERE2、P-3R adapter、Mock simulator 或真實 Section_001 simulator。合成 Cost 不是交通等待秒數，不可與真實交通 Cost 比較。

## 修復與保存驗收

R1 Runner 將 CSV rawX 欄位以 %.17g 表示 double 值，讀回時轉為 double，並保留 isequaln 精確比較。此修復在 R1 的 12 筆候選上通過。

MAT 保存原始數值 records。Solver MAT 的 x、fval、exitflag、output、population、scores 均保存並由 Runner 讀回比較。Candidates MAT/CSV、Convergence MAT/CSV 及 Summary MAT 的保存和讀回斷言均通過。

Launcher 將 MATLAB_PREFDIR、TEMP、TMP 設在本次 MATLAB 子程序環境。Runner 的實際 prefdir/TEMP/TMP 路徑檢查及 RNG、path、pwd、figure 清理斷言通過。launcher_environment_restore.txt 記錄 MATLAB_PREFDIR_Restored=True、TEMP_Restored=True、TMP_Restored=True；執行後未發現 MATLAB 程序殘留。

Cleanup helper 未修改，SHA-256 與原 P-5B helper 相同。

## 證據位置與排除內容

本機證據以 LOCAL_P5BR1_ROOT=P5B_ROOT/P5B_R1_GA_FixtureRepair_20261130_01 追溯。各來源與輸出 SHA-256 列於同目錄 Manifest.md 及 Stage3_Section001/Evidence_Index.md。

本次 Git 歸檔只保存 README、Manifest 與 Evidence Index 摘要。Runner、Launcher、helper、MAT、CSV、stdout、stderr、命令、偏好、TEMP、TMP、程序暫存與其他執行輸出均留在本機，不納入 Git。

## 限制

- 原 P-5B rawX 差異及 MATLAB_PREFDIR_Restored=False 的根因仍未知。
- 本次沒有觸發第 13 次預算拒絕分支。
- 只有固定 seed、單次、一代的合成 GA Fixture 搜尋。
- 尚未串接 Section_001 adapter，也沒有 GA × Section_001 真實交通模擬。
- 此結果不能用於 GA、PSO、CPO-DE 的交通效能排名。
- 本文件記錄既有 P-5B-R1 執行證據，不表示本次 Git 歸檔期間重新執行或重新讀取了 MATLAB MAT 檔。