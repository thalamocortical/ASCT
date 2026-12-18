function report = run_portable_s201(mode)
%RUN_PORTABLE_S201 Reproduce the validated S201 reference campaign.
%
% mode = "preflight": validate environment without running analyses.
% mode = "run": execute one fresh baseline and four variants.

if nargin<1
    mode = "preflight";
end

mode = string(mode);

assert(isscalar(mode) && ...
    any(mode==["preflight","run"]), ...
    'ASCT:Portable:InvalidMode', ...
    'Mode must be preflight or run.');

repo = fileparts(fileparts(fileparts( ...
    mfilename('fullpath'))));

previousPath = path;
previousDirectory = pwd;

pathGuard = onCleanup(@()path(previousPath));
directoryGuard = onCleanup(@()cd(previousDirectory));

addpath(genpath(fullfile(repo,'core')),'-begin');

addpath(fullfile(repo,'configs','campaigns'));
addpath(fullfile(repo,'configs','scenarios'));

paths = asct_portable_environment();

cfg = scenario_multiverse_demo_v1(paths);

% Restrict the portable reference to the validated scenario.

cfg.scenarios = {@S201};

cfg.baseline.startStage = 0;
cfg.baseline.endStage = 10;
cfg.baseline.useParallel = 0;

cfg.execution.regenerateData = true;
cfg.execution.resume = false;
cfg.execution.requireCleanGit = true;

cfg.execution.randomSeed = 201;
cfg.execution.baselineRandomSeed = [];

cfg.execution.fingerprintDirectories = true;

cfg.run.execution.resume = false;
cfg.run.cache.enabled = false;

assert(cfg.expectedRunsPerScenario==4);

assert(isempty(gcp('nocreate')), ...
    'ASCT:Portable:ActivePool', ...
    'Start the reference campaign without an active parallel pool.');

report = sc_preflightCampaign( ...
    cfg,cfg.paths.simulationAnatomyRoot,true);

fprintf('MATLAB release: %s\n',version('-release'));

if mode=="preflight"

    disp('PORTABLE S201 PREFLIGHT PASSED');

    return

end

% Prevent accidental reuse or replacement of existing results.

keys = ["scanRoot","campaignRoot","archiveRoot"];

for key = keys

    target = string(cfg.paths.(char(key)));

    assert(~isfolder(target) && ~isfile(target), ...
        'ASCT:Portable:ExistingWorkspace', ...
        'Use a fresh output directory: %s',target);

end

cd(repo);

disp('PORTABLE S201 REFERENCE START');

report = sc_runCampaign(cfg);

assert(report.totalRuns==4);
assert(report.passed==4);

assert(isempty(gcp('nocreate')));

disp('PORTABLE S201 REFERENCE PASSED');

end
