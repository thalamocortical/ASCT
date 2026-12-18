# Portable ASCT reference campaign

## Purpose

Reproduce the validated S201 baseline and four connectivity
variants without requiring the original developer's account
or machine-specific environment configuration.

## Requirements

- Git and Bash.
- Licensed MATLAB installation.
- MATLAB R2024b is the reference release.
- Toolboxes required by the ASCT pipeline.
- Compatible FieldTrip installation.
- Original simulation signals.
- MEG template dataset.
- Subject anatomy resources.
- Verified ICA classification model.

The repository does not distribute the input datasets.

## Environment setup

Clone the repository and check out the validated feature branch.

    git clone https://github.com/thalamocortical/ASCT.git
    cd ASCT
    git checkout feature/asct-reproducible-spectral-analysis

Copy the environment template outside the repository.

    cp configs/portable.env.example "$HOME/asct-portable.env"

Edit all resource paths in that file.

    source "$HOME/asct-portable.env"

All resource paths must be absolute.

The output directory must be private, writable and outside
the repository and protected input resources.

## Preflight

    bash scripts/run_portable_asct.sh preflight

Expected MATLAB log marker:

    PORTABLE S201 PREFLIGHT PASSED

Preflight validates the declared inputs, anatomy,
ICA model identity and output directory contract.

## Reference campaign

    bash scripts/run_portable_asct.sh run

Use a fresh output root and a clean Git working tree.

The reference executes:

- Scenario S201.
- Simulation seed 201.
- Serial baseline STEP0-10.
- Four connectivity variants starting at STEP10.
- MVAR orders 5 and 7.
- VarNorm disabled and enabled.
- Cache and resume disabled.
- Full resource inventories.

Expected MATLAB log marker:

    PORTABLE S201 REFERENCE PASSED

## Results

The output root contains campaign manifests, analysis outputs,
resource fingerprints and execution provenance.

Numerical acceptance requires comparison against the
previously validated reference outputs.

See the historical M3 validation documentation at Git revision 7a62e55 for the original
regression evidence.

## Limitations

The portable launcher is not a security sandbox.

System-level write isolation may be provided by the local
administrator or a supported sandbox mechanism.

The required MATLAB toolbox and external dependency set
must be verified on the target machine.

The recorded dangling fsaverage symlink did not prevent
the validated S201 execution. Other workflows may require it.

MATLAB shutdown behavior is a separate known issue.

Independent-account and independent-machine validation
must be performed before portability is considered established.

## User-defined campaigns

The portable launcher also accepts a campaign configuration
function as its second argument.

    bash scripts/run_portable_asct.sh preflight asct_campaign_template
    bash scripts/run_portable_asct.sh run asct_campaign_template

The supplied template defaults to one scenario and singleverse.

A second example demonstrates two scenarios and six variants
per scenario:

    bash scripts/run_portable_asct.sh preflight asct_campaign_grid_example
    bash scripts/run_portable_asct.sh run asct_campaign_grid_example

The original S201 reference command remains unchanged.

### Creating a campaign

Copy configs/campaigns/asct_campaign_template.m to a new MATLAB
file in the same directory.

Rename the function to match its filename and choose a unique
campaign ID.

Select scenario factories through cfg.scenarios.

For example:

    cfg.scenarios = {@S201,@S202,@S203};

Enable multiverse and define nonempty factor values:

    cfg.multiverse.enabled = true;
    cfg.multiverse.factors.connectivity.mvarOrd = [3 5 7];
    cfg.multiverse.factors.connectivity.varNorm = [false true];
    cfg.multiverse.policy.maxRuns = 6;

The number of variants is derived automatically.

The example above produces six variants per scenario.
With three scenarios, the runner executes eighteen variants.

The maxRuns policy limits expansion per scenario.

### Creating scenarios

Use the existing scenario factories under configs/scenarios
as examples.

A scenario may define ROI selection, directed connectivity,
signal generation, noise, forward-model settings and a
simulation random seed.

Each scenario must have a unique identifier and satisfy the
existing scenario and simulation validation contracts.

Scenario definitions do not require changes to the scientific
ASCT pipeline.

### Analytical factors

| Factor | Required starting stage | Acceptance status |
|---|---:|---|
| preprocessing.bandHz | 0 | Execution verified |
| preprocessing.resampleTo | 0 | Available factor |
| localization.norm | 8 | Execution verified |
| localization.lambda | 8 | Execution verified |
| localization.noiseLev | 8 | Available factor |
| localization.depthWeight | 8 | Available factor |
| connectivity.mvarOrd | 10 | Execution verified |
| connectivity.varNorm | 10 | Execution verified |
| connectivity.removeERP | 10 | Available factor |
| connectivity.chanSel | 10 | Available factor |
| reconstruction.method | 9 | Unsupported by generic bridge |

An empty factor means that the corresponding baseline
setting is retained.

The earliest affected stage is determined by the existing
dependency-aware engine.

Invalid and ineffective parameter combinations are rejected.

For example, localization.lambda cannot be varied while
localization.norm is cov.

The verified localization example uses:

    cfg.multiverse.factors.localization.norm = "lambda";
    cfg.multiverse.factors.localization.lambda = [0.05 0.1];

An available factor is not a guarantee that every value or
combination has been tested.

### Reproducing a custom campaign

Commit the campaign and scenario definitions before running.

Record the exact Git revision:

    git rev-parse HEAD

Use a fresh private output directory and source the portable
environment file.

Run preflight before execution.

Preflight checks environment resources and configuration
expansion. It does not execute the full scientific pipeline
or certify every analytical combination.

Retain the campaign configuration, final manifests, effective
settings, random seeds, resource fingerprints and software
version information.

For exact reproduction, use the same Git revision and
compatible external resources and MATLAB environment.

The fresh portable launcher requires serial execution,
explicit RNG initialization, resource fingerprints, and
disabled cache and resume.

The underlying campaign and multiverse APIs retain their
existing cache and resume mechanisms. Those optional modes
were not included in the generic fresh-run acceptance.

### Validation scope

See the historical generic campaign validation at Git revision 7a62e55 for the
execution acceptance of STEP0, STEP8 and STEP10.

See the historical M3 validation documentation at Git revision 7a62e55 for the reference numerical
reproducibility and execution-order checks.

The extension validates experiment orchestration and
reproducibility. It does not certify the scientific accuracy
of individual connectivity estimators.

Independent-machine reproduction remains pending.
