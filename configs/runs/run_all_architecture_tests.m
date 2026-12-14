% RUN_ALL_ARCHITECTURE_TESTS
% Fast regression suite for the Scenario/Multiverse architecture.
%
% Every test runs in an isolated function workspace. This is important
% because legacy tests may call clearvars.

scriptDir = fileparts(mfilename('fullpath'));
repo = fileparts(fileparts(scriptDir));

addpath(genpath(fullfile(repo,'core')),'-begin');
addpath(fullfile(repo,'configs','scenarios'),'-begin');
addpath(fullfile(repo,'configs','campaigns'),'-begin');

tests = { ...
    'test_config_architecture.m'
    'test_multiverse_expansion.m'
    'test_multiverse_maxruns.m'
    'test_scenario_bridge.m'
    'test_asct_bridge.m'
    'test_scenario_multiverse_grid.m'
    'test_analysis_from_asct_setup.m'
    'test_campaign_runner_architecture.m'
    'test_simulation_execution_contract.m'
};

fprintf('\n============================================================\n');
fprintf(' ASCT ARCHITECTURE REGRESSION\n');
fprintf('============================================================\n');

for k = 1:numel(tests)

    testFile = fullfile(scriptDir,tests{k});

    assert(isfile(testFile), ...
        'ASCT:Tests:MissingTest', ...
        'Missing architecture test: %s', ...
        testFile);

    fprintf('\n[%d/%d] %s\n', ...
        k,numel(tests),tests{k});

    localRunIsolated(testFile);

end

fprintf('\n============================================================\n');
fprintf(' ALL ARCHITECTURE TESTS PASSED\n');
fprintf('============================================================\n');


function localRunIsolated(testFile)
run(testFile);
end
