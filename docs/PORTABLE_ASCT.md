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

See docs/validation/M3/README.md for the original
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
