clearvars

fprintf('\n=== SCENARIO MULTIVERSE DEMO V1: DRY RUN ===\n');

scriptDir = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(scriptDir));

addpath(fullfile(root,'configs','scenarios'));

%% Scenarios

scenarios = {
    S201()
    S202()
    S203()
};

%% Effective ASCT simulation baseline

base = struct();

base.rc = struct();
base.rc.analysisName = 'baseline';

base.filter = struct();
base.filter.HPfreq = 2;
base.filter.LPfreq = 48;
base.filter.resampleTo = 128;

base.loc = struct();
base.loc.norm = 'cov';
base.loc.lambda = 0.1;
base.loc.noiseLev = 6;
base.loc.depthWeight = 0.5;
base.loc.recon = 'pca';

base.con = struct();
base.con.mvarOrd = 7;
base.con.chanSel = '1-';

% varNorm intentionally omitted:
% effective ASCT default is true.
%
% removeERP intentionally omitted:
% effective value is false.

%% New configuration API

mv = sc_defaultMultiverse();

mv.enabled = true;
mv.id = "scenario_multiverse_demo_v1";

mv.analysis = sc_analysisFromAsctSetup(base);

mv.factors.connectivity.mvarOrd = [5 7];
mv.factors.connectivity.varNorm = [false true];

mv.policy.maxRuns = 4;

runCfg = sc_defaultRun();
runCfg.id = "scenario_multiverse_demo_v1";

experiments = sc_expandExperiments( ...
    scenarios, ...
    mv, ...
    runCfg);

assert(numel(experiments) == 12, ...
    'Expected exactly 12 experiments.');

%% Validate all resolved experiments

for k = 1:numel(experiments)
    sc_validateExperiment(experiments(k));
end

%% Verify legacy backend dependency planning

legacy = sc_toAsctMultiverse( ...
    mv, ...
    runCfg, ...
    base);

specs = asct_multiverse_realdata_grid(legacy);

assert(numel(specs) == 4, ...
    'Expected four multiverse configurations per scenario.');

for k = 1:numel(specs)

    [requiredStartStep,~] = ...
        asct_multiverse_dependencies(specs(k).changes);

    assert(requiredStartStep == 10, ...
        'mvarOrd/varNorm should require STEP10 only.');
end

%% Print resolved grid

fprintf('\nResolved grid:\n\n');

for k = 1:numel(experiments)

    e = experiments(k);

    fprintf( ...
        '%2d | %-15s | scenario=%s | mvarOrd=%d | varNorm=%d | depthWeight=%.1f | STEP10\n', ...
        k, ...
        e.id, ...
        e.scenario.id, ...
        e.analysis.connectivity.mvarOrd, ...
        e.analysis.connectivity.varNorm, ...
        e.analysis.localization.depthWeight);
end

%% Git provenance

[gitStatus,gitRevision] = system('git rev-parse HEAD');

assert(gitStatus == 0, ...
    'Unable to determine git revision.');

gitRevision = string(strtrim(gitRevision));

[~,dirtyText] = system('git status --porcelain');

gitDirty = ~isempty(strtrim(dirtyText));

%% Build campaign manifest

n = numel(experiments);

experimentId = strings(n,1);
scenarioId = strings(n,1);
groundTruth = strings(n,1);
multiverseId = strings(n,1);

mvarOrd = zeros(n,1);
varNorm = false(n,1);
depthWeight = zeros(n,1);

requiredStartStep = 10 * ones(n,1);
executionStartStep = nan(n,1);

status = repmat("planned",n,1);
gitRevisionColumn = repmat(gitRevision,n,1);
gitDirtyColumn = repmat(double(gitDirty),n,1);

resultFile = strings(n,1);

for k = 1:n

    e = experiments(k);

    experimentId(k) = string(e.id);
    scenarioId(k) = string(e.scenario.id);

    multiverseId(k) = ...
        "mv_" + string(sprintf('%04d', ...
        e.grid.multiverseIndex));

    mvarOrd(k) = ...
        e.analysis.connectivity.mvarOrd;

    varNorm(k) = ...
        logical(e.analysis.connectivity.varNorm);

    depthWeight(k) = ...
        e.analysis.localization.depthWeight;

    edges = e.scenario.connectivity.edges;

    parts = strings(size(edges,1),1);

    for j = 1:size(edges,1)

        parts(j) = string(sprintf( ...
            '%d->%d:%gms:%g', ...
            edges(j,1), ...
            edges(j,2), ...
            edges(j,3), ...
            edges(j,4)));
    end

    groundTruth(k) = strjoin(parts,';');
end

manifest = table( ...
    experimentId, ...
    scenarioId, ...
    groundTruth, ...
    multiverseId, ...
    mvarOrd, ...
    varNorm, ...
    depthWeight, ...
    requiredStartStep, ...
    executionStartStep, ...
    status, ...
    gitRevisionColumn, ...
    gitDirtyColumn, ...
    resultFile, ...
    'VariableNames', { ...
        'experimentId', ...
        'scenarioId', ...
        'groundTruth', ...
        'multiverseId', ...
        'mvarOrd', ...
        'varNorm', ...
        'depthWeight', ...
        'requiredStartStep', ...
        'executionStartStep', ...
        'status', ...
        'gitRevision', ...
        'gitDirty', ...
        'resultFile'});

campaignRoot = ...
    '/mnt/devv/Exp/SIM/ITAB-sim-scan/CAMPAIGNS/scenario_multiverse_demo_v1';

if ~exist(campaignRoot,'dir')
    mkdir(campaignRoot);
end

manifestFile = fullfile( ...
    campaignRoot, ...
    'planned_manifest.csv');

writetable(manifest,manifestFile);

fprintf('\nManifest: %s\n',manifestFile);

disp(manifest);

fprintf('\nSCENARIO MULTIVERSE DEMO V1 DRY RUN PASSED\n');
