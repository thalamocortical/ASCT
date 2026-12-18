# M3 reproducibility validation

## Validated revision

d7b5c6e

## Environment

- Host: fossil
- MATLAB: R2024b
- Scenario: S201
- Simulation seed: 201
- Serial execution
- Independent writable workspaces
- Read-only protected resources

## Cold-start regression

Three independent executions, A, B and C.

Each execution includes a full baseline and four
connectivity variants.

Results:

- Connectivity tensors: 45/45 exact comparisons.
- Generated simulation inputs: 9/9 exact comparisons.
- ICA classification tables: 3/3 exact comparisons.
- ICA component selections: 3/3 exact comparisons.
- Maximum connectivity error: 0.
- Reference workspace integrity verified.

## Integrated infrastructure

- 47/47 infrastructure and regression checks.
- 16/16 required provenance artifacts.
- Automatic ICA resource staging.
- SHA-256 resource fingerprints.
- Runtime path isolation.
- Campaign and stage RNG checkpoints.

## STEP10 order invariance

Four configurations:

| Verse | MVAR order | VarNorm |
|---|---:|---:|
| V1 | 5 | 0 |
| V2 | 7 | 0 |
| V3 | 5 | 1 |
| V4 | 7 | 1 |

Execution orders:

- D: 1, 2, 3, 4
- E: 4, 3, 2, 1
- F: 3, 1, 4, 2

All twelve STEP10 analyses completed successfully.

Results:

- 72/72 exact connectivity comparisons.
- Maximum absolute error: 0.
- Global RNG mutations: 0/12.

## Scope and limitations

Exact equality refers to loaded MATLAB values,
not binary equality of complete MAT containers.

Order invariance is established for the tested
STEP10 configurations and saved setups.

The test does not establish order invariance of
all possible multiverse backend configurations
or stochastic upstream stages.

Independent-user and independent-machine
validation remain open.

The dangling fsaverage symlink is recorded
explicitly in the resource inventory.

MATLAB shutdown behavior remains a separate
technical issue.

## Evidence

- connectivity_ABC.csv
- ica_ABC.csv
- simulation_inputs_ABC.csv
- order_regression.csv
- order_execution.csv


## Resource symlink validation

- Eight internal symbolic links were verified against
  the SHA-256 inventory.
- One dangling fsaverage symbolic link was recorded.
- The dangling link did not prevent successful S201
  execution.
- Portability to environments requiring fsaverage
  remains subject to dependency validation.

## Archived validation scripts

- scripts/audit_abc.m
- scripts/run_order_experiment.m

The scripts preserve the experimental procedure.
Their environment variables and input workspaces
must be configured before execution.
