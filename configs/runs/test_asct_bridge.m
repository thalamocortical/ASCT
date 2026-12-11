thisFile = mfilename('fullpath');
repoRoot = fileparts(fileparts(fileparts(thisFile)));

addpath(genpath(fullfile(repoRoot,'core')));
addpath(genpath(fullfile(repoRoot,'configs')));

%% Fake baseline ExSetup

base = struct();

base.rc = struct();
base.rc.analysisName = 'ana1';

base.filter = struct();
base.filter.HPfreq = 2;
base.filter.LPfreq = 48;
base.filter.resampleTo = 256;

base.loc = struct();
base.loc.norm = 'cov';
base.loc.lambda = 0.1;
base.loc.noiseLev = 6;
base.loc.depthWeight = 0.5;
base.loc.recon = 'pca';

base.con = struct();
base.con.mvarOrd = 5;
base.con.varNorm = false;
base.con.removeERP = false;
base.con.chanSel = '1-';

mv = sc_defaultMultiverse();
runCfg = sc_defaultRun();

%% 1. Identical config -> ordinary singleverse

legacy = sc_toAsctMultiverse( ...
    mv, ...
    runCfg, ...
    base);

assert(strcmp(legacy.mode,'single'));

%% 2. Connectivity-only multiverse -> STEP10

mv2 = mv;
mv2.enabled = true;

mv2.factors.connectivity.varNorm = ...
    [false true];

legacy2 = sc_toAsctMultiverse( ...
    mv2, ...
    runCfg, ...
    base);

assert(strcmp(legacy2.mode,'multi'));
assert(isfield(legacy2.factors,'con'));
assert(~isfield(legacy2.factors,'loc'));
assert(~isfield(legacy2.factors,'filter'));

[startStep,~] = ...
    asct_multiverse_dependencies(legacy2.factors);

assert(startStep == 10);

specs = asct_multiverse_realdata_grid(legacy2);

assert(numel(specs) == 2);

%% 3. Localization change -> STEP8

mv3 = mv;
mv3.enabled = true;

mv3.factors.localization.depthWeight = ...
    [0.2 0.5];

legacy3 = sc_toAsctMultiverse( ...
    mv3, ...
    runCfg, ...
    base);

assert(isfield(legacy3.factors,'loc'));
assert(~isfield(legacy3.factors,'filter'));

[startStep,~] = ...
    asct_multiverse_dependencies(legacy3.factors);

assert(startStep == 8);

specs = asct_multiverse_realdata_grid(legacy3);

assert(numel(specs) == 2);

%% 4. Preprocessing change -> STEP0

mv4 = mv;
mv4.enabled = true;

mv4.factors.preprocessing.bandHz = {
    [2 48]
    [8 12]
};

legacy4 = sc_toAsctMultiverse( ...
    mv4, ...
    runCfg, ...
    base);

assert(isfield(legacy4.factors,'filter'));

[startStep,~] = ...
    asct_multiverse_dependencies(legacy4.factors);

assert(startStep == 0);

specs = asct_multiverse_realdata_grid(legacy4);

assert(numel(specs) == 2);

disp("=================================");
disp("ASCT BRIDGE TEST PASSED");
disp("=================================");

disp("Connectivity start:");
disp(10);

disp("Localization start:");
disp(8);

disp("Filtering start:");
disp(0);
