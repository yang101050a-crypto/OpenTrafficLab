function decoded = section001_v2_shared_decode_candidate(rawX,cfg)
%DECODE_SECTION001_V2_CANDIDATE Decode independent coordinates to phase greens.
% The phase count, decision dimension, bounds, and fixed green total come
% from cfg. This initial adapter supports fixed-cycle plans with one derived
% final phase; it does not implement variable-cycle optimization.

decoded = struct( ...
    'rawX',rawX, ...
    'effectiveX',[], ...
    'feasible',false, ...
    'violationReasons',strings(0,1), ...
    'integerizationRule',cfg.IntegerizationRule);

if ~isnumeric(rawX)
    decoded = add_violation(decoded,'Input must be numeric.');
end
if isnumeric(rawX) && ~isreal(rawX)
    decoded = add_violation(decoded,'Input must contain real values.');
end
if isnumeric(rawX) && (~isvector(rawX) || ...
        numel(rawX) ~= cfg.DecisionDimension)
    decoded = add_violation(decoded,'Input dimension does not match the scene.');
end
if isnumeric(rawX) && any(~isfinite(rawX(:)))
    decoded = add_violation(decoded,'Input must contain only finite values.');
end
if cfg.DecisionDimension ~= cfg.PhaseCount - 1
    decoded = add_violation(decoded, ...
        'This fixed-cycle decoder requires one derived final phase.');
end
if ~strcmpi(cfg.CycleMode,'Fixed')
    decoded = add_violation(decoded, ...
        'This preliminary decoder supports only fixed-cycle scenes.');
end
if numel(cfg.PhaseLowerBoundSeconds) ~= cfg.PhaseCount || ...
        numel(cfg.PhaseUpperBoundSeconds) ~= cfg.PhaseCount
    decoded = add_violation(decoded,'Scene phase bounds have invalid dimensions.');
end
if ~isempty(decoded.violationReasons)
    return;
end

independent = round(double(rawX(:)'));
phasePlan = zeros(1,cfg.PhaseCount);
phasePlan(1:cfg.DecisionDimension) = independent;
phasePlan(end) = cfg.TotalGreenSeconds - sum(independent);
decoded.effectiveX = phasePlan;

for phaseIndex = 1:cfg.PhaseCount
    if phasePlan(phaseIndex) < ...
            cfg.PhaseLowerBoundSeconds(phaseIndex)-cfg.ConstraintTolerance
        decoded = add_violation(decoded, ...
            sprintf('Phase %d is below its lower bound.',phaseIndex));
    elseif phasePlan(phaseIndex) > ...
            cfg.PhaseUpperBoundSeconds(phaseIndex)+cfg.ConstraintTolerance
        decoded = add_violation(decoded, ...
            sprintf('Phase %d is above its upper bound.',phaseIndex));
    end
end
if any(phasePlan ~= round(phasePlan))
    decoded = add_violation(decoded,'Decoded phases must be integer seconds.');
end
if abs(sum(phasePlan)-cfg.TotalGreenSeconds) > cfg.ConstraintTolerance
    decoded = add_violation(decoded, ...
        'Decoded greens do not equal the fixed total green time.');
end
decoded.feasible = isempty(decoded.violationReasons);
end

function decoded = add_violation(decoded,message)
decoded.violationReasons(end+1,1) = string(message);
end