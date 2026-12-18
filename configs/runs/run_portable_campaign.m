function report = run_portable_campaign(mode,configName)
%RUN_PORTABLE_CAMPAIGN Run a user-defined reproducible campaign.
%
% Configuration factories belong in configs/campaigns.
% Each factory accepts a portable environment struct.

mode = string(mode);
configName = string(configName);

assert(isscalar(mode) && any(mode==["preflight","run"]), ...
    'ASCT:Portable:InvalidMode', ...
    'Mode must be preflight or run.');

assert(isscalar(configName) && isvarname(char(configName)), ...
    'ASCT:Portable:InvalidConfigurationName', ...
    'Invalid campaign function name.');

repo = fileparts(fileparts(fileparts( ...
    mfilename('fullpath'))));

previousPath = path;
previousDirectory = pwd;

pathGuard = onCleanup(@()path(previousPath));
directoryGuard = onCleanup(@()cd(previousDirectory));

addpath(genpath(fullfile(repo,'core')),'-begin');

addpath(fullfile(repo,'configs','campaigns'),'-begin');
addpath(fullfile(repo,'configs','scenarios'),'-begin');

configFile = fullfile(repo,'configs','campaigns', ...
    configName+".m");

assert(isfile(configFile), ...
    'ASCT:Portable:MissingConfiguration', ...
    'Campaign configuration not found: %s',configFile);

assert(strcmp(which(char(configName)),char(configFile)), ...
    'ASCT:Portable:ShadowedConfiguration', ...
    'Campaign resolves to an unexpected file.');

paths = asct_portable_environment();

factory = str2func(char(configName));

cfg = factory(paths);

assert(isequaln(cfg.paths,paths), ...
    'ASCT:Portable:EnvironmentMismatch', ...
    'Campaign must use the supplied environment.');

assert(iscell(cfg.scenarios) && ~isempty(cfg.scenarios));

%% Fresh reproducible execution contract

assert(cfg.execution.regenerateData);
assert(~cfg.execution.resume);
assert(cfg.execution.requireCleanGit);
assert(~isempty(cfg.execution.randomSeed));
assert(cfg.execution.fingerprintDirectories);

assert(cfg.baseline.startStage==0);
assert(cfg.baseline.endStage==10);
assert(cfg.baseline.useParallel==0);

assert(~cfg.run.execution.resume);
assert(~cfg.run.execution.retryFailed);
assert(~cfg.run.execution.dryRun);
assert(~cfg.run.cache.enabled);

assert(isempty(gcp('nocreate')), ...
    'ASCT:Portable:ActivePool', ...
    'Start without an active parallel pool.');

%% Resolve campaign dimensions

scenarioCount = numel(cfg.scenarios);

scenarioIds = strings(scenarioCount,1);
runCounts = zeros(scenarioCount,1);

if cfg.multiverse.enabled

    assert(isempty( ...
        cfg.multiverse.factors.reconstruction.method), ...
        'ASCT:Portable:UnsupportedReconstructionFactor', ...
        'Varying reconstruction.method is not supported.');

end

for i = 1:scenarioCount

    assert(isa(cfg.scenarios{i},'function_handle'));

    scenario = cfg.scenarios{i}();

    scenarioIds(i) = string(scenario.id);

    if cfg.multiverse.enabled

        experiments = sc_expandMultiverse( ...
            scenario,cfg.multiverse,cfg.run);

        runCounts(i) = numel(experiments);

    else

        runCounts(i) = 1;

    end

end

assert(numel(unique(scenarioIds))==scenarioCount, ...
    'ASCT:Portable:DuplicateScenario', ...
    'Scenario identifiers must be unique.');

assert(all(runCounts>0) && all(runCounts==runCounts(1)), ...
    'ASCT:Portable:InconsistentGrid', ...
    'Expected a nonempty shared multiverse grid.');

cfg.expectedRunsPerScenario = runCounts(1);

expectedTotal = sum(runCounts);

fprintf('CAMPAIGN | %s\n',configName);
fprintf('SCENARIOS | %d\n',scenarioCount);
fprintf('VERSES PER SCENARIO | %d\n',runCounts(1));
fprintf('TOTAL EXPERIMENTS | %d\n',expectedTotal);

disp(table(scenarioIds,runCounts));

%% Environment validation

report = sc_preflightCampaign( ...
    cfg,cfg.paths.simulationAnatomyRoot,true);

fprintf('MATLAB release: %s\n',version('-release'));

if mode=="preflight"

    report.expectedTotal = expectedTotal;
    report.scenarioIds = scenarioIds;
    report.versesPerScenario = runCounts(1);

    disp('PORTABLE CAMPAIGN PREFLIGHT PASSED');

    return

end

%% Fresh output workspace

keys = ["scanRoot","campaignRoot","archiveRoot"];

for key = keys

    target = string(cfg.paths.(char(key)));

    assert(~isfolder(target) && ~isfile(target), ...
        'ASCT:Portable:ExistingWorkspace', ...
        'Use a fresh output directory: %s',target);

end

cd(repo);

disp('PORTABLE CAMPAIGN START');

report = sc_runCampaign(cfg);

assert(report.totalRuns==expectedTotal);
assert(report.passed==expectedTotal);

assert(isempty(gcp('nocreate')));

disp('PORTABLE CAMPAIGN PASSED');

end
