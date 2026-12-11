thisFile = mfilename('fullpath');
repoRoot = fileparts(fileparts(fileparts(thisFile)));

addpath(genpath(fullfile(repoRoot,'core')));
addpath(genpath(fullfile(repoRoot,'configs')));

scenario = S033();
mv = sc_defaultMultiverse();
runCfg = sc_defaultRun();

experiment = sc_resolveExperiment(scenario, mv, runCfg);

sc_validateExperiment(experiment);

assert(experiment.kind == "ResolvedExperiment");
assert(experiment.schemaVersion == 1);

assert(experiment.scenario.id == "S033");
assert(numel(experiment.scenario.roi.items) == 4);
assert(numel(experiment.scenario.connectivity.edges) == 2);

assert(experiment.scenario.connectivity.edges(1).from == 1);
assert(experiment.scenario.connectivity.edges(1).to == 2);
assert(experiment.scenario.connectivity.edges(1).delayMs == 50);
assert(experiment.scenario.connectivity.edges(1).weight == 0.1);

assert(experiment.analysis.localization.norm == "cov");
assert(experiment.analysis.localization.lambda == 0.1);

assert(experiment.analysis.connectivity.mvarOrd == 5);
assert(experiment.analysis.connectivity.varNorm == false);
assert(experiment.analysis.connectivity.removeERP == false);

disp('=== EXPERIMENT ID ===');
disp(experiment.id);

disp('=== SCENARIO ===');
disp(experiment.scenario);

disp('=== ANALYSIS ===');
disp(experiment.analysis);

disp('=== RUN CONFIG ===');
disp(experiment.run);

disp('CONFIG TEST PASSED');
