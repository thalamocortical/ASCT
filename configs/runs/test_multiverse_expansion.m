thisFile = mfilename('fullpath');
repoRoot = fileparts(fileparts(fileparts(thisFile)));

addpath(genpath(fullfile(repoRoot,'core')));
addpath(genpath(fullfile(repoRoot,'configs')));

scenario = S033();

mv = sc_defaultMultiverse();

mv.enabled = true;
mv.id = "test_multiverse";

mv.factors.localization.lambda = [0.01 0.1 1];
mv.factors.connectivity.mvarOrd = [2 5 10];
mv.factors.connectivity.varNorm = [false true];

runCfg = sc_defaultRun();

experiments = sc_expandMultiverse( ...
    scenario, ...
    mv, ...
    runCfg);

assert(numel(experiments) == 18, ...
    "Expected exactly 18 resolved experiments.");

ids = strings(1,numel(experiments));

lambdaSeen = zeros(1,numel(experiments));
mvarSeen = zeros(1,numel(experiments));
varNormSeen = false(1,numel(experiments));

for k = 1:numel(experiments)

    sc_validateExperiment(experiments(k));

    ids(k) = experiments(k).id;

    lambdaSeen(k) = ...
        experiments(k).analysis.localization.lambda;

    mvarSeen(k) = ...
        experiments(k).analysis.connectivity.mvarOrd;

    varNormSeen(k) = ...
        experiments(k).analysis.connectivity.varNorm;

    assert(experiments(k).multiverse.index == k);
    assert(experiments(k).multiverse.totalRuns == 18);

end

assert(numel(unique(ids)) == 18, ...
    "Experiment IDs must be unique.");

assert(isequal(sort(unique(lambdaSeen)), ...
    [0.01 0.1 1]));

assert(isequal(sort(unique(mvarSeen)), ...
    [2 5 10]));

assert(isequal(sort(unique(varNormSeen)), ...
    [false true]));

disp("=================================");
disp("MULTIVERSE EXPANSION TEST PASSED");
disp("=================================");
disp("Number of experiments:");
disp(numel(experiments));

disp("Experiment IDs:");
disp(ids');

