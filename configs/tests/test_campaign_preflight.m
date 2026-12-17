function test_campaign_preflight()

repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

addpath(genpath(fullfile(repo,'core')),'-begin');

addpath(fullfile(repo,'configs','campaigns'));
addpath(fullfile(repo,'configs','scenarios'));

parent = fullfile(getenv('HOME'),'ASCT_VALIDATION');

assert(isfolder(parent));

root = string(tempname(parent));

cfg = scenario_multiverse_demo_v1( ...
    asct_fossil_environment(root));

anatomy = cfg.paths.simulationAnatomyRoot;

%% 1. Valid environment

info = sc_preflightCampaign(cfg,anatomy);

assert(info.passed);
assert(~isfolder(root));

disp('PASS 1: Valid environment without output creation');

%% 2. Missing source file

bad = cfg;
bad.paths.originalSignals = fullfile(root,'missing.mat');

localExpectFailure(bad,anatomy, ...
    'ASCT:Preflight:MissingInput');

disp('PASS 2: Missing source file rejected');

%% 3. Missing FieldTrip

bad = cfg;
bad.paths.fieldtrip = fullfile(root,'missing_fieldtrip');

localExpectFailure(bad,anatomy, ...
    'ASCT:Preflight:MissingFieldTrip');

disp('PASS 3: Missing FieldTrip rejected');

%% 4. Relative output path

bad = cfg;
bad.paths.scanRoot = "relative/output";

localExpectFailure(bad,anatomy, ...
    'ASCT:Preflight:RelativePath');

disp('PASS 4: Relative path rejected');

%% 5. Output overlaps anatomy

bad = cfg;
bad.paths.scanRoot = anatomy;

localExpectFailure(bad,anatomy, ...
    'ASCT:Preflight:InputOutputOverlap');

disp('PASS 5: Protected anatomy path rejected');

%% 6. Duplicate output paths

bad = cfg;
bad.paths.archiveRoot = bad.paths.scanRoot;

localExpectFailure(bad,anatomy, ...
    'ASCT:Preflight:OutputOverlap');

disp('PASS 6: Duplicate output roots rejected');

%% 7. Missing anatomy

localExpectFailure(cfg,fullfile(root,'missing_anatomy'), ...
    'ASCT:Preflight:MissingAnatomy');

disp('PASS 7: Missing anatomy rejected');

%% 8. Test the actual campaign runner

bad = cfg;
bad.paths.originalSignals = fullfile(root,'missing.mat');

originalPath = feval('path');

caught = false;

try

    sc_runCampaign(bad);

catch ME

    caught = strcmp(ME.identifier, ...
        'ASCT:Preflight:MissingInput');

    if ~caught
        rethrow(ME);
    end

end

assert(caught);
assert(~isfolder(root));

assert(strcmp(feval('path'),originalPath), ...
    'Campaign changed MATLAB path after rejected configuration.');

disp('PASS: Campaign restored MATLAB path after rejection');

disp('PASS 8: Campaign rejected before creating outputs');

assert(~isfolder(root));

disp('ALL 8 PREFLIGHT TESTS PASSED');

end

function localExpectFailure(cfg,anatomy,id)

caught = false;

try

    sc_preflightCampaign(cfg,anatomy);

catch ME

    caught = strcmp(ME.identifier,id);

    if ~caught
        rethrow(ME);
    end

end

assert(caught,'Expected error was not raised: %s',id);

end
