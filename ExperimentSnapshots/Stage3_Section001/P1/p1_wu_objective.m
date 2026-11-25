function [scalarMetric, result] = p1_wu_objective(phaseCandidate, cfg)
% P1-only objective-shaped adapter for the pinned Wu simulator.
% phaseCandidate is already in Wu semantics:
% [EW_through, EW_protected_left, NS_through, NS_protected_left].
% This does not map OpenTrafficLab's four approach phases.
validateattributes(phaseCandidate, {'numeric'}, {'vector','numel',4,'positive','finite'});
expected = '[EW_through, EW_protected_left, NS_through, NS_protected_left]';
assert(isstruct(cfg) && isfield(cfg,'PhaseSemantics') && ...
    strcmp(cfg.PhaseSemantics, expected), ...
    'P1:PhaseSemantics', 'Phase semantics must be explicitly set to the Wu ordering.');

phaseSeconds = phaseCandidate(:)'; % Shape normalization only; no semantic remapping.
result = runWuProjectV2Simulation(phaseSeconds, cfg.SimulationSeconds, ...
    cfg.Inflow, cfg.TurnWeights, cfg.PlaybackSpeed, cfg.MotorcycleShare, ...
    cfg.ShowPaths, cfg.CarFollowingModel);

% Temporary scalar evaluation indicator from the actual simulator result.
% It is not OpenTrafficLab START_HERE2 Cost and has no virtual-queue penalty.
scalarMetric = double(result.totalWaitSeconds);
validateattributes(scalarMetric, {'numeric'}, {'scalar','finite','nonnegative'});
end
