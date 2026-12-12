%初始族群設定、基準解載入、整數相位投影、族群更新及最佳解紀錄｜2026/10/24-20:09
function [xBest, fBest, convergence, info] = cpode_optimizer(ObjectiveFcn, LB, UB, Options)
%CPO_DE_OPTIMIZER General-purpose bounded CPO-DE optimizer.
% Supports optional InitialPopulation and ProjectionFcn.
% ProjectionFcn must accept an m-by-d matrix and return an m-by-d matrix.
% This file preserves the original CPO/DE update strategies.

if nargin < 3
    error('CPO_DE_Optimizer:NotEnoughInputs', ...
        'CPO_DE_Optimizer requires at least (ObjectiveFcn, LB, UB).');
end
if nargin < 4 || isempty(Options)
    Options = struct();
end
if ~isa(ObjectiveFcn, 'function_handle')
    error('CPO_DE_Optimizer:InvalidObjective', ...
        'ObjectiveFcn must be a function handle.');
end
if isempty(LB) || isempty(UB)
    error('CPO_DE_Optimizer:InvalidBounds', 'LB and UB must be non-empty.');
end

LB = LB(:)';
UB = UB(:)';
if numel(LB) ~= numel(UB)
    error('CPO_DE_Optimizer:BoundsMismatch', ...
        'LB and UB must have the same number of elements.');
end
if any(LB > UB)
    error('CPO_DE_Optimizer:LBGreaterThanUB', ...
        'Every element of LB must be <= the corresponding element of UB.');
end
d = numel(LB);

m = getOpt(Options, 'PopulationSize', 100);
Max_FEs = getOpt(Options, 'MaxFEs', 50000);
MaxIters_in = getOpt(Options, 'MaxIterations', []);
F = getOpt(Options, 'F', 0.5);
CR = getOpt(Options, 'CR', 0.8);
Vectorized = getOpt(Options, 'Vectorized', false);
Display = getOpt(Options, 'Display', false);
ProgressFcn = getOpt(Options, 'ProgressFcn', []);
RandomSeed = getOpt(Options, 'RandomSeed', []);
InitialPopulation = getOpt(Options, 'InitialPopulation', []);
ProjectionFcn = getOpt(Options, 'ProjectionFcn', []);

if ~isempty(ProjectionFcn) && ~isa(ProjectionFcn, 'function_handle')
    error('CPO_DE_Optimizer:InvalidProjectionFcn', ...
        'Options.ProjectionFcn must be a function handle.');
end
if ~(isnumeric(m) && isreal(m) && isscalar(m) && isfinite(m) && ...
        m == floor(m) && m >= 3)
    error('CPO_DE_Optimizer:InvalidPopulationSize', ...
        'Options.PopulationSize must be a finite real integer greater than or equal to 3.');
end
if ~isempty(MaxIters_in)
    if ~(isscalar(MaxIters_in) && MaxIters_in == floor(MaxIters_in) && MaxIters_in > 0)
        error('CPO_DE_Optimizer:InvalidMaxIterations', ...
            'Options.MaxIterations must be a positive integer.');
    end
    Max_FEs = MaxIters_in * m;
end
if ~(isscalar(Max_FEs) && isnumeric(Max_FEs) && isfinite(Max_FEs) && Max_FEs > 0)
    error('CPO_DE_Optimizer:InvalidMaxFEs', ...
        'Options.MaxFEs must be a positive finite scalar.');
end
if Max_FEs < m
    error('CPO_DE_Optimizer:MaxFEsTooSmall', ...
        'Options.MaxFEs must be at least PopulationSize.');
end
if ~(isscalar(F) && isnumeric(F) && F > 0)
    error('CPO_DE_Optimizer:InvalidF', 'Options.F must be a positive scalar.');
end
if ~(isscalar(CR) && isnumeric(CR) && CR >= 0 && CR <= 1)
    error('CPO_DE_Optimizer:InvalidCR', ...
        'Options.CR must be a scalar in [0,1].');
