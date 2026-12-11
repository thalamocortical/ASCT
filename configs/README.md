# Experimental scenario / experiment architecture

This directory contains an experimental configuration layer for future
scenario and multiverse execution.

Current status:

- legacy singleverse pipeline is unchanged
- ScenarioConfig, MultiverseConfig and RunConfig are scaffolds
- ResolvedExperiment is not yet integrated with sc_runAnalysis
- MATLAB runtime validation is still required

The architecture is currently isolated from the production pipeline.

## Multiverse configuration semantics

`mv.analysis` contains baseline/default values for a resolved analysis.

`mv.factors` contains only parameters that are intentionally varied.
An empty factor means that the corresponding value from `mv.analysis`
is used and no additional multiverse dimension is created.

`sc_expandMultiverse` expands only non-empty factors.

`sc_toAsctMultiverse` translates the new configuration API to the existing
ASCT multiverse engine (`filter`, `loc`, `con`) without modifying the legacy
execution pipeline.

Changing `reconstruction.method` is intentionally not exposed yet because it
must be integrated as a STEP9 dependency rather than a STEP8 localization
factor.
