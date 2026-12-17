function cfg = scenario_multiverse_demo_v1(paths)
%SCENARIO_MULTIVERSE_DEMO_V1 Reproducible ScenarioConfig x Multiverse demo.
%
% This is the only file a user should edit for this campaign. The public
% execution entry point is:
%
%   report = sc_runCampaign(scenario_multiverse_demo_v1());

cfg = struct();
cfg.id = "scenario_multiverse_demo_v1";
cfg.outputName = "scenario_multiverse_demo_v1";

%% Scenarios

cfg.scenarios = {
    @S201
    @S202
    @S203
};

%% Environment

if nargin < 1 || isempty(paths)
    paths = asct_fossil_environment();
end

cfg.paths = paths;

%% Simulation

cfg.simulation = struct();
cfg.simulation.subject = "mrtlne88_0101";

%% Execution

cfg.execution = struct();

% true archives existing matching scenario folders and regenerates data.
% false reuses an existing scenario folder when exactly one match exists.
cfg.execution.regenerateData = false;

% Reuse completed baseline stages after an interrupted run.
cfg.execution.resume = true;

% Recommended for final/provenance runs.
cfg.execution.requireCleanGit = true;

% Empty preserves legacy scientific RNG behavior.
cfg.execution.randomSeed = [];
cfg.execution.baselineRandomSeed = [];

% Full directory inventories are recommended for final runs.
cfg.execution.fingerprintDirectories = false;



%% Baseline ASCT analysis

cfg.baseline = struct();
cfg.baseline.analysisName = "baseline";
cfg.baseline.startStage = 0;
cfg.baseline.endStage = 10;
cfg.baseline.useParallel = 0;

%% Analysis multiverse

cfg.multiverse = sc_defaultMultiverse();
cfg.multiverse.enabled = true;
cfg.multiverse.id = cfg.id;
cfg.multiverse.factors.connectivity.mvarOrd = [5 7];
cfg.multiverse.factors.connectivity.varNorm = [false true];
cfg.multiverse.policy.maxRuns = 4;
cfg.expectedRunsPerScenario = 4;

%% Runtime policy

cfg.run = sc_defaultRun();
cfg.run.id = cfg.id;
cfg.run.pipeline.startStage = 10;
cfg.run.pipeline.endStage = 10;
cfg.run.execution.dryRun = false;
cfg.run.execution.resume = true;
cfg.run.execution.retryFailed = false;
cfg.run.cache.enabled = true;
cfg.run.environment.fieldtripPath = cfg.paths.fieldtrip;
end
