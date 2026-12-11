rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));

addpath(genpath(fullfile(rootDir,'core')));
addpath(genpath(fullfile(rootDir,'configs')));

legacySimDir = '/mnt/devv/Exp/SIM/ITAB-sim-scan/_CODE';
addpath(legacySimDir,'-begin');

signalFile = ...
    '/mnt/devv/Exp/SIM/ITAB-sim/0_raw/original_signals.mat';

assert(isfile(signalFile), ...
    'ASCT:Scenario:MissingSignals', ...
    'Missing source signal bank: %s',signalFile);

load(signalFile,'sigx','sigy','sigz');

scenarios = {S101(), S102()};
versions = [101 102];

generatedFolders = strings(1,numel(scenarios));

for k = 1:numel(scenarios)

    scenario = scenarios{k};

    fprintf('\n========================================\n');
    fprintf('GENERATING SCENARIO %s\n',scenario.id);
    fprintf('========================================\n');

    legacy = sc_toAsctScenario(scenario);

    fprintf('Ground truth:\n');
    disp(legacy.conn);

    scansim = struct();

    scansim.createdata = true;
    scansim.roiradius = 10;

    % This is the new integration point.
    scansim.scenarioConfig = scenario;

    generatedFolders(k) = string(sc_create_simdata( ...
        scansim, ...
        versions(k), ...
        sigx, ...
        sigy, ...
        sigz, ...
        1));

    fprintf('Generated: %s\n',generatedFolders(k));

end

disp('========================================');
disp('SCENARIO GENERATION SMOKE PASSED');
disp('========================================');

disp(generatedFolders);
