# Scenario and multiverse campaigns

The campaign layer is the recommended entry point for reproducible simulation
experiments. It keeps generative scenarios, analysis choices and execution
policy separate while reusing the existing ASCT pipeline and multiverse
backend.

## Public workflow

1. Clone the repository.
2. Edit one campaign file under `configs/campaigns/`.
3. Run the corresponding file under `configs/runs/`, or call
   `sc_runCampaign(...)` after adding `core/` and the config folders to the
   MATLAB path.

Example:

```matlab
repo = '/path/to/ASCT';
addpath(genpath(fullfile(repo,'core')));
addpath(fullfile(repo,'configs','scenarios'));
addpath(fullfile(repo,'configs','campaigns'));

report = sc_runCampaign(scenario_multiverse_demo_v1());
```

For the bundled demo, opening
`configs/runs/run_scenario_multiverse_demo_v1.m` in MATLAB and pressing **Run**
performs the same operation.

## Configuration layers

- **ScenarioConfig** describes the generative world: ROIs, directed
  interactions, noise and random seed.
- **MultiverseConfig** describes analysis defaults and the factors that are
  intentionally varied.
- **RunConfig** describes execution policy: start/end stages, cache, resume and
  validation.
- **ResolvedExperiment** is one immutable ScenarioConfig x analysis choice.

`sc_expandExperiments` creates the Cartesian Scenario x Multiverse plan. The
existing ASCT multiverse backend remains the execution engine.

## Simulation inputs

A campaign must declare environment-specific paths in the campaign config.
The execution code contains no server-specific `/mnt/devv/...` paths.

The demo requires:

- `cfg.paths.originalSignals` - MAT file containing `sigx`, `sigy`, `sigz`.
- `cfg.paths.simTemplateDataset` - real MEG recording used only for the sensor
  header/geometry of simulated data.
- `cfg.paths.simulationAnatomyRoot` - read-only prepared anatomy root.
- `cfg.paths.scanRoot` - generated scenario folders.
- `cfg.paths.campaignRoot` - final campaign manifests.
- `cfg.paths.fieldtrip` - FieldTrip installation root.

For `cfg.simulation.subject`, the following files must already exist under
`<simulationAnatomyRoot>/<subject>/SC/`:

```text
sourcemodel_indiv_acpc.mat
headmodel_indiv_acpc.mat
mri_acpc.mat
mri_acpc_seg.mat
```

Simulation campaigns treat this anatomy pack as **read-only**. They do not run
interactive T1/fiducial realignment and do not write leadfields back into the
shared anatomy folder. Real-data ASCT workflows keep their existing MRI
realignment behaviour.

## Resume semantics

`cfg.execution.resume = true` reuses a completed baseline stage when safe:

- reconstructed ROI signals -> resume at STEP10;
- ICA2 output -> resume at STEP8;
- otherwise -> use the configured baseline start stage.

Completed multiverse variants are reused only when the backend manifest and
actual output files match the requested scientific settings.

## Demo campaign

`scenario_multiverse_demo_v1` contains three scenarios (`S201`, `S202`, `S203`)
and four connectivity variants per scenario:

```matlab
mvarOrd = [5 7];
varNorm = [false true];
```

This produces 12 resolved analyses, all of which vary STEP10-only settings.
