function experiments = sc_expandMultiverse(scenario, mv, runCfg)

if nargin < 1 || isempty(scenario)
    scenario = sc_defaultScenario();
end

if nargin < 2 || isempty(mv)
    mv = sc_defaultMultiverse();
end

if nargin < 3 || isempty(runCfg)
    runCfg = sc_defaultRun();
end

normVals = mv.factors.localization.norm;
lambdaVals = mv.factors.localization.lambda;
noiseLevVals = mv.factors.localization.noiseLev;
depthWeightVals = mv.factors.localization.depthWeight;

reconstructionVals = mv.factors.reconstruction.method;

mvarOrdVals = mv.factors.connectivity.mvarOrd;
varNormVals = mv.factors.connectivity.varNorm;
removeERPVals = mv.factors.connectivity.removeERP;
chanSelVals = mv.factors.connectivity.chanSel;

nRuns = ...
    numel(normVals) * ...
    numel(lambdaVals) * ...
    numel(noiseLevVals) * ...
    numel(depthWeightVals) * ...
    numel(reconstructionVals) * ...
    numel(mvarOrdVals) * ...
    numel(varNormVals) * ...
    numel(removeERPVals) * ...
    numel(chanSelVals);

if nRuns > mv.policy.maxRuns
    error( ...
        "ASCT:Multiverse:MaxRunsExceeded", ...
        "Requested %d runs, exceeding maxRuns=%g.", ...
        nRuns, mv.policy.maxRuns);
end

experiments = struct([]);
runIndex = 0;

for iNorm = 1:numel(normVals)
for iLambda = 1:numel(lambdaVals)
for iNoise = 1:numel(noiseLevVals)
for iDepth = 1:numel(depthWeightVals)
for iRecon = 1:numel(reconstructionVals)
for iMvar = 1:numel(mvarOrdVals)
for iVarNorm = 1:numel(varNormVals)
for iERP = 1:numel(removeERPVals)
for iChan = 1:numel(chanSelVals)

    runIndex = runIndex + 1;

    resolvedMv = mv;

    resolvedMv.factors.localization.norm = ...
        normVals(iNorm);

    resolvedMv.factors.localization.lambda = ...
        lambdaVals(iLambda);

    resolvedMv.factors.localization.noiseLev = ...
        noiseLevVals(iNoise);

    resolvedMv.factors.localization.depthWeight = ...
        depthWeightVals(iDepth);

    resolvedMv.factors.reconstruction.method = ...
        reconstructionVals(iRecon);

    resolvedMv.factors.connectivity.mvarOrd = ...
        mvarOrdVals(iMvar);

    resolvedMv.factors.connectivity.varNorm = ...
        varNormVals(iVarNorm);

    resolvedMv.factors.connectivity.removeERP = ...
        removeERPVals(iERP);

    resolvedMv.factors.connectivity.chanSel = ...
        chanSelVals(iChan);

    experiment = sc_resolveExperiment( ...
        scenario, ...
        resolvedMv, ...
        runCfg);

    experiment.id = string(scenario.id) + ...
        "__run" + compose("%04d", runIndex);

    experiment.multiverse.parentId = string(mv.id);
    experiment.multiverse.index = runIndex;
    experiment.multiverse.totalRuns = nRuns;

    experiments(runIndex) = experiment;

end
end
end
end
end
end
end
end
end

end
