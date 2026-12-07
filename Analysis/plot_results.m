%% 版本更新：2026-10-23
% 10/22 baseline: compare convergence curves for five algorithms
% Settings: population size = 20, iterations/generations = 20.
% START_HERE2 inflow remains [800, 800, 500, 500].
% This script reads only the named legacy files; it does not substitute runs.

clear; clc;
eventStartTime = datetime('now', 'TimeZone', 'Asia/Taipei');

analysisFolder = fileparts(mfilename('fullpath'));
projectRoot = fileparts(analysisFolder);
researchUtilitiesFolder = fullfile(projectRoot, 'Research', 'Utilities');
addpath(researchUtilitiesFolder);
[taskEvidenceID, outputDir] = createStage2EvidenceDirectory(projectRoot, ...
    'TASK', 'ANALYSIS', 'COMMON', eventStartTime);
inputPaths = {
    fullfile(projectRoot, 'Optimization', 'GA', ...
        'GA_20_Pop20_Convergence_Curve.xlsx')
    fullfile(projectRoot, 'Optimization', 'CPODE', ...
        'CPODE_20_Pop20_Convergence_Curve.xlsx')
    fullfile(projectRoot, 'Optimization', 'GWO', ...
        'GWO_20_Pop20_Convergence_Curve.xlsx')
    fullfile(projectRoot, 'Optimization', 'PSO', ...
        'PSO_20_Pop20_Convergence_Curve.xlsx')
    fullfile(projectRoot, 'Optimization', 'SA', ...
        'SA_20_T1500_Convergence_Curve.xlsx')
};
algorithmNames = {'GA', 'CPO-DE', 'GWO', 'PSO', 'SA'};
missingFiles = inputPaths(~cellfun(@(p) isfile(p), inputPaths));
if ~isempty(missingFiles)
    error('plot_results:MissingHistoricalInputs', ...
        'Required legacy convergence inputs are missing: %s', ...
        strjoin(missingFiles, '; '));
end

% Read the exact five named historical inputs; never substitute another Run.
ga_curve = readtable(inputPaths{1});
cpode_curve = readtable(inputPaths{2});
gwo_curve = readtable(inputPaths{3});
pso_curve = readtable(inputPaths{4});
sa_curve = readtable(inputPaths{5});

% Validate required column names.
curves = {ga_curve, cpode_curve, gwo_curve, pso_curve, sa_curve};
for k = 1:numel(curves)
    if ~all(ismember({'Iteration', 'BestCost'}, ...
            curves{k}.Properties.VariableNames))
        error('%s convergence file must contain columns named Iteration and BestCost.', ...
            algorithmNames{k});
    end
end

% Plot all five convergence curves in one figure.
fig = figure( ...
    'Name', '10/22 Five-Algorithm Convergence Comparison', ...
    'Color', 'w', ...
    'Position', [100, 100, 1000, 600]);

hold on;
plot(ga_curve.Iteration, ga_curve.BestCost, '-o', ...
    'LineWidth', 1.8, 'MarkerSize', 5, 'DisplayName', 'GA');
plot(cpode_curve.Iteration, cpode_curve.BestCost, '-s', ...
    'LineWidth', 1.8, 'MarkerSize', 5, 'DisplayName', 'CPO-DE');
plot(gwo_curve.Iteration, gwo_curve.BestCost, '-^', ...
    'LineWidth', 1.8, 'MarkerSize', 5, 'DisplayName', 'GWO');
plot(pso_curve.Iteration, pso_curve.BestCost, '-d', ...
    'LineWidth', 1.8, 'MarkerSize', 5, 'DisplayName', 'PSO');
plot(sa_curve.Iteration, sa_curve.BestCost, '-v', ...
    'LineWidth', 1.8, 'MarkerSize', 5, 'DisplayName', 'SA');

xlabel('Iteration / recorded step');
ylabel('Best total waiting time (seconds)');
title('10/22 Convergence Curves: GA, CPO-DE, GWO, PSO, SA');
legend('Location', 'best');
grid on;
box on;
hold off;

% Keep derived figures in a unique TaskEvidenceID directory, never in the archive.
exportgraphics(fig, ...
    fullfile(outputDir, '10-22_Five_Algorithm_Convergence.png'), ...
    'Resolution', 300);
savefig(fig, fullfile(outputDir, '10-22_Five_Algorithm_Convergence.fig'));
disp(['Saved analysis outputs under TaskEvidenceID: ', taskEvidenceID]);