function cfg = scenario_multiverse_demo_v1()
%SCENARIO_MULTIVERSE_DEMO_V1
%
% This is the file to edit when changing the experiment.

cfg = struct();

cfg.id = ...
    "scenario_multiverse_demo_v1";

cfg.outputName = ...
    "scenario_multiverse_demo_v1";

%% Scenarios

cfg.scenarios = {
    @S201
    @S202
    @S203
};

%% Paths

cfg.paths = struct();

cfg.paths.scanRoot = ...
    "/mnt/devv/Exp/SIM/ITAB-sim-scan/SCANS";

cfg.paths.campaignRoot = ...
    "/mnt/devv/Exp/SIM/ITAB-sim-scan/CAMPAIGNS";

cfg.paths.archiveRoot = ...
    "/mnt/devv/Exp/SIM/ITAB-sim-scan/ARCHIVE";

cfg.paths.originalSignals = ...
    "/mnt/devv/Exp/SIM/ITAB-sim/0_raw/original_signals.mat";

cfg.paths.sharedMriRoot = ...
    "/mnt/devv/Exp/SIM/ITAB-sim/0_mri";

cfg.paths.fieldtrip = ...
    "/opt/MATbox/fieldtrip";

cfg.paths.legacySimulationCode = ...
    "/mnt/devv/Exp/SIM/ITAB-sim-scan/_CODE";

%% Simulation

cfg.simulation = struct();

cfg.simulation.subject = ...
    "mrtlne88_0101";

% Coordinate system of the raw NIfTI input.
% Explicit value prevents FieldTrip interactive ft_determine_coordsys.
cfg.simulation.mriCoordsys = ...
    "scanras";

%% Execution

cfg.execution = struct();

% true:
% archive any old S201-S203 and regenerate from ScenarioConfig.
cfg.execution.regenerateData = false;

% Restartable campaign:
% completed upstream stages are reused after an interruption.
cfg.execution.resume = true;

% Final campaign must correspond to a committed configuration.
cfg.execution.requireCleanGit = true;

%% Baseline

cfg.baseline = struct();

cfg.baseline.analysisName = ...
    "baseline";

cfg.baseline.startStage = 0;
cfg.baseline.endStage = 10;

cfg.baseline.useParallel = 0;

%% Multiverse

cfg.multiverse = ...
    sc_defaultMultiverse();

cfg.multiverse.enabled = true;
cfg.multiverse.id = cfg.id;

cfg.multiverse.factors.connectivity.mvarOrd = ...
    [5 7];

cfg.multiverse.factors.connectivity.varNorm = ...
    [false true];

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

cfg.run.environment.fieldtripPath = ...
    cfg.paths.fieldtrip;

end
