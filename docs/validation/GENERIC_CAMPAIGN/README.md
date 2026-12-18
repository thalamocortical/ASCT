# Generic campaign acceptance

Validation date: 2026-12-18.

Validated integration revision: 4440f17.

Environment: MATLAB R2024b Update 6, Linux, fossil.

## Architecture regression

Nine existing architecture tests passed.

## Execution acceptance

| Campaign | Scenarios | Verses | Required stage | Result |
|---|---:|---:|---:|---|
| Generic connectivity grid | 2 | 6 | 10 | 12/12 |
| Localization | 1 | 2 | 8 | 2/2 |
| Preprocessing | 1 | 2 | 0 | 2/2 |

All 16 accepted variants recorded a clean Git revision,
successful execution, and the expected execution start stage.

The initial localization test intentionally retained here as
validation history was rejected because lambda is inactive
when localization normalization is cov.

The corrected test uses norm=lambda and lambda=[0.05,0.1].

## Scope

These tests validate software integration and parameter
dispatch, not the scientific accuracy of connectivity
estimation.

Stage caching was disabled in the acceptance campaigns.
Independent-machine reproduction remains pending.

STEP9 is not independently accepted through the generic
campaign bridge. Unsupported reconstruction factors must
not be advertised as available.

Statistical postprocessing was not part of this acceptance.

The acceptance manifest omits machine-specific absolute
paths and does not contain raw experimental datasets.