end
if ~isempty(ProgressFcn) && ~isa(ProgressFcn, 'function_handle')
    error('CPO_DE_Optimizer:InvalidProgressFcn', ...
        'Options.ProgressFcn must be a function handle.');
end
if ~isempty(RandomSeed)
    rng(RandomSeed);
end

% SECTION 1: INITIALIZATION
Max_Iter = ceil(Max_FEs / m);
convergence = zeros(1, Max_Iter);
Population = repmat(LB, m, 1) + rand(m, d) .* repmat((UB - LB), m, 1);

% Insert caller-provided initial candidates (for this project, the baseline).
if ~isempty(InitialPopulation)
    initPop = InitialPopulation;
    if isvector(initPop)
        initPop = reshape(initPop, 1, []);
    end
    if size(initPop, 2) ~= d || size(initPop, 1) > m || any(~isfinite(initPop(:)))
        error('CPO_DE_Optimizer:InvalidInitialPopulation', ...
            ['InitialPopulation must have at most PopulationSize rows, ' ...
             'd columns, and finite values.']);
    end
    lowerMatrix = repmat(LB, size(initPop, 1), 1);
    upperMatrix = repmat(UB, size(initPop, 1), 1);
    if any(initPop(:) < lowerMatrix(:)) || any(initPop(:) > upperMatrix(:))
        error('CPO_DE_Optimizer:InitialPopulationOutOfBounds', ...
            'InitialPopulation values must lie within LB and UB.');
    end
    Population(1:size(initPop, 1), :) = initPop;
end

% Project candidates before the first objective evaluation and store them.
if ~isempty(ProjectionFcn)
    Population = ProjectionFcn(Population);
    validateProjectedPopulation(Population, m, d);
    Population = max(min(Population, UB), LB);
end

Objective_values = evaluatePopulation(ObjectiveFcn, Population, Vectorized, ...
    sprintf('initial population evaluations 1-%d',m));
checkObjectiveOutput(Objective_values, m);
[fBest, min_idx] = min(Objective_values);
xBest = Population(min_idx, :);

FEs = m;
iter = 1;
convergence(iter) = fBest;
reportProgress(ProgressFcn, Display, iter, Max_Iter, fBest, FEs, Max_FEs);

% SECTION 2: MAIN EVOLUTIONARY LOOP
while FEs < Max_FEs
    U = zeros(m, d);

    for i = 1:m
        Alpha = 1 - FEs / Max_FEs;
        r = rand();

        if r < 0.33
            % Strategy 1: CPO Visual Display
            idx = randi(m);
            while idx == i
                idx = randi(m);
            end
            V_i = Population(i,:) + Alpha * randn(1, d) .* ...
                (Population(idx,:) - Population(i,:));

        elseif r < 0.66
            % Strategy 2: CPO Auditory Warning
            V_i = Population(i,:) + rand(1, d) .* ...
                (xBest - Population(i,:));

        else
            % Strategy 3: DE/best/1 mutation
            r1 = randi(m);
            r2 = randi(m);
            while r1 == i
                r1 = randi(m);
            end
            while r2 == i || r2 == r1
                r2 = randi(m);
            end
            V_i = xBest + F * (Population(r1,:) - Population(r2,:));
        end

        V_i = max(min(V_i, UB), LB);
        j_rand = randi(d);
        for j = 1:d
            if rand() <= CR || j == j_rand
                U(i, j) = V_i(j);
            else
                U(i, j) = Population(i, j);
            end
        end
    end

    % Project trial candidates and keep the evaluated values in the population.
    if ~isempty(ProjectionFcn)
        U = ProjectionFcn(U);
        validateProjectedPopulation(U, m, d);
        U = max(min(U, UB), LB);
    end

    Obj_new = evaluatePopulation(ObjectiveFcn, U, Vectorized, ...
        sprintf('trial population evaluations %d-%d (after FE=%d)', ...
        FEs+1,FEs+m,FEs));
    checkObjectiveOutput(Obj_new, m);
    FEs = FEs + m;

    for i = 1:m
        if Obj_new(i) < Objective_values(i)
            Population(i,:) = U(i,:);
            Objective_values(i) = Obj_new(i);
            if Objective_values(i) < fBest
                fBest = Objective_values(i);
                xBest = Population(i,:);
            end
        end
    end

    iter = iter + 1;
    if iter <= Max_Iter
        convergence(iter) = fBest;
    end
    reportProgress(ProgressFcn, Display, iter, Max_Iter, fBest, FEs, Max_FEs);
