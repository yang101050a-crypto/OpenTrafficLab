# Shared rename check harness failures — 2026-12-09

These were test-command setup failures; neither reached a Simulator invocation or changed Results.

1. The first MATLAB static-check command failed before the file-set assertion because MATLAB received a malformed string-list expression from the PowerShell -batch argument. The corrected retry used MATLAB character-cell arrays. The corrected static checks passed; the failed and retry outputs are both retained as separate log files.
2. The temporary one-call RUN entry patch command used git diff --no-index --label, which this installed Git version does not support. No patch was generated or applied. The cleanup guard attempted to reverse the missing patch and reported an error; the RUN file hash still matches the manifest hash, confirming the file was unchanged. No Simulator call occurred and Results were unchanged.

3. A corrected diff-generation attempt produced a patch, but the non-mutating apply check rejected it because the temporary files and working file had different line-ending normalization. The patch was not applied. The RUN file hash remains equal to the manifest hash. No Simulator call occurred in this attempt and Results were unchanged.4. Pre-commit `git diff --cached --check` found one trailing space at line 2 of the preserved raw MATLAB startup-failure log; that line contains a terminal backspace control character. The raw log is retained unchanged for evidence. No source-code whitespace issue was reported.
