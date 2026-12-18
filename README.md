# Atlantis Source Connectivity Toolbox (ASCT)

This branch contains the ScenarioConfig / MultiverseConfig experiment layer for
reproducible simulation campaigns while preserving the existing ASCT analysis
pipeline.

## Scenario campaign quick start

The bundled demo is configured in:

```text
configs/campaigns/scenario_multiverse_demo_v1.m
```

Edit the environment-specific paths in that file, then either open
`configs/runs/run_scenario_multiverse_demo_v1.m` in MATLAB and press **Run**, or
run:

```matlab
repo = '/path/to/ASCT';
addpath(genpath(fullfile(repo,'core')));
addpath(fullfile(repo,'configs','scenarios'));
addpath(fullfile(repo,'configs','campaigns'));

report = sc_runCampaign(scenario_multiverse_demo_v1());
```

Before a heavy campaign, run the fast architecture checks:

```matlab
% Historical architecture tests: Git revision 7a62e55
```

Simulation campaigns use an explicitly configured read-only anatomy pack and
MEG template dataset. They do **not** enter the interactive MRI realignment path
used by real-data ASCT analyses.

See [`configs/README.md`](configs/README.md) for the configuration model,
required simulation assets and resume semantics.