end

if nargout > 3
    info = struct();
    info.FEs = FEs;
    info.Iterations = min(iter, Max_Iter);
    info.exitFlag = 1;
end
end

function val = getOpt(Options, name, default)
if isfield(Options, name) && ~isempty(Options.(name))
    val = Options.(name);
else
    val = default;
end
end

function vals = evaluatePopulation(ObjectiveFcn, X, Vectorized, evaluationContext)
m = size(X,1);
if Vectorized
    rawVals = ObjectiveFcn(X);
    issue = objectiveOutputIssue(rawVals,true,m);
    if ~isempty(issue)
        error('CPO_DE_Optimizer:BadObjectiveOutput', ...
            ['ObjectiveFcn returned invalid vectorized costs at %s: %s. ' ...
             'Expected finite real numeric costs in a 1-by-m or m-by-1 vector.'], ...
            evaluationContext,issue);
    end
    vals = rawVals(:)';
else
    vals = zeros(1, m);
    for i = 1:m
        rawVal = ObjectiveFcn(X(i,:));
        issue = objectiveOutputIssue(rawVal,false,m);
        if ~isempty(issue)
            error('CPO_DE_Optimizer:BadObjectiveOutput', ...
                ['ObjectiveFcn returned invalid scalar cost at %s, candidate %d ' ...
                 'of %d: %s. Expected a finite real numeric scalar.'], ...
                evaluationContext,i,m,issue);
        end
        vals(i) = rawVal;
    end
end
end

function issue = objectiveOutputIssue(raw,vectorized,m)
issue = '';
if ~isnumeric(raw)
    issue = sprintf('non-numeric class %s, size %s',class(raw),mat2str(size(raw)));
    return;
end
if ~isreal(raw)
    issue = sprintf('complex output of size %s',mat2str(size(raw)));
    return;
end
if vectorized
    if ~(isequal(size(raw),[1,m]) || isequal(size(raw),[m,1]))
        issue = sprintf('expected a 1-by-%d or %d-by-1 vector, got size %s', ...
            m,m,mat2str(size(raw)));
        return;
    end
    if ~all(isfinite(raw),'all')
        badIndex = find(~isfinite(raw));
        issue = sprintf('non-finite costs at returned vector indices %s', ...
            mat2str(badIndex(:)'));
        return;
    end
else
    if ~isscalar(raw)
        issue = sprintf('expected scalar, got size %s',mat2str(size(raw)));
        return;
    end
    if ~isfinite(raw)
        issue = sprintf('non-finite scalar value %s',mat2str(raw));
    end
end
end

function checkObjectiveOutput(vals, m)
if numel(vals) ~= m
    error('CPO_DE_Optimizer:BadObjectiveOutput', ...
        ['ObjectiveFcn must return exactly one scalar cost per candidate ' ...
         '(expected %d values, got %d).'], m, numel(vals));
end
end

function validateProjectedPopulation(X, m, d)
if ~isnumeric(X) || ~isequal(size(X), [m, d]) || any(~isfinite(X(:)))
    error('CPO_DE_Optimizer:InvalidProjectionOutput', ...
        'ProjectionFcn must return a finite numeric matrix with the same size as its input.');
end
end

function reportProgress(ProgressFcn, Display, iter, Max_Iter, fBest, FEs, Max_FEs)
if ~isempty(ProgressFcn)
    ProgressFcn(iter, Max_Iter, fBest, FEs, Max_FEs);
end
if Display
    fprintf('Iter %4d/%4d | FEs %6d/%6d | Best = %.6e\n', ...
        iter, Max_Iter, FEs, Max_FEs, fBest);
end
end
