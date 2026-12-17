function test_campaign_rng()

repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

addpath(genpath(fullfile(repo,'core')),'-begin');

addpath(fullfile(repo,'configs','scenarios'));

original = rng;

outerGuard = onCleanup(@()rng(original));

%% Deterministic sequences

g = sc_campaignRNG(201);

a = randn(100,1);

clear g

g = sc_campaignRNG(201);

b = randn(100,1);

clear g

assert(isequal(a,b));

disp('PASS 1: Identical seeded random sequences');

%% Caller state restoration

assert(isequal(rng,original));

disp('PASS 2: Caller RNG restored');

%% Legacy behavior

g = sc_campaignRNG([]);

assert(isequal(rng,original));

randn(10,1);

clear g

assert(isequal(rng,original));

disp('PASS 3: Legacy mode preserves initial RNG');

%% Exception cleanup

try

    localFail();

catch ME

    assert(strcmp(ME.identifier,'ASCT:Test:ExpectedFailure'));

end

assert(isequal(rng,original));

disp('PASS 4: RNG restored after exception');

%% Scenario manifest

root = tempname;

mkdir(root);

cleanup = onCleanup(@()rmdir(root,'s'));

cfg = struct();

cfg.scenarios = {@S201,@S202,@S203};

cfg.execution.randomSeed = 201;

cfg.execution.baselineRandomSeed = [];

T = sc_campaignRNGManifest(cfg,root);

assert(height(T)==3);

assert(all(T.scenarioSeed==201));

assert(all(T.campaignSeed==201));

assert(all(T.baselinePolicy=="inherited"));

assert(isfile(fullfile(root,'rng_manifest.csv')));

assert(isequal(rng,original));

disp('PASS 5: Shared scenario seeds preserved');

%% Explicit baseline seed

cfg.execution.baselineRandomSeed = 1234;

T = sc_campaignRNGManifest(cfg,root);

assert(all(T.baselineSeed==1234));

assert(all(T.baselinePolicy=="explicit"));

assert(isequal(rng,original));

disp('PASS 6: Explicit baseline policy recorded');

disp('ALL CAMPAIGN RNG TESTS PASSED');

end

function localFail()

g = sc_campaignRNG(42);

randn(10,1);

error('ASCT:Test:ExpectedFailure','Intentional failure');

end
