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

assert(numel(mv.factors.localization.norm) == 1, ...
    "sc_resolveExperiment requires one localization.norm value.");

assert(numel(mv.factors.localization.lambda) == 1, ...
    "sc_resolveExperiment requires one localization.lambda value.");

assert(numel(mv.factors.localization.noiseLev) == 1, ...
    "sc_resolveExperiment requires one localization.noiseLev value.");

assert(numel(mv.factors.localization.depthWeight) == 1, ...
    "sc_resolveExperiment requires one localization.depthWeight value.");

assert(numel(mv.factors.reconstruction.method) == 1, ...
    "sc_resolveExperiment requires one reconstruction.method value.");

assert(numel(mv.factors.connectivity.mvarOrd) == 1, ...
    "sc_resolveExperiment requires one connectivity.mvarOrd value.");

assert(numel(mv.factors.connectivity.varNorm) == 1, ...
    "sc_resolveExperiment requires one connectivity.varNorm value.");

assert(numel(mv.factors.connectivity.removeERP) == 1, ...
    "sc_resolveExperiment requires one connectivity.removeERP value.");

assert(numel(mv.factors.connectivity.chanSel) == 1, ...
    "sc_resolveExperiment requires one connectivity.chanSel value.");

experiment = struct();

experiment.kind = "ResolvedExperiment";
experiment.schemaVersion = 1;

experiment.scenario = scenario;
experiment.multiverse = mv;
experiment.run = runCfg;

experiment.analysis = struct();

experiment.analysis.localization = struct();
experiment.analysis.localization.norm = mv.factors.localization.norm(1);
experiment.analysis.localization.lambda = mv.factors.localization.lambda(1);
experiment.analysis.localization.noiseLev = mv.factors.localization.noiseLev(1);
experiment.analysis.localization.depthWeight = ...
    mv.factors.localization.depthWeight(1);

experiment.analysis.reconstruction = struct();
experiment.analysis.reconstruction.method = ...
    mv.factors.reconstruction.method(1);

experiment.analysis.connectivity = struct();
experiment.analysis.connectivity.mvarOrd = ...
    mv.factors.connectivity.mvarOrd(1);
experiment.analysis.connectivity.varNorm = ...
    mv.factors.connectivity.varNorm(1);
experiment.analysis.connectivity.removeERP = ...
    mv.factors.connectivity.removeERP(1);
experiment.analysis.connectivity.chanSel = ...
    mv.factors.connectivity.chanSel(1);

experiment.id = string(scenario.id) + "__run001";

experiment.provenance = struct();
experiment.provenance.createdAt = datetime("now");
experiment.provenance.matlabVersion = version;

experiment.status = "planned";

end
