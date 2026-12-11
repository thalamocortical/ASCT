function experiment = sc_resolveExperiment(scenario, mv, runCfg)

if nargin < 1 || isempty(scenario)
    scenario = sc_defaultScenario();
end

if nargin < 2 || isempty(mv)
    mv = sc_defaultMultiverse();
end

if nargin < 3 || isempty(runCfg)
    runCfg = sc_defaultRun();
end

experiment = struct();

experiment.kind = "ResolvedExperiment";
experiment.schemaVersion = 2;

experiment.scenario = scenario;
experiment.multiverse = mv;
experiment.run = runCfg;

analysis = mv.analysis;

analysis.localization.norm = resolveOne( ...
    analysis.localization.norm, ...
    mv.factors.localization.norm, ...
    "localization.norm");

analysis.localization.lambda = resolveOne( ...
    analysis.localization.lambda, ...
    mv.factors.localization.lambda, ...
    "localization.lambda");

analysis.localization.noiseLev = resolveOne( ...
    analysis.localization.noiseLev, ...
    mv.factors.localization.noiseLev, ...
    "localization.noiseLev");

analysis.localization.depthWeight = resolveOne( ...
    analysis.localization.depthWeight, ...
    mv.factors.localization.depthWeight, ...
    "localization.depthWeight");

analysis.reconstruction.method = resolveOne( ...
    analysis.reconstruction.method, ...
    mv.factors.reconstruction.method, ...
    "reconstruction.method");

analysis.connectivity.mvarOrd = resolveOne( ...
    analysis.connectivity.mvarOrd, ...
    mv.factors.connectivity.mvarOrd, ...
    "connectivity.mvarOrd");

analysis.connectivity.varNorm = resolveOne( ...
    analysis.connectivity.varNorm, ...
    mv.factors.connectivity.varNorm, ...
    "connectivity.varNorm");

analysis.connectivity.removeERP = resolveOne( ...
    analysis.connectivity.removeERP, ...
    mv.factors.connectivity.removeERP, ...
    "connectivity.removeERP");

analysis.connectivity.chanSel = resolveOne( ...
    analysis.connectivity.chanSel, ...
    mv.factors.connectivity.chanSel, ...
    "connectivity.chanSel");

analysis.preprocessing.bandHz = resolveBand( ...
    analysis.preprocessing.bandHz, ...
    mv.factors.preprocessing.bandHz);

analysis.preprocessing.resampleTo = resolveOne( ...
    analysis.preprocessing.resampleTo, ...
    mv.factors.preprocessing.resampleTo, ...
    "preprocessing.resampleTo");

experiment.analysis = analysis;

experiment.id = string(scenario.id) + "__run001";

experiment.provenance = struct();
experiment.provenance.createdAt = datetime("now");
experiment.provenance.matlabVersion = version;

experiment.status = "planned";

end


function value = resolveOne(baseValue,factorValues,name)

if isempty(factorValues)
    value = baseValue;
    return;
end

assert(numel(factorValues) == 1, ...
    "sc_resolveExperiment requires zero or one %s value.", name);

if iscell(factorValues)
    value = factorValues{1};
else
    value = factorValues(1);
end

end


function value = resolveBand(baseValue,factorValues)

if isempty(factorValues)
    value = baseValue;
    return;
end

if iscell(factorValues)

    assert(numel(factorValues) == 1, ...
        "sc_resolveExperiment requires zero or one preprocessing.bandHz value.");

    value = factorValues{1};

elseif isnumeric(factorValues) && isequal(size(factorValues),[1 2])

    value = factorValues;

else

    error( ...
        "ASCT:Experiment:InvalidBand", ...
        "preprocessing.bandHz must resolve to one [low high] pair.");
end

end
