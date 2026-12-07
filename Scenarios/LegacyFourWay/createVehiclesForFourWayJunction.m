%固定車流亂數但不污染最佳化器 RNG｜2026-10-24-20:09
function cars = createVehiclesForFourWayJunction(s, net, InjectionRate, TurnRatio)
%CREATEVEHICLESFORFOURWAYJUNCTION Create vehicles for a four-way junction.
% Uses a fixed random sequence for repeatable traffic demand, then restores
% the caller's random-number-generator state so the optimizer's RNG is not
% reset or consumed by this function.

% Save caller RNG state and restore it automatically when this function exits.
rngState = rng;
rngCleanup = onCleanup(@() rng(rngState)); 
rng(0);

% Copyright 2020 - 2020 The MathWorks, Inc.
numEntryRoads = 4;
numTurns = 3; 

[s, net, InjectionRate, TurnRatio] = ...
    checkInputs(s, net, InjectionRate, TurnRatio);

cars = driving.scenario.Vehicle.empty;

for i = 1:numEntryRoads
    entryTimes = generatePoissonEntryTimes( ...
        s.SimulationTime, s.StopTime, InjectionRate(i));

    for entryTime = entryTimes
        j = discretize(rand, [0 cumsum(TurnRatio)]);
        path = [net(i), net(i).ConnectsTo(j), ...
            net(i).ConnectsTo(j).ConnectsTo(1)];
        pos = path(1).getRoadCenterFromStation(0);
        [~, direction, ~] = path(1).getStationDistance(pos(1:2));

        car = vehicle(s, 'Position', pos, ...
            'EntryTime', entryTime, 'Velocity', [10, 0, 0]);
        car.ForwardVector = [direction, 0];
        ms = DrivingStrategy(car, 'NextNode', path);
        cars(end+1) = car; 
    end
end
end

function entryTimes = generatePoissonEntryTimes(tMin, tMax, mu)
t = tMin;
minHeadway = 1;
entryTimes = [];

while t < tMax
    headway = -log(rand) * 3600 / mu;
    headway = max(minHeadway, headway);
    t = t + headway;
    if t < tMax
        entryTimes(end+1) = t; 
    end
end
end

function [s, net, InjectionRate, TurnRatio] = ...
        checkInputs(s, net, InjectionRate, TurnRatio)
if isinf(s.StopTime)
    error('Simulation Stop Time cannot be infinite');
end

if length(InjectionRate) == 1
    InjectionRate = repmat(InjectionRate, 1, 4);
elseif length(InjectionRate) ~= 4
    error('Incorrect number of Injection Times');
end

TurnRatio = TurnRatio ./ sum(TurnRatio);
end