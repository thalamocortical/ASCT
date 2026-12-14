function cfg = scenario_multiverse_demo_v1()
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

%% Paths
% These are environment-specific inputs. No /mnt/devv paths are embedded in
% the simulation generator or pipeline logic.

cfg.paths = struct();
cfg.paths.scanRoot = ...
    "/mnt/devv/Exp/SIM/ITAB-sim-scan/SCANS";
cfg.paths.campaignRoot = ...
    "/mnt/devv/Exp/SIM/ITAB-sim-scan/CAMPAIGNS";
cfg.paths.archiveRoot = ...
    "/mnt/devv/Exp/SIM/ITAB-sim-scan/ARCHIVE";

% Source signals used by sc_create_simdata.
cfg.paths.originalSignals = ...
    "/mnt/devv/Exp/SIM/ITAB-sim/0_raw/original_signals.mat";

% Real recording used only as the MEG sensor/header template for simulated
% sensor data.
cfg.paths.simTemplateDataset = ...
    "/mnt/devv/Exp/SIM/ITAB-sim/0_raw/mrtlne88_0101.raw";

% Read-only prepared anatomy pack. For the selected subject its SC directory
% must contain sourcemodel_indiv_acpc.mat, headmodel_indiv_acpc.mat,
% mri_acpc.mat and mri_acpc_seg.mat.
cfg.paths.simulationAnatomyRoot = ...
    "/mnt/devv/Exp/SIM/ITAB-sim/0_mri";

cfg.paths.fieldtrip = ...
    "/opt/MATbox/fieldtrip";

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
