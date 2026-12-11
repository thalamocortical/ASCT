function experiments = sc_expandExperiments(scenarios, mv, runCfg)
%SC_EXPANDEXPERIMENTS Expand ScenarioConfig x MultiverseConfig.
%
% sc_expandMultiverse owns the analysis grid for one scenario.
% This function adds the outer ScenarioConfig dimension and returns
% one flat array of ResolvedExperiment structures.

if nargin < 1 || isempty(scenarios)
    scenarios = {sc_defaultScenario()};
end

if nargin < 2 || isempty(mv)
    mv = sc_defaultMultiverse();
end

if nargin < 3 || isempty(runCfg)
    runCfg = sc_defaultRun();
end

if isstruct(scenarios)
    scenarioList = num2cell(scenarios);
elseif iscell(scenarios)
    scenarioList = scenarios;
else
    error( ...
        "ASCT:Experiment:InvalidScenarios", ...
        "scenarios must be a ScenarioConfig struct, struct array, or cell array.");
end

nScenarios = numel(scenarioList);

assert(nScenarios >= 1, ...
    "ASCT:Experiment:EmptyScenarioGrid", ...
    "At least one scenario is required.");

experiments = struct([]);

for scenarioIndex = 1:nScenarios

    scenario = scenarioList{scenarioIndex};

    assert(isstruct(scenario), ...
        "ASCT:Experiment:InvalidScenario", ...
        "Scenario %d is not a struct.", scenarioIndex);

    assert(isfield(scenario,'id'), ...
        "ASCT:Experiment:MissingScenarioId", ...
        "Scenario %d has no id.", scenarioIndex);

    localExperiments = sc_expandMultiverse( ...
        scenario, ...
        mv, ...
        runCfg);

    nLocal = numel(localExperiments);
    globalOffset = numel(experiments);

    for localIndex = 1:nLocal

        mvIndex = localExperiments(localIndex).multiverse.index;

        localExperiments(localIndex).id = ...
            string(scenario.id) + ...
            "__mv_" + ...
            string(sprintf('%04d',mvIndex));

        localExperiments(localIndex).grid = struct( ...
            'scenarioIndex', scenarioIndex, ...
            'scenarioCount', nScenarios, ...
            'multiverseIndex', mvIndex, ...
            'multiverseCount', nLocal, ...
            'globalIndex', globalOffset + localIndex, ...
            'totalExperiments', 0);
    end

    % Establish the output schema from the first complete scenario batch.
    % For later batches, explicitly match field order before concatenation.
    if isempty(experiments)
        experiments = localExperiments;
    else
        localExperiments = orderfields(localExperiments, experiments);
        experiments = [experiments localExperiments]; %#ok<AGROW>
    end
end

totalExperiments = numel(experiments);

for k = 1:totalExperiments
    experiments(k).grid.totalExperiments = totalExperiments;
end

end
