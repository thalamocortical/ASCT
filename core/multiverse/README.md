# ASCT Multiverse

The multiverse extension runs multiple valid variants of the existing ASCT pipeline.

It does not replace the standard ASCT configuration.  
The normal `rc`, `filter`, `seg`, `loc`, `con`, `design`, etc. settings remain the baseline configuration.

The main difference is that multiverse adds:

```matlab
multiverse.mode
multiverse.factors
```

and automatically creates separate analyses for the requested parameter combinations.

---

# 1. From single to multi-verse

### Standard single-verse

A standard ASCT script defines one value for each parameter:

```matlab
loc.depthWeight = 0.5;

con.mvarOrd = 7;
con.varNorm = 1;
con.lc = 1;
con.unc = 0;
```

and executes one analysis:

```matlab
sc_initAnalysis;
```

The existing single-verse entry point remains valid.

Alternatively, when using `sc_runAnalysis`:

```matlab
multiverse.mode = 'single';

sc_runAnalysis;
```

In single mode, the regular ASCT settings are used as before.

---

### Multiverse

In multiverse mode, the standard ASCT configuration is still used as the baseline.

Parameters that should vary are defined separately under:

```matlab
multiverse.factors
```

Example:

```matlab
multiverse.mode = 'multi';

multiverse.sourceAnalysis = 'ana1';
multiverse.outputName = 'ana1_multiverse';

multiverse.dryRun = true;
multiverse.maxRuns = 10;

multiverse.factors.loc.depthWeight = [0 0.5];
multiverse.factors.con.varNorm = [0 1];

sc_runAnalysis;
```

This produces four configurations:

```text
depthWeight = 0.0   + varNorm = 0
depthWeight = 0.0   + varNorm = 1
depthWeight = 0.5   + varNorm = 0
depthWeight = 0.5   + varNorm = 1
```

Each configuration is executed as a separate ASCT analysis.

---

## Setup scripts

### Single-verse script

A typical single-verse script contains:

```matlab
%% RUN CONTROL

rc.load = 8;
rc.stop = 10;

%% LOCALIZATION

loc.depthWeight = 0.5;

%% CONNECTIVITY

con.mvarOrd = 7;
con.varNorm = 1;
con.lc = 1;
con.unc = 0;

%% RUN

sc_initAnalysis;
```

Only one combination of settings is executed.

---

### Multiverse script

The normal ASCT settings stay in the script as the baseline:

```matlab
%% RUN CONTROL

rc.load = 8;
rc.stop = 10;

%% LOCALIZATION

loc.depthWeight = 0.5;

%% CONNECTIVITY

con.mvarOrd = 7;
con.varNorm = 1;
con.lc = 1;
con.unc = 0;
```

Then add a multiverse block:

```matlab
%% MULTIVERSE

multiverse.mode = 'multi';

multiverse.sourceAnalysis = 'ana1';
multiverse.outputName = 'ana1_multiverse';

multiverse.dryRun = true;
multiverse.maxRuns = 10;

multiverse.allowOverwrite = false;
multiverse.continueOnError = false;

multiverse.strictArtifacts = true;
multiverse.strictLocalization = true;

multiverse.runStatistics = false;

multiverse.factors.loc.depthWeight = [0 0.5];
multiverse.factors.con.varNorm = [0 1];

%% RUN

sc_runAnalysis;
```

In multiverse mode, the planner determines the earliest pipeline stage that must be repeated for each configuration.

You normally do not need to manually change `rc.load` for every multiverse variant.

---

## Switching between Single and Multi-verse

The main switch is:

```matlab
multiverse.mode = 'single';
```

or:

```matlab
multiverse.mode = 'multi';
```

#### Single

```matlab
multiverse.mode = 'single';

sc_runAnalysis;
```

Runs one normal ASCT analysis.

#### Multi

```matlab
multiverse.mode = 'multi';

multiverse.sourceAnalysis = 'ana1';
multiverse.outputName = 'ana1_multiverse';

multiverse.factors.con.varNorm = [0 1];

sc_runAnalysis;
```

Runs multiple ASCT variants.

---

# 2. Parameters currently available in Multiverse

## STEP0 preprocessing

Changing these parameters requires processing from the raw-data stage:

```matlab
multiverse.factors.filter.HPfreq
multiverse.factors.filter.LPfreq
multiverse.factors.filter.bandHz
multiverse.factors.filter.HPord
multiverse.factors.filter.LPord
multiverse.factors.filter.resampleTo
```

Example:

```matlab
multiverse.factors.filter.HPfreq = [1 2];
```

or paired bands:

```matlab
multiverse.factors.filter.bandHz = {
    [2 48]
    [8 12]
};
```

Do not combine `bandHz` with separate `HPfreq` / `LPfreq` factors in the same multiverse.

---

## STEP8 source localization

Available localization factors:

```matlab
multiverse.factors.loc.norm
multiverse.factors.loc.lambda
multiverse.factors.loc.noiseLev
multiverse.factors.loc.depthWeight
multiverse.factors.loc.method
```

Example:

```matlab
multiverse.factors.loc.depthWeight = [0 0.5];
```

The planner will restart each affected configuration from STEP8.

At present, multiverse source-localization support is intended for MNE.

---

## STEP9 ROI signal reconstruction

Available factors:

```matlab
multiverse.factors.con.decimate
multiverse.factors.con.lc
multiverse.factors.con.unc
```

### Leakage-corrected signals

```matlab
multiverse.factors.con.lc = 1;
multiverse.factors.con.unc = 0;
```

### Uncorrected signals

```matlab
multiverse.factors.con.lc = 0;
multiverse.factors.con.unc = 1;
```

For a single LC/UNC branch, it is recommended to enable one and disable the other explicitly.

