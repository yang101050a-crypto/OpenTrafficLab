% OpenTrafficLab starter: fixed-time four-way junction (not optimization).
projectRoot = fileparts(mfilename('fullpath'));
legacySceneFolder = fullfile(projectRoot, 'Scenarios', 'LegacyFourWay');
simulationFolder = fullfile(projectRoot, 'Simulation');
addpath(projectRoot, legacySceneFolder, simulationFolder);

% Editable settings:
inflow = [700 700 700 700]; % 車流量
turnWeights = [20 60 20];   % 左.直.右
phaseSeconds = [15 15 15 15]; %綠燈秒數
simulationSeconds = 100;
playbackSpeed = 5; %執行速度

assert(numel(inflow)==4 && all(isfinite(inflow)) && all(inflow>=0));
assert(numel(phaseSeconds)==4 && all(isfinite(phaseSeconds)) && all(phaseSeconds>0));
assert(numel(turnWeights)==3 && all(turnWeights>=0) && sum(turnWeights)>0);
s = createFourWayJunctionScenario();
s.StopTime = simulationSeconds;
s.SampleTime = 0.05;
net = createFourWayJunctionNetwork(s);
cars = createVehiclesForFourWayJunction(s,net,inflow,turnWeights);
traffic = trafficControl.TrafficLight(net(9:end), ...
    'Cliques',[1 1 1 2 2 2 3 3 3 4 4 4], ...
    'Cycle',[0 cumsum(phaseSeconds)]);
plot(s);
ax = gca;
fig = ancestor(ax,'figure');
xlim(ax, ax.XLim + [-5 5]);
ylim(ax, ax.YLim + [-5 5]);
view(ax,2);
initializeOTLScenario(s);
wallClock = tic;

while isgraphics(fig) && advance(s)
    traffic.plotOpenPaths(ax);
    title(ax,sprintf('Four-way junction | %.1f / %.1f s',s.SimulationTime,s.StopTime));
    drawnow limitrate;
    pause(max(0,s.SimulationTime/playbackSpeed-toc(wallClock)));
end
fprintf('Simulation stopped at %.2f seconds.\n',s.SimulationTime);
