function [alphaPosition,alphaScore,history,convergenceRecords,output] = ...
    gwo_optimizer(populationSize,maxIterations, ...
        initialPopulation,gwoStream,feasiblePlans,cfg,objectiveFcn,displayProgress)
%GWO_OPTIMIZER Shared form of the existing Branch 2 GWO.
% The alpha/beta/delta update and feasible projection are retained from the
% N6 limited-integration search. This function contains no evidence writing.

if nargin < 8 || isempty(displayProgress)
    displayProgress = false;
end
if ~isa(objectiveFcn,'function_handle') || ...
        ~isa(gwoStream,'RandStream') || ...
        ~isa(feasiblePlans,'numeric') || isempty(feasiblePlans)
    error('OTL:InvalidGWOInput', ...
        'GWO requires an objective, random stream, and feasible-plan set.');
end
if ~(isnumeric(populationSize) && isreal(populationSize) && ...
        isscalar(populationSize) && isfinite(populationSize) && ...
        populationSize == floor(populationSize) && populationSize >= 3)
    error('OTL:InvalidGWOPopulationSize', ...
        'GWO PopulationSize must be a finite real integer greater than or equal to 3.');
end
validateattributes(maxIterations,{'numeric'}, ...
    {'scalar','real','finite','integer','positive'});
if size(initialPopulation,1) ~= populationSize || ...
        size(initialPopulation,2) ~= cfg.DecisionDimension
    error('OTL:InvalidGWOPopulation', ...
        'InitialPopulation must be PopulationSize-by-DecisionDimension.');
end

positions = initialPopulation;
rawPositions = initialPopulation;
history = zeros(maxIterations,2);
convergenceRecords = repmat(empty_convergence_record(),maxIterations,1);
alphaPosition = [];
alphaScore = NaN;
bestObservedCost = Inf;
functionEvaluations = 0;

for iteration = 1:maxIterations
    fitness = zeros(populationSize,1);
    for wolfIndex = 1:populationSize
        preProjection = rawPositions(wolfIndex,:);
        positions(wolfIndex,:) = project_to_feasible( ...
            preProjection,feasiblePlans,cfg);
        rawCost = objectiveFcn(positions(wolfIndex,:),iteration,wolfIndex, ...
            preProjection,positions(wolfIndex,:));
        if ~isnumeric(rawCost) || ~isreal(rawCost) || ...
                ~isscalar(rawCost) || ~isfinite(rawCost)
            error('OTL:InvalidGWOObjectiveOutput', ...
                ['Objective returned an invalid cost at iteration %d, wolf %d ' ...
                 'of %d. A finite real numeric scalar is required.'], ...
                iteration,wolfIndex,populationSize);
        end
        fitness(wolfIndex) = double(rawCost);
        functionEvaluations = functionEvaluations+1;
        if fitness(wolfIndex) < bestObservedCost
            bestObservedCost = fitness(wolfIndex);
        end
    end

    [sortedFitness,order] = sort(fitness,'ascend');
    alphaScore = sortedFitness(1);
    alphaPosition = positions(order(1),:);
    history(iteration,:) = [iteration,alphaScore];
    convergenceRecords(iteration) = struct( ...
        'Iteration',iteration,'AlphaRawX',alphaPosition, ...
        'AlphaCost',alphaScore,'BestObservedCost',bestObservedCost, ...
        'FunctionEvaluations',functionEvaluations);

    % Branch 2 N6: linear a, standard A/C/D and X1/X2/X3 mean update.
    a = 2-iteration*(2/maxIterations);
    nextRawPositions = zeros(size(positions));
    nextPositions = zeros(size(positions));
    alpha = positions(order(1),:);
    beta = positions(order(min(2,populationSize)),:);
    delta = positions(order(min(3,populationSize)),:);
    for wolfIndex = 1:populationSize
        updated = positions(wolfIndex,:);
        for coordinate = 1:cfg.DecisionDimension
            r1 = rand(gwoStream); r2 = rand(gwoStream);
            A1 = 2*a*r1-a; C1 = 2*r2;
            DAlpha = abs(C1*alpha(coordinate)- ...
                positions(wolfIndex,coordinate));
            X1 = alpha(coordinate)-A1*DAlpha;

            r1 = rand(gwoStream); r2 = rand(gwoStream);
            A2 = 2*a*r1-a; C2 = 2*r2;
            DBeta = abs(C2*beta(coordinate)- ...
                positions(wolfIndex,coordinate));
            X2 = beta(coordinate)-A2*DBeta;

            r1 = rand(gwoStream); r2 = rand(gwoStream);
            A3 = 2*a*r1-a; C3 = 2*r2;
            DDelta = abs(C3*delta(coordinate)- ...
                positions(wolfIndex,coordinate));
            X3 = delta(coordinate)-A3*DDelta;

            updated(coordinate) = round((X1+X2+X3)/3);
        end
        nextRawPositions(wolfIndex,:) = updated;
        nextPositions(wolfIndex,:) = project_to_feasible( ...
            updated,feasiblePlans,cfg);
    end
    positions = nextPositions;
    rawPositions = nextRawPositions;

    if displayProgress
        fprintf('GWO iteration %d/%d: generation Alpha %.2f s; best observed %.2f s\n', ...
            iteration,maxIterations,alphaScore,bestObservedCost);
    end
end

output = struct('IterationsCompleted',maxIterations, ...
    'FunctionEvaluations',functionEvaluations, ...
    'PopulationSize',populationSize,'MaxIterations',maxIterations, ...
    'Message',"Reached configured iteration limit.", ...
    'TerminationReason',"Configured iteration limit reached.", ...
    'BestObservedCost',bestObservedCost);
end

function projected = project_to_feasible(rawX,feasiblePlans,cfg)
if ~isnumeric(rawX) || ~isreal(rawX) || ...
        numel(rawX) ~= cfg.DecisionDimension || any(~isfinite(rawX(:)))
    error('OTL:InvalidGWOProjectionInput', ...
        'Projection input must be a finite real vector of scene dimension.');
end
rawX = round(double(rawX(:)'));
rawPlan = [rawX,cfg.TotalGreenSeconds-sum(rawX)];
distanceSquared = sum((feasiblePlans-rawPlan).^2,2);
[~,idx] = min(distanceSquared);
projected = feasiblePlans(idx,1:cfg.DecisionDimension);
decoded = decode_candidate(projected,cfg);
if ~decoded.feasible || ...
        ~isequal(decoded.effectiveX,feasiblePlans(idx,:))
    error('OTL:InvalidGWOProjection', ...
        'Nearest-feasible projection failed the shared Decoder.');
end
end

function record = empty_convergence_record()
record = struct('Iteration',0,'AlphaRawX',[], ...
    'AlphaCost',NaN,'BestObservedCost',NaN,'FunctionEvaluations',0);
end
