clearvars

scriptDir = fileparts(mfilename('fullpath'));
repo = fileparts(fileparts(scriptDir));

addpath(genpath(fullfile(repo,'core')));
addpath(fullfile(repo,'configs','scenarios'));
addpath(fullfile(repo,'configs','campaigns'));

cfg = scenario_multiverse_demo_v1();

assert(numel(cfg.scenarios) == 3);
assert(cfg.expectedRunsPerScenario == 4);
assert(isequal(cfg.multiverse.factors.connectivity.mvarOrd,[5 7]));
assert(isequal(cfg.multiverse.factors.connectivity.varNorm,[false true]));
assert(cfg.baseline.startStage == 0);
assert(cfg.baseline.endStage == 10);
assert(cfg.run.pipeline.startStage == 10);
assert(cfg.run.pipeline.endStage == 10);
assert(cfg.baseline.useParallel == 0);
assert(cfg.execution.regenerateData == false);
assert(cfg.execution.resume == true);
assert(cfg.run.execution.resume == true);

assert(isfield(cfg.paths,'simulationAnatomyRoot'));
assert(isfield(cfg.paths,'simTemplateDataset'));
assert(~isfield(cfg.simulation,'mriCoordsys'), ...
    'Simulation campaigns must not depend on interactive MRI coordsys.');

a = S201();
b = S202();
c = S203();

assert(a.random.seed == b.random.seed);
assert(b.random.seed == c.random.seed);
assert(isequal(a.connectivity.edges,[1 2 50 0.1]));
assert(isequal(b.connectivity.edges,[1 2 50 0.1; 3 4 30 0.1]));
assert(isequal(c.connectivity.edges,[2 1 50 0.1; 4 3 30 0.1]));

builderSource = fileread(fullfile(repo,'core','simulation', ...
    'sc_buildSimulationSetup.m'));
assert(~contains(builderSource,'scansim.'), ...
    'The explicit simulation setup builder must not depend on scansim.');

fprintf('\nCAMPAIGN RUNNER ARCHITECTURE TEST PASSED\n');
