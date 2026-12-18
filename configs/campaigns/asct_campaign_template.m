function cfg = asct_campaign_template(paths)
%ASCT_CAMPAIGN_TEMPLATE User-editable portable campaign.
%
% Copy this file and rename the function and campaign ID.
% Define additional scenario factories in configs/scenarios.

assert(nargin==1 && isstruct(paths));

cfg = scenario_multiverse_demo_v1(paths);

cfg.id = "asct_campaign_template";
cfg.outputName = cfg.id;

%% Select any supported scenario factories

cfg.scenarios = {@S201};

%% Singleverse is the default

cfg.multiverse = sc_defaultMultiverse();
cfg.multiverse.id = cfg.id;
cfg.multiverse.enabled = false;

% Example multiverse:
%
% cfg.multiverse.enabled = true;
% cfg.multiverse.factors.connectivity.mvarOrd = [3 5 7];
% cfg.multiverse.factors.connectivity.varNorm = [false true];
% cfg.multiverse.policy.maxRuns = 6;
%
% The runner derives the number of variants automatically.

cfg = rmfield(cfg,'expectedRunsPerScenario');

%% Baseline

cfg.baseline.startStage = 0;
cfg.baseline.endStage = 10;
cfg.baseline.useParallel = 0;

%% Reproducible execution policy

cfg.execution.regenerateData = true;
cfg.execution.resume = false;
cfg.execution.requireCleanGit = true;
cfg.execution.randomSeed = 201;
cfg.execution.baselineRandomSeed = [];
cfg.execution.fingerprintDirectories = true;

cfg.run.id = cfg.id;
cfg.run.execution.dryRun = false;
cfg.run.execution.resume = false;
cfg.run.execution.retryFailed = false;
cfg.run.cache.enabled = false;

end