---

## STEP10 connectivity estimation

Available connectivity factors:

```matlab
multiverse.factors.con.mvarOrd
multiverse.factors.con.orderSelection
multiverse.factors.con.maxMvarOrder
multiverse.factors.con.chanSel
multiverse.factors.con.varNorm
multiverse.factors.con.removeERP
multiverse.factors.con.useRange
multiverse.factors.con.timeRangeStart
multiverse.factors.con.timeRangeEnd
```

Examples:

```matlab
multiverse.factors.con.varNorm = [0 1];
multiverse.factors.con.mvarOrd = [5 7 10];
multiverse.factors.con.orderSelection = {'fixed','aic'};
multiverse.factors.con.removeERP = [false true];
```

---

# 3. Starting STEP for multiverse

The earliest affected stage is selected automatically.

| Parameters | Earliest STEP |
|---|---:|
| filtering / resampling | STEP0 |
| source localization | STEP8 |
| `decimate`, `lc`, `unc` | STEP9 |
| MVAR/connectivity settings | STEP10 |

For example:

```matlab
% requires only STEP10 -> STEP10
multiverse.factors.con.varNorm = [0 1];
```

while:

```matlab
% requires STEP8 -> STEP10
multiverse.factors.loc.depthWeight = [0 0.5];
```

If parameters from different stages are combined, the earliest required stage is used.

Example:

```matlab
multiverse.factors.loc.depthWeight = [0 0.5];
multiverse.factors.con.varNorm = [0 1];
```

starts from STEP8 because `depthWeight` requires STEP8.

---

# 4. Recommended multiverse pipeline

## 1. Dry run

Always inspect the planned multiverse before running the calculations:

```matlab
multiverse.dryRun = true;

sc_runAnalysis;
```

The dry run creates the plan and manifest but does not execute the ASCT processing stages.

Example output:

```text
PLAN mv_0001 | STEP8 -> STEP10
PLAN mv_0002 | STEP8 -> STEP10
PLAN mv_0003 | STEP8 -> STEP10
PLAN mv_0004 | STEP8 -> STEP10
```

Check that:

- the number of configurations is correct,
- the starting STEP is correct,
- the parameter combinations are correct.

---

## 2. Real run

Change:

```matlab
multiverse.dryRun = false;
```

and use a fresh output name:

```matlab
multiverse.outputName = 'ana1_multiverse_run01';
```

Then:

```matlab
sc_runAnalysis;
```

---

## 3. Important pipeline options

A useful default configuration is:

```matlab
multiverse.dryRun = true;

multiverse.maxRuns = 20;

multiverse.allowOverwrite = false;
multiverse.continueOnError = false;

multiverse.strictArtifacts = true;
multiverse.strictLocalization = true;

multiverse.cacheStages = false;
multiverse.resume = false;
multiverse.retryFailed = false;

multiverse.runStatistics = false;
```

### `dryRun`

```matlab
multiverse.dryRun = true;
```

Create and inspect the plan without running ASCT.

---

### `maxRuns`

```matlab
multiverse.maxRuns = 20;
```

Limits the maximum number of generated configurations.

This is useful because all factor combinations are enumerated.

For example:

```matlab
depthWeight = [0 0.5];     % 2 values
varNorm = [0 1];           % 2 values
mvarOrd = [5 7 10];        % 3 values
```

creates:

```text
2 x 2 x 3 = 12 configurations
```

---

### `allowOverwrite`

Recommended:

```matlab
multiverse.allowOverwrite = false;
```

Existing result directories will not be overwritten.

---

### `runStatistics`

```matlab
multiverse.runStatistics = false;
```

stops after connectivity estimation.

Use:

```matlab
multiverse.runStatistics = true;
```

to execute STEP11 for each variant.

---

## 4. Example multiverse configuration

A simple real-data multiverse can look like this:

```matlab
%% Normal ASCT configuration

loc.norm = 'cov';
loc.noiseLev = 2;
loc.depthWeight = 0.5;

con.decimate = 2;
con.mvarOrd = 7;
con.orderSelection = 'fixed';
con.maxMvarOrder = 10;

con.varNorm = 1;
con.removeERP = false;

con.lc = 1;
con.unc = 0;

%% Multiverse configuration

multiverse.mode = 'multi';

multiverse.sourceAnalysis = 'ana1';
multiverse.outputName = 'ana1_mv_depth_varnorm';

multiverse.dryRun = true;
multiverse.maxRuns = 4;

multiverse.allowOverwrite = false;
multiverse.continueOnError = false;

multiverse.strictArtifacts = true;
multiverse.strictLocalization = true;

multiverse.runStatistics = false;

%% Parameters to vary

multiverse.factors.loc.depthWeight = [0 0.5];
multiverse.factors.con.varNorm = [0 1];

%% Run

sc_runAnalysis;
```

This creates:

```text
mv_0001   depthWeight=0.0   varNorm=0
mv_0002   depthWeight=0.0   varNorm=1
mv_0003   depthWeight=0.5   varNorm=0
mv_0004   depthWeight=0.5   varNorm=1
```

Because `depthWeight` belongs to source localization, all four configurations start from STEP8.

---

## 9. Output structure for multiverse

For:

```matlab
multiverse.outputName = 'ana1_mv';
```

the individual analyses are stored as:

```text
ana1_mv__mv_0001/
ana1_mv__mv_0002/
ana1_mv__mv_0003/
...
```

Multiverse metadata are stored in:

```text
ana1_mv__multiverse/
```

Summary file contains information such as:

```text
configId
startStep
analysisName
status
settingsJson
executionStartStep
attempt
gitRevision
gitDirty
```

This makes it possible to identify exactly which settings produced each result.